# plan-harness reference

The quality bar the harness is written to and graded against, and the grader prompt.

## init.md

- [ ] Self-contained: assumes nothing from the planning session.
- [ ] Says what the reader is: the orchestrator, which starts one worker agent per task and does not implement tasks itself.
- [ ] Opens with mandatory reads: the repo's rules files, then `plan.md`, then every file in `specs/` and `context/`. Harness files and rules files kept outside the repo are absolute paths; rules files in the repo are relative to its root.
- [ ] Says the work happens in the directory the orchestrator was started in and that every repo path in the harness is relative to that checkout's root. Names no checkout by absolute path.
- [ ] States the ticket and the branch name, in the repo's own branch convention.
- [ ] Tells the orchestrator to follow the task table in `plan.md`: respect `Depends on`, start each worker with the task's model when model selection is supported, give it the task's spec and the rules files, and update `Status`.
- [ ] Lists deferred sub-issues and the ticket each belongs to.
- [ ] Holds no per-task implementation detail.
- [ ] Ends with one verification block: the repo's real lint, type check, test and format commands, written out. The type check line says zero errors in total, not zero new ones.
- [ ] Done criteria are a checklist, each item checkable on its own. "Tests pass" names the test files.

## plan.md

- [ ] Every task has a row with an ID, a spec, dependencies, a model and a status.
- [ ] Every task using a non-default model has a stated reason that is a real judgment call, not a gap in its spec.
- [ ] Parallel groups and check points are stated.

## Specs

- [ ] Every file to change is named by its exact path relative to the repo root, verified to exist. Every new file has its path and the existing file it is modelled on.
- [ ] The change is stated exactly. A small change is shown as a code block with enough surrounding code to place it.
- [ ] Places in a file are located by quoting the code there, never by line number. Line numbers go stale after the first edit.
- [ ] Tests: the test file, the number of cases to add or change, and the input and expected output of each.
- [ ] Anything out of scope that a worker might reach for is ruled out by name: "Do not implement X; deferred to TICKET-Y".
- [ ] Acceptance criteria and a done checklist close the spec.
- [ ] Check commands are not repeated per task. They live in `init.md`.

## Wrong and right

| Wrong | Right |
| --- | --- |
| "Update the import" | "Change `import { A } from './foo'` to `import { A, B } from './foo'`" |
| "Mirror the existing tests" | "Add 6 tests: [each one, with input and expected output]" |
| "No new TypeScript errors" | "Zero TypeScript errors in total; an error in any file blocks" |
| A diff of one changed line | The whole function or object with the change in place |
| A path copied from the ticket | A path confirmed to exist |
| A deferred task left unmentioned | "Do not implement X; deferred to TICKET-Y" |

## Grader prompt

Fill every `<...>` with an absolute path before starting the agent. Repo files resolve against this session's checkout.

```
You are a senior engineer grading an agent harness for zero-rework handoff. A fresh
session will execute it with no other context, so anything missing or wrong becomes
a stalled or wrong implementation.

Read the quality bar: <absolute path of this REFERENCE.md>
Read the repo's rules files: <rules files, one per line>
Read the harness: every file in <harness-dir>

Then check the harness against the code. Read each of these files and verify every
claim the harness makes about it (that it exists, what it contains, what the quoted
code looks like):
<file-list, one absolute path per line>

Score each 1-10 with one or two sentences of reasoning:
- Completeness: can a worker finish each task without asking a question?
- Correctness: are paths, quoted code and claims about the codebase accurate?
- Clarity: is each instruction open to only one reading?
- Verification: would the done criteria catch a subtly wrong implementation?
- Test guidance: are the test instructions specific, and right for the real test files?

Findings, most severe first:
🔴 Blocking: a worker will fail or build the wrong thing without this fix
🟠 Important: likely to cause rework
🟡 Minor: an improvement that blocks nothing

Give an overall grade out of 10 and the single change that would help most.
Return everything: each score, each finding with its reasoning, the grade.
```
