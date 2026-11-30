-- ============================================================
-- PurnaSeduh Database Initialization (PostgreSQL)
-- Combines schema definition and seed data
-- ============================================================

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
    description TEXT,
    opening_hours VARCHAR(100) DEFAULT '08:00 - 22:00',
    available_stock_kg NUMERIC(8, 2) DEFAULT 0.0 CHECK (available_stock_kg >= 0),
    condition VARCHAR(20) DEFAULT 'wet' CHECK (condition IN ('wet', 'dry', 'mixedFilter')),
    price_per_kg NUMERIC(10, 2) DEFAULT 0.0 CHECK (price_per_kg >= 0),
    requires_container BOOLEAN DEFAULT TRUE,
    image_url TEXT,
    rating NUMERIC(2, 1) DEFAULT 4.8,
    is_verified BOOLEAN DEFAULT TRUE,
    -- Use-case tagging: kompos aerob, vermikompos, maggot BSF, media jamur
    suitable_for TEXT[] DEFAULT ARRAY['compost','vermicompost']::TEXT[],
    -- Checklist bebas kontaminan (tisu, sedotan, puntung, susu/sirup)
    is_contamination_free BOOLEAN DEFAULT TRUE,
    -- Titik kumpul komunitas (drop-off untuk kafe kecil < 2 kg/hari)
    is_community_hub BOOLEAN DEFAULT FALSE,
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
    co2_saved_kg NUMERIC(8, 2) NOT NULL,
    compost_produced_kg NUMERIC(8, 2) NOT NULL,
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- SEED DATA (Users, Cafes, Pickups)
-- ============================================================

INSERT INTO users (id, name, email, password_hash, phone, role)
VALUES ('u-admin', 'Admin PurnaSeduh', 'admin@purnaseduh.id', 'x', '081100000000', 'admin')
ON CONFLICT (id) DO NOTHING;

INSERT INTO users (id, name, email, password_hash, phone, role)
VALUES ('u-cafe001', 'Budi Santoso', 'budi@kpsabang.id', 'x', '081234567890', 'cafeOwner')
ON CONFLICT (id) DO NOTHING;

INSERT INTO cafes (id, owner_id, name, owner_name, phone, address, latitude, longitude,
                   description, opening_hours, available_stock_kg, condition, price_per_kg,
                   requires_container, image_url, rating, is_verified)
VALUES
 ('cafe-001', 'u-cafe001', 'Kopi Kenangan Senja Sabang', 'Budi Santoso', '081234567890',
  'Jl. H. Agus Salim No. 24, Menteng, Jakarta Pusat', -6.182412, 106.824982,
  'Cafe estetik dengan produksi ampas kopi espresso 10-15 kg per hari.', '07:00 - 22:00',
  14.5, 'wet', 0.0, TRUE,
  'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=600&q=80',
  4.9, TRUE),
 ('cafe-002', NULL, 'Titik Temu Coffee Kebon Sirih', 'Sarah Amalia', '081398765432',
  'Jl. Kebon Sirih No. 40, Jakarta Pusat', -6.184310, 106.829100,
  'Spesialis pour over & cold brew. Ampas kopi dijemur setengah kering di rooftop.',
  '08:00 - 21:00', 9.0, 'dry', 0.0, TRUE,
  'https://images.unsplash.com/photo-1554118811-1e0d58224f24?auto=format&fit=crop&w=600&q=80',
  4.8, TRUE),
 ('cafe-003', NULL, 'Anomali Coffee Menteng', 'Hendra Gunawan', '081122334455',
  'Jl. Teuku Cik Ditiro No. 52, Menteng, Jakarta Pusat', -6.198900, 106.840200,
  'Roastery & cafe dengan ampas kopi single origin berkualitas tinggi.', '07:30 - 23:00',
  22.0, 'wet', 1000.0, FALSE,
  'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=600&q=80',
  4.7, TRUE)
ON CONFLICT (id) DO NOTHING;

INSERT INTO pickup_requests (id, cafe_id, buyer_id, buyer_name, buyer_phone, quantity_kg,
                             price_per_kg, total_price, pickup_date, notes, status)
VALUES
 ('pickup-001', 'cafe-001', NULL, 'Pak Joko (Komunitas Pupuk Organik)', '081900112233',
  10.0, 0.0, 0.0, NOW() - INTERVAL '2 days', 'Bawa 2 ember cat 20 liter.', 'completed')
ON CONFLICT (id) DO NOTHING;
