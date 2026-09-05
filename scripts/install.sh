#!/bin/sh
set -u

# Plugin skills are installed by Codex. This script installs companion policy/agents.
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

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  exit 1
}

link_is_current() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]
}

check_available() {
  target=$1
  source=$2
  label=$3

  if [ -e "$target" ] || [ -L "$target" ]; then
    if link_is_current "$target" "$source"; then
      return 0
    fi
    fail "$label already exists at $target; no files were changed. Move or reconcile it manually."
  fi
}

[ -f "$GLOBAL_SOURCE" ] || fail "missing repository file: $GLOBAL_SOURCE"
for skill in $STABLE_SKILLS; do
  [ -f "$REPO_DIR/skills/$skill/SKILL.md" ] || fail "missing Stable Skill: $skill"
done
for agent in $STABLE_AGENTS; do
  [ -f "$REPO_DIR/.codex/agents/$agent.toml" ] || fail "missing Stable Agent: $agent"
done

# Complete conflict preflight before creating any installation path.
check_available "$GLOBAL_TARGET" "$GLOBAL_SOURCE" "Global AGENTS"
for skill in $STABLE_SKILLS; do
  check_available "$SKILLS_DIR/$skill" "$REPO_DIR/skills/$skill" "Skill '$skill'"
done
python3 "$SCRIPT_DIR/agent_files.py" check "$REPO_DIR" "$AGENTS_DIR" || fail "agent preflight failed; no files were changed"

mkdir -p "$CODEX_DIR" "$SKILLS_DIR" "$AGENTS_DIR" || fail "could not create installation directories"

created=0
if [ ! -L "$GLOBAL_TARGET" ]; then
  ln -s "$GLOBAL_SOURCE" "$GLOBAL_TARGET" || fail "could not link Global AGENTS; installation may be partial"
  created=$((created + 1))
fi

for skill in $STABLE_SKILLS; do
  target="$SKILLS_DIR/$skill"
  if [ ! -L "$target" ]; then
    ln -s "$REPO_DIR/skills/$skill" "$target" || fail "could not link Skill '$skill'; installation may be partial"
    created=$((created + 1))
  fi
done

python3 "$SCRIPT_DIR/agent_files.py" sync "$REPO_DIR" "$AGENTS_DIR" || fail "agent installation failed; installation may be partial"

printf 'Installed Agent Engineering Kit support (%s new links).\n' "$created"
printf 'Global AGENTS: %s\n' "$GLOBAL_TARGET"
if [ -n "$STABLE_SKILLS" ]; then
  printf 'Legacy standalone Skills: %s\n' "$SKILLS_DIR"
else
  printf 'Skills are managed separately by the Codex plugin.\n'
fi
printf 'Stable Agents: %s\n' "$AGENTS_DIR"
printf 'Start a new Codex run to load updated guidance, Skills, and Agents.\n'
