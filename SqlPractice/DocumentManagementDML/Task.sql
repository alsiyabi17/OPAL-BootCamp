USE document_management;


TRUNCATE TABLE document_version;
DELETE FROM document_lock;
DELETE FROM document_share;
DELETE FROM document;
DELETE FROM folder;
DELETE FROM group_member;
DELETE FROM user_group;
DELETE FROM users;
DELETE FROM department;
DELETE FROM role;

DBCC CHECKIDENT ('document_lock', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('document_share', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('document', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('folder', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('group_member', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('user_group', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('users', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('department', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('role', RESEED, 1) WITH NO_INFOMSGS;


PRINT '';
PRINT '=== SAMPLE DATA ===';

SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name)
VALUES (1, 'Admin'), (2, 'Manager'), (3, 'Viewer');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name)
VALUES (1, 'Finance'), (2, 'IT');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT users ON;
INSERT INTO users (user_id, role_id, department_id, first_name, last_name, email, password_hash)
VALUES
    (1, 1, 2, 'Ana', 'Lopez', 'ana@corp.com', 'sample-hash'),
    (2, 2, 1, 'Ben', 'Carter', 'ben@corp.com', 'sample-hash'),
    (3, 3, 1, 'Cara', 'Smith', 'cara@corp.com', 'sample-hash');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT user_group ON;
INSERT INTO user_group (group_id, group_name, department_id)
VALUES (10, 'Finance', 1), (11, 'Auditors', 1);
SET IDENTITY_INSERT user_group OFF;

SET IDENTITY_INSERT group_member ON;
INSERT INTO group_member (group_member_id, group_id, user_id, group_role)
VALUES (1, 10, 2, 'Lead'), (2, 11, 3, 'Member');
SET IDENTITY_INSERT group_member OFF;

SET IDENTITY_INSERT folder ON;
INSERT INTO folder (folder_id, department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES
    (100, 1, NULL, 2, 'Reports', '/Reports'),
    (101, 1, 100, 2, '2026', '/Reports/2026'),
    (102, 2, NULL, 1, 'Policies', '/Policies');
SET IDENTITY_INSERT folder OFF;

SET IDENTITY_INSERT document ON;
INSERT INTO document (document_id, folder_id, created_by, title, current_version_no)
VALUES
    (200, 101, 2, 'Annual Report', 2),
    (201, 102, 1, 'IT Policy', 1);
SET IDENTITY_INSERT document OFF;

SET IDENTITY_INSERT document_version ON;
INSERT INTO document_version
    (version_id, document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES
    (300, 200, 2, 1, 'report.pdf', '/files/report_v1.pdf', 'pdf', 1000, 'abc'),
    (301, 200, 2, 2, 'report.pdf', '/files/report_v2.pdf', 'pdf', 1500, 'def'),
    (302, 201, 1, 1, 'policy.pdf', '/files/policy_v1.pdf', 'pdf', 800, 'ghi');
SET IDENTITY_INSERT document_version OFF;

SET IDENTITY_INSERT document_share ON;
INSERT INTO document_share (share_id, document_id, user_id, permission_level, shared_by)
VALUES
    (1, 200, 3, 'View', 2),
    (2, 201, 2, 'Edit', 1);
INSERT INTO document_share (share_id, document_id, user_id, permission_level, shared_by, shared_at, expires_at)
VALUES (3, 201, 3, 'View', 1, '2026-12-01', '2026-12-15');
SET IDENTITY_INSERT document_share OFF;

SET IDENTITY_INSERT document_lock ON;
INSERT INTO document_lock (lock_id, document_id, locked_by, expires_at, reason)
VALUES (400, 201, 2, NULL, 'Editing the policy');
SET IDENTITY_INSERT document_lock OFF;


PRINT '';
PRINT '=== TASK 1: new department, user, group and group member ===';

INSERT INTO department (department_name, location)
VALUES ('HR', 'Muscat');

INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (
    (SELECT role_id FROM role WHERE role_name = 'Manager'),
    (SELECT department_id FROM department WHERE department_name = 'HR'),
    'Sara', 'Said', 'sara@corp.com', 'sample-hash'
);

INSERT INTO user_group (group_name, department_id)
VALUES ('HR Team', (SELECT department_id FROM department WHERE department_name = 'HR'));

INSERT INTO group_member (group_id, user_id, group_role)
VALUES (
    (SELECT group_id FROM user_group WHERE group_name = 'HR Team'),
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    'Lead'
);

SELECT d.department_name, g.group_name, u.first_name, r.role_name, gm.group_role
FROM group_member AS gm
JOIN user_group AS g ON g.group_id = gm.group_id
JOIN department AS d ON d.department_id = g.department_id
JOIN users AS u ON u.user_id = gm.user_id
JOIN role AS r ON r.role_id = u.role_id
WHERE g.group_name = 'HR Team';


PRINT '';
PRINT '=== TASK 2: root folder and child folder ===';

INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (
    (SELECT department_id FROM department WHERE department_name = 'HR'),
    NULL,
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    'HR Files', '/HR Files'
);

INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (
    (SELECT department_id FROM department WHERE department_name = 'HR'),
    (SELECT folder_id FROM folder WHERE folder_path = '/HR Files'),
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    'Guides', '/HR Files/Guides'
);

SELECT folder_id, folder_name, parent_folder_id, folder_path
FROM folder
WHERE folder_path IN ('/HR Files', '/HR Files/Guides')
ORDER BY folder_id;


PRINT '';
PRINT '=== TASK 3: document in the child folder ===';

INSERT INTO document (folder_id, created_by, title, description)
VALUES (
    (SELECT folder_id FROM folder WHERE folder_path = '/HR Files/Guides'),
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    'Employee Guide', 'Rules for new employees'
);

SELECT d.document_id, d.title, f.folder_name, d.status, d.current_version_no
FROM document AS d
JOIN folder AS f ON f.folder_id = d.folder_id
WHERE d.title = 'Employee Guide';


PRINT '';
PRINT '=== TASK 4: two versions of the document ===';

INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum, change_note)
VALUES
    ((SELECT document_id FROM document WHERE title = 'Employee Guide'),
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
     1, 'guide.pdf', '/files/guide_v1.pdf', 'pdf', 2000, 'jkl', 'First version'),
    ((SELECT document_id FROM document WHERE title = 'Employee Guide'),
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
     2, 'guide.pdf', '/files/guide_v2.pdf', 'pdf', 2500, 'mno', 'Added holidays');

SELECT d.title, d.current_version_no, v.version_id, v.version_number, v.change_note
FROM document_version AS v
JOIN document AS d ON d.document_id = v.document_id
WHERE d.title = 'Employee Guide'
ORDER BY v.version_number;


PRINT '';
PRINT '=== TASK 5: share the document with two users ===';

INSERT INTO document_share (document_id, user_id, permission_level, shared_by, expires_at)
VALUES
    ((SELECT document_id FROM document WHERE title = 'Employee Guide'),
     (SELECT user_id FROM users WHERE email = 'ben@corp.com'), 'Edit',
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'), NULL),
    ((SELECT document_id FROM document WHERE title = 'Employee Guide'),
     (SELECT user_id FROM users WHERE email = 'cara@corp.com'), 'Comment',
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'), DATEADD(DAY, 30, CURRENT_TIMESTAMP));

SELECT d.title, u.first_name AS shared_with, s.permission_level, s.expires_at
FROM document_share AS s
JOIN document AS d ON d.document_id = s.document_id
JOIN users AS u ON u.user_id = s.user_id
WHERE d.title = 'Employee Guide'
ORDER BY u.first_name;


PRINT '';
PRINT '=== TASK 6: lock the document ===';

INSERT INTO document_lock (document_id, locked_by, expires_at, reason)
VALUES (
    (SELECT document_id FROM document WHERE title = 'Employee Guide'),
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    DATEADD(DAY, 1, CURRENT_TIMESTAMP),
    'Writing version 3'
);

SELECT d.title, COUNT(l.lock_id) AS lock_count
FROM document AS d
LEFT JOIN document_lock AS l ON l.document_id = d.document_id
WHERE d.title = 'Employee Guide'
GROUP BY d.document_id, d.title;


PRINT '';
PRINT '=== TASK 7: folders and their parents ===';

SELECT
    child.folder_id,
    child.folder_name,
    parent.folder_name AS parent_folder,
    CONCAT(parent.folder_name + ' > ', child.folder_name) AS hierarchy
FROM folder AS child
LEFT JOIN folder AS parent ON parent.folder_id = child.parent_folder_id
ORDER BY hierarchy;


PRINT '';
PRINT '=== TASK 8: documents with folder name and version count ===';

SELECT d.document_id, d.title, f.folder_name, COUNT(v.version_id) AS version_count
FROM document AS d
JOIN folder AS f ON f.folder_id = d.folder_id
LEFT JOIN document_version AS v ON v.document_id = d.document_id
GROUP BY d.document_id, d.title, f.folder_name
ORDER BY d.document_id;

PRINT '--- 8b: total size of documents with 2 or more versions ---';

SELECT d.document_id, d.title, COUNT(*) AS version_count, SUM(v.file_size_bytes) AS total_bytes
FROM document AS d
JOIN document_version AS v ON v.document_id = d.document_id
GROUP BY d.document_id, d.title
HAVING COUNT(*) >= 2
ORDER BY d.document_id;


PRINT '';
PRINT '=== TASK 9: latest version of each document ===';

SELECT d.document_id, d.title, v.version_number AS latest_version, v.file_path, v.checksum
FROM document AS d
JOIN document_version AS v ON v.document_id = d.document_id
WHERE v.version_number = (
    SELECT MAX(v2.version_number)
    FROM document_version AS v2
    WHERE v2.document_id = d.document_id
)
ORDER BY d.document_id;


PRINT '';
PRINT '=== TASK 10: documents that Cara can open now ===';

SELECT d.document_id, d.title, s.permission_level, owner.first_name AS shared_by, s.expires_at
FROM document_share AS s
JOIN document AS d ON d.document_id = s.document_id
JOIN users AS u ON u.user_id = s.user_id
JOIN users AS owner ON owner.user_id = s.shared_by
WHERE u.email = 'cara@corp.com'
    AND s.is_active = 1
    AND (s.expires_at IS NULL OR s.expires_at > CURRENT_TIMESTAMP)
ORDER BY d.document_id;


PRINT '';
PRINT '=== TASK 11: locked documents and lock owners ===';

SELECT
    l.lock_id,
    d.title,
    CONCAT(u.first_name, ' ', u.last_name) AS lock_owner,
    l.reason,
    l.expires_at
FROM document_lock AS l
JOIN document AS d ON d.document_id = l.document_id
JOIN users AS u ON u.user_id = l.locked_by
WHERE l.expires_at IS NULL OR l.expires_at > CURRENT_TIMESTAMP
ORDER BY l.lock_id;

PRINT '--- 11b: documents with no lock ---';

SELECT d.document_id, d.title
FROM document AS d
WHERE NOT EXISTS (SELECT 1 FROM document_lock AS l WHERE l.document_id = d.document_id)
ORDER BY d.document_id;


PRINT '';
PRINT '=== TASK 12: transactions ===';

PRINT '--- 12a: every insert works, so COMMIT ---';

BEGIN TRANSACTION;

INSERT INTO document (folder_id, created_by, title)
VALUES (101, 2, 'Budget Plan');

INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title = 'Budget Plan'),
    2, 1, 'budget.pdf', '/files/budget_v1.pdf', 'pdf', 1200, 'pqr');

INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES ((SELECT document_id FROM document WHERE title = 'Budget Plan'), 3, 'View', 2);

COMMIT TRANSACTION;
PRINT 'COMMIT: Budget Plan is saved';

PRINT '--- 12b: the last insert repeats version 1, so ROLLBACK ---';

BEGIN TRANSACTION;

INSERT INTO document (folder_id, created_by, title)
VALUES (102, 1, 'Password Policy');

INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title = 'Password Policy'),
    1, 1, 'password.pdf', '/files/password_v1.pdf', 'pdf', 900, 'stu');

INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES ((SELECT document_id FROM document WHERE title = 'Password Policy'), 3, 'View', 1);

INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title = 'Password Policy'),
    1, 1, 'password.pdf', '/files/password_v1.pdf', 'pdf', 900, 'stu');

ROLLBACK TRANSACTION;
PRINT 'ROLLBACK: Password Policy is not saved';

PRINT '--- 12c: Budget Plan is saved, Password Policy is not ---';

SELECT d.document_id, d.title, v.version_number, u.first_name AS shared_with
FROM document AS d
JOIN document_version AS v ON v.document_id = d.document_id
JOIN document_share AS s ON s.document_id = d.document_id
JOIN users AS u ON u.user_id = s.user_id
WHERE d.title IN ('Budget Plan', 'Password Policy');


PRINT '';
PRINT '=== EXTRA: UPDATE and DELETE ===';

PRINT 'Update: publish the Employee Guide:';
UPDATE document
SET status = 'Published', updated_at = CURRENT_TIMESTAMP
WHERE title = 'Employee Guide';

PRINT 'Update: turn off expired shares:';
UPDATE document_share
SET is_active = 0
WHERE is_active = 1 AND expires_at <= CURRENT_TIMESTAMP;

PRINT 'Delete: unlock the Employee Guide:';
DELETE FROM document_lock
WHERE document_id IN (SELECT document_id FROM document WHERE title = 'Employee Guide');

SELECT
    (SELECT status FROM document WHERE title = 'Employee Guide') AS guide_status,
    (SELECT COUNT(*) FROM document_share WHERE is_active = 0) AS shares_turned_off,
    (SELECT COUNT(*) FROM document_lock) AS locks_left;


PRINT '';
PRINT '=== FINAL CHECK: current_version_no matches the greatest version ===';

SELECT d.document_id, d.title, d.status, d.current_version_no, MAX(v.version_number) AS greatest_version
FROM document AS d
LEFT JOIN document_version AS v ON v.document_id = d.document_id
GROUP BY d.document_id, d.title, d.status, d.current_version_no
ORDER BY d.document_id;
