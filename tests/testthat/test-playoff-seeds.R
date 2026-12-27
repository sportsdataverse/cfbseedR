synthetic_standings <- function() {
  # 16 teams, 5 conferences; champs are T01, T03, T08, T13, T16
  tibble::tibble(
    sim = 1L,
    team = sprintf("T%02d", 1:16),
    conference = rep(c("C1", "C2", "C3", "C4", "C5"), length.out = 16),
    conf_champ = sprintf("T%02d", 1:16) %in% c("T01", "T03", "T08", "T13", "T16"),
    win_pct = seq(1, 0.25, length.out = 16),
    sov = 0, sos = 0, pd = 0
  )
}

test_that("2025 policy guarantees the 5 best-ranked conference champions", {
  st <- synthetic_standings()
  rankings <- data.frame(team = sprintf("T%02d", 1:16), rank = 1:16)
  seeded <- cfb_playoff_seeds(st, rankings = rankings, playoff_seeds = 12,
                              autobid = "2025")
  seeds <- setNames(seeded$seed, seeded$team)

  # Field: ranks 1-10 (at-large + champs) plus champs ranked 13 and 16,
  # which bump the rank 11 and 12 at-larges
  expect_true(is.na(seeds[["T11"]]))
  expect_true(is.na(seeds[["T12"]]))
  # Straight seeding: seeds strictly in ranking order within the field
  expect_equal(unname(seeds[sprintf("T%02d", 1:10)]), 1:10)
  expect_equal(seeds[["T13"]], 11L)  # champ outside top 12, seeded last-but-one
  expect_equal(seeds[["T16"]], 12L)  # lowest-ranked guaranteed champ
  expect_equal(sum(!is.na(seeded$seed)), 12L)
})

test_that("unranked teams sort behind ranked teams", {
  st <- synthetic_standings()
  rankings <- data.frame(team = sprintf("T%02d", 1:10), rank = 1:10) # 11-16 unranked
  seeded <- cfb_playoff_seeds(st, rankings = rankings, playoff_seeds = 12,
                              autobid = "2025")
  seeds <- setNames(seeded$seed, seeded$team)
  expect_equal(unname(seeds[sprintf("T%02d", 1:10)]), 1:10)
  # Unranked champs T13/T16 still guaranteed; unranked order falls back to
  # win_pct, which decreases with team number -> T13 before T16
  expect_equal(seeds[["T13"]], 11L)
  expect_equal(seeds[["T16"]], 12L)
  expect_true(is.na(seeds[["T11"]]))
})

test_that("rankings = NULL falls back to the standings ordering", {
  st <- toy_standings(tiebreaker_depth = "POINTS")
  seeded <- cfb_playoff_seeds(st, rankings = NULL, playoff_seeds = 4)
  seeds <- setNames(seeded$seed, seeded$team)
  # Champs A1/B1 guaranteed; fallback order = win_pct, sov, sos, pd:
  # B1 (1.0), I1 (1.0, lower sov), A3 (.667), A1 (.6)
  expect_equal(seeds[["B1"]], 1L)
  expect_equal(seeds[["I1"]], 2L)
  expect_equal(seeds[["A3"]], 3L)
  expect_equal(seeds[["A1"]], 4L)
  expect_equal(sum(!is.na(seeded$seed)), 4L)
})

test_that("2026 policy: P4 champs regardless of rank, best G6 team, ND clause", {
  # 16 teams: P4 champ ranked dead last still gets in; the best-ranked
  # Group-of-6 TEAM gets in without being champion; Notre Dame gets in
  # when ranked inside the field.
  st <- tibble::tibble(
    sim = 1L,
    team = c(sprintf("T%02d", 1:13), "SecChamp", "MwTeam", "Notre Dame"),
    conference = c(
      rep("Big Ten", 6), rep("ACC", 4), rep("Big 12", 3),
      "SEC", "Mountain West", "FBS Independents"
    ),
    conf_champ = c(
      TRUE, rep(FALSE, 5), # T01 Big Ten champ
      TRUE, rep(FALSE, 3), # T07 ACC champ
      TRUE, FALSE, FALSE,  # T11 Big 12 champ
      TRUE,                # SecChamp SEC champ
      FALSE,               # MwTeam: NOT its conference champion
      FALSE
    ),
    win_pct = seq(1, 0.25, length.out = 16),
    sov = 0, sos = 0, pd = 0
  )
  # SecChamp unranked (P4 champ must still get in); MwTeam ranked 14;
  # Notre Dame ranked 12.
  rankings <- data.frame(
    team = c(sprintf("T%02d", 1:11), "Notre Dame", "T12", "MwTeam", "T13"),
    rank = 1:15
  )
  seeded <- cfb_playoff_seeds(st, rankings = rankings, playoff_seeds = 12)
  seeds <- setNames(seeded$seed, seeded$team)

  expect_false(is.na(seeds[["SecChamp"]])) # unranked P4 champ is in
  expect_false(is.na(seeds[["MwTeam"]]))   # best G6 team, no title needed
  expect_false(is.na(seeds[["Notre Dame"]])) # ND ranked 12 -> in
  expect_equal(sum(!is.na(seeded$seed)), 12L)
  # Straight seeding: ranked field members keep committee order
  expect_equal(seeds[["T01"]], 1L)
  expect_equal(seeds[["Notre Dame"]], 10L) # ranks 1-9 ahead of it in field
})

