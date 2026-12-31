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

## 4. Easy to scale horizontally

Running three replicas should be as easy as running one, even though
`.shared()` machines and sessions are server state. An app should get this
by configuration, not by building its own coordination.

- **One source of truth.** A shared backend for `StateStore` and `PubSub`
  (Postgres, which both apps already run, with LISTEN/NOTIFY for fan-out)
  behind the existing traits, chosen with one builder call. The in-memory
  store stays the default for a single pod and for tests.
- **Any pod, any request.** No sticky sessions: a session, an event or an
  SSE stream can land on any replica, and a transition committed on one is
  delivered to subscribers on all of them. Concurrent transitions on
  different replicas never lose an update (`StateStore::apply` versions).
- **Feeds and effects run once cluster-wide.** A `.feed()` for a shared
  machine runs on one replica at a time (a lease that moves when that pod
  dies), not once per pod. An effect runs once per committed transition.
- **No per-pod copies of shared state.** Apps keep state that every visitor
  shares in shared machines (or the shared store), not in process memory:
  jaydanhoward hit this three times (satellite clock, run/pause and speed,
  conjunction results; jaydh/jaydanhoward#97, #102, #103). CLAUDE.md should
  show the pattern, and Foster should make it the easy path.
- **Measured** by a test that runs two or three Foster routers in one process
  against one shared backend and checks: an event sent to replica A reaches
  an SSE subscriber on replica B (and how fast), concurrent events across
  replicas all apply, and a feed runs once. Quote memory and latency per
  replica before and after.

## Not goals

- New `fx-*` attributes, builder methods or server features that neither app
  uses. If an app needs one, the issue cites where that app works around its
  absence today.
  (Goal 4 is such a need: jaydanhoward runs 3 replicas today.)
- Rewrites, renames or reorganizations without a measured or app-facing
  benefit.
