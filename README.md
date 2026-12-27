```
██╗  ██╗ █████╗ ██╗   ██╗██████╗        ████████╗███████╗██████╗ ███╗   ███╗
██║  ██║██╔══██╗██║   ██║██╔══██╗       ╚══██╔══╝██╔════╝██╔══██╗████╗ ████║
███████║███████║██║   ██║██████╔╝██████╗   ██║   █████╗  ██████╔╝██╔████╔██║
██╔══██║██╔══██║██║   ██║██╔═══╝ ╚═════╝   ██║   ██╔══╝  ██╔══██╗██║╚██╔╝██║
██║  ██║██║  ██║╚██████╔╝██║               ██║   ███████╗██║  ██║██║ ╚═╝ ██║
╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚═╝               ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝     ╚═╝
```

Cross-platform terminal setup for macOS and Linux.

## Quick Start

Fresh machine? One command does everything:

```bash
curl -fsSL https://raw.githubusercontent.com/johnhaup/haup-term/main/bootstrap.sh | bash
```

Or step by step:

```bash
git clone https://github.com/johnhaup/haup-term.git ~/Projects/haup-term
cd ~/Projects/haup-term
./setup.sh           # adds bin/ to your PATH
source ~/.zshrc      # or ~/.bashrc
term-refresh         # installs tools and configures your shell
```

## Scripts

| Command | Description |
|---|---|
| `term` | Terminal cheatsheet. Run `term` for everything, or `term fzf`, `term wezterm`, etc. for a specific tool. |
| `term-refresh` | Installs dev tools and configures the shell. Detects OS (macOS/Linux) and package manager (Homebrew, apt, dnf, pacman). Idempotent. |
| `ad claude ["title"]` | Starts a Claude Code session in the current directory inside Agent Deck and attaches to it. The quoted string becomes the session title. Any other arguments go straight to `agent-deck` (`ad` alone opens the TUI). |
| `board` | One view of every piece of work Claude sessions have open on this machine. `board` alone is the live view; `board set` is what sessions call. See **The board** below. |
| `claude-handoff [dir]` | Installs the Claude Code handoff kit into a project: `docs/AGENT_CONTEXT.md` (loaded every session), an archive for pruned entries, and a Stop hook that blocks ending a turn that changed code without updating the doc. Idempotent. |
| `agent-continue <provider> [--model <id>] <handoff.md> [dir]` | Opens the handoff in a new WezTerm tab with the chosen client. The `claude-continue` shortcut still accepts Claude model and effort flags. |
| `gcp-android-signin [app-dir] [--testing <email>] [--print]` | Prints the Google Cloud console steps that let an Android app sign in with Google and use Drive (`drive.appdata` by default), filled in with the app's name, package, debug and upload SHA-1s, support email and privacy policy, read from `app.json`, `android/`, `credentials.json` and `ship.config.json`. In a terminal it pages one step at a time. Used by the `gcp-android-signin` skill. |

## What `term-refresh` installs

