-- TESTS FOR Task.sql
-- Run Task.sql first, then run this whole file at once.
-- Red error messages are normal here: a "rejected" test must give an error.
-- ROLLBACK at the end removes the test rows.
USE help_desk;
SET NOCOUNT ON;

DECLARE @role INT, @department INT, @team INT, @user INT, @ticket INT;

BEGIN TRANSACTION;

PRINT '';
PRINT 'Test 1 (PDF scenario 5): add parent rows, then child rows';
PRINT 'Expected: accepted';
INSERT INTO role (role_name) VALUES ('Technician');
SET @role = SCOPE_IDENTITY();
INSERT INTO department (department_name) VALUES ('IT');
SET @department = SCOPE_IDENTITY();
INSERT INTO team (department_id, team_name) VALUES (@department, 'Network');
SET @team = SCOPE_IDENTITY();
INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (@role, @department, 'Sara', 'Said', 'sara@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @user = (SELECT user_id FROM users WHERE email = 'sara@corp.com');

PRINT '';
PRINT 'Test 2 (PDF scenario 1): add a ticket, then its one SLA row';
PRINT 'Expected: accepted';
INSERT INTO ticket (ticket_number, requester_id, team_id, title, description)
VALUES ('T-101', @user, @team, 'VPN fails', 'VPN does not connect');
SET @ticket = SCOPE_IDENTITY();
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (@ticket, 60, 480);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 3 (PDF scenario 2): add a second SLA row for the same ticket';
PRINT 'Expected: rejected';
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (@ticket, 30, 240);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 4 (PDF scenario 3): add a ticket with an asset that does not exist';
PRINT 'Expected: rejected';
INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description)
VALUES ('T-102', @user, @team, -1, 'Bad asset', 'There is no asset -1');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 5: assign a technician to a ticket';
PRINT 'Expected: accepted';
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by)
VALUES (@ticket, @user, @user);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 6 (PDF scenario 4): assign the same technician again';
PRINT 'Expected: rejected';
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by)
VALUES (@ticket, @user, @user);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 7 (PDF scenario 6): add a user with a role that does not exist';
PRINT 'Expected: rejected';
INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (-1, @department, 'Omar', 'Nasser', 'omar@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 8 (PDF scenario 7): add a user with an email that is already used';
PRINT 'Expected: rejected';
INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (@role, @department, 'Other', 'Sara', 'sara@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 9: use a status that is not in the list';
PRINT 'Expected: rejected';
UPDATE ticket SET status = 'Banana' WHERE ticket_id = @ticket;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 10: close a ticket without closed_at';
PRINT 'Expected: rejected';
UPDATE ticket SET status = 'Closed' WHERE ticket_id = @ticket;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 11: close a ticket with closed_at';
PRINT 'Expected: accepted';
UPDATE ticket SET status = 'Closed', closed_at = CURRENT_TIMESTAMP WHERE ticket_id = @ticket;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 12: add a ticket without a title';
PRINT 'Expected: rejected';
INSERT INTO ticket (ticket_number, requester_id, team_id, description)
VALUES ('T-103', @user, @team, 'The title is missing');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

ROLLBACK TRANSACTION;
