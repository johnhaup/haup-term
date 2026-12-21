---
name: init-repo
description: Set up or improve repository instructions for Codex, Claude Code or another coding agent. Use when asked to initialize a repo for agents, write AGENTS.md or CLAUDE.md, or add shared coding standards.
---

# Init repo

Give the next session in this repo what it cannot learn quickly from the code. Keep it short: every line loads into every session.

## 1. Read before writing

- `README`, `package.json` / `Package.swift` / `project.yml` / `pyproject.toml`, lockfile, CI workflows, lint and format config, existing `CLAUDE.md`, `AGENTS.md`, `.cursor/rules`, `.github/copilot-instructions.md`.
- `git log --oneline -20` for commit message style.
- Preserve the repo's existing source of truth and its provider-specific exceptions. If both files exist, check how they relate before editing.

## 2. Write the shared instructions

For a new setup use `AGENTS.md`. When both clients need an entry point, use a relative link or a short pointer from `CLAUDE.md`. Never replace an existing file or duplicate the shared text.

Include only what is true and not obvious:

- **Commands:** install, dev server, build, type check, lint, test, and how to run one test. Copy them from scripts and CI, and run each one you list.
- **Layout:** the few folders that matter and anything generated (never edit generated files; name the command that regenerates them).
- **Conventions that differ from defaults:** shared components to use (text, buttons, inputs), theme and spacing constants, state management, import alias, commit style.
- **Verification:** how to see a change working (simulator script, storybook, local URL).

Leave out generic advice, anything a linter already enforces, and long code samples.

## 3. Shared standards (optional)

John's standards already live under `~/Projects/haup-term/agents/rules/`. Keep personal rules out of the repo unless asked to share them with the team. Check for conflicts with local conventions before adding anything.

## 4. Handoff doc (optional)

For a repo where several sessions work over days, offer the handoff kit: `claude-handoff <repo>` from haup-term adds `docs/AGENT_CONTEXT.md` and a Claude-only Stop hook that keeps it current. Skip it for small or short-lived repos.

## 5. Finish

Show the user the instructions you wrote. Do not commit unless asked.