test_that("cfb_playoff_seeds validates its inputs", {
  st <- synthetic_standings()
  expect_error(
    cfb_playoff_seeds(st, playoff_seeds = 20),
    regexp = "exceeds"
  )
  expect_error(
    cfb_playoff_seeds(st, rankings = data.frame(team = "T01"), playoff_seeds = 4),
    regexp = "rank"
  )
  expect_error(
    cfb_playoff_seeds(st[, setdiff(names(st), "conf_champ")], playoff_seeds = 4),
    regexp = "conf_champ"
  )
})

test_that("cfb_standings(playoff_seeds =) passes autobid through and keys it by season", {
  # Rankings that push both toy champions (A1, B1) outside a 4-team field:
  # the 2025 rule (5 best champions guaranteed) seeds them, the 2026 rule
  # (P4 champs + best G6 team; Alpha/Beta are neither) does not.
  rankings <- data.frame(
    team = c("I1", "A3", "A2", "B2", "B3", "A1", "B1", "A4", "B4"),
    rank = 1:9
  )
  seeds_of <- function(x) setNames(x$seed, x$team)[sort(x$team)]
  season_games <- function(season) {
    g <- load_toy_games()
    g$sim <- NULL
    g$season <- season
    g
  }
  base <- cfb_standings(season_games(2025), load_toy_teams(), verbosity = "NONE")
  rule <- function(autobid) {
    seeds_of(cfb_playoff_seeds(base, rankings = rankings, playoff_seeds = 4,
                               autobid = autobid))
  }
  expect_false(identical(rule("2025"), rule("2026"))) # the fixture separates them
  seeded <- function(games, ...) {
    seeds_of(cfb_standings(games, load_toy_teams(), playoff_seeds = 4,
                           rankings = rankings, verbosity = "NONE", ...))
  }

  # An explicit autobid reaches cfb_playoff_seeds() (it used to be swallowed
  # by `...`, so every call seeded under the 2026 rule).
  expect_identical(seeded(season_games(2025), autobid = "2025"), rule("2025"))
  expect_identical(seeded(season_games(2025), autobid = "2026"), rule("2026"))
  # Unset, it follows the season: through 2024 the 2024 rule, 2025 its own,
  # 2026+ and plain `sim` ids (the current rules) the 2026 rule.
  expect_identical(seeded(season_games(2024)), rule("2024"))
  expect_identical(seeded(season_games(2025)), rule("2025"))
  expect_identical(seeded(season_games(2026)), rule("2026"))
  expect_identical(seeded(load_toy_games()), rule("2026"))
  expect_error(seeded(season_games(2025), autobid = "2027"), "autobid")
})

test_that("the Notre Dame clause also matches its ESPN id in an id-keyed table", {
  # 4-team field: the SEC champion E is ranked 5th, so its automatic bid
  # bumps the lowest-ranked at-large team. Notre Dame, ranked 4th, keeps its
  # place through its own clause, so C (3rd) is the one bumped - whether the
  # table names it "Notre Dame" or keys it by ESPN id "87".
  seeds_for <- function(nd) {
    st <- tibble::tibble(
      sim = 1L, team = c("A", "B", "C", nd, "E"),
      conference = c("Big Ten", "Big Ten", "ACC", "FBS Independents", "SEC"),
      conf_champ = c(FALSE, FALSE, FALSE, FALSE, TRUE),
      win_pct = 0.5, sov = 0, sos = 0, pd = 0
    )
    rankings <- data.frame(team = st$team, rank = 1:5)
    seeded <- cfb_playoff_seeds(st, rankings, playoff_seeds = 4)
    setNames(seeded$seed, c("A", "B", "C", "ND", "E"))
  }
  expect_identical(seeds_for("87"), seeds_for("Notre Dame"))
  expect_true(is.na(seeds_for("87")[["C"]]))
  expect_equal(seeds_for("87")[["ND"]], 3L)
})

# The bundled toy season plus an FCS team, F1, whose only game is a win over
# the FBS team A4. Built from `cfb_games_example` / `cfb_teams_example` so it
# needs no network. With `division = TRUE` the teams table carries the
# optional `division` column (`"FBS"` for the nine toy teams, `"FCS"` for F1).
fcs_toy_games <- function() {
  games <- as.data.frame(cfb_games_example)
  rbind(games, data.frame(
    sim = games$sim[1], week = 6L, game_type = "REG",
    home_team = "A4", away_team = "F1", result = -10L, neutral = 0L
  ))
}
fcs_toy_teams <- function(division = TRUE) {
  teams <- rbind(
    as.data.frame(cfb_teams_example),
    data.frame(team = "F1", conference = "Big Sky")
  )
  if (division) teams$division <- ifelse(teams$team == "F1", "FCS", "FBS")
  teams
}

