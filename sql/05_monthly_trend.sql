-- Units and dollars sold vs bought in each month of 2016
SELECT
  month,
  SUM(sold) AS sold,
  SUM(bought) AS bought,
  SUM(bought) - SUM(sold) AS net_unit_flow,
  ROUND(SUM(sales_dollars), 2) AS sales_dollars,
  ROUND(SUM(purchase_dollars), 2) AS purchase_dollars,
  ROUND(SUM(sales_dollars) - SUM(purchase_dollars), 2) AS cash_flow_spread
FROM (
  SELECT
    substr(SalesDate, 1, 7) AS month,
    SalesQuantity AS sold,
    0 AS bought,
    SalesDollars AS sales_dollars,
    0.0 AS purchase_dollars
  FROM sales
  UNION ALL
  SELECT
    substr(ReceivingDate, 1, 7) AS month,
    0 AS sold,
    Quantity AS bought,
    0.0 AS sales_dollars,
    Dollars AS purchase_dollars
  FROM purchases
)
GROUP BY month
ORDER BY month;
