#!/bin/sh
set -eu

REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$REPO_DIR"
for script in scripts/install.sh scripts/update.sh scripts/doctor.sh templates/project/verify.sh verify.sh; do
  sh -n "$script"
done
python3 -B -m unittest discover -s tests -v
git diff --check
printf 'Source verification passed. Plugin installation and runtime discovery are separate checks.\n'
