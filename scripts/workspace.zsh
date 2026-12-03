#!/usr/bin/env zsh
# Herdr workspace helpers for the projects picker.
# Workspaces are matched by label, which herdr defaults to the directory basename.
#   workspace.zsh list          open workspace labels
#   workspace.zsh open <dir>    focus the workspace for <dir>, creating it if needed
#   workspace.zsh close <dir>   close the workspace for <dir>

workspace_id() {
  herdr workspace list 2>/dev/null |
    jq -r --arg name "$(basename "$1")" '.result.workspaces[] | select(.label == $name) | .workspace_id' |
    head -1
}

case "$1" in
  list)
    herdr workspace list 2>/dev/null | jq -r '.result.workspaces[].label'
    ;;
  open)
    id=$(workspace_id "$2")
    if [[ -n "$id" ]]; then
      herdr workspace focus "$id" >/dev/null
    else
      herdr workspace create --cwd "$2" --label "$(basename "$2")" --focus >/dev/null
    fi
    ;;
  close)
    id=$(workspace_id "$2")
    [[ -n "$id" ]] && herdr workspace close "$id" >/dev/null
    ;;
esac
