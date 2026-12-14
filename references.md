# References

This file lists the sources behind each skill and explains each decision. Agents read the pages in December 2026. The latest stable Rust at that time was 1.100.1.

## How the sources were chosen

Rust has no single author like Martin Fowler. The authority sits with the teams and people who build the language and its core tools. Each source is one of these:

- The Rust project itself: the library team, the compiler team, the Cargo team, and the Rust blog.
- A named expert who wrote a standard text: the Rust Performance Book and Rust Atomics and Locks.
- A large organization that publishes a coding standard: Microsoft and the French national cybersecurity agency (ANSSI).
- The project that owns a tool: Tokio, the RustSec working group, Miri, and Cargo.

Personal blogs, video channels, and sites that earn from views are not sources. No rule in a skill rests on one.

A skill rule needs one source from this list. A rule with only a title in a source is not used. A tag in square brackets in a skill, such as `[API C-CONV]`, points to a row below.

## Sources

### Rust project documents

| Tag | Document | URL |
|---|---|---|
| Book | The Rust Programming Language (chapters 4, 9, 10, 11, 15) | https://doc.rust-lang.org/book/ |
| API | Rust API Guidelines, by the Rust library team | https://rust-lang.github.io/api-guidelines/ |
| Nomicon | The Rustonomicon (what-unsafe-does, safe-unsafe-meaning, ffi, unwinding) | https://doc.rust-lang.org/nomicon/ |
| Reference UB | Behavior considered undefined | https://doc.rust-lang.org/reference/behavior-considered-undefined.html |
| Edition Guide | Rust 2024: unsafe-extern, unsafe-attributes, unsafe-op-in-unsafe-fn, static-mut-references | https://doc.rust-lang.org/edition-guide/rust-2024/ |
| std | Standard library pages: Cow, LazyLock, OnceLock, Mutex, ptr, MaybeUninit, mem::uninitialized, mem::zeroed, CString, hint::black_box, keyword unsafe | https://doc.rust-lang.org/std/ |
| Rust 1.62 | Release post: futex locks on Linux | https://blog.rust-lang.org/2022/06/30/Rust-1.62.0/ |
| Rust 1.67 | Release post: mpsc uses crossbeam-channel | https://blog.rust-lang.org/2023/01/26/Rust-1.67.0/ |
| Rust blog async fn | Async fn and return-position impl Trait in traits | https://blog.rust-lang.org/2023/12/21/async-fn-rpit-in-traits/ |
| Cargo | Reference: workspaces, rust-version, resolver, features, semver, profiles, manifest lints, CI guide | https://doc.rust-lang.org/cargo/ |
| Clippy docs | Clippy lint groups and levels | https://doc.rust-lang.org/stable/clippy/ |
| rustdoc doc tests | Documentation tests | https://doc.rust-lang.org/rustdoc/write-documentation/documentation-tests.html |
| Miri | Undefined behavior detector, rust-lang/miri | https://github.com/rust-lang/miri |

### Expert texts

| Tag | Document | URL |
|---|---|---|
| Perf Book | The Rust Performance Book, by Nicholas Nethercote | https://nnethercote.github.io/perf-book/ |
| Atomics | Rust Atomics and Locks, by Mara Bos (free online edition) | https://mara.nl/atomics/ |

### Organization standards

| Tag | Document | URL |
|---|---|---|
| MS | Pragmatic Rust Guidelines, by Microsoft | https://microsoft.github.io/rust-guidelines/ |
| ANSSI | Secure Rust Guidelines, by ANSSI (marked unstable) | https://anssi-fr.github.io/rust-guide/ |

### Tool documents

| Tag | Document | URL |
|---|---|---|
| Tokio shared-state, spawning, channels | Tokio tutorial | https://tokio.rs/tokio/tutorial |
| docs spawn_blocking, tokio crate, select | Tokio API docs | https://docs.rs/tokio/latest/tokio/ |
| docs thiserror, docs anyhow | Crate docs | https://docs.rs/thiserror/ and https://docs.rs/anyhow/ |
| docs tracing | tracing API docs and the Tokio tracing page | https://docs.rs/tracing/ and https://tokio.rs/tokio/topics/tracing |
| RustSec | Advisory database, by the Rust Secure Code Working Group | https://rustsec.org/ |
| RustSec async-std | Advisory RUSTSEC-2025-0052 | https://rustsec.org/advisories/RUSTSEC-2025-0052.html |
| cargo-audit README | Tool for RustSec advisories | https://github.com/rustsec/rustsec/tree/main/cargo-audit |
| cargo-deny | Dependency graph linter | https://embarkstudios.github.io/cargo-deny/ |
| nextest | Test runner | https://nexte.st/ |

