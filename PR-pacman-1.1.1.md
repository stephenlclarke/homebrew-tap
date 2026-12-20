# chore(pacman): update formula and docs to 1.1.1

## Motivation

See ISSUE-pacman-1.1.1.md. Publish the current Pacman fixes through the stable Homebrew formula and align installation and direct-download guidance.

## Implementation

Use the v1.1.1 source archive with its verified SHA256, remove the old formula revision and follow main for HEAD. Keep Homebrew's standard Cargo build, Linux dependencies and wgpu help test. Update the installation guide and catalogue to the matching release and mark the earlier installation handoff as historical. This supersedes the older docs-only PR #12 while preserving the current README layout.

## Validation

Source archive checksum, Ruby syntax, Homebrew style and strict online audit must pass. A source upgrade and brew test will be run locally, and the hosted tap check will be inspected before completion.

## Compatibility and remaining risks

No CLI changes. Existing user scores and customisation data are preserved. Linux source installation and live Windows/Linux graphics and audio remain outside local Mac validation. Hosted macOS capacity may delay the tap check.
