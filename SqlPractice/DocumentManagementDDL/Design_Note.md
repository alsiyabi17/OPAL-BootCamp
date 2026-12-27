# Design Note: Document Management Database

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
- Emails and names are `UNIQUE`, not primary keys, because they can change.

## Foreign keys and relationships

- **1:M:** the child table stores the parent's ID. For example, `document.folder_id` points to `folder`.
- **M:N:** `group_member` joins users and groups. `document_share` joins documents and users.
- **Zero or one:** `document_lock.document_id` is `UNIQUE`, so a document cannot have two locks. No row means no lock.
- **Folder tree:** `folder.parent_folder_id` points to `folder` itself. It is NULL for a root folder.

## Delete and update rules

| Parent | On delete | Why |
|---|---|---|
| Folder | `NO ACTION` | Its documents and child folders would be lost. Move them first |
| Document | `NO ACTION` | Its versions are the history. Set the status to `Archived` |
| User | `NO ACTION` | Folders, documents and versions need the user. Set `is_active` to 0 |
| Group | `CASCADE` on `group_member` | A membership means nothing without its group. The users stay |
| Version | A trigger blocks the delete | Versions are immutable |
| Role, department | `NO ACTION` | Users, groups and folders need them |

All foreign keys use `ON UPDATE NO ACTION`, because the ID numbers never change.

`DROP TABLE` lines go children first, because SQL Server cannot drop a table while another table's foreign key points to it.

## Rules that need a trigger

A `CHECK` cannot compare two tables or stop a delete, so two rules use a trigger:

- `tr_document_version_set_current`: after a version is added, it copies the highest version number to `document.current_version_no`.
- `tr_document_version_immutable`: it stops any change or delete of a saved version.

## Allowed values

| Column | Values | Default | Enforced by |
|---|---|---|---|
| `document.status` | Draft, Published, Archived | Draft | `ck_document_status` |
| `document_share.permission_level` | View, Comment, Edit | View | `ck_document_share_permission_level` |
| `group_member.group_role` | Owner, Member | Member | The application |

## Indexes

The script adds no extra indexes. SQL Server makes one automatically for every primary key and `UNIQUE` rule, and five foreign keys are covered by those: `group_member.group_id`, `folder.parent_folder_id`, `document_version.document_id`, `document_share.document_id` and `document_lock.document_id`. The other 12 foreign keys have no index.

## Assumptions

- The task does not list the allowed values, so they were chosen for this design.
- The USER table is called `users`, because USER is a reserved word.
- SQL Server treats two NULLs as equal in a `UNIQUE` rule, so two root folders cannot have the same name, even in different departments.
- `current_version_no` is 0 until the first version is added. The application should not change it directly, because the trigger only runs when a version is added.
- An expired lock stays in the table until the application deletes it.
- The database does not stop a folder loop, such as a folder inside itself, or A inside B and B inside A. The application must check that.

## Test results

All 17 tests gave the expected result. The full output is in `Test_Results.txt`.

| Test | Expected | Actual |
|---|---|---|
| 1. Parent rows, then child rows | Accepted | Accepted |
| 2. Root folder with a NULL parent | Accepted | Accepted |
| 3. Child folder with a valid parent | Accepted | Accepted |
| 4. Same folder name in the same parent | Rejected | Rejected by `uq_folder_parent_folder_name` |
| 5. Document in a folder that does not exist | Rejected | Rejected by `fk_document_folder` |
| 6. Add versions 1 and 2 | `current_version_no` = 2 | `current_version_no` = 2 |
| 7. Version 2 again for the same document | Rejected | Rejected by `uq_document_version_document_number` |
| 8. Change a saved version | Rejected | Rejected by `tr_document_version_immutable` |
| 9. Share a document | Accepted | Accepted |
| 10. Share it with the same user again | Rejected | Rejected by `uq_document_share_document_user` |
| 11. Permission that is not in the list | Rejected | Rejected by `ck_document_share_permission_level` |
| 12. Lock a document | Accepted | Accepted |
| 13. Lock the same document again | Rejected | Rejected by `uq_document_lock_document` |
| 14. Email that is already used | Rejected | Rejected by `uq_users_email` |
| 15. Document without a title | Rejected | Rejected by `NOT NULL` |
| 16. Delete a folder that has a document | Rejected | Rejected by `fk_document_folder` |
| 17. Delete a group that has one member | 0 members left | 0 members left |
