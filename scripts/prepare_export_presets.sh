#!/usr/bin/env bash
set -euo pipefail

# Generates gitignored game/export_presets.cfg from game/export_presets.cfg.template
# with explicit version metadata and zero committed signing secrets.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_FILE="${ROOT_DIR}/game/export_presets.cfg.template"
OUTPUT_FILE="${ROOT_DIR}/game/export_presets.cfg"

VERSION_NAME="0.1.0"
VERSION_CODE="1"
CHECK_ONLY="false"

usage() {
  cat <<'EOF'
Usage: ./scripts/prepare_export_presets.sh [options]

Options:
  --version-name <semver>  Display version name (default: 0.1.0)
  --version-code <int>     Positive integer Android versionCode / Windows build number (default: 1)
  --check                  Validate template structure and ensure no secrets are embedded
  -h, --help               Show this help text
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version-name)
      VERSION_NAME="${2:-}"
      shift 2
      ;;
    --version-code)
      VERSION_CODE="${2:-}"
      shift 2
      ;;
    --check)
      CHECK_ONLY="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ ! -f "${TEMPLATE_FILE}" ]]; then
  echo "ERROR: Missing template file: ${TEMPLATE_FILE}" >&2
  exit 1
fi

if [[ ! "${VERSION_CODE}" =~ ^[1-9][0-9]*$ ]]; then
  echo "ERROR: --version-code must be a positive integer (got '${VERSION_CODE}')" >&2
  exit 1
fi

# Validate template integrity
for required in 'name="Windows Desktop"' 'name="Android (APK)"' 'name="Android (Google Play AAB)"' 'package/unique_name="com.quorfee.quirky"'; do
  if ! grep -Fq "${required}" "${TEMPLATE_FILE}"; then
    echo "ERROR: Template missing required entry: ${required}" >&2
    exit 1
  fi
done

# Guard against accidentally committing signing credentials in the template
if grep -Eq 'keystore/(debug|release)_password[[:space:]]*=[[:space:]]*"[^"]+' "${TEMPLATE_FILE}"; then
  echo "ERROR: Hardcoded keystore password detected in ${TEMPLATE_FILE}!" >&2
  exit 1
fi

if [[ "${CHECK_ONLY}" == "true" ]]; then
  echo "OK: ${TEMPLATE_FILE} passed structure and secret-hygiene checks."
  exit 0
fi

# Strip optional leading 'v' and pre-release suffix to construct numeric Windows quad version (X.Y.Z.BUILD)
CLEAN_SEMVER="${VERSION_NAME#v}"
BASE_SEMVER="${CLEAN_SEMVER%%-*}"
IFS='.' read -r V_MAJOR V_MINOR V_PATCH _ <<< "${BASE_SEMVER}.0.0"
V_MAJOR="${V_MAJOR:-0}"
V_MINOR="${V_MINOR:-1}"
V_PATCH="${V_PATCH:-0}"
if [[ ! "${V_MAJOR}" =~ ^[0-9]+$ || ! "${V_MINOR}" =~ ^[0-9]+$ || ! "${V_PATCH}" =~ ^[0-9]+$ ]]; then
  echo "ERROR: --version-name must start with numeric Major.Minor.Patch (got '${VERSION_NAME}')" >&2
  exit 1
fi
VERSION_QUAD="${V_MAJOR}.${V_MINOR}.${V_PATCH}.${VERSION_CODE}"

sed \
  -e "s|__VERSION_NAME__|${CLEAN_SEMVER}|g" \
  -e "s|__VERSION_CODE__|${VERSION_CODE}|g" \
  -e "s|__VERSION_QUAD__|${VERSION_QUAD}|g" \
  "${TEMPLATE_FILE}" > "${OUTPUT_FILE}"

echo "Generated ${OUTPUT_FILE} (versionName=${CLEAN_SEMVER}, versionCode=${VERSION_CODE}, windowsQuad=${VERSION_QUAD})."
