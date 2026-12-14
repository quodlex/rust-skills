# telos-skills

This project holds Claude Code skills for writing Rust. The skills guide the builder agents of `telos-core` and any other Rust project.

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

The `skills` command line tool (Node.js 22.20 or later) installs from this folder. It finds the skills in `skills/` and needs no extra file.

```sh
npx skills add /path/to/telos-skills --list    # show the skills
npx skills add /path/to/telos-skills           # install into the current project
npx skills add /path/to/telos-skills -g        # install for the user
npx skills add /path/to/telos-skills --skill rust-unsafe --agent claude-code codex
```

The tool detects the installed agents and puts the skills where each agent reads them. This project is not yet on a Git host. After you publish it, use `owner/repo` as the source. If it sits inside a larger repository, use a `tree/<ref>/telos-skills` URL.

### With the installer script

Run the installer with the path of your project:

```sh
./install.sh /path/to/project
```

The installer copies each skill to `.agents/skills/` and to `.claude/skills/` in that project. Then add the text of `AGENTS.snippet.md` to the `AGENTS.md` of the project, and restart the agent.

| Agent | Where it finds the skills |
|---|---|
| Claude Code | `.claude/skills/` |
| Codex | `.agents/skills/` |
| Antigravity | `.agents/skills/` |
| Any other agent | The if/then rules in `AGENTS.md` point to the `SKILL.md` files |

For a user-wide install, copy the folders in `skills/` to the user skill folder of the agent. These folders are `~/.claude/skills/` for Claude Code and `~/.codex/skills/` for Codex. For Antigravity, read the current paths in its documentation.

## Format

Each skill follows the open Agent Skills format. It is a folder that holds a `SKILL.md` file. The file has `name` and `description` in its frontmatter and Markdown instructions below. The `name` matches the folder name. The skills use no field that is specific to one agent.

## Design rules

- Each skill has a short description of its use. The skills have no hooks and no router. Claude loads a skill that matches the task.
- A skill states a rule and the reason for it. It does not repeat what Claude already knows about Rust.
- A rule enters a skill after a published source confirms it.
