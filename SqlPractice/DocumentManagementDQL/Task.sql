USE document_management;

SELECT *
FROM users;

SELECT folder_name AS folder_name
FROM folder
ORDER BY folder_name ASC;

SELECT folder_id, folder_name, parent_folder_id
FROM folder
WHERE parent_folder_id IS NULL;

SELECT folder_id, folder_name, department_id
FROM folder
WHERE department_id = 1;

SELECT document_id, title, created_by
FROM document
WHERE created_by = 2
ORDER BY title ASC;

SELECT document_id, title, current_version_no
FROM document
WHERE current_version_no > 0;

SELECT document_id, title
FROM document
WHERE title LIKE 'A%';

SELECT document_id, title
FROM document
WHERE title LIKE '%o%';

SELECT user_id, first_name
FROM users
WHERE first_name LIKE '%n';

SELECT share_id, document_id, user_id, permission_level
FROM document_share
WHERE permission_level = 'View'
ORDER BY document_id ASC;

SELECT TOP 2 document_id, title, current_version_no
FROM document
ORDER BY current_version_no DESC;

SELECT TOP 1 version_id, document_id, version_number
FROM document_version
WHERE document_id = 200
ORDER BY version_number DESC;
