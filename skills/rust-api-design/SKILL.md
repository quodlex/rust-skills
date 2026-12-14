---
name: rust-api-design
description: "Use for the public API of a Rust crate: names, traits, types, builders, sealed traits, features, and semver."
---

# Rust API design

Ask first: what will the user of this API get wrong, and can a type prevent it?

## Names

- Casing follows RFC 430. A conversion name shows cost and ownership. [API C-CASE, C-CONV]
- `as_` is free and borrows. `to_` is costly, or it copies. `into_` consumes the value. A wrapper that holds one value offers `into_inner()`. [API C-CONV]
- A getter has no `get_` prefix. Write `first()`, not `get_first()`. Use `get` only for the one obvious thing to get. [API C-GETTER]
- A collection names its iterator methods `iter`, `iter_mut`, and `into_iter`. [API C-ITER]
- Keep names short and free of weasel words. [MS M-SHORT-NAMES, M-WEASEL-WORDS]

## Traits

- A new public type implements the common traits that apply: `Copy`, `Clone`, `Eq`, `PartialEq`, `Ord`, `PartialOrd`, `Hash`, `Debug`, `Display`, `Default`. Downstream crates cannot add them, because of the orphan rule. [API C-COMMON-TRAITS]
- Every public type implements `Debug`. A type with secret data gets a custom `Debug` that hides the secret, and a test proves it. [API C-DEBUG, MS M-PUBLIC-DEBUG]
- Use the standard conversion traits `From`, `TryFrom`, `AsRef`, and `AsMut`. [API C-CONV-TRAITS]
- Types are `Send` and `Sync` where possible. Add a compile-time test so a change cannot remove this. [API C-SEND-SYNC]
- Prefer a concrete type, then a generic, then `dyn Trait`. [MS M-DI-HIERARCHY]
- Write `async fn` instead of `fn -> impl Future` in normal code. [MS M-ASYNC-FN]

## Types that carry meaning

- Wrap a plain value in a newtype to keep two meanings apart, such as `Miles` and `Kilometers`. A newtype costs nothing at run time. [API C-NEWTYPE]
- Do not pass `bool` or `Option` where the meaning is unclear. Use an enum, so a call reads `Widget::new(Small, Round)`. [API C-CUSTOM-TYPE]
- For a type with many inputs, optional settings, or several forms, add a builder. A builder is a `TBuilder` type with chained methods and a final build method. [API C-BUILDER]
- A type that needs four or more start-up variants offers `Foo::builder()` and `.build()`. [MS M-INIT-BUILDER]
- A constructor is a static inherent method. [API C-CTOR]

## Flexibility

- Ask for the least that the function needs. If it only loops, take `I: IntoIterator`. [API C-GENERIC]
- Let the caller decide where to copy. Take ownership only for a function that needs it. Otherwise borrow. [API C-CALLER-CONTROL]
- Do not expose smart pointers or wrappers in a public API. [MS M-AVOID-WRAPPERS]

## Room to change

- Keep struct fields private. A public field fixes the layout and blocks checks of invariants. Public fields suit only plain C-style data. [API C-STRUCT-PRIVATE]
- To stop downstream crates from implementing a trait, seal it with a private supertrait. Then you can add methods without a breaking change. [API C-SEALED]
- A crate at 1.0 or later needs stable public dependencies. Do not leak the types of a dependency in your API. [API C-STABLE]
- Cargo features are additive. Turning one on must not remove behavior. Avoid features that exclude each other. [Cargo features]

## Semver

These changes are major:

- Rename, move, or remove a public item.
- Add a variant to an enum without `non_exhaustive`.
- Add a trait item without a default.
- Change a trait item signature.
- Tighten a generic bound.
- Remove a feature.

These changes are minor:

- Add a public item.
- Loosen a bound.
- Make an unsafe function safe.
- Add a feature.

[Cargo semver]

## Docs

- Document errors, panics, and safety in `# Errors`, `# Panics`, and `# Safety`. [API C-FAILURE]
- Give each public item an example that uses `?`, not `unwrap`. [API C-EXAMPLE, C-QUESTION-MARK]
- Fill the `Cargo.toml` metadata: description, license, repository, keywords, and categories. [API C-METADATA]
