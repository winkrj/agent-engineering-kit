#!/bin/sh
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
CODEX_DIR=${CODEX_HOME:-"$HOME/.codex"}
SKILLS_DIR=${AEK_SKILLS_HOME:-"$HOME/.agents/skills"}
AGENTS_DIR=${AEK_AGENTS_HOME:-"$CODEX_DIR/agents"}
GLOBAL_SOURCE="$REPO_DIR/global/AGENTS.md"
GLOBAL_TARGET="$CODEX_DIR/AGENTS.md"
STABLE_SKILLS="implement review bootstrap-project"
STABLE_AGENTS="reviewer explorer"
errors=0
changed=0

ok() { printf 'OK: %s\n' "$1"; }
warn() { printf 'ERROR: %s\n' "$1" >&2; errors=$((errors + 1)); }

link_is_current() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]
}

sync_link() {
  target=$1
  source=$2
  label=$3

  if link_is_current "$target" "$source"; then
    ok "$label is current"
  elif [ ! -e "$target" ] && [ ! -L "$target" ]; then
    if ln -s "$source" "$target"; then
      ok "$label link installed"
      changed=$((changed + 1))
    else
      warn "$label could not be linked"
    fi
  elif [ -L "$target" ]; then
    warn "$label points to a different symlink target at $target; left unchanged. Remove the obsolete link explicitly, then rerun install or update."
  else
    warn "$label conflicts at $target; left unchanged"
  fi
}

printf 'Repository: %s\n' "$REPO_DIR"
[ -f "$GLOBAL_SOURCE" ] || warn "missing repository Global AGENTS"
for skill in $STABLE_SKILLS; do
  [ -f "$REPO_DIR/skills/$skill/SKILL.md" ] || warn "missing repository Skill '$skill'"
done
for agent in $STABLE_AGENTS; do
  [ -f "$REPO_DIR/.codex/agents/$agent.toml" ] || warn "missing repository Agent '$agent'"
done
[ "$errors" -eq 0 ] || exit 1

mkdir -p "$CODEX_DIR" "$SKILLS_DIR" "$AGENTS_DIR" || {
  warn "could not create installation directories"
  exit 1
}

sync_link "$GLOBAL_TARGET" "$GLOBAL_SOURCE" "Global AGENTS"
for skill in $STABLE_SKILLS; do
  sync_link "$SKILLS_DIR/$skill" "$REPO_DIR/skills/$skill" "Skill '$skill'"
done
for agent in $STABLE_AGENTS; do
  sync_link "$AGENTS_DIR/$agent.toml" "$REPO_DIR/.codex/agents/$agent.toml" "Agent '$agent'"
done

if [ "$errors" -ne 0 ]; then
  printf 'Update completed with %s problem(s); user-owned paths were not changed.\n' "$errors" >&2
  exit 1
fi

printf 'Agent Engineering Kit is current (%s link changes).\n' "$changed"
