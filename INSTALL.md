# Installing From The Tap

The supported container stack has one Homebrew lane: the stable fork-backed
`container` runtime with the stable `container-compose` plugin. Both install
prebuilt release assets; users do not need Xcode, Swift, or Go.

Detailed Apple-package migration and runtime troubleshooting live in the
[`container-compose` install guide](https://github.com/stephenlclarke/container-compose/blob/main/INSTALL.md).

## Requirements

- Apple silicon Mac.
- macOS 26.
- Homebrew.

## Install

```sh
brew tap stephenlclarke/tap
brew trust --tap stephenlclarke/tap
brew install stephenlclarke/tap/container-compose
brew postinstall stephenlclarke/tap/container
brew services restart stephenlclarke/tap/container
container system version
container compose version
```

The `container` formula owns the plugin registration link inside its Homebrew
install root. Run its `post_install` hook after installing or upgrading the
plugin so `container help` lists `compose` under `PLUGINS`.

## Upgrade

```sh
brew update
brew upgrade stephenlclarke/tap/container stephenlclarke/tap/container-compose
brew postinstall stephenlclarke/tap/container
brew services restart stephenlclarke/tap/container
container system version
container compose version
```

The version commands report the exact runtime, source commits, builder image,
plugin version, and dependency pins used by the installed stack.

## Remove container-compose

```sh
brew services stop stephenlclarke/tap/container || true
rm -f "$(brew --prefix stephenlclarke/tap/container)/libexec/container-plugins/compose"
brew uninstall stephenlclarke/tap/container-compose
```

## Remove container

```sh
brew services stop stephenlclarke/tap/container || true
brew uninstall stephenlclarke/tap/container
```

Remove the tap after uninstalling its formulae with:

```sh
brew untap stephenlclarke/tap
```

## Elite for macOS

Elite requires Homebrew and macOS Sonoma 14 or later on an Apple silicon or Intel Mac. The cask installs the signed, notarized universal app from the versioned, checksum-verified [1.5.1 release](https://github.com/stephenlclarke/elite/releases/download/v1.5.1/Elite-1.5.1-universal.json).

```sh
brew tap stephenlclarke/tap
brew trust --tap stephenlclarke/tap
brew install --cask stephenlclarke/tap/elite
```

Open Elite from Applications to play. To upgrade after a newer reviewed cask is published:

```sh
brew update
brew upgrade --cask stephenlclarke/tap/elite
```

To remove the app:

```sh
brew uninstall --cask stephenlclarke/tap/elite
```

Installation, upgrades and normal uninstallation preserve commanders and mission packs in `~/.xyzzy/elite`. The cask has no save-removal hooks and retains Homebrew's normal quarantine handling.

## Pacman

```sh
brew install stephenlclarke/tap/pacman
# For an existing installation:
brew update
brew upgrade stephenlclarke/tap/pacman
brew test stephenlclarke/tap/pacman
pacman --help
pacman
```

The stable formula builds `1.1.1` from its checksum-verified source archive and uses the native wgpu GPU scene renderer. `brew install --HEAD stephenlclarke/tap/pacman` follows `main`. Direct [release binaries](https://github.com/stephenlclarke/pacman/releases/tag/v1.1.1) are also available for macOS ARM64, Windows x86-64 and Linux x86-64/ARM64. See the [download guide](https://github.com/stephenlclarke/pacman/blob/v1.1.1/README.md#download-a-binary-from-github) for checksums and extraction commands. A graphical desktop and supported GPU are needed to play; `--help` and the formula test do not open a window.

## Other Formulae

```sh
brew install stephenlclarke/tap/battlezone
brew install --HEAD stephenlclarke/tap/asteroids
brew install --HEAD stephenlclarke/tap/defender
brew install --HEAD stephenlclarke/tap/maze
brew install --HEAD stephenlclarke/tap/mazewar
brew install stephenlclarke/tap/fixdecoder-go
brew install --HEAD stephenlclarke/tap/fixdecoder-java
brew install stephenlclarke/tap/fixdecoder-rs
brew install --HEAD stephenlclarke/tap/fixdecoder-zig
brew install --HEAD stephenlclarke/tap/sqlterm
```

## AWS Auto Approve release automation

The release updater uses the normal repository-scoped Actions token to create the bot PR, run Homebrew validation and enable auto-merge. The existing owner-review and required-check rules stay in place. The workflow accepts only the bot author, the expected release branch and a single changed `Formula/aws-auto-approve.rb` matching the checksum-verified release asset.

The updater creates GitHub-signed commits and checks their verified signatures before requesting a review. It does not need a separate commit-signing key.

For its owner-review step, create a fine-grained GitHub token limited to **stephenlclarke/homebrew-tap**, with only **Pull requests: Read and write** beyond the automatic metadata permission. Store it privately as this repository secret:

```sh
gh secret set AWS_AUTO_APPROVE_REVIEW_TOKEN --repo stephenlclarke/homebrew-tap
```

Paste the token into the terminal prompt, not a chat or a committed file. Set an expiry and rotate it before expiry. Without this secret, the updater stops before review/auto-merge. An expired token fails closed. The token cannot push source or modify repository administration; it is used only for the validated PR review.

## Container installation checks on the MBP

The tap sends Container-only checks to the dedicated `tap-mbp` runner for
owner pushes and dispatches on protected main and owner PRs from this repo.
External PRs and mixed selections stay on GitHub-hosted runners. The MBP
needs the enrolled SSD mounted, its tap LaunchAgent online and a working
Apple silicon Homebrew installation at `/opt/homebrew`.

Each job uses a disposable internal Homebrew prefix and home directory.
The runner workspace and archive cache stay on the SSD. Homebrew's
sandbox blocks `launchctl` in formula hooks to protect running containers.
The workflow checks both the host and plugin, including their link and
signed binaries. A matching PR result can be reused on main.

To check one pair, dispatch the Homebrew workflow on main with
`container-compose-current` or `container-compose`. If the job queues,
check the SSD and the `tap-mbp` runner in the tap's Actions settings.
Do not assign the job to a signing runner.
