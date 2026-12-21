# Git safety

- Runner jobs only perform Git operations authorized by the job. Runner engineers push the assigned issue branch and open a PR. Never push a runner change directly to main, merge it yourself or bypass checks.
- In interactive coding sessions, commit and push verified work in John's own repos as directed by his local project instructions. Use a branch and PR for protected branches or repositories with a PR workflow. Never force-push.
- Other agents or people may be working in the same checkout. Never `git checkout -- .`, `git reset --hard`, `git clean`, or `git stash`. Revert only files you changed, one path at a time, after checking the diff is yours.
- Before committing, stage only your own files by path. If the tree holds someone else's work, leave it unstaged and say so.
- Never commit secrets: `.env*`, `credentials.json`, `*.key`, `*.p8`, `*.mobileprovision`.