| Tool | Description |
|---|---|
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder for files, history, and anything piped in |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Smart `cd` that learns your most-used directories |
| [yazi](https://github.com/sxyazi/yazi) | Terminal file manager with vim-style navigation |
| [lazygit](https://github.com/jesseduffield/lazygit) | Terminal UI for git |
| [fd](https://github.com/sharkdp/fd) | Fast, user-friendly alternative to `find` |
| [bat](https://github.com/sharkdp/bat) | `cat` with syntax highlighting and git diffs |
| [eza](https://github.com/eza-community/eza) | Modern `ls` with tree view, git status, and icons |
| [htop](https://htop.dev) | Interactive process viewer |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Blazing fast `grep` alternative |
| [jq](https://github.com/jqlang/jq) | JSON processor for the command line |
| [ccache](https://ccache.dev) | Compiler cache for native iOS builds; `term-refresh` also exports `CCACHE_MAXSIZE`/`CCACHE_BASEDIR` so React Native builds share one 20 GB cache |
| [gh](https://cli.github.com) | GitHub CLI for PRs, issues, repos, and workflows |
| [gh-dash](https://github.com/dlvhdr/gh-dash) | GitHub dashboard TUI (`gh` extension) |
| [gh-enhance](https://github.com/dlvhdr/gh-enhance) | GitHub Actions monitor (`gh` extension) |
| [gh-stack](https://github.com/github/gh-stack) | Stacked pull requests. GitHub installs its skill under Claude and Codex links to the same files. |
| [Agent Deck](https://github.com/asheshgoplani/agent-deck) | Terminal session manager for Claude Code and other coding agents; sessions survive closing the terminal and can be listed and attached from other machines |
| [posting](https://github.com/darrenburns/posting) | Keyboard-driven TUI API client |
| [starship](https://starship.rs) | Cross-shell prompt |
| [fnm](https://github.com/Schniz/fnm) | Fast Node version manager |
| [bun](https://bun.sh) | Fast JavaScript runtime and package manager |
| [WezTerm](https://wezfurlong.org/wezterm/) | GPU-accelerated terminal (config linked to `~/.config/wezterm/wezterm.lua`) |
| [Handy](https://handy.computer) | Offline speech-to-text dictation, pastes into any app (plus `wtype`/`xdotool` on Linux) |
| [trash](https://github.com/ali-rantakari/trash) | Move files to Trash instead of `rm` (macOS only) |

## WezTerm

`term-refresh` links `config/wezterm.lua` to `~/.config/wezterm/wezterm.lua`, so every machine gets the same setup after a `git pull`. WezTerm reloads the config on save. Run `term wezterm` for the keys.

- **Version:** nightly builds, because the last stable release is from February 2024. `term-refresh` replaces a stable install with the nightly (Flatpak installs stay on stable). To get a newer nightly, run `brew upgrade --cask wezterm@nightly --greedy-latest` on macOS or `sudo apt update && sudo apt install wezterm-nightly` on Debian/Ubuntu, then restart the mux server as described below.
- **Theme:** Dracula (Official), a soft blue-black background.
- **Closing:** `Cmd+W` (pane; `Ctrl+Shift+W` on Linux), `Ctrl+Shift+W` on macOS (tab), closing a window and quitting never ask. The × button on a tab always asks, because tabs live in the background mux server and WezTerm prompts before closing those.
- **Tabs:** at least 32 columns wide (up to 56). Each tab is labeled with the name you gave it (`Cmd+Shift+R`, or `Ctrl+Shift+R` on Linux; an empty name goes back to automatic), else the folder name followed by the title the running program sets (Claude Code shows its current task, over `ssh` too, keeping its status symbol in front), else the folder name alone.
- **Sessions survive quitting:** tabs run in a background `wezterm-mux-server` that the window connects to, so quitting WezTerm or a crash leaves shells and Claude sessions running, and the next launch reattaches. Closing a tab or pane still ends it. After updating WezTerm, run `pkill wezterm-mux-server` (this ends every session) so the server runs the new version.
- **Status bar:** the right side of the tab bar shows the active pane's git branch and how many Claude sessions are working (◐) and how many tabs have an unread Claude reply (●).
- **Claude notifications:** when Claude finishes or needs an answer in a pane you aren't looking at, you get a system notification and its tab shows ● until you open it.
- **Font:** Geist Mono, which `term-refresh` installs (Homebrew on macOS, the GitHub release on Linux). JetBrains Mono, built into WezTerm, is the fallback.
- **Trying fonts:** `Cmd+Shift+F` (`Ctrl+Shift+Alt+F` on Linux) lists popular coding fonts and applies one to the current window without saving it. Fonts missing on a machine fall back to JetBrains Mono, which WezTerm includes.
- **Tab colors:** each new tab takes the next Dracula accent (purple, pink, cyan, green, orange, yellow, red, then around again) and keeps it while it's open, so neighboring tabs differ even in the same repo. The active tab is filled with that color; inactive tabs show it as text.

## Shared agent instructions

Edit the files in [agents](agents) and push to main. [AGENTS.md](agents/AGENTS.md) holds global guidance, [rules](agents/rules) holds coding standards and [interactive](agents/interactive) holds the board and session conventions. Project commands and exceptions stay in the app repo. Product decisions stay in the brain.

- `bin/agent-rules print` emits the complete instructions for any interactive client.
- `bin/agent-rules runner` emits the global and coding instructions for an unattended job. Prepend stdout to the job prompt, keep the job's permission limits and read the app's own instructions.
- `bin/agent-rules install` links the files into Codex and Claude. It keeps local Claude instructions, including the Linux services file, and refuses to overwrite unrelated rules.
- `bin/agent-rules sync` fast-forwards a clean main checkout from origin and refreshes the links. The Air can use `term-refresh` for the full terminal setup.

Codex reads `~/.codex/AGENTS.md` at session start. Claude reads its global file and links in `~/.claude/rules`. These paths point at the shared files. Provider-specific hooks and tools remain separate.

## Shared skills

Keep each workflow and its supporting scripts or references together in [agents/skills](agents/skills). Add a folder with a `SKILL.md` whose frontmatter includes a matching name and description. Run `bin/agent-rules install` to pick up new or removed folders. Existing links see edits immediately. Push to main for worker refresh before scheduled agent runs.

Both clients read the same directories through `~/.agents/skills` for Codex and `~/.claude/skills` for Claude. Invoke `$done-check` in Codex or `/done-check` in Claude. Any other client can run `~/Projects/haup-term/bin/agent-rules skills` and read the matching file. No provider login is needed to list skills.

Skills in `~/Projects/brain/skills` stay with the brain. The installer also exposes existing local Claude installs of `pipeline`, `gh-stack` and `screen-catalog` to Codex where available. Other local skills and synced collections are left alone. Repository-specific skills stay in their projects. The old cached `haup@haup-term` plugin is disabled by `term-refresh` to avoid duplicate instructions.

| Skill | What it does |
|---|---|
| `done-check` | Runs the project's own type check, lint and tests and reports results before work is called done |
| `verify-ui` | Checks the UI on the runner’s assigned device or an interactive simulator, emulator or browser |
| `init-repo` | Sets up shared repository instructions for Codex and Claude |
| `handoff` | Writes a short prompt a fresh session can pick the work up from and opens it in a new WezTerm tab via `agent-continue` |
| `plan-harness` | Turns a ticket into a harness (plan, per-task specs, context) a fresh session can execute, graded against the code by a fresh agent before handoff |
| `gcp-android-signin` | Walks you through the Google Cloud setup for Android Google sign-in and Drive sync, one step at a time, using the script of the same name |

## Claude Code hooks

**The board:** `bin/board` keeps a list of *threads*, pieces of work with open items, across every Claude session on the machine. A thread outlives its session: closing a terminal changes nothing, and a thread leaves the board when you resolve it (`r` in the view, or `board resolve <thread>`) or a session reports it done (`board set --done`). The rule `board.md` tells every session to run `board set` when a turn changes state: a one-line "where it stands", open items, a blocker, and links to tickets and PRs. Hooks (wired by `term-refresh` through `board install`) add what sessions forget: on `Stop` the thread records the session's last message, whether it ended on a question for you, and any ticket keys or PR links in it; `AskUserQuestion` marks it waiting; a new prompt marks it working; `SessionStart` shows the session the repo's open threads so it continues one instead of starting another. A thread belongs to the repo it was started in: a worktree counts as its main checkout, and a later `board set` from another folder does not move it. `board` (or `board top`) is the live view, grouped into **Waiting on you**, **In flight** (a session worked on it in the last 30 minutes), **Probably done**, **Unresolved** and **Done today**. Work usually finishes after its session is gone, so `board sweep` asks GitHub (through `gh`) where each linked PR and GitHub issue stands, and a thread where all of them are merged or closed moves to **Probably done**; the view runs the sweep itself every 15 minutes. Nothing is closed for you: `r` resolves the thread, `u` (or `board keep <thread>`) says it still has work left and puts it back under Unresolved until another of its links closes. In the view, a thread's open items, tickets and PRs are folded into counts on its row; `e` shows them under it (and hides them again): one row per open item, then the links. `board clear` (or `C` in the view, which asks first) empties the board in one go: every open thread is marked done as it is, and `board reopen <thread>` brings one back with its open items. A board longer than the pane scrolls with the selected thread. A thread's open items work as a to-do list: `i` adds an item to the selected thread, and `x` ticks the highlighted one off. Sessions do the same with `board set --close <item>` (and `--clear-open`); a session's `--open` replaces its own list but never drops an item you added by hand. `Tab` walks from the thread through its items and links and on to the next thread (Shift+Tab back), `Enter` opens the highlighted link, `o` opens them all; `a` (or `board add`) walks through the fields for a thread you add by hand. With no link picked, `Enter` resumes the thread's last session in its directory, or, when that session is still open, switches to its WezTerm tab instead of opening it twice (hooks record each session's process and terminal under `~/.local/share/board/sessions/`; with no record, a Claude pane sitting in the thread's directory counts). Bare ticket keys open through `board ticket <PREFIX> <base url>`: the key is appended (`board ticket PROJ https://x.atlassian.net/browse/`), or `{n}` takes its number, for GitHub issues (`board ticket my-app 'https://github.com/me/my-app/issues/{n}'` makes `my-app-12` a link; a lowercase key is only a ticket when its prefix is configured); GitHub PR numbers resolve through the repo's `origin`. Threads are JSON files in `~/.local/share/board/threads/`; nothing leaves the machine.

**Idle time in the status line:** `bin/claude-idle` adds `idle 12m` (time since Claude finished its last turn) to Claude Code's status line, in the color of the WezTerm tab the session is in. `term-refresh` wires it by running `claude-idle install`, which edits `~/.claude/settings.json` in place and leaves everything else in it alone: `claude-idle hook` as an async hook on `Stop`, `UserPromptSubmit` and `PreToolUse`, and `claude-idle statusline <your status line command>` as `statusLine.command` with `"refreshInterval": 5` (an interval you set yourself is kept). Re-running it changes nothing once wired. Claude Code does not re-run the status line when you send a prompt, so that timer is what clears the idle time (within 5 seconds) and keeps it counting; `claude-idle` reuses the wrapped command's last output while the payload is unchanged, so a tick stays cheap. With Agent Deck, its wrapper stays outermost (`agent-deck usage statusline-wrap -- claude-idle statusline agent-deck usage statusline-wrap`); `install` does that when Agent Deck's status line is already in place, so run `agent-deck hooks install` first.

**Compact before the cache expires:** coming back to a large session after its 1-hour prompt cache has expired reloads all of it. Set `CLAUDE_IDLE_COMPACT_TOKENS` (for example `"100000"`) under `env` in `~/.claude/settings.json` and `claude-idle` types `/compact` into an idle WezTerm tab in the last 10 minutes before that happens, when the reload would be at least that many tokens. It tries once per idle spell and only when the input box is empty: a draft, a dialog or anything it does not recognize is left alone. It runs from the status line, so nothing happens while the machine sleeps. Unset, it is off. `tests/claude-idle.sh` covers the rules.

## Supported Platforms

- **macOS** — Homebrew
- **Linux** — Homebrew if installed (e.g. Bazzite/Fedora Atomic), otherwise apt (Debian/Ubuntu), dnf (Fedora), pacman (Arch)
