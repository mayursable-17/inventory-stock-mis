-- Optional performance indexes on raw tables (run once before rebuilding report)
CREATE INDEX IF NOT EXISTS idx_beg_inv_id ON beg_inv(InventoryId);
CREATE INDEX IF NOT EXISTS idx_end_inv_id ON end_inv(InventoryId);
CREATE INDEX IF NOT EXISTS idx_purchases_id ON purchases(InventoryId);
CREATE INDEX IF NOT EXISTS idx_purchases_vendor ON purchases(VendorNumber);
CREATE INDEX IF NOT EXISTS idx_sales_id ON sales(InventoryId);
