#!/usr/bin/env zsh
# Project picker for the herdr prefix+p popup, styled after herdr's Go to picker.
# Open workspaces are listed first; enter opens a workspace, ctrl-x closes it.
# ctrl-g toggles to every repo in the GitHub org: enter clones missing repos into
# ~/Moller before opening them, ctrl-o opens the repo on GitHub in either mode.
# With --pick (used by the zsh projects function) it also accepts ctrl-e/ctrl-v and
# prints "<key>\n<dir>" instead of opening, leaving the action to the caller.

self="${0:A}"
workspace="${0:A:h}/workspace.zsh"
org="mollerdigital"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/projects/$org.tsv"

# Colours from herdr's built-in kanagawa theme
text=$'\e[38;2;220;215;186m'
dim=$'\e[38;2;114;113;105m'
blue=$'\e[38;2;126;156;216m'
teal=$'\e[38;2;127;180;202m'
green=$'\e[38;2;118;148;106m'
yellow=$'\e[38;2;192;163;110m'
peach=$'\e[38;2;255;160;102m'
reset=$'\e[0m'

# Local repo dirs, sorted by repo name ignoring case
local_repos() {
  fd --hidden --type d --glob .git "$HOME/Moller/" "$HOME/.dotfiles" 2>/dev/null |
    sed 's|/\.git/*$||' | awk -F/ '{print $NF "\t" $0}' | sort -f | cut -f2
}

# One line per repo: "<path>\t<display>", open workspaces first
list_projects() {
  local open=$("$workspace" list)
  local repos=$(local_repos)
  local open_rows="" closed_rows="" dir name parent branch

  while read -r dir; do
    name=$(basename "$dir")
    # Parent folder below ~/Moller ("" for top-level repos), or ~ for the dotfiles
    parent=${dir:h}
    if [[ "$parent" == "$HOME" ]]; then
      parent="~"
    else
      parent=${${parent#$HOME/Moller}#/}
    fi
    if echo "$open" | grep -qxF "$name"; then
      branch=$(git -C "$dir" branch --show-current 2>/dev/null)
      open_rows+=$(printf '%s\t%s● %s%-34s %s%-16s %s%s%s' "$dir" "$green" "$text" "$name" "$dim" "$parent" "$blue" "$branch" "$reset")$'\n'
    else
      closed_rows+=$(printf '%s\t  %s%-34s %s%s%s' "$dir" "$text" "$name" "$dim" "$parent" "$reset")$'\n'
    fi
  done <<< "$repos"

  printf '%s%s' "$open_rows" "$closed_rows"
}

# Caches the org's unarchived repos, newest push first, one per line:
# "<name>\t<pushed>\t<language>\t<visibility>\t<description>"
refresh_cache() {
  local repos
  repos=$(gh repo list "$org" --limit 4000 --no-archived \
    --json name,pushedAt,primaryLanguage,visibility,description \
    --jq '.[] | [.name, .pushedAt, (.primaryLanguage.name // ""), (.visibility | ascii_downcase), ((.description // "") | gsub("[\t\r\n]+"; " "))] | @tsv') || return 1
  mkdir -p "${cache:h}"
  print -r -- "$repos" | sort -t$'\t' -k2,2r > "$cache.tmp" && mv "$cache.tmp" "$cache"
}

# One line per org repo: "<dir or gh:name>\t<display>"; cloned repos point at their dir
list_remote() {
  if [[ "$1" == "--refresh" || ! -s "$cache" ]]; then
    refresh_cache
  elif [[ -n $(find "$cache" -mmin +60) ]]; then
    # Stale: list the cache now and refresh it in the background for next time
    refresh_cache >/dev/null 2>&1 &!
  fi

  local -A cloned
  local dir line
  local -a fields
  for dir in ${(f)"$(local_repos)"}; do
    cloned[${dir:t}]=$dir
  done

  while read -r line; do
    fields=("${(@ps:\t:)line}")
    if [[ -n "${cloned[$fields[1]]}" ]]; then
      printf '%s\t%s✓ %s%-34s %s%-12s %s%s%s\n' "${cloned[$fields[1]]}" "$teal" "$text" "$fields[1]" "$dim" "${fields[2]%%T*}" "$blue" "$fields[3]" "$reset"
    else
      printf 'gh:%s\t  %s%-34s %s%-12s %s%s%s\n' "$fields[1]" "$text" "$fields[1]" "$dim" "${fields[2]%%T*}" "$blue" "$fields[3]" "$reset"
    fi
  done < "$cache"
}

preview_remote() {
  local name=$1
  local -a fields=("${(@ps:\t:)$(awk -F'\t' -v n="$name" '$1 == n' "$cache")}")
  local width=$(( ${FZF_PREVIEW_COLUMNS:-60} - 2 ))

  print -r -- ""
  print -r -- " ${yellow}${name}${reset}"
  print -r -- " ${dim}github.com/$org/$name${reset}"
  print -r -- ""
  print -r -- " ${peach}not cloned${reset}  ${blue}${fields[4]}${reset}  ${teal}${fields[3]}${reset}  ${dim}pushed ${fields[2]%%T*}${reset}"
  if [[ -n "$fields[5]" ]]; then
    print -r -- ""
    print -r -- "$fields[5]" | fold -s -w "$width" | sed "s/^/ /"
  fi
  print -r -- ""
  print -r -- " ${dim}readme${reset}"
  gh api "repos/$org/$name/readme" -H "Accept: application/vnd.github.raw" 2>/dev/null |
    bat --language=md --color=always --style=plain --terminal-width="$width" | head -60 | sed "s/^/ /"
}

# Opens a local repo's or an org repo's GitHub page
browse() {
  if [[ "$1" == gh:* ]]; then
    gh repo view --web "$org/${1#gh:}"
  else
    (cd "$1" && gh repo view --web)
  fi
} >/dev/null 2>&1

# Prints the fzf actions that switch between local repos and the org
toggle_mode() {
  if [[ "$FZF_PROMPT" == "$org/ " ]]; then
    print -r -- "change-prompt(/ )+change-ghost(search projects)+change-footer($local_footer)+reload($self --reload)"
  else
    print -r -- "change-prompt($org/ )+change-ghost(search $org)+change-footer($remote_footer)+reload($self --reload)"
  fi
}

preview_project() {
  local dir=$1
  local branch=$(git -C "$dir" branch --show-current 2>/dev/null)
  local dirty=$(git -C "$dir" status --porcelain 2>/dev/null | wc -l | tr -d " ")
  local ahead=$(git -C "$dir" rev-list @{upstream}..HEAD --count 2>/dev/null)
  local behind=$(git -C "$dir" rev-list HEAD..@{upstream} --count 2>/dev/null)

  local git_status="${blue} ${branch}${reset}"
  if [[ "$dirty" -eq 0 ]]; then
    git_status+="  ${green}✓ clean${reset}"
  else
    git_status+="  ${peach} ${dirty} changed${reset}"
  fi
  [[ -n "$ahead" && "$ahead" -gt 0 ]] && git_status+="  ${teal}↑${ahead}${reset}"
  [[ -n "$behind" && "$behind" -gt 0 ]] && git_status+="  ${peach}↓${behind}${reset}"

  print -r -- ""
  print -r -- " ${yellow}$(basename "$dir")${reset}"
  print -r -- " ${dim}${dir/#$HOME/~}${reset}"
  print -r -- ""
  print -r -- " $git_status"
  print -r -- ""
  print -r -- " ${dim}files${reset}"
  eza --tree --color=always --level=1 --icons=always "$dir" | tail -n +2 | sed "s/^/ /"
  print -r -- ""
  print -r -- " ${dim}recent${reset}"
  git -C "$dir" log --color=always -5 --format=" %C(#7E9CD8)%h%C(reset) %s %C(#727169)%cr%C(reset)" 2>/dev/null
}

# Exported so the fzf callbacks (--toggle) build the same footers
[[ "$1" == "--pick" ]] && export PROJECTS_PICK=1
pick_keys=""
[[ -n "$PROJECTS_PICK" ]] && pick_keys="ctrl-e cd · ctrl-v nvim · "
local_footer="enter open · ${pick_keys}ctrl-o web · ctrl-g org · ctrl-x close · esc quit"
remote_footer="enter open/clone · ${pick_keys}ctrl-o web · ctrl-r refresh · ctrl-g local · esc quit"

case "$1" in
  # fzf callbacks; the prompt tells which mode the picker is in
  --reload)
    if [[ "$FZF_PROMPT" == "$org/ " ]]; then list_remote "$2"; else list_projects; fi
    exit
    ;;
  --toggle) toggle_mode; exit ;;
  --browse) browse "$2"; exit ;;
  --preview)
    if [[ "$2" == gh:* ]]; then preview_remote "${2#gh:}"; else preview_project "$2"; fi
    exit
    ;;
