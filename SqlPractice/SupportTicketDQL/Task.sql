USE support_ticket;

SELECT *
FROM ticket;

SELECT company_name AS company_name
FROM customer_profile
ORDER BY company_name ASC;

SELECT ticket_id, ticket_number, status
FROM ticket
WHERE status = 'Open';

SELECT ticket_id, ticket_number, channel
FROM ticket
WHERE channel = 'Email' OR channel = 'Chat';

SELECT category_id, category_name, parent_category_id
FROM ticket_category
WHERE parent_category_id IS NULL;

SELECT message_id, ticket_id, message_body, created_at
FROM ticket_message
WHERE ticket_id = 100
ORDER BY created_at ASC;

SELECT message_id, ticket_id, message_body, is_internal
FROM ticket_message
WHERE is_internal = 1;

SELECT category_id, category_name
FROM ticket_category
WHERE category_name LIKE 'L%';

SELECT profile_id, company_name
FROM customer_profile
WHERE company_name LIKE '%e%';

SELECT attachment_id, file_name
FROM ticket_attachment
WHERE file_name LIKE '%.png';

SELECT TOP 2 ticket_id, ticket_number
FROM ticket
ORDER BY ticket_number DESC;

SELECT TOP 3 user_id, first_name
FROM users
ORDER BY first_name ASC;
