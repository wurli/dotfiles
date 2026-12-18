# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
export XDG_CONFIG_HOME="$HOME/.config"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


if [[ -n "$TMUX" ]]; then
    export TERM=tmux-256color
else
    export TERM=xterm-256color
fi
# export COLORTERM=truecolor
export CLICOLOR=1
export HISTSIZE=10000 # Default 1000 lines isn't enough
if [[ -z EDITOR ]]; then
	export EDITOR=nvim
fi
# export JUPYTER_PATH=$HOME/Repos/jet

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Adjust path
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
path=($HOME/.local/bin $path)
path=($HOME/.config/scripts $path)
path=(/opt/homebrew/bin $path)
path=($HOME/Repos/neovim/build/bin $path)
path=($HOME/Repos/nvim-nightly/download/nvim-macos-arm64/bin $path)

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Shell autocompletions
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
autoload -U compinit && compinit
zstyle ':completion:*' menu select                            # Enable completions
zstyle ':completion:*' list-rows-first true                   # Rowwise menu
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'        # Case-insensitive
zstyle ':completion:*' sort true                              # Sort completeion
export LS_COLORS="di=34:fi=0:ln=36:pi=33:so=35:bd=94:cd=93:or=31:mi=41:ex=32"
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS} # Colours

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Semantic prompt markers
# https://gitlab.freedesktop.org/Per_Bothner/specifications/-/blob/master/proposals/prompts-data/shell-integration.zsh
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
_prompt_executing=""
function __prompt_precmd() {
    local ret="$?"
    if test "$_prompt_executing" != "0"
    then
      _PROMPT_SAVE_PS1="$PS1"
      _PROMPT_SAVE_PS2="$PS2"
      PS1=$'%{\e]133;P;k=i\a%}'$PS1$'%{\e]133;B\a\e]122;> \a%}'
      PS2=$'%{\e]133;P;k=s\a%}'$PS2$'%{\e]133;B\a%}'
    fi
    if test "$_prompt_executing" != ""
    then
       printf "\033]133;D;%s;aid=%s\007" "$ret" "$$"
    fi
    printf "\033]133;A;cl=m;aid=%s\007" "$$"
    _prompt_executing=0
}
function __prompt_preexec() {
    PS1="$_PROMPT_SAVE_PS1"
    PS2="$_PROMPT_SAVE_PS2"
    printf "\033]133;C;\007"
    _prompt_executing=1
}
preexec_functions+=(__prompt_preexec)
precmd_functions+=(__prompt_precmd)

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# fzf key bindings and fuzzy completion
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# CTRL-/ to show preview window which is hidden by default
#
# Homebrew auto completions
FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"

# Set emacs keybindings BEFORE fzf so fzf's Tab completion isn't overridden
bindkey -e

export FZF_DEFAULT_OPTS='
  --preview-window "right:60%:hidden:wrap"
  --bind "ctrl-/:toggle-preview,ctrl-h:preview-up,ctrl-l:preview-down"
  --preview "bat --color=always --style=plain,numbers --line-range=:500 {}"
  '

# Preview file content using bat (https://github.com/sharkdp/bat)
export FZF_CTRL_T_OPTS='
  --walker-skip .git,node_modules,target
  --preview "bat --color=always --style=plain,numbers --line-range=:500 {}"
  --bind "ctrl-/:change-preview-window(down|hidden|)"
  '

source <(fzf --zsh)

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Misc env vars
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Use Neovim as the pager for man entries
export MANPAGER='nvim +Man!'

# uv install settings (only needed on work machine)
export UV_SYSTEM_CERTS=true

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# use starship
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
eval "$(starship init zsh)"


# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Set the terminal background color
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# echo -e "\033]11;#011E3A\007"
echo -e "\033]11;#001426\007"



# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Aliases and other customisation
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
alias lg="lazygit"
alias vim="nvim"
alias ff="fzf"
alias edge="open -a Microsoft\ Edge $1"

alias co="git checkout"
alias ga="git add"
alias gc="git commit"
alias gp="git pull"
alias gP="git push"
alias gl="git nl"
alias gs="git status"
alias gd="git diff"
alias g="git"

alias note="nvim -c Note"
alias db="databricks"

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Keymaps
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# ------- `cd` picker ---------------------------------------------------------
CDD_ROOTS=(
    "$HOME/Repos"
    "$HOME/.config"
)

