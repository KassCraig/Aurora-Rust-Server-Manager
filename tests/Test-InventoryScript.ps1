[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $repoRoot 'tools/Get-RustServerInventory.ps1'
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("aurora-rust-inventory-test-{0}" -f [guid]::NewGuid().ToString('N'))

try {
    $instanceConfig = Join-Path $tempRoot 'server/test-instance/cfg/server.cfg'
    $pluginDirectory = Join-Path $tempRoot 'server/test-instance/oxide/plugins'
    New-Item -ItemType Directory -Path (Split-Path -Parent $instanceConfig) -Force | Out-Null
    New-Item -ItemType Directory -Path $pluginDirectory -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $tempRoot 'RustDedicated.exe') -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $pluginDirectory 'ExamplePlugin.cs') -Force | Out-Null

    @(
        '# Example config for the read-only inventory test'
        'server.hostname "Test Server"'
        'server.maxplayers 100'
        'rcon.password "never-print-this-test-secret"'
        'server.hostname "Duplicate Name"'
    ) | Set-Content -LiteralPath $instanceConfig -Encoding UTF8

    $beforeHash = (Get-FileHash -LiteralPath $instanceConfig -Algorithm SHA256).Hash
    $jsonOutput = & $scriptPath -ServerRoot $tempRoot -Identity 'test-instance' -Json | Out-String
    $report = $jsonOutput | ConvertFrom-Json
    $afterHash = (Get-FileHash -LiteralPath $instanceConfig -Algorithm SHA256).Hash

    if (-not $report.readOnly) { throw 'Expected report.readOnly to be true.' }
    if ($report.identity -ne 'test-instance') { throw 'Identity was not reported correctly.' }
    if ($report.checks.name -notcontains 'RustDedicated.exe') { throw 'Executable check is missing.' }
    if ($report.pluginFrameworks.Count -ne 1) { throw 'Expected one detected plugin framework.' }
    if ($report.pluginFrameworks[0].pluginFileCount -ne 1) { throw 'Plugin file count was not detected.' }
    if ($report.configSummary.duplicateKeys -notcontains 'server.hostname') { throw 'Duplicate config key was not detected.' }
    if ($report.configSummary.sensitiveSettingNames -notcontains 'rcon.password') { throw 'Sensitive setting name was not detected.' }
    if ($jsonOutput -match 'never-print-this-test-secret') { throw 'A config value leaked into the report.' }
    if ($beforeHash -ne $afterHash) { throw 'The inventory script modified server.cfg.' }

    Write-Output 'PASS: inventory detects server files, identity, plugin folder and duplicate keys.'
    Write-Output 'PASS: sensitive setting values are not included in JSON output.'
    Write-Output 'PASS: server.cfg remains unchanged.'
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
