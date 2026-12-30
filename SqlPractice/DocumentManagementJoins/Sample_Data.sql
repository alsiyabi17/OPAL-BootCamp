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
    (3, 3, 1, 'Cara', 'Smith', 'cara@corp.com', 'sample-hash'),
    (4, 3, 2, 'Dan', 'Brown', 'dan@corp.com', 'sample-hash');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT user_group ON;
INSERT INTO user_group (group_id, group_name, department_id)
VALUES (10, 'Finance', 1), (11, 'Auditors', 1), (12, 'IT Staff', 2);
SET IDENTITY_INSERT user_group OFF;

SET IDENTITY_INSERT group_member ON;
INSERT INTO group_member (group_member_id, group_id, user_id, group_role)
VALUES (1, 10, 2, 'Lead'), (2, 11, 3, 'Member'), (3, 12, 1, 'Lead');
SET IDENTITY_INSERT group_member OFF;

SET IDENTITY_INSERT folder ON;
INSERT INTO folder (folder_id, department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES
    (100, 1, NULL, 2, 'Reports', '/Reports'),
    (101, 1, 100, 2, '2026', '/Reports/2026'),
    (102, 2, NULL, 1, 'Policies', '/Policies'),
    (103, 1, 100, 2, 'Archives', '/Reports/Archives');
SET IDENTITY_INSERT folder OFF;

SET IDENTITY_INSERT document ON;
INSERT INTO document (document_id, folder_id, created_by, title, current_version_no)
VALUES
    (200, 101, 2, 'Annual Report', 2),
    (201, 102, 1, 'IT Policy', 1),
    (202, 103, 2, 'Budget', 0);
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
INSERT INTO document_share (share_id, document_id, user_id, permission_level, shared_by, shared_at, expires_at, is_active)
VALUES
    (1, 200, 3, 'View', 2, '2026-12-20', NULL, 1),
    (2, 201, 2, 'Edit', 1, '2026-12-20', NULL, 1),
    (3, 202, 4, 'View', 2, '2026-12-01', '2026-12-15', 0);
SET IDENTITY_INSERT document_share OFF;

SET IDENTITY_INSERT document_lock ON;
INSERT INTO document_lock (lock_id, document_id, locked_by, reason)
VALUES (400, 201, 2, 'Editing the policy');
SET IDENTITY_INSERT document_lock OFF;
