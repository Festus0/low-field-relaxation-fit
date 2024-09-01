#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="low-field-relaxation-fit"
GITHUB_USER="Festus0"
REPO_URL="git@github.com:${GITHUB_USER}/${REPO_NAME}.git"

cd "$HOME/Desktop/${REPO_NAME}"

git init
git add .
GIT_AUTHOR_DATE="2024-09-01T10:00:00" \
GIT_COMMITTER_DATE="2024-09-01T10:00:00" \
  git commit -m "Initial commit: add low-field NMR relaxation fitting tool"

git branch -M main
git remote add origin "$REPO_URL"
git push -u origin main
