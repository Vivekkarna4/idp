#!/usr/bin/env bash
set -euo pipefail


# Requires: gh CLI authenticated (gh auth login)
# Usage: ./scripts/create_github_repo.sh <org_or_user> <repo_name>


OWNER="$1"
REPO="$2"
TEMPLATE_PATH="$3" # e.g., templates/python-service


if ! command -v gh >/dev/null; then echo "GitHub CLI (gh) required"; exit 1; fi
if ! command -v git >/dev/null; then echo "git required"; exit 1; fi


WORKDIR=$(mktemp -d)
cp -R "$TEMPLATE_PATH" "$WORKDIR/$REPO"
cd "$WORKDIR/$REPO"


git init


git checkout -b main


git add .
git commit -m "init from mini-idp template"


gh repo create "$OWNER/$REPO" --public --source=. --remote=origin --push


echo "Repo created: https://github.com/$OWNER/$REPO"