function cdd() {
    local root dir selected
    local -a dirs
    for root in $CDD_ROOTS; do
        [[ -d $root ]] || continue
        for dir in $root/*(N/); do
            dirs+=("$dir")
        done
    done
    selected=$(printf '%s\n' $dirs | fzf --prompt 'cd> ' --tiebreak=end) || return
    cd -- "$selected"
}

function _cdd_widget() {
    cdd < /dev/tty
    local ret=$?
    zle reset-prompt
    return $ret
}
zle -N _cdd_widget
bindkey '^f' _cdd_widget

# -----------------------------------------------------------------------------

function rgfzf() {
    RG_PREFIX="rg --column --line-number --no-heading --color=always --smart-case "
    INITIAL_QUERY="${*:-}"

    fzf --ansi --disabled --query "$INITIAL_QUERY" \
    --bind "start:reload:$RG_PREFIX {q}" \
    --bind "change:reload:sleep 0.1; $RG_PREFIX {q} || true" \
    --delimiter : \
    --preview 'bat --color=always {1} --highlight-line {2} --style=plain,numbers ' \
    --preview-window 'right,50%,border-none,+{2}+3/3,~3' \
    --bind 'enter:become(nvim {1} +{2})'
}

retag() {
	local tag="$1"
	echo "Removing tag $tag from remote"
	git push origin --delete "$tag"
	echo "Removing tag $tag locally"
	git tag -d "$tag"
	echo "Recreating tag $tag locally"
	git tag "$tag"
	echo "Pushing tag $tag to remote"
	git push origin "$tag"
}


mov-compress() {
    local input="$1"
    local output="$2"
	local speed="${3:-1}"

    ffmpeg -i \
      "$input" -vf \
      "scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2,setpts=${speed}*PTS," \
      -r 60 \
      -c:v libx264 \
      -crf 22 \
      -preset slow \
      -pix_fmt yuv420p \
      -movflags +faststart \
      -an "$output"
}


# Transform a video into a gif with nice settings.
# This is pretty much impossible to remember if you're not intimately familiar
# with ffmpeg.
gif() {
    local input="$1"
    local output="$2"
    local width="${3:-1080}"
    local speed="${4:-1}"    # E.g. 0.5 = 2x speed
    local fps="${5:-20}"
    local pause="${6:-0}"    # Seconds to hold on the final frame

    if [[ -z "$input" || -z "$output" ]]; then
        echo "Usage: gif <input.mov> <output.gif> [<width>] [<speed>] [<fps>] [<pause>]"
        return 1
    fi

    local tpad_filter=""
    if [[ "$pause" != "0" ]]; then
        local stop_duration=$(awk "BEGIN {print ${pause} * ${fps}}")
        tpad_filter="tpad=stop_mode=clone:stop_duration=${pause}, "
    fi

    ffmpeg -i "$input" \
        -vf "setpts=${speed}*PTS, \
        fps=${fps}, \
        scale=${width}:-1:flags=lanczos, \
        ${tpad_filter}\
        split[s0][s1], \
        [s0]palettegen[p]; \
        [s1][p]paletteuse" \
        -loop 1 \
        "$output"
}

scratch() {
    local name="$1"
    local scratch_type="${2:-r}"

    if [[ "$scratch_type" == "r" ]]; then
        local filetype="R"
    else
        local filetype="$scratch_type"
    fi

    local directory="$HOME/${3:-Repos/$scratch_type-scratch}"

    if [[ -z "$name" ]]; then
        local filename="$directory/$(ls -R $directory | fzf --prompt 'Select scratch file> ')"
    else
        local today="$(date +%Y-%m-%d)"
        local filename="$directory/${today}_$name.$filetype"
    fi

    if command -v positron >/dev/null 2>&1; then
        touch $filename
        positron $filename $directory
    else
        nvim $filename
    fi
}

h() {
    local cmd="$1"
    if [[ -z "$cmd" ]]; then
        echo "Usage: h <command>"
        return 1
    fi
    curl "https://cheat.sh/$cmd"
}

mdb-export-all() {
    local db_file="$1"
    local dir="${2:-.}"
    if [[ -z "$db_file" ]]; then
        echo "Usage: mdb-export-all <database.accdb> <output_directory>"
        return 1
    fi

    local tables=$(mdb-tables "$db_file")
    for tb in ${=tables}; do
        echo "Exporting ${tb}.csv"

        mdb-export "$db_file" \
            "$tb" \
            --date-format=%Y-%m-%d \
            --datetime-format=%Y-%m-%d\ %H:%M:%S \
            > "${dir}/${tb}.csv"
    done
}

# Even after I sign on I get a lingering SSO window which I can't close or interact with.
# I can close it with the activity monitor, but this is easier.
sso-kill() {
    ps aux | grep -i  "appssoagent" | grep -v grep | awk '{print $2}' | xargs kill
}

ai() {
    local branch="$1"

    # Check if current directory is a git repository
    if ! git rev-parse --git-dir &>/dev/null; then
        echo "Error: Not in a git repository" >&2
        return 1
    fi

    if [[ -z "$branch" ]]; then
        # No branch provided, open current directory in VS Code
        code .
    else
        # Get current directory name
        local current_dir=$(basename "$PWD")
        local parent_dir=$(dirname "$PWD")
        local new_dir="${parent_dir}/${current_dir}-${branch}"

        # Create new branch and worktree
        git worktree add "$new_dir" -b "$branch"

        # Open new directory in VS Code
        code "$new_dir"
    fi
}

db-rerun() {
	local target="$1"
	if [[ -z "$target" ]]; then
		echo "Usage: db-rerun <target> [args...]"
		return 1
	fi
	shift 1 2>/dev/null || shift $#  # Remove processed args
	databricks bundle deploy -t "$target" -p "$target" "$@" && \
		databricks bundle run -t "$target" -p "$target" "$@"
}

unquarantine() {
	local file="$1"

	# If -f is on PATH, get as a file path
	if [[ -f "$file" ]]; then
		file="$(which "$file")"
	fi

	xattr -d com.apple.quarantine $(which "$1")
}

source ~/.zprofile
