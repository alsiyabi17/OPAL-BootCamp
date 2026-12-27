USE support_ticket;
SET NOCOUNT ON;

DECLARE @customer_role INT, @agent_role INT, @customer INT, @agent INT;
DECLARE @root INT, @child INT, @ticket INT, @tag INT, @message INT;
DECLARE @flag BIT, @rows INT;

BEGIN TRANSACTION;

PRINT '';
PRINT 'Test 1 (PDF scenario 5): add parent rows, then child rows';
PRINT 'Expected: accepted';
INSERT INTO role (role_name) VALUES ('Customer');
SET @customer_role = SCOPE_IDENTITY();
INSERT INTO role (role_name) VALUES ('Agent');
SET @agent_role = SCOPE_IDENTITY();
INSERT INTO users (role_id, first_name, last_name, email, password_hash)
VALUES (@customer_role, 'Sara', 'Said', 'sara@corp.com', 'sample-hash'),
       (@agent_role, 'Omar', 'Nasser', 'omar@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @customer = (SELECT user_id FROM users WHERE email = 'sara@corp.com');
SET @agent = (SELECT user_id FROM users WHERE email = 'omar@corp.com');

PRINT '';
PRINT 'Test 2 (PDF scenario 1): add one profile for the customer';
PRINT 'Expected: accepted';
INSERT INTO customer_profile (user_id, company_name, country)
VALUES (@customer, 'Corp', 'Oman');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 3 (PDF scenario 1): add a second profile for the same customer';
PRINT 'Expected: rejected';
INSERT INTO customer_profile (user_id, company_name, country)
VALUES (@customer, 'Other Corp', 'Oman');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 4 (PDF scenario 2): add a root category with a NULL parent';
PRINT 'Expected: accepted';
INSERT INTO ticket_category (category_name, parent_category_id)
VALUES ('Software', NULL);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @root = (SELECT category_id FROM ticket_category WHERE category_name = 'Software');

PRINT '';
PRINT 'Test 5 (PDF scenario 2): add a child category with a valid parent';
PRINT 'Expected: accepted';
INSERT INTO ticket_category (category_name, parent_category_id)
VALUES ('Login problems', @root);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @child = (SELECT category_id FROM ticket_category WHERE category_name = 'Login problems');

PRINT '';
PRINT 'Test 6: add a ticket';
PRINT 'Expected: accepted';
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-101', @customer, @child, 'Cannot log in', 'The password is not accepted');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';
SET @ticket = (SELECT ticket_id FROM ticket WHERE ticket_number = 'T-101');

PRINT '';
PRINT 'Test 7 (PDF scenario 6): add a ticket with a category that does not exist';
PRINT 'Expected: rejected';
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-102', @customer, -1, 'Bad category', 'There is no category -1');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 8: assign an agent to the ticket';
PRINT 'Expected: accepted';
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by)
VALUES (@ticket, @agent, @agent);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 9: assign the same agent again';
PRINT 'Expected: rejected';
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by)
VALUES (@ticket, @agent, @agent);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 10: add a tag to the ticket';
PRINT 'Expected: accepted';
INSERT INTO tag (tag_name) VALUES ('urgent');
SET @tag = SCOPE_IDENTITY();
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES (@ticket, @tag, @agent);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 11 (PDF scenario 3): add the same tag to the same ticket again';
PRINT 'Expected: rejected';
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES (@ticket, @tag, @agent);
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 12 (PDF scenario 4): add an internal message';
PRINT 'Expected: is_internal = 1';
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES (@ticket, @agent, 'Check the account first', 1);
SET @message = SCOPE_IDENTITY();
SET @flag = (SELECT is_internal FROM ticket_message WHERE message_id = @message);
PRINT 'Actual: is_internal = ' + CAST(@flag AS VARCHAR(1));

PRINT '';
PRINT 'Test 13: add a message without the flag (public reply by default)';
PRINT 'Expected: is_internal = 0';
INSERT INTO ticket_message (ticket_id, author_id, message_body)
VALUES (@ticket, @agent, 'We are looking at it');
SET @message = SCOPE_IDENTITY();
SET @flag = (SELECT is_internal FROM ticket_message WHERE message_id = @message);
PRINT 'Actual: is_internal = ' + CAST(@flag AS VARCHAR(1));

PRINT '';
PRINT 'Test 14 (PDF scenario 7): add a user with an email that is already used';
PRINT 'Expected: rejected';
INSERT INTO users (role_id, first_name, last_name, email, password_hash)
VALUES (@customer_role, 'Other', 'Sara', 'sara@corp.com', 'sample-hash');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 15: use a status that is not in the list';
PRINT 'Expected: rejected';
UPDATE ticket SET status = 'Banana' WHERE ticket_id = @ticket;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 16: close a ticket without closed_at';
PRINT 'Expected: rejected';
UPDATE ticket SET status = 'Closed' WHERE ticket_id = @ticket;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 17: close a ticket with closed_at';
PRINT 'Expected: accepted';
UPDATE ticket SET status = 'Closed', closed_at = CURRENT_TIMESTAMP WHERE ticket_id = @ticket;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 18: add a ticket without a subject';
PRINT 'Expected: rejected';
INSERT INTO ticket (ticket_number, requester_id, category_id, description)
VALUES ('T-103', @customer, @child, 'The subject is missing');
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 19: delete a category that has a ticket';
PRINT 'Expected: rejected';
DELETE FROM ticket_category WHERE category_id = @child;
IF @@ERROR = 0 PRINT 'Actual: accepted'; ELSE PRINT 'Actual: rejected';

PRINT '';
PRINT 'Test 20: delete a message that has one attachment';
PRINT 'Expected: 0 attachments left';
INSERT INTO ticket_attachment (message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES (@message, @agent, 'screen.png', '/files/screen.png', 'png', 2048);
SET @rows = (SELECT COUNT(*) FROM ticket_attachment WHERE message_id = @message);
PRINT 'Before: ' + CAST(@rows AS VARCHAR(10)) + ' attachment';
DELETE FROM ticket_message WHERE message_id = @message;
SET @rows = (SELECT COUNT(*) FROM ticket_attachment WHERE message_id = @message);
PRINT 'Actual: ' + CAST(@rows AS VARCHAR(10)) + ' attachments left';

PRINT '';
PRINT 'Test 21: delete a tag that is on one ticket';
PRINT 'Expected: 0 ticket_tag rows left';
SET @rows = (SELECT COUNT(*) FROM ticket_tag WHERE tag_id = @tag);
PRINT 'Before: ' + CAST(@rows AS VARCHAR(10)) + ' ticket_tag row';
DELETE FROM tag WHERE tag_id = @tag;
SET @rows = (SELECT COUNT(*) FROM ticket_tag WHERE tag_id = @tag);
PRINT 'Actual: ' + CAST(@rows AS VARCHAR(10)) + ' ticket_tag rows left';

ROLLBACK TRANSACTION;
