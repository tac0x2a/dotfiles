#######
# fzf #
#######
export FZF_DEFAULT_OPTS=" -e \
 --bind=ctrl-k:kill-line,ctrl-v:page-down,alt-v:page-up,change:top \
 --reverse \
 --no-scrollbar \
 --prompt='🔍 ' --pointer='👉' \
 --color=hl:red,hl+:red,bg+:239"

# fd を fzf のバックエンドに設定 (.gitignore を尊重し高速化)
if command -v fd >/dev/null 2>&1; then
	export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
	export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
	export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
fi

# Ctrl-x -> Ctrl-f : ディレクトリの移動履歴を表示 (zoxide / cdr)
function fzf-select-dir() {
	local selected_dir
	if command -v zoxide >/dev/null 2>&1; then
		selected_dir=$(zoxide query -l | fzf --no-sort)
	elif command -v cdr >/dev/null 2>&1; then
		selected_dir=$(cdr -l | awk '{print $2}' | fzf --no-sort)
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
	which gcloud 2>&1 > /dev/null
	[[ $? -ne 0 ]] && return;

	local config_name=$(gcloud config configurations list | tail -n +2 | fzf | awk '{print $1}')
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
	git status 2>&1 > /dev/null
	[[ $? -ne 0 ]] && return;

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

# Ctrl+x -> Ctrl+p : gh pr の の切り替え
function fzf-select-gh-pr(){
	local pr_number=$(gh pr list --json number,title,headRefName,updatedAt --template '{{range .}}{{tablerow (printf "#%v" .number | autocolor "green") .title .headRefName (timeago .updatedAt)}}{{end}}' | fzf | awk '{print $1}')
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