esac

pick_args=()
[[ -n "$PROJECTS_PICK" ]] && pick_args=(--expect=ctrl-e,ctrl-v)

pos_file="/tmp/.projects_fzf_pos_$$"
rm -f "$pos_file"

result=$(list_projects |
fzf --ansi \
    --layout=reverse \
    --border=none \
    --delimiter=$'\t' \
    --with-nth=2 \
    --accept-nth=1 \
    --tiebreak=index \
    --prompt="/ " \
    --ghost="search projects" \
    --info=inline-right \
    --separator="─" \
    --pointer=" " \
    --gutter=" " \
    --highlight-line \
    --no-scrollbar \
    --footer="$local_footer" \
    "${pick_args[@]}" \
    --footer-border=line \
    --preview-window=right:40%:border-left \
    --color='fg:#DCD7BA,bg:-1,hl:#7E9CD8,fg+:#DCD7BA,bg+:#363646,hl+:#7FB4CA,gutter:-1' \
    --color='prompt:#7E9CD8,query:#DCD7BA,ghost:#727169,info:#727169,pointer:#7E9CD8,marker:#76946A' \
    --color='border:#363646,separator:#363646,preview-border:#363646,footer:#727169,footer-border:#363646,spinner:#957FB8' \
    --bind="ctrl-x:execute-silent(echo \$(({n} + 1)) > $pos_file; $workspace close {1})+reload($self --reload)" \
    --bind="ctrl-g:transform($self --toggle)" \
    --bind="ctrl-r:reload($self --reload --refresh)" \
    --bind="ctrl-o:execute-silent($self --browse {1})" \
    --bind="load:transform:if [[ -f $pos_file ]]; then p=\$(cat $pos_file); rm -f $pos_file; echo \"pos(\$p)\"; fi" \
    --preview="$self --preview {1}")

[[ -z "$result" ]] && exit 0

# The selection is the last line (the first is the key pressed with --pick)
selected=${result##*$'\n'}
if [[ "$selected" == gh:* ]]; then
  dir="$HOME/Moller/${selected#gh:}"
  print -r -- "Cloning $org/${selected#gh:} into ${dir/#$HOME/~}" >&2
  if ! gh repo clone "$org/${selected#gh:}" "$dir" >&2; then
    read -sk1 "?Clone failed, press any key"
    exit 1
  fi
  result=${result%"$selected"}$dir
fi

[[ -n "$PROJECTS_PICK" ]] && { print -r -- "$result"; exit; }

"$workspace" open "$result"
