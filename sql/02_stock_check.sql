-- Overall totals, and how many items don't match
SELECT
  COUNT(*) AS items,
  SUM(opening) AS opening,
  SUM(bought) AS bought,
  SUM(sold) AS sold,
  SUM(closing) AS closing,
  SUM(variance <> 0) AS mismatched_items
FROM stock_summary;
