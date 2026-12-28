# Design Note: Help Desk DML

## How to run

Run the whole `Task.sql`. The tables must already exist, from `HelpDeskDDL/Task.sql`.

The script first deletes all rows in the `help_desk` tables, children before parents, so it starts clean every time. `DBCC CHECKIDENT` resets the automatic numbers, so the new rows get the same IDs on every run.

## Values I changed to fit the schema

The task says not to redesign the schema, so I changed the sample values instead.

| Sample value | Value used | Why |
|---|---|---|
| Asset 200 `Active` | `In use` | `Active` is not an allowed asset status, and this asset has a user |
| Asset 201 `Active` | `In stock` | Same rule, and this asset has no user |
| Assignment `Owner` | `Primary` | Only Primary and Support are allowed |
| Assignment `Helper` | `Support` | Same rule |
| Status `In Progress` | `In progress` | This is how the schema writes it |
| `is_internal` Y / N | 1 / 0 | SQL Server uses `BIT` for true and false |

The sample does not give every required column. I made up the last names, emails, titles, descriptions, asset types, `assigned_by`, the dates of ticket 301 and the SLA times of ticket 301.

`IDENTITY_INSERT` is turned on only for the sample data, so I can choose the IDs. For the new rows, the database makes the IDs.

## Transactions

A transaction makes many statements work as one: all of them are saved, or none.

| Part | What happens | Result |
|---|---|---|
| 12a | Add ticket INC-104, its SLA and one assignment | All work, so `COMMIT` saves them |
| 12b | Add ticket INC-105, its SLA, one assignment, then the same assignment again | The last one fails, so `ROLLBACK` removes all of them |

In 12b, only the duplicate statement fails. The first three rows are still waiting in the open transaction, so the script runs `ROLLBACK` to remove them. The script does not decide this by itself: I wrote `ROLLBACK` there because I know the last insert fails. Part 12c shows that INC-104 exists and INC-105 does not.

## Constraint failure

| Error | Constraint | Meaning |
|---|---|---|
| 2627 | `uq_ticket_assignment_ticket_technician` | This technician is already assigned to this ticket. The pair must be unique |

## Delete order

Foreign keys use `NO ACTION`, so a ticket cannot be deleted while other rows point to it. Task 11 deletes the comments, the assignments and the SLA first, then the ticket.

The comments step deletes 0 rows. This is correct, because both sample comments belong to ticket 300.

## NULL handling

- **Ticket with no asset:** REQ-103 has `asset_id` NULL. The foreign key allows this.
- **Assets with no tickets:** `LEFT JOIN` keeps every asset. Where there is no ticket, `ticket_id` is NULL, so `WHERE t.ticket_id IS NULL` finds the unused assets.
- **Technician workload:** `COUNT(ta.ticket_id)` does not count NULL, so a technician with no tickets gets 0. `COUNT(*)` would give 1.
- **Internal comments:** `is_internal` is `NOT NULL`, so adding up the 1s with `SUM` counts every internal comment. `CAST` is needed because SQL Server cannot `SUM` a `BIT` column.

## Cardinality

- **One SLA for each ticket (1:1):** every new ticket gets its SLA in the same task, so Task 2 also adds one. The final check shows 1 for every ticket.
- **Many technicians for each ticket (M:N):** INC-102 has two technicians, and Ben has more than one ticket.

## Affected rows

| Statement | Rows |
|---|---|
| Task 10: update the ticket | 1 |
| Task 10: update the SLA | 1 |
| Task 11: delete comments | 0 |
| Task 11: delete assignments | 1 |
| Task 11: delete SLA | 1 |
| Task 11: delete ticket | 1 |
