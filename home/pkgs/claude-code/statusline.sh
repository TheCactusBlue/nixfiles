input=$(cat)
model=$(echo "$input" | jq -r '.model.display_name')
dir=$(basename "$(echo "$input" | jq -r '.workspace.current_dir')")
context_pct=$(echo "$input" | jq -r '.context_window.used_percentage // 0 | floor')

# Git info via CLI (not available in statusline JSON schema), cached to avoid lag
CACHE_FILE="/tmp/statusline-git-cache"
CACHE_MAX_AGE=5
cache_stale() {
  [ ! -f "$CACHE_FILE" ] || \
  [ $(($(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0))) -gt $CACHE_MAX_AGE ]
}
if cache_stale; then
  if git rev-parse --git-dir > /dev/null 2>&1; then
    _branch=$(git branch --show-current 2>/dev/null)
    _staged=$(git diff --cached --numstat 2>/dev/null | wc -l | tr -d ' ')
    _modified=$(git diff --numstat 2>/dev/null | wc -l | tr -d ' ')
    _upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null)
    if [ -n "$_upstream" ]; then
      _ahead=$(git rev-list --count '@{upstream}..HEAD' 2>/dev/null || echo 0)
      _behind=$(git rev-list --count 'HEAD..@{upstream}' 2>/dev/null || echo 0)
    else
      _ahead=0; _behind=0
    fi
    echo "$_branch|$_staged|$_modified|$_ahead|$_behind" > "$CACHE_FILE"
  else
    echo "||||" > "$CACHE_FILE"
  fi
fi
IFS='|' read -r branch staged modified ahead behind < "$CACHE_FILE"

# Mikoto cells. @token@ placeholders are filled with "r;g;b" from the active
# theme by default.nix. Neutral cells carry context, coloured cells meaning.
segment() { printf "\033[48;2;%sm\033[38;2;%sm %s \033[0m" "$1" "$2" "$3"; }
sep() { printf "\033[38;2;@rule@m─\033[0m"; }

out=""
out+="$(segment "@raised@" "@subtext@" "󰛄 $model")"
out+="$(segment "@cyan@" "@onCyan@" "$dir")"
if [ -n "$branch" ]; then
  git_info="$branch"
  [ "$ahead" -gt 0 ] 2>/dev/null && git_info+=" ↑$ahead"
  [ "$behind" -gt 0 ] 2>/dev/null && git_info+=" ↓$behind"
  out+="$(sep)$(segment "@blue@" "@onFill@" " $git_info")"
  git_delta=""
  [ "$staged" -gt 0 ] 2>/dev/null && git_delta="+$staged"
  [ "$modified" -gt 0 ] 2>/dev/null && git_delta+="${git_delta:+ }~$modified"
  [ -n "$git_delta" ] && out+="$(segment "@purple@" "@onFill@" "$git_delta")"
fi

# Context usage escalates: quiet until half full, purple past 50%, magenta past 80%
if [ "$context_pct" -ge 80 ] 2>/dev/null; then
  ctx_bg="@magenta@"; ctx_fg="@onFill@"
elif [ "$context_pct" -ge 50 ] 2>/dev/null; then
  ctx_bg="@purple@"; ctx_fg="@onFill@"
else
  ctx_bg="@raised@"; ctx_fg="@subtext@"
fi
out+="$(sep)$(segment "$ctx_bg" "$ctx_fg" "$context_pct%")"
echo -e "$out"
