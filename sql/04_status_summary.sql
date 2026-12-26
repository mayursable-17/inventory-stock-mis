-- How many items, units, and value fall under each status
SELECT
  status,
  COUNT(*) AS items,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_items,
  SUM(closing) AS units_in_stock,
  ROUND(SUM(closing) * 100.0 / SUM(SUM(closing)) OVER (), 2) AS pct_units,
  ROUND(SUM(closing_retail_value), 2) AS closing_retail_value,
  ROUND(SUM(closing_retail_value) * 100.0 / SUM(SUM(closing_retail_value)) OVER (), 2) AS pct_value,
  ROUND(SUM(sales_dollars), 2) AS sales_dollars,
  SUM(reorder_qty) AS reorder_units_needed
FROM report
GROUP BY status
ORDER BY items DESC;
