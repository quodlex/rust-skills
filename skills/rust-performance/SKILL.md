---
name: rust-performance
description: "Use to measure and improve the speed or memory use of Rust code, including benchmarks, profiling, build configuration, and allocations."
---

# Rust performance

Ask first: has anyone measured it?

## Order of work

1. Pick a realistic workload and measure. Mediocre benchmarking is far better than none. [Perf Book benchmarking]
2. Profile to find the hot code. Optimize only hot code. [Perf Book general-tips, profiling]
3. Change the algorithm or data structure first. These changes give the largest gains. [Perf Book general-tips]
4. Remove silly slowdowns before you add clever speedups. [Perf Book general-tips]
5. Measure again. Change one thing at a time. [Perf Book build-configuration]

## Measure

- A release build is often 10 to 100 times faster than a dev build. Never measure a dev build. [Perf Book build-configuration]
- Use Criterion or Divan for benchmarks. Hyperfine suits whole programs. The built-in `#[bench]` needs nightly. [Perf Book benchmarking]
- Wrap benchmark inputs and outputs in `std::hint::black_box`. It stops the compiler from removing the work. Do not use it to control program behavior. [std black_box]
- Profile with `perf`, `samply`, or a flamegraph. Use DHAT or `heaptrack` for allocations. For a release profile, set `debug = "line-tables-only"`. [Perf Book profiling]

## Build configuration

Try these in the release profile, one at a time. Cargo reads profile entries only from the root manifest. [Perf Book build-configuration, Cargo profiles]

| Option | Effect |
|---|---|
| `codegen-units = 1` | Raises run-time speed |
| `lto = "fat"` | Raises run-time speed |
| `panic = "abort"` | Raises run-time speed, no unwinding |
| Alternative allocator | Often faster, such as mimalloc or jemalloc |
| `-C target-cpu=native` | Faster, only for builds that stay on one machine type |
| Faster linker | Shorter link time |

## Allocations

- Heap allocations are moderately expensive. Profile first. [Perf Book heap-allocations]
- Use `Vec::with_capacity` to preallocate. Reuse a cleared collection in a loop. [Perf Book heap-allocations]
- Consider `SmallVec` or `ArrayVec` for small collections, and `Cow` to avoid a copy. Avoid needless `clone` and `format!`. [Perf Book heap-allocations]

## Iterators and bounds checks

- Do not call `collect` before a second loop over the result. Return `impl Iterator`. [Perf Book iterators]
- Use `extend` instead of collect then append. Use `chunks_exact` for fixed chunks. [Perf Book iterators]
- Iterate instead of indexing. Slice before the loop. Use `get_unchecked` as a last resort. [Perf Book bounds-checks]
