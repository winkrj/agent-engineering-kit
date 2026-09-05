#!/usr/bin/env python3
"""Install regular custom-agent files without overwriting locally edited configs."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import tempfile


NAMES = ("reviewer", "explorer")


def digest(data):
    return hashlib.sha256(data).hexdigest()


def atomic_write(path, data):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as handle:
        temporary = Path(handle.name)
        handle.write(data)
    try:
        os.replace(temporary, path)
    finally:
        temporary.unlink(missing_ok=True)


def inspect(repo, agents):
    state_dir = agents / ".aek-state"
    if agents.is_symlink() or state_dir.is_symlink():
        raise ValueError("agent/state directory must not be a symlink")
    plans = []
    for name in NAMES:
        source = repo / ".codex/agents" / f"{name}.toml"
        target = agents / f"{name}.toml"
        state = state_dir / f"{name}.json"
        backup = state_dir / f"{name}.legacy-link"
        data = source.read_bytes()
        if state.is_symlink():
            raise ValueError(f"state path is a symlink: {state}")
        previous = json.loads(state.read_text()) if state.exists() else {}
        if not isinstance(previous, dict):
            raise ValueError(f"invalid state: {state}")
        if target.is_symlink():
            if os.readlink(target) != str(source):
                raise ValueError(f"foreign agent link left unchanged: {target}")
            if os.path.lexists(backup):
                raise ValueError(f"legacy backup already exists: {backup}")
            action = "migrate"
        elif target.exists():
            if not target.is_file():
                raise ValueError(f"agent path is not a regular file: {target}")
            current = target.read_bytes()
            if previous.get("source") != str(source) or previous.get("sha256") != digest(current):
                raise ValueError(f"unmanaged or locally edited agent left unchanged: {target}")
            if current == data:
                action = "current"
            else:
                action = "update"
        else:
            action = "install"
        plans.append((source, target, state, backup, data, action))
    return plans


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("check", "sync", "doctor"))
    parser.add_argument("repo", type=Path)
    parser.add_argument("agents", type=Path)
    args = parser.parse_args()
    plans = inspect(args.repo.resolve(), args.agents.absolute())
    if args.mode == "doctor":
        stale = [str(target) for _, target, _, _, _, action in plans if action != "current"]
        if stale:
            raise ValueError("regular agent files need install/update: " + ", ".join(stale))
        print("[PASS] regular custom-agent files match source")
        return
    if args.mode == "check":
        return
    args.agents.mkdir(parents=True, exist_ok=True)
    (args.agents / ".aek-state").mkdir(exist_ok=True)
    for source, target, state, backup, data, action in plans:
        if action == "migrate":
            target.rename(backup)
        try:
            if action != "current":
                atomic_write(target, data)
            atomic_write(state, (json.dumps({"source": str(source), "sha256": digest(data)}) + "\n").encode())
        except OSError:
            if action == "migrate" and not os.path.lexists(target):
                backup.rename(target)
            raise
        print(f"Agent {target.stem}: {action}; regular file, local edits protected")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        raise SystemExit(f"ERROR: {error}; inspect any reported partial installation before retrying")
