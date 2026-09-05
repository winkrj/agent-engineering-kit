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
KIT_VERSION=0.2.0
REQUIRED_FILES="README.md AGENTS.md CHANGELOG.md .codex/agents/reviewer.toml .codex/agents/explorer.toml docs/PROJECT_DESIGN.md docs/principles.md docs/development-workflow.md docs/experiments/README.md global/AGENTS.md skills/implement/SKILL.md skills/review/SKILL.md skills/bootstrap-project/SKILL.md templates/project/AGENTS.md templates/project/PROJECT_CONTEXT.md templates/project/verify.sh scripts/install.sh scripts/update.sh scripts/doctor.sh experimental/README.md"
errors=0

pass() { printf '[PASS] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1" >&2; errors=$((errors + 1)); }

check_link() {
  target=$1
  source=$2
  label=$3

  if [ -L "$target" ]; then
    if [ ! -e "$target" ]; then
      fail "$label is a broken link: $target -> $(readlink "$target")"
    elif [ "$(readlink "$target")" = "$source" ]; then
      pass "$label is linked to this repository"
    else
      fail "$label points elsewhere: $target -> $(readlink "$target")"
    fi
  elif [ -e "$target" ]; then
    fail "$label exists but is not managed by this Kit: $target"
  else
    fail "$label is not installed: $target"
  fi
}

check_agent_config() {
  source=$1
  label=$2

  if grep -Eq '^name[[:space:]]*=' "$source" &&
    grep -Eq '^description[[:space:]]*=' "$source" &&
    grep -Eq '^developer_instructions[[:space:]]*=' "$source" &&
    grep -Eq '^sandbox_mode[[:space:]]*=[[:space:]]*"read-only"' "$source"; then
    pass "$label has required fields and read-only sandbox"
  else
    fail "$label is missing a required field or read-only sandbox: $source"
  fi
}

printf 'Agent Engineering Kit companion support doctor\n'
printf 'Repository: %s\n' "$REPO_DIR"
printf 'Kit version: %s\n' "$KIT_VERSION"

if command -v codex >/dev/null 2>&1; then
  pass "codex command: $(command -v codex)"
else
  fail "codex command not found in PATH"
fi

if [ -d "$CODEX_DIR" ]; then
  pass "Codex home exists: $CODEX_DIR"
else
  fail "Codex home is missing: $CODEX_DIR"
fi

missing=0
for file in $REQUIRED_FILES; do
  if [ ! -f "$REPO_DIR/$file" ]; then
    fail "missing repository file: $file"
    missing=$((missing + 1))
  fi
done
[ "$missing" -ne 0 ] || pass "all required repository files exist"

check_link "$GLOBAL_TARGET" "$GLOBAL_SOURCE" "Global AGENTS"
for skill in $STABLE_SKILLS; do
  check_link "$SKILLS_DIR/$skill" "$REPO_DIR/skills/$skill" "Skill '$skill'"
done
for agent in $STABLE_AGENTS; do
  check_agent_config "$REPO_DIR/.codex/agents/$agent.toml" "Agent '$agent' config"
done
python3 "$SCRIPT_DIR/agent_files.py" doctor "$REPO_DIR" "$AGENTS_DIR" || fail "custom-agent copies are missing, stale, or locally modified"

if git -C "$REPO_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  revision=$(git -C "$REPO_DIR" rev-parse --short HEAD 2>/dev/null || printf 'uncommitted-bootstrap')
  pass "Git repository revision: $revision"
else
  fail "repository is not a Git work tree"
fi

if [ "$errors" -ne 0 ]; then
  printf 'Doctor found %s problem(s).\n' "$errors" >&2
  exit 1
fi

printf 'Doctor found no problems.\n'
printf 'This checks companion links and config, not plugin discovery or runtime sandbox behavior.\n'
