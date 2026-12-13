[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$ServerRoot,

    [ValidatePattern('^[A-Za-z0-9_.-]+$')]
    [string]$Identity,

    [switch]$Json
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$rootItem = Get-Item -LiteralPath $ServerRoot -ErrorAction Stop
if (-not $rootItem.PSIsContainer) {
    throw "ServerRoot must be a directory: $ServerRoot"
}
$resolvedRoot = $rootItem.FullName

function New-InventoryCheck {
    param(
        [string]$Name,
        [ValidateSet('Found', 'Missing', 'Info', 'Warning')]
        [string]$Status,
        [string]$Details
    )

    [pscustomobject]@{
        name = $Name
        status = $Status
        details = $Details
    }
}

function Get-PluginFileCount {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        return 0
    }

    return @(
        Get-ChildItem -LiteralPath $Path -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -in '.cs', '.dll' }
    ).Count
}

function Get-ConfigSummary {
    param([string]$Path)

    $lines = @(Get-Content -LiteralPath $Path -ErrorAction Stop)
    $settingCounts = @{}
    $duplicateKeys = [System.Collections.Generic.List[string]]::new()
    $sensitiveKeys = [System.Collections.Generic.List[string]]::new()
    $malformedLineNumbers = [System.Collections.Generic.List[int]]::new()

    for ($index = 0; $index -lt $lines.Count; $index++) {
        $line = [string]$lines[$index]
        if ([string]::IsNullOrWhiteSpace($line) -or $line -match '^\s*(#|//|;)') {
            continue
        }

        if ($line -match '^\s*(?<key>[A-Za-z0-9_.-]+)\s*(?:=|\s+)\s*(?<value>.*?)\s*$') {
            $key = $Matches['key']
            if ($settingCounts.ContainsKey($key)) {
                if (-not $duplicateKeys.Contains($key)) {
                    [void]$duplicateKeys.Add($key)
                }
                $settingCounts[$key]++
            }
            else {
                $settingCounts[$key] = 1
            }

            if ($key -match '(?i)(password|token|secret|api[_-]?key)' -and -not $sensitiveKeys.Contains($key)) {
                [void]$sensitiveKeys.Add($key)
            }
        }
        else {
            [void]$malformedLineNumbers.Add($index + 1)
        }
    }

    [pscustomobject]@{
        lineCount = $lines.Count
        settingCount = $settingCounts.Count
        duplicateKeys = @($duplicateKeys.ToArray())
        sensitiveSettingNames = @($sensitiveKeys.ToArray())
        malformedLineNumbers = @($malformedLineNumbers.ToArray())
        valuesIncluded = $false
    }
}

$checks = [System.Collections.Generic.List[object]]::new()
$rustDedicatedPath = Join-Path $resolvedRoot 'RustDedicated.exe'
if (Test-Path -LiteralPath $rustDedicatedPath -PathType Leaf) {
    [void]$checks.Add((New-InventoryCheck -Name 'RustDedicated.exe' -Status 'Found' -Details $rustDedicatedPath))
}
else {
    [void]$checks.Add((New-InventoryCheck -Name 'RustDedicated.exe' -Status 'Missing' -Details 'Executable was not found at the selected server root.'))
}

$serverDirectory = Join-Path $resolvedRoot 'server'
$identityDirectories = @()
if (Test-Path -LiteralPath $serverDirectory -PathType Container) {
    $identityDirectories = @(Get-ChildItem -LiteralPath $serverDirectory -Directory -ErrorAction SilentlyContinue)
    [void]$checks.Add((New-InventoryCheck -Name 'server directory' -Status 'Found' -Details ("{0} instance folder(s) discovered." -f $identityDirectories.Count)))
}
else {
    [void]$checks.Add((New-InventoryCheck -Name 'server directory' -Status 'Missing' -Details 'No server directory was found under the selected root.'))
}

$selectedIdentity = $Identity
if ([string]::IsNullOrWhiteSpace($selectedIdentity) -and $identityDirectories.Count -eq 1) {
    $selectedIdentity = $identityDirectories[0].Name
}

