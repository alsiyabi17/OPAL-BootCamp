# Design Note: Support Ticket Database

## Database

The database is **SQL Server 2022**, one of the three systems the task allows. Some types have a different name in SQL Server:

| Task | SQL Server |
|---|---|
| BOOLEAN | `BIT` (1 = true, 0 = false) |
| TIMESTAMP | `DATETIME2` |
| TEXT | `VARCHAR(MAX)` |
| RESTRICT | `NO ACTION` |

## Primary keys

- Every table has one number as its primary key. `IDENTITY` creates the number automatically.
- The junction tables also have their own ID, because the task's schema lists one. A `UNIQUE` pair stops duplicates.
- Emails, names and ticket numbers are `UNIQUE`, not primary keys, because they can change.

## Foreign keys and relationships

- **1:1:** `customer_profile.user_id` is `UNIQUE`, so a user cannot have two profiles.
- **1:M:** the child table stores the parent's ID. For example, `ticket_message.ticket_id` points to `ticket`.
- **M:N:** `ticket_assignment` joins tickets and agents. `ticket_tag` joins tickets and tags.
- **Category tree:** `ticket_category.parent_category_id` points to `ticket_category` itself. It is NULL for a root category.

## Delete and update rules

| Parent | On delete | Why |
|---|---|---|
| Category | `NO ACTION` | Its tickets and child categories need it. Move them first, or set `is_active` to 0 |
| Ticket | `NO ACTION` | Its messages, assignments and tags are the history. Set the status to `Closed` |
| User | `NO ACTION` for tickets, assignments, tags, messages and attachments | The history needs the user. Set `is_active` to 0 |
| User | `CASCADE` on `customer_profile` | A profile means nothing without its user |
| Tag | `CASCADE` on `ticket_tag` | Only the label is removed. The tickets stay |
| Message | `CASCADE` on `ticket_attachment` | An attachment belongs to one message only |
| Role | `NO ACTION` | Its users need it |

All foreign keys use `ON UPDATE NO ACTION`, because the ID numbers never change.

`SET NULL` is not used. The only foreign key that can be NULL is `parent_category_id`, and SQL Server does not allow `SET NULL` on a foreign key that points to its own table.

## Drop order

`DROP TABLE` lines go children first, because SQL Server cannot drop a table while another table's foreign key points to it.

## Allowed values

| Column | Values | Default |
|---|---|---|
| `role.role_name` | Customer, Agent, Administrator | none |
| `ticket.channel` | Web, Email, Phone, Chat | Web |
| `ticket.priority` | Low, Medium, High, Critical | Medium |
| `ticket.status` | Open, In progress, On hold, Resolved, Closed | Open |
| `ticket_assignment.responsibility` | Primary, Support | Primary |

A ticket with the status Closed must also have `closed_at` (`ck_ticket_closed_at`). No rule in this database needs a trigger.

## Indexes

The script adds no extra indexes. SQL Server makes one automatically for every primary key and `UNIQUE` rule, and three foreign keys are covered by those: `customer_profile.user_id`, `ticket_assignment.ticket_id` and `ticket_tag.ticket_id`. The other 12 foreign keys, `ticket.status` and `ticket.created_at` have no index.

## Assumptions

- The task does not list the allowed values, so they were chosen for this design.
- The USER table is called `users`, because USER is a reserved word.
- `phone`, `company_name`, `country` and the `description` of a role, category or tag are optional. A ticket's `description` is required.
- `preferred_language` is English if nobody chooses one.
- A user can exist without a profile, because agents and administrators do not need one.
- The database checks that an assigned agent is a real user, but not that their role is Agent. The application must check that.
- An agent can be assigned to a ticket only once. To assign them again, set `is_active` back to 1.
- If a ticket is opened again, the application should clear `closed_at`.
- The database does not stop a category loop, such as A inside B and B inside A. The application must check that.

## Test results

All 21 tests gave the expected result. The full output is in `Test_Results.txt`.

| Test | Expected | Actual |
|---|---|---|
| 1. Parent rows, then child rows | Accepted | Accepted |
| 2. One profile for the customer | Accepted | Accepted |
| 3. Second profile for the same customer | Rejected | Rejected by `uq_customer_profile_user_id` |
| 4. Root category with a NULL parent | Accepted | Accepted |
| 5. Child category with a valid parent | Accepted | Accepted |
| 6. Add a ticket | Accepted | Accepted |
| 7. Ticket with a category that does not exist | Rejected | Rejected by `fk_ticket_ticket_category` |
| 8. Assign an agent | Accepted | Accepted |
| 9. Assign the same agent again | Rejected | Rejected by `uq_ticket_assignment_ticket_agent` |
| 10. Add a tag to the ticket | Accepted | Accepted |
| 11. Same tag on the same ticket again | Rejected | Rejected by `uq_ticket_tag_ticket_tag` |
| 12. Internal message | `is_internal` = 1 | `is_internal` = 1 |
| 13. Message without the flag | `is_internal` = 0 | `is_internal` = 0 |
| 14. Email that is already used | Rejected | Rejected by `uq_users_email` |
| 15. Status that is not in the list | Rejected | Rejected by `ck_ticket_status` |
| 16. Close a ticket without `closed_at` | Rejected | Rejected by `ck_ticket_closed_at` |
| 17. Close a ticket with `closed_at` | Accepted | Accepted |
| 18. Ticket without a subject | Rejected | Rejected by `NOT NULL` |
| 19. Delete a category that has a ticket | Rejected | Rejected by `fk_ticket_ticket_category` |
| 20. Delete a message that has one attachment | 0 attachments left | 0 attachments left |
| 21. Delete a tag that is on one ticket | 0 `ticket_tag` rows left | 0 `ticket_tag` rows left |
