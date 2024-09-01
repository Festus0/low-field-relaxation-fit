#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="low-field-relaxation-fit"
TARGET_DIR="$HOME/Desktop/$REPO_NAME"
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$TARGET_DIR"
rsync -av --exclude '.git' "$SOURCE_DIR/" "$TARGET_DIR/"

echo "Package copied to: $TARGET_DIR"
echo "Next:"
echo "  cd $TARGET_DIR"
echo "  ./publish_to_github.sh"