$configSummary = $null
$pluginFrameworks = @()
if (-not [string]::IsNullOrWhiteSpace($selectedIdentity)) {
    $instancePath = Join-Path $serverDirectory $selectedIdentity
    if (-not (Test-Path -LiteralPath $instancePath -PathType Container)) {
        [void]$checks.Add((New-InventoryCheck -Name 'server identity' -Status 'Missing' -Details ("Instance folder '{0}' was not found." -f $selectedIdentity)))
    }
    else {
        [void]$checks.Add((New-InventoryCheck -Name 'server identity' -Status 'Found' -Details $selectedIdentity))

        $configPath = Join-Path $instancePath 'cfg/server.cfg'
        if (Test-Path -LiteralPath $configPath -PathType Leaf) {
            $configSummary = Get-ConfigSummary -Path $configPath
            [void]$checks.Add((New-InventoryCheck -Name 'server.cfg' -Status 'Found' -Details ("{0} setting(s); values were not included in this report." -f $configSummary.settingCount)))
            if ($configSummary.duplicateKeys.Count -gt 0) {
                [void]$checks.Add((New-InventoryCheck -Name 'duplicate config keys' -Status 'Warning' -Details ($configSummary.duplicateKeys -join ', ')))
            }
            if ($configSummary.sensitiveSettingNames.Count -gt 0) {
                [void]$checks.Add((New-InventoryCheck -Name 'sensitive config entries' -Status 'Info' -Details ("Detected key names only: {0}." -f ($configSummary.sensitiveSettingNames -join ', '))))
            }
            if ($configSummary.malformedLineNumbers.Count -gt 0) {
                [void]$checks.Add((New-InventoryCheck -Name 'unparsed config lines' -Status 'Warning' -Details ("Line numbers: {0}" -f ($configSummary.malformedLineNumbers -join ', '))))
            }
        }
        else {
            [void]$checks.Add((New-InventoryCheck -Name 'server.cfg' -Status 'Missing' -Details 'No cfg/server.cfg file was found for this identity.'))
        }

        foreach ($framework in @('oxide', 'carbon')) {
            $frameworkPath = Join-Path $instancePath $framework
            if (Test-Path -LiteralPath $frameworkPath -PathType Container) {
                $pluginPath = Join-Path $frameworkPath 'plugins'
                $pluginCount = Get-PluginFileCount -Path $pluginPath
                $pluginFrameworks += [pscustomobject]@{
                    name = $framework
                    path = $frameworkPath
                    pluginDirectoryFound = (Test-Path -LiteralPath $pluginPath -PathType Container)
                    pluginFileCount = $pluginCount
                }
                [void]$checks.Add((New-InventoryCheck -Name ("{0} framework" -f $framework) -Status 'Found' -Details ("{0} plugin file(s) in the plugins directory." -f $pluginCount)))
            }
        }

        if ($pluginFrameworks.Count -eq 0) {
            [void]$checks.Add((New-InventoryCheck -Name 'plugin framework' -Status 'Info' -Details 'Neither an Oxide nor Carbon folder was detected in this instance.'))
        }
    }
}
elseif ($identityDirectories.Count -gt 1) {
    [void]$checks.Add((New-InventoryCheck -Name 'server identity' -Status 'Info' -Details 'Multiple instances found. Re-run with -Identity to inspect one instance.'))
}
else {
    [void]$checks.Add((New-InventoryCheck -Name 'server identity' -Status 'Missing' -Details 'No instance folder was discovered.'))
}

$backupDirectories = @()
foreach ($backupName in @('backup', 'backups')) {
    $backupPath = Join-Path $resolvedRoot $backupName
    if (Test-Path -LiteralPath $backupPath -PathType Container) {
        $backupDirectories += $backupPath
        [void]$checks.Add((New-InventoryCheck -Name ("{0} directory" -f $backupName) -Status 'Found' -Details $backupPath))
    }
}
if ($backupDirectories.Count -eq 0) {
    [void]$checks.Add((New-InventoryCheck -Name 'backup directories' -Status 'Info' -Details 'No root-level backup or backups directory was detected.'))
}

$driveRoot = [System.IO.Path]::GetPathRoot($resolvedRoot)
$drive = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -eq $driveRoot } | Select-Object -First 1
if ($null -ne $drive -and $null -ne $drive.Free) {
    $freeSpaceGb = [math]::Round(($drive.Free / 1GB), 2)
    [void]$checks.Add((New-InventoryCheck -Name 'free disk space' -Status 'Info' -Details ("{0} GB free on {1}" -f $freeSpaceGb, $driveRoot)))
}

$report = [pscustomobject][ordered]@{
    schemaVersion = 1
    generatedAtUtc = (Get-Date).ToUniversalTime().ToString('o')
    serverRoot = $resolvedRoot
    identity = $selectedIdentity
    discoveredIdentities = @($identityDirectories | ForEach-Object { $_.Name })
    checks = @($checks.ToArray())
    configSummary = $configSummary
    pluginFrameworks = @($pluginFrameworks)
    backupDirectories = @($backupDirectories)
    readOnly = $true
}

if ($Json) {
    $report | ConvertTo-Json -Depth 8
}
else {
    Write-Output 'Aurora Rust Server Inventory (read-only)'
    Write-Output ("Root: {0}" -f $resolvedRoot)
    if ($selectedIdentity) {
        Write-Output ("Identity: {0}" -f $selectedIdentity)
    }
    Write-Output ''
    Write-Output ($checks | Format-Table -Property name, status, details -AutoSize | Out-String)
    if ($configSummary) {
        Write-Output 'Config summary (values intentionally omitted):'
        Write-Output ("  Lines: {0}; settings: {1}" -f $configSummary.lineCount, $configSummary.settingCount)
        Write-Output ("  Duplicate keys: {0}" -f ($configSummary.duplicateKeys -join ', '))
        Write-Output ("  Sensitive key names: {0}" -f ($configSummary.sensitiveSettingNames -join ', '))
    }
    if (-not $selectedIdentity -and $identityDirectories.Count -gt 1) {
        Write-Output ("Available identities: {0}" -f (($identityDirectories | ForEach-Object { $_.Name }) -join ', '))
    }
}
