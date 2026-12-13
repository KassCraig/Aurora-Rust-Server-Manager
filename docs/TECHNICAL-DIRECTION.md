# Technical direction

This document records an initial proposal, not a final implementation decision. Architecture choices will be revisited as requirements and community feedback become clearer.

## Initial target

The first full desktop-manager target is Windows-hosted Rust Dedicated servers. A later phase may add Linux-hosted servers if there is enough demand and a maintainable cross-platform design is practical.

The existing PowerShell inventory utility is only a read-only diagnostic helper. It is not the planned application architecture.

## Proposed application shape

1. **Desktop UI** — a clear dashboard for server instances, settings, logs, plugins, maps, players, backups, and monitoring.
2. **Local management service** — a narrowly scoped local component that performs approved operations against registered server instances.
3. **Server adapters** — separate integrations for Rust Dedicated and supported plugin frameworks such as uMod/Oxide and Carbon.
4. **Storage layer** — versioned application settings, server-instance metadata, operation history, and backup metadata.
5. **Diagnostics** — structured logs and health checks with secret redaction by default.

The UI should not need direct access to every server file or credential. The management service should expose explicit, validated operations.

## Safety requirements

- Run with the least privilege that supports the requested operation.
- Request elevation only for an operation that genuinely requires it.
- Show a preview before applying configuration changes.
- Create a recoverable backup before changing user server configuration.
- Never log RCON passwords, API tokens, or other credentials.
- Prefer Windows Credential Manager or DPAPI-backed storage for Windows secrets; do not store credentials in plain-text project settings.
- Treat plugin packages, configuration files, logs, maps, and network responses as untrusted input.
- Do not silently execute downloaded scripts, plugins, or binaries.
- Require clear confirmation for wipes, deletes, restores, and other destructive actions.
- Keep application files, server files, and backups in clearly separated locations.

## Plugin framework integration

Plugin support should be adapter-based. Each adapter must document supported framework versions, installation paths, plugin lifecycle behavior, and known limitations. The manager should not assume Oxide/uMod and Carbon have identical layouts or APIs.

## Configuration changes

The eventual editor should:
- Parse known settings without discarding unknown settings.
- Validate values and explain warnings before applying.
- Show a before/after diff.
- Preserve comments and unrelated configuration where possible.
- Write changes atomically and retain a rollback copy.
- Never display secret values in diagnostic output.

## Privacy and telemetry

The initial utilities do not send telemetry or contact a remote service. If telemetry is ever proposed for the desktop manager, it should be documented, minimized, opt-in, and disableable.

## Open questions

- Which Rust server distributions and plugin frameworks should be supported first?
- Should the first full UI use a native Windows framework or a cross-platform desktop shell?
- Which operations should be local-only in the first release?
- What backup formats and retention controls do server owners need?
- Which map and wipe workflows should be integrated versus left to existing specialist tools?
