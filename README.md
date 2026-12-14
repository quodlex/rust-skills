# rust-skills

This project holds agent skills for writing Rust. They work with Claude Code, Codex, Antigravity, and any agent that reads `AGENTS.md`. The skills guide the builder agents of `telos-core` and any other Rust project.

Each rule in a skill comes from a source that the Rust project, a standards body, or a large engineering team publishes. The file [references.md](references.md) lists each source and explains each decision.

## Skills

| Skill | Use it for |
|---|---|
| `rust-ownership` | Ownership, borrowing, lifetimes, shared state, statics |
| `rust-errors` | Result, panic, error types, error docs |
| `rust-concurrency` | Threads, locks, channels, atomics, async code with Tokio |
| `rust-unsafe` | Unsafe code, FFI, the 2024 edition rules, Miri |
| `rust-api-design` | Public API shape, naming, traits, types, semver |
| `rust-performance` | Measuring and tuning speed and memory |
| `rust-project-setup` | Cargo layout, lints, MSRV, tests, CI, dependencies |

## Install

### With `npx skills`

The `skills` command line tool needs Node.js 22.20 or later. It finds the skills in `skills/` and detects the agents on your machine.

```sh
npx skills add quodlex/rust-skills --list     # show the skills
npx skills add quodlex/rust-skills            # install into the current project
npx skills add quodlex/rust-skills -g         # install for the user
npx skills add quodlex/rust-skills --skill rust-unsafe --agent claude-code codex
```

The tool puts the skills where each agent reads them. In a project, Claude Code reads `.claude/skills/`, and Codex and Antigravity read `.agents/skills/`.

### With the installer script

Clone this repository, then run the installer with the path of your project:

```sh
git clone git@github.com:quodlex/rust-skills.git
./rust-skills/install.sh /path/to/project
```

The installer copies each skill to `.agents/skills/` and to `.claude/skills/` in that project. Restart the agent after the install.

### Agents without skill support

Add the text of [AGENTS.snippet.md](AGENTS.snippet.md) to the `AGENTS.md` of your project. Its if/then rules tell the agent which `SKILL.md` file to read for each kind of task. The rules expect the skills in `.agents/skills/`, so run one of the installs above first.

## Format

Each skill follows the open Agent Skills format. It is a folder that holds a `SKILL.md` file. The file has `name` and `description` in its frontmatter and Markdown instructions below. The `name` matches the folder name. The skills use no field that is specific to one agent.

## Design rules

- Each skill has a short description of its use. The skills have no hooks and no router. The agent loads a skill that matches the task.
- A skill states a rule and the reason for it. It does not repeat what the agent already knows about Rust.
- A rule enters a skill after a published source confirms it.
