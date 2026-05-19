#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/bump-version.sh bump major
#   ./scripts/bump-version.sh bump minor
#   ./scripts/bump-version.sh bump patch
#
# Shorthand also works:
#   ./scripts/bump-version.sh major
#   ./scripts/bump-version.sh minor
#   ./scripts/bump-version.sh patch

PBXPROJ="Local Loop.xcodeproj/project.pbxproj"

read_setting_from_project() {
  local key=$1
  awk -F' = ' -v key="$key" '$1 ~ "^[[:space:]]*" key "$" { gsub(/;/, "", $2); print $2; exit }' "$PBXPROJ"
}

current_marketing_version() {
  read_setting_from_project "MARKETING_VERSION"
}

current_build_version() {
  read_setting_from_project "CURRENT_PROJECT_VERSION"
}

usage() {
  cat <<'EOF'
Usage:
  ./scripts/bump-version.sh bump <major|minor|patch>
  ./scripts/bump-version.sh <major|minor|patch>
EOF
}

update_setting_in_project() {
  local key=$1
  local value=$2
  KEY="$key" VALUE="$value" perl -i -pe 's/(\b\Q$ENV{KEY}\E\s*=\s*)[^;]+;/${1}$ENV{VALUE};/g' "$PBXPROJ"
}

if [[ ! -f "$PBXPROJ" ]]; then
  echo "Error: run from the repository root (missing $PBXPROJ)."
  exit 1
fi

level=""
if [[ $# -eq 2 && "$1" == "bump" ]]; then
  level="$2"
elif [[ $# -eq 1 ]]; then
  level="$1"
else
  usage
  exit 1
fi

case "$level" in
  major|minor|patch)
    ;;
  *)
    usage
    exit 1
    ;;
esac

current_version="$(current_marketing_version)"
if [[ -z "$current_version" ]]; then
  echo "Error: could not read current MARKETING_VERSION from project settings."
  exit 1
fi

if [[ "$current_version" =~ ^([0-9]+)\.([0-9]+)(\.([0-9]+))?$ ]]; then
  major="${BASH_REMATCH[1]}"
  minor="${BASH_REMATCH[2]}"
  patch="${BASH_REMATCH[4]:-0}"
else
  echo "Error: current MARKETING_VERSION '$current_version' is not semver-like (x.y or x.y.z)."
  exit 1
fi

case "$level" in
  major)
    major=$((major + 1))
    minor=0
    patch=0
    ;;
  minor)
    minor=$((minor + 1))
    patch=0
    ;;
  patch)
    patch=$((patch + 1))
    ;;
esac

new_version="${major}.${minor}.${patch}"

current_build="$(current_build_version)"
if [[ ! "$current_build" =~ ^[0-9]+$ ]]; then
  echo "Error: current CURRENT_PROJECT_VERSION '$current_build' is not numeric."
  exit 1
fi

new_build=$((current_build + 1))

update_setting_in_project "MARKETING_VERSION" "$new_version"
update_setting_in_project "CURRENT_PROJECT_VERSION" "$new_build"

echo "Marketing version: $(current_marketing_version)"
echo "Build version: $(current_build_version)"
