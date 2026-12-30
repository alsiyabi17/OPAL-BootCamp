USE help_desk;

SELECT t.ticket_number, tm.team_name
FROM ticket AS t
INNER JOIN team AS tm ON t.team_id = tm.team_id
ORDER BY t.ticket_number;

SELECT t.ticket_number, tm.team_name, d.department_name
FROM ticket AS t
INNER JOIN team AS tm ON t.team_id = tm.team_id
INNER JOIN department AS d ON tm.department_id = d.department_id
ORDER BY t.ticket_number;

SELECT tm.team_name, t.ticket_number
FROM team AS tm
LEFT JOIN ticket AS t ON tm.team_id = t.team_id
ORDER BY tm.team_name, t.ticket_number;

SELECT tm.team_id, tm.team_name
FROM team AS tm
LEFT JOIN ticket AS t ON tm.team_id = t.team_id
WHERE t.ticket_id IS NULL
ORDER BY tm.team_name;

SELECT u.email AS user_email, ta.ticket_id, ta.responsibility AS assignment_role
FROM ticket_assignment AS ta
RIGHT JOIN users AS u ON ta.technician_id = u.user_id
ORDER BY u.email, ta.ticket_id;

SELECT tm.team_name, t.ticket_number
FROM team AS tm
FULL OUTER JOIN ticket AS t ON tm.team_id = t.team_id
ORDER BY tm.team_name, t.ticket_number;

SELECT tm.team_name, r.role_name
FROM team AS tm
CROSS JOIN role AS r
ORDER BY tm.team_name, r.role_name;

SELECT u1.first_name AS first_user, u2.first_name AS second_user, u1.role_id
FROM users AS u1
INNER JOIN users AS u2 ON u1.role_id = u2.role_id AND u1.user_id < u2.user_id
ORDER BY u1.user_id, u2.user_id;

SELECT tm.team_name, u.email AS member_email, m.team_role
FROM team_member AS m
INNER JOIN team AS tm ON m.team_id = tm.team_id
INNER JOIN users AS u ON m.user_id = u.user_id
ORDER BY tm.team_name, u.email;

SELECT t.ticket_number, tm.team_name, u.email AS technician_email, ta.responsibility AS assignment_role
FROM ticket AS t
INNER JOIN team AS tm ON t.team_id = tm.team_id
INNER JOIN ticket_assignment AS ta ON t.ticket_id = ta.ticket_id
INNER JOIN users AS u ON ta.technician_id = u.user_id
ORDER BY t.ticket_number, u.email;

SELECT t.ticket_number, a.asset_tag, s.breached AS sla_breached
FROM ticket AS t
LEFT JOIN asset AS a ON t.asset_id = a.asset_id
LEFT JOIN ticket_sla AS s ON t.ticket_id = s.ticket_id
ORDER BY t.ticket_number;

SELECT t.ticket_number, c.content AS internal_comment, u.email AS author_email
FROM ticket AS t
LEFT JOIN ticket_comment AS c ON t.ticket_id = c.ticket_id AND c.is_internal = 1
LEFT JOIN users AS u ON c.user_id = u.user_id
ORDER BY t.ticket_number, c.comment_id;
