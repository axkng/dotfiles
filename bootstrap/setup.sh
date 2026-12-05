#!/usr/bin/env bash
# Sets up a new Mac: Homebrew, this repo, the software in this Mac's Brewfile and
# the dotfiles. Run it with the command below, not with curl | bash, so the
# Homebrew installer can ask for the sudo password:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/axkng/dotfiles/main/bootstrap/setup.sh)"
set -euo pipefail

repo="$HOME/git/dev/dotfiles"

if ! command -v brew > /dev/null; then
  echo "Installing Homebrew (includes the Xcode command line tools)"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
brew analytics off

echo "Cloning the dotfiles repo to $repo"
brew install chezmoi
# Asks which Brewfile.<name> this Mac uses.
chezmoi init --source "$repo" axkng
brewfile="$repo/Brewfile.$(chezmoi execute-template '{{ .brewfile }}')"

echo "Installing software from $brewfile"
if ! brew bundle install --file="$brewfile"; then
  echo "Some Brewfile entries failed. App Store apps need a signed-in App Store." >&2
  echo "Fix that and re-run: brew bundle install --file=$brewfile" >&2
fi

echo "Applying dotfiles"
chezmoi apply

echo "Done. For macOS defaults, run: $repo/bootstrap/osx.sh"
