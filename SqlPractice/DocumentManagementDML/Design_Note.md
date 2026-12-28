# Design Note: Document Management DML

## How to run

Run the whole `Task.sql`. The tables must already exist, from `DocumentManagementDDL/Task.sql`.

The script first deletes all rows in the `document_management` tables, children before parents, so it starts clean every time. `DBCC CHECKIDENT` resets the automatic numbers, so the new rows get the same IDs on every run.

`document_version` uses `TRUNCATE TABLE` instead of `DELETE`. The schema has a trigger that blocks `DELETE` on this table, because saved versions must not change. `TRUNCATE` empties the whole table without running that trigger, and it also resets the IDs. It is allowed here because no other table has a foreign key to `document_version`. The trigger stays on for the rest of the script.

## Values I changed or added

The task says not to redesign the schema, so I changed the sample values instead.

| Sample value | Value used | Why |
|---|---|---|
| Permission `view` / `edit` | `View` / `Edit` | This is how the schema writes them |
| Document 201 has version 1, but no version row is listed | Added version row 302 | Rule 6: `current_version_no` must match the greatest stored version |
| No expired share | Added share 3: IT Policy with Cara, ended 2026-12-15 | To show rule 5: expired access is not active |

The sample does not give every required column. I made up the last names, emails, folder paths, folder creators, file names, file sizes and the lock reason.

`IDENTITY_INSERT` is turned on only for the sample data, so I can choose the IDs. For the new rows, the database makes the IDs.

## Transactions

A transaction makes many statements work as one: all of them are saved, or none.

| Part | What happens | Result |
|---|---|---|
| 12a | Add the document Budget Plan, its version 1 and one share | All work, so `COMMIT` saves them |
| 12b | Add the document Password Policy, its version 1, one share, then version 1 again | The last one fails, so `ROLLBACK` removes all of them |

In 12b, only the duplicate statement fails. The first three rows are still waiting in the open transaction, so the script runs `ROLLBACK` to remove them. The script does not decide this by itself: I wrote `ROLLBACK` there because I know the last insert fails. Part 12c shows that Budget Plan exists and Password Policy does not.

## Constraint failure

| Error | Constraint | Meaning |
|---|---|---|
| 2627 | `uq_document_version_document_number` | This document already has this version number. The pair must be unique |

## Current version number

A trigger in the schema updates `document.current_version_no` after every new version. In Task 3 the new document has 0, and after Task 4 it has 2. The script never changes this number for a new document. The final check compares it with the greatest version of every document.

## NULL handling

- **Root folders:** `parent_folder_id` is NULL. Task 7 uses `LEFT JOIN`, so root folders stay in the list.
- **Hierarchy text:** `parent.folder_name + ' > '` is NULL when there is no parent, and `CONCAT` treats NULL as empty text. So a root folder shows only its own name.
- **Expiry dates:** NULL means the share or lock never expires, so the queries check `expires_at IS NULL` as well as the date.
- **Version count:** `COUNT(v.version_id)` does not count NULL, so a document with no versions would show 0. `COUNT(*)` would give 1.

## Cardinality

- **Many versions for each document (1:M):** Employee Guide has two versions. Task 9 returns only the latest one for each document.
- **Many users for each document (M:N):** Employee Guide is shared with Ben and Cara, one row for each user.
- **Zero or one lock for each document:** `document_id` is unique in `document_lock`. Annual Report has no lock.

## Affected rows

The 12 tasks do not ask for `UPDATE` or `DELETE`, but rule 7 and the marking do, so I added a small section after Task 12.

| Statement | Rows |
|---|---|
| Update: publish the Employee Guide | 1 |
| Update: turn off expired shares | 1 |
| Delete: unlock the Employee Guide | 1 |

## Delete rules

Most foreign keys use `NO ACTION`, so a parent row cannot be deleted while other rows point to it. Only `group_member` uses `CASCADE`: deleting a group also deletes its members. A lock has no child rows, so it can be deleted directly.
