#!/usr/bin/env bash
# Sets up a new Mac: Homebrew, this repo, Rust, the software in the Brewfile and
# the dotfiles. Run it with:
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

# The official installer, not Homebrew's keg-only rustup, so the Brewfile's
# cargo entries find cargo and Homebrew doesn't pull in its own rust.
if [[ ! -x "$HOME/.cargo/bin/rustup" ]]; then
  echo "Installing Rust with rustup"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi
source "$HOME/.cargo/env"

echo "Installing software from the Brewfile"
if ! brew bundle install --file="$repo/Brewfile"; then
  echo "Some Brewfile entries failed. App Store apps need a signed-in App Store." >&2
  echo "Fix that and re-run: brew bundle install --file=$repo/Brewfile" >&2
fi

echo "Applying dotfiles"
chezmoi apply

echo "Done. For macOS defaults, run: $repo/bootstrap/osx.sh"
