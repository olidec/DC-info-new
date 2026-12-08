#!/bin/bash
# ─────────────────────────────────────────────────────────────────────────────
# push-file.sh — replace ONE file in every student lab repository
#
# Use it to send a corrected version of a file you provided (e.g. a fixed
# check script). Never use it for files that students edit themselves:
# their version would be overwritten.
#
# Usage:
#   ./push-file.sh labs/lab00/check_setup.py lab00/check_setup.py
#                                         dry run: shows what would happen
#   ./push-file.sh labs/lab00/check_setup.py lab00/check_setup.py --apply
#                                         asks for confirmation, then pushes
#   ... --apply --repo cs-lab-2627-anna   only one repository
#
#   1st argument: the new file on your computer
#   2nd argument: where it goes inside the student repositories
#
# Repositories whose file is already identical are skipped.
# Needs: git, and the GitHub CLI (gh) logged in. Written for bash 3.2.
# ─────────────────────────────────────────────────────────────────────────────

set -u

ORG="gymmu-DC-CS"
PREFIX="cs-lab-2627-"

# ── Arguments ────────────────────────────────────────────────────────────────
SRC=""
DEST=""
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
      sed -n '2,22p' "$0"; exit 0 ;;
    -*)
      echo "Error: unknown option $1"; exit 1 ;;
    *)
      if [ -z "$SRC" ]; then SRC="$1"
      elif [ -z "$DEST" ]; then DEST="$1"
      else echo "Error: too many arguments."; exit 1
      fi ;;
  esac
  shift
done

if [ -z "$SRC" ] || [ -z "$DEST" ]; then
  echo "Usage: $0 local/file path/in/repo [--apply] [--repo NAME]"
  exit 1
fi
if [ ! -f "$SRC" ]; then
  echo "Error: file '$SRC' not found."
  exit 1
fi
DEST="${DEST#/}"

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

# Git's fingerprint of the new file, to compare with the students' version
NEW_SHA=$(git hash-object "$SRC")

# ── Repository list ──────────────────────────────────────────────────────────
WORK=$(mktemp -d "${TMPDIR:-/tmp}/push-file.XXXXXX")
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

if [ "$(grep -c . "$REPO_LIST")" -eq 0 ]; then
  echo "No repositories matching '${PREFIX}*' found in $ORG."
  exit 1
fi

# ── Plan ─────────────────────────────────────────────────────────────────────
echo "New file:  $SRC"
echo "Target:    $DEST"
echo
echo "Checking repositories in $ORG …"

TODO_LIST="$WORK/todo.txt"
: > "$TODO_LIST"
SKIP=0
while read -r repo; do
  [ -n "$repo" ] || continue
  old_sha=$(gh api "repos/$ORG/$repo/contents/$DEST" --jq '.sha' </dev/null 2>/dev/null)
  if [ "$old_sha" = "$NEW_SHA" ]; then
    echo "  skip     $repo  (already up to date)"
    SKIP=$((SKIP + 1))
  elif [ -z "$old_sha" ]; then
    echo "  add      $repo  (file does not exist yet)"
    echo "$repo" >> "$TODO_LIST"
  else
    echo "  replace  $repo"
    echo "$repo" >> "$TODO_LIST"
  fi
done < "$REPO_LIST"

TODO=$(grep -c . "$TODO_LIST")
echo
echo "$TODO to update, $SKIP already up to date."
[ "$TODO" -gt 0 ] || exit 0

if [ "$APPLY" -eq 0 ]; then
  echo
  echo "Dry run: nothing was changed. Run again with --apply to push."
  exit 0
fi

# ── Confirmation ─────────────────────────────────────────────────────────────
NAME=$(basename "$DEST")
echo
printf "Type '%s' to replace it in %s repositories: " "$NAME" "$TODO"
read -r answer
if [ "$answer" != "$NAME" ]; then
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

  mkdir -p "$(dirname "$dest/$DEST")"
  cp "$SRC" "$dest/$DEST"

  if git -C "$dest" diff --quiet -- "$DEST" && git -C "$dest" ls-files --error-unmatch "$DEST" >/dev/null 2>&1; then
    echo "already up to date"
  elif git -C "$dest" add "$DEST" \
     && git -C "$dest" commit -q -m "Update $DEST" \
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
echo "Done: $OK updated, $FAIL failed, $SKIP skipped."
if [ "$FAIL" -gt 0 ]; then
  echo "Failed:$FAILED_LIST"
  echo "Run the script again to retry; repositories that are up to date are skipped."
  exit 1
fi