-- Vendor delivery performance and spend scorecard (grouped by VendorNumber)
WITH latest_name AS (
  SELECT VendorNumber, TRIM(VendorName) AS vendor_name
  FROM (
    SELECT VendorNumber, VendorName, ReceivingDate,
           ROW_NUMBER() OVER (PARTITION BY VendorNumber ORDER BY ReceivingDate DESC) AS rn
    FROM purchases
  )
  WHERE rn = 1
)
SELECT
  p.VendorNumber,
  ln.vendor_name,
  COUNT(DISTINCT p.PONumber) AS po_count,
  COUNT(*) AS line_items,
  COUNT(DISTINCT p.InventoryId) AS distinct_skus,
  COUNT(DISTINCT p.Store) AS stores_served,
  SUM(p.Quantity) AS total_units,
  ROUND(SUM(p.Dollars), 2) AS total_spend,
  ROUND(AVG(julianday(p.ReceivingDate) - julianday(p.PODate)), 2) AS avg_lead_time,
  MIN(CAST(julianday(p.ReceivingDate) - julianday(p.PODate) AS INTEGER)) AS min_lead_time,
  MAX(CAST(julianday(p.ReceivingDate) - julianday(p.PODate) AS INTEGER)) AS max_lead_time,
  ROUND(SUM(CASE WHEN julianday(p.ReceivingDate) - julianday(p.PODate) <= 7 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct_within_7d
FROM purchases p
JOIN latest_name ln ON ln.VendorNumber = p.VendorNumber
GROUP BY p.VendorNumber, ln.vendor_name
ORDER BY total_spend DESC;
