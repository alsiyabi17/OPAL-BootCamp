USE help_desk;


DELETE FROM ticket_comment;
DELETE FROM ticket_assignment;
DELETE FROM ticket_sla;
DELETE FROM ticket;
DELETE FROM asset;
DELETE FROM team_member;
DELETE FROM team;
DELETE FROM users;
DELETE FROM department;
DELETE FROM role;

DBCC CHECKIDENT ('department', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('users', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('team', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('asset', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket_sla', RESEED, 1) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('ticket_comment', RESEED, 1) WITH NO_INFOMSGS;


PRINT '';
PRINT '=== SAMPLE DATA ===';

SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name)
VALUES (1, 'Admin'), (2, 'Manager'), (3, 'Technician'), (4, 'Requester');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name)
VALUES (1, 'IT'), (2, 'Finance'), (3, 'HR');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT users ON;
INSERT INTO users (user_id, role_id, department_id, first_name, last_name, email, password_hash)
VALUES
    (1, 2, 1, 'Ana', 'Lopez', 'ana@corp.com', 'sample-hash'),
    (2, 3, 1, 'Ben', 'Carter', 'ben@corp.com', 'sample-hash'),
    (3, 4, 2, 'Cara', 'Smith', 'cara@corp.com', 'sample-hash');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT team ON;
INSERT INTO team (team_id, department_id, team_name)
VALUES (10, 1, 'Network'), (11, 1, 'Applications');
SET IDENTITY_INSERT team OFF;

INSERT INTO team_member (team_id, user_id, team_role)
VALUES (10, 2, 'Lead'), (11, 1, 'Member');

SET IDENTITY_INSERT asset ON;
INSERT INTO asset (asset_id, asset_tag, asset_type, status, assigned_to)
VALUES
    (200, 'LAP-01', 'Laptop', 'In use', 3),
    (201, 'MON-02', 'Monitor', 'In stock', NULL);
SET IDENTITY_INSERT asset OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, team_id, asset_id, title, description, category, priority, status)
VALUES (300, 'INC-100', 3, 10, 200, 'VPN fails', 'VPN does not connect', 'Network', 'High', 'Open');
INSERT INTO ticket (ticket_id, ticket_number, requester_id, team_id, asset_id, title, description, category, priority, status, created_at, closed_at)
VALUES (301, 'REQ-101', 1, 11, NULL, 'Report access', 'Needs access to the reports', 'Access', 'Low', 'Closed', '2026-12-20 08:00', '2026-12-20 12:00');
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_sla ON;
INSERT INTO ticket_sla (sla_id, ticket_id, target_response_min, target_resolution_min, first_response_at, resolved_at, breached)
VALUES
    (400, 300, 60, 480, NULL, NULL, 0),
    (401, 301, 240, 2880, '2026-12-20 09:00', '2026-12-20 12:00', 0);
SET IDENTITY_INSERT ticket_sla OFF;

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility, status)
VALUES (300, 2, 1, 'Primary', 'Active'), (301, 2, 1, 'Support', 'Completed');

SET IDENTITY_INSERT ticket_comment ON;
INSERT INTO ticket_comment (comment_id, ticket_id, user_id, content, is_internal)
VALUES
    (1, 300, 2, 'Check the VPN server logs', 1),
    (2, 300, 3, 'It still does not connect', 0);
SET IDENTITY_INSERT ticket_comment OFF;


PRINT '';
PRINT '=== TASK 1: new department, team, technician and team member ===';

INSERT INTO department (department_name, location)
VALUES ('Operations', 'Muscat');

INSERT INTO team (department_id, team_name)
VALUES ((SELECT department_id FROM department WHERE department_name = 'Operations'), 'Field Support');

