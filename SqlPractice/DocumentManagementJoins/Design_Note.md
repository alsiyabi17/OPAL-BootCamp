# Design Note: Document Management Joins

## How to run

1. Run `Sample_Data.sql`. It deletes all rows in `document_management` and loads the sample data from the task.
2. Run `Task.sql`. It returns 12 result tables, in the order of the task.

## Join choices

| Query | Join | Why |
|---|---|---|
| 1, 2 | INNER JOIN | Every document has a folder, and every folder has a department |
| 3 | LEFT JOIN | Keeps folders that have no documents |
| 4 | LEFT JOIN and `IS NULL` | Keeps only the folders with no document |
| 5 | RIGHT JOIN | Keeps every user, because `users` is the right table |
| 6 | FULL OUTER JOIN | Keeps unmatched rows from both tables |
| 7 | CROSS JOIN | Every role with every department: 3 x 2 = 6 rows |
| 8 | Self join | `child` and `parent` are the same table. Each child has one parent, so there are no mirrored pairs |
| 9 | INNER JOIN | `group_member` is the junction table between groups and users |
| 10 | INNER JOIN | Each version has one document and one uploader, and each user has one department, so no version is repeated |
| 11 | LEFT JOIN | Keeps documents with no share or no lock. `users` is joined twice: `recipient` and `holder` |
| 12 | LEFT JOIN | Keeps documents with no active share |

## NULL handling

- **Reports folder:** it has no direct documents, so its document is NULL in queries 3 and 6, and it is the only row in query 4.
- **Query 5:** Ana has no share, so the permission is NULL. Dan's share is expired, but it is still a share, so it appears.
- **Query 6:** `document.folder_id` cannot be NULL, so there are no documents without a folder. Only the folder side has an unmatched row.
- **Query 8:** Reports and Policies have no parent, so the INNER JOIN does not return them as children.
- **Query 11:** Annual Report and Budget have no lock, so the lock holder is NULL. Every document has a share, so no recipient is NULL.
- **Query 12:** the filter `is_active = 1` is in `ON`. In `WHERE`, it would remove Budget, whose only share is expired.

## SQL Server

- The table is called `users`, because `USER` is a reserved word.
- `is_active` is `BIT`, so TRUE is 1 and FALSE is 0.
- In `ORDER BY ... ASC`, NULL comes first.
- MySQL does not have `FULL OUTER JOIN`. SQL Server and PostgreSQL do.

## Values changed to fit the schema

| Sample value | Value used |
|---|---|
| Permission `view` | `View` |
| Permission `edit` | `Edit` |
