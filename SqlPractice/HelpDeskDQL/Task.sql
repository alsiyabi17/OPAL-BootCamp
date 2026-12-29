USE help_desk;

SELECT *
FROM ticket;

SELECT ticket_number AS ticket_no
FROM ticket
ORDER BY ticket_number ASC;

SELECT ticket_id, ticket_number, status
FROM ticket
WHERE status = 'Open';

SELECT ticket_id, ticket_number, priority, status
FROM ticket
WHERE status = 'Open' AND (priority = 'High' OR priority = 'Critical');

SELECT ticket_id, ticket_number, asset_id
FROM ticket
WHERE asset_id IS NULL;

SELECT ticket_id, ticket_number
FROM ticket
WHERE ticket_number LIKE 'INC%';

SELECT asset_id, asset_tag
FROM asset
WHERE asset_tag LIKE '%02';

SELECT user_id, first_name
FROM users
WHERE first_name LIKE '%a%';

SELECT asset_id, asset_tag, status, assigned_to
FROM asset
WHERE (status = 'In use' OR status = 'In stock') AND assigned_to IS NULL;

SELECT sla_id, ticket_id, target_response_min, target_resolution_min, breached
FROM ticket_sla
WHERE breached = 1;

SELECT TOP 2 ticket_id, ticket_number
FROM ticket
ORDER BY ticket_id DESC;

SELECT TOP 1 sla_id, ticket_id, target_response_min
FROM ticket_sla
WHERE target_response_min IS NOT NULL
ORDER BY target_response_min ASC;
