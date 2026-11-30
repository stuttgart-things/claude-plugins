---
name: wt
description: Create a git worktree next to a repo in ~/projects with the stuttgart-things naming - <short>-wt-<topic>, branch <type>/<topic>[-<issue>] from a fresh origin/main. Run only when the user calls /sthings-dev:wt.
argument-hint: <repo> <type>/<topic>[-<issue>] | <repo> #<issue>
disable-model-invocation: true
---

# New worktree

Arguments: `$ARGUMENTS`

## Naming

Worktrees live next to the repos in `~/projects`:

| | Pattern | Example |
| --- | --- | --- |
| Directory | `~/projects/<short>-wt-<topic>` | `mos-wt-xrlabel`, `machinery-wt-116` |
| Branch | `<type>/<topic>[-<issue>]` | `feat/owner-from-xr-50`, `chore/mos-v0.17.2` |

`<type>` is a Conventional Commit type (`feat`, `fix`, `chore`, `docs`, …),
because the PR title is checked as one.

`<short>`: `st` for `stuttgart-things`, `mos` for `machinery-order-service`,
`hv` for `harvester`; otherwise the repo name itself.

## Steps

1. **Resolve the repo**: `~/projects/<repo>` must be a git repo (main
   checkout, not another worktree). If it doesn't exist, stop and ask —
   don't clone without an OK.
2. **Branch and topic**:
   - Given `<type>/<topic>[-<issue>]`: use it as is.
   - Given `#<issue>`: read the issue (`gh issue view <n> -R stuttgart-things/<repo> --json title,labels`),
     propose `<type>/<short-slug>-<n>` (bug label → `fix`, else `feat`) and
     a directory, and wait for the user's OK.
   - Directory topic: the short slug, or the issue number if the slug is long
     (`machinery-wt-116`).
3. **Check**: the directory must not exist, the branch must not exist
   locally or on origin (`git ls-remote --heads origin <branch>`). If one
   does, show it and ask — reuse, or pick another name.
4. **Create** from a fresh main:
   ```bash
   git -C ~/projects/<repo> fetch origin main
   git -C ~/projects/<repo> worktree add -b <branch> ~/projects/<short>-wt-<topic> origin/main
   git -C ~/projects/<short>-wt-<topic> branch --unset-upstream 2>/dev/null || true
   ```
   (No upstream to `origin/main`: the first push then sets `-u origin <branch>`.)
5. **Report** the directory and branch in one line, and that the session
   can continue there (`cd` into it, or a new `claude` in that directory).

## Cleanup (only when the user asks)

After the PR is merged: `git -C ~/projects/<repo> worktree remove ~/projects/<short>-wt-<topic>`
and `git -C ~/projects/<repo> branch -d <branch>`. Never `--force` without
showing what would be lost (`git status`, unpushed commits).