test_that("an unbeaten one-game FCS team is never CFP-seeded", {
  games <- fcs_toy_games()
  teams <- fcs_toy_teams()
  seeds_of <- function(st) setNames(st$seed, st$team)

  # Without rankings: F1's 1.000 win pct (1-0) would put it second in the
  # fallback order, ahead of I1 on point differential.
  for (rule in c("2026", "2025")) {
    st <- cfb_standings(games, teams, playoff_seeds = 4, autobid = rule,
                        verbosity = "NONE")
    seeds <- seeds_of(st)
    expect_true(is.na(seeds[["F1"]]), info = rule)
    expect_setequal(names(seeds)[!is.na(seeds)], c("B1", "I1", "A3", "A1"))
    # cfb_playoff_seeds() called directly on those standings agrees.
    expect_identical(
      seeds_of(cfb_playoff_seeds(st, playoff_seeds = 4, autobid = rule)),
      seeds
    )
  }

  # With rankings, even ranked first.
  rankings <- data.frame(team = c("F1", "B1", "I1", "A3", "A1"), rank = 1:5)
  st <- cfb_standings(games, teams, playoff_seeds = 4, rankings = rankings,
                      verbosity = "NONE")
  seeds <- seeds_of(st)
  expect_true(is.na(seeds[["F1"]]))
  expect_equal(unname(seeds[c("B1", "I1", "A3", "A1")]), 1:4)
})

test_that("any non-FBS division value is excluded; FBS case and NA are not", {
  st <- cfb_standings(fcs_toy_games(), fcs_toy_teams(), verbosity = "NONE")
  seed_f1 <- function(div) {
    st$division[st$team == "F1"] <- div
    st$division[st$team != "F1"] <- "fbs"
    seeded <- cfb_playoff_seeds(st, playoff_seeds = 4)
    seeded$seed[seeded$team == "F1"]
  }
  expect_true(is.na(seed_f1("ii")))
  expect_true(is.na(seed_f1("III")))
  expect_false(is.na(seed_f1("FBS")))
  # A missing division is unknown, not non-FBS: no guess is made.
  expect_false(is.na(seed_f1(NA)))
})

test_that("without a division column the FCS team is seeded as before", {
  st <- cfb_standings(fcs_toy_games(), fcs_toy_teams(division = FALSE),
                      playoff_seeds = 4, verbosity = "NONE")
  expect_false("division" %in% names(st))
  expect_equal(st$seed[st$team == "F1"], 2L)
})

test_that("division labels are matched ignoring case and surrounding spaces", {
  teams <- fcs_toy_teams()
  teams$division <- ifelse(teams$division == "FBS", " fbs ", "FCS")
  st <- cfb_standings(fcs_toy_games(), teams, playoff_seeds = 4,
                      verbosity = "NONE")
  expect_equal(sum(!is.na(st$seed)), 4L)
  expect_true(is.na(st$seed[st$team == "F1"]))
})

test_that("too many playoff_seeds names the seed-eligible count and why", {
  teams <- fcs_toy_teams()
  n_fbs <- sum(teams$division == "FBS")
  expect_error(
    cfb_standings(fcs_toy_games(), teams, playoff_seeds = n_fbs + 1L,
                  verbosity = "NONE"),
    paste0("seed-eligible teams (", n_fbs, ")"),
    fixed = TRUE
  )
  expect_error(
    cfb_standings(fcs_toy_games(), teams, playoff_seeds = n_fbs + 1L,
                  verbosity = "NONE"),
    "division"
  )
})

test_that("2024 gives seeds 1 to 4 to the four highest-ranked champions", {
  dir <- test_path("fixtures", "cfb_2024_committee")
  games <- read.csv(file.path(dir, "games.csv"))
  teams <- read.csv(file.path(dir, "teams.csv"))
  rankings <- subset(teams, !is.na(committee_rank))
  rankings <- data.frame(team = rankings$team, rank = rankings$committee_rank)
  field <- function(st) st$team[order(st$seed, na.last = NA)]
  seeded <- cfb_standings(games, teams[c("team", "conference", "division")],
                          playoff_seeds = 12, rankings = rankings,
                          verbosity = "NONE")
  # the real bracket
  bracket <- c(
    "Oregon", "Georgia", "Boise State", "Arizona State", "Texas", "Penn State",
    "Notre Dame", "Ohio State", "Tennessee", "Indiana", "SMU", "Clemson"
  )
  expect_identical(field(seeded), bracket)
  seeded$seed <- NULL
  expect_identical(
    field(cfb_playoff_seeds(seeded, rankings = rankings, autobid = "2024")),
    bracket
  )
  # the 2025 rule takes the same 12 teams and seeds them straight
  straight <- field(cfb_playoff_seeds(seeded, rankings = rankings, autobid = "2025"))
  expect_setequal(straight, bracket)
  expect_identical(straight[1:4], c("Oregon", "Georgia", "Texas", "Penn State"))
})