### Agent formats

| Tag | Document | URL |
|---|---|---|
| Agent Skills | The open Agent Skills specification (`name` and `description` required) | https://agentskills.io/specification |
| Codex skills | Codex docs: skills are read from `.agents/skills`, and `AGENTS.md` makes skill use mandatory | https://developers.openai.com/codex/skills |
| Antigravity skills | Antigravity docs: workspace skills live in `.agents/skills` | https://antigravity.google/docs/skills |

| skills CLI | `npx skills`: sources, discovery in `skills/`, agent paths | https://github.com/vercel-labs/skills |

## Decisions

### Agent support

| Decision | Source | Reason |
|---|---|---|
| One `SKILL.md` format with only `name` and `description` | Agent Skills | Claude Code, Codex, and Antigravity all read this format. |
| Install to `.agents/skills` and `.claude/skills` | Codex skills, Antigravity skills | Both docs name `.agents/skills`. Claude Code reads `.claude/skills`. |
| Add if/then rules to `AGENTS.md` | Codex skills | The Codex docs use short if/then rules in `AGENTS.md` to require skills. Agents without skill loading can follow the same rules. |
| Keep skills in `skills/` and add no manifest | skills CLI | The tool searches `skills/` and needs only `name` and `description`. A test run found all seven skills. |
| Quote each `description` in the frontmatter | skills CLI | A colon in an unquoted value is a YAML error. The tool skipped three skills until the values were quoted. |
| Do not add a tool-specific file such as `agents/openai.yaml` | Agent Skills | The file sets only interface metadata. The skills do not need it. |

The Codex pages disagree on the repository path. The main skills page says `.agents/skills`. The skill-creator page says `.codex/skills`. The installer uses the main page. The Antigravity docs also keep `.agent/skills` as a legacy path.

### Ownership

| Decision | Source | Reason |
|---|---|---|
| State the ownership and borrowing rules first | Book ch04 | The rules are the base of every borrow error. |
| Take ownership or borrow, never borrow then clone | API C-CALLER-CONTROL | The library team states this rule. |
| If the compiler asks for a lifetime annotation, write one | Book ch10-03 | Elision covers most cases. |
| Use `LazyLock` and `OnceLock` for globals | std LazyLock, OnceLock | The std types are stable since 1.80 and 1.70. This is also a judgment: the source repo named `lazy_static`, which the std types replace in new code. |
| Do not reference a `static mut` | Edition Guide | The 2024 edition denies it by default. |

### Errors

| Decision | Source | Reason |
|---|---|---|
| `Result` for expected failure, panic for bugs | Book ch09-03, MS M-PANIC-ON-BUG | The Book and Microsoft agree. |
| Panic means stop, not an error channel | MS M-PANIC-IS-STOP | Microsoft states it as a rule. |
| `expect` with a reason | MS M-PANIC-MESSAGE | A reason makes the panic traceable. |
| Error type traits and message style | API C-GOOD-ERR | The library team defines it. |
| `thiserror` in libraries, `anyhow` in applications | docs thiserror, docs anyhow | The `thiserror` docs say it stays out of your public API. The `anyhow` docs name applications. Neither page states the split in one sentence, so this skill draws it from both. |
| Error structs with a backtrace, `From` over `map_err` | MS M-ERRORS-CANONICAL-STRUCTS, M-FROM-ERROR | These are Microsoft rules for libraries. |

### Concurrency

| Decision | Source | Reason |
|---|---|---|
| No guard across `.await` for a std mutex | Tokio shared-state | The Tokio tutorial gives the rule and the deadlock risk. |
| Bounded channels | Tokio channels | An unbounded queue can fill memory. |
| `spawn_blocking` for short blocking work, a separate pool for CPU work | docs spawn_blocking, docs tokio crate | The Tokio docs state both. |
| Check cancellation safety before `select!` | docs select | The docs list safe and unsafe calls. |
| Drop the advice to replace std mpsc and Mutex | Rust 1.67, Rust 1.62 | The source repo said to use `crossbeam` and `parking_lot`. Both std types changed after that advice was common. The skill says to measure first. The release posts do not give speed numbers. |
| Do not use `async-std` | RustSec async-std | The crate is discontinued. The source repo still named it. |
| Atomics: use std types in product code | Atomics ch1, ch9 | The book builds locks as a teaching exercise. |

