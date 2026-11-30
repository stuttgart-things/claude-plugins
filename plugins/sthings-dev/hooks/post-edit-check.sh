#!/usr/bin/env bash
# PostToolUse (Write|Edit|MultiEdit): format or lint the file that was just
# written, by its type. Only fast, local checks -- no tests, no builds.
#
#   *.go                    gofmt -w (goimports -w if installed)
#   *.k                     kcl fmt
#   .github/workflows/*.y*ml actionlint (if installed), else YAML syntax (yq)
#   *.sh, bash shebang      shellcheck (if installed)
#   */skills/*/SKILL.md     frontmatter: name == folder, description set
#
# A tool that is not installed is skipped. A failed check exits 2: its
# output goes to Claude as feedback, so it fixes the file.
set -u
in=$(cat) || exit 0
command -v jq >/dev/null 2>&1 || exit 0
file=$(jq -r '.tool_input.file_path // empty' <<<"$in" 2>/dev/null) || exit 0
[ -n "$file" ] && [ -f "$file" ] || exit 0

has() { command -v "$1" >/dev/null 2>&1; }
fail() { printf '%s\n' "post-edit check failed for $file:" "$1" >&2; exit 2; }

case "$file" in
  *.go)
    if has goimports; then out=$(goimports -w "$file" 2>&1) || fail "$out"
    elif has gofmt; then out=$(gofmt -w "$file" 2>&1) || fail "$out"; fi
    ;;
  *.k)
    has kcl && { out=$(kcl fmt "$file" 2>&1) || fail "$out"; }
    ;;
  */.github/workflows/*.yaml|*/.github/workflows/*.yml)
    if has actionlint; then out=$(actionlint "$file" 2>&1) || fail "$out"
    elif has yq; then out=$(yq '.' "$file" 2>&1 >/dev/null) || fail "$out"; fi
    ;;
  */skills/*/SKILL.md)
    dir=$(basename -- "$(dirname -- "$file")")
    fm=$(awk 'NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}' "$file")
    [ -n "$fm" ] || fail "no YAML frontmatter (--- ... ---) at the top"
    name=$(sed -n 's/^name:[[:space:]]*//p' <<<"$fm" | head -1)
    [ "$name" = "$dir" ] || fail "frontmatter name '$name' must match the folder '$dir'"
    grep -q '^description:[[:space:]]*[^[:space:]]' <<<"$fm" \
      || fail "frontmatter needs a description (when to load the skill)"
    ;;
esac

case "$file" in
  *.sh) lint_sh=1 ;;
  *) head -c 64 "$file" | head -1 | grep -Eq '^#!.*\b(ba)?sh\b' && lint_sh=1 || lint_sh=0 ;;
esac
if [ "$lint_sh" = 1 ] && has shellcheck; then
  out=$(shellcheck -S warning "$file" 2>&1) || fail "$out"
fi
exit 0
