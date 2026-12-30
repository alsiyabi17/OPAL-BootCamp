# Design Note: Support Ticket Joins

## How to run

1. Run `Sample_Data.sql`. It deletes all rows in `support_ticket` and loads the sample data from the task.
2. Run `Task.sql`. It returns 12 result tables, in the order of the task.

## Join choices

| Query | Join | Why |
|---|---|---|
| 1, 2 | INNER JOIN | Only tickets with a matching category, assignment and agent are needed |
| 3 | LEFT JOIN | Keeps categories that have no tickets |
| 4 | LEFT JOIN and `IS NULL` | Keeps only the categories with no ticket |
| 5 | RIGHT JOIN | Keeps every tag, because `tag` is the right table |
| 6 | FULL OUTER JOIN | Keeps unmatched rows from both tables |
| 7 | CROSS JOIN | Every tag with every role: 4 x 3 = 12 rows |
| 8 | Self join | `child` and `parent` are the same table. Each child has one parent, so there are no mirrored pairs |
| 9 | INNER JOIN | `ticket_tag` is the junction table between tickets and tags |
| 10 | INNER JOIN | Each ticket has one requester and one category, and each customer has one profile, so no ticket is repeated |
| 11 | INNER JOIN and LEFT JOIN | Every message has a ticket and an author. The LEFT JOIN keeps messages with no attachment |
| 12 | LEFT JOIN | Would keep a ticket that has no public message |

## NULL handling

- **Billing and Technical:** they have no direct tickets, so their ticket is NULL in queries 3 and 6, and they are the only rows in query 4.
- **Query 5:** the `vip` tag is not used, so its ticket is NULL.
- **Query 6:** `ticket.category_id` cannot be NULL, so there are no tickets without a category. Only the category side has unmatched rows.
- **Query 8:** Billing and Technical have no parent, so the INNER JOIN does not return them as children.
- **Query 11:** message 3 has no attachment, so the file name is NULL.
- **Query 12:** the filter `is_internal = 0` is in `ON`. In `WHERE`, it would remove tickets with no public message. In the sample data every ticket has one, so no NULL appears.

## SQL Server

- The table is called `users`, because `USER` is a reserved word.
- `is_internal` is `BIT`, so FALSE is 0.
- In `ORDER BY ... ASC`, NULL comes first.
- MySQL does not have `FULL OUTER JOIN`. SQL Server and PostgreSQL do.

## Values changed to fit the schema

| Sample value | Value used |
|---|---|
| Role `Admin` | `Administrator` |
| Assignment `Owner` | `Primary` |
| Assignment `Helper` | `Support` |