### Unsafe

| Decision | Source | Reason |
|---|---|---|
| Valid reasons for unsafe, and no unsound APIs | MS M-UNSAFE, M-UNSOUND, Nomicon safe-unsafe | Two independent sources agree. |
| `# Safety` section and `// SAFETY:` comment | std keyword unsafe | The std docs show both. The page does not call the comment a rule. |
| 2024 edition rules | Edition Guide | These rules are new since the source repo was written. The source repo showed `extern "C" { }` without `unsafe`. |
| Catch panics at the FFI boundary | Nomicon unwinding | The page says "you must absolutely" do it. |
| Bind a `CString` before `as_ptr` | std CString | The page shows the dangling pointer case. |
| ANSSI rules as a stricter profile | ANSSI | The guide is marked unstable. It also bans `mem::forget` and `Box::leak`. Most projects do not need that, so the skill labels it. |
| Run Miri | Miri | Miri finds many UB cases but cannot prove soundness. |

### API design

| Decision | Source | Reason |
|---|---|---|
| Naming, traits, newtypes, builders, sealed traits | API | The library team maintains the checklist. |
| Concrete type, then generic, then `dyn` | MS M-DI-HIERARCHY | Microsoft states the order. |
| Major and minor change lists | Cargo semver | Cargo owns the semver rules. |
| Features are additive | Cargo features | Cargo states it as a consequence of feature unification. |

### Performance

| Decision | Source | Reason |
|---|---|---|
| Measure, profile, then change one thing | Perf Book | The author states it in several chapters. |
| Algorithm first | Perf Book general-tips | The book says the largest gains come from algorithms and data structures. |
| Build options in the release profile | Perf Book build-configuration, Cargo profiles | The book lists them. Cargo profiles document the options. |
| `black_box` in benchmarks | std black_box | The std docs say to use it for benchmarking. |

### Project setup

| Decision | Source | Reason |
|---|---|---|
| Workspace inheritance for metadata, dependencies, lints | Cargo workspaces, MS M-CARGO-WORKSPACE | Cargo documents the tables. Microsoft recommends them. |
| `#[expect]` over `#[allow]` | MS M-LINT-OVERRIDE-EXPECT | Microsoft states it. |
| Do not enable the whole `restriction` group | Clippy docs | The docs say "emphatically" not to. |
| Warnings-clean CI with Clippy | Cargo CI guide | The guide shows the command and the variable. |
| `cargo audit`, `cargo deny`, Miri, `cargo hack` in CI | MS M-STATIC-VERIFICATION, RustSec, cargo-deny, Cargo CI guide | Microsoft lists the gates. The tool pages describe what each tool does. |
| `cargo nextest` plus `cargo test --doc` | nextest | The nextest page says it does not run doc tests. |

## Source repo content that was not ported

| Item | Reason |
|---|---|
| The router skill and the prompt hook | A hook that fires on most prompts adds about 3.4 KB of forced instructions each time. Descriptions do the routing. |
| Browser, actionbook, daily report, and skill creator skills | They scrape web pages and write the text into skills. This lets untrusted text become trusted instructions. |
| The domain skills (web, cli, embedded, fintech, iot, ml, cloud) | No source in this list backs them, and the text was short on facts. |
| Code navigation skills | They need an LSP tool and are not Rust practice. |
| Achievement scripts and bilingual keyword lists | They do not help the work. |
| `m09`, `m12`, `m13`, `m14` | The text is general advice that Claude already knows. |

## Limits

- The Microsoft pages give the guideline titles and text. The agents did not see the required and advised labels, so the skills do not cite those labels.
- The Clippy page is very long. The agents did not reach the entries for `undocumented_unsafe_blocks`, `missing_safety_doc`, `redundant_clone`, and `needless_pass_by_value`. The skills do not name these lints.
- The Atomics book gives no advice on a default memory ordering. The skill states only what the book says about `Relaxed` and release and acquire.
- The Unsafe Code Guidelines say that they are largely abandoned. No skill cites them.
- The `cargo-nextest` and `cargo-deny` pages do not name their maintainers. The skills do not claim any.
- The agents did not reach the rustfmt purpose page. The skills only say to run `cargo fmt`.
- Tool versions and the stable Rust version change. Check the pages again before a release of this project.
