---
name: cleanup
description: Remove worktrees and local branches whose pull requests are merged, then update main. Use after the user has merged a PR or asks to clean up.
---

# Cleanup

1. Get the merged PRs in one call (`gh pr list --state merged --limit 100 --json headRefName,headRefOid`) and match them against the local branches and `git worktree list --porcelain`. A branch only counts as merged if its tip equals the PR's `headRefOid`; otherwise it has new work (or a reused name) and is skipped and reported. Squash merges don't show up in `git branch --merged`, so ask GitHub.
2. Remove those worktrees with `wt rm <worktree>` from the main checkout: it also deletes the branch, kills the tmux session and releases the ports. Delete merged branches without a worktree with `git branch -D <branch>`. `wt rm` refuses a worktree with uncommitted changes: skip and report it, never pass `-f`.
3. In the main checkout, switch to `main` and pull.
4. Report what was removed and what was skipped.
