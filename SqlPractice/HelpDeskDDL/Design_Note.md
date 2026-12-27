# Design Note: Help Desk Database

## Database

I used **SQL Server 2022**, which is one of the three systems the task allows. Some types have a different name in SQL Server:

| Task | SQL Server |
|---|---|
| BOOLEAN | `BIT` (1 = true, 0 = false) |
| TIMESTAMP | `DATETIME2` |
| TEXT | `VARCHAR(MAX)` |
| RESTRICT | `NO ACTION` |

## Primary keys

- Every table has one number as its primary key. `IDENTITY` creates the number automatically.
- Emails, names, asset tags and ticket numbers are `UNIQUE`, not primary keys, because they can change.

## Foreign keys and relationships

- **1:M:** the child table stores the parent's ID. For example, `ticket.requester_id` points to `users`.
- **M:N:** `team_member` and `ticket_assignment` are junction tables. A `UNIQUE` pair stops duplicates.
- **1:1:** `ticket_sla.ticket_id` is `UNIQUE`, so a ticket cannot have two SLA rows.
- **Optional:** `ticket.asset_id` and `asset.assigned_to` can be NULL.

## Delete and update rules

All foreign keys use `ON DELETE NO ACTION`. The database rejects deleting a parent that still has children, so no history is lost by mistake.

| Parent | Why it is protected | What to do instead |
|---|---|---|
| Department | Its users and teams would have no department | Move them to another department first |
| Team | Its tickets would have no team | Move the tickets and members first |
| Asset | Its tickets would lose their device | Set the status to `Retired` |
| User | Tickets, comments and assignments need the user | Set `is_active` to 0 |
| Ticket | Its SLA, assignments and comments are the history | Set the status to `Closed` |

All foreign keys use `ON UPDATE NO ACTION`, because the ID numbers never change.

## Allowed values

| Column | Values | Default |
|---|---|---|
| `ticket.status` | Open, In progress, On hold, Resolved, Closed | Open |
| `ticket.priority` | Low, Medium, High, Critical | Medium |
| `ticket.category` | Hardware, Software, Network, Access, Other | Other |
| `asset.status` | In stock, In use, In repair, Retired | In stock |
| `asset.asset_type` | Laptop, Desktop, Monitor, Printer, Phone, Other | none |
| `team_member.team_role` | Lead, Member | Member |
| `ticket_assignment.responsibility` | Primary, Support | Primary |
| `ticket_assignment.status` | Active, Completed, Cancelled | Active |

A ticket with the status Closed must also have `closed_at`.

## Indexes

SQL Server does not index foreign keys automatically, so I added indexes for them. Three foreign keys already have one from their `UNIQUE` rule. I also added indexes on `ticket.status` and `ticket.created_at`, because people often search by them.

## Assumptions

- The task does not list the allowed values, so I chose them.
- The USER table is called `users`, because USER is a reserved word.
- The database stops a second SLA row, but it cannot force the first one to exist. The application must add it together with the ticket.
- A ticket stores `asset_id`, not `asset_tag`, so the "invalid asset" test uses an ID that does not exist.

## Test results

The full output is in `Test_Results.txt`.

| Test | Expected | Actual |
|---|---|---|
| 1. Parent rows, then child rows | Accepted | Accepted |
| 2. Ticket, then one SLA row | Accepted | Accepted |
| 3. Second SLA row for the same ticket | Rejected | Rejected by `uq_ticket_sla_ticket` |
| 4. Ticket with an asset that does not exist | Rejected | Rejected by `fk_ticket_asset` |
| 5. Assign a technician | Accepted | Accepted |
| 6. Assign the same technician again | Rejected | Rejected by `uq_ticket_assignment_ticket_technician` |
| 7. User with a role that does not exist | Rejected | Rejected by `fk_users_role` |
| 8. Email that is already used | Rejected | Rejected by `uq_users_email` |
| 9. Status that is not in the list | Rejected | Rejected by `ck_ticket_status` |
| 10. Close a ticket without `closed_at` | Rejected | Rejected by `ck_ticket_closed_at` |
| 11. Close a ticket with `closed_at` | Accepted | Accepted |
| 12. Ticket without a title | Rejected | Rejected by `NOT NULL` |
