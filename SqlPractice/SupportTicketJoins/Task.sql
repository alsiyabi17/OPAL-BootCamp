USE support_ticket;

SELECT t.ticket_number, c.category_name
FROM ticket AS t
INNER JOIN ticket_category AS c ON t.category_id = c.category_id
ORDER BY t.ticket_number;

SELECT t.ticket_number, u.email AS agent_email, ta.responsibility
FROM ticket AS t
INNER JOIN ticket_assignment AS ta ON t.ticket_id = ta.ticket_id
INNER JOIN users AS u ON ta.agent_id = u.user_id
ORDER BY t.ticket_number, u.email;

SELECT c.category_name, t.ticket_number
FROM ticket_category AS c
LEFT JOIN ticket AS t ON c.category_id = t.category_id
ORDER BY c.category_name, t.ticket_number;

SELECT c.category_id, c.category_name
FROM ticket_category AS c
LEFT JOIN ticket AS t ON c.category_id = t.category_id
WHERE t.ticket_id IS NULL
ORDER BY c.category_name;

SELECT tg.tag_name, tt.ticket_id
FROM ticket_tag AS tt
RIGHT JOIN tag AS tg ON tt.tag_id = tg.tag_id
ORDER BY tg.tag_name, tt.ticket_id;

SELECT c.category_name, t.ticket_number
FROM ticket_category AS c
FULL OUTER JOIN ticket AS t ON c.category_id = t.category_id
ORDER BY c.category_name, t.ticket_number;

SELECT tg.tag_name, r.role_name
FROM tag AS tg
CROSS JOIN role AS r
ORDER BY tg.tag_name, r.role_name;

SELECT child.category_name AS child_category, parent.category_name AS parent_category
FROM ticket_category AS child
INNER JOIN ticket_category AS parent ON child.parent_category_id = parent.category_id
ORDER BY parent.category_name, child.category_name;

SELECT t.ticket_number, tg.tag_name
FROM ticket_tag AS tt
INNER JOIN ticket AS t ON tt.ticket_id = t.ticket_id
INNER JOIN tag AS tg ON tt.tag_id = tg.tag_id
ORDER BY t.ticket_number, tg.tag_name;

SELECT t.ticket_number, u.email AS customer_email, cp.company_name, c.category_name
FROM ticket AS t
INNER JOIN users AS u ON t.requester_id = u.user_id
INNER JOIN customer_profile AS cp ON u.user_id = cp.user_id
INNER JOIN ticket_category AS c ON t.category_id = c.category_id
ORDER BY t.ticket_number;

SELECT m.message_id, t.ticket_number, u.email AS author_email, a.file_name AS attachment_file_name
FROM ticket_message AS m
INNER JOIN ticket AS t ON m.ticket_id = t.ticket_id
INNER JOIN users AS u ON m.author_id = u.user_id
LEFT JOIN ticket_attachment AS a ON m.message_id = a.message_id
ORDER BY m.message_id, a.attachment_id;

SELECT t.ticket_number, m.message_id, m.message_body AS public_message
FROM ticket AS t
LEFT JOIN ticket_message AS m ON t.ticket_id = m.ticket_id AND m.is_internal = 0
ORDER BY t.ticket_number, m.message_id;
