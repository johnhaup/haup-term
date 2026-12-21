# Shared agent guidance

## Core Principles

1. Don't assume. Don't hide confusion. Surface tradeoffs.
2. Minimum code that solves the problem. Nothing speculative.
3. Touch only what you must. Clean up only your own mess.
4. Define success criteria. Loop until verified.

## General

- **Package manager:** use the one the project's lockfile points to. With no lockfile, or in my own projects, use `bun` (`bun install`, `bun run`, `bun add`), never npm or yarn.
- **Run lean; delete what is no longer used** — files, components, utilities, types, package.json scripts, config entries, doc sections. If something is replaced, broken and unused, or absorbed elsewhere, remove it in the same change instead of keeping it "just in case" or flagging it for later. Git history keeps the old version.
- Always run the project's type check and lint after making code changes before considering a task done.
- If a task or feature is implemented fresh, but has numerous bugs or does not work at all, before band-aiding it, take the time to reassess the ask and the implementation to validate the initial plan was not flawed.

## Project context

- Read the repository's instructions in `AGENTS.md` and `CLAUDE.md` when present. Follow the app's handoff and verification requirements. In an app with a shared brain, consult its principles and the app's relevant decisions.
- The shared standards live in `~/Projects/haup-term/agents/rules/`. Read the rules there before coding unless the job already supplied them. Apply file patterns to matching files. The current job defines which actions are allowed. A read-only task stays read-only.
- Shared skills are listed by `~/Projects/haup-term/bin/agent-rules skills`. If your client has no skill discovery, use that list. Read the matching `SKILL.md` and its relevant supporting files on demand. Also check repo-specific skills in `.agents/skills/` and `.claude/skills/`. Skills never expand a job's permissions. In automated jobs, follow the assigned device, approval and release instructions and skip interactive workflows.
- In interactive sessions only, read `~/Projects/haup-term/agents/interactive/*.md` and, when working under ~/Projects, the local `~/Projects/CLAUDE.md` if present. Automated runner jobs use their job instructions instead. Never apply an interactive push-to-main rule to a runner job.

## Talking to me

- Keep answers short. For a ticket or a problem: what is wrong, what the fix is, what you need from me. A few lines.
- Do not hand over everything you found. Leave out findings, caveats and reasoning unless they change what I should
  decide; say in one line that there is more if there is.
