#!/usr/bin/env bash
# Writes microg-release.json for a release that was just published and pushes it to the branch.
# MicroG reads this file from raw.githubusercontent.com to check for updates,
# which needs no GitHub API calls and so is never rate limited.
#
# Usage: publish-release-json.sh <version> <release notes file> <apk>...
set -euo pipefail

VERSION="$1"
NOTES_FILE="$2"
shift 2

RELEASE_JSON="microg-release.json"
BRANCH="${GITHUB_REF_NAME:-$(git rev-parse --abbrev-ref HEAD)}"
REPOSITORY="${GITHUB_REPOSITORY:-opydigital/MicroG-RE-Matepad-T10}"
TAG="$VERSION"
DOWNLOAD_BASE="https://github.com/${REPOSITORY}/releases/download/${TAG}"
CLEAN_VERSION="${VERSION#v}"

ASSETS="[]"
FIRST_URL=""
for APK in "$@"; do
  NAME=$(basename "$APK")
  LOWER_NAME=$(echo "$NAME" | tr '[:upper:]' '[:lower:]')
  if [[ "$LOWER_NAME" == *vending* ]]; then
    continue
  fi
  SIZE=$(stat -c %s "$APK")
  URL="$DOWNLOAD_BASE/$NAME"
  if [ -z "$FIRST_URL" ]; then
    FIRST_URL="$URL"
  fi
  ASSETS=$(jq -c --arg name "$NAME" --arg url "$URL" --argjson size "$SIZE" \
    '. + [{name: $name, download_url: $url, size: $size}]' <<< "$ASSETS")
done

if [ -z "$FIRST_URL" ]; then
  echo "::error::No GMS APK found among provided artifacts"
  exit 1
fi

jq -n \
  --arg created_at "$(date -u +%Y-%m-%dT%H:%M:%S)" \
  --rawfile description "$NOTES_FILE" \
  --arg download_url "$FIRST_URL" \
  --arg version "$CLEAN_VERSION" \
  --argjson assets "$ASSETS" \
  '{created_at: $created_at, description: $description, download_url: $download_url,
    version: $version, assets: $assets}' > "$RELEASE_JSON"
cat "$RELEASE_JSON"

# The file must not reach the branch until the APKs it points at can be downloaded.
for URL in $(jq -r '.assets[].download_url' "$RELEASE_JSON"); do
  for ATTEMPT in $(seq 1 30); do
    if curl -sfIL -o /dev/null "$URL"; then
      break
    fi
    if [ "$ATTEMPT" = 30 ]; then
      echo "::error::$URL is still unavailable"
      exit 1
    fi
    sleep 10
  done
done

git add "$RELEASE_JSON"
git commit -m "chore: Publish release $TAG [skip ci]"

# The version bump was pushed moments ago, so rebase once if the branch moved since.
if ! git push origin "HEAD:refs/heads/$BRANCH"; then
  git pull --rebase origin "$BRANCH"
  git push origin "HEAD:refs/heads/$BRANCH"
fi
