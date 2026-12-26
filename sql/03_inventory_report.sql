-- Enriched inventory report with fixed NULL lead-time handling, value metrics,
-- ABC classification, days of stock, turnover, and recommended reorder qty.
DROP TABLE IF EXISTS report;

CREATE TABLE report AS
WITH days AS (
  -- Number of calendar days covered by the sales data (366.0 in leap year 2016)
  SELECT julianday(MAX(SalesDate)) - julianday(MIN(SalesDate)) + 1 AS n
  FROM sales
),
global_lead AS (
  -- Fallback lead time across all purchase order lines (used when item has no 2016 PO)
  SELECT AVG(julianday(ReceivingDate) - julianday(PODate)) AS ld
  FROM purchases
),
p_agg AS (
  -- Per-item purchase metrics and lead time
  SELECT
    InventoryId,
    SUM(Dollars) AS purchase_dollars,
    CASE WHEN SUM(Quantity) > 0 THEN SUM(Dollars) * 1.0 / SUM(Quantity) END AS avg_unit_cost,
    AVG(julianday(ReceivingDate) - julianday(PODate)) AS item_lead_time,
    MAX(Store) AS Store,
    MAX(Brand) AS Brand,
    TRIM(MAX(Description)) AS Description,
    MAX(Size) AS Size,
    MAX(Classification) AS Classification,
    TRIM(MAX(VendorName)) AS vendor_name
  FROM purchases
  GROUP BY InventoryId
),
s_agg AS (
  -- Per-item sales value and fallback product attributes
  SELECT
    InventoryId,
    SUM(SalesDollars) AS sales_dollars,
    CASE WHEN SUM(SalesQuantity) > 0 THEN SUM(SalesDollars) * 1.0 / SUM(SalesQuantity) END AS avg_sales_price,
    SUM(ExciseTax) AS excise_tax,
    MAX(Store) AS Store,
    MAX(Brand) AS Brand,
    TRIM(MAX(Description)) AS Description,
    MAX(Size) AS Size,
    MAX(Classification) AS Classification
  FROM sales
  GROUP BY InventoryId
),
base AS (
  SELECT
    s.InventoryId,
    s.opening,
    s.bought,
    s.sold,
    s.closing,
    s.variance,
    COALESCE(e.Store, p.Store, b.Store, sa.Store) AS Store,
    COALESCE(TRIM(e.City), TRIM(b.City), 'UNKNOWN') AS City,
    COALESCE(e.Brand, p.Brand, b.Brand, sa.Brand) AS Brand,
    -- Prefer end-of-year description so renamed SKUs use the latest label
    COALESCE(TRIM(e.Description), p.Description, TRIM(b.Description), sa.Description) AS Description,
    COALESCE(e.Size, p.Size, b.Size, sa.Size) AS Size,
    CASE COALESCE(p.Classification, sa.Classification)
      WHEN 1 THEN 'Spirits'
      WHEN 2 THEN 'Wine'
      ELSE 'Unknown'
    END AS category,
    COALESCE(p.vendor_name, 'No 2016 purchases') AS vendor_name,
    s.sold * 1.0 / d.n AS avg_daily_sales,
    COALESCE(p.item_lead_time, gl.ld) AS avg_lead_time,
    CASE WHEN p.item_lead_time IS NOT NULL THEN 'Item avg' ELSE 'Global avg' END AS lead_time_source,
    COALESCE(e.Price, b.Price, sa.avg_sales_price, 0.0) AS unit_price,
    p.avg_unit_cost,
    COALESCE(p.purchase_dollars, 0.0) AS purchase_dollars,
    COALESCE(sa.sales_dollars, 0.0) AS sales_dollars,
    COALESCE(sa.excise_tax, 0.0) AS excise_tax,
    -- Reorder point = daily sales x (lead time + 7 safety days); 0 when no sales
    CASE
      WHEN s.sold = 0 THEN 0.0
      ELSE (s.sold * 1.0 / d.n) * (COALESCE(p.item_lead_time, gl.ld) + 7.0)
    END AS reorder_point,
    CASE
      WHEN s.sold > 0 THEN s.closing / (s.sold * 1.0 / d.n)
      ELSE NULL
    END AS days_of_stock,
    CASE
      WHEN (s.opening + s.closing) > 0 THEN s.sold / ((s.opening + s.closing) / 2.0)
      ELSE NULL
    END AS stock_turns
  FROM stock_summary s
  CROSS JOIN days d
  CROSS JOIN global_lead gl
  LEFT JOIN end_inv e USING (InventoryId)
  LEFT JOIN beg_inv b USING (InventoryId)
  LEFT JOIN p_agg p USING (InventoryId)
  LEFT JOIN s_agg sa USING (InventoryId)
),
classified AS (
  SELECT
    *,
    SUM(sales_dollars) OVER (ORDER BY sales_dollars DESC, InventoryId) AS cum_sales,
    SUM(sales_dollars) OVER () AS total_sales,
    CASE
      WHEN sold = 0 AND closing = 0 THEN 'Inactive'
      WHEN sold = 0 AND closing > 0 THEN 'No sales'
      WHEN closing <= reorder_point THEN 'Reorder'
      WHEN closing > avg_daily_sales * 90.0 THEN 'Slow moving'
      ELSE 'OK'
    END AS status
  FROM base
)
SELECT
  InventoryId,
  opening,
  bought,
  sold,
  closing,
  variance,
  Store,
  City,
  Brand,
  Description,
  Size,
  category,
  vendor_name,
  ROUND(avg_daily_sales, 4) AS avg_daily_sales,
  ROUND(avg_lead_time, 2) AS avg_lead_time,
  lead_time_source,
  ROUND(reorder_point, 2) AS reorder_point,
  ROUND(days_of_stock, 1) AS days_of_stock,
  CASE
    WHEN status = 'Reorder' AND reorder_point > closing THEN
      CAST(reorder_point - closing AS INTEGER) +
      CASE WHEN (reorder_point - closing) > CAST(reorder_point - closing AS INTEGER) THEN 1 ELSE 0 END
    ELSE 0
  END AS reorder_qty,
  ROUND(unit_price, 2) AS unit_price,
  ROUND(avg_unit_cost, 2) AS avg_unit_cost,
  ROUND(closing * unit_price, 2) AS closing_retail_value,
  CASE WHEN avg_unit_cost IS NOT NULL THEN ROUND(closing * avg_unit_cost, 2) END AS est_closing_cost,
  ROUND(purchase_dollars, 2) AS purchase_dollars,
  ROUND(sales_dollars, 2) AS sales_dollars,
  ROUND(excise_tax, 2) AS excise_tax,
  ROUND(stock_turns, 2) AS stock_turns,
  CASE
    WHEN sales_dollars <= 0 THEN 'No sales'
    WHEN cum_sales * 1.0 / total_sales <= 0.80 THEN 'A'
    WHEN cum_sales * 1.0 / total_sales <= 0.95 THEN 'B'
    ELSE 'C'
  END AS abc_class,
  status
FROM classified;

CREATE INDEX IF NOT EXISTS idx_report_status ON report(status);
CREATE INDEX IF NOT EXISTS idx_report_store ON report(Store);
CREATE INDEX IF NOT EXISTS idx_report_abc ON report(abc_class);
CREATE INDEX IF NOT EXISTS idx_report_category ON report(category);
