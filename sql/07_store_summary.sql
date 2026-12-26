-- Store-level inventory health scorecard across all 80 stores
SELECT
  Store,
  MAX(City) AS City,
  COUNT(*) AS total_items,
  SUM(status <> 'Inactive') AS active_items,
  SUM(status = 'OK') AS ok_items,
  SUM(status = 'Reorder') AS reorder_items,
  SUM(status = 'Slow moving') AS slow_moving_items,
  SUM(status = 'No sales') AS no_sales_items,
  SUM(status = 'Inactive') AS inactive_items,
  SUM(closing) AS closing_units,
  SUM(sold) AS sold_units,
  SUM(reorder_qty) AS reorder_qty_total,
  ROUND(SUM(closing_retail_value), 2) AS closing_retail_value,
  ROUND(SUM(sales_dollars), 2) AS sales_dollars,
  ROUND(SUM(purchase_dollars), 2) AS purchase_dollars,
  ROUND(SUM(CASE WHEN status IN ('Slow moving', 'No sales') THEN closing ELSE 0 END) * 100.0 / NULLIF(SUM(closing), 0), 2) AS pct_slow_dead_units,
  ROUND(SUM(status = 'Reorder') * 100.0 / NULLIF(SUM(status <> 'Inactive'), 0), 2) AS pct_reorder_active,
  ROUND(AVG(CASE WHEN sold > 0 THEN days_of_stock END), 1) AS avg_days_of_stock,
  ROUND(SUM(sold) * 1.0 / NULLIF(SUM((opening + closing) / 2.0), 0), 2) AS stock_turns,
  SUM(abc_class = 'A') AS abc_a_items
FROM report
GROUP BY Store
ORDER BY sales_dollars DESC;
