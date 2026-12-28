USE support_ticket;


PRINT '=== EMPTY THE TABLES ===';

DELETE FROM ticket_attachment;
DELETE FROM ticket_message;
DELETE FROM ticket_tag;
DELETE FROM tag;
DELETE FROM ticket_assignment;
DELETE FROM ticket;
DELETE FROM ticket_category;
DELETE FROM customer_profile;
DELETE FROM users;
DELETE FROM role;

DBCC CHECKIDENT ('ticket_attachment', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket_message', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket_tag', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('tag', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket_assignment', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket_category', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('customer_profile', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('users', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('role', RESEED, 1) WITH NO_INFOMSGS;


PRINT '';
PRINT '=== SAMPLE DATA ===';

SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name)
VALUES (1, 'Administrator'), (2, 'Agent'), (3, 'Customer');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT users ON;
INSERT INTO users (user_id, role_id, first_name, last_name, email, password_hash)
VALUES
    (1, 2, 'Ana', 'Lopez', 'ana@corp.com', 'sample-hash'),
    (2, 2, 'Ben', 'Carter', 'ben@corp.com', 'sample-hash'),
    (3, 3, 'Cara', 'Smith', 'cara@acme.com', 'sample-hash'),
    (4, 3, 'Dan', 'Miller', 'dan@globex.com', 'sample-hash');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT customer_profile ON;
INSERT INTO customer_profile (profile_id, user_id, company_name)
VALUES (10, 3, 'Acme'), (11, 4, 'Globex');
SET IDENTITY_INSERT customer_profile OFF;

SET IDENTITY_INSERT ticket_category ON;
INSERT INTO ticket_category (category_id, category_name, parent_category_id)
VALUES (1, 'Billing', NULL), (2, 'Invoice', 1), (3, 'Technical', NULL);
SET IDENTITY_INSERT ticket_category OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket
    (ticket_id, ticket_number, requester_id, category_id, subject, description, channel, status, created_at, closed_at)
VALUES
    (100, 'T-100', 3, 2, 'Wrong invoice', 'The invoice total is wrong', 'Email', 'Open', '2026-12-20 09:00', NULL),
    (101, 'T-101', 4, 3, 'Page does not load', 'The home page is empty', 'Web', 'Closed', '2026-12-21 10:00', '2026-12-22 15:00');
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_assignment ON;
INSERT INTO ticket_assignment (assignment_id, ticket_id, agent_id, assigned_by, responsibility)
VALUES (1, 100, 1, 1, 'Primary'), (2, 101, 2, 1, 'Primary');
SET IDENTITY_INSERT ticket_assignment OFF;

SET IDENTITY_INSERT tag ON;
INSERT INTO tag (tag_id, tag_name)
VALUES (1, 'urgent'), (2, 'billing'), (3, 'vip');
SET IDENTITY_INSERT tag OFF;

SET IDENTITY_INSERT ticket_tag ON;
INSERT INTO ticket_tag (ticket_tag_id, ticket_id, tag_id, tagged_by)
VALUES (1, 100, 1, 1), (2, 100, 2, 1), (3, 101, 3, 2);
SET IDENTITY_INSERT ticket_tag OFF;

SET IDENTITY_INSERT ticket_message ON;
INSERT INTO ticket_message (message_id, ticket_id, author_id, message_body, is_internal, created_at)
VALUES
    (1, 100, 3, 'My invoice is wrong, please check it', 0, '2026-12-20 09:05'),
    (2, 100, 1, 'The discount is missing', 1, '2026-12-20 11:30');
SET IDENTITY_INSERT ticket_message OFF;

SET IDENTITY_INSERT ticket_attachment ON;
INSERT INTO ticket_attachment
    (attachment_id, message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES
    (1, 1, 3, 'invoice.pdf', '/files/invoice.pdf', 'pdf', 1500),
    (2, 2, 1, 'notes.txt', '/files/notes.txt', 'txt', 200);
SET IDENTITY_INSERT ticket_attachment OFF;


PRINT '';
PRINT '=== TASK 1: new customer and profile ===';

INSERT INTO users (role_id, first_name, last_name, email, password_hash)
VALUES (
    (SELECT role_id FROM role WHERE role_name = 'Customer'),
    'Sara', 'Said', 'sara@corp.com', 'sample-hash'
);

INSERT INTO customer_profile (user_id, company_name, country)
VALUES ((SELECT user_id FROM users WHERE email = 'sara@corp.com'), 'Corp', 'Oman');

SELECT u.user_id, u.first_name, r.role_name, p.profile_id, p.company_name, p.country
FROM users AS u
JOIN role AS r ON r.role_id = u.role_id
JOIN customer_profile AS p ON p.user_id = u.user_id
WHERE u.email = 'sara@corp.com';


PRINT '';
PRINT '=== TASK 2: parent category and child category ===';

INSERT INTO ticket_category (category_name, parent_category_id)
VALUES ('Account', NULL);

INSERT INTO ticket_category (category_name, parent_category_id)
VALUES ('Login problems', (SELECT category_id FROM ticket_category WHERE category_name = 'Account'));

SELECT child.category_id, child.category_name, parent.category_name AS parent_category
FROM ticket_category AS child
LEFT JOIN ticket_category AS parent ON parent.category_id = child.parent_category_id
ORDER BY child.category_id;


PRINT '';
PRINT '=== TASK 3: new ticket ===';

INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description, channel, priority)
VALUES (
    'T-102',
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    (SELECT category_id FROM ticket_category WHERE category_name = 'Login problems'),
    'Cannot log in', 'The password is not accepted', 'Phone', 'High'
);

SELECT t.ticket_id, t.ticket_number, u.first_name AS requester, c.category_name, t.status, t.priority
FROM ticket AS t
JOIN users AS u ON u.user_id = t.requester_id
JOIN ticket_category AS c ON c.category_id = t.category_id
WHERE t.ticket_number = 'T-102';


PRINT '';
PRINT '=== TASK 4: two agents for the ticket ===';

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES
    ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102'), 2, 1, 'Primary'),
    ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102'), 1, 1, 'Support');

SELECT t.ticket_number, u.first_name AS agent, ta.responsibility
FROM ticket_assignment AS ta
JOIN ticket AS t ON t.ticket_id = ta.ticket_id
JOIN users AS u ON u.user_id = ta.agent_id
WHERE t.ticket_number = 'T-102'
ORDER BY ta.responsibility;


PRINT '';
PRINT '=== TASK 5: new tag on two tickets ===';

INSERT INTO tag (tag_name, description)
VALUES ('follow-up', 'Call the customer again');

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES
    (100, (SELECT tag_id FROM tag WHERE tag_name = 'follow-up'), 1),
    (101, (SELECT tag_id FROM tag WHERE tag_name = 'follow-up'), 2);

SELECT g.tag_name, t.ticket_number, u.first_name AS tagged_by
FROM ticket_tag AS tt
JOIN tag AS g ON g.tag_id = tt.tag_id
JOIN ticket AS t ON t.ticket_id = tt.ticket_id
JOIN users AS u ON u.user_id = tt.tagged_by
WHERE g.tag_name = 'follow-up'
ORDER BY t.ticket_number;


PRINT '';
PRINT '=== TASK 6: public message and internal message ===';

INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES (100, 1, 'We will send you a new invoice', 0);

INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES (100, 2, 'New invoice checked by finance', 1);

SELECT m.message_id, u.first_name AS author, m.message_body, m.is_internal
FROM ticket_message AS m
JOIN users AS u ON u.user_id = m.author_id
WHERE m.message_body IN ('We will send you a new invoice', 'New invoice checked by finance')
ORDER BY m.message_id;


PRINT '';
PRINT '=== TASK 7: attachment on a message ===';

INSERT INTO ticket_attachment (message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES (
    (SELECT message_id FROM ticket_message WHERE message_body = 'We will send you a new invoice'),
    1, 'new_invoice.pdf', '/files/new_invoice.pdf', 'pdf', 1800
);

SELECT a.attachment_id, a.file_name, m.message_body, u.first_name AS uploaded_by
FROM ticket_attachment AS a
JOIN ticket_message AS m ON m.message_id = a.message_id
JOIN users AS u ON u.user_id = a.uploaded_by
WHERE a.file_name = 'new_invoice.pdf';


PRINT '';
PRINT '=== TASK 8: tickets with requester email, category and agent count ===';

SELECT t.ticket_number, u.email AS requester_email, c.category_name, COUNT(ta.agent_id) AS agent_count
FROM ticket AS t
JOIN users AS u ON u.user_id = t.requester_id
JOIN ticket_category AS c ON c.category_id = t.category_id
LEFT JOIN ticket_assignment AS ta ON ta.ticket_id = t.ticket_id
GROUP BY t.ticket_id, t.ticket_number, u.email, c.category_name
ORDER BY t.ticket_id;


PRINT '';
PRINT '=== TASK 9: tickets with tag count ===';

SELECT t.ticket_number, t.subject, COUNT(tt.tag_id) AS tag_count
FROM ticket AS t
LEFT JOIN ticket_tag AS tt ON tt.ticket_id = t.ticket_id
GROUP BY t.ticket_id, t.ticket_number, t.subject
ORDER BY t.ticket_id;

PRINT '--- 9b: tags used on 2 or more tickets ---';

SELECT g.tag_name, COUNT(*) AS ticket_count
FROM tag AS g
JOIN ticket_tag AS tt ON tt.tag_id = g.tag_id
GROUP BY g.tag_id, g.tag_name
HAVING COUNT(*) >= 2;


PRINT '';
PRINT '=== TASK 10: messages of ticket 100, oldest first ===';

SELECT m.message_id, m.created_at, u.first_name AS author, m.message_body, m.is_internal
FROM ticket_message AS m
JOIN users AS u ON u.user_id = m.author_id
WHERE m.ticket_id = 100
ORDER BY m.created_at, m.message_id;

PRINT '--- 10b: number of messages and internal messages ---';

SELECT t.ticket_number, COUNT(*) AS message_count, SUM(CAST(m.is_internal AS INT)) AS internal_count
FROM ticket AS t
JOIN ticket_message AS m ON m.ticket_id = t.ticket_id
GROUP BY t.ticket_id, t.ticket_number;

PRINT '--- 10c: tickets with no messages ---';

SELECT t.ticket_number, t.subject
FROM ticket AS t
WHERE NOT EXISTS (SELECT 1 FROM ticket_message AS m WHERE m.ticket_id = t.ticket_id)
ORDER BY t.ticket_id;


PRINT '';
PRINT '=== TASK 11: closed_at of closed tickets ===';

PRINT 'Update: closed tickets with no closed_at (0 rows expected):';
UPDATE ticket
SET closed_at = CURRENT_TIMESTAMP
WHERE status = 'Closed' AND closed_at IS NULL;

PRINT 'Update: close ticket T-102 (1 row expected):';
UPDATE ticket
SET status = 'Closed', closed_at = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP
WHERE ticket_number = 'T-102' AND closed_at IS NULL;

SELECT ticket_number, status, closed_at
FROM ticket
ORDER BY ticket_id;


PRINT '';
PRINT '=== TASK 12: transactions ===';

PRINT '--- 12a: every insert works, so COMMIT ---';

BEGIN TRANSACTION;

INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-103', 3, 1, 'Payment failed', 'The card was refused');

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-103'), 2, 1);

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-103'), 1, 1);

COMMIT TRANSACTION;
PRINT 'COMMIT: ticket T-103 is saved';

PRINT '--- 12b: the last insert repeats the tag, so ROLLBACK ---';

BEGIN TRANSACTION;

INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-104', 4, 3, 'App is slow', 'Every page takes one minute');

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-104'), 2, 1);

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-104'), 1, 1);

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'T-104'), 1, 1);

ROLLBACK TRANSACTION;
PRINT 'ROLLBACK: ticket T-104 is not saved';

PRINT '--- 12c: T-103 is saved, T-104 is not ---';

SELECT t.ticket_number, u.first_name AS agent, g.tag_name
FROM ticket AS t
JOIN ticket_assignment AS ta ON ta.ticket_id = t.ticket_id
JOIN users AS u ON u.user_id = ta.agent_id
JOIN ticket_tag AS tt ON tt.ticket_id = t.ticket_id
JOIN tag AS g ON g.tag_id = tt.tag_id
WHERE t.ticket_number IN ('T-103', 'T-104');


PRINT '';
PRINT '=== EXTRA: DELETE ===';

PRINT 'Delete: remove the billing tag from ticket 100:';
DELETE FROM ticket_tag
WHERE ticket_id = 100
    AND tag_id IN (SELECT tag_id FROM tag WHERE tag_name = 'billing');

PRINT 'Delete: the vip tag, CASCADE also removes its link to ticket 101:';
DELETE FROM tag
WHERE tag_name = 'vip';

SELECT t.ticket_number, g.tag_name
FROM ticket_tag AS tt
JOIN ticket AS t ON t.ticket_id = tt.ticket_id
JOIN tag AS g ON g.tag_id = tt.tag_id
ORDER BY t.ticket_id, g.tag_name;


PRINT '';
PRINT '=== FINAL CHECK: every customer has one profile ===';

SELECT u.user_id, u.first_name, COUNT(p.profile_id) AS profile_count
FROM users AS u
JOIN role AS r ON r.role_id = u.role_id
LEFT JOIN customer_profile AS p ON p.user_id = u.user_id
WHERE r.role_name = 'Customer'
GROUP BY u.user_id, u.first_name
ORDER BY u.user_id;

PRINT '=== FINAL CHECK: only closed tickets have closed_at ===';

SELECT ticket_id, ticket_number, status, closed_at
FROM ticket
ORDER BY ticket_id;
