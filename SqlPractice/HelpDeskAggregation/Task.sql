USE help_desk;

SELECT COUNT(*) AS ticket_count
FROM ticket;

SELECT COUNT(*) AS open_ticket_count
FROM ticket
WHERE status = 'Open';

SELECT COUNT(DISTINCT requester_id) AS requester_count
FROM ticket;

SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
ORDER BY COUNT(*) DESC, team_id ASC;

SELECT MIN(target_response_min) AS min_response_min, MAX(target_response_min) AS max_response_min
FROM ticket_sla
WHERE ticket_id IN (300, 302);

SELECT ticket_id, COUNT(*) AS technician_count
FROM ticket_assignment
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY ticket_id;

SELECT team_id, COUNT(*) AS urgent_ticket_count
FROM ticket
WHERE priority IN ('High', 'Critical')
GROUP BY team_id
ORDER BY team_id;

SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
HAVING COUNT(*) > 1
ORDER BY team_id;

SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
ORDER BY ticket_count DESC, team_id ASC;

SELECT tm.team_id, COUNT(t.ticket_id) AS open_count_filter_in_where
FROM team AS tm
LEFT JOIN ticket AS t ON tm.team_id = t.team_id
WHERE t.status = 'Open'
GROUP BY tm.team_id
ORDER BY tm.team_id;

SELECT tm.team_id, COUNT(t.ticket_id) AS open_count_filter_in_on
FROM team AS tm
LEFT JOIN ticket AS t ON tm.team_id = t.team_id AND t.status = 'Open'
GROUP BY tm.team_id
ORDER BY tm.team_id;

SELECT TOP 2 team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
ORDER BY ticket_count DESC, team_id ASC;

SELECT t.team_id, COUNT(*) AS ticket_count
FROM ticket AS t
GROUP BY t.team_id
HAVING COUNT(*) > 1
ORDER BY t.team_id;
