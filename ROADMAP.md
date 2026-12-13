# Roadmap

This roadmap describes the intended direction. Dates and feature scope are not commitments; priorities may change as the project is researched and implemented.

## Phase 0 — Public project and requirements
- [x] Create a public project repository.
- [x] Publish the project vision and free-to-use goal.
- [x] Publish AI-generated interface concepts, clearly labelled as mockups.
- [ ] Collect feedback from Rust server owners.
- [ ] Document supported Rust server types, hosting environments, and plugin frameworks.
- [x] Define an initial Windows inventory workflow with a read-only PowerShell utility.
- [ ] Choose and document the open-source license before the first software release.

## Phase 1 — Technical foundation
- [ ] Select the application framework and packaging approach.
- [ ] Define a safe local service/agent model for managing server processes.
- [ ] Design configuration schemas, validation, and change previews.
- [ ] Establish structured logging, diagnostics, and error reporting.
- [x] Add a PowerShell test harness for the inventory utility.
- [ ] Add automated build and test checks for the full desktop application.

## Phase 2 — Core server operations
- [ ] Add server installation and instance registration.
- [ ] Implement start, stop, restart, and graceful shutdown.
- [ ] Build a configuration editor with validation.
- [ ] Add live console output and searchable logs.
- [ ] Add server health and resource monitoring.

## Phase 3 — Custom server administration
- [ ] Add plugin and mod framework integrations where supported.
- [ ] Add plugin configuration and lifecycle workflows.
- [ ] Add player and administrator tools.
- [ ] Add map selection, wipe planning, and world metadata.
- [ ] Add backup, restore, and update workflows.

## Phase 4 — Community preview
- [ ] Publish a testable preview build.
- [ ] Provide installation, upgrade, and recovery documentation.
- [ ] Gather community feedback and fix critical issues.
- [ ] Audit security, permissions, and data handling.

## Phase 5 — First public release
- [ ] Complete release-readiness and compatibility testing.
- [ ] Publish the source under the selected open-source license.
- [ ] Publish free downloadable builds and checksums.
- [ ] Document supported environments and known limitations.

## Scope principles
- Keep the core manager free to download and use.
- Never require users to expose server credentials or private data.
- Make destructive actions explicit and recoverable where possible.
- Prefer official or documented integration points.
- Clearly distinguish verified functionality from planned features.
