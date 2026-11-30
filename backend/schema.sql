-- ============================================================
-- PurnaSeduh Database Schema (PostgreSQL / Supabase)
-- Marketplace Daur Ulang Ampas Kopi Menjadi Pupuk Organik
-- Jalankan file ini di Supabase -> SQL Editor
-- ============================================================

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    role VARCHAR(30) NOT NULL CHECK (role IN ('fertilizerMaker', 'cafeOwner', 'admin')),
    domicile VARCHAR(150) DEFAULT 'Menteng, Jakarta Pusat',
    associated_cafe_id VARCHAR(64),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Pastikan kolom baru tersedia bila tabel sudah pernah dibuat sebelumnya
ALTER TABLE users ADD COLUMN IF NOT EXISTS domicile VARCHAR(150) DEFAULT 'Menteng, Jakarta Pusat';
ALTER TABLE users ADD COLUMN IF NOT EXISTS associated_cafe_id VARCHAR(64);
ALTER TABLE users ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE users ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- 2. Cafes Table (Mitra Penghasil Ampas Kopi)
CREATE TABLE IF NOT EXISTS cafes (
    id VARCHAR(64) PRIMARY KEY,
    owner_id VARCHAR(64) REFERENCES users(id) ON DELETE SET NULL,
    name VARCHAR(150) NOT NULL,
    owner_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    address TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    description TEXT DEFAULT '',
    opening_hours VARCHAR(100) DEFAULT '09.00–20.00',
    available_stock_kg NUMERIC(8, 2) DEFAULT 0.0 CHECK (available_stock_kg >= 0),
    condition VARCHAR(20) DEFAULT 'wet' CHECK (condition IN ('wet', 'dry', 'mixedFilter')),
    price_per_kg NUMERIC(10, 2) DEFAULT 0.0 CHECK (price_per_kg >= 0),
    requires_container BOOLEAN DEFAULT TRUE,
    image_url TEXT DEFAULT 'assets/images/hero_cafe.jpg',
    rating NUMERIC(2, 1) DEFAULT 4.8,
    is_verified BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE cafes ADD COLUMN IF NOT EXISTS owner_id VARCHAR(64);
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS description TEXT DEFAULT '';
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS opening_hours VARCHAR(100) DEFAULT '09.00–20.00';
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS available_stock_kg NUMERIC(8, 2) DEFAULT 0.0;
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS condition VARCHAR(20) DEFAULT 'wet';
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS price_per_kg NUMERIC(10, 2) DEFAULT 0.0;
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS requires_container BOOLEAN DEFAULT TRUE;
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS image_url TEXT DEFAULT 'assets/images/hero_cafe.jpg';
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS rating NUMERIC(2, 1) DEFAULT 4.8;
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT TRUE;
ALTER TABLE cafes ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

CREATE INDEX IF NOT EXISTS idx_cafes_lat_lng ON cafes(latitude, longitude);

-- 3. Pickup Requests / Orders Table
CREATE TABLE IF NOT EXISTS pickup_requests (
    id VARCHAR(64) PRIMARY KEY,
    cafe_id VARCHAR(64) NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    cafe_name VARCHAR(150) NOT NULL DEFAULT '',
    cafe_address TEXT NOT NULL DEFAULT '',
    cafe_phone VARCHAR(30) NOT NULL DEFAULT '',
    buyer_id VARCHAR(64),
    buyer_email VARCHAR(150),
    buyer_name VARCHAR(100) NOT NULL,
    buyer_phone VARCHAR(30) NOT NULL,
    quantity_kg NUMERIC(8, 2) NOT NULL CHECK (quantity_kg > 0),
    actual_quantity_kg NUMERIC(8, 2),
    price_per_kg NUMERIC(10, 2) DEFAULT 0.0,
    total_price NUMERIC(12, 2) DEFAULT 0.0,
    time_slot VARCHAR(50) DEFAULT '13.00–15.00',
    condition VARCHAR(20) DEFAULT 'wet' CHECK (condition IN ('wet', 'dry', 'mixedFilter')),
    pickup_date TIMESTAMPTZ NOT NULL,
    notes TEXT DEFAULT '',
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'completed', 'cancelled')),
    subscription_id VARCHAR(64),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS cafe_name VARCHAR(150) NOT NULL DEFAULT '';
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS cafe_address TEXT NOT NULL DEFAULT '';
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS cafe_phone VARCHAR(30) NOT NULL DEFAULT '';
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS buyer_id VARCHAR(64);
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS buyer_email VARCHAR(150);
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS actual_quantity_kg NUMERIC(8, 2);
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS price_per_kg NUMERIC(10, 2) DEFAULT 0.0;
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS time_slot VARCHAR(50) DEFAULT '13.00–15.00';
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS condition VARCHAR(20) DEFAULT 'wet';
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS subscription_id VARCHAR(64);
ALTER TABLE pickup_requests ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

CREATE INDEX IF NOT EXISTS idx_pickups_cafe_id ON pickup_requests(cafe_id);
CREATE INDEX IF NOT EXISTS idx_pickups_buyer_id ON pickup_requests(buyer_id);
CREATE INDEX IF NOT EXISTS idx_pickups_status ON pickup_requests(status);

-- 4. User Favorites Table (Bookmark Cafe per Akun)
CREATE TABLE IF NOT EXISTS user_favorites (
    user_id VARCHAR(64) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    cafe_id VARCHAR(64) NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (user_id, cafe_id)
);

