# The board

Interactive sessions only. Skip this in automated runner jobs.

`board` (haup-term `bin/`) is John's one view of every piece of work open across interactive sessions on this machine. A thread is a piece of work with open items; it outlives the session. Keep it current, it costs one command.

- **When a turn changes state** (a new piece of work started, something merged or shipped, a question raised for John, a blocker hit, an item closed), end the turn with one `board set`. Not on every turn, and never for a question John asked that you answered.
- **One thread per piece of work**, not per session. The default thread is the repo. Use `--thread <short-name>` when the repo holds several unrelated efforts, and keep using the same name.
- **Fields:** `--title` once (what this is, five words), `--doing` every time (where it stands, one line, present tense), `--open <item>` for each unresolved item (the list replaces the old one, so pass all of them), `--close <item>` to tick one item off when it is done (its text or a part of it; the rest of the list stays), `--clear-open` when none are left but the thread stays open (items John added himself in the view stay until ticked off), `--blocked <why>` when it waits on someone, `--link` for every ticket key, PR number or URL the work touches (a CI run id or page id is not a PR number: link its URL).
- **The note** is the thread's living summary, so the next session can start fresh instead of resuming a long one. Rewrite it (`--note <file>` or `--note -` from stdin, max 25 lines, replaces the old one) whenever you `board set` after real progress: what was decided and why, what was tried and ruled out, where things live, the next step. Only what a fresh session could not get from the code, the git log or the ticket. Rewrite it before a long session runs out of context.
- **Close it** with `board set --done` when the work is finished and verified, or when John says it is resolved. Do not close threads you did not open unless John asks.
- At session start the open threads for the repo are shown to you. Pick up the matching one; do not create a second thread for the same work. A thread belongs to the repo it was started in, from any worktree of it.

```sh
board set --thread payments-retry --title "Retry failed payments job" --doing "PR up, waiting on review" --open "load test on staging" --link PROJ-412 --link 88
board set --thread payments-retry --done
```
