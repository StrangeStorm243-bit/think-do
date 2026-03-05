# think-do

A Claude Code plugin that splits expensive planning (Opus) from mechanical execution (Sonnet) to save 60-70% on AI costs while maintaining architectural quality.

## The Idea

Not every token needs to come from the most expensive model. Architecture and judgment calls need Opus. Writing code from a detailed spec does not.

```
think (Opus) --> plan file --> do (Sonnet) --> code --> think (Opus reviews)
```

## Install

### As a Claude Code plugin (recommended)

```bash
# Add the marketplace
/plugin marketplace add StrangeStorm243-bit/think-do

# Install the plugin
/plugin install think-do@think-do
```

### Manual install

```bash
git clone https://github.com/StrangeStorm243-bit/think-do.git ~/.claude/plugins/cache/think-do/think-do/1.0.0
```

## Usage

### 1. Think (plan with Opus)

```bash
claude --model claude-opus-4-6
```

Use `/plan` or ask it to plan your task. Opus will:
- Brainstorm the approach
- Read relevant code
- Write a detailed plan to `.claude/plans/<task-name>.md`
- Include exact file paths, code blocks, test code, and verification commands

### 2. Do (execute with Sonnet)

```bash
# Single stream
claude --model claude-sonnet-4-6
> /execute-opus-plan .claude/plans/my-task.md

# Parallel streams with worktrees
claude --worktree stream-a --model claude-sonnet-4-6
claude --worktree stream-b --model claude-sonnet-4-6
```

Sonnet reads the plan and executes step by step, committing after each task.

### 3. Review (back to Opus)

Switch back to Opus to review Sonnet's output, resolve any blockers, and course-correct.

## What's in the Box

```
think-do/
  .claude-plugin/
    plugin.json              # Plugin metadata
    marketplace.json         # Marketplace catalog
  skills/
    opus-sonnet-workflow/
      SKILL.md               # Core skill: roles, plan format, rules
  commands/
    plan.md                  # /plan — start planning
    execute-opus-plan.md     # /execute-opus-plan — execute a plan file
  hooks/
    hooks.json               # Hook registration
    session-start.sh         # Auto-detect model role on session start
    run-hook.cmd             # Windows compatibility
```

## Plan File Format

Plans follow a structured format so Sonnet can execute without ambiguity:

- **Goal** — One sentence success criteria
- **Context** — Architecture decisions already made
- **Prerequisites** — Branch setup, dependencies, files to read
- **Tasks** — Exact files, steps, code blocks, verification commands
- **Boundaries** — What NOT to do
- **Escalation Triggers** — When to stop and flag for Opus
- **Verification** — How to prove all tasks are done

See the full template in `skills/opus-sonnet-workflow/SKILL.md`.

## When to Use

| Scenario | Use This? |
|----------|-----------|
| Multi-step feature (3+ tasks) | Yes |
| Phase-level implementation | Yes |
| Parallel development streams | Yes |
| Quick single-file fix | No, just do it |
| Exploration / research | No, use Opus directly |
| Debugging | No, needs Opus reasoning |

## Cost Comparison

| Approach | Estimated Cost |
|----------|---------------|
| Everything on Opus | ~$20-30/session |
| Opus plan + Sonnet execute + Opus review | ~$7-11/session |
| **Savings** | **~60-70%** |

## Works With

Compatible with the [Superpowers](https://github.com/obra/superpowers) plugin:
- `superpowers:brainstorming` — Use before writing plans
- `superpowers:writing-plans` — Plan format conventions
- `superpowers:using-git-worktrees` — Parallel Sonnet sessions
- `superpowers:verification-before-completion` — Opus review step
- `superpowers:finishing-a-development-branch` — After Opus approves

## License

MIT
