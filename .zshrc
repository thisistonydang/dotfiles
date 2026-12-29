####################################################################################################
# .zshrc Configuration                                                                             #
####################################################################################################

# Create ~/.zsh directory if it doesn't exist
[[ ! -d ~/.zsh ]] && mkdir -p ~/.zsh

# Functions
####################################################################################################

# Load .env file
loadenv() {
	if [[ -f .env ]]; then
		set -a
		source .env
		set +a
		echo "Loaded .env file"
	else
		echo "No .env file found"
	fi
}

# Turn a video into an .srt subtitle file (saved next to the video)
# Ex: mp4_to_srt video.mp4 large-v3
mp4_to_srt() {
  if ! command -v uvx >/dev/null 2>&1; then
    echo "Need 'uv' first. Install it once with:  brew install uv"
    return 1
  fi
  if [ ! -f "$1" ]; then
    echo "Usage: mp4_to_srt <video-file> [model]"
    echo "  models: base (fast) | small | medium | large-v3 (default, best)"
    return 1
  fi
  local model="${2:-large-v3}"
  echo "Transcribing '$1' with the '$model' model..."
  uvx --from whisper-ctranslate2 whisper-ctranslate2 \
    --model "$model" \
    --language en \
    --task transcribe \
    --output_format srt \
    --output_dir "$(dirname "$1")" \
    "$1"
}

# General Settings
####################################################################################################

# Increase max open files limit (MacOS default = 256, Linux default = 4096).
ulimit -n 4096

# Shell history
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt INTERACTIVE_COMMENTS
setopt SHARE_HISTORY

# Aliases
####################################################################################################

# Shortcuts
alias ..="cd .."
alias -- -="cd -"
alias ls="ls -F --color=auto"
alias la="ls -A"
alias ll="ls -la"
alias grep="grep --color=auto"
alias lg="lazygit"
alias /q="exit"
alias \\q="exit"
alias ascii="chafa --format symbols --symbols ascii --fg-only --colors full"
alias a='cd ~/root/workspace && pi'

# Sleep (macOS)
alias sleep-off="sudo pmset -a disablesleep 1"
alias sleep-on="sudo pmset -a disablesleep 0"
alias sleep-status="pmset -g | grep -q 'SleepDisabled[[:space:]]*1' && echo 'sleep disabled (Mac stays awake)' || echo 'sleep enabled'"
alias screen-off="pmset displaysleepnow"

# Applications
####################################################################################################

# Brew
alias brew-upgrade="brew upgrade && brew upgrade --cask --greedy"

# Claude Code
export PATH="$HOME/.local/bin:$PATH"

# Default editor (for Pi)
export EDITOR="nvim"

# Mise
if command -v mise >/dev/null 2>&1; then
	eval "$(mise activate zsh)"
fi

# psql
if [[ "$(uname)" == "Darwin" ]]; then
	export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
fi

# Rectangle
alias rectangle-restart="killall Rectangle && open -a Rectangle"

# Starship
if ! command -v starship >/dev/null 2>&1; then
	curl -sS https://starship.rs/install.sh | sh
fi

# Languages
####################################################################################################

# Elixir
export ERL_AFLAGS="-kernel shell_history enabled"

if command -v nproc >/dev/null 2>&1; then
	export MIX_OS_DEPS_COMPILE_PARTITION_COUNT=$(($(nproc) / 2))
elif [[ "$(uname)" == "Darwin" ]]; then
	export MIX_OS_DEPS_COMPILE_PARTITION_COUNT=$(($(sysctl -n hw.logicalcpu) / 2))
fi

# Python
alias activate='source .venv/bin/activate'
alias py='python'

# Plugins
####################################################################################################

# Auto-install plugins if missing
[[ ! -d ~/.zsh/zsh-autosuggestions ]] && git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git ~/.zsh/zsh-autosuggestions
[[ ! -d ~/.zsh/zsh-syntax-highlighting ]] && git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh/zsh-syntax-highlighting
[[ ! -d ~/.zsh/z ]] && git clone --depth=1 https://github.com/rupa/z.git ~/.zsh/z

# Load plugins
source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source ~/.zsh/z/z.sh

# Load Shell Completions
####################################################################################################

fpath=(~/.zsh $fpath)
autoload -Uz compinit
compinit

####################################################################################################
# END Configuration                                                                                #
####################################################################################################

# Starship (must be at end of .zshrc)
eval "$(starship init zsh)"
