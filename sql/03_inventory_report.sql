-- Add product details and tell us what action each item needs
CREATE TABLE report AS
WITH days AS (
  -- Number of days covered by the sales data
  SELECT julianday(MAX(SalesDate)) - julianday(MIN(SalesDate)) + 1 AS n
  FROM sales
),
lead AS (
  -- Average days a vendor takes to deliver each item
  SELECT InventoryId,
         AVG(julianday(ReceivingDate) - julianday(PODate)) AS ld
  FROM purchases
  GROUP BY InventoryId
),
info AS (
  -- Store number and product name for each item
  SELECT InventoryId, MAX(Store) AS Store, MAX(Description) AS Description
  FROM (
    SELECT InventoryId, Store, Description FROM beg_inv
    UNION ALL SELECT InventoryId, Store, Description FROM end_inv
    UNION ALL SELECT InventoryId, Store, Description FROM purchases
  )
  GROUP BY InventoryId
)
SELECT
  s.*, i.Store, i.Description,
  -- Daily sales x (delivery days + 7 safety days)
  s.sold / d.n * (l.ld + 7) AS reorder_point,
  CASE
    WHEN s.sold = 0 AND s.closing > 0 THEN 'No sales'
    WHEN s.closing <= s.sold / d.n * (l.ld + 7) THEN 'Reorder'
    WHEN s.closing > s.sold / d.n * 90 THEN 'Slow moving'  -- over 90 days of stock
    ELSE 'OK'
  END AS status
FROM stock_summary s
CROSS JOIN days d
LEFT JOIN lead l USING (InventoryId)
LEFT JOIN info i USING (InventoryId);