#!/bin/bash

if [ "$(uname)" == 'Darwin' ]; then OS='Mac'
elif [ "$(expr substr $(uname -s) 1 5)" == 'Linux' ]; then OS='Linux'
else
  echo "Unknown uname '$(uname)'. Exit."
  exit -1
fi;

echo "### Cleanup for ${OS} ###"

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

# 1. mise packages ---------------------------------------------------------------------------
if has_cmd mise; then
  echo "==> Uninstalling all mise packages..."
  mise uninstall --all -y
  rm -rf "$HOME/.local/share/mise" "$HOME/.local/state/mise"
fi

# 2. Homebrew packages (Uninstall packages defined in Brewfile & Brewfile.mac) ----------------
load_brew_env

if has_cmd brew; then
  echo "==> Uninstalling Homebrew packages..."

  if [[ $OS == "Mac" && -f "${DOTFILES_DIR}/Brewfile.mac" ]]; then
    # Uninstall Mac casks
    CASK_PKGS=$(grep -E '^cask "' "${DOTFILES_DIR}/Brewfile.mac" | awk -F'"' '{print $2}')
    for cask in $CASK_PKGS; do
      if brew list --cask "$cask" >/dev/null 2>&1; then
        echo "Uninstalling cask: $cask"
        brew uninstall --cask "$cask"
      fi
    done

    # Uninstall Mac formulae
    BREW_MAC_PKGS=$(grep -E '^brew "' "${DOTFILES_DIR}/Brewfile.mac" | awk -F'"' '{print $2}')
    for pkg in $BREW_MAC_PKGS; do
      if brew list --formula "$pkg" >/dev/null 2>&1; then
        echo "Uninstalling formula: $pkg"
        brew uninstall --formula "$pkg"
      fi
    done
  fi

  if [[ -f "${DOTFILES_DIR}/Brewfile" ]]; then
    BREW_BASE_PKGS=$(grep -E '^brew "' "${DOTFILES_DIR}/Brewfile" | awk -F'"' '{print $2}')
    for pkg in $BREW_BASE_PKGS; do
      if brew list --formula "$pkg" >/dev/null 2>&1; then
        echo "Uninstalling formula: $pkg"
        brew uninstall --formula "$pkg"
      fi
    done
  fi

  echo "==> Cleaning up unused dependencies and caches..."
  brew autoremove
  brew cleanup
fi

# 3. dotfiles (stow unlinking) ---------------------------------------------------------------
echo "==> Unlinking dotfiles..."
stow -v -d "${DOTFILES_DIR}" -t "$HOME" -D home_base
[[ $OS == "Mac" ]] && {
  stow -v -d "${DOTFILES_DIR}" -t "$HOME" -D home_mac
}

# 4. Clean up generated caches and empty local configs ---------------------------------------
echo "==> Removing cache and temporary files..."
rm -rf "$HOME/.zcompdump"* "$HOME/.local/share/sheldon"
[[ -f "$HOME/.zshrc.mine" && ! -s "$HOME/.zshrc.mine" ]] && rm -f "$HOME/.zshrc.mine"

echo "### Cleanup is finished. ###"
