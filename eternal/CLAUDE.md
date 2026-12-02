# Eternal book: notes for Claude

## Sims run in the cloud, not on this PC

The user wants every compute-heavy sim to run in a Claude Code cloud session, not on their PC. Full procedure:
`cloud/README.md`.

- **Before any render or sim run here**, expect the guard: on Windows, `cached_wowsims()`, `wowsims_fights()` and
  `cached_sim()` stop on a cache miss and name the sim. Don't get around it with `options(sims.local = TRUE)` unless the
  user asks for that run on the PC.
- **When sims are needed** (the guard stopped, a new or changed sim, a wowsims update, a sweep or grid), start a
  cloud session: `start_session` with `target: "cloud"`. Its brief says what to sim and why, and to follow
  `eternal/cloud/README.md`, "Steps for the cloud session". The session starts from this branch as pushed, so the
  code it needs (new sim code, rotation files, setups) must be committed and pushed first. Ask the user before
  committing or pushing.
- **A cloud session never reports back here.** When the user says it's done, or asks, fetch its branch, take
  `eternal/data/sim_cache` from it (`cloud/README.md`, "Back at home"), and render. The render should simulate nothing.
  Read the branch's last commit and the session's summary for "commits touching sim/warrior ..." before trusting new
  numbers.
- **Stays on this PC:** reading the sim code, `wowsims_sheet()` checks, rendering from the cache, and the quick
  question sims of the `wow-sim-first` skill (seconds each, with helpers outside this repo). A large batch of those
  question sims is cloud work too: say that it needs the helpers moved into a repo first.
