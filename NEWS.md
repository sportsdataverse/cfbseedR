# cfbseedR (development version)

## Changes that alter computed results

* The 2024 season is seeded by its own rule: the four highest-ranked
  conference champions take seeds 1 to 4 (and the first-round byes), and the
  other eight teams follow in ranking order. `cfb_standings(playoff_seeds = )`
  picks it for a `season` column of 2024 or earlier, and
  `cfb_playoff_seeds()` and `cfb_simulations()` take it as
  `autobid = "2024"`. Before, 2024 was seeded straight by ranking, the 2025
  rule: with the committee's final ranking, Boise State was the 9 seed and
  Arizona State the 11, where the real bracket had them 3 and 4. The 12
  teams selected do not change. `autobid = "2025"` and `"2026"` are as
  before.

* CFP seeding is now restricted to FBS teams when `teams` has the optional
  `division` column. A team whose `division` is anything other than `"FBS"`
  (compared without regard to case or surrounding spaces, so cfbfastR's `classification` values
  `"fcs"`, `"ii"` and `"iii"` all count) is never seeded by
  `cfb_standings(playoff_seeds = )`, `cfb_playoff_seeds()` or
  `cfb_simulations()`, with or without `rankings`. Before, the fallback
  order without `rankings` (win pct, SOV, SOS, point differential) seeded
  an FCS team that had won its only game against an FBS opponent at win
  pct 1.000 - a `teams` table from `cfbfastR::cfbd_team_info(only_fbs =
  FALSE)`, which a simulation needs whenever an unplayed game involves an
  FCS team, put such teams in the 2026 CFP field. The `division` column is
  now carried onto the standings rows, which is how `cfb_playoff_seeds()`
  (whose signature is unchanged) sees it. Without a `division` column
  nothing changes: divisions are never guessed. An `NA` division counts as
  unknown and stays eligible.

# cfbseedR 0.3.0

## New features

* `cfbseedR_ratings_compute_results()` is a second results generator for
  `cfb_simulations()`: it draws each unplayed game from fixed team ratings
  instead of the default dynamic ELO. It takes a `ratings` table (`team`,
  `rating`, optionally `games`) and a `rating_type`: `"points"` (a rating in
  points per game, such as SP+ or FPI), `"adj_epa"` (opponent-adjusted net
  EPA per play) or `"raw_epa"` (net EPA per play). Each type has default
  `scale`, `margin_sd` and `home_field` values, the first two keyed by games
  played (for the EPA types a rating built on three games counts for less
  than one built on ten). The `"points"` and `"raw_epa"` defaults are a
  walk-forward fit on FBS-vs-FBS games 2014-2025
  (`data-raw/cfb_generator_constants.R` and `.md`); the `"adj_epa"` defaults
  are sportsdataverse-py's modern-era pregame-prediction constants, fitted to
  that package's `adj_net` rating. ELO stays the default. In the walk-forward
  test the ELO margin formula on CollegeFootballData's pregame ELO had the
  smallest error (MAE 12.94, against 13.10 for a least-squares points rating
  and 13.38 / 13.70 for the script's adjusted / raw EPA ratings); from about
  six games on the points rating is level with it. Two new articles cover
  the choice ("Choosing a results generator") and building the ratings from
  cfbfastR ("Ratings and EPA inputs").

## Changes that alter computed results

* `cfbseedR_compute_results()` now re-decides a simulated postseason tie by
  one point instead of three, as sportsdataverse-py's
  `cfb_compute_results()` does. The winner of the re-break is drawn the same
  way; the margin becomes +-1 instead of +-3, and so the ELO update after the
  game is smaller. Margins are rounded away from zero, so a tie needs a draw
  of exactly 0, which in practice happens only with `margin_sd = 0`.

* A game between two members of one conference no longer counts in the
  conference standings when the schedule marks it as non-conference.
  `cfb_games_from_schedule()` carries the schedule's `conference_game` flag
  as a new `conf_game` column, and `cfb_standings()` / `cfb_simulations()`
  leave a `REG` game whose `conf_game` is `FALSE` out of the conference
  record and every conference-game tiebreaker (it still counts in the
  overall record, and so in the Big 12 `total_wins` rung).
  Before, any regular-season game between two members counted, so the
  Pac-12's 2026 Flex Week games (played after the conference schedule ended
  on Nov 21) and Mountain West members' non-conference meetings would have
  entered the 2026 standings; the 2024-2025 non-conference meetings between
  ACC, Big 12 and American members change ranks but no championship-game
  berth. `NA` or a missing column keeps the old behavior.

