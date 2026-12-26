-- Units sold and bought in each month of 2016
SELECT month, SUM(sold) AS sold, SUM(bought) AS bought
FROM (
  SELECT substr(SalesDate, 1, 7) AS month, SalesQuantity AS sold, 0 AS bought
  FROM sales
  UNION ALL
  SELECT substr(ReceivingDate, 1, 7), 0, Quantity
  FROM purchases
)
GROUP BY month
ORDER BY month;