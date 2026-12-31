# Design Note: Document Management Aggregation

## How to run

1. The database needs the Document Management joins data. If it is not loaded, run `DocumentManagementJoins/Sample_Data.sql` first. It deletes all rows in `document_management` and loads the sample data.
2. Run `Task.sql`. It only has SELECT statements. It returns 14 result tables, in the order of the task, because queries 5 and 10 have two parts each.

## Execution order

`FROM/JOIN -> WHERE -> GROUP BY -> HAVING -> SELECT -> DISTINCT -> ORDER BY -> TOP`

- `WHERE` removes rows, before the groups are made.
- `HAVING` removes groups, after the groups are made.

## Aggregate choices

| Query | Choice | Why |
|---|---|---|
| 1, 2, 4, 7 to 9, 11, 12 | `COUNT(*)` | Each row is one document or one version, so I count rows |
| 3 | `COUNT(DISTINCT created_by)` | Ben created two documents but is counted once |
| 5 | `MIN`, `MAX` and `AVG` | `MIN` and `MAX` read `document`. `AVG` reads `document_version` in a subquery, so the two tables are not joined and no row is repeated |
| 5, 6 | `AVG(version_number * 1.0)` | `version_number` is an INT, and SQL Server cuts the average of INT values to a whole number |
| 10 | `COUNT(d.document_id)` | Ignores NULL, so a folder with no matching document gets 0. `COUNT(*)` would give 1 |

Without `* 1.0`, the overall average in query 5 is 1 instead of 1.33. Query 6 returns no rows, because the average of document 200 becomes 1 instead of 1.50. `CAST` only sets the result to two decimals.

## NULL handling

- **Query 2:** `current_version_no` cannot be NULL. Budget (202) has 0, so `WHERE current_version_no > 0` removes it.
- **Queries 5 to 8:** Budget has no rows in `document_version`, so it has no group and does not change the average.
- **Query 10:** the LEFT JOIN gives NULL document columns to a folder with no matching document.
- `parent_folder_id` is NULL for the root folders Reports and Policies, but no query counts it.

## Explanations for queries 7 to 12

**Query 7:** `WHERE` removes the version 1 rows before `GROUP BY`. Document 201 has only version 1, so it has no rows left and no group. Document 200 keeps one row, so its count is 1, not 2.

**Query 8:** `GROUP BY` makes a group for document 200 (2 versions) and document 201 (1 version). `HAVING COUNT(*) > 1` then removes document 201. `WHERE` cannot do this, because the count does not exist yet.

**Query 9:** `ORDER BY` runs after `SELECT`, so it can use the alias `document_count`. All counts are 1, so `folder_id` decides the order.

**Query 10:** the same filter gives different folders.

| Filter | Folders | Why |
|---|---|---|
| In `WHERE` | 101 | Runs after the join. Folders 102 and 103 have other titles and folder 100 has a NULL title, so all three are removed |
| In `ON` | 100, 101, 102, 103 | Only decides which documents match. The LEFT JOIN keeps every folder, and folders 100, 102 and 103 get 0 |

**Query 11:** the rows are grouped, counted and sorted, and then `TOP 2` keeps the first two. All folders have 1 document, so the tie-break `folder_id` returns 101 and 102. `TOP` is SQL Server syntax. PostgreSQL and MySQL use `LIMIT 2`.

**Query 12:** the query in the task fails with `Invalid column name 'document_count'`.

- `WHERE` runs before `SELECT`, so the alias does not exist yet.
- Writing `WHERE COUNT(*) > 0` also fails, because the groups do not exist yet.
- The correct query uses `HAVING COUNT(*) > 0` after `GROUP BY`. It repeats `COUNT(*)` because `HAVING` also runs before `SELECT`, so it cannot use the alias.
- It returns all three folders, because every group has at least one row.