INSERT INTO users (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (
    (SELECT role_id FROM role WHERE role_name = 'Technician'),
    (SELECT department_id FROM department WHERE department_name = 'Operations'),
    'Sara', 'Said', 'sara@corp.com', 'sample-hash'
);

INSERT INTO team_member (team_id, user_id, team_role)
VALUES (
    (SELECT team_id FROM team WHERE team_name = 'Field Support'),
    (SELECT user_id FROM users WHERE email = 'sara@corp.com'),
    'Lead'
);

SELECT d.department_name, t.team_name, u.first_name, r.role_name, tm.team_role
FROM team_member AS tm
JOIN team AS t ON t.team_id = tm.team_id
JOIN department AS d ON d.department_id = t.department_id
JOIN users AS u ON u.user_id = tm.user_id
JOIN role AS r ON r.role_id = u.role_id
WHERE t.team_name = 'Field Support';


PRINT '';
PRINT '=== TASK 2: new asset and a ticket that uses it ===';

INSERT INTO asset (asset_tag, asset_type, status, assigned_to)
VALUES ('PRN-03', 'Printer', 'In use', 3);

INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description, category, priority)
VALUES (
    'INC-102',
    3,
    (SELECT team_id FROM team WHERE team_name = 'Field Support'),
    (SELECT asset_id FROM asset WHERE asset_tag = 'PRN-03'),
    'Printer jam', 'Paper is stuck in the printer', 'Hardware', 'High'
);

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102'), 60, 480);

SELECT t.ticket_id, t.ticket_number, t.asset_id, a.asset_tag, s.sla_id
FROM ticket AS t
JOIN asset AS a ON a.asset_id = t.asset_id
JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
WHERE t.ticket_number = 'INC-102';


PRINT '';
PRINT '=== TASK 3: ticket with no asset, and its SLA ===';

INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description, category, priority)
VALUES ('REQ-103', 1, 11, NULL, 'Install software', 'Needs a PDF editor', 'Software', 'Medium');

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'REQ-103'), 120, 1440);

SELECT t.ticket_id, t.ticket_number, t.asset_id, COUNT(s.sla_id) AS sla_rows
FROM ticket AS t
LEFT JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
WHERE t.ticket_number = 'REQ-103'
GROUP BY t.ticket_id, t.ticket_number, t.asset_id;


PRINT '';
PRINT '=== TASK 4: two technicians for one ticket ===';

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES
    ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102'),
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'), 1, 'Primary'),
    ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102'),
     (SELECT user_id FROM users WHERE email = 'ben@corp.com'), 1, 'Support');

SELECT t.ticket_number, u.first_name AS technician, ta.responsibility, ta.status
FROM ticket_assignment AS ta
JOIN ticket AS t ON t.ticket_id = ta.ticket_id
JOIN users AS u ON u.user_id = ta.technician_id
WHERE t.ticket_number = 'INC-102'
ORDER BY ta.responsibility;


PRINT '';
PRINT '=== TASK 5: one internal and one public comment ===';

INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal)
VALUES
    ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102'),
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'), 'The roller may need replacing', 1),
    ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102'),
     (SELECT user_id FROM users WHERE email = 'sara@corp.com'), 'We will visit you today', 0);

SELECT t.ticket_number, u.first_name AS author, c.content, c.is_internal
FROM ticket_comment AS c
JOIN ticket AS t ON t.ticket_id = c.ticket_id
JOIN users AS u ON u.user_id = c.user_id
WHERE t.ticket_number = 'INC-102'
ORDER BY c.comment_id;


PRINT '';
PRINT '=== TASK 6: open high-priority tickets ===';

SELECT
    t.ticket_id,
    t.ticket_number,
    t.title,
    CONCAT(u.first_name, ' ', u.last_name) AS requester_name,
    tm.team_name,
    t.priority,
    t.status
FROM ticket AS t
JOIN users AS u ON u.user_id = t.requester_id
JOIN team AS tm ON tm.team_id = t.team_id
WHERE t.status = 'Open' AND t.priority = 'High'
ORDER BY t.ticket_id;


PRINT '';
PRINT '=== TASK 7: comment count for each ticket ===';

SELECT ticket_id, COUNT(*) AS comment_count
FROM ticket_comment
GROUP BY ticket_id
ORDER BY ticket_id;

PRINT '--- 7b: internal and public totals, tickets with 2 or more comments ---';

SELECT
    ticket_id,
    SUM(CAST(is_internal AS INT)) AS internal_count,
    COUNT(*) - SUM(CAST(is_internal AS INT)) AS public_count
FROM ticket_comment
GROUP BY ticket_id
HAVING COUNT(*) >= 2
ORDER BY ticket_id;


PRINT '';
PRINT '=== TASK 8: assets with no tickets ===';

