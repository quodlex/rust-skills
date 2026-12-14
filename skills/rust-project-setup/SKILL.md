---
name: rust-project-setup
description: "Use to set up or review a Rust project: Cargo workspace, lints, edition, MSRV, tests, CI gates, dependencies, and logging."
---

# Rust project setup

Ask first: what must pass before a change merges?

## Layout

- Use one Cargo workspace for several crates. Put all crates in one flat folder and list each as a member. [MS M-CARGO-WORKSPACE, M-CRATES-IN-WORKSPACE, M-CRATES-FLAT-FOLDER]
- Share metadata with `[workspace.package]`, dependency versions with `[workspace.dependencies]`, and lint levels with `[workspace.lints]`. A member inherits with `workspace = true`. [Cargo workspaces]
- Set `default-features = false` on a workspace dependency, and let each member turn on the features it needs. [MS M-CARGO-WORKSPACE]
- If in doubt, split a crate. Smaller crates compile faster and stay modular. [MS M-SMALLER-CRATES]
- Put logic in `src/lib.rs` and keep `main.rs` thin. Integration tests cannot import a binary crate. [Book ch11-03]

## Edition and MSRV

- A new crate uses the latest edition. [MS M-LATEST-EDITION]
- Set `rust-version` to the oldest Rust that you support. Cargo then reports an error on an older toolchain. [Cargo rust-version]
- Edition 2024 needs Rust 1.85. It turns on resolver `"3"`, so Cargo prefers dependency versions that fit your `rust-version`. [Edition Guide, Cargo resolver]
- Raise the MSRV with care. Cargo treats a change of `rust-version` as a minor incompatibility. The simplest policy is to use the latest Rust. [Cargo rust-version, MS M-MSRV]

## Lints and format

- Run `cargo fmt` and `cargo clippy` on each change. Keep the main branch free of warnings. In CI, run `cargo clippy --all-targets --all-features --keep-going` with `CARGO_BUILD_WARNINGS=deny`. [Cargo CI guide]
- Set lint levels in the `[lints]` table, not in scattered attributes. [Cargo manifest lints]
- To override a project lint in code, use `#[expect(..., reason = "...")]`, not `#[allow]`. A stale `expect` produces a warning, so the override cannot outlive its need. Use `#[allow]` for generated code and macros. [MS M-LINT-OVERRIDE-EXPECT]
- Do not turn on the whole Clippy `restriction` group. Choose single lints on a case-by-case basis. [Clippy docs]

## Tests

- Put unit tests in the same file, in a `#[cfg(test)]` module. Put integration tests in `tests/`. Each file there is its own crate. [Book ch11-03]
- Doc tests run under `cargo test`. Use `?` in them with a hidden `main` or `# Ok::<(), E>(())`. [rustdoc doc tests]
- `cargo nextest` runs tests faster and isolates each test. It does not run doc tests, so also run `cargo test --doc`. [nextest]
- Run Miri on code that has unsafe. See `rust-unsafe`. [Miri]

## Dependencies and supply chain

- Run `cargo audit` in CI. It checks `Cargo.lock` against the RustSec advisory database. [RustSec]
- Run `cargo deny check` in CI. It checks advisories, licenses, banned crates, and sources. [cargo-deny]
- Check the MSRV in CI with `cargo hack check --rust-version`. [Cargo CI guide]
- Run `cargo audit` only on projects that you trust. [cargo-audit README]

## Logging

- A library emits `tracing` events and spans. An executable installs the subscriber. [docs tracing]
- Use structured fields and message templates. Do not put secrets in logs. [docs tracing, MS M-LOG-STRUCTURED]
