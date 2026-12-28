"""Check the installed tools against the exact archives used by Homebrew."""

import hashlib
from pathlib import Path
import subprocess
import sys
import tarfile


def brew(*args):
    return Path(subprocess.check_output(["brew", *args], text=True).strip())


def checksum(stream, prefix=b""):
    digest = hashlib.sha256(prefix)
    for chunk in iter(lambda: stream.read(1024 * 1024), b""):
        digest.update(chunk)
    return digest.hexdigest()


def verify(name, root, plugin=False):
    checked = set()
    with tarfile.open(brew("--cache", "--formula", name), "r|gz") as archive:
        for entry in archive:
            if not entry.isfile() or not entry.mode & 0o111:
                continue
            relative = Path(entry.name)
            if relative.is_absolute() or ".." in relative.parts:
                raise ValueError(entry.name)
            if plugin:
                if relative.parts[0] == "compose":
                    relative = relative.relative_to("compose")
            elif relative.parts[0] == "bin":
                relative = "libexec" / relative
            with archive.extractfile(entry) as source:
                prefix = source.read(4)
                if prefix not in (b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe"):
                    continue
                expected = checksum(source, prefix)
            installed = root / relative
            if installed.is_symlink() or root not in installed.resolve().parents or relative in checked:
                raise ValueError(installed)
            with installed.open("rb") as stream:
                if checksum(stream) != expected:
                    raise ValueError(f"Installed bytes differ from the signed archive: {relative}")
            subprocess.run(["codesign", "--verify", "--strict", "-R=anchor apple generic and certificate "
                            "leaf[subject.OU] = \"4MEB7MUTAV\"", str(installed)], check=True)
            checked.add(relative)
    required = {"bin/compose", "resources/compose-normalizer"} if plugin else {
        "libexec/bin/container", "libexec/bin/container-engine", "libexec/bin/container-apiserver"}
    if not {Path(item) for item in required} <= checked:
        raise ValueError(f"Missing signed executables in {name}")
    print(f"Verified {len(checked)} installed Developer ID binaries for {name}")


def main(host, plugin):
    runtime = brew("--prefix", host).resolve()
    payload = brew("--prefix", plugin).resolve() / "libexec/container-plugins/compose"
    link = runtime / "libexec/container-plugins/compose"
    if not link.is_symlink() or link.resolve(strict=True) != payload or payload.is_symlink():
        raise ValueError("The runtime must own the link to the Compose keg")
    verify(host, runtime)
    verify(plugin, payload, plugin=True)


if __name__ == "__main__":
    main(*sys.argv[1:])
