########
# tmux #
########
#tmux
alias tm='tmux'
alias ta='tmux attach-session'
alias tl='tmux list-session'

[[ $SHLVL = 1 ]] && tmux

# TMUX のウィンドウ名をカレントディレクトリに
show-current-dir-as-window-name() {
	if [ $SHLVL -gt 1 ];then
		tmux set-window-option window-status-format "#[fg=#a6adc8,bg=#181825] [${PWD:t}] " > /dev/null
		tmux set-window-option window-status-current-format "#[fg=#11111b,bg=#fab387,bold] [${PWD:t}] " > /dev/null
	fi
}
show-current-dir-as-window-name
autoload -Uz add-zsh-hook
add-zsh-hook chpwd show-current-dir-as-window-name

