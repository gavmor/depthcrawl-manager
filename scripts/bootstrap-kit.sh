#!/usr/bin/env bash
# Bootstrap the pinned cljn-cosmo prebuilt kit (host jank, kit src, C++ headers)
# into the shared cache (~/.cache/cljn-cosmo) and symlink ./.kit so `lein test`
# and `lein repl` work out of the box.
#
# Why this script exists in depthcrawl-manager (concrete cljn-cosmo v0.4.12 gap):
#   - `org.cljn-cosmo/lein-cosmo` is not yet published to Clojars, and
#   - `lein cosmo` has no kit-only fetch/bootstrap subcommand (only `lein cosmo
#     build`, which also runs a full APE cross-compile).
# Once cljn-cosmo exposes its locked installer as a kit-only bootstrap command,
# this bridge script should be removed in favor of the kit-owned bootstrap.
#
# Pure bash (no Python), verified against committed per-host SHA-256 pins.
# Uses flock on $CACHE_DIR/locks/<sha>.lock to serialize concurrent runs of
# this script, plus `mv -T` so a concurrent kit install cannot cause staging
# to be nested inside an existing $TARGET_DIR.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_EDN="$REPO_ROOT/app.edn"

if [[ ! -f "$APP_EDN" ]]; then
  echo "error: app.edn not found at $APP_EDN" >&2
  exit 1
fi

KIT_VERSION="$(grep -o ':kit/version "[^"]*"' "$APP_EDN" | head -1 | cut -d'"' -f2)"
if [[ -z "$KIT_VERSION" ]]; then
  echo "error: could not parse :kit/version from $APP_EDN" >&2
  exit 1
fi

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) ARCH="x86_64" ;;
  arm64|aarch64) ARCH="aarch64" ;;
esac
HOST="${OS}-${ARCH}"

# Committed expected per-host SHA-256 checksums for pinned kit releases.
# Never trust a checksum fetched from the same mutable GitHub release as the tarball.
pinned_sha256_for() {
  case "$1:$2" in
    0.4.12:linux-x86_64)
      echo "cb6321d65c91aa3f54c3d43849e421e48b744e36bda5e8874dbd86c73b64f546"
      ;;
    *)
      echo ""
      ;;
  esac
}

EXPECTED_SHA="$(pinned_sha256_for "$KIT_VERSION" "$HOST")"
if [[ -z "$EXPECTED_SHA" ]]; then
  echo "error: no committed SHA-256 pin for cljn-cosmo kit v${KIT_VERSION} (${HOST}) in scripts/bootstrap-kit.sh" >&2
  echo "       add the verified SHA-256 to pinned_sha256_for when bumping :kit/version or adding a host." >&2
  exit 1
fi

CACHE_DIR="${CLJN_COSMO_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/cljn-cosmo}"
KITS_VER_DIR="$CACHE_DIR/kits/$KIT_VERSION"
LOCKS_DIR="$CACHE_DIR/locks"
TARGET_DIR="$KITS_VER_DIR/${HOST}-${EXPECTED_SHA:0:12}"

is_verified_kit() {
  [[ -d "$1" && -f "$1/.verified" && -x "$1/.toolchain/host-jank/usr/local/bin/jank" ]] \
    && grep -qi "\"$EXPECTED_SHA\"" "$1/.verified"
}

if is_verified_kit "$TARGET_DIR"; then
  KIT_DIR="$TARGET_DIR"
