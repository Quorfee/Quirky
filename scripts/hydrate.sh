#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="${1:-}"
ENGINE="${2:-Godot 4}"
TARGET="${3:-Desktop}"

if [[ -z "$PROJECT_NAME" ]]; then
  echo "Usage: ./scripts/hydrate.sh "Project Name" ["Godot 4"] ["Desktop"]"
  exit 1
fi

SLUG="$(echo "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-|-$//g')"

sed -i.bak   -e "s/UNSET_PROJECT_NAME/${PROJECT_NAME}/g"   -e "s/unset-project-slug/${SLUG}/g"   -e "s/"engine": "Godot 4"/"engine": "${ENGINE}"/g"   -e "s/"targetPlatform": "UNSET"/"targetPlatform": "${TARGET}"/g"   -e "s/"status": "pending"/"status": "complete"/g"   template.manifest.json && rm -f template.manifest.json.bak

echo "Hydrated template.manifest.json for '${PROJECT_NAME}' (${SLUG}) using ${ENGINE}."
