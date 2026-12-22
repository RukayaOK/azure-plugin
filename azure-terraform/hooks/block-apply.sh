#!/usr/bin/env bash
# Stops the AI from changing Azure. Runs before every shell command the AI wants to run.
# Blocks:
#   - Terraform commands that change Azure or the state: apply, destroy, import, refresh, taint, untaint,
#     state rm/mv/push, force-unlock. In any form: terraform, make terra-apply, cd infra && terraform apply...
#   - az commands that create, change or delete, such as az group create or az rest --method put.
#     Reads (list, show, query) pass, and so do commands that only change this computer
#     (az login, az account set, az extension add).
# Blocking = print a deny decision and exit 2. Claude Code, Copilot and Cursor all read that as "don't run it".

input=$(cat)
msg='Blocked by the azure-terraform plugin: the AI reads Azure and stops at a plan. Commands that change Azure or the Terraform state are for people to run.'

deny() {
  printf '{"permission":"deny","permissionDecision":"deny","permissionDecisionReason":"%s","user_message":"%s","agent_message":"%s"}\n' "$msg" "$msg" "$msg"
  echo "$msg" >&2
  exit 2
}

# The command. Claude Code sends tool_input.command, Cursor sends command, Copilot sends toolArgs.
# Without jq, or if the input isn't JSON, check the whole raw input, so the guard still blocks.
cmd=$input
if command -v jq >/dev/null 2>&1 && printf '%s' "$input" | jq -e . >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | jq -r '
    .tool_input.command
    // .command
    // (.toolArgs | if type == "string" then (fromjson? // {}) else . end | .command?)
    // empty' 2>/dev/null)
fi
[ -n "$cmd" ] || exit 0

# 1. Terraform. (^|not a name character) stops "myterraform" or "terraform-docs" from matching.
terraform='(^|[^[:alnum:]_-])terraform([[:space:]]+-chdir=[^[:space:]]+)?[[:space:]]+(apply|destroy|import|refresh|taint|untaint|state[[:space:]]+(rm|mv|push)|force-unlock)([^[:alnum:]_-]|$)'
make_targets='(^|[^[:alnum:]_-])make[[:space:]]+([^;&|]*[[:space:]])?terra-(apply|destroy|refresh)([^[:alnum:]_-]|$)'
printf '%s' "$cmd" | grep -Eq "$terraform|$make_targets" && deny

# 2. az. Take each "az <words>" up to the first flag, then look at its words.
printf '%s\n' "$cmd" | grep -Eo '(^|[^[:alnum:]_-])az([[:space:]]+[a-z][a-z0-9-]*)+' | while read -r line; do
  set -- ${line#*az}
  case "$1" in account|login|logout|extension|config|cache|upgrade|version|find|interactive) continue ;; esac
  for word in "$@"; do
    case "$word" in
      create|delete|update|set|add|remove|purge|deploy|import|restart|start|stop|cancel|move|assign|invoke|run-command|reset|restore|rotate|regenerate|renew|scale|failover|swap|upload|attach|detach|enable*|disable*) exit 1 ;;
    esac
  done
done || deny
# az rest with a method that writes.
printf '%s' "$cmd" | grep -Eiq '(^|[^[:alnum:]_-])az[[:space:]]+rest([[:space:]].*)?(-m|--method)[[:space:]=]+(put|post|patch|delete)' && deny

exit 0
