# CLAUDE.md — cfbseedR Development Guide

## Package purpose

cfbseedR simulates and evaluates college football seasons: standings with a
documented tiebreaker cascade, conference champions, College Football
Playoff (CFP) straight seeding, and week-by-week season simulation with a
pluggable results generator. It is an adaptation of
[nflseedR](https://nflseedr.com) (MIT, Lee Sharpe & Sebastian Carl) —
credit them in DESCRIPTION/README/vignettes when touching attribution.

- **License:** MIT. **Site:** https://cfbseedR.sportsdataverse.org
- **Branch:** `main` is default and release branch.

## Exports (8 + 1 S3 method + 2 datasets)

| Function | Role |
|---|---|
| `cfb_standings()` | Standings + conference ranks/champions (+ optional seeds; `autobid = NULL` keys the CFP rule by season) |
| `cfb_playoff_seeds()` | CFP 12-team straight seeding, season-keyed `autobid` policy (2026 default) |
| `cfb_simulations()` | Week-loop season simulator, returns `cfbseedR_simulation` list |
| `cfbseedR_compute_results()` | Default ELO results generator (nflseedR port; CFB-fitted `home_field` / `margin_sd`) |
| `cfbseedR_ratings_compute_results()` | Fixed-ratings results generator (`rating_type` points / adj_epa / raw_epa; bucketed `scale` / `margin_sd`) |
| `simulations_verify_fct()` | Contract checker for custom `compute_results` |
| `cfb_games_from_schedule()` | `cfbfastR::load_cfb_schedules()` → engine games schema |
| `summary.cfbseedR_simulation()` | S3 gt summary of a simulation (Suggests: gt, scales) |
| `fmt_pct_special()` | Probability formatter (`<1%` / `>99.9%`) |

Exported data: `cfb_games_example`, `cfb_teams_example` (the toy season;
prefer these over `read.csv(system.file(...))` in examples and docs).

Internal engine helpers live in `R/standings_utils.R` (mirrors nflseedR's
`standings_utils.R`/`standings_init.R` architecture).

## Binding semantics rulings

- **Conference-REG-scoped `sov`/`sos`:** all tiebreaker cascade quantities
  (head-to-head, common opponents, SOV, SOS, point differential) are
  computed over regular-season conference games only. `sov` is over
  conference victories, `sos` over conference opponents; independents get
  `0.0`. Do not widen to full-schedule scope.
- **`CONF_CHAMP` semantics:** conference championship games count toward
  the overall record and decide `conf_champ`, but do NOT count toward the
  conference record/rank. CONF_CHAMP matchups are simulated as scheduled,
  never re-derived from simulated standings.
- **Straight seeding + season-keyed auto-bids:** from 2025 seeds are assigned
  strictly in ranking order — champions are never bumped into the top 4. In
  2024 (`autobid = "2024"`) the 4 highest-ranked champions took seeds 1 to 4.
  `autobid = "2026"` (default): ACC/Big 12/Big Ten/SEC champions in
  regardless of ranking + the highest-ranked Group-of-6 team (champion not
  required) + Notre Dame (name or ESPN id `"87"`) when ranked inside the
  field. `autobid = "2025"`: the 5 highest-ranked conference champions.
  `cfb_standings(playoff_seeds =)` with `autobid = NULL` picks the rule per
  `season` id (through 2024 -> `"2024"`, 2025 -> `"2025"`), plain `sim` ids get `"2026"`;
  `cfb_simulations()` takes an explicit `autobid` (default `"2026"`).
- **Season-scoped tiebreaker registry:** `CONFERENCE_TIEBREAKERS` entries
  are lists of dated epochs resolved per season (`season` ids) or to the
  CURRENT rules (plain `sim` ids). The ACC's 2026 policy (h2h → SportSource
  SSR → draw, wins-or-losses candidate pool, eligibility filter) applies
  from 2026; the MAC and Conference USA 2025 orders from 2025; the re-formed
  Pac-12's published 2026 procedure from 2026 (generic cascade before). An
  epoch may carry a `two_team` rung list (Pac-12 2026), used whenever two
  teams remain tied. Every elimination restarts the walk at rung 1, and the
  SEC/Big Ten/ACC/Big 12/MAC/CUSA/Pac-12 descent rungs compare only
  opponents every tied team played (`common_only`). Full conference names
  ("Sun Belt Conference", "CUSA", ...) resolve through `.conf_aliases`, the
  same map as sdv-py's `_CONF_ALIASES`. External metrics (composites, CFP ranks, APR) enter only via
  `tiebreaker_data`; missing inputs skip their rungs with a
  `tiebreak_notes` entry — never invent a metric.
