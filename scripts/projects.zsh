#!/usr/bin/env zsh
# Project picker for the herdr prefix+p popup, styled after herdr's Go to picker.
# Open workspaces are listed first; enter opens a workspace, ctrl-x closes it.
# With --pick (used by the zsh projects function) it also accepts ctrl-e/ctrl-v and
# prints "<key>\n<dir>" instead of opening, leaving the action to the caller.

self="${0:A}"
workspace="${0:A:h}/workspace.zsh"

# Colours from herdr's built-in kanagawa theme
text=$'\e[38;2;220;215;186m'
dim=$'\e[38;2;114;113;105m'
blue=$'\e[38;2;126;156;216m'
teal=$'\e[38;2;127;180;202m'
green=$'\e[38;2;118;148;106m'
yellow=$'\e[38;2;192;163;110m'
peach=$'\e[38;2;255;160;102m'
reset=$'\e[0m'

# One line per repo: "<path>\t<display>", open workspaces first
list_projects() {
  local open=$("$workspace" list)
  # Sorted by repo name, ignoring case
  local repos=$(fd --hidden --type d --glob .git "$HOME/Moller/" "$HOME/.dotfiles" 2>/dev/null |
    sed 's|/\.git/*$||' | awk -F/ '{print $NF "\t" $0}' | sort -f | cut -f2)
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

case "$1" in
  --list) list_projects; exit ;;
  --preview) preview_project "$2"; exit ;;
esac

footer="enter open · ctrl-x close · esc quit"
pick_args=()
if [[ "$1" == "--pick" ]]; then
  footer="enter open · ctrl-e cd · ctrl-v nvim · ctrl-x close · esc quit"
  pick_args=(--expect=ctrl-e,ctrl-v)
fi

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
    --footer="$footer" \
    "${pick_args[@]}" \
    --footer-border=line \
    --preview-window=right:40%:border-left \
    --color='fg:#DCD7BA,bg:-1,hl:#7E9CD8,fg+:#DCD7BA,bg+:#363646,hl+:#7FB4CA,gutter:-1' \
    --color='prompt:#7E9CD8,query:#DCD7BA,ghost:#727169,info:#727169,pointer:#7E9CD8,marker:#76946A' \
    --color='border:#363646,separator:#363646,preview-border:#363646,footer:#727169,footer-border:#363646,spinner:#957FB8' \
    --bind="ctrl-x:execute-silent(echo \$(({n} + 1)) > $pos_file; $workspace close {1})+reload($self --list)" \
    --bind="load:transform:if [[ -f $pos_file ]]; then p=\$(cat $pos_file); rm -f $pos_file; echo \"pos(\$p)\"; fi" \
    --preview="$self --preview {1}")

[[ -z "$result" ]] && exit 0
[[ "$1" == "--pick" ]] && { print -r -- "$result"; exit; }

"$workspace" open "$result"
