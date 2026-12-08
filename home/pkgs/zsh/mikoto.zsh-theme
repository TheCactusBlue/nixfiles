# Mikoto ZSH Theme
# Each piece of context is a cell: a coloured block with contrasting text.
# Neutral cells carry context (who, which env); coloured cells carry meaning
# (cyan = where, blue = branch, purple = changes, magenta = failure).
# Colours are substituted from the active theme by home/pkgs/zsh/default.nix.

_mikoto_segment() {
  local bg=$1 fg=$2 content=$3
  [[ -n "$content" ]] && echo -n "%K{$bg}%F{$fg} $content %f%k"
}

# A short rule joins groups of related cells
_mikoto_separator() {
  echo -n "%F{@rule@}─%f"
}

_mikoto_prompt() {
  local exit_code=$?
  local p=""

  # Who and where
  p+="$(_mikoto_segment '@raised@' '@subtext@' '%n')"
  p+="$(_mikoto_segment '@cyan@' '@onCyan@' '%~')"

  # Git: branch, then uncommitted change count
  if git rev-parse --is-inside-work-tree &>/dev/null; then
    local git_info=""
    local branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
    [[ -n "$branch" ]] && git_info+="$(_mikoto_segment '@blue@' '@onFill@' " $branch")"
    local changes=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
    [[ "$changes" -gt 0 ]] && git_info+="$(_mikoto_segment '@purple@' '@onFill@' "~$changes")"
    if [[ -n "$git_info" ]]; then
      p+="$(_mikoto_separator)$git_info"
    fi
  fi

  # Environment
  if [[ -n "$IN_NIX_SHELL" ]]; then
    p+="$(_mikoto_separator)$(_mikoto_segment '@raised@' '@subtext@' ' nix')"
  fi

  # Last command failed
  if [[ $exit_code -ne 0 ]]; then
    p+="$(_mikoto_separator)$(_mikoto_segment '@magenta@' '@onFill@' "$exit_code")"
  fi

  p+=$'\n'
  if [[ $exit_code -ne 0 ]]; then
    p+="%F{@magentaBright@}❯%f "
  else
    p+="%F{@blueBright@}❯%f "
  fi

  echo -n "$p"
}

setopt PROMPT_SUBST
PROMPT='$(_mikoto_prompt)'
RPROMPT=''
