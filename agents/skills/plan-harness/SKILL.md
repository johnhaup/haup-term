---
name: plan-harness
description: Turn a ticket into a plan, task specs and context for a fresh agent. Use when asked to plan or scaffold a task harness or run plan-harness. Review the harness against the code before handing it over.
---

# plan-harness

```
/plan-harness PROJ-123                  # ticket key
/plan-harness <ticket or issue url>
/plan-harness                           # then paste the ticket text
```

A harness is written for a reader with no memory of this session: a fresh agent session that acts as orchestrator, starts one worker agent per task, and checks their work. Everything it needs is in the harness or the repo.

Nothing here is specific to one repo. Phase 1 finds the repo's own rules, commands and conventions, and the harness states them literally.

Use only tools and delegation authorized for this session. When delegation is unavailable, do the research directly, make a separate review pass and disclose that the grade was not independent. Keep the same provider unless the user specifies another one.

## Phase 0 — Fetch the ticket

Fetch with whatever this repo's tickets live in: the Jira or Linear MCP tools, or `gh issue view <n> --comments` for GitHub issues. If no tool can reach it, ask the user to paste it.

Get the summary, description and acceptance criteria, every sub-issue (fetch each one in full), and any linked document. Do not go on with a partial ticket.

Then look for a harness this ticket already has: `ai/harnesses/<TICKET>-*` in the repo's shared project directory (see Phase 3). Another session or worktree may have written it. If one exists, show the user its path and the task statuses in its `plan.md`, and ask: resume it (skip to Phase 4, or straight to the hand over), replace it, or stop. Never overwrite one without asking.

## Phase 1 — Research

Research these areas first. Use parallel agents only when authorized.

- **Repo profile.** Read `ai/harness-profile.md` in the repo's shared project directory (see Phase 3) first. If it exists, use it and skip this pass, re-checking only an entry that turns out to be wrong (a path that is gone, a command that fails). If it does not, build it. From `CLAUDE.md`, `AGENTS.md`, any rules file they point to, rules files kept beside the harnesses (`ai/*.md` in the shared project directory, see Phase 3), CI config and the lockfile: the rules files a worker must read, the exact lint, type check, test and format commands, and the branch naming convention (check `git log` and recent branches when the docs do not say).
- **Path check.** Every file, component, hook, store or endpoint the ticket names: does it exist where the ticket says, and does it look like the ticket claims?
- **Closest existing pattern.** The nearest existing implementation of what the ticket asks for, so specs point at it instead of inventing one.
- **API shape**, when the ticket touches an API. Read the real resolver, route or schema. If it lives in another repo, find that repo from `CLAUDE.md` or ask.
- **Old implementation**, when the ticket is a migration or a port. Read the source being replaced.

Every finding carries a file path. Wait for all of them.

**Save the profile.** After the grill, write what holds for every ticket in this repo to `ai/harness-profile.md`: rules files, check commands, branch convention, related repos and their paths (the backend, the app being migrated from), and anything the user had to tell you that the next ticket would need again. Facts only, under 30 lines. Update it whenever a later run corrects an entry.

## Phase 2 — Grill

Ask the user every question whose answer would otherwise make a worker stall or build the wrong thing. No cap on the number, but nothing a worker could settle by reading the code:

- A file, component or API shape in the ticket that does not match the codebase.
- A sub-issue that belongs to another ticket and should be deferred.
- An ordering constraint or missing dependency the research turned up.
- A product decision the ticket leaves open.
- Simple or complex harness (below), when it is not obvious.

The user can end the grill at any time. Write nothing until the answers are in.

## Phase 3 — Write the harness

**Where.** Outside the repo, in its shared project directory:

```
~/.agents/projects/<repo path with every character that is not a letter or digit replaced by ->/ai/harnesses/<TICKET>-<slug>/
```

The repo path is the main checkout, the first path `git worktree list` prints, even when this session runs in a worktree. Every worktree of a repo then shares one profile and one set of harnesses. Outside a git repo it is the directory this session runs in. If this repository already has a profile or harnesses under `~/.claude/projects/<same name>/ai/`, keep using that directory for both providers. Never fork existing state.

**Paths.** Harness files name each other by absolute path. Repo files are named relative to the repo root, never by absolute path, so the harness runs in whichever checkout the orchestrator is started in, not only the one it was planned in.

**Simple or complex.** Complex if any of these holds: more than 5 tasks, tasks that depend on each other, an architectural decision to record, or a migration.

```
simple/                 complex/
├── init.md             ├── init.md
└── plan.md             ├── plan.md
                        ├── specs/<task-slug>.md      one per task
                        └── context/<type>-<subject>.md
```

Context types: `api-reference-`, `existing-patterns-`, `architecture-`, `old-implementation-`. Write one only when two or more specs need it; otherwise the material goes in the spec.

**`plan.md`** holds the task table and is the only tracker. The orchestrator updates `status` in it as work proceeds.

```markdown
| ID  | Task | Spec | Depends on | Model | Status |
| --- | ---- | ---- | ---------- | ----- | ------ |
| T1  | ...  | specs/<slug>.md | - | default | pending |
```

Status is `pending`, `in_progress`, `done` or `blocked`. Above the table: phases if any, which tasks can run in parallel, and where the orchestrator stops to run the checks. In a simple harness there is no `specs/` folder: each task's spec is a section of `plan.md` and the Spec column names the section.

**Model per task.** Use the target provider's configured default or a model the user requested. Only apply the following aliases for Claude.

- `sonnet` is the default: the spec names the files, the change and the tests, and the worker follows it.
- `opus` only when the worker must still make a judgment the spec cannot settle: a design with no existing pattern, native or concurrency debugging, a migration whose call sites cannot be listed up front. Write the reason under the table. If the reason is "the spec is vague", fix the spec.

**Specs.** One per task, readable alone: a worker given only its spec and the repo's rules files should finish with no questions. The bar is in [REFERENCE.md](REFERENCE.md).

**Second look.** Read the whole set once it is written. If something only now looks wrong or undecided, ask the user. If nothing does, do not ask.

**`init.md`** is written last and is the orchestrator's entry point. It navigates; it holds no task detail. The bar is in [REFERENCE.md](REFERENCE.md).

## Phase 4 — Grade and patch

Each round:

1. List every repo file the harness names, as absolute paths in this session's checkout.
2. Fill the grader prompt in [REFERENCE.md](REFERENCE.md) and start a **fresh** agent with it. It gets no context from this session or from earlier rounds.
3. Show the user the grader's full output.
4. Fix every 🔴 and 🟠 finding. Apply 🟡 by judgment; ask the user when the fix is a product decision.

Stop when a round returns no 🔴 and no 🟠, or after round 3. A round that produced fixes is not a stopping point: grade again. If round 3 still has findings, list them for the user and let them decide whether to hand off.

## Hand over

Print the harness path and the command for the selected provider.

```
~/Projects/haup-term/bin/agent-continue codex <harness>/init.md <checkout path>
# For Claude
~/Projects/haup-term/bin/agent-continue claude --model sonnet <harness>/init.md <checkout path>
```

The checkout path is where the work happens: by default the directory this session runs in, which is the worktree when there is one, not the main checkout. Any other checkout of the repo works too. Do not run it. The user reads the harness first. Without `agent-continue`, tell them to open a session in the repo and paste `init.md`.
