#######################
# Init *env, Homebrew #
#######################
# Homebrew
[[ -d /opt/homebrew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
[[ -d /home/linuxbrew ]] && eval $(/home/linuxbrew/.linuxbrew/bin/brew shellenv)

[[ -d $HOMEBREW_PREFIX ]] && {
	eval "$(starship init zsh)"
	eval "$(mise activate zsh)"
}

# これらは mise で管理するので Homebrew にインストールさせない
export HOMEBREW_FORBIDDEN_FORMULAE="python python3 pip"

#################
# Auto-Complete #
#################
# for brew zsh-completions #
if [[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/share/zsh-completions" ]]; then
	FPATH="$HOMEBREW_PREFIX/share/zsh-completions:$FPATH"
fi
autoload -Uz bashcompinit && bashcompinit
autoload -Uz compinit -u && compinit

# 補完の時に大文字小文字を区別しない (但し、大文字を打った場合は小文字に変換しない)
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# uv
[[ $(which uv) && $? == 0 ]] && eval "$(uv generate-shell-completion zsh)"
[[ $(which uvx) && $? == 0 ]] && eval "$(uvx --generate-shell-completion zsh)"

###########
# sheldon #
###########
eval "$(sheldon source)"
# Please edit ~/.config/sheldon/plugins.toml
# zsh-autosuggestions のデフォルト ZSH_AUTOSUGGEST_CLEAR_WIDGETS (accept-line 等) を壊さないよう読み込み後に追記する
if (( $+functions[zsh-defer] )); then
	zsh-defer -c 'ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(history-beginning-search-backward-end history-beginning-search-forward-end); typeset -f _zsh_autosuggest_bind_widgets >/dev/null && _zsh_autosuggest_bind_widgets'
fi

##########
# zoxide #
##########
if command -v zoxide >/dev/null 2>&1; then
	eval "$(zoxide init zsh --cmd cd)"
	# 初回のみ cdr の履歴 (~/.chpwd-recent-dirs) を自動インポート
	if [[ -s ~/.chpwd-recent-dirs && ! -f ~/.local/share/zoxide/.imported_from_cdr ]]; then
		mkdir -p ~/.local/share/zoxide
		while read -r line; do
			local dir="${line#$\'}"
			dir="${dir%\'}"
			[[ -d "$dir" ]] && zoxide add "$dir" >/dev/null 2>&1
		done < ~/.chpwd-recent-dirs
		touch ~/.local/share/zoxide/.imported_from_cdr
	fi
fi

#########
# atuin #
#########
if command -v atuin >/dev/null 2>&1; then
	eval "$(atuin init zsh --disable-up-arrow)"
	# 初回のみ zsh の履歴 (~/.zsh_history) を自動インポート
	if [[ -s ~/.zsh_history && ! -f ~/.local/share/atuin/.imported_from_zsh ]]; then
		mkdir -p ~/.local/share/atuin
		atuin import zsh >/dev/null 2>&1
		touch ~/.local/share/atuin/.imported_from_zsh
	fi
fi