* `cfb_games_from_schedule()` now returns the `home_points` / `away_points`
  columns that `cfb_standings()` documents it as emitting, so a mapped
  cfbfastR schedule reaches the SEC capped-scoring-margin tiebreaker instead
  of skipping it (in simulations, a tied group with a simulated conference
  game still skips it). sdv-py's `cfb_games_from_schedule()` already returned
  them.

* The MAC and Conference USA tiebreakers are now dated epochs that follow
  the published procedures. The MAC uses its 2024 order (common opponents,
  order of finish, opponents' win pct, then SportSource) through 2024, and
  from 2025 puts SportSource right after common opponents, then order of
  finish and opponents' combined conference win pct before the draw; the old
  entry stopped at SportSource and went to a draw (#16). Conference USA keeps
  its 2024 cascade (CFP clause, composite, APR) through 2024 and from 2025
  uses record vs common opponents, a common-opponent descent, the average
  computer ranking and opponents' combined conference win pct before the coin
  toss (#17).

* The SEC, Big Ten, ACC and Big 12 "record against common opponents in order
  of finish" tiebreaker now compares only opponents that every tied team
  played, as those conferences' published policies require ("common
  conference opponents played by all other teams involved in the tie").
  Before, a tier of tied opponents counted once each tied team had played any
  one team in it. The real 2025 ACC berth now goes to Duke (it went to
  Georgia Tech) and the real 2025 SEC pairing is Alabama then Georgia (it was
  Georgia then Ole Miss), matching the actual title games. The Sun Belt's
  "next highest position" rung is unchanged (#14).

* Multi-team tiebreakers now restart from the first rung whenever a rung
  eliminates a team, instead of continuing down the rung list with the
  survivors. The Big 12's published policy says "the multiple-team
  tiebreaker will repeat the tie-breaking procedure" after a team is seeded,
  and that a tie "reduced to two teams" gets the two-team procedure; the SEC
  restarts the same way. When a record-vs-common-opponents rung drops a third
  team and leaves two level, the pair's head-to-head now decides. Previously
  the cascade kept descending: e.g. a Big 12 field of Utah (clear), BYU,
  Arizona and Texas Tech dropped Texas Tech on common opponents but then
  handed the berth to Arizona on its Utah win, even though BYU had beaten
  Arizona and the two-team procedure gives it to BYU. A rung that keeps every
  candidate still advances as before.

* `cfbseedR_compute_results()`, the default simulation generator, now uses
  college football constants instead of nflseedR's NFL ones. The home-field
  bonus is 59.4 ELO points (2.38 points of margin; was 20, 0.8 points) and
  simulated margins are drawn with a standard deviation of 16.7 points (was
  13). Both were fitted on 8,551 FBS-vs-FBS games from 2014-2025, leaving
  out 2020 (script and output in `data-raw/cfb_elo_constants.R` and
  `data-raw/cfb_elo_constants.md`). They are the new arguments `home_field`
  and `margin_sd`, which `cfb_simulations()` passes through `...`;
  `home_field = 20, margin_sd = 13` restores the old behavior. Simulated
  results for a given seed change.

* `cfb_standings(playoff_seeds = )` gains an `autobid` argument and passes
  it to `cfb_playoff_seeds()`. Before, an `autobid` given to
  `cfb_standings()` was silently swallowed by `...`, so every season was
  seeded under the 2026 rule. Left `NULL` (the default), the rule now
  follows the season like the tiebreaker registry does: `season`-keyed
  games before 2026 are seeded under the `"2025"` rule (the 5
  highest-ranked conference champions) and 2026 onwards under `"2026"`;
  plain `sim` ids keep the current `"2026"` rule. Seeds for pre-2026
  `season`-keyed input change.

* The re-formed Pac-12 now has its published 2026 tiebreaker procedure
  (Pac-12 release of 2026-09-03) as a dated epoch from 2026; before 2026 it
  keeps the generic cascade. The procedure has separate lists for two teams
  and for three or more, and a tie reduced to two moves to the two-team
  list. Three or more teams: head-to-head (only when every tied team played
  the others), record vs all common conference opponents, record vs the
  next-highest common opponent down the standings, opponents' combined
  conference win pct, SportSource rating, coin toss. Two teams:
  head-to-head, the standings descent, common opponents, the CFP ranking of
  the Tuesday before week 13 (a new `cfp_ranking` rung fed by
  `tiebreaker_data$cfp_rankings`), SportSource rating, coin toss. Pac-12
  ranks for 2026 and for plain `sim` ids change.

* Conference names spelled in full (`"Sun Belt Conference"`,
  `"Pac-12 Conference"`, `"Southeastern Conference"`, `"CUSA"`, ...) now
  get their conference's registered tiebreaker procedure, as the short names
  do and as sdv-py already did; they used to fall through to the generic
  cascade. `cfb_playoff_seeds()` already accepted these spellings.

## Bug fixes

* The 2026 Notre Dame clause in `cfb_playoff_seeds()` now also recognizes
  Notre Dame by its ESPN team id `"87"`, so a teams table keyed by id no
  longer loses it silently. sdv-py already matched both.

* `cfb_simulations()` now aborts with a clear error when a team appearing in a
  game that still has to be simulated is missing from `teams`. Previously the
  missing team produced an `NA` rating, `rnorm()` returned `NA`, and the `NA`
  propagated through every remaining week - so the run either returned a season
  in which no team won a game, or failed much later with an unrelated complaint
  that `playoff_seeds` exceeded the number of teams. The check is deliberately
  limited to games awaiting a result: a PLAYED game against an unlisted
  opponent remains valid, exactly as it is in `cfb_standings()`, because
  standings only read results while simulation has to generate them. An
  unplayed game whose `home_team` or `away_team` is `NA` is rejected the same
  way and for the same reason - `standings_validate_games()` checks that those
  columns exist and rejects `NA` results, but never `NA` team names.

## Packaging and CRAN

* The test suite now runs on CRAN, reversing the 0.2.0 change that skipped
  every test there. All tests are offline against the bundled toy season;
  the ones that need gt or scales call `skip_if_not_installed()`.
* Examples are no longer wrapped in `\donttest{}`: they are all offline and
  fast, so CRAN's regular example run now exercises them. The
  `fmt_pct_special()` and `summary.cfbseedR_simulation()` examples run only
  when their Suggests packages (scales, gt) are installed, via `@examplesIf`.
* cfbfastR is no longer listed in Suggests. No code, test or example used it;
  `cfb_games_from_schedule()` still accepts its `load_cfb_schedules()` output.
  knitr and rmarkdown moved out of Suggests for the same reason (there are
  no package vignettes; they only knit README.Rmd and the pkgdown articles),
  and the unused high-resolution logo is no longer shipped.
* DESCRIPTION declares `Language: en-US`, and an `inst/WORDLIST` was added for
  spell checking.
* The citation year is pinned to 2026 instead of following the current date.
  `citation("cfbseedR")` now lists all three DESCRIPTION authors.
* Sebastian Carl and Lee Sharpe, the nflseedR authors whose MIT-licensed code
  cfbseedR adapts, are now listed as copyright holders in DESCRIPTION and
  LICENSE.

# cfbseedR 0.2.0

2026-season rules refresh (researched against official conference and CFP
sources, 2026-08-26).

* `cfb_playoff_seeds()` gains a season-keyed `autobid` policy. The new
  default `"2026"` implements the current CFP automatic-qualifier rule:
  the ACC / Big 12 / Big Ten / SEC champions are in regardless of ranking,
  the highest-ranked Group-of-6 team is in whether or not it won its
  conference, and Notre Dame is in when ranked inside the field.
  `autobid = "2025"` keeps the 2024-2025 rule (5 highest-ranked
  champions). `cfb_simulations()` passes the policy through.
* The conference tiebreaker registry is now **season-scoped**: each
  conference registers dated epochs, resolved per season (current rules
  for plain `sim` ids). The ACC's all-new 2026 policy (head-to-head, then
  SportSource Team Success Ranking, then a draw, with the
  alternate-game-count candidate-pool rule and the postseason-eligibility
  filter) applies from 2026; earlier ACC seasons keep the 2024 cascade.
* New official registry entries: **American**, **Conference USA**, and
  **Mountain West** (head-to-head / CFP-ranked-final-week clause /
  metric-composite procedures), and the **Sun Belt** (division format).
  The MAC entry now matches its published three-step procedure. The
  re-formed Pac-12 has not published a procedure and stays on the generic
  fallback.
* New rung primitives: `cfp_ranked_final_week` (fed by
  `tiebreaker_data$cfp_rankings`; the best-ranked tied team advances only
  if it won its final conference game) and `div_pct` (win pct vs
  same-division opponents).
* `cfb_simulations()` gains `tiebreaker_data` (external tiebreaker
  inputs, held static across simulations) so simulated standings use the
  same official rungs as `cfb_standings()`.
* The CUSA registry gains the policy's late `apr` rung (fed by
  `tiebreaker_data$apr`); the CFP auto-bid policy matches both short and
  full conference spellings (e.g. `"Southeastern Conference"`).
* CRAN preparation: every test skips on CRAN, every example is wrapped in
  `\donttest{}`, and the packaging metadata (LICENSE, cph, CITATION,
  `.Rbuildignore`, `.gitattributes`) was reviewed.
* `teams` gains two optional columns: `conf_division` (division-format
  ranking - the two division champions take `conf_rank` 1-2, as in the
  2026 Sun Belt) and `postseason_eligible` (an ineligible team cannot
  occupy a championship-game berth while its games still count).

## nflseedR surface parity

* **Parallel simulation.** `cfb_simulations()` gains `chunks` (default 8):
  simulations are split into contiguous blocks and dispatched with
  `furrr::future_map()`, so setting a parallel plan
  (`future::plan("multisession")`) spreads them across cores. Progress is
  reported through `progressr`. A given seed reproduces exactly for a fixed
  `chunks`, and a parallel plan gives bit-identical results to a sequential
  one -- but the RNG stream differs from a single unchunked pass, so output
  for the same seed changes if you change `chunks`.
* **`summary()` for simulations.** `cfbseedR_simulation` objects were classed
  but had no methods, so `summary()` fell back to R's generic list summary.
  There is now a `summary.cfbseedR_simulation()` gt method rendering the
  `overall` table grouped by conference, the counterpart of nflseedR's
  `summary.nflseedR_simulation()`.
* **`fmt_pct_special()`** formats probabilities the way simulation summaries
  want them: `<1%` instead of a flat `0%`, `>99.9%` instead of a false
  `100%`. Ported from nflseedR.
* **Exported example data.** `cfb_games_example` and `cfb_teams_example`
  replace the `read.csv(system.file(...))` dance in examples, mirroring
  nflseedR's `sims_games_example` / `sims_teams_example`.
* **`verbosity` on `cfb_simulations()`**, matching `cfb_standings()` and
  `nfl_simulations()`; `"NONE"` silences it completely. The simulation's
  tiebreak notes are now attached to the returned standings as well -- they
  were previously computed and discarded.
* **`ranks = "NONE"`** on `cfb_standings()` skips the conference-rank
  cascade entirely when you only need records, after nflseedR's `ranks`
  argument.
* New Imports: furrr, future, progressr. New Suggests: gt, scales (both
  only needed for `summary()` and `fmt_pct_special()`).

# cfbseedR 0.1.0

Initial release.

* `cfb_standings()` computes overall and conference standings with a
  documented generic tiebreaker cascade (win pct, head-to-head, common
  opponents, SOV, SOS, point differential, coin flip) gated by
  `tiebreaker_depth`.
* `cfb_playoff_seeds()` implements 12-team College Football Playoff
  straight seeding (5 highest-ranked conference champions guaranteed).
* `cfb_simulations()` simulates seasons week by week with a pluggable
  `compute_results` function and returns a classed `cfbseedR_simulation`
  list with standings, games, and aggregated probabilities.
* `cfbseedR_compute_results()` is the default ELO-based results generator,
  a faithful adaptation of `nflseedR_compute_results()`.
* `cfb_games_from_schedule()` maps `cfbfastR::load_cfb_schedules()` output
  to the engine games schema.
* `simulations_verify_fct()` verifies custom `compute_results` functions.

Adapted from [nflseedR](https://nflseedr.com) (MIT) by Sebastian Carl and
Lee Sharpe.
