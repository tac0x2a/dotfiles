########
# tmux #
########
#tmux
alias tm='tmux'
alias ta='tmux attach-session'
alias tl='tmux list-session'

[[ $SHLVL = 1 && "$TERM_PROGRAM" != "rex" && -z "$REX_BLOCK" ]] && tmux

# TMUX のウィンドウ名をカレントディレクトリに
show-current-dir-as-window-name() {
	if [[ -n "$TMUX" ]]; then
		tmux set-window-option window-status-format "#[fg=#313244,bg=#181825]#[fg=#cdd6f4,bg=#313244] ${PWD:t} #[fg=#313244,bg=#181825]" > /dev/null
		tmux set-window-option window-status-current-format "#[fg=#fab387,bg=#181825]#[fg=#11111b,bg=#fab387,bold] ${PWD:t} #[fg=#fab387,bg=#181825,nobold]" > /dev/null
	fi
}
show-current-dir-as-window-name
autoload -Uz add-zsh-hook
add-zsh-hook chpwd show-current-dir-as-window-name

