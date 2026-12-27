# `cfb_2024_committee`: the 2024 regular season and the committee's final order

The 2024 rows of sportsdataverse-py's `tests/fixtures/seedr/cfb_committee_2024_2025`.

- **`games.csv`**: every 2024 regular-season game with an FBS team, conference title games included
  (`CONF_CHAMP`), real results, from the `cfb_schedule` release read 2026-12-24. Army-Navy is left out: it is
  played after the selection.
- **`teams.csv`**: `conference` and `division` of every team in those games, and `committee_rank`, the
  committee's final top 25 from ESPN's `rankings/21`.
