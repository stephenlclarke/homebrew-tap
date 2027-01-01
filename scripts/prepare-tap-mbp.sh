#!/usr/bin/env bash
# Prepare a disposable Homebrew installation for the tap runner on the MBP.
set -euo pipefail

# Keep Homebrew's sandbox and deny access to the host service manager.
protect_services() {
    local profile="$1/Library/Homebrew/extend/os/mac/sandbox.rb"
    python3 -I - "$profile" <<'PY'
from pathlib import Path
import sys

profile = Path(sys.argv[1])
source = profile.read_text()
anchor = "        (version 1)\n"
if source.count(anchor) != 1:
    raise SystemExit("Unrecognised Homebrew sandbox profile")
rule = '(deny process-exec (literal "/bin/launchctl"))'
profile.write_text(source.replace(anchor, anchor + "        " + rule + "\n"))
PY
    # Fail before any formula is evaluated if the OS cannot enforce this rule.
    local policy='(version 1)(allow default)(deny process-exec (literal "/bin/launchctl"))'
    /usr/bin/sandbox-exec -p "$policy" /usr/bin/true
    if /usr/bin/sandbox-exec -p "$policy" /bin/launchctl managername >/dev/null 2>&1; then
        printf 'Cannot isolate the host service manager\n' >&2
        return 1
    fi
}

# Use local Homebrew code and tools, never its installed kegs or tap checkout.
main() {
    local scratch=/Volumes/SSD/cf/github-actions/tap-mbp
    [[ "$RUNNER_NAME" == tap-mbp && "$RUNNER_ARCH" == ARM64 ]] || return 1
    [[ "$RUNNER_TEMP" == "$scratch/work/_temp" && ! -L "$RUNNER_TEMP" ]] || return 1
    local root prefix vendor ruby parent
    # macOS denies sandboxed Homebrew subprocesses access to removable media.
    # /private/tmp is writable by build hooks. Keep brew itself outside it.
    parent="/Users/$(id -un)/Library/Caches/tap-mbp"
    mkdir -p "$parent"
    [[ -O "$parent" && "$(cd "$parent" && pwd -P)" == "$parent" ]] || return 1
    root=$(mktemp -d "$parent/job.XXXXXXXX")
    printf 'TAP_ROOT=%s\n' "$root" >> "$GITHUB_ENV"
    prefix="$root/brew"
    git clone -q --no-local --depth 1 --no-tags /opt/homebrew "$prefix"
    git -C "$prefix" remote set-url origin https://github.com/Homebrew/brew
    vendor=Library/Homebrew/vendor
    ruby=$(cat "$prefix/$vendor/portable-ruby-version")
    mkdir -p "$prefix/$vendor/portable-ruby" "$root/home" "$root/tmp" "$root/logs"
    /bin/cp -R "/opt/homebrew/$vendor/portable-ruby/$ruby" "$prefix/$vendor/portable-ruby/"
    ln -s "$ruby" "$prefix/$vendor/portable-ruby/current"
    /bin/cp -R "/opt/homebrew/$vendor/bundle" "$prefix/$vendor/"
    protect_services "$prefix"
    mkdir -p "$root/cache/downloads"
    for archive in "$scratch"/cache/downloads/*--container-*.tar.gz; do
        [[ -f "$archive" && ! -L "$archive" ]] || continue
        /bin/cp "$archive" "$root/cache/downloads/"
    done
    if [[ -d "$scratch/cache/api" ]]; then
        /bin/cp -R "$scratch/cache/api" "$root/cache/"
    fi
    {
        printf 'HOME=%s/home\nHOMEBREW_TEMP=%s/tmp\nHOMEBREW_LOGS=%s/logs\n' "$root" "$root" "$root"
        printf 'HOMEBREW_CACHE=%s/cache\nTMPDIR=%s/tmp\n' "$root" "$root"
        printf 'HOMEBREW_NO_AUTO_UPDATE=1\nHOMEBREW_NO_INSTALL_CLEANUP=1\nHOMEBREW_NO_ANALYTICS=1\n'
        printf 'TAP_PREFIX=%s\n' "$prefix"
    } >> "$GITHUB_ENV"
    printf '%s/bin\n' "$prefix" >> "$GITHUB_PATH"
}

main "$@"
