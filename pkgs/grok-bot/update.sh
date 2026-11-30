#!/usr/bin/env bash
# Bump grok-bot to the current stable release.
# Usage: ./update.sh [<version>]
#   Without args: pin whatever the stable feed is publishing.
#   With a version: same, but refuse if the feed is not that version.
# The .deb URL is commit-addressed, so older versions cannot be selected
# from the feed. Electron major is not detected here; see default.nix.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

PKG="grok-bot"
FEED="https://api2.cursor.sh/updates/api/download/stable"

if [ $# -gt 1 ]; then
    echo "Usage: $0 [<version>]" >&2
    exit 2
fi

x64_json=$(curl -fsSL "$FEED/linux-x64/sand")
arm_json=$(curl -fsSL "$FEED/linux-arm64/sand")

VERSION=$(jq -er '.version' <<<"$x64_json")
COMMIT=$(jq -er '.commitSha' <<<"$x64_json")
ARM_VERSION=$(jq -er '.version' <<<"$arm_json")
ARM_COMMIT=$(jq -er '.commitSha' <<<"$arm_json")
X64_URL=$(jq -er '.debUrl' <<<"$x64_json")
ARM_URL=$(jq -er '.debUrl' <<<"$arm_json")

if [ "$VERSION" != "$ARM_VERSION" ] || [ "$COMMIT" != "$ARM_COMMIT" ]; then
    echo "x64 ($VERSION $COMMIT) and arm64 ($ARM_VERSION $ARM_COMMIT) feeds disagree" >&2
    exit 1
fi

if [ $# -eq 1 ] && [ "$1" != "$VERSION" ]; then
    echo "Stable feed is ${VERSION} (${COMMIT})." >&2
    echo "${PKG} URLs are commit-addressed, so only that version can be pinned." >&2
    echo "Usage: $0 [${VERSION}]" >&2
    exit 1
fi

read_attr() {
    sed -n "s/^  $1 = \"\\(.*\\)\";$/\\1/p" default.nix | head -n1
}

current_version=$(read_attr version)
current_commit=$(read_attr commitSha)

if [ -z "$current_version" ] || [ -z "$current_commit" ]; then
    echo "Could not read version/commitSha from default.nix" >&2
    exit 1
fi

if [ "$VERSION" = "$current_version" ] && [ "$COMMIT" = "$current_commit" ]; then
    echo "✅ ${PKG} already at ${VERSION} (${COMMIT})"
    exit 0
fi

echo "${current_version} (${current_commit}) -> ${VERSION} (${COMMIT})"

HASH_X64=$(nix hash file --type sha256 --sri <(curl -fsSL "$X64_URL"))
HASH_ARM=$(nix hash file --type sha256 --sri <(curl -fsSL "$ARM_URL"))

sed -i \
    -e "s|^  version = \".*\";$|  version = \"${VERSION}\";|" \
    -e "s|^  commitSha = \".*\";$|  commitSha = \"${COMMIT}\";|" \
    -e "/^  hashes = {/,/^  };/ s|^    x86_64-linux = \".*\";$|    x86_64-linux = \"${HASH_X64}\";|" \
    -e "/^  hashes = {/,/^  };/ s|^    aarch64-linux = \".*\";$|    aarch64-linux = \"${HASH_ARM}\";|" \
    default.nix

if [ "$(read_attr version)" != "$VERSION" ] || [ "$(read_attr commitSha)" != "$COMMIT" ]; then
    echo "Failed to write release metadata to default.nix" >&2
    exit 1
fi

echo "✅ ${PKG} bumped to ${VERSION}"
