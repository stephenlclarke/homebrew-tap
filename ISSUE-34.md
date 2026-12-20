# Update Pacman to v1.1.1

## Problem

The stable formula still installs 1.0.0 revision 1 from an older commit archive. HEAD follows the old wgpu branch and installation guidance describes the retired source pin.

## Expected result

Install v1.1.1 from its checksum-verified tag archive, use main for HEAD and link the matching native binary downloads and checksums. Preserve user scores and customisation files.

## Delivery

Update Formula/pacman.rb after the source tag exists. Remove the formula revision when changing the upstream version. Update the installation guide, catalogue and historical handoff context. Validate Ruby syntax, Homebrew style, strict online audit, source fetch, native source installation and the formula test.

## Compatibility

The command remains pacman. Source builds need Rust; Linux also needs ALSA and pkgconf. A graphical desktop and supported GPU are required for interactive play. The automated help test does not open a window.
