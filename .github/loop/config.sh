# shellcheck shell=bash
# Loop settings for Foster, sourced by the shared loop scripts (jaydh/ci,
# loop/scripts/lib.sh) from the checkout of main, never from a PR's tree.
# Every setting is described in jaydh/ci's loop/.github/loop/config.sh.
LOOP_REPO=jaydh/foster
LOOP_BOT=foster-agent
LOOP_PRODUCT=Foster
LOOP_DOC=docs/GOALS.md
LOOP_HUMAN_WORK="repo admin settings, homelab configuration, bumping the Foster rev in
jaydh/files or jaydh/jaydanhoward (their owner's call), or a new public API or
fx-* attribute that neither app has asked for"
LOOP_PROTECTED_SUMMARY="CI, dependencies, the server's identity, session and transition
handling, or agent tooling"
LOOP_STRICT_FOCUS="Check for weakened identity or session checks, a client able to send
events or payloads a machine doesn't allow, unbounded inputs or memory per
session or SSE stream, breaking changes to the public API or fx-* attributes
without a migration note, new dependencies that bloat the WASM client,"
LOOP_REVIEW_JUDGE="Foster is a library pinned by rev in jaydh/files and jaydh/jaydanhoward.
Does this PR fully do what the issue asks, move a goal in docs/GOALS.md forward
without regressing the others (correctness, client bytes, server cost), keep
both apps working (no breaking API or fx-* change without a migration note in
CLAUDE.md), have meaningful tests, and avoid needless complexity or
dependencies? Request changes on speculative features no app needs."
LOOP_GROOM_BRIEF="Read docs/GOALS.md and CLAUDE.md, skim the code, and look at how jaydh/files
and jaydh/jaydanhoward use Foster (gh api can read their code). Given what has
shipped and what is open, decide the next most valuable work toward those goals"
LOOP_GROOM_EXTRA="Every issue names the goal it serves and its evidence: a bug with a
reproduction, a measured cost (WASM bytes, allocations, latency, memory per
session), missing test coverage of existing behavior, or a concrete need in
one of the apps (cite the file where it works around Foster). Never add
speculative features: an earlier nightly loop on this repo that did was
removed (October 2026). Filing nothing is fine when nothing qualifies."
LOOP_DIGEST_SHIPPED="what the apps can rely on now that they couldn't before"
LOOP_DIGEST_EXTRA="- **Goals**: movement on each goal in docs/GOALS.md"

# The CLAUDE.md gate (the same as CI's Check job); runs in the sandbox with
# $jobs = the cargo job cap. CI's Workflow Lint job covers the workflows.
loop_checks() {
  cargo fmt --all --check \
    && CARGO_BUILD_JOBS=$jobs cargo clippy --workspace --all-targets --locked -- -D warnings \
    && CARGO_BUILD_JOBS=$jobs timeout --kill-after=30 "${CHECKS_TEST_TIMEOUT:-1800}" \
      cargo test --workspace --locked -- --test-threads="${CHECKS_TEST_THREADS:-4}" \
    && (cd crates/foster-client && cargo fmt --check \
      && CARGO_BUILD_JOBS=$jobs cargo clippy --target wasm32-unknown-unknown --locked -- -D warnings)
}
