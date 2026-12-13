# Early Technical Direction

These notes capture questions and principles for a possible Rust server manager. They are exploratory, not a final architecture or a description of implemented software.

## Initial product idea

A desktop application that gives custom Rust server owners one place to view and manage their server environment.

Possible areas:
- Server instance discovery and status.
- Settings and launch configuration.
- Plugin and mod organization.
- Maps and wipe planning.
- Live console and logs.
- Player and administrator tools.
- Backups, recovery, and monitoring.

## Early architecture questions

- Should the first version target Windows-hosted Rust Dedicated servers only?
- Would a native Windows UI or a cross-platform desktop framework be a better starting point?
- Should server operations run through a small local service rather than giving the UI unrestricted filesystem access?
- Which plugin frameworks should be supported first, and what stable integration points do they expose?
- Which tasks are valuable enough to include in a small first prototype?

## Safety ideas

Any future implementation should:
- Use the least privilege necessary.
- Keep credentials out of logs and plain-text settings.
- Preview configuration changes before applying them.
- Preserve a rollback path for changes to server files.
- Require deliberate confirmation for wipes, deletes, and restores.
- Treat plugin packages and server files as untrusted input.
- Keep application files, server files, and backups clearly separated.

## Status

No application architecture has been selected and no functional manager has been implemented. These notes will evolve as the product direction becomes clearer.
