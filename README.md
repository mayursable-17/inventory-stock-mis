# Inventory & Stock MIS Report (2016)

An end-to-end inventory analysis pipeline built with **SQLite**, **Excel**, **Power BI**, and an **interactive HTML dashboard preview** — reconciling 12.8 million sales records across 80 stores to identify stockouts, reorder priorities, slow-moving capital, ABC value concentration, and vendor lead-time performance.

## Data
PwC Inventory Analysis Case Study (Bibitor, LLC, a fictional retail chain): beginning inventory, ending inventory, purchases, and sales files.
https://www.pwc.com/us/en/careers/university-relations/data-and-analytics-case-studies-files.html

Raw data (`data/`), `inventory.db`, and full `exports/report.csv` are excluded from git via `.gitignore`.

## Tools
SQLite, SQL (CTEs, window functions, indexes), Power BI (PBIR custom theme, interactive slicers, page navigator, DAX measures), Excel (PivotTable, slicer, conditional formatting), HTML/SVG/JS (offline interactive preview)

## Method
1. Imported beginning inventory, ending inventory, purchases, and sales CSVs into SQLite.
2. Reconciled stock per `InventoryId`: `opening + bought - sold` vs `closing` (`0` variance across all 276,389 SKUs).
3. Enriched every SKU with **category** (Spirits / Wine), **vendor**, **retail price & closing value**, **sales dollars**, **ABC class** (Pareto 80/15/5 by sales $), **days of stock**, **stock turns**, and **recommended reorder quantity**.
4. Fixed the `NULL` lead-time edge case: items with no 2016 purchase history use the global PO-line average lead time (**7.62 days**) instead of falling through to `OK`, and zero-activity items are separated as `Inactive`.
5. Kept the original Excel PivotTable report untouched and upgraded the **Power BI dashboard** (`.pbix` PBIR theme, interactive slicers, page navigator, semantic colors, store cross-filtering, y-axis baseline 0, and companion upgrade kit) plus an **interactive browser preview**.

## Key Findings (2016)
- **12.8M sales records** and **276,389 store-item SKUs** across **80 stores** reconciled with **zero variance** (`4,219,275 + 33,584,377 - 32,917,876 = 4,885,776`).
- **\$452.06M** total retail sales (\$290.17M Spirits, \$161.90M Wine) vs **\$321.90M** purchases; **\$79.70M** closing retail inventory value.
- **66,264 items (24.0%)** at or below their reorder point (**210,784 units** recommended to reorder), representing **\$82.57M** in annual sales exposure — fixing the `NULL` lead-time bug rescued **17,944 completely stocked-out SKUs** previously mislabeled `OK`.
- **103,809 items (37.6%)** slow moving (**\$42.38M** closing value) and **5,788 items (2.1%)** with no sales (**\$3.46M**) — together holding **51.0% of closing units** and **57.5% (\$45.84M) of closing retail value**.
- **3,049 items (1.1%)** had zero opening, purchase, sales, and closing activity (`Inactive`).
- **ABC concentration**: Class **A** (26.5% of SKUs) drives **80.0% (\$361.65M)** of sales, including **12,114 Class A items** currently flagged for reorder.
- **Vendor lead times**: **126 vendors** average **7.62 days** (range 3–14 days).

## Status Rules (applied in this order)
| Status | Rule |
|---|---|
| Inactive | Zero sales and zero closing stock (zero 2016 activity) |
| No sales | Zero sales, but closing stock > 0 |
| Reorder | Closing stock ≤ daily sales × (lead time + 7 safety days) *(uses item avg lead time, falling back to global 7.62-day avg)* |
| Slow moving | More than 90 days of stock (`closing > daily sales × 90`) |
| OK | All other active items |

## Limitations
- Daily sales is a full-year average (366 days in leap year 2016), so seasonal peaks (July & December) are not factored into reorder points.
- The 7-day safety stock, 90-day slow-moving threshold, and 80/15/5 ABC cutoffs are configurable business assumptions.
- Ending value is measured at **retail `Price`** (100% coverage in `end_inv`); actual unit purchase cost is available for items bought in 2016 (`est_closing_cost`).

## Dashboards & Reports
- **Power BI Dashboard (upgraded)**: [`dashboard/inventory_dashboard.pbix`](dashboard/inventory_dashboard.pbix) — redesigned 3-page PBIR dashboard with a custom Executive Slate/Navy/Teal theme (`InventoryExecutiveTheme.json`), dark header banner, native **Page Navigator** buttons, interactive **Status** & **Store** slicers on all actionable pages, semantic status colors (`OK` emerald, `Slow moving` amber, `Reorder` coral, `No sales` indigo), **Closing Stock by Store** cross-filter bar chart, **y-axis anchored at 0** on the monthly trend chart, companion **Top 10 Products** table, and Action List sorted by **Units Sold** descending. Opens directly on *Overview*.
- **Interactive HTML Dashboard**: **Live Preview:** https://mayursable-17.github.io/inventory-stock-mis/dashboard/interactive_dashboard.html *(enable GitHub Pages on `main` → `/ (root)` in repo settings if not yet enabled)* | **File:** [`dashboard/interactive_dashboard.html`](https://github.com/mayursable-17/inventory-stock-mis/blob/main/dashboard/interactive_dashboard.html) — 5 interactive pages (*Overview*, *Store Scorecard*, *Action List*, *Sales & Purchases*, *Vendor Lead Times*) with live cross-filtering, **Retail \$ ↔ Units** toggle, search/sort/pagination, SKU detail drawer, and CSV export (works 100% offline).
- **Excel Report**: [`dashboard/inventory_mis_report.xlsx`](dashboard/inventory_mis_report.xlsx) — original PivotTable report with `status` slicer and conditional formatting (kept unchanged as requested).
- **Power BI Upgrade Kit (optional enriched model)**: [`dashboard/powerbi_assets/`](dashboard/powerbi_assets/) — drop-in theme ([`inventory_theme.json`](dashboard/powerbi_assets/inventory_theme.json)), DAX measures library ([`measures.dax`](dashboard/powerbi_assets/measures.dax)), and 5-page guide ([`POWERBI_UPGRADE_GUIDE.md`](dashboard/powerbi_assets/POWERBI_UPGRADE_GUIDE.md)) for loading the enriched `exports/*.csv` files.

### Power BI Dashboard Screenshots
*Note: The screenshots below show the upgraded `.pbix` layout on the existing Power BI data model (pre-refresh: 48K reorder, 119K OK). Refreshing the model from the updated `exports/*.csv` files applies the `NULL` lead-time fix (66,264 reorder, 97,479 OK, 3,049 inactive).*
![Overview](screenshots/overview.png)
![Action List](screenshots/action_list.png)
![Sales and Purchases](screenshots/sales_purchases.png)

### Excel Report Screenshot
![Excel report](screenshots/excel_report.png)

## Files
- `sql/`: numbered SQLite scripts (`00_indexes.sql` through `09_category_abc.sql`)
- `exports/`: aggregated CSVs (`status_summary.csv`, `monthly_trend.csv`, `top_products.csv`, `store_summary.csv`, `vendor_summary.csv`, `category_abc.csv`) plus gitignored full `report.csv` (276,389 × 29)
- `dashboard/`: upgraded Power BI `.pbix`, interactive HTML preview, `powerbi_assets/` kit, and original Excel report
