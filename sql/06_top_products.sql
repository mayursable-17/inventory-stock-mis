-- The 10 products that sold the most units
SELECT Description, Size, SUM(SalesQuantity) AS units_sold
FROM sales
GROUP BY Description, Size
ORDER BY units_sold DESC
LIMIT 10;