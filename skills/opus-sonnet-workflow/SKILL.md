---
name: opus-sonnet-workflow
description: Use when starting any multi-step implementation task to split planning (Opus) from execution (Sonnet), saving cost and time while maintaining quality
---

# Opus-Sonnet Workflow

## Overview

Split expensive thinking from mechanical execution across two model tiers. Opus plans, Sonnet executes. The plan file is the contract between them.

**Core principle:** Architectural decisions are worth Opus pricing. Writing code from a detailed spec is not.

**Announce at start:** "I'm using the opus-sonnet-workflow skill to [plan/execute/review] this task."

## When to Use

- Any task with 3+ implementation steps
- Phase-level work (features, refactors, migrations)
- Parallel execution streams (multiple worktrees)

**Don't use for:**
- Quick single-file fixes (just do it)
- Pure exploration/research (Opus should do this directly)
- Debugging (needs Opus-level reasoning throughout)

## The Split

```
OPUS (expensive, slow, smart)          SONNET (cheap, fast, reliable)
-----------------------------------    -----------------------------------
Brainstorm & architect                 Read plan, execute steps
Write detailed plan files              Write code, create tests
Design test strategies                 Run tests, fix lint
Review Sonnet's output                 Commit with descriptive messages
Course-correct on failures             Flag blockers (don't guess)
Make judgment calls                    Follow instructions literally
```

## Workflow

```dot
digraph workflow {
    rankdir=TB;
    node [shape=box];

    opus_plan [label="OPUS: Brainstorm + Write Plan\n(this session)"];
    save_plan [label="Save plan to\n.claude/plans/<name>.md"];
    user_launch [label="USER: Launch Sonnet session\nclaude --model sonnet"];
    sonnet_read [label="SONNET: Read plan file"];
    sonnet_exec [label="SONNET: Execute steps\nwrite code, run tests, commit"];
    blocker [label="Hit blocker?\nDesign flaw?" shape=diamond];
    sonnet_flag [label="SONNET: Stop & document\nwhat failed and why"];
    opus_review [label="OPUS: Review output\nor resolve blocker"];
    done [label="Done" shape=doublecircle];

    opus_plan -> save_plan;
    save_plan -> user_launch;
    user_launch -> sonnet_read;
    sonnet_read -> sonnet_exec;
    sonnet_exec -> blocker;
    blocker -> done [label="no blockers"];
    blocker -> sonnet_flag [label="yes"];
    sonnet_flag -> opus_review;
    opus_review -> save_plan [label="updated plan"];
}
```

## Determining Your Role

When this skill is invoked, determine which role you're playing:

```dot
digraph role_check {
    node [shape=diamond];
    "User said 'execute plan'?" -> "SONNET ROLE:\nFollow Sonnet Session Rules" [label="yes"];
    "User said 'execute plan'?" -> "Plan already exists\nfor this task?" [label="no"];
    "Plan already exists\nfor this task?" -> "OPUS ROLE (review):\nReview output, course-correct" [label="yes, completed"];
    "Plan already exists\nfor this task?" -> "OPUS ROLE (plan):\nFollow Opus Session Rules" [label="no"];
}
```

## Plan File Format

Plans live in `.claude/plans/` (repo-local) or `docs/plans/` (committed to repo).

**Every plan MUST use this structure:**

````markdown
# Plan: [Task Name]

> **Execution model:** This plan was written by Opus for execution by Sonnet.
> Run: `claude --model claude-sonnet-4-6` then say "Execute plan .claude/plans/<this-file>.md"

## Goal
[One sentence. What does success look like?]

## Context
[2-5 sentences. Why this exists, what architectural decisions were already made, what constraints apply.]

## Prerequisites
- [ ] [Branch/worktree setup needed]
- [ ] [Dependencies to install]
- [ ] [Files to read for context: `path/to/file.py:L10-50`]

## Tasks

### Task 1: [Name]

**Files:**
- Create: `exact/path/to/new_file.py`
- Modify: `exact/path/to/existing.py` (lines 45-60)
- Test: `tests/path/to/test_file.py`

**Steps:**
1. [Exact action with code block if non-trivial]
2. [Run command: `pytest tests/path -v`]
3. [Expected result: "3 passed"]

**Acceptance:** [How to verify this task is done]

### Task 2: [Name]
...

## Boundaries

**DO:**
- Follow steps exactly as written
- Commit after each task passes
- Run the specified verification commands

**DO NOT:**
- Make architectural decisions not in this plan
- Refactor code outside the listed files
- Add features not specified here
- Skip test steps

## Escalation Triggers

Stop and flag for Opus review if:
- A test fails for reasons not explained by the plan
- You need to modify files not listed in any task
- The plan's approach conflicts with existing code
- You're unsure about a design choice

When escalating, write to `.claude/plans/<name>-blockers.md`:
```
## Blocker: [short description]
**Task:** Which task you were on
**What happened:** Exact error or conflict
**What you tried:** Steps taken
**Question for Opus:** Specific decision needed
```

## Verification

After all tasks complete:
- [ ] Lint passes (e.g. `ruff check src tests`)
- [ ] Tests pass (e.g. `pytest`)
- [ ] No files modified outside the plan's file list
- [ ] Each task has a commit
````

## Opus Session Rules

When YOU are the **planning** model (Opus):

1. **Brainstorm first** — Think through the approach before writing the plan
2. **Read all relevant code** before specifying changes
3. **Write complete code** in the plan — never "add appropriate validation"
4. **Specify exact file paths** with line numbers where relevant
5. **Include test code** — Sonnet shouldn't design test strategies
6. **Define escalation triggers** specific to this task
7. **Include verification commands** with expected output

**Quality check before saving:** Could a skilled developer with zero context on this codebase execute every step without asking a question? If not, add more detail.

After saving the plan, tell the user:

```
Plan saved to `.claude/plans/<filename>.md`.

To execute, open a new terminal:
  claude --model claude-sonnet-4-6
  > Execute plan .claude/plans/<filename>.md

For parallel streams:
  claude --worktree <name> --model claude-sonnet-4-6
```

## Sonnet Session Rules

When YOU are the **executing** model (Sonnet):

1. **Read the entire plan first** before executing anything
2. **Raise concerns** before starting (missing files, unclear steps)
3. **Execute tasks in order** — don't skip ahead
4. **Run every verification** command listed
5. **Commit after each completed task**
6. **Stop on blockers** — write to blockers file, don't guess
7. **Don't improve** the plan — execute it as written

**Red flags that mean STOP:**
- "I think a better approach would be..." — No. Follow the plan.
- "Let me also refactor..." — No. Only files in the plan.
- "This test isn't necessary..." — No. Run every test specified.
- "I'll skip this step since..." — No. Execute all steps.

## Parallel Execution

For phases with independent streams, Opus writes one plan per stream:

```
.claude/plans/
  phase5-stream-a-backend.md    -> Sonnet worktree 1
  phase5-stream-b-frontend.md   -> Sonnet worktree 2
  phase5-stream-c-tests.md      -> Sonnet worktree 3
```

Launch parallel:
```bash
# Terminal 1
claude --worktree stream-a --model claude-sonnet-4-6
# "Execute plan .claude/plans/phase5-stream-a-backend.md"

# Terminal 2
claude --worktree stream-b --model claude-sonnet-4-6
# "Execute plan .claude/plans/phase5-stream-b-frontend.md"
```

Opus reviews all streams when done, resolves conflicts, merges.

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Vague plan steps ("add error handling") | Write the actual code in the plan |
| No escalation triggers | Sonnet guesses -> wrong architecture |
| Plan references code Opus didn't read | Always read files before specifying changes |
| Sonnet makes "improvements" beyond plan | Plan must say "DO NOT" explicitly |
| No verification commands | Sonnet can't prove tasks are done |
| Skipping Opus review | Bugs compound across tasks |

## Integration

- **superpowers:brainstorming** — Use before writing any plan
- **superpowers:writing-plans** — Plan format follows this skill's conventions
- **superpowers:using-git-worktrees** — Parallel Sonnet sessions use worktrees
- **superpowers:verification-before-completion** — Opus review after Sonnet finishes
- **superpowers:finishing-a-development-branch** — After Opus approves, merge the work
