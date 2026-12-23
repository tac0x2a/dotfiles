#!/bin/bash

if [ "$(uname)" == 'Darwin' ]; then OS='Mac'
elif [ "$(expr substr $(uname -s) 1 5)" == 'Linux' ]; then OS='Linux'
else
  echo "Unknown uname '$(uname)'. Exit."
  exit -1
fi;

echo "### Setup for ${OS} ###"

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Helpers ------------------------------------------------------------------------------------
has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

load_brew_env() {
  if ! has_cmd brew; then
    for bin in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
      if [[ -x "$bin" ]]; then
        eval "$("$bin" shellenv)"
        break
      fi
    done
  fi
}

# Setup
[[ $OS == "Linux" ]] && {
  sudo apt update
  sudo apt install -y wget curl git tmux zsh stow build-essential file
}

# Homebrew -----------------------------------------------------------------------------------
load_brew_env

if ! has_cmd brew; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew_env
fi

# brew basic packages
if has_cmd brew; then
  echo "==> Installing Homebrew packages..."
  [[ -f "${DOTFILES_DIR}/Brewfile" ]] && brew bundle install --file="${DOTFILES_DIR}/Brewfile"

  # for Mac Environment
  [[ $OS == "Mac" && -f "${DOTFILES_DIR}/Brewfile.mac" ]] && {
    brew bundle install --file="${DOTFILES_DIR}/Brewfile.mac"
  }

  # Ensure Homebrew share directory permissions are secure for zsh-completions
  load_brew_env
  [[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/share" ]] && chmod -R go-w "$HOMEBREW_PREFIX/share" 2>/dev/null || true
fi

# dotfiles -----------------------------------------------------------------------------------
[[ -d ~/.dotfiles ]] || git clone https://github.com/tac0x2a/dotfiles.git ~/.dotfiles

echo "==> Linking dotfiles..."
# Remove legacy ~/.gitconfig symlink so ~/.gitconfig stays a local file
[[ -L ~/.gitconfig ]] && rm -f ~/.gitconfig

STOW_PACKAGES="home_base"
[[ $OS == "Mac" ]] && STOW_PACKAGES="home_base home_mac"
stow -v -R -d "${DOTFILES_DIR}" -t "$HOME" $STOW_PACKAGES

# Keep ~/.gitconfig as a machine-local file so `git config --global` and
# `gh auth setup-git` write here instead of modifying ~/.config/git/config
[[ -e ~/.gitconfig ]] || cat <<'EOF' > ~/.gitconfig
# Machine-local Git configuration (not managed by dotfiles).
# `git config --global` and `gh auth setup-git` write here.
# [user]
#     name = Your Name
#     email = your.email@example.com
EOF

[[ -e ~/.zshrc.mine ]] || touch ~/.zshrc.mine

# mise tools ---------------------------------------------------------------------------------
if has_cmd mise; then
  echo "==> Installing mise tools..."
  mise install
fi

# symlinks -----------------------------------------------------------------------------------
echo "--------------------------------------------------------------------------"
echo "Setup is finished. Please run manually if it's necessary."
echo ""
[[ $OS == "Linux" ]] && {
  echo "chsh -s $(which zsh)"
  echo "ln -s /mnt/c/Users/$(whoami)/Desktop ~/Desktop"
  echo "ln -s /mnt/c/Users/$(whoami)/GoogleDrive ~/GoogleDrive"
}
[[ $OS == "Mac" ]] && {
  [[ -d ~/Google\ Drive ]] && {
    GDRIVE_PATH_TMP=$(ls -l ~/Google\ Drive | awk '{ print $12 }')
    echo "ln -s ${GDRIVE_PATH_TMP}/マイドライブ ~/GoogleDrive"
    echo "rm ~/Google\ Drive"
  }
}
echo "ssh-keygen -t rsa"
echo 'ssh-copy-id ${user}@${remote_host}'

