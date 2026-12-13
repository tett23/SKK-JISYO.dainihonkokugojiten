#!/usr/bin/env bash
# Usage: bash docs-only.sh <event> <base-sha> <head-sha>.
# Prints true only for a non-empty, known documentation-only change.
set -u

event=${1-}
base=${2-}
head=${3-}

build_required() {
  printf 'false\n'
  exit 0
}

if [[ ! "$base" =~ ^[0-9a-f]{40}$ || ! "$head" =~ ^[0-9a-f]{40}$ ]]; then
  build_required
fi

case "$event" in
  pull_request)
    base=$(git merge-base "$base" "$head" 2>/dev/null) || build_required
    ;;
  push)
    [[ ${GITHUB_REF-} == refs/heads/* ]] || build_required
    ;;
  *) build_required ;;
esac

paths=$(mktemp) || build_required
trap 'rm -f "$paths"' EXIT
git diff --no-renames --name-only -z "$base" "$head" -- > "$paths" 2>/dev/null || build_required
[[ -s "$paths" ]] || build_required

while IFS= read -r -d '' path; do
  case "$path" in
    README|README.md|README.rst|README.adoc|README.txt|CONTRIBUTING|CONTRIBUTING.md|CONTRIBUTING.rst|CONTRIBUTING.adoc|CONTRIBUTING.txt)
      continue ;;
  esac
  if [[ "$path" =~ ^docs/([^/]+/)?(adr|audit|audits|benchmark|benchmarks|research)/.*\.md$ ||
        "$path" =~ ^docs/([^/]+/)?(specifications|roadmap|glossary)\.md$ ]]; then
    continue
  fi
  build_required
done < "$paths"

printf 'true\n'