- **ELO defaults are fitted, not NFL:** `home_field = 59.4` (2.38 pt) and
  `margin_sd = 16.7`, from `data-raw/cfb_elo_constants.R` (FBS-vs-FBS
  2014-2025, 2020 excluded; record in `data-raw/cfb_elo_constants.md`).
  sdv-py's `cfb_compute_results()` uses the same values; refit both
  together. A simulated postseason tie is re-broken by +-1 point in both
  generators, as in sdv-py (it was +-3 before 0.3.0).
- **Ratings-generator defaults:** `"points"` / `"raw_epa"` come from
  `data-raw/cfb_generator_constants.R` (walk-forward, 2014-2025, 2020
  excluded; home fixed at 2.376; record in `cfb_generator_constants.md`).
  `"adj_epa"` is sdv-py's `cfb_prediction_constants` modern era
  (`slope_by_games`, `margin_sd`, `hfa_points`, as refit by sdv-py #1300),
  NOT this package's fit; keep the two equal and refit together (the shared
  `fixtures/cfb_2025_ratings/expected.csv`, rebuilt by its `capture.R`, is
  the regression snapshot both test suites read). The bucket is the smaller
  `games` of the two teams, then the bucket with the largest lower bound at
  or below it; no count -> top bucket; a team missing from `ratings` rates 0;
  an `NA` rating aborts. ELO stays the default; the documented advice is a
  points rating for late-season / postseason sims.
- **Schedule `conf_game` flag:** a `REG` game between two members of one
  conference counts as a conference game unless its `conf_game` is
  explicitly `FALSE` (carried from the schedule's `conference_game` by
  `cfb_games_from_schedule()`); then it stays out of the conference record
  and every conference-game tiebreaker but still counts in the overall
  record. `NA` or a missing column keeps the both-members rule.
- **Division opt-in:** a `conf_division` column on `teams` is the opt-in
  for division-format ranking (division champs take `conf_rank` 1-2);
  never gate it to a hardcoded conference list.

- **Chunked simulation:** `cfb_simulations()` splits sims into `chunks`
  dispatched via `furrr::future_map()` with `furrr_options(seed = TRUE)`.
  `sims_run_chunk()` must stay SELF-CONTAINED - everything it needs is an
  argument, it touches no shared state - or parallel workers break. A
  parallel plan must stay bit-identical to sequential for a fixed seed and
  `chunks`; there is a test for this, do not weaken it.
- **nflseedR parity:** cfbseedR deliberately omits draft order, the v1
  legacy API (`simulate_nfl`, `compute_*`), and `load_sharpe_games`. Do not
  add them. Everything else in nflseedR's surface has a CFB counterpart.

## Cross-validation contract with sdv-py

`sportsdataverse-py`'s CFB standings implementation (`cfb_standings` on the
Python side) follows the same conference-REG-scoped sov/sos ruling and
CONF_CHAMP semantics. Changes to the cascade, scoping, or CONF_CHAMP
handling here must stay reconcilable with the Python side — if you change
one, flag the other.

## Conventions

- Tidyverse style: snake_case, 2-space indent, **native pipe `|>`** (not
  `%>%`), `.data` pronoun in dplyr verbs, `cli::cli_abort()` /
  `cli::cli_inform()` for messaging (never `stop()`/`message()`).
- testthat edition 3; tests are offline against the bundled toy fixtures
  (`inst/extdata/toy_games.csv` / `toy_teams.csv`). 374 expectations
  (81 tests, Nov 2026) must pass.
- roxygen2 with markdown; `@return` blocks carry column tables; examples
  run in the plain check (offline, under 5 s each; `\donttest{}` only for
  slow or networked ones). Run `devtools::document()` — never
  hand-edit `man/` or `NAMESPACE`.
- Vignettes under `vignettes/` are `.Rbuildignore`d (pkgdown articles);
  they must stay runnable offline (toy data inline; `eval = FALSE` for
  cfbfastR network chunks).
- R CMD check must stay 0 errors / 0 warnings.

## Workflow

- Conventional Commits (`feat:`, `fix:`, `docs(pkgdown):`, `ci(actions):`,
  …); one logical change per commit; stage explicit paths.
- **Never add AI co-author trailers** (Claude/Copilot/etc.) to commits or
  PRs — the human author is the sole attributable contributor.
- Regenerate `README.md` from `README.Rmd`
  (`devtools::build_readme()` or `rmarkdown::render("README.Rmd")`) —
  never edit `README.md` directly.
- pkgdown site deploys to `gh-pages` via `.github/workflows/pkgdown.yaml`;
  verify locally with `pkgdown::build_site()` before pushing site changes.

## Cheat sheet

There is a printable two-page reference for this package at
<https://sportsdataverse.org/cheatsheets/sdvplotR-cfb4th-cfbseedR.pdf>, one of [a set covering every SportsDataverse package](https://sportsdataverse.org/cheatsheets).
Keep it in mind when adding or renaming an exported function: the sheet is a
hand-built canvas, so a surface change means the sheet needs a revision too.
