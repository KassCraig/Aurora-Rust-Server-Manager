# Security Policy

Aurora Rust Server Manager is in early development. There is not yet a supported production release.

## Reporting a security issue

Please do not publish passwords, RCON credentials, API tokens, private player information, or exploitable vulnerability details in a public issue.

If GitHub private vulnerability reporting is enabled for this repository, use that channel. Otherwise, contact the maintainers privately through the GitHub profile before sharing technical details. If no private contact route is available, report only that a security issue exists and request a private channel; do not post exploit steps or secrets publicly.

## Security principles

- Prefer least-privilege access to server files and processes.
- Never write secrets into logs, screenshots, sample output, or diagnostics.
- Make destructive operations explicit and require deliberate confirmation.
- Keep server backups and restore paths separate from the application install.
- Do not execute downloaded plugins, scripts, or binaries without explicit user action and appropriate trust checks.
- Treat server configuration, plugin metadata, logs, and network responses as untrusted input.

The initial inventory utility is read-only and intentionally omits configuration values from its report.
