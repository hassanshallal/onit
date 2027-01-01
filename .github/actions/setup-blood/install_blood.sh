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
EXTRACT_DIR="${TMP_DIR}/extracted"
mkdir -p "$BIN_DIR" "$EXTRACT_DIR"

case "$ARCHIVE_NAME" in
  *.tar.gz|*.tgz)
    tar -xzf "${TMP_DIR}/${ARCHIVE_NAME}" -C "$EXTRACT_DIR"
    ;;
  *.tar.xz)
    tar -xJf "${TMP_DIR}/${ARCHIVE_NAME}" -C "$EXTRACT_DIR"
    ;;
  *.tar.zst)
    tar --zstd -xf "${TMP_DIR}/${ARCHIVE_NAME}" -C "$EXTRACT_DIR"
    ;;
  *.zip)
    if ! command -v unzip >/dev/null 2>&1; then
      echo "unzip is required to extract ${ARCHIVE_NAME}" >&2
      exit 1
    fi
    unzip -q "${TMP_DIR}/${ARCHIVE_NAME}" -d "$EXTRACT_DIR"
    ;;
  *)
    echo "Unsupported archive format: $ARCHIVE_NAME" >&2
    exit 1
    ;;
esac

BLOOD_BIN="$(find "$EXTRACT_DIR" -type f -name 'blood' -perm -u+x | head -n 1)"
if [ -z "$BLOOD_BIN" ]; then
  BLOOD_BIN="$(find "$EXTRACT_DIR" -type f -name 'blood' | head -n 1)"
fi
if [ -z "$BLOOD_BIN" ]; then
  echo "Could not locate blood binary in ${ARCHIVE_NAME}" >&2
  find "$EXTRACT_DIR" -maxdepth 3 >&2 || true
  exit 1
fi

install -m 0755 "$BLOOD_BIN" "${BIN_DIR}/blood"
test -x "${BIN_DIR}/blood"

echo "$BIN_DIR" >> "$GITHUB_PATH"
{
  echo "sha256=${SHA256}"
  echo "version=${BLOOD_VERSION}"
  echo "bin_dir=${BIN_DIR}"
} >> "$GITHUB_OUTPUT"
