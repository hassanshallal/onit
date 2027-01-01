#!/usr/bin/env bash
set -euo pipefail

: "${GH_TOKEN:?GH_TOKEN is required}"
: "${BLOOD_VERSION:?BLOOD_VERSION is required}"
: "${ACTION_PATH:?ACTION_PATH is required}"
: "${GITHUB_PATH:?GITHUB_PATH is required}"
: "${GITHUB_OUTPUT:?GITHUB_OUTPUT is required}"

case "$(uname -m)" in
  x86_64)        ARCH_PAT="x86_64|amd64" ;;
  aarch64|arm64) ARCH_PAT="aarch64|arm64" ;;
  *) echo "Unsupported arch: $(uname -m)" >&2; exit 1 ;;
esac

TAG="v${BLOOD_VERSION}"
API_URL="https://api.github.com/repos/anomalyco/blood/releases/tags/${TAG}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer ${GH_TOKEN}" \
  "${API_URL}" -o "${TMP_DIR}/release.json"

RESOLVER="${ACTION_PATH}/resolve_release_assets.py"
ARCHIVE_URL="$(python3 "$RESOLVER" --release-json "${TMP_DIR}/release.json" --arch-pattern "$ARCH_PAT" --kind archive)"
SUMS_URL="$(python3 "$RESOLVER" --release-json "${TMP_DIR}/release.json" --arch-pattern "$ARCH_PAT" --kind sums)"

test -n "$ARCHIVE_URL"
test -n "$SUMS_URL"

ARCHIVE_NAME="$(basename "$ARCHIVE_URL")"
curl -fsSL -H "Authorization: Bearer ${GH_TOKEN}" "$ARCHIVE_URL" -o "${TMP_DIR}/${ARCHIVE_NAME}"
curl -fsSL -H "Authorization: Bearer ${GH_TOKEN}" "$SUMS_URL" -o "${TMP_DIR}/SHA256SUMS"

grep -E "[[:space:]]\*?${ARCHIVE_NAME}\$" "${TMP_DIR}/SHA256SUMS" > "${TMP_DIR}/matched.sha256"
test -s "${TMP_DIR}/matched.sha256"
(cd "$TMP_DIR" && sha256sum -c matched.sha256)

SHA256="$(awk '{print $1}' "${TMP_DIR}/matched.sha256")"
BIN_DIR="$HOME/.blood/bin"
mkdir -p "$BIN_DIR"
tar -xzf "${TMP_DIR}/${ARCHIVE_NAME}" -C "$HOME/.blood"

echo "$BIN_DIR" >> "$GITHUB_PATH"
{
  echo "sha256=${SHA256}"
  echo "version=${BLOOD_VERSION}"
  echo "bin_dir=${BIN_DIR}"
} >> "$GITHUB_OUTPUT"
