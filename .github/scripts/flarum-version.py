"""Read the pinned version, select a stable release, or update both pins."""
import json
import re
import sys
from pathlib import Path

dockerfile = Path("Dockerfile")
compose = Path("examples/portainer/compose.yml")
pin = "ARG FLARUM_VERSION=v"
image = "paquele/flarum:"
stable = re.compile(r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)")


def key(version):
    if not stable.fullmatch(version):
        raise ValueError(f"Invalid release: {version!r}")
    return tuple(map(int, version.split(".")))


def latest(metadata):
    releases = [p["version"].removeprefix("v")
                for p in metadata["packages"]["flarum/core"]]
    return max((v for v in releases if stable.fullmatch(v)), key=key)


if __name__ == "__main__":
    docker = dockerfile.read_text()
    stack = compose.read_text()
    current, = [line[len(pin):] for line in docker.splitlines() if line.startswith(pin)]
    key(current)
    if stack.count(image + current + "}") != 1:
        raise SystemExit("Portainer image and Dockerfile disagree")
    if len(sys.argv) == 1:
        print(current)
    elif sys.argv[1:] == ["--latest"]:
        print(max(current, latest(json.load(sys.stdin)), key=key))
    else:
        target, = sys.argv[1:]
        if key(target) < key(current):
            raise SystemExit("Refusing a downgrade")
        if target != current:
            dockerfile.write_text(docker.replace(pin + current, pin + target))
            compose.write_text(stack.replace(image + current + "}", image + target + "}"))
