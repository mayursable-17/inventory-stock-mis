# Inventory & Stock MIS Report (2016)

An inventory report and 3-page Power BI dashboard and an Excel report showing which items need reordering and which stock is slow moving.

## Data
PwC Inventory Analysis Case Study (Bibitor, LLC, a fictional retail chain): beginning inventory, ending inventory, purchases and sales files.
https://www.pwc.com/us/en/careers/university-relations/data-and-analytics-case-studies-files.html

Raw data is not included in this repository.

## Tools
SQLite (DB Browser), SQL, Power BI, DAX, Excel (PivotTable, slicer, conditional formatting)

## Method
1. Imported the four CSV files into SQLite.
2. Reconciled stock per item: opening + purchases - sales, compared with closing stock.
3. Calculated reorder points from average daily sales and supplier lead time.
4. Classified every item by status and built the dashboard.
5. Summarised item status by store in an Excel PivotTable.

## Key findings
- 12.8 million sales records and 276,389 store-item combinations analysed.
- Stock reconciled with zero variance.
- 48,268 items (17.5%) were at or below their reorder point at year end.
- 103,809 items (37.6%) were slow moving and 5,788 (2.1%) had no sales.
- Slow-moving and unsold items held 51% of closing stock units.

## Status rules (applied in this order)
| Status | Rule |
|---|---|
| No sales | Nothing sold, but stock is on hand |
| Reorder | Closing stock is at or below daily sales x (lead time + 7 days) |
| Slow moving | More than 90 days of stock |
| OK | All other items |

## Limitations
- Daily sales is a full-year average, so seasonal peaks are not reflected.
- The 7-day safety stock and 90-day slow-moving limit are assumptions.

## Dashboard
![Overview](screenshots/overview.png)
![Action List](screenshots/action_list.png)
![Sales and Purchases](screenshots/sales_purchases.png)

## Excel report
![Excel report](screenshots/excel_report.png)

## Files
- `sql/`: queries, numbered in running order
- `exports/`: monthly trend and top products
- `dashboard/`: Power BI file and Excel report (if within GitHub's upload limit)
