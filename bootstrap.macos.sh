#!/bin/sh
set -eou pipefail

GITHUB_HOST="github.com"
GITHUB_USERNAME="${GITHUB_USERNAME:-grushetsky}"
DOTFILES_REPO="${DOTFILES_REPO:-dotfiles}"
DOTFILES_BRANCH="${DOTFILES_BRANCH:-main}"
DOTFILES_REPO_URL="https://$GITHUB_HOST/$GITHUB_USERNAME/$DOTFILES_REPO.git"

# Install mise if needed
if ! command -v mise >/dev/null 2>&1; then
  curl -fsSL https://mise.run | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

# Use mise-managed `gh` for GitHub authentication
if ! mise exec gh@latest -- gh auth status --hostname $GITHUB_HOST >/dev/null 2>&1; then
    mise exec gh@latest -- gh auth login --hostname $GITHUB_HOST --git-protocol https --web
else
    echo "User has already been authenticated on GitHub."
fi
mise exec gh@latest -- gh auth setup-git --hostname $GITHUB_HOST

# Git is still required for the actual repository checkout
if ! command -v git >/dev/null 2>&1; then
  echo "Git is required. On macOS run: \`xcode-select --install\`." >&2
  exit 1
fi

cd "$HOME"

if [ ! -d "$HOME/.git" ]; then
  git init -b "$DOTFILES_BRANCH"
  git remote add origin "$DOTFILES_REPO_URL"
else
  git remote set-url origin "$DOTFILES_REPO_URL"
fi

git fetch origin
git checkout -f -B "$DOTFILES_BRANCH" "origin/$DOTFILES_BRANCH"
git branch --set-upstream-to="origin/$DOTFILES_BRANCH" "$DOTFILES_BRANCH"

mise bootstrap --yes

echo "System environment bootstrap is complete!"
