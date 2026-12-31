USE support_ticket;

SELECT COUNT(*) AS ticket_count
FROM ticket;

SELECT COUNT(*) AS open_ticket_count
FROM ticket
WHERE status = 'Open';

SELECT COUNT(DISTINCT requester_id) AS requester_count
FROM ticket;

SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY COUNT(*) DESC, category_id ASC;

SELECT MIN(tag_id) AS min_tag_id, MAX(tag_id) AS max_tag_id
FROM ticket_tag;

SELECT ticket_id, COUNT(*) AS tag_count
FROM ticket_tag
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY ticket_id;

SELECT category_id, COUNT(*) AS open_ticket_count
FROM ticket
WHERE status = 'Open'
GROUP BY category_id
ORDER BY category_id;

SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
HAVING COUNT(*) > 1
ORDER BY category_id;

SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id ASC;

SELECT c.category_id, COUNT(t.ticket_id) AS open_count_filter_in_where
FROM ticket_category AS c
LEFT JOIN ticket AS t ON c.category_id = t.category_id
WHERE t.status = 'Open'
GROUP BY c.category_id
ORDER BY c.category_id;

SELECT c.category_id, COUNT(t.ticket_id) AS open_count_filter_in_on
FROM ticket_category AS c
LEFT JOIN ticket AS t ON c.category_id = t.category_id AND t.status = 'Open'
GROUP BY c.category_id
ORDER BY c.category_id;

SELECT TOP 2 category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id ASC;

SELECT c.category_id, COUNT(*) AS ticket_count
FROM ticket_category AS c
INNER JOIN ticket AS t ON t.category_id = c.category_id
GROUP BY c.category_id
HAVING COUNT(*) > 1
ORDER BY c.category_id;
