---
name: implement-issue
description: Implement a planned GitHub issue autonomously in its own worktree, test-first, and open a pull request with green CI. Use when the user wants to implement an issue that has the planned label.
argument-hint: <issue number>
---

# Implement issue

Once the plan is approved, work autonomously. Don't ask for step-by-step confirmation.

1. Read the issue with `gh issue view <n>`. Stop if it isn't `planned` (suggest `/plan-issue`), or if an issue under "Depends on" is still open (report which ones).
2. Create the worktree with devtools' `wt` (layout `~/code/Tallune/<worktree>`, config in `.devtools/devtools.yml`), from the main checkout:

   ```sh
   env -u TMUX wt new -i <n>
   ```

   It branches `feature/<n>_<title>` from `origin/main`, copies every git-ignored file from main (`master.key`, the SQLite databases in `storage/`, …) and prints the worktree's path. Without `TMUX` and a terminal it doesn't open or switch tmux sessions, so the user's tmux stays where it is. If the branch already has a worktree, it prints that one.

3. Call `EnterWorktree` with `path` set to the printed path, then set it up inside it:

   ```sh
   binsetup
   ```

4. Implement test-first, with logical commits.
5. Deviations from the plan:
   - Small ones: make them and note them for the PR.
   - Big ones (scope, data model, behaviour): stop, update the plan in the issue together with the user, then continue.
6. Run `/simplify`.
7. Run `/code-review`. Fix every valid finding, and keep track of what was fixed and what was skipped, with the reason.
8. `bin/ci` must pass.
9. Push and open the PR with `gh pr create`. Body:

   ```markdown
   Closes #<n>

   ## What changed
   ## Deviations from plan    (or "None")
   ## Review findings         (fixed, and skipped with reason)
   ## How it was tested
   ```

10. Watch CI with `gh pr checks --watch`. Fix and push until it's green.
11. Report the PR link and a summary in the chat, and how to try it: `wt open <path>` (or `dev`), then `bindev` for the server at `http://<worktree>.tallune.localhost`. Leave the worktree in place; `/cleanup` removes it after the merge.
