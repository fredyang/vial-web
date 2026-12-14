#!/usr/bin/env bash
set -euo pipefail

VIAL_WEB="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_REPO="$(dirname -- "$VIAL_WEB")/vial-web-build"

# Avoid accidentally committing unrelated changes.
if [[ -n "$(git -C "$DEPLOY_REPO" status --porcelain)" ]]; then
    echo "Error: $DEPLOY_REPO has uncommitted changes."
    git -C "$DEPLOY_REPO" status --short
    exit 1
fi

# Build the web application.
(
    cd "$VIAL_WEB/src"
    ./build.sh
)

# Remove obsolete content-hashed bundles.
find "$DEPLOY_REPO" \
    -maxdepth 1 \
    -type f \
    -name 'main-*' \
    -delete

# Copy the new build output.
cp -a "$VIAL_WEB/src/build/." "$DEPLOY_REPO/"

# Commit and deploy.
git -C "$DEPLOY_REPO" add -A

if git -C "$DEPLOY_REPO" diff --cached --quiet; then
    echo "Nothing changed; deployment is already current."
    exit 0
fi

git -C "$DEPLOY_REPO" commit \
    -m "Deploy key description persistence"

git -C "$DEPLOY_REPO" push origin main

echo "Deployment pushed successfully."
