#!/bin/bash

# Install Homebrew if not already installed
if ! command -v brew &> /dev/null; then
  echo "Homebrew not found, installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Update Homebrew
echo "Updating Homebrew..."
brew update

# Install dependencies
echo "Installing dependencies..."

# Install iTerm2
brew install --cask iterm2

# Install zsh
brew install zsh

# Install Oh My Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# Install Powerlevel10k theme
brew install powerlevel10k

# Install zsh-syntax-highlighting
brew install zsh-syntax-highlighting

# Install zsh-autosuggestions
brew install zsh-autosuggestions

# Install neovim
brew install neovim

# Install tree-sitter CLI (nvim-treesitter compiles parsers with it)
brew install tree-sitter-cli

# Install fzf
brew install fzf

# Install fd
brew install fd

# Install bat
brew install bat

# Install eza
brew install eza

# Install zoxide
brew install zoxide

# Clone fzf-git.sh repository
if [ ! -d "$HOME/fzf-git.sh" ]; then
  echo "Cloning fzf-git.sh repository..."
  git clone https://github.com/junegunn/fzf-git.sh.git ~/fzf-git.sh
fi

# Install Powerlevel10k recommended font
brew tap homebrew/cask
brew install --cask font-meslo-lg-nerd-font

# Install herdr (terminal multiplexer)
brew install herdr

# Install jq (used by scripts/workspace.zsh)
brew install jq

# Install herdr plugin for Ctrl+hjkl navigation across Neovim splits and herdr panes
if ! herdr plugin list 2>/dev/null | grep -q "local.vim-navigator"; then
  herdr plugin install bojackduy/nvim-herdr-navigation/herdr-vim-navigator --yes
fi

# Install GNU Stow (symlinks dotfiles packages into $HOME)
brew install stow

# Agent skills and global instructions (agents), plus Claude Code, Copilot CLI
# and omo configs; Claude's CLAUDE.md and skills link back into agents
stow -d "$HOME/.dotfiles" -t "$HOME" agents claude copilot omo

# Install mise and the global tools it manages (node, terraform, tflint,
# terraform-docs, k9s, yazi, gh-dash), then install them
brew install mise
stow -d "$HOME/.dotfiles" -t "$HOME" mise
mise install


# Provide instructions for setting the font in iTerm2
echo "Please set the font in iTerm2 to Meslo LG Nerd Font for best experience."
echo "Open iTerm2, go to Preferences > Profiles > Text, and set the font to Meslo LG Nerd Font."

echo "Installation and configuration completed!"

