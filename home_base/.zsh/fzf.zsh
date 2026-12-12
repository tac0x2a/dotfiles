#######
# fzf #
#######
export FZF_DEFAULT_OPTS=" -e \
 --bind=ctrl-k:kill-line,ctrl-v:page-down,alt-v:page-up,change:top \
 --reverse \
 --info=inline-right \
 --no-scrollbar \
 --prompt='🔍 ' --pointer='👉' \
 --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,selected-bg:#45475a,border:#89b4fa,label:#cdd6f4"

# fd を fzf のバックエンドに設定 (.gitignore を尊重し高速化)
if command -v fd >/dev/null 2>&1; then
	export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
	export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
	export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
fi

# Ctrl-x -> Ctrl-f : ディレクトリの移動履歴を表示 (zoxide / cdr)
function fzf-select-dir() {
	local selected_dir
	local -a fzf_opts=(--no-sort)
	command -v eza >/dev/null 2>&1 && fzf_opts+=(--preview 'eza -la --icons=auto --color=always {}' --preview-window 'right,50%,border-left')
	if command -v zoxide >/dev/null 2>&1; then
		selected_dir=$(zoxide query -l | fzf "${fzf_opts[@]}")
	elif command -v cdr >/dev/null 2>&1; then
		selected_dir=$(cdr -l | awk '{print $2}' | fzf "${fzf_opts[@]}")
	fi
	if [[ -n "$selected_dir" ]]; then
		BUFFER="cd ${(q)selected_dir}"
		zle accept-line
	fi
	zle reset-prompt
}
zle -N fzf-select-dir
bindkey '^x^f' fzf-select-dir

# Ctrl-r : コマンドの実行履歴を表示
function fzf-select-history() {
	local selected
	selected=$(fc -RI "${HISTFILE:-$HOME/.zsh_history}" 2>/dev/null || true; history -r -i -n 1 | fzf --query "$LBUFFER" --no-sort | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}[[:space:]]+//')
	if [[ -n "$selected" ]]; then
		BUFFER="$selected"
		CURSOR=$#BUFFER
	fi
	zle reset-prompt
}
zle -N fzf-select-history
bindkey '^r' fzf-select-history

# Ctrl+x -> Ctrl+g : gcloud config configuration の切り替え
function fzf-select-gcloud-config(){
	command -v gcloud >/dev/null 2>&1 || return

	local config_name=$(gcloud config configurations list | tail -n +2 | fzf --preview 'gcloud config configurations describe {1}' --preview-window 'down,50%,wrap' | awk '{print $1}')
	if [ ! -z $config_name ]; then
		BUFFER="gcloud config configurations activate '${config_name}'"
		CURSOR="${#BUFFER}"
	else
		BUFFER=""
		CURSOR=0
	fi
	zle -R -c
}
zle -N fzf-select-gcloud-config
bindkey '^x^g' fzf-select-gcloud-config


# Ctrl+x -> Ctrl+b : git branch の切り替え
function fzf-select-git-branch(){
	git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return

	local branch_name=$(git branch --list | cut -c 3- | fzf --preview "git log --graph --pretty='format:%as %aN %d %s' {}" --preview-window down,70%,nowrap)
	if [ ! -z $branch_name ]; then
		BUFFER="git checkout '${branch_name}'"
		CURSOR="${#BUFFER}"
	else
		BUFFER=""
		CURSOR=0
	fi
	zle -R -c
}
zle -N fzf-select-git-branch
bindkey '^x^b' fzf-select-git-branch

# Ctrl+x -> Ctrl+p : gh pr の切り替え (状況アイコン付き)
function fzf-select-gh-pr(){
	local pr_template='{{range .}}{{$ciFail := false}}{{$ciPend := false}}{{range .statusCheckRollup}}{{if or (eq .conclusion "FAILURE") (eq .conclusion "TIMED_OUT") (eq .conclusion "CANCELLED") (eq .conclusion "ACTION_REQUIRED") (eq .state "FAILURE") (eq .state "ERROR")}}{{$ciFail = true}}{{else if or (eq .status "IN_PROGRESS") (eq .status "QUEUED") (eq .status "PENDING") (eq .state "PENDING")}}{{$ciPend = true}}{{end}}{{end}}{{$icon := "🟢"}}{{if .isDraft}}{{$icon = "📝"}}{{else if eq .mergeable "CONFLICTING"}}{{$icon = "💥"}}{{else if $ciFail}}{{$icon = "❌"}}{{else if eq .reviewDecision "CHANGES_REQUESTED"}}{{$icon = "🔧"}}{{else if $ciPend}}{{$icon = "⏳"}}{{else if eq .reviewDecision "APPROVED"}}{{$icon = "✅"}}{{else if eq .reviewDecision "REVIEW_REQUIRED"}}{{$icon = "👀"}}{{end}}{{tablerow (printf "#%v" .number | autocolor "green") $icon .title .headRefName (timeago .updatedAt)}}{{end}}'
	local pr_number=$(gh pr list --limit 1000 --json number,title,headRefName,updatedAt,isDraft,mergeable,reviewDecision,statusCheckRollup --template "$pr_template" | fzf --preview 'gh pr view $(echo {1} | sed "s/^#//")' --preview-window 'down,60%,wrap' | awk '{print $1}')
	if [ ! -z $pr_number ]; then
		BUFFER="gh pr checkout '${pr_number}'"
		CURSOR="${#BUFFER}"
	else
		BUFFER=""
		CURSOR=0
	fi
	zle -R -c
}
zle -N fzf-select-gh-pr
bindkey '^x^p' fzf-select-gh-pr
