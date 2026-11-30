# cfbseedR Copilot Instructions

## Project Context

cfbseedR is an R package that simulates and evaluates college football
seasons: standings with a documented tiebreaker cascade, conference
champions, College Football Playoff (CFP) straight seeding, and
week-by-week season simulation with a pluggable results generator. It
adapts [nflseedR](https://nflseedr.com) (MIT, Lee Sharpe & Sebastian Carl)
to college football semantics. Docs: https://cfbseedR.sportsdataverse.org

## Exports (9 + 2 datasets)

`cfb_standings()`, `cfb_playoff_seeds()`, `cfb_simulations()`,
`cfbseedR_compute_results()`, `cfbseedR_ratings_compute_results()`,
`simulations_verify_fct()`,
`cfb_games_from_schedule()`, `fmt_pct_special()`, plus the S3
`summary.cfbseedR_simulation()`. Exported data: `cfb_games_example`,
`cfb_teams_example` — use these in examples, not `read.csv(system.file())`. User-facing engine functions use the `cfb_`
prefix; the two helpers mirror their nflseedR namesakes.

## Semantics rulings (do not change casually)

- `sov`/`sos` are **conference-REG-scoped**: computed over regular-season
  conference games only; `sov` over conference victories, `sos` over
  conference opponents; independents get `0.0`.
- `CONF_CHAMP` games count toward the overall record and decide
  `conf_champ`, but NOT toward the conference record/rank; matchups are
  simulated as scheduled.
- CFP straight seeding with season-keyed `autobid`: `"2026"` (default) =
  P4 champions regardless of ranking + best Group-of-6 team + Notre Dame
  top-12 clause; `"2025"` = 5 highest-ranked conference champions
  guaranteed; seeds strictly in ranking order (no champion bump).
- A `REG` game between two conference members is a conference game unless
  its `conf_game` (the schedule's `conference_game` flag) is explicitly
  `FALSE`; `NA` or a missing column keeps the both-members rule.
- Conference tiebreakers are season-scoped epochs (ACC 2026, MAC/CUSA 2025,
  Pac-12 2026 with its own two-team list); every elimination restarts the
  cascade at rung 1.
- `cfbseedR_compute_results()` defaults (`home_field = 59.4`, `margin_sd = 16.7`)
  are fitted in `data-raw/cfb_elo_constants.R`; keep them equal to sdv-py's.
  Both generators re-break a simulated postseason tie by +-1, as sdv-py does.
- `cfbseedR_ratings_compute_results()` defaults: `"points"` / `"raw_epa"` from
  `data-raw/cfb_generator_constants.R`; `"adj_epa"` from sdv-py's
  `cfb_prediction_constants` (keep equal; `fixtures/cfb_2025_ratings/expected.csv`
  is the shared parity oracle). ELO stays the default generator.
- Simulations are chunked and run through `furrr::future_map()`;
  `sims_run_chunk()` must stay self-contained (no shared state) or parallel
  workers break, and a parallel plan must match sequential bit-for-bit for
  a fixed seed and `chunks`.
- gt and scales are Suggests, reached only via `rlang::check_installed()`.
- These rulings are cross-validated against sportsdataverse-py's CFB
  standings implementation — keep the two reconcilable.

## Code Style

- Tidyverse style: snake_case, 2-space indent, native pipe `|>` (never
  `%>%`), `.data` pronoun inside dplyr verbs.
- Messaging via `cli::cli_abort()` / `cli::cli_inform()` — not
  `stop()` / `warning()` / `message()`.
- roxygen2 markdown docs with `@return` column tables; examples run
  outside `\donttest{}` (offline, under 5 s each). Run `devtools::document()`; never hand-edit `man/` or
  `NAMESPACE`.

## Testing

- testthat edition 3, fully offline against `inst/extdata/toy_games.csv` /
  `toy_teams.csv`. Run `devtools::test()`; R CMD check must stay
  0 errors / 0 warnings.
- Vignettes are `.Rbuildignore`d pkgdown articles and must run offline
  (`eval = FALSE` for cfbfastR network chunks).

## Commits & PRs

- Conventional Commits (`feat:`, `fix:`, `docs(pkgdown):`,
  `ci(actions):`, …); one logical change per commit.
- **Never add AI co-author trailers** (Copilot/Claude/etc.) to commits or
  PRs — the human author is the sole attributable contributor.
- `README.md` is generated from `README.Rmd` — edit the `.Rmd` and re-knit.

## Cheat sheet

There is a printable one-page reference for this package at
<https://sportsdataverse.org/cheatsheets/cfbplotR-cfb4th-cfbseedR.pdf>, one of [a set covering every SportsDataverse package](https://sportsdataverse.org/cheatsheets).
Keep it in mind when adding or renaming an exported function: the sheet is a
hand-built canvas, so a surface change means the sheet needs a revision too.
