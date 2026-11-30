## Update submission

This is a minor release, 0.3.0, following 0.2.0 (on CRAN since 2026-09-09).

### Changes that alter computed results

These change standings, playoff seeds or simulated results that users may
have stored from 0.2.0. They are deliberate corrections and are described in
NEWS.md.

* Conference tiebreakers now follow the conferences' published procedures:
  the MAC and Conference USA are dated epochs (new 2025 orders); the SEC,
  Big Ten, ACC and Big 12 "record against common opponents in order of
  finish" step compares only opponents every tied team played; and a
  multi-team tie restarts from the first step after any elimination. For
  the real 2025 season this moves the ACC title-game berth from Georgia
  Tech to Duke and the SEC pairing to Alabama and Georgia, matching the
  actual title games.
* The re-formed Pac-12's published 2026 tiebreaker procedure is
  registered from 2026 (separate two-team and multiple-team lists), and
  conference names spelled in full (e.g. "Sun Belt Conference") now get
  their conference's procedure instead of the generic cascade.
* `cfb_standings()` gains an `autobid` argument that it passes to
  `cfb_playoff_seeds()` when `playoff_seeds` is set; left `NULL`, the CFP
  rule follows the season, so pre-2026 seasons are seeded under the 2025
  rule. Before, every season was seeded under the 2026 rule.
* The default simulation generator uses college football home-field and
  margin-noise constants fitted on FBS results (2014-2025) instead of the
  NFL values inherited from nflseedR: home field goes from 20 to 59.4 ELO
  points and the margin standard deviation from 13 to 16.7 points. Both are
  now arguments; `home_field = 20, margin_sd = 13` restores the 0.2.0
  values.
* The default generator re-decides a simulated postseason tie by one point
  instead of three, matching the Python implementation. It changes the
  margin and the following ELO update of those games, which in practice only
  arise with `margin_sd = 0`.
* A regular-season game between two members of one conference that the
  schedule marks as non-conference no longer counts in the conference
  standings: `cfb_games_from_schedule()` carries the schedule's
  `conference_game` flag as a new `conf_game` column, and a `FALSE` keeps
  the game out of the conference record and the conference-game
  tiebreakers (it still counts in the overall record). This matters for
  the 2026 Pac-12 Flex Week and Mountain West non-conference meetings; on
  the real 2024-2025 seasons it moves ranks but no title-game berth.
* `cfb_games_from_schedule()` now returns `home_points` / `away_points`, so
  a mapped schedule reaches the SEC capped-scoring-margin tiebreaker
  instead of always skipping it.

### New features

* A second results generator, `cfbseedR_ratings_compute_results()`,
  simulates games from fixed team ratings (points, adjusted EPA per play or
  raw EPA per play) with defaults fitted on FBS results. It is offline,
  documented with a runnable example, and tested against a real 2025
  fixture. The ELO generator stays the default.

### Other changes

* `cfb_simulations()` aborts with a clear error when a game that still has
  to be simulated involves a team missing from `teams`, or an `NA` team
  name. Previously this silently produced `NA` results.
* The Notre Dame clause of the 2026 CFP rule also matches Notre Dame by its
  ESPN id.
* The test suite is no longer skipped on CRAN. All tests are offline, run
  against the bundled toy season, and take under a minute; tests that need
  gt or scales call `skip_if_not_installed()`.
* Examples are no longer wrapped in `\donttest{}`. They are all offline and
  each finishes in under 1.5 s. The `fmt_pct_special()` and
  `summary.cfbseedR_simulation()` examples are conditional on their Suggests
  packages (scales, gt) via `@examplesIf`.
* cfbfastR, knitr and rmarkdown were dropped from Suggests; nothing in the
  package, its tests or its examples uses them.
* The nflseedR authors, whose MIT-licensed code cfbseedR adapts, are now
  listed as copyright holders in DESCRIPTION and LICENSE.
* `Language: en-US` and an `inst/WORDLIST` were added, and the CITATION year
  is fixed instead of being taken from the current date.

## Test environments

R-hub ran on 35ccc954 and the final local check on e460556d, so both cover
the final package files. The GitHub Actions run is on b85f7880. The two
commits after it, up to 35ccc954, change build-ignored files (this file,
contributor docs, data-raw notes and the pkgdown config) and, in the
package itself, only spelling (British to American English): two words in
NEWS.md, one in the `cfbseedR_compute_results()` help page and one in an R
code comment. No code, example or test changed.

* local Windows 10, R 4.6.0 (ucrt), 2026-11-30: `R CMD check --as-cran
  --run-donttest --timings` on the uploaded tarball (built from a clean
  `git archive` of e460556d, whose package files are those of the
  uploaded commit), with an empty user `.Renviron` and NOT_CRAN unset:
  `Status: OK`. The PDF and HTML manuals build; the slowest example is
  `cfb_simulations()` at 2.9 seconds elapsed. Tests: 0 failures, 0 skips,
  374 passes. They report 2 warnings, "package 'future' / 'purrr' was
  built under R version 4.6.1", raised when the first `cfb_simulations()`
  call loads them: that machine's library is shared with R 4.6.1, so they
  are not raised by the package. An earlier local
  `devtools::check(cran = TRUE)` on 47d85e7d (tree identical to
  b85f7880, 2026-11-26) gave 0 errors, 0 warnings, 0 notes.
* GitHub Actions (R-CMD-check workflow, run 46070975553, 2026-11-27, on
  b85f7880): macos-latest (release), windows-latest (release),
  ubuntu-latest (release, devel)
* R-hub v2 (run 46362605677, 2026-11-30, on 35ccc954): linux, windows,
  macos and macos-arm64 (R-devel), and nosuggests; all `Status: OK`, no
  notes, testthat WARN 0 on each.
* win-builder not used (unreachable since 2026-11-24); Windows is covered
  by R-hub windows (R-devel) and GitHub Actions windows-latest (release).

## R CMD check results

0 errors | 0 warnings | 0 notes

Tests: 374 expectations passed, 0 failed, 0 skipped (nosuggests: 370
passed, 2 skipped), in under a minute.

## Reverse dependencies

There are no reverse dependencies on CRAN (checked 2026-11-29).

## Comments

* Long-form documentation is published as pkgdown articles at
  <https://cfbseedR.sportsdataverse.org/> rather than shipped as vignettes;
  the vignettes directory is excluded from the build.
* All examples and tests run offline against the bundled toy season
  (`cfb_games_example` / `cfb_teams_example`); no network access is
  required or attempted.
* No example or test sets a parallel future plan, so everything runs
  sequentially.
