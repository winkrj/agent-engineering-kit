#!/bin/sh
set -u

case "${1:---support-only}" in
  --support-only) STABLE_SKILLS="" ;;
  --legacy) STABLE_SKILLS="implement review bootstrap-project" ;;
  *) printf 'Usage: %s [--support-only|--legacy]\n' "$0" >&2; exit 2 ;;
esac
[ "$#" -le 1 ] || { printf 'Too many arguments\n' >&2; exit 2; }

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
CODEX_DIR=${AEK_CODEX_HOME:-${CODEX_HOME:-"$HOME/.codex"}}
SKILLS_DIR=${AEK_SKILLS_HOME:-"$HOME/.agents/skills"}
AGENTS_DIR=${AEK_AGENTS_HOME:-"$CODEX_DIR/agents"}
GLOBAL_SOURCE="$REPO_DIR/global/AGENTS.md"
GLOBAL_TARGET="$CODEX_DIR/AGENTS.md"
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
python3 "$SCRIPT_DIR/agent_files.py" sync "$REPO_DIR" "$AGENTS_DIR" || warn "agent sync failed; conflicting files preserved"

if [ "$errors" -ne 0 ]; then
  printf 'Update completed with %s problem(s); user-owned paths were not changed.\n' "$errors" >&2
  exit 1
fi

printf 'Agent Engineering Kit support is current (%s link changes).\n' "$changed"
printf 'Plugin skill updates require reinstalling the plugin through Codex.\n'
