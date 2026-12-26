-- Top 20 products by units sold, with sales dollars and category
SELECT
  TRIM(Description) || ' (' || Size || ')' AS Product,
  TRIM(Description) AS Description,
  Size,
  CASE MAX(Classification)
    WHEN 1 THEN 'Spirits'
    WHEN 2 THEN 'Wine'
    ELSE 'Unknown'
  END AS category,
  SUM(SalesQuantity) AS units_sold,
  ROUND(SUM(SalesDollars), 2) AS sales_dollars,
  ROUND(SUM(SalesDollars) / SUM(SalesQuantity), 2) AS avg_price
FROM sales
GROUP BY TRIM(Description), Size
ORDER BY units_sold DESC
LIMIT 20;
