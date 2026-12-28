# Design Note: Support Ticket DML

## How to run

Run the whole `Task.sql`. The tables must already exist, from `SupportTicketDDL/Task.sql`.

The script first deletes all rows in the `support_ticket` tables, children before parents, so it starts clean every time. `DBCC CHECKIDENT` resets the automatic numbers, so the new rows get the same IDs on every run.

## Values I changed or added

The task says not to redesign the schema, so I changed the sample values instead.

| Sample value | Value used | Why |
|---|---|---|
| Role `Admin` | `Administrator` | Only Customer, Agent and Administrator are allowed |
| Assignment `Owner` | `Primary` | Only Primary and Support are allowed |
| `is_internal` Y / N | 1 / 0 | SQL Server uses `BIT` for true and false |
| Ticket 101 is Closed, with no closing date | Added `closed_at` 2026-12-22 | The schema does not accept a closed ticket without `closed_at` |

The sample does not give every required column. I made up the last names, emails, subjects, descriptions, message texts, dates, file paths, file sizes, `assigned_by` and `tagged_by`.

`IDENTITY_INSERT` is turned on only for the sample data, so I can choose the IDs. For the new rows, the database makes the IDs.

## Task 11: why the first update changes 0 rows

The task asks to set `closed_at` on closed tickets where it is NULL. The schema has the rule `ck_ticket_closed_at`, which refuses a closed ticket without `closed_at`. So this row can never exist, and 0 rows is the correct result.

The second update shows the same rule working on a real row. It closes ticket T-102 and sets `closed_at` in the same statement, so 1 row changes.

## Transactions

A transaction makes many statements work as one: all of them are saved, or none.

| Part | What happens | Result |
|---|---|---|
| 12a | Add ticket T-103, one assignment and one tag | All work, so `COMMIT` saves them |
| 12b | Add ticket T-104, one assignment, one tag, then the same tag again | The last one fails, so `ROLLBACK` removes all of them |

In 12b, only the duplicate statement fails. The first three rows are still waiting in the open transaction, so the script runs `ROLLBACK` to remove them. The script does not decide this by itself: I wrote `ROLLBACK` there because I know the last insert fails. Part 12c shows that T-103 exists and T-104 does not.

## Constraint failure

| Error | Constraint | Meaning |
|---|---|---|
| 2627 | `uq_ticket_tag_ticket_tag` | This ticket already has this tag. The pair must be unique |

## NULL handling

- **Parent categories:** `parent_category_id` is NULL for a parent category. Task 2 uses `LEFT JOIN`, so parent categories stay in the list.
- **Tag count:** T-102 has no tags. `LEFT JOIN` keeps it, and `COUNT(tt.tag_id)` does not count NULL, so it shows 0. `COUNT(*)` would give 1.
- **Internal messages:** `SUM` adds up the 1s. `CAST` is needed because SQL Server cannot `SUM` a `BIT` column.
- **Open tickets:** `closed_at` is NULL until the ticket is closed.

## Cardinality

- **One profile for each customer (1:1):** `user_id` is unique in `customer_profile`. The final check shows 1 for every customer.
- **Many agents for each ticket (M:N):** T-102 has Ben and Ana.
- **Many tags for each ticket (M:N):** the tag `follow-up` is on T-100 and T-101, and T-100 has more than one tag.

## Message order

The two new messages are added in the same moment, so they can have the same `created_at`. Task 10 sorts by `created_at`, then by `message_id`, to keep the right order.

## Affected rows

The 12 tasks do not ask for `DELETE`, but rule 7 and the marking do, so I added a small section after Task 12.

| Statement | Rows |
|---|---|
| Task 11: closed tickets with no `closed_at` | 0 |
| Task 11: close ticket T-102 | 1 |
| Delete: remove the billing tag from ticket 100 | 1 |
| Delete: the vip tag | 1 |

## Delete rules

Most foreign keys use `NO ACTION`, so a parent row cannot be deleted while other rows point to it. `ticket_tag` uses `CASCADE` for its tag: deleting the tag `vip` also deletes its link to ticket 101. SQL Server reports 1 row, because it does not count the rows deleted by `CASCADE`.
