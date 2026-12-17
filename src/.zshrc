# Prompt
function set_prompt() {
	PROMPT='%(?.%F{cyan}.%F{red})%n@%m %c %# %f'
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd set_prompt

# Path
export PATH="$HOME/.executables:$PATH"
eval "$(mise activate zsh)"

# Utils
function rbg() {
	"$@" > /dev/null 2>&1 &
}
alias tc='tee >(pbcopy)'
function gp() {
	openssl rand 256 | LC_ALL=C tr -dc '[:graph:]' | head -c 24; echo
}

# Change Directory
function cdd() {
	if [ "$#" -eq 1 ]; then
		local target
		target=$(command cddrs "$@") || return $?
		builtin cd -- "$target"
	else
		command cddrs "$@"
	fi
}

# Search
SEARCH_EXCLUDE=(${(f)"$(<$HOME/.config/search/exclude)"})
alias af='search af "${SEARCH_EXCLUDE[@]}"'
alias ag='search ag "${SEARCH_EXCLUDE[@]}"'

# Vim
alias vf='vim -c VF'
alias vg='vim -c VG'

# Lazygit
alias lg='lazygit'

# Docker
alias dprune='docker system prune'
alias dcb='docker compose build'
alias dcu='docker compose up'
alias dcd='docker compose down'
alias dcx='docker compose exec'

# Nix
alias ndc='nix develop --command'

# Xcode
alias xdevs='xcrun simctl list devices booted'
function xfileapp() {
	open "$(xcrun simctl get_app_container $1 com.apple.DocumentsApp groups | awk '/LocalStorage/ {print $2}')/File Provider Storage"
}
