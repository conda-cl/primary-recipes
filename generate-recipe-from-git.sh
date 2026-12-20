#!/usr/bin/env bash
# generate-recipe-from-git.sh - scaffold recipes/<name>/recipe.yaml from a git repo
# Usage: ./generate-recipe-from-git.sh <package-name> <repo-url> [ref]
set -euo pipefail

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  echo "Usage: $0 <package-name> <repo-url> [ref]" >&2
  exit 2
fi

PKG_NAME="$1"
REPO_URL="$2"
REF="${3:-}"

pixi run sbcl --noinform --non-interactive \
  --no-sysinit --no-userinit \
  --eval '(require :asdf)' \
  --eval '(asdf:load-system "rattler-recipe-manager")' \
  --eval "(rattler-recipe-manager:generate-recipe \"$PKG_NAME\" \"$REPO_URL\" :ref \"$REF\")"'' \
  --end-toplevel-options "$@"
