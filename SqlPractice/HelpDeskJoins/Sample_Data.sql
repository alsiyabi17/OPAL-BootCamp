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
    (3, 4, 2, 'Cara', 'Smith', 'cara@corp.com', 'sample-hash'),
    (4, 3, 1, 'Dan', 'Brown', 'dan@corp.com', 'sample-hash');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT team ON;
INSERT INTO team (team_id, department_id, team_name)
VALUES (10, 1, 'Network'), (11, 1, 'Applications'), (12, 2, 'Support');
SET IDENTITY_INSERT team OFF;

INSERT INTO team_member (team_id, user_id, team_role)
VALUES (10, 2, 'Lead'), (11, 1, 'Member'), (11, 4, 'Member');

SET IDENTITY_INSERT asset ON;
INSERT INTO asset (asset_id, asset_tag, asset_type, status, assigned_to)
VALUES
    (200, 'LAP-01', 'Laptop', 'In use', 3),
    (201, 'MON-02', 'Monitor', 'In stock', NULL),
    (202, 'PRN-03', 'Printer', 'Retired', NULL);
SET IDENTITY_INSERT asset OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, team_id, asset_id, title, description, category, priority, status, created_at, closed_at)
VALUES
    (300, 'INC-100', 3, 10, 200, 'VPN fails', 'VPN does not connect', 'Network', 'High', 'Open', '2026-12-20 08:00', NULL),
    (301, 'REQ-101', 1, 11, NULL, 'Report access', 'Needs access to the reports', 'Access', 'Low', 'Closed', '2026-12-20 09:00', '2026-12-20 12:00'),
    (302, 'INC-102', 3, 10, NULL, 'Network down', 'The Finance network is down', 'Network', 'Critical', 'Open', '2026-12-20 10:00', NULL);
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_sla ON;
INSERT INTO ticket_sla (sla_id, ticket_id, target_response_min, target_resolution_min, breached)
VALUES
    (400, 300, 60, 480, 0),
    (401, 301, 240, 2880, 0),
    (402, 302, 15, 120, 1);
SET IDENTITY_INSERT ticket_sla OFF;

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES
    (300, 2, 1, 'Primary'),
    (301, 4, 1, 'Support'),
    (302, 2, 1, 'Primary'),
    (302, 4, 1, 'Support');

SET IDENTITY_INSERT ticket_comment ON;
INSERT INTO ticket_comment (comment_id, ticket_id, user_id, content, is_internal)
VALUES
    (1, 300, 2, 'Check the VPN server logs', 1),
    (2, 300, 3, 'It still does not connect', 0),
    (3, 302, 2, 'Check the main switch', 1);
SET IDENTITY_INSERT ticket_comment OFF;
