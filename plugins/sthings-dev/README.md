# sthings-dev

Building and releasing stuttgart-things Go services.

| Skill | Use |
| --- | --- |
| `go-service-bootstrap` | new Go service/CLI like claims/pvectl: files from the reference repo, workflows, release gate, first release v0.1.0 |
| `semver-start-v0` | semantic-release starts at v0.1.0 instead of v1.0.0 (`v0.0.0` tag on the first commit); also covers a repo released as v1.0.0 by mistake |
| `dagger-go-test` | Go tests through the Dagger Go module, finding a live SSH agent socket, HTTPS/API fallback without an agent |
| `wt` | **command only** (`/sthings-dev:wt <repo> <type>/<topic>` or `<repo> #<issue>`): worktree `~/projects/<short>-wt-<topic>` on a new branch from origin/main |

## Hooks

Active as soon as the plugin is enabled (`hooks/hooks.json`):

| Event | Files | What |
| --- | --- | --- |
| PreToolUse | `*.enc.yaml`, `*.enc.json`, … | **SOPS guard**: no direct Edit of encrypted files (use `sops set` / `sops edit`); a Write only if the content is SOPS ciphertext |
| PostToolUse | `*.go` | `goimports -w`, else `gofmt -w` |
| PostToolUse | `*.k` | `kcl fmt` |
| PostToolUse | `.github/workflows/*.y*ml` | `actionlint`, else YAML syntax via `yq` |
| PostToolUse | `*.sh`, bash/sh shebang | `shellcheck -S warning` |
| PostToolUse | `skills/*/SKILL.md` | frontmatter: `name` matches the folder, `description` set |

Tools that aren't installed are skipped. A failed check goes back to
Claude as feedback (exit 2), so it fixes the file. Only fast, local
checks: no tests or builds (those stay with `dagger-go-test`).

```text
/plugin install sthings-dev@stuttgart-things
```
