#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit): files named *.enc.* are SOPS-encrypted.
# - Edit/MultiEdit on them: denied. Editing ciphertext breaks the MAC, and
#   editing a plaintext value there would put the secret into git.
# - Write: denied unless the new content is SOPS ciphertext (a sops: block
#   and ENC[...] values) -- no plaintext ever lands in an .enc file.
# Anything else, or a missing jq: allowed. Never blocks on its own errors.
set -u
in=$(cat) || exit 0
command -v jq >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty' <<<"$in" 2>/dev/null) || exit 0
case "$(basename -- "$file")" in
  *.enc.yaml|*.enc.yml|*.enc.json|*.enc.env|*.enc) ;;
  *) exit 0 ;;
esac

tool=$(jq -r '.tool_name // empty' <<<"$in")
deny() {
  jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse",
    permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

case "$tool" in
  Edit|MultiEdit)
    deny "$file is SOPS-encrypted (*.enc.*). Don't edit it directly: change values with 'sops set $file <path> <value>' (from an env var, never a literal secret in the command), or ask the user to run 'sops edit $file'." ;;
  Write)
    content=$(jq -r '.tool_input.content // empty' <<<"$in")
    if grep -q '^sops:' <<<"$content" && grep -q 'ENC\[' <<<"$content"; then
      exit 0
    fi
    if grep -q '"sops"[[:space:]]*:' <<<"$content" && grep -q 'ENC\[' <<<"$content"; then
      exit 0
    fi
    deny "$file is named *.enc.* but the content is not SOPS ciphertext. Write the plaintext to a file outside the repo (e.g. the scratchpad), then 'sops encrypt --output $file <plain>' and delete the plaintext." ;;
esac
exit 0
