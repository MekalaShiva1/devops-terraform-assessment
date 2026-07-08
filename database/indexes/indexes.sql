-- Fast path for the assessment query filter on city and recent created_at values.
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_city_created_at
    ON hotel_bookings (city, created_at);

-- Supports the grouping and aggregation by org_id and status.
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_org_status_amount
    ON hotel_bookings (org_id, status, amount);

-- A composite index that can help the planner use both the time filter and the grouping columns together.
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_city_created_at_org_status
    ON hotel_bookings (city, created_at, org_id, status);
