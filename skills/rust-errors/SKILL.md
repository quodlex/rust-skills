---
name: rust-errors
description: "Use for Rust error types, Result versus panic, unwrap and expect, thiserror and anyhow, and error docs."
---

# Rust error handling

Ask first: is this failure expected, or is it a bug?

## Result or panic

- If failure is expected, return `Result`. It is a good default for a function that can fail. [Book ch09-03]
- If the program is in a bad state that the caller cannot fix, such as a broken invariant, panic. For such a bug, a library and an application both panic. [Book ch09-03, MS M-PANIC-ON-BUG]
- A panic means stop. Do not use panics to report errors to a caller. [MS M-PANIC-IS-STOP]
- `unwrap` and `expect` are fine in prototypes, tests, and examples. In other code, use them only for a certain value, and state the reason in `expect("reason")`. [Book ch09-03, MS M-PANIC-MESSAGE]
- Use `catch_unwind` as a last resort. After it, restart the application in a controlled way. [MS M-PANIC-CONTINUATION]

## Error types

- Each error type in a public `Result<T, E>` implements `std::error::Error` and is `Send` and `Sync`. [API C-GOOD-ERR]
- Never use `()` as an error type. Define a type, even a unit struct. [API C-GOOD-ERR]
- Write `Display` messages in lowercase, without end punctuation, and keep them short. Do not implement `Error::description()`. [API C-GOOD-ERR]
- Make an error a struct for one situation. It holds a backtrace, an optional upstream cause, and helper methods. [MS M-ERRORS-CANONICAL-STRUCTS]
- Implement `From<Other>` for the error type instead of repeating `map_err`. Use `map_err` for foreign types or to add context. [MS M-FROM-ERROR]
- A destructor must not fail. Give the type a separate method that can fail, such as `close`. [API C-DTOR-FAIL]

## thiserror and anyhow

- `thiserror` derives `std::error::Error`. It does not appear in your public API. Use it to define the error types of a library. [docs thiserror]
- `anyhow::Error` is one error type for application code. The `anyhow` docs name applications as the use. [docs anyhow]
- A library returns its own error type. An application can collect those errors in `anyhow::Error`.

## Documentation and callers

- Document the error cases in an `# Errors` section, panics in `# Panics`, and unsafe contracts in `# Safety`. [API C-FAILURE]
- Examples use `?`, not `unwrap`. Unwrapping an error must be a conscious choice of the user. [API C-QUESTION-MARK]
- Enforce the validity of input where it is practical. Use types to make invalid input impossible where you can. [API C-VALIDATE]
