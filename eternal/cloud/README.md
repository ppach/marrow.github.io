# Running the book's sims in the cloud

The home PC doesn't run sims. A Claude Code cloud session (a Linux machine, started from the Claude app or
claude.ai/code) runs them and pushes the results. The PC then renders the book from those results, which is quick
because every sim is already cached.

This works because every sim result is cached in `data/sim_cache/` (tracked in git), keyed only on things that are the
same on every machine: the request, the rotation file's lines, the code, and the wowsims commit. A result simmed in the
cloud is a cache hit at home.

## The guard at home

On Windows, `cached_wowsims()`, `wowsims_fights()` and `cached_sim()` stop with an error when a result isn't cached.
The error names the sim. To run it on the PC anyway, set `options(sims.local = TRUE)` before rendering. Off Windows
(a cloud session), sims run as usual.

## What goes to the cloud

- Any render that would stop on the guard: a new or changed sim, a changed rotation file or setup, or a wowsims
  update (a new commit makes every wowsims result stale).
- New sim sweeps and grids for the book.
- Anything that takes more than a few minutes of CPU.

Small things stay at home: reading code, `wowsims_sheet()`, and quick one-off answers (see "Question sims" below).

## Steps for the cloud session

Run these from the repository root.

1. Set up the machine. This takes a few minutes the first time.

   ```bash
   bash eternal/cloud/setup.sh
   ```

   The last line gives the wowsims commit and the number of cores. wowsims is updated to its latest master, the same
   as a home render does.
2. Run the sims by rendering the book, from `eternal/`:

   ```bash
   cd eternal && Rscript -e 'bookdown::render_book("index.Rmd", "bookdown::bs4_book")' 2>&1 | tee /tmp/render.log
   ```

   Run this in the background: a full re-sim takes about an hour on 12 workers, and longer on fewer cores
   (`wowsims_fights` uses up to 12). For one chapter, use `bookdown::preview_chapter("03-rage-on-crit.Rmd")`.
3. Check the log. `grep -E "Running (wowsims|simulation)" /tmp/render.log` lists what was simmed. The render must
   finish without errors.
4. Commit only the results. Don't commit `_book/` or `docs/`.

   ```bash
   git add eternal/data/sim_cache
   git commit -m "Eternal: sims @<wowsims short commit> (cloud)"
   git push -u origin HEAD
   ```

5. End the session with the branch name, the wowsims commit, the list of sims that ran, and anything the update
   printed under "commits touching sim/warrior ...". Those commits can change a rule that the text and
   `fight_sim.R` must follow (SIMS.md, "Keeping wowsims current").

## Back at home

1. Fetch the branch, then take its results:

   ```powershell
   git fetch origin
   git checkout origin/<branch> -- eternal/data/sim_cache
   ```

2. Render as usual (`Rscript deploy.R`). It should simulate nothing. If the guard stops, a key differs between the
   machines: look for the cause. Don't re-sim at home.
3. If the cloud's wowsims commit is newer than the PC's, the PC's render updates wowsims first. Both then key on the
   same commit. If wowsims moved again in between, the results are stale: run the cloud session again.

## Question sims

The quick "which is better" sims (the `wow-sim-first` skill: `simreq.py` and gear-sim) use files outside this
repository (`auction-watch/gear-sim` and the skill's own scripts), so a cloud session can't run them yet. They take
seconds, so they run at home. A large sweep of them belongs in the cloud: first move the helpers into a repository
that the cloud session can clone.
