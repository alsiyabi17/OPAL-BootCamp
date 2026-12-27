USE document_management;
SET NOCOUNT ON;

DECLARE @role INT, @department INT, @user INT, @group INT, @members INT;
DECLARE @root INT, @child INT, @document INT, @current INT;

BEGIN TRANSACTION;

PRINT '';
PRINT 'Test 1 (PDF scenario 5): add parent rows, then child rows';
PRINT 'Expected: accepted';
INSERT INTO role (role_name) VALUES ('Editor');
SET @role = SCOPE_IDENTITY();
INSERT INTO department (department_name) VALUES ('Finance');
SET @department = SCOPE_IDENTITY();
INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (@role, @department, 'Sara', 'Said', 'sara@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @user = (SELECT user_id FROM users WHERE email = 'sara@corp.com');

PRINT '';
PRINT 'Test 2 (PDF scenario 1): add a root folder with a NULL parent';
PRINT 'Expected: accepted';
INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (@department, NULL, @user, 'Finance', '/Finance');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @root = (SELECT folder_id FROM folder WHERE folder_path = '/Finance');

PRINT '';
PRINT 'Test 3 (PDF scenario 1): add a child folder with a valid parent';
PRINT 'Expected: accepted';
INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (@department, @root, @user, 'Reports', '/Finance/Reports');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @child = (SELECT folder_id FROM folder WHERE folder_path = '/Finance/Reports');

PRINT '';
PRINT 'Test 4: add a second Reports folder in the same parent';
PRINT 'Expected: rejected';
INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (@department, @root, @user, 'Reports', '/Finance/Reports');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 5 (PDF scenario 6): add a document in a folder that does not exist';
PRINT 'Expected: rejected';
INSERT INTO document (folder_id, created_by, title)
VALUES (-1, @user, 'Lost document');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 6: add a document, then versions 1 and 2';
PRINT 'Expected: current_version_no = 2';
INSERT INTO document (folder_id, created_by, title)
VALUES (@child, @user, 'Budget plan');
SET @document = SCOPE_IDENTITY();
INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES (@document, @user, 1, 'plan.pdf', '/files/plan_v1.pdf', 'pdf', 2048, 'sample-checksum');
INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES (@document, @user, 2, 'plan.pdf', '/files/plan_v2.pdf', 'pdf', 2048, 'sample-checksum');
SET @current = (SELECT current_version_no FROM document WHERE document_id = @document);
PRINT 'Actual: current_version_no = ' + CAST(@current AS VARCHAR(10));

PRINT '';
PRINT 'Test 7 (PDF scenario 2): add version 2 again for the same document';
PRINT 'Expected: rejected';
INSERT INTO document_version
    (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES (@document, @user, 2, 'plan.pdf', '/files/plan_v2.pdf', 'pdf', 2048, 'sample-checksum');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 8: change a saved version';
PRINT 'Expected: rejected';
UPDATE document_version SET file_name = 'new.pdf' WHERE document_id = @document;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 9: share the document with a user';
PRINT 'Expected: accepted';
INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES (@document, @user, 'View', @user);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 10 (PDF scenario 3): share it with the same user again';
PRINT 'Expected: rejected';
INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES (@document, @user, 'Edit', @user);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 11: use a permission that is not in the list';
PRINT 'Expected: rejected';
UPDATE document_share SET permission_level = 'Banana' WHERE document_id = @document;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 12: lock the document';
PRINT 'Expected: accepted';
INSERT INTO document_lock (document_id, locked_by, reason)
VALUES (@document, @user, 'Editing');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 13 (PDF scenario 4): lock the same document again';
PRINT 'Expected: rejected';
INSERT INTO document_lock (document_id, locked_by, reason)
VALUES (@document, @user, 'Second lock');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 14 (PDF scenario 7): add a user with an email that is already used';
PRINT 'Expected: rejected';
INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (@role, @department, 'Other', 'Sara', 'sara@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 15: add a document without a title';
PRINT 'Expected: rejected';
INSERT INTO document (folder_id, created_by)
VALUES (@child, @user);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 16: delete a folder that has a document in it';
PRINT 'Expected: rejected';
DELETE FROM folder WHERE folder_id = @child;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 17: delete a group that has one member';
PRINT 'Expected: 0 members left';
INSERT INTO user_group (group_name, department_id) VALUES ('Auditors', @department);
SET @group = SCOPE_IDENTITY();
INSERT INTO group_member (group_id, user_id) VALUES (@group, @user);
SET @members = (SELECT COUNT(*) FROM group_member WHERE group_id = @group);
PRINT 'Before: ' + CAST(@members AS VARCHAR(10)) + ' member';
DELETE FROM user_group WHERE group_id = @group;
SET @members = (SELECT COUNT(*) FROM group_member WHERE group_id = @group);
PRINT 'Actual: ' + CAST(@members AS VARCHAR(10)) + ' members left';

ROLLBACK TRANSACTION;