else
  mkdir -p "$LOCKS_DIR" "$KITS_VER_DIR"
  LOCK_FILE="$LOCKS_DIR/${EXPECTED_SHA}.lock"

  # Serialize concurrent runs of this script with flock; `mv -T` below also
  # prevents nesting if a concurrent kit install creates $TARGET_DIR first.
  (
    flock -x 9
    if is_verified_kit "$TARGET_DIR"; then
      exit 0
    fi

    echo "Bootstrapping cljn-cosmo kit v${KIT_VERSION} (${HOST})..." >&2
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT

    ARCHIVE_NAME="cljn-cosmo-kit-${KIT_VERSION}-${HOST}.tar.gz"
    ARCHIVE_URL="https://github.com/gavmor/cljn-cosmo/releases/download/v${KIT_VERSION}/${ARCHIVE_NAME}"
    ARCHIVE_PATH="$TMP_DIR/$ARCHIVE_NAME"

    if command -v curl >/dev/null 2>&1; then
      curl -fsSL --retry 3 "$ARCHIVE_URL" -o "$ARCHIVE_PATH" || true
    fi
    if [[ ! -s "$ARCHIVE_PATH" ]] && command -v gh >/dev/null 2>&1; then
      gh release download "v${KIT_VERSION}" -R gavmor/cljn-cosmo \
        --pattern "$ARCHIVE_NAME" --dir "$TMP_DIR" --clobber
    fi
    if [[ ! -s "$ARCHIVE_PATH" ]]; then
      echo "error: failed to download $ARCHIVE_NAME from $ARCHIVE_URL" >&2
      exit 1
    fi

    ACTUAL_SHA="$(sha256sum "$ARCHIVE_PATH" | awk '{print tolower($1)}')"
    if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
      echo "error: SHA-256 mismatch for $ARCHIVE_NAME: expected $EXPECTED_SHA, got $ACTUAL_SHA" >&2
      exit 1
    fi

    UNPACK_DIR="$TMP_DIR/unpacked"
    mkdir -p "$UNPACK_DIR"
    tar -xzf "$ARCHIVE_PATH" -C "$UNPACK_DIR" --no-same-owner --no-same-permissions

    SRC_DIR="$UNPACK_DIR"
    if [[ -d "$UNPACK_DIR/kit" ]]; then
      SRC_DIR="$UNPACK_DIR/kit"
    fi

    STAGE_DIR="$KITS_VER_DIR/.installing-$$"
    rm -rf "$STAGE_DIR"
    mv "$SRC_DIR" "$STAGE_DIR"
    printf '{"kit_version":"%s","host":"%s","sha256":"%s","url":"%s"}\n' \
      "$KIT_VERSION" "$HOST" "$EXPECTED_SHA" "$ARCHIVE_URL" > "$STAGE_DIR/.verified"

    # Never remove an already-verified target dir; only clean unverified leftovers.
    if [[ -e "$TARGET_DIR" ]]; then
      if is_verified_kit "$TARGET_DIR"; then
        rm -rf "$STAGE_DIR"
        exit 0
      fi
      STALE_DIR="$KITS_VER_DIR/.stale-$$"
      mv "$TARGET_DIR" "$STALE_DIR"
      rm -rf "$STALE_DIR"
    fi

    if ! mv -T "$STAGE_DIR" "$TARGET_DIR" 2>/dev/null; then
      rm -rf "$STAGE_DIR"
      if is_verified_kit "$TARGET_DIR"; then
        exit 0
      fi
      echo "error: failed to publish kit into $TARGET_DIR" >&2
      exit 1
    fi
    echo "Cached kit at $TARGET_DIR" >&2
  ) 9>"$LOCK_FILE"

  KIT_DIR="$TARGET_DIR"
fi

# Atomic symlink update (ln -sfn is not atomic on all filesystems; mv -Tf on same dir is).
LINK_TMP="$REPO_ROOT/.kit.tmp.$$"
ln -s "$KIT_DIR" "$LINK_TMP"
mv -Tf "$LINK_TMP" "$REPO_ROOT/.kit"
JANK_BIN="$KIT_DIR/.toolchain/host-jank/usr/local/bin/jank"

if [[ "${1:-}" == "--print-env" ]]; then
  printf 'export KIT_DIR=%q\n' "$KIT_DIR"
  printf 'export JANK_BIN=%q\n' "$JANK_BIN"
  printf 'export CPLUS_INCLUDE_PATH=%q\n' "$KIT_DIR/cpp${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}"
else
  echo "KIT_DIR=$KIT_DIR"
  echo "JANK_BIN=$JANK_BIN"
fi
