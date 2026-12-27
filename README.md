
<!-- README.md is generated from README.Rmd. Please edit that file -->

# **cfbseedR** <a href='https://cfbseedR.sportsdataverse.org'><img alt="cfbseedR hex logo" src="man/figures/logo.png" align="right" width="120" /></a>

<!-- badges: start -->

[![CRAN
version](https://img.shields.io/badge/dynamic/json?style=for-the-badge&color=success&label=CRAN%20version&prefix=v&query=%24.Version&url=https%3A%2F%2Fcrandb.r-pkg.org%2FcfbseedR)](https://CRAN.R-project.org/package=cfbseedR)
[![CRAN
downloads](https://img.shields.io/badge/dynamic/json?style=for-the-badge&color=success&label=Downloads&query=%24%5B0%5D.downloads&url=https%3A%2F%2Fcranlogs.r-pkg.org%2Fdownloads%2Ftotal%2F2021-01-01%3Alast-day%2FcfbseedR)](https://CRAN.R-project.org/package=cfbseedR)
[![R-universe](https://img.shields.io/badge/dynamic/json?style=for-the-badge&color=success&label=r-universe&prefix=v&query=%24.Version&url=https%3A%2F%2Fsportsdataverse.r-universe.dev%2Fapi%2Fpackages%2FcfbseedR)](https://sportsdataverse.r-universe.dev/cfbseedR)
[![Version-Number](https://img.shields.io/github/r-package/v/sportsdataverse/cfbseedR?label=cfbseedR&logo=R&style=for-the-badge)](https://github.com/sportsdataverse/cfbseedR/)
[![R-CMD-check](https://img.shields.io/github/actions/workflow/status/sportsdataverse/cfbseedR/R-CMD-check.yaml?branch=main&label=R-CMD-Check&logo=R&logoColor=white&style=for-the-badge)](https://github.com/sportsdataverse/cfbseedR/actions/workflows/R-CMD-check.yaml)
[![Codecov](https://img.shields.io/codecov/c/github/sportsdataverse/cfbseedR?logo=codecov&style=for-the-badge)](https://app.codecov.io/gh/sportsdataverse/cfbseedR)
[![pkgdown](https://img.shields.io/github/actions/workflow/status/sportsdataverse/cfbseedR/pkgdown.yaml?branch=main&label=pkgdown&logo=github&style=for-the-badge)](https://github.com/sportsdataverse/cfbseedR/actions/workflows/pkgdown.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg?style=for-the-badge&logo=github)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](https://github.com/sportsdataverse/cfbseedR/blob/main/LICENSE.md)
[![Contributors](https://img.shields.io/github/contributors/sportsdataverse/cfbseedR?style=for-the-badge)](https://github.com/sportsdataverse/cfbseedR/graphs/contributors)
[![GitHub
stars](https://img.shields.io/github/stars/sportsdataverse/cfbseedR?style=for-the-badge&logo=github)](https://github.com/sportsdataverse/cfbseedR)
[![X
Follow](https://img.shields.io/twitter/follow/SportsDataverse?color=blue&label=%40SportsDataverse&logo=x&style=for-the-badge)](https://x.com/SportsDataverse)

<!-- badges: end -->

Functions to efficiently simulate and evaluate college football seasons:
standings with a documented tiebreaker cascade, conference champions,
College Football Playoff (CFP) seeding, and week-by-week season
simulation with a pluggable results generator.

cfbseedR is **adapted from [nflseedR](https://nflseedr.com) (MIT)** by
Lee Sharpe and Sebastian Carl of the
[nflverse](https://nflverse.nflverse.com), and is part of the
[SportsDataverse](https://sportsdataverse.org).

Data freshness and pipeline status for every SportsDataverse dataset:
[sportsdataverse.org/status](https://sportsdataverse.org/status).

## **Installation**

You can install the CRAN version of
[**`cfbseedR`**](https://CRAN.R-project.org/package=cfbseedR) with:

``` r
install.packages("cfbseedR")
```

You can install the latest build from
[R-universe](https://sportsdataverse.r-universe.dev/cfbseedR) with:

``` r
install.packages("cfbseedR", repos = c("https://sportsdataverse.r-universe.dev", getOption("repos")))
```

You can install the development version of
[**`cfbseedR`**](https://github.com/sportsdataverse/cfbseedR/) from
GitHub with:

``` r
if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak")
pak::pak("sportsdataverse/cfbseedR")
# or, with remotes:
# if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
# remotes::install_github("sportsdataverse/cfbseedR")
```

## **Quick start**

``` r
library(cfbseedR)

# Bundled toy season (9 teams, 2 conferences + 1 independent)
games <- cfb_games_example
teams <- cfb_teams_example

# Standings with conference ranks and champions
standings <- cfb_standings(games, teams, tiebreaker_depth = "POINTS")

# Simulate a season 100 times (blank results are simulated)
games$result[games$week >= 3] <- NA
set.seed(42)
sim <- cfb_simulations(games, teams, simulations = 100, playoff_seeds = 4)
sim$overall

# Pretty gt summary, grouped by conference.
# Needs the optional presentation packages: install.packages(c("gt", "scales"))
summary(sim)

# Spread the simulations across cores
# future::plan("multisession")
# sim <- cfb_simulations(games, teams, simulations = 10000, chunks = 8)

# Real data via cfbfastR (install it separately; the engine never needs it)
# sched <- cfbfastR::load_cfb_schedules(2024)
# games <- cfb_games_from_schedule(sched)
```

See the [Getting
started](https://cfbseedR.sportsdataverse.org/articles/getting-started.html)
article for a full walkthrough and [Simulating
seasons](https://cfbseedR.sportsdataverse.org/articles/simulating-seasons.html)
for custom `compute_results` functions, the tiebreaker ladder, and
CFP-12 seeding rules.

### Results generators

Simulations use the ELO generator `cfbseedR_compute_results()` by
default. `cfbseedR_ratings_compute_results()` simulates from fixed team
ratings instead: points (SP+, FPI or your own margin rating), adjusted
EPA/play or raw EPA/play, each with defaults fitted on FBS results.

``` r
# sp_plus: a data frame with team, rating (points per game) and games
sim <- cfb_simulations(
  games, teams,
  compute_results = cfbseedR_ratings_compute_results,
  ratings = sp_plus, rating_type = "points"
)
```

ELO predicted margins best over whole seasons in a walk-forward test on
2014-2025; a points rating ties or beats it once teams have about six
games, which suits late-season and postseason simulations. [Choosing a
results
generator](https://cfbseedR.sportsdataverse.org/articles/results-generators.html)
compares them.

## **Function naming convention**

Following the SportsDataverse convention, the engine’s user-facing
exports are prefixed with `cfb_`: `cfb_standings()`,
`cfb_playoff_seeds()`, `cfb_simulations()`, and
`cfb_games_from_schedule()`. Two helpers mirror their nflseedR namesakes
instead: `cfbseedR_compute_results()` (the default results generator,
after `nflseedR_compute_results()`, with
`cfbseedR_ratings_compute_results()` as its ratings-driven sibling) and
`simulations_verify_fct()` (the custom-generator contract checker).

## **CFB semantics**

  - **Conferences first, divisions on demand.** Standings group by
    conference; independents (`"FBS Independents"` or `NA` conference)
    appear in overall standings but get no conference rank. Supplying a
    `conf_division` column on `teams` opts a conference into
    division-format ranking (division champions take `conf_rank` 1-2 —
    the 2026 Sun Belt, or any historical divisional season).
  - **Conference championship games** (`game_type == "CONF_CHAMP"`)
    count toward the overall record and decide the conference champion,
    but do **not** count toward the conference record/rank.
  - **Official per-conference tiebreakers, season-scoped.** The SEC, Big
    Ten, Big 12, ACC (including its all-new 2026 policy with the
    alternate-game-count candidate-pool rule), MAC, American, Conference
    USA, Mountain West, Sun Belt, and re-formed Pac-12 (2026) procedures
    are registered as dated epochs; unregistered conferences use a
    documented generic cascade.
  - **CFP 12-team straight seeding** via `cfb_playoff_seeds()`, with a
    season-keyed `autobid` policy: `"2026"` (default) puts the ACC / Big
    12 / Big Ten / SEC champions in regardless of ranking, plus the
    highest-ranked Group-of-6 team (champion or not) and Notre Dame when
    ranked inside the field; `"2025"` keeps the five-best-champions
    rule, and `"2024"` also gives the four best champions seeds 1 to 4.
    From 2025 the field is seeded strictly by committee rank
    (`rankings`).

## **Documented simplifications vs. real CFB / nflseedR**

  - External metric composites (SportSource, Connelly SP+, ESPN SOR,
    KPI, APR, CFP rankings) enter the official tiebreakers only through
    `tiebreaker_data` — the package computes none of them; absent inputs
    skip their rungs deterministically and are recorded in
    `tiebreak_notes`. All cascade quantities the package does compute
    are regular-season-conference-scoped, so conference ranks depend
    only on conference play.
  - `sov`/`sos` in the standings output are **conference-scoped**
    (opponents’ conference records over regular-season conference games;
    `sov` over conference victories, `sos` over conference opponents);
    independents get 0.
  - When `rankings = NULL`, `cfb_playoff_seeds()` falls back to ordering
    teams by win pct, SOV, SOS, and point differential instead of a
    committee ranking.
  - Committee `rankings` are static across simulations.
  - Conference championship matchups are simulated **as scheduled** —
    the engine does not re-derive participants from simulated standings.
  - Playoff games are generated only when the input `games` has no
    `game_type == "POST"` rows; the first round is hosted by the higher
    seed, later rounds are neutral-site.
  - No draft order and no `simulate_nfl()`-style legacy v1 API — the
    former is not a CFB concept, the latter would be new-package cruft.

## **Attribution**

The architecture (standings init → conference ranks → seeds; week-loop
simulation with pluggable `compute_results`; ELO-based default results
generator) is a direct adaptation of
[nflseedR](https://github.com/nflverse/nflseedR) (MIT), Copyright (c)
Lee Sharpe and Sebastian Carl. Huge thanks to them and the broader
[nflverse](https://nflverse.nflverse.com) team for the original design.

## **Documentation**

  - [Package site](https://cfbseedR.sportsdataverse.org/)
  - [Function
    reference](https://cfbseedR.sportsdataverse.org/reference/index.html)
  - Articles:
      - [Getting started with
        cfbseedR](https://cfbseedR.sportsdataverse.org/articles/getting-started.html)
      - [Simulating
        seasons](https://cfbseedR.sportsdataverse.org/articles/simulating-seasons.html)
      - [Choosing a results
        generator](https://cfbseedR.sportsdataverse.org/articles/results-generators.html)
      - [Ratings and EPA
        inputs](https://cfbseedR.sportsdataverse.org/articles/ratings-and-epa.html)
      - [Cookbook: tiebreakers & the CFP, past / present /
        future](https://cfbseedR.sportsdataverse.org/articles/tiebreakers-and-cfp.html)
  - [NEWS /
    changelog](https://cfbseedR.sportsdataverse.org/news/index.html)

## **Companion packages**

  - [cfbfastR](https://cfbfastR.sportsdataverse.org/) — College football
    play-by-play, schedules, rosters (feeds `cfb_games_from_schedule()`)
  - [cfb4th](https://cfb4th.sportsdataverse.org/) — College football 4th
    down decision modeling
  - [cfbplotR](https://cfbplotR.sportsdataverse.org/) — College football
    plotting helpers
  - [recruitR](https://recruitr.sportsdataverse.org/) — College football
    recruiting data
  - [nflseedR](https://nflseedr.com) — The NFL original this package
    adapts
  - [sportsdataverse-R](https://r.sportsdataverse.org/) — The
    SportsDataverse R meta-package

## **The SportsDataverse**

[**`cfbseedR`**](https://cfbseedR.sportsdataverse.org/) is part of the
[SportsDataverse](https://sportsdataverse.org/), a set of open-source
packages for sports data.

| Package                                                                                                                                                             | Sport / Scope                                  |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------- |
| [**cfbfastR**](https://cfbfastR.sportsdataverse.org/)                                                                                                               | College football                               |
| [**hoopR**](https://hoopR.sportsdataverse.org/)                                                                                                                     | Men’s basketball (NBA and NCAA)                |
| [**wehoop**](https://wehoop.sportsdataverse.org/)                                                                                                                   | Women’s basketball (WNBA and NCAA)             |
| [**fastRhockey**](https://fastRhockey.sportsdataverse.org/)                                                                                                         | Hockey (NHL and PWHL)                          |
| [**baseballr**](https://billpetti.github.io/baseballr/)                                                                                                             | Baseball (MLB, MiLB, NCAA)                     |
| [**softballR**](https://github.com/sportsdataverse/softballR)                                                                                                       | College softball                               |
| [**oddsapiR**](https://oddsapiR.sportsdataverse.org/)                                                                                                               | Sports betting odds                            |
| [**recruitR**](https://recruitR.sportsdataverse.org/)                                                                                                               | College football recruiting                    |
| [**usfootballR**](https://usfootballR.sportsdataverse.org/)                                                                                                         | US soccer                                      |
| [**cfbseedR**](https://cfbseedR.sportsdataverse.org/) · [**cfb4th**](https://cfb4th.sportsdataverse.org/)                                                           | CFB playoff simulation · fourth-down decisions |
| [**cfbplotR**](https://cfbplotR.sportsdataverse.org/) · [**sdvplotR**](https://sdvplotR.sportsdataverse.org/) · [**sportyR**](https://sportyR.sportsdataverse.org/) | Logos, colors, tables · playing surfaces       |
| [**sportsdataverse-R**](https://r.sportsdataverse.org/)                                                                                                             | Umbrella R metapackage                         |
| [**sportsdataverse-py**](https://py.sportsdataverse.org/) · [**sportsdataverse.js**](https://js.sportsdataverse.org/)                                               | Python and Node.js                             |

See the full ecosystem at
[sportsdataverse.org](https://sportsdataverse.org/).

## **Follow the [SportsDataverse](https://x.com/SportsDataverse) on X and star this repo**

[![X
Follow](https://img.shields.io/twitter/follow/SportsDataverse?color=blue&label=%40SportsDataverse&logo=x&style=for-the-badge)](https://x.com/SportsDataverse)

[![GitHub
stars](https://img.shields.io/github/stars/sportsdataverse/cfbseedR.svg?color=eee&logo=github&style=for-the-badge&label=Star%20cfbseedR&maxAge=2592000)](https://github.com/sportsdataverse/cfbseedR)

<picture>
<source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sportsdataverse/cfbseedR/star-history/star-history-dark.svg">
<img alt="Star history of sportsdataverse/cfbseedR" src="https://raw.githubusercontent.com/sportsdataverse/cfbseedR/star-history/star-history.png" width="600">
</picture>

## **Our Authors**

  - [Saiem Gilani](https://x.com/saiemgilani)
    <a href="https://x.com/saiemgilani" target="blank"><img src="https://img.shields.io/twitter/follow/saiemgilani?color=blue&label=%40saiemgilani&logo=x&style=for-the-badge" alt="@saiemgilani" /></a>
    <a href="https://github.com/saiemgilani" target="blank"><img src="https://img.shields.io/github/followers/saiemgilani?color=eee&logo=Github&style=for-the-badge" alt="@saiemgilani" /></a>

  - [Sebastian Carl](https://x.com/mrcaseb)
    <a href="https://x.com/mrcaseb" target="blank"><img src="https://img.shields.io/twitter/follow/mrcaseb?color=blue&label=%40mrcaseb&logo=x&style=for-the-badge" alt="@mrcaseb" /></a>
    <a href="https://github.com/mrcaseb" target="blank"><img src="https://img.shields.io/github/followers/mrcaseb?color=eee&logo=Github&style=for-the-badge" alt="@mrcaseb" /></a>

  - Lee Sharpe

<!-- cheatsheet-section -->

## **Cheat sheet**

A printable two-page reference for **`cfbseedR`**, shared with
**`sdvplotR`** and **`cfb4th`**.

📄 **[Download the sdvplotR / cfb4th / cfbseedR cheat sheet
(PDF)](https://sportsdataverse.org/cheatsheets/sdvplotR-cfb4th-cfbseedR.pdf)**

Free to download, print and hand out; light and dark, US Letter
landscape. Every SportsDataverse package has one — browse them all at
**[sportsdataverse.org/cheatsheets](https://sportsdataverse.org/cheatsheets)**.

## **Citations**

To cite the [**`cfbseedR`**](https://cfbseedR.sportsdataverse.org/) R
package in publications, use:

BibTeX Citation

``` bibtex
@misc{gilani_cfbseedR,
  author = {Saiem Gilani and Sebastian Carl and Lee Sharpe},
  title = {cfbseedR: The SportsDataverse's R Package to Simulate and Evaluate College Football Seasons.},
  url = {https://cfbseedR.sportsdataverse.org/},
  year = {2026}
}
```

If you use the season-simulation methodology, please also cite
[nflseedR](https://nflseedr.com) by Sebastian Carl and Lee Sharpe.

## **License**

[**`cfbseedR`**](https://cfbseedR.sportsdataverse.org/) is released
under the [MIT
License](https://github.com/sportsdataverse/cfbseedR/blob/main/LICENSE.md).
