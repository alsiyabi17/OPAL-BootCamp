USE support_ticket;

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
    (4, 3, 'Dan', 'Miller', 'dan@globex.com', 'sample-hash'),
    (5, 3, 'Eve', 'Brown', 'eve@initech.com', 'sample-hash');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT customer_profile ON;
INSERT INTO customer_profile (profile_id, user_id, company_name)
VALUES (10, 3, 'Acme'), (11, 4, 'Globex'), (12, 5, 'Initech');
SET IDENTITY_INSERT customer_profile OFF;

SET IDENTITY_INSERT ticket_category ON;
INSERT INTO ticket_category (category_id, category_name, parent_category_id)
VALUES (1, 'Billing', NULL), (2, 'Invoice', 1), (3, 'Technical', NULL), (4, 'Login', 3);
SET IDENTITY_INSERT ticket_category OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket
    (ticket_id, ticket_number, requester_id, category_id, subject, description, channel, status, created_at, closed_at)
VALUES
    (100, 'T-100', 3, 2, 'Wrong invoice', 'The invoice total is wrong', 'Email', 'Open', '2026-12-20 09:00', NULL),
    (101, 'T-101', 4, 4, 'Cannot log in', 'The password is not accepted', 'Web', 'Closed', '2026-12-21 10:00', '2026-12-22 15:00'),
    (102, 'T-102', 3, 2, 'Missing invoice', 'The December invoice did not arrive', 'Chat', 'Open', '2026-12-23 08:00', NULL);
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_message ON;
INSERT INTO ticket_message (message_id, ticket_id, author_id, message_body, is_internal, created_at)
VALUES
    (1, 100, 3, 'My invoice is wrong, please check it', 0, '2026-12-20 09:05'),
    (2, 100, 1, 'The discount is missing', 1, '2026-12-20 11:30'),
    (3, 101, 4, 'I cannot log in to my account', 0, '2026-12-21 10:05'),
    (4, 102, 3, 'I did not receive my invoice', 0, '2026-12-23 08:05');
SET IDENTITY_INSERT ticket_message OFF;

SET IDENTITY_INSERT ticket_attachment ON;
INSERT INTO ticket_attachment
    (attachment_id, message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES
    (1, 1, 3, 'invoice.pdf', '/files/invoice.pdf', 'pdf', 1500),
    (2, 2, 1, 'notes.txt', '/files/notes.txt', 'txt', 200),
    (3, 4, 3, 'chat.png', '/files/chat.png', 'png', 900);
SET IDENTITY_INSERT ticket_attachment OFF;

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES
    (100, 1, 1, 'Primary'),
    (101, 2, 1, 'Primary'),
    (102, 1, 1, 'Primary'),
    (102, 2, 1, 'Support');

SET IDENTITY_INSERT tag ON;
INSERT INTO tag (tag_id, tag_name)
VALUES (1, 'urgent'), (2, 'billing'), (3, 'vip'), (4, 'login');
SET IDENTITY_INSERT tag OFF;

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES (100, 1, 1), (100, 2, 1), (101, 4, 2), (102, 2, 1);