-- 5. Eco Impact Statistics (Optional Audit Log)
CREATE TABLE IF NOT EXISTS eco_impact_logs (
    id VARCHAR(64) PRIMARY KEY,
    pickup_id VARCHAR(64) REFERENCES pickup_requests(id) ON DELETE CASCADE,
    coffee_ground_kg NUMERIC(8, 2) NOT NULL,
    co2_saved_kg NUMERIC(8, 2) NOT NULL,
    compost_produced_kg NUMERIC(8, 2) NOT NULL,
    logged_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- Seed Data Awal Figma (Aman dijalankan berulang kali)
-- Password akun demo: password123
-- ============================================================

INSERT INTO users (id, name, email, password_hash, phone, role, domicile, associated_cafe_id)
VALUES
    (
        'user-pemupuk-001',
        'Ayu Lestari',
        'ayu@contoh.id',
        'sha256:ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f',
        '0812 3456 7890',
        'fertilizerMaker',
        'Menteng, Jakarta Pusat',
        NULL
    ),
    (
        'user-cafe-001',
        'Raka Pratama',
        'halo@kopituku.id',
        'sha256:ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f',
        '0813 9876 5432',
        'cafeOwner',
        'Menteng, Jakarta Pusat',
        'cafe-001'
    )
ON CONFLICT (id) DO NOTHING;

INSERT INTO cafes (
    id, owner_id, name, owner_name, phone, address, latitude, longitude,
    description, opening_hours, available_stock_kg, condition, price_per_kg,
    requires_container, image_url, rating, updated_at
)
VALUES
    (
        'cafe-001',
        'user-cafe-001',
        'Kopi Tuku · Menteng',
        'Raka Pratama',
        '0813 9876 5432',
        'Jl. Teuku Cik Ditiro No. 7, Menteng',
        -6.1992,
        106.8319,
        'Ampas kopi segar dari seduhan hari ini. Cocok untuk bahan kompos dan pupuk organikmu.',
        '09.00–20.00',
        8.0,
        'wet',
        3000.0,
        TRUE,
        'assets/images/hero_cafe.jpg',
        4.9,
        '2026-11-30T07:30:00Z'
    ),
    (
        'cafe-002',
        NULL,
        'Titik Temu Coffee · Cikini',
        'Sarah Amalia',
        '0813 9876 1122',
        'Jl. Cikini Raya No. 40, Menteng',
        -6.1930,
        106.8275,
        'Spesialis pour over & cold brew. Ampas kopi dijemur setengah kering sehingga siap untuk kompos.',
        '08.00–21.00',
        5.0,
        'dry',
        2500.0,
        TRUE,
        'assets/images/hero_cafe.jpg',
        4.8,
        '2026-11-30T08:15:00Z'
    ),
    (
        'cafe-003',
        NULL,
        'Anomali Coffee · Sabang',
        'Hendra Gunawan',
        '0811 2233 4455',
        'Jl. H. Agus Salim No. 52, Menteng',
        -6.1855,
        106.8460,
        'Roastery & Cafe dengan ampas kopi single origin berkualitas tinggi. Bebas kontaminasi gula atau susu.',
        '07.30–22.00',
        12.0,
        'wet',
        0.0,
        TRUE,
        'assets/images/hero_cafe.jpg',
        4.8,
        '2026-11-30T09:00:00Z'
    ),
    (
        'cafe-004',
        NULL,
        'Giyanti Coffee · Surabaya',
        'Dewi Lestari',
        '0815 6677 8899',
        'Jl. Surabaya No. 20, Menteng',
        -6.1650,
        106.8150,
        'Pusat roasting artisanal dengan stok ampas kopi dan kulit ari kopi yang bagus untuk aerasi tanah.',
        '09.00–18.00',
        18.0,
        'mixedFilter',
        0.0,
        TRUE,
        'assets/images/hero_cafe.jpg',
        4.9,
        '2026-11-30T09:30:00Z'
    ),
    (
        'cafe-005',
        NULL,
        'Tanamera Coffee · Thamrin',
        'Albert Wijaya',
        '0812 9988 7766',
        'Jl. M.H. Thamrin Kav. 10, Jakarta Pusat',
        -6.2450,
        106.7980,
        'Ampas kopi Arabika murni dari blend signature kami. Siap diambil sore hari.',
        '10.00–22.00',
        10.0,
        'dry',
        2000.0,
        TRUE,
        'assets/images/hero_cafe.jpg',
        4.7,
        '2026-11-30T10:00:00Z'
    )
ON CONFLICT (id) DO NOTHING;

INSERT INTO pickup_requests (
    id, cafe_id, cafe_name, cafe_address, cafe_phone,
    buyer_id, buyer_email, buyer_name, buyer_phone,
    quantity_kg, price_per_kg, total_price, time_slot, condition,
    pickup_date, notes, status, created_at
)
VALUES
    (
        '#PS-0031',
        'cafe-001',
        'Kopi Tuku · Menteng',
        'Jl. Teuku Cik Ditiro No. 7, Menteng',
        '0813 9876 5432',
        'user-pemupuk-001',
        'ayu@contoh.id',
        'Ayu Lestari',
        '0812 3456 7890',
        3.0,
        3000.0,
        9000.0,
        '13.00–15.00',
        'wet',
        '2026-11-30T13:00:00Z',
        'Bawa wadah sendiri.',
        'pending',
        '2026-11-30T08:00:00Z'
    ),
    (
        '#PS-0028',
        'cafe-001',
        'Kopi Tuku · Menteng',
        'Jl. Teuku Cik Ditiro No. 7, Menteng',
        '0813 9876 5432',
        'user-pemupuk-001',
        'ayu@contoh.id',
        'Budi Santoso',
        '0819 0011 2233',
        4.5,
        3000.0,
        13500.0,
        '09.00–11.00',
        'wet',
        '2026-11-26T10:00:00Z',
        'Sudah selesai dijemput untuk kompos kebun.',
        'completed',
        '2026-11-25T16:00:00Z'
    )
ON CONFLICT (id) DO NOTHING;
