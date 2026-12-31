# Design Note: Help Desk Aggregation

## How to run

1. The database needs the Help Desk joins data. If it is not loaded, run `HelpDeskJoins/Sample_Data.sql` first. It deletes all rows in `help_desk` and loads the sample data.
2. Run `Task.sql`. It only has SELECT statements. It returns 13 result tables, in the order of the task, because query 10 has two parts.

## Execution order

`FROM/JOIN -> WHERE -> GROUP BY -> HAVING -> SELECT -> DISTINCT -> ORDER BY -> TOP`

- `WHERE` removes rows, before the groups are made.
- `HAVING` removes groups, after the groups are made.

## Aggregate choices

| Query | Choice | Why |
|---|---|---|
| 1, 2, 4, 6 to 9, 11, 12 | `COUNT(*)` | Each row is one ticket or one assignment, so I count rows |
| 3 | `COUNT(DISTINCT requester_id)` | Cara requested two tickets but is counted once |
| 5 | `MIN` and `MAX` | Shortest and longest response target |
| 10 | `COUNT(t.ticket_id)` | Ignores NULL, so a team with no matching ticket gets 0. `COUNT(*)` would give 1 |

## NULL handling

- **Query 5:** the task gives no response value for ticket 301. My table does not allow NULL there, so the sample data has 240. `WHERE ticket_id IN (300, 302)` uses only the two values given in the task. Without it, the maximum is 240.
- **Query 10:** the LEFT JOIN gives NULL ticket columns to a team with no matching ticket.
- `ticket.asset_id` can be NULL, but no query counts it.

## Explanations for queries 7 to 12

**Query 7:** `WHERE` removes the Low ticket (301) before `GROUP BY`. Team 11 has no rows left, so it has no group.

**Query 8:** `GROUP BY` makes a group for team 10 (2 tickets) and team 11 (1 ticket). `HAVING COUNT(*) > 1` then removes team 11. `WHERE` cannot do this, because the count does not exist yet.

**Query 9:** `ORDER BY` runs after `SELECT`, so it can use the alias `ticket_count`. `team_id` decides the order when two counts are equal.

**Query 10:** the same filter gives different teams.

| Filter | Teams | Why |
|---|---|---|
| In `WHERE` | 10 | Runs after the join. Team 11 has only a Closed ticket and team 12 has a NULL status, so both are removed |
| In `ON` | 10, 11, 12 | Only decides which tickets match. The LEFT JOIN keeps every team, and teams 11 and 12 get 0 |

**Query 11:** the rows are grouped, counted and sorted, and then `TOP 2` keeps the first two. `team_id` is the tie-break. `TOP` is SQL Server syntax. PostgreSQL and MySQL use `LIMIT 2`.

**Query 12:** the query in the task fails with `Invalid column name 'ticket_count'`.

- `WHERE` runs before `SELECT`, so the alias does not exist yet.
- Writing `WHERE COUNT(*) > 1` also fails, because the groups do not exist yet.
- The correct query uses `HAVING COUNT(*) > 1` after `GROUP BY`. It repeats `COUNT(*)` because `HAVING` also runs before `SELECT`, so it cannot use the alias.
