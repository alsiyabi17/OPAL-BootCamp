USE document_management;

SELECT d.title AS document_title, f.folder_name
FROM document AS d
INNER JOIN folder AS f ON d.folder_id = f.folder_id
ORDER BY d.title;

SELECT d.title AS document_title, f.folder_name, dep.department_name
FROM document AS d
INNER JOIN folder AS f ON d.folder_id = f.folder_id
INNER JOIN department AS dep ON f.department_id = dep.department_id
ORDER BY d.title;

SELECT f.folder_name, d.title AS document_title
FROM folder AS f
LEFT JOIN document AS d ON f.folder_id = d.folder_id
ORDER BY f.folder_name, d.title;

SELECT f.folder_id, f.folder_name
FROM folder AS f
LEFT JOIN document AS d ON f.folder_id = d.folder_id
WHERE d.document_id IS NULL
ORDER BY f.folder_name;

SELECT u.email AS user_email, s.permission_level
FROM document_share AS s
RIGHT JOIN users AS u ON s.user_id = u.user_id
ORDER BY u.email, s.permission_level;

SELECT f.folder_name, d.title AS document_title
FROM folder AS f
FULL OUTER JOIN document AS d ON f.folder_id = d.folder_id
ORDER BY f.folder_name, d.title;

SELECT r.role_name, dep.department_name
FROM role AS r
CROSS JOIN department AS dep
ORDER BY r.role_name, dep.department_name;

SELECT child.folder_name AS child_folder, parent.folder_name AS parent_folder
FROM folder AS child
INNER JOIN folder AS parent ON child.parent_folder_id = parent.folder_id
ORDER BY parent.folder_name, child.folder_name;

SELECT g.group_name, u.email AS member_email, gm.group_role
FROM group_member AS gm
INNER JOIN user_group AS g ON gm.group_id = g.group_id
INNER JOIN users AS u ON gm.user_id = u.user_id
ORDER BY g.group_name, u.email;

SELECT d.title AS document_title, v.version_number, u.email AS uploader_email, dep.department_name AS uploader_department
FROM document_version AS v
INNER JOIN document AS d ON v.document_id = d.document_id
INNER JOIN users AS u ON v.uploaded_by = u.user_id
INNER JOIN department AS dep ON u.department_id = dep.department_id
ORDER BY d.title, v.version_number;

SELECT d.title AS document_title, recipient.email AS recipient_email, holder.email AS lock_holder_email
FROM document AS d
LEFT JOIN document_share AS s ON d.document_id = s.document_id
LEFT JOIN users AS recipient ON s.user_id = recipient.user_id
LEFT JOIN document_lock AS l ON d.document_id = l.document_id
LEFT JOIN users AS holder ON l.locked_by = holder.user_id
ORDER BY d.title, recipient.email;

SELECT d.title AS document_title, u.email AS recipient_email, s.permission_level
FROM document AS d
LEFT JOIN document_share AS s ON d.document_id = s.document_id AND s.is_active = 1
LEFT JOIN users AS u ON s.user_id = u.user_id
ORDER BY d.title, u.email;