SELECT a.asset_id, a.asset_tag, a.asset_type, a.status
FROM asset AS a
LEFT JOIN ticket AS t ON t.asset_id = a.asset_id
WHERE t.ticket_id IS NULL
ORDER BY a.asset_id;

PRINT '--- 8b: the same question with NOT EXISTS ---';

SELECT a.asset_id, a.asset_tag, a.asset_type, a.status
FROM asset AS a
WHERE NOT EXISTS (SELECT 1 FROM ticket AS t WHERE t.asset_id = a.asset_id)
ORDER BY a.asset_id;


PRINT '';
PRINT '=== TASK 9: technicians and their ticket counts ===';

SELECT
    u.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS technician_name,
    COUNT(ta.ticket_id) AS assigned_tickets
FROM users AS u
LEFT JOIN ticket_assignment AS ta ON ta.technician_id = u.user_id
WHERE u.role_id IN (SELECT role_id FROM role WHERE role_name = 'Technician')
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY assigned_tickets DESC, u.user_id;


PRINT '';
PRINT '=== TASK 10: start work on ticket 300 ===';

PRINT 'Update the ticket status:';
UPDATE ticket
SET status = 'In progress', updated_at = CURRENT_TIMESTAMP
WHERE ticket_id = 300;

PRINT 'Update the first response time:';
UPDATE ticket_sla
SET first_response_at = CURRENT_TIMESTAMP
WHERE ticket_id = 300 AND first_response_at IS NULL;

SELECT t.ticket_id, t.status, t.created_at, s.first_response_at, s.target_response_min, s.breached
FROM ticket AS t
JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
WHERE t.ticket_id = 300;


PRINT '';
PRINT '=== TASK 11: delete ticket 301, children first ===';

PRINT 'Delete the comments:';
DELETE FROM ticket_comment WHERE ticket_id = 301;

PRINT 'Delete the assignments:';
DELETE FROM ticket_assignment WHERE ticket_id = 301;

PRINT 'Delete the SLA:';
DELETE FROM ticket_sla WHERE ticket_id = 301;

PRINT 'Delete the ticket:';
DELETE FROM ticket WHERE ticket_id = 301;

SELECT
    (SELECT COUNT(*) FROM ticket_comment WHERE ticket_id = 301) AS comments_left,
    (SELECT COUNT(*) FROM ticket_assignment WHERE ticket_id = 301) AS assignments_left,
    (SELECT COUNT(*) FROM ticket_sla WHERE ticket_id = 301) AS sla_left,
    (SELECT COUNT(*) FROM ticket WHERE ticket_id = 301) AS tickets_left;


PRINT '';
PRINT '=== TASK 12: transactions ===';

PRINT '--- 12a: every insert works, so COMMIT ---';

BEGIN TRANSACTION;

INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category, priority)
VALUES ('INC-104', 3, 10, 'Slow Wi-Fi', 'Wi-Fi is slow in Finance', 'Network', 'Medium');

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-104'), 120, 1440);

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-104'), 2, 1);

COMMIT TRANSACTION;
PRINT 'COMMIT: ticket INC-104 is saved';

PRINT '--- 12b: the last insert is a duplicate, so ROLLBACK ---';

BEGIN TRANSACTION;

INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category, priority)
VALUES ('INC-105', 3, 10, 'No internet', 'The network cable does not work', 'Network', 'High');

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-105'), 60, 480);

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-105'), 2, 1);

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-105'), 2, 1);

ROLLBACK TRANSACTION;
PRINT 'ROLLBACK: ticket INC-105 is not saved';

PRINT '--- 12c: INC-104 is saved, INC-105 is not ---';

SELECT t.ticket_number, s.sla_id, u.first_name AS technician
FROM ticket AS t
JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
JOIN ticket_assignment AS ta ON ta.ticket_id = t.ticket_id
JOIN users AS u ON u.user_id = ta.technician_id
WHERE t.ticket_number IN ('INC-104', 'INC-105');


PRINT '';
PRINT '=== FINAL CHECK: every ticket has exactly one SLA row ===';

SELECT t.ticket_id, t.ticket_number, t.status, COUNT(s.sla_id) AS sla_rows
FROM ticket AS t
LEFT JOIN ticket_sla AS s ON s.ticket_id = t.ticket_id
GROUP BY t.ticket_id, t.ticket_number, t.status
ORDER BY t.ticket_id;
