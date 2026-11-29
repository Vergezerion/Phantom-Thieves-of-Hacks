-- ============================================================
-- PurnaSeduh Database Schema (PostgreSQL + PostGIS / SQLite)
-- Marketplace Daur Ulang Ampas Kopi Menjadi Pupuk Organik
-- ============================================================

-- Optional: Enable PostGIS extension for high performance spatial indexing
-- CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('fertilizerMaker', 'cafeOwner', 'admin')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. Cafes Table (Mitra Penghasil Ampas Kopi)
CREATE TABLE IF NOT EXISTS cafes (
    id VARCHAR(36) PRIMARY KEY,
    owner_id VARCHAR(36) REFERENCES users(id) ON DELETE SET NULL,
    name VARCHAR(150) NOT NULL,
    owner_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    -- If using PostGIS:
    -- location GEOMETRY(Point, 4326) GENERATED ALWAYS AS (ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)) STORED,
    description TEXT,
    opening_hours VARCHAR(100) DEFAULT '08:00 - 22:00',
    available_stock_kg NUMERIC(8, 2) DEFAULT 0.0 CHECK (available_stock_kg >= 0),
    condition VARCHAR(20) DEFAULT 'wet' CHECK (condition IN ('wet', 'dry', 'mixedFilter')),
    price_per_kg NUMERIC(10, 2) DEFAULT 0.0 CHECK (price_per_kg >= 0),
    requires_container BOOLEAN DEFAULT TRUE,
    image_url TEXT,
    rating NUMERIC(2, 1) DEFAULT 4.8,
    is_verified BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Spatial index on latitude & longitude (for faster radius queries)
CREATE INDEX IF NOT EXISTS idx_cafes_lat_lng ON cafes(latitude, longitude);

-- 3. Pickup Requests / Orders Table
CREATE TABLE IF NOT EXISTS pickup_requests (
    id VARCHAR(36) PRIMARY KEY,
    cafe_id VARCHAR(36) NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    buyer_id VARCHAR(36) REFERENCES users(id) ON DELETE SET NULL,
    buyer_name VARCHAR(100) NOT NULL,
    buyer_phone VARCHAR(20) NOT NULL,
    quantity_kg NUMERIC(8, 2) NOT NULL CHECK (quantity_kg > 0),
    price_per_kg NUMERIC(10, 2) DEFAULT 0.0,
    total_price NUMERIC(12, 2) DEFAULT 0.0,
    pickup_date TIMESTAMP WITH TIME ZONE NOT NULL,
    notes TEXT,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'completed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_pickups_cafe_id ON pickup_requests(cafe_id);
CREATE INDEX IF NOT EXISTS idx_pickups_status ON pickup_requests(status);

-- 4. Eco Impact Statistics (Aggregated Audit Log)
CREATE TABLE IF NOT EXISTS eco_impact_logs (
    id VARCHAR(36) PRIMARY KEY,
    pickup_id VARCHAR(36) REFERENCES pickup_requests(id) ON DELETE CASCADE,
    coffee_ground_kg NUMERIC(8, 2) NOT NULL,
    co2_saved_kg NUMERIC(8, 2) NOT NULL, -- coffee_ground_kg * 0.40
    compost_produced_kg NUMERIC(8, 2) NOT NULL, -- coffee_ground_kg * 0.60
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- Example PostGIS Radius Query (Find cafes within 5 km of user):
-- ============================================================
-- SELECT id, name, address, available_stock_kg,
--        ST_Distance(location::geography, ST_SetSRID(ST_MakePoint(:user_lng, :user_lat), 4326)::geography) / 1000 AS distance_km
-- FROM cafes
-- WHERE ST_DWithin(location::geography, ST_SetSRID(ST_MakePoint(:user_lng, :user_lat), 4326)::geography, 5000)
-- ORDER BY distance_km ASC;
