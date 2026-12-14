---
name: rust-concurrency
description: "Use for threaded or async Rust: Tokio tasks, locks, channels, atomics, blocking work, Send errors, async traits."
---

# Rust concurrency and async

Ask first: is the work waiting on I/O or using the CPU?

## Locks

- With low contention, a `std::sync::Mutex` is fine in async code. The guard must not live across an `.await`. [Tokio shared-state]
- Drop the guard by scope before the `.await`. A call to `drop(guard)` does not satisfy the compiler. A small non-async method that takes the lock also works. [Tokio shared-state]
- If the lock must stay held across an `.await`, use `tokio::sync::Mutex`. It costs more than the std mutex. [Tokio shared-state]
- Some mutex crates make the guard `Send`. The code then compiles and can deadlock. [Tokio shared-state]
- Mutex poisoning is advisory. Unsafe code must not rely on it for soundness. [std Mutex]
- If several values must change together, put them in one `Mutex`. [Atomics ch2]

## Tasks and channels

- A task that `tokio::spawn` runs must be `Send`. It must not borrow data from outside the task. Everything that the task holds across an `.await` must be `Send`. [Tokio spawning]
- Use bounded channels and pick a capacity. An unbounded queue can fill all memory. A full buffer makes `send().await` wait. [Tokio channels]
- Do not use blocking channels in async code. They block the thread. [Tokio channels]
- `std::sync::mpsc` uses the `crossbeam-channel` implementation since Rust 1.67. The `std` locks use futexes on Linux since Rust 1.62. Do not swap them out on old advice. Measure first. [Rust 1.67, Rust 1.62]

## Blocking and CPU work

- Run short blocking work with `spawn_blocking`. It has a large thread limit, so use a semaphore to bound CPU-heavy work. A started blocking task cannot be aborted. [docs spawn_blocking]
- Run CPU-bound work in a separate pool such as `rayon`. Return the result through a `oneshot` channel. [docs tokio crate]

## Cancellation

- The `select!` macro drops the futures that lose. For a cancellation safe future, dropping and recreating it has no effect. [docs select]
- Safe: `mpsc::Receiver::recv`, `TcpListener::accept`, `AsyncReadExt::read`. Not safe: `read_exact`, `read_to_end`, `write_all`, which can lose data. `Mutex::lock` and `Semaphore::acquire` lose their place in the queue. [docs select]

## Async traits

- `async fn` in traits is stable since Rust 1.75. [Rust blog async fn]
- A public trait with a bare `async fn` cannot say that its futures are `Send`. Use `trait_variant::make` for a `Send` version. [Rust blog async fn]
- These traits are not object-safe. For dynamic dispatch, use `#[async_trait]`. [Rust blog async fn]

## Runtime choice

- `async-std` is discontinued. RUSTSEC-2025-0052 names `smol` as the alternative. For servers, use Tokio. [RustSec async-std]

## Atomics

- Atomics are the base of all locks. The book builds its own locks as a teaching exercise. In product code, use the std or Tokio types. [Atomics ch1, ch9]
- `Relaxed` is the cheapest ordering. A release and acquire pair creates a happens-before link. [Atomics ch3]
