-- Build one row per item showing how its stock moved in 2016
DROP TABLE IF EXISTS stock_summary;

CREATE TABLE stock_summary AS
SELECT
  InventoryId,
  SUM(o) AS opening,   -- stock at the start of the year
  SUM(b) AS bought,    -- stock received from vendors
  SUM(s) AS sold,      -- stock sold to customers
  SUM(c) AS closing,   -- actual stock at the end of the year
  -- actual closing minus expected closing (0 means they match)
  SUM(c) - (SUM(o) + SUM(b) - SUM(s)) AS variance
FROM (
  -- Stack the four tables so they can be totalled together
  SELECT InventoryId, onHand AS o, 0 AS b, 0 AS s, 0 AS c FROM beg_inv
  UNION ALL SELECT InventoryId, 0, Quantity, 0, 0 FROM purchases
  UNION ALL SELECT InventoryId, 0, 0, SalesQuantity, 0 FROM sales
  UNION ALL SELECT InventoryId, 0, 0, 0, onHand FROM end_inv
)
GROUP BY InventoryId;
