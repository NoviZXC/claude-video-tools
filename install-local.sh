#!/usr/bin/env bash
# install-local.sh: copy the committed skill into Claude Code's personal skills folder.
# Installs HEAD only, so the installed copy always matches a commit.
# Usage: ./install-local.sh        (override the target with WATCH_SKILL_DIR)
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
DEST="${WATCH_SKILL_DIR:-$HOME/.claude/skills/watch}"

if [[ -n "$(git status --porcelain -- skills/watch)" ]]; then
  echo "error: skills/watch has uncommitted changes; commit them first" >&2
  exit 1
fi
if [[ "$DEST" != /* ]]; then
  echo "error: WATCH_SKILL_DIR must be an absolute path" >&2
  exit 1
fi
# rsync --delete below: only ever replace a copy this script made. INSTALLED_COMMIT marks one.
if [[ -L "$DEST" ]] || [[ -e "$DEST" && ! -f "$DEST/INSTALLED_COMMIT" ]]; then
  echo "error: $DEST was not created by this script; move it away first" >&2
  exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
git archive HEAD:skills/watch | tar -x -C "$STAGE"
git log -1 --format='%H %cs' > "$STAGE/INSTALLED_COMMIT"
mkdir -p "$DEST"
rsync -a --delete "$STAGE/" "$DEST/"
echo "installed $(cut -c1-7 "$DEST/INSTALLED_COMMIT") -> $DEST"
