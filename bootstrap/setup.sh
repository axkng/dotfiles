#!/usr/bin/env bash
# Sets up a new Mac: Homebrew, this repo, the software in the Brewfile and the
# dotfiles. Run it with:
#   curl -fsSL https://raw.githubusercontent.com/axkng/dotfiles/main/bootstrap/setup.sh | bash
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
chezmoi init --source "$repo" axkng

echo "Installing software from the Brewfile"
if ! brew bundle install --file="$repo/Brewfile"; then
  echo "Some Brewfile entries failed. App Store apps need a signed-in App Store." >&2
  echo "Fix that and re-run: brew bundle install --file=$repo/Brewfile" >&2
fi

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  echo "Installing oh-my-zsh"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --keep-zshrc --unattended
fi

echo "Applying dotfiles"
chezmoi apply

echo "Done. For macOS defaults, run: $repo/bootstrap/osx.sh"
