---
name: rust-ownership
description: "Use for Rust move, borrow, and lifetime errors, and for choosing Rc, RefCell, Cow, or statics."
---

# Rust ownership and borrowing

Ask first: who owns this data, and for how long?

## The rules

- Each value has one owner. When the owner goes out of scope, the value drops. [Book ch04-01]
- At any time you can have one mutable reference or any number of shared references. References must always be valid. [Book ch04-02]

A borrow error means the code breaks one of these rules. Find the rule before you change the code.

## Function parameters

- If the function needs ownership, take the value. Do not take a reference and then call `clone()`. [API C-CALLER-CONTROL]
- If the function only reads the value, take a reference. [API C-CALLER-CONTROL]
- Ask for the least that the function needs. A function that only loops takes `impl IntoIterator`, not `&Vec<T>`. [API C-GENERIC]

## Lifetimes

- A lifetime annotation does not change how long a reference lives. It tells the compiler how the lifetimes of several references relate. [Book ch10-03]
- Elision covers most cases. Each reference parameter gets its own lifetime. With one input lifetime, the output uses it. With `&self`, the output uses the lifetime of `self`. [Book ch10-03]
- Elision does not infer everything. If the compiler asks for an annotation, write one. Do not add annotations before that. [Book ch10-03]

## Shared and interior state

- `Rc` shares read access to heap data. `Rc` and `RefCell` work in one thread only. For several threads, read `rust-concurrency`. [Book ch15-04, ch15-05]
- `RefCell` checks the borrow rules at run time. A broken rule makes the program panic. If you know the code follows the rules and the compiler cannot see it, use `RefCell`. [Book ch15-05]
- `Cow` borrows data and delays the clone. The clone happens at the first change or at the first need for ownership. [std Cow]

## Statics

- For a global value, use `std::sync::LazyLock` (stable since 1.80) or `OnceLock` (stable since 1.70). `LazyLock` fits a value that needs no extra input. [std LazyLock, std OnceLock]
- Do not add `lazy_static` or `once_cell` to new code. The standard library covers the same need.
- Do not take references to a `static mut`. In the 2024 edition the `static_mut_refs` lint denies it. Use an atomic, a `Mutex`, `OnceLock`, or `&raw const` and `&raw mut`. [Edition Guide static-mut-references]

## Error to question

| Error | Question |
|---|---|
| Use of moved value | Does the next use need ownership, or only a borrow? |
| Cannot borrow as mutable while borrowed | Do two parts of the code need the data at the same time? |
| Does not live long enough | Does the reference outlive its owner? Can the owner live longer? |
