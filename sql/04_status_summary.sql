-- How many items fall under each status
SELECT status, COUNT(*) AS items, SUM(closing) AS units_in_stock
FROM report
GROUP BY status
ORDER BY items DESC;