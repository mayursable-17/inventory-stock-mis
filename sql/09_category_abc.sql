-- Category x ABC Class x Status breakdown for value-risk matrix
SELECT
  category,
  abc_class,
  status,
  COUNT(*) AS items,
  SUM(closing) AS closing_units,
  SUM(sold) AS sold_units,
  ROUND(SUM(closing_retail_value), 2) AS closing_retail_value,
  ROUND(SUM(sales_dollars), 2) AS sales_dollars,
  SUM(reorder_qty) AS reorder_qty_needed
FROM report
GROUP BY category, abc_class, status
ORDER BY category, abc_class, status;
