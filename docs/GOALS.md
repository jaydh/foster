# Goals

What the agent loops (see CLAUDE.md, "Autonomous workflow") work toward on
Foster. The product loop files issues against these, the reviewer judges PRs
by them, and the daily digest reports progress on each. The owner steers by
editing this file or commenting on the pinned "Project status" issue.

Foster exists for its two apps, jaydh/files and jaydh/jaydanhoward, which pin
it by rev. It changes when they need it. An earlier nightly loop that added
speculative features was removed (October 2026), and most of what it added
was deleted afterwards. So every change must serve a goal below, say which,
and show its evidence. Filing nothing is better than filing busywork.

## 1. Correct for its apps

- Bugs found in either app's use of Foster, fixed with a test that reproduces
  them (foster-core unit tests, foster-server tests, or the counter example's
  browser test).
- Every `fx-*` attribute and builder method documented in CLAUDE.md has tests
  for its documented behavior, including edge cases (empty lists, rapid
  repeated events, reconnects, stale versions).
- No breaking change to the public API or an `fx-*` attribute without a
  migration note in CLAUDE.md that the apps' owner can follow when bumping.

## 2. A small, fast client

- The WASM client ships on every page of both apps. Bytes matter: CI's Check
  job reports `foster_client.wasm` size (raw and gzip). PRs that touch the
  client state the before and after size; growth needs a reason.
- Hydration and DOM updates stay cheap: no re-rendering unchanged rows, no
  per-event allocations that can be avoided, no layout thrash.

## 3. A lean server

- Memory per session and per SSE stream stays bounded; idle streams cost
  nothing; feeds run only while watched.
- Transitions stay fast under concurrency (`benchmarks/` measures them; quote
  before and after numbers for performance work).

## Not goals

- New `fx-*` attributes, builder methods or server features that neither app
  uses. If an app needs one, the issue cites where that app works around its
  absence today.
- Rewrites, renames or reorganizations without a measured or app-facing
  benefit.
