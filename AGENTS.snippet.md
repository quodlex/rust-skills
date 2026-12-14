## Rust rules

This project uses the telos-skills for Rust. Each skill is a folder in `.agents/skills/` with a `SKILL.md` file. If your agent does not load skills by itself, read the named file before you start the task.

- If the task touches ownership, borrowing, lifetimes, `Rc`, `RefCell`, or statics, read `.agents/skills/rust-ownership/SKILL.md`.
- If the task touches `Result`, panics, error types, `thiserror`, or `anyhow`, read `.agents/skills/rust-errors/SKILL.md`.
- If the task touches threads, locks, channels, atomics, or async code, read `.agents/skills/rust-concurrency/SKILL.md`.
- If the task touches `unsafe`, raw pointers, FFI, or `extern` blocks, read `.agents/skills/rust-unsafe/SKILL.md`.
- If the task changes a public API, a trait, or a type that other crates use, read `.agents/skills/rust-api-design/SKILL.md`.
- If the task is about speed or memory use, read `.agents/skills/rust-performance/SKILL.md`.
- If the task touches `Cargo.toml`, lints, tests, CI, or dependencies, read `.agents/skills/rust-project-setup/SKILL.md`.
