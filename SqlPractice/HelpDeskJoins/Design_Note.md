# Design Note: Help Desk Joins

## How to run

1. Run `Sample_Data.sql`. It deletes all rows in `help_desk` and loads the sample data from the task.
2. Run `Task.sql`. It returns 12 result tables, in the order of the task.

## Join choices

| Query | Join | Why |
|---|---|---|
| 1, 2 | INNER JOIN | Every ticket has a team, and every team has a department |
| 3 | LEFT JOIN | Keeps teams that have no tickets |
| 4 | LEFT JOIN and `IS NULL` | Keeps only the teams with no ticket |
| 5 | RIGHT JOIN | Keeps every user, because `users` is the right table |
| 6 | FULL OUTER JOIN | Keeps unmatched rows from both tables |
| 7 | CROSS JOIN | Every team with every role: 3 x 4 = 12 rows |
| 8 | Self join | `u1.user_id < u2.user_id` stops mirrored pairs and a user paired with themselves |
| 9 | INNER JOIN | `team_member` is the junction table between teams and users |
| 10 | INNER JOIN | `ticket_assignment` is the junction table between tickets and technicians |
| 11 | LEFT JOIN | Keeps tickets with no asset. Each ticket has one SLA, so no ticket is repeated |
| 12 | LEFT JOIN | Keeps tickets with no internal comment |

## NULL handling

- **Support team:** it has no tickets, so its ticket is NULL in queries 3 and 6, and it is the only row in query 4.
- **Query 5:** Ana and Cara have no assignments, so their ticket is NULL.
- **Query 6:** `ticket.team_id` cannot be NULL, so there are no tickets without a team. Only the team side has an unmatched row.
- **Query 11:** REQ-101 and INC-102 have no asset, so the asset tag is NULL.
- **Query 12:** the filter `is_internal = 1` is in `ON`. In `WHERE`, it would remove REQ-101, which has no internal comment.

## SQL Server

- The table is called `users`, because `USER` is a reserved word.
- `is_internal` and `breached` are `BIT`, so TRUE is 1 and FALSE is 0.
- In `ORDER BY ... ASC`, NULL comes first.
- MySQL does not have `FULL OUTER JOIN`. SQL Server and PostgreSQL do.

## Values changed to fit the schema

| Sample value | Value used |
|---|---|
| Asset 200 `Active` | `In use` |
| Asset 201 `Active` | `In stock` |
| Assignment `Owner` | `Primary` |
| Assignment `Helper` | `Support` |

The assignment role column is called `responsibility` in the schema.
