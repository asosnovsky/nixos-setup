#!/usr/bin/env bash
# Bump command-code to a new npm release.
# Usage: ./update.sh [<version>]
#   Without args: use the latest version on npm.
# Remakes package.json (dev deps and scripts removed) and package-lock.json,
# and resets npmDepsHash; build once and paste the "got:" hash.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

PKG="command-code"

if [ $# -gt 1 ]; then
    echo "Usage: $0 [<version>]" >&2
    exit 2
fi

meta=$(curl -fsSL "https://registry.npmjs.org/${PKG}/${1:-latest}")
VERSION=$(jq -er '.version' <<<"$meta")
HASH=$(jq -er '.dist.integrity' <<<"$meta")
TARBALL=$(jq -er '.dist.tarball' <<<"$meta")

current=$(sed -n 's/^  version = "\(.*\)";$/\1/p' default.nix | head -n1)
if [ "$VERSION" = "$current" ]; then
    echo "✅ ${PKG} already at ${VERSION}"
    exit 0
fi

echo "${current} -> ${VERSION}"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

curl -fsSL "$TARBALL" | tar xz -C "$work" package/package.json
jq 'del(.devDependencies, .scripts)' "$work/package/package.json" >"$work/package.json"
(cd "$work" && npm install --package-lock-only --ignore-scripts --no-audit --no-fund >/dev/null)
cp "$work/package.json" "$work/package-lock.json" .

sed -i \
    -e "s|^  version = \".*\";$|  version = \"${VERSION}\";|" \
    -e "s|^    hash = \".*\";$|    hash = \"${HASH}\";|" \
    -e "s|^  npmDepsHash = .*;$|  npmDepsHash = lib.fakeHash;|" \
    default.nix

echo "✅ ${PKG} bumped to ${VERSION} (build once to get npmDepsHash)"
