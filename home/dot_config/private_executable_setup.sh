#!/usr/bin/env bash

echo "Installing xcode-stuff"
xcode-select --install

echo "Check for Homebrew to be present, install if it's missing"
if test ! "$(which brew)"; then
  echo "🍺 Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  brew update
else
  echo "Homebrew is already installed."
fi

echo "add Homebrew to path temporarily"
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "turn brew analytics off"
brew analytics off

echo "update brew"
brew update

echo "add needed taps"
brew tap hashicorp/tap
brew tap cameroncooke/axe

echo "install software with Homebrew"
packages=(
  ssh-copy-id
  wget
  curl
  telnet
  awscli
  tmux
  pwgen
  watch
  gnu-sed
  jq
  nmap
  pidof
  rclone
  bat
  eza
  dust
  ripgrep
  procs
  fd
  sd
  starship
  gpg
  s3cmd
  coreutils
  mcfly
  hashicorp/tap/terraform
  hashicorp/tap/packer
  chezmoi
  npm
  nvim
  gh
  pre-commit
  gitleaks
  uv
  cloudflare-wrangler
  oven-sh/bun/bun
  pnpm
  pyright
  ruff
  asc
  axe
  anomalyco/tap/opencode-v2
)
brew install ${packages[@]}

casks=(
  spotify
  rectangle
  ghostty
  raycast
  keepassxc
  chatgpt
  firefox
  google-chrome
  signal
  telegram-desktop
  thunderbird
  via
  libreoffice
  obsidian
  codex
  t3-code
  claude
  claude-code
  antigravity
)
brew install --cask ${casks[@]}

echo "cleanup brew"
brew cleanup

echo "Check if oh-my-zsh is present, install if it's missing"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "Installing oh my zsh..."
  sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --keep-zshrc --unattended
else
  echo "oh my zsh is already installed."
fi

echo "apply dotfiles"
chezmoi init git@github.com:axkng/dotfiles.git
