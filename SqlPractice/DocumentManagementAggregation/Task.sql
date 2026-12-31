USE document_management;

SELECT COUNT(*) AS document_count
FROM document;

SELECT COUNT(*) AS versioned_document_count
FROM document
WHERE current_version_no > 0;

SELECT COUNT(DISTINCT created_by) AS creator_count
FROM document;

SELECT folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY COUNT(*) DESC, folder_id ASC;

SELECT
    MIN(current_version_no) AS min_current_version,
    MAX(current_version_no) AS max_current_version,
    (SELECT CAST(AVG(version_number * 1.0) AS DECIMAL(4, 2)) FROM document_version) AS average_version
FROM document;

SELECT document_id, CAST(AVG(version_number * 1.0) AS DECIMAL(4, 2)) AS average_version
FROM document_version
GROUP BY document_id
ORDER BY document_id;

SELECT document_id, CAST(AVG(version_number * 1.0) AS DECIMAL(4, 2)) AS average_version
FROM document_version
GROUP BY document_id
HAVING AVG(version_number * 1.0) > 1
ORDER BY document_id;

SELECT document_id, COUNT(*) AS later_version_count
FROM document_version
WHERE version_number >= 2
GROUP BY document_id
ORDER BY document_id;

SELECT document_id, COUNT(*) AS version_count
FROM document_version
GROUP BY document_id
HAVING COUNT(*) > 1
ORDER BY document_id;

SELECT folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count DESC, folder_id ASC;

SELECT f.folder_id, COUNT(d.document_id) AS a_title_count_filter_in_where
FROM folder AS f
LEFT JOIN document AS d ON f.folder_id = d.folder_id
WHERE d.title LIKE 'A%'
GROUP BY f.folder_id
ORDER BY f.folder_id;

SELECT f.folder_id, COUNT(d.document_id) AS a_title_count_filter_in_on
FROM folder AS f
LEFT JOIN document AS d ON f.folder_id = d.folder_id AND d.title LIKE 'A%'
GROUP BY f.folder_id
ORDER BY f.folder_id;

SELECT TOP 2 folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count DESC, folder_id ASC;

SELECT d.folder_id, COUNT(*) AS document_count
FROM document AS d
GROUP BY d.folder_id
HAVING COUNT(*) > 0
ORDER BY d.folder_id;
