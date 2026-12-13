# Initial PowerShell utility

## Get-RustServerInventory.ps1

A read-only inventory report for a local Rust Dedicated server installation.

### Requirements
- Windows PowerShell 5.1 or PowerShell 7+
- Read access to the selected server folder
- No external modules

### Examples

\`\`\`powershell
.\tools\Get-RustServerInventory.ps1 -ServerRoot "D:\RustServer"

.\tools\Get-RustServerInventory.ps1 \`
  -ServerRoot "D:\RustServer" \`
  -Identity "myserver" \`
  -Json
\`\`\`

If there is exactly one folder under server\, it is selected automatically. If there are multiple identities, pass -Identity to choose one.

### What it checks
- RustDedicated.exe at the selected root.
- The server\ directory and identity folders.
- server\<identity>\cfg\server.cfg.
- Common oxide\plugins and carbon\plugins layouts.
- Root-level backup\ and backups\ directories.
- Free space on the drive containing the server root, when available.

### Config handling
The utility counts distinct config keys and reports duplicate key names, sensitive key names (for example, a key containing password or token), and malformed line numbers. It does not put config values into its report or print them to the console.

The utility reads the config file to inspect its key names. Do not treat this as a secret-scanning or security-audit product. It is a small diagnostic helper.

### Safety
This script is read-only. It does not start or stop processes, modify configuration, install plugins, download files, change firewall rules, or write reports to disk. JSON output is written to standard output only.

### Test harness

\`\`\`powershell
.\tests\Test-InventoryScript.ps1
\`\`\`

The test harness creates a temporary fake server folder, checks the inventory output, verifies a test secret value is not emitted, verifies duplicate detection, and confirms the sample config file is unchanged.
