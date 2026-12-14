---
name: rust-unsafe
description: "Use for unsafe Rust, raw pointers, FFI, extern blocks, MaybeUninit, static mut, and the 2024 edition unsafe rules."
---

# Unsafe Rust and FFI

Ask first: is there a safe way to do this?

## When unsafe is allowed

- You must have a valid reason. Valid reasons are a new abstraction, a measured speed need, and FFI or platform calls. [MS M-UNSAFE]
- Do not use unsafe to shorten safe code, to bypass `Send`, or to bypass lifetimes. [MS M-UNSAFE]
- If misuse can cause undefined behavior (UB), mark the function or trait `unsafe`. Otherwise do not. [MS M-UNSAFE-IMPLIES-UB]
- An unsound abstraction is never acceptable. Safe code that uses your API must not be able to cause UB. [MS M-UNSOUND, Nomicon safe-unsafe]
- Unsafe code must not trust safe code it does not control. Do not assume that an `Ord` impl is correct. [Nomicon safe-unsafe]

## What unsafe allows

Five things: dereference raw pointers, call unsafe functions, implement unsafe traits, use mutable statics, and read union fields. Unsafe does not turn off other checks. [Nomicon what-unsafe-does]

The Reference lists the UB cases: data races, dangling or misaligned access, broken aliasing rules, invalid values, wrong ABI, and unwinding past a frame that cannot unwind. The list can change, so read the current page. [Reference UB]

## Document the contract

- Write a `# Safety` section on each `unsafe fn` and `unsafe trait`. It states what the caller must guarantee. [std keyword unsafe]
- Put a `// SAFETY:` comment above each `unsafe` block. It states why the contract holds. The std docs show this form. [std keyword unsafe]
- Keep the unsafe block small, and wrap it in a safe API.

## Edition 2024 rules

- `extern` blocks must be `unsafe extern`. Mark items `safe` or `unsafe`, for example `pub safe fn sqrt(x: f64) -> f64;`. The command `cargo fix --edition` cannot check the signatures. [Edition Guide unsafe-extern]
- Write `#[unsafe(no_mangle)]`, `#[unsafe(export_name = ..)]`, and `#[unsafe(link_section = ..)]`. [Edition Guide unsafe-attributes]
- An unsafe operation inside an `unsafe fn` needs its own `unsafe { }` block. The `unsafe_op_in_unsafe_fn` lint warns by default. [Edition Guide unsafe-op-in-unsafe-fn]
- References to `static mut` are denied. Use atomics, `Mutex`, `OnceLock`, `LazyLock`, or `&raw const` and `&raw mut`. No automatic fix exists. [Edition Guide static-mut-references]

## Pointers and memory

- A null pointer is never valid to read or write. Validity depends on the access and on provenance. [std ptr]
- Use `ptr::addr_of!` or `&raw` to make a raw pointer without a reference in between. [std ptr]
- `mem::uninitialized` is deprecated since 1.39. Use `MaybeUninit`. Zeroing a reference type is instant UB. The function `mem::zeroed` needs an all-zero pattern that is a valid value. [std uninitialized, std zeroed, std MaybeUninit]

## FFI

- Use `#[repr(C)]` for any type that crosses the boundary. Only `repr(C)` has a layout that matches C. [Nomicon ffi]
- A panic must not cross the boundary by accident. Catch panics at the boundary. If unwinding is intended, use an `-unwind` ABI such as `extern "C-unwind"`. [Nomicon unwinding, Nomicon ffi]
- `CString::as_ptr` gives a read-only pointer. A temporary `CString` drops at the end of the statement, so bind it to a local first. [std CString]
- Check pointers from C for null before use. Do not accept a foreign enum as a Rust enum. Do not implement `Drop` for a type that you pass by value to foreign code. [ANSSI ffi]
- Call `from_raw` only on values from `into_raw`. [ANSSI memory]
- For code with strict security needs, ANSSI also forbids `mem::forget` and `Box::leak`. Treat this as a stricter profile. [ANSSI memory]

## Test

Run `cargo +nightly miri test` on code with unsafe. Miri finds out-of-bounds access, use after free, misaligned access, invalid values, and data races. It tests one run and cannot prove soundness. [Miri]
