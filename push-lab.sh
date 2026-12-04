#!/bin/bash
# ─────────────────────────────────────────────────────────────────────────────
# push-lab.sh — add a new lab folder to every student lab repository
#
# Usage:
#   ./push-lab.sh labs/lab01                  dry run: shows what would happen
#   ./push-lab.sh labs/lab01 --apply          asks for confirmation, then pushes
#   ./push-lab.sh labs/lab01 --apply --repo cs-lab-2627-anna
#                                             only one repository (e.g. a late joiner)
#
# What it does for each repository cs-lab-2627-*:
#   - skips it if the lab folder already exists (student work is never overwritten)
#   - otherwise makes a temporary shallow clone, copies the lab folder in,
#     commits "Add <lab>", pushes, and deletes the temporary clone
#
# Needs: git, and the GitHub CLI (gh) logged in with access to the organization.
# Written for bash 3.2 (macOS default).
# ─────────────────────────────────────────────────────────────────────────────

set -u

ORG="gymmu-DC-CS"
PREFIX="cs-lab-2627-"

# ── Arguments ────────────────────────────────────────────────────────────────
LAB_DIR=""
APPLY=0
ONLY_REPO=""

while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --repo)
      shift
      [ $# -gt 0 ] || { echo "Error: --repo needs a repository name."; exit 1; }
      ONLY_REPO="$1" ;;
    -h|--help)
      sed -n '2,18p' "$0"; exit 0 ;;
    -*)
      echo "Error: unknown option $1"; exit 1 ;;
    *)
      LAB_DIR="$1" ;;
  esac
  shift
done

if [ -z "$LAB_DIR" ]; then
  echo "Usage: $0 path/to/labXX [--apply] [--repo NAME]"
  exit 1
fi

# Remove a trailing slash, so that cp copies the folder itself
LAB_DIR="${LAB_DIR%/}"

if [ ! -d "$LAB_DIR" ]; then
  echo "Error: folder '$LAB_DIR' not found."
  exit 1
fi

LAB_NAME=$(basename "$LAB_DIR")

# ── Checks ───────────────────────────────────────────────────────────────────
for tool in git gh; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Error: '$tool' is not installed."
    exit 1
  fi
done

if ! gh auth status >/dev/null 2>&1; then
  echo "Error: gh is not logged in. Run 'gh auth login' first."
  exit 1
fi

# ── Repository list ──────────────────────────────────────────────────────────
WORK=$(mktemp -d "${TMPDIR:-/tmp}/push-lab.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
REPO_LIST="$WORK/repos.txt"

if [ -n "$ONLY_REPO" ]; then
  echo "$ONLY_REPO" > "$REPO_LIST"
else
  if ! gh repo list "$ORG" --limit 500 --json name --jq '.[].name' > "$WORK/all.txt"; then
    echo "Error: could not list the repositories of $ORG."
    exit 1
  fi
  grep "^${PREFIX}" "$WORK/all.txt" | sort > "$REPO_LIST"
fi

REPO_COUNT=$(grep -c . "$REPO_LIST")
if [ "$REPO_COUNT" -eq 0 ]; then
  echo "No repositories matching '${PREFIX}*' found in $ORG."
  exit 1
fi

# ── Plan ─────────────────────────────────────────────────────────────────────
echo "Lab folder:   $LAB_DIR  →  $LAB_NAME/"
echo "Files:"
( cd "$LAB_DIR" && find . -type f ! -name '.DS_Store' | sed 's|^\./|    |' | sort )
echo
echo "Checking $REPO_COUNT repositories in $ORG …"

TODO_LIST="$WORK/todo.txt"
: > "$TODO_LIST"
SKIP=0
while read -r repo; do
  [ -n "$repo" ] || continue
  if gh api "repos/$ORG/$repo/contents/$LAB_NAME" --silent </dev/null >/dev/null 2>&1; then
    echo "  skip   $repo  (already has $LAB_NAME)"
    SKIP=$((SKIP + 1))
  else
    echo "  add    $repo"
    echo "$repo" >> "$TODO_LIST"
  fi
done < "$REPO_LIST"

TODO=$(grep -c . "$TODO_LIST")
echo
echo "$TODO to update, $SKIP already up to date."

if [ "$TODO" -eq 0 ]; then
  exit 0
fi

if [ "$APPLY" -eq 0 ]; then
  echo
  echo "Dry run: nothing was changed. Run again with --apply to push."
  exit 0
fi

# ── Confirmation ─────────────────────────────────────────────────────────────
echo
printf "Type '%s' to push it to %s repositories: " "$LAB_NAME" "$TODO"
read -r answer
if [ "$answer" != "$LAB_NAME" ]; then
  echo "Cancelled. Nothing was changed."
  exit 1
fi

# ── Push ─────────────────────────────────────────────────────────────────────
OK=0
FAIL=0
FAILED_LIST=""

while read -r repo; do
  [ -n "$repo" ] || continue
  dest="$WORK/$repo"
  printf "  %-30s " "$repo"

  if ! gh repo clone "$ORG/$repo" "$dest" -- --depth 1 --quiet </dev/null >/dev/null 2>&1; then
    echo "FAILED (clone)"
    FAIL=$((FAIL + 1)); FAILED_LIST="$FAILED_LIST $repo"
    continue
  fi

  # The student may have created the folder after the check above
  if [ -e "$dest/$LAB_NAME" ]; then
    echo "skipped (folder appeared meanwhile)"
    rm -rf "$dest"
    continue
  fi

  cp -R "$LAB_DIR" "$dest/$LAB_NAME"
  find "$dest/$LAB_NAME" -name '.DS_Store' -delete

  if git -C "$dest" add "$LAB_NAME" \
     && git -C "$dest" commit -q -m "Add $LAB_NAME" \
     && git -C "$dest" push -q </dev/null >/dev/null 2>&1; then
    echo "ok"
    OK=$((OK + 1))
  else
    echo "FAILED (commit/push)"
    FAIL=$((FAIL + 1)); FAILED_LIST="$FAILED_LIST $repo"
  fi
  rm -rf "$dest"
done < "$TODO_LIST"

# ── Summary ──────────────────────────────────────────────────────────────────
echo
echo "Done: $OK pushed, $FAIL failed, $SKIP skipped."
if [ "$FAIL" -gt 0 ]; then
  echo "Failed:$FAILED_LIST"
  echo "Run the script again to retry; repositories that already have $LAB_NAME are skipped."
  exit 1
fi