require('dotenv').config();

const crypto = require('crypto');
const express = require('express');
const cors = require('cors');
const { createClient } = require('@supabase/supabase-js');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// --- Supabase Client Initialization ---
const supabaseUrl = (process.env.SUPABASE_URL || '').trim();
const supabaseKey = (process.env.SUPABASE_KEY || '').trim();

const supabase =
  supabaseUrl && supabaseKey
    ? createClient(supabaseUrl, supabaseKey, {
        auth: {
          persistSession: false,
          autoRefreshToken: false,
        },
      })
    : null;

let dbReady = false;
let dbErrorMessage = supabase ? null : 'SUPABASE_URL atau SUPABASE_KEY belum diatur di backend/.env';
const schemaCapabilities = {
  usersExtended: false,
  pickupsExtended: false,
  favoritesTable: false,
};

// --- Password & Token Helpers ---
function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(password, salt, 64).toString('hex');
  return `scrypt:${salt}:${derived}`;
}

function verifyPassword(password, storedHash) {
  if (!storedHash) return false;
  if (storedHash.startsWith('scrypt:')) {
    const [, salt, original] = storedHash.split(':');
    if (!salt || !original) return false;
    const derived = crypto.scryptSync(password, salt, 64).toString('hex');
    return crypto.timingSafeEqual(Buffer.from(derived, 'hex'), Buffer.from(original, 'hex'));
  }
  if (storedHash.startsWith('sha256:')) {
    const expected = storedHash.slice('sha256:'.length);
    const actual = crypto.createHash('sha256').update(password).digest('hex');
    return actual === expected;
  }
  return password === storedHash;
}

function createToken(user) {
  const payload = Buffer.from(
    JSON.stringify({
      id: user.id,
      email: user.email,
      role: user.role,
      iat: Date.now(),
    })
  ).toString('base64url');
  return `ps-jwt-${payload}`;
}

function parseUserIdFromAuthHeader(req) {
  const auth = req.headers.authorization || '';
  if (!auth.startsWith('Bearer ')) return null;
  const token = auth.slice('Bearer '.length).trim();
  if (token.startsWith('ps-jwt-')) {
    try {
      const payload = JSON.parse(
        Buffer.from(token.slice('ps-jwt-'.length), 'base64url').toString('utf8')
      );
      return payload.id || null;
    } catch (_) {
      return null;
    }
  }
  if (token.startsWith('local-jwt-')) {
    return token.slice('local-jwt-'.length);
  }
  return null;
}

// --- Haversine Distance Utility ---
function calculateDistanceKm(lat1, lon1, lat2, lon2) {
  const R = 6371.0;
  const dLat = ((lat2 - lat1) * Math.PI) / 180.0;
  const dLon = ((lon2 - lon1) * Math.PI) / 180.0;
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos((lat1 * Math.PI) / 180.0) *
      Math.cos((lat2 * Math.PI) / 180.0) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

// --- DB Row <-> Flutter JSON Mappers ---
const fallbackPreferences = {};

function mapUserRow(row) {
  const prefs = fallbackPreferences[row.id] || {};
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    phone: row.phone,
    role: row.role,
    domicile: row.domicile || 'Menteng, Jakarta Pusat',
    associatedCafeId: row.associated_cafe_id || null,
    notifPickup:
      row.notif_pickup != null
        ? Boolean(row.notif_pickup)
        : prefs.notifPickup ?? true,
    dailyStockReminder:
      row.daily_stock_reminder != null
        ? Boolean(row.daily_stock_reminder)
        : prefs.dailyStockReminder ?? true,
  };
}

function mapCafeRow(row) {
  return {
    id: row.id,
    name: row.name,
    ownerName: row.owner_name,
    phone: row.phone,
    address: row.address,
    latitude: Number(row.latitude),
    longitude: Number(row.longitude),
    description: row.description || '',
    openingHours: row.opening_hours || '09.00–20.00',
    availableStockKg: Number(row.available_stock_kg || 0),
    condition: row.condition || 'wet',
    pricePerKg: Number(row.price_per_kg || 0),
    requiresContainer: row.requires_container !== false,
    imageUrl: row.image_url || 'assets/images/hero_cafe.jpg',
    rating: Number(row.rating || 4.8),
    updatedAt: row.updated_at || new Date().toISOString(),
  };
}

function mapPickupRow(row, cafeById = {}) {
  const relatedCafe = cafeById[row.cafe_id] || null;
  return {
    id: row.id,
    cafeId: row.cafe_id,
    cafeName: row.cafe_name || relatedCafe?.name || '',
    cafeAddress: row.cafe_address || relatedCafe?.address || '',
    cafePhone: row.cafe_phone || relatedCafe?.phone || '',
    buyerId: row.buyer_id || null,
    buyerEmail: row.buyer_email || null,
    buyerName: row.buyer_name,
    buyerPhone: row.buyer_phone,
    quantityKg: Number(row.quantity_kg || 0),
    actualQuantityKg:
      row.actual_quantity_kg != null ? Number(row.actual_quantity_kg) : null,
    pricePerKg: Number(row.price_per_kg || relatedCafe?.price_per_kg || 0),
    totalPrice: Number(row.total_price || 0),
    timeSlot: row.time_slot || '13.00–15.00',
    condition: row.condition || relatedCafe?.condition || 'wet',
    pickupDate: row.pickup_date,
    notes: row.notes || '',
    status: row.status || 'pending',
    subscriptionId: row.subscription_id || null,
    createdAt: row.created_at || new Date().toISOString(),
  };
}

// --- In-Memory Fallback Store (dipakai hanya jika tabel Supabase belum dibuat) ---
const fallbackUsers = [
  {
    id: 'user-pemupuk-001',
    name: 'Ayu Lestari',
    email: 'ayu@contoh.id',
    password_hash: hashPassword('password123'),
    phone: '0812 3456 7890',
    role: 'fertilizerMaker',
    domicile: 'Menteng, Jakarta Pusat',
    associated_cafe_id: null,
  },
  {
    id: 'user-cafe-001',
    name: 'Raka Pratama',
    email: 'halo@kopituku.id',
    password_hash: hashPassword('password123'),
    phone: '0813 9876 5432',
    role: 'cafeOwner',
    domicile: 'Menteng, Jakarta Pusat',
    associated_cafe_id: 'cafe-001',
  },
];

const fallbackCafes = [
  {
    id: 'cafe-001',
    owner_id: 'user-cafe-001',
    name: 'Kopi Tuku · Menteng',
    owner_name: 'Raka Pratama',
    phone: '0813 9876 5432',
    address: 'Jl. Teuku Cik Ditiro No. 7, Menteng',
    latitude: -6.1992,
    longitude: 106.8319,
    description:
      'Ampas kopi segar dari seduhan hari ini. Cocok untuk bahan kompos dan pupuk organikmu.',
    opening_hours: '09.00–20.00',
    available_stock_kg: 8.0,
    condition: 'wet',
    price_per_kg: 3000.0,
    requires_container: true,
    image_url: 'assets/images/hero_cafe.jpg',
    rating: 4.9,
    updated_at: '2026-11-30T07:30:00.000Z',
  },
  {
    id: 'cafe-002',
    owner_id: null,
    name: 'Titik Temu Coffee · Cikini',
    owner_name: 'Sarah Amalia',
    phone: '0813 9876 1122',
    address: 'Jl. Cikini Raya No. 40, Menteng',
    latitude: -6.193,
    longitude: 106.8275,
    description:
      'Spesialis pour over & cold brew. Ampas kopi dijemur setengah kering sehingga siap untuk kompos.',
    opening_hours: '08.00–21.00',
    available_stock_kg: 5.0,
    condition: 'dry',
    price_per_kg: 2500.0,
    requires_container: true,
    image_url: 'assets/images/hero_cafe.jpg',
    rating: 4.8,
    updated_at: '2026-11-30T08:15:00.000Z',
  },
  {
    id: 'cafe-003',
    owner_id: null,
    name: 'Anomali Coffee · Sabang',
    owner_name: 'Hendra Gunawan',
    phone: '0811 2233 4455',
    address: 'Jl. H. Agus Salim No. 52, Menteng',
    latitude: -6.1855,
    longitude: 106.846,
    description:
      'Roastery & Cafe dengan ampas kopi single origin berkualitas tinggi. Bebas kontaminasi gula atau susu.',
    opening_hours: '07.30–22.00',
    available_stock_kg: 12.0,
    condition: 'wet',
    price_per_kg: 0.0,
    requires_container: true,
    image_url: 'assets/images/hero_cafe.jpg',
    rating: 4.8,
    updated_at: '2026-11-30T09:00:00.000Z',
  },
  {
    id: 'cafe-004',
    owner_id: null,
    name: 'Giyanti Coffee · Surabaya',
    owner_name: 'Dewi Lestari',
    phone: '0815 6677 8899',
    address: 'Jl. Surabaya No. 20, Menteng',
    latitude: -6.165,
    longitude: 106.815,
    description:
      'Pusat roasting artisanal dengan stok ampas kopi dan kulit ari kopi yang bagus untuk aerasi tanah.',
    opening_hours: '09.00–18.00',
    available_stock_kg: 18.0,
    condition: 'mixedFilter',
    price_per_kg: 0.0,
    requires_container: true,
    image_url: 'assets/images/hero_cafe.jpg',
    rating: 4.9,
    updated_at: '2026-11-30T09:30:00.000Z',
  },
  {
    id: 'cafe-005',
    owner_id: null,
    name: 'Tanamera Coffee · Thamrin',
    owner_name: 'Albert Wijaya',
    phone: '0812 9988 7766',
    address: 'Jl. M.H. Thamrin Kav. 10, Jakarta Pusat',
    latitude: -6.245,
    longitude: 106.798,
    description:
      'Ampas kopi Arabika murni dari blend signature kami. Siap diambil sore hari.',
    opening_hours: '10.00–22.00',
    available_stock_kg: 10.0,
    condition: 'dry',
    price_per_kg: 2000.0,
    requires_container: true,
    image_url: 'assets/images/hero_cafe.jpg',
    rating: 4.7,
    updated_at: '2026-11-30T10:00:00.000Z',
  },
];

const fallbackPickups = [
  {
    id: '#PS-0031',
    cafe_id: 'cafe-001',
    cafe_name: 'Kopi Tuku · Menteng',
    cafe_address: 'Jl. Teuku Cik Ditiro No. 7, Menteng',
    cafe_phone: '0813 9876 5432',
    buyer_id: 'user-pemupuk-001',
    buyer_email: 'ayu@contoh.id',
    buyer_name: 'Ayu Lestari',
    buyer_phone: '0812 3456 7890',
    quantity_kg: 3.0,
    price_per_kg: 3000.0,
    total_price: 9000.0,
    time_slot: '13.00–15.00',
    condition: 'wet',
    pickup_date: '2026-11-30T13:00:00.000Z',
    notes: 'Bawa wadah sendiri.',
    status: 'pending',
    created_at: '2026-11-30T08:00:00.000Z',
  },
  {
    id: '#PS-0028',
    cafe_id: 'cafe-001',
    cafe_name: 'Kopi Tuku · Menteng',
    cafe_address: 'Jl. Teuku Cik Ditiro No. 7, Menteng',
    cafe_phone: '0813 9876 5432',
    buyer_id: 'user-pemupuk-001',
    buyer_email: 'ayu@contoh.id',
    buyer_name: 'Budi Santoso',
    buyer_phone: '0819 0011 2233',
    quantity_kg: 4.5,
    price_per_kg: 3000.0,
    total_price: 13500.0,
    time_slot: '09.00–11.00',
    condition: 'wet',
    pickup_date: '2026-11-26T10:00:00.000Z',
    notes: 'Sudah selesai dijemput untuk kompos kebun.',
    status: 'completed',
    created_at: '2026-11-25T16:00:00.000Z',
  },
];

const fallbackFavorites = {};

async function checkAndSeedDatabase() {
  if (!supabase) return false;
  try {
    const { data: existingUsers, error: usersErr } = await supabase
      .from('users')
      .select('id')
      .limit(1);

    if (usersErr) {
      dbReady = false;
      dbErrorMessage = usersErr.message;
      console.warn(`⚠️  Supabase tabel belum siap: ${usersErr.message}`);
      console.warn('   Jalankan isi file backend/schema.sql di SQL Editor Supabase Anda.');
      return false;
    }

    // Deteksi kolom extended (apabila user baru menjalankan schema dasar)
    const { error: usersExtErr } = await supabase
      .from('users')
      .select('domicile, associated_cafe_id')
      .limit(1);
    schemaCapabilities.usersExtended = !usersExtErr;

    const { error: pickupsExtErr } = await supabase
      .from('pickup_requests')
      .select('cafe_name, buyer_email, time_slot, condition')
      .limit(1);
    schemaCapabilities.pickupsExtended = !pickupsExtErr;

    const { error: favErr } = await supabase
      .from('user_favorites')
      .select('user_id')
      .limit(1);
    schemaCapabilities.favoritesTable = !favErr;

    // Seed akun demo jika belum ada
    const demoUsers = fallbackUsers.map((u) =>
      schemaCapabilities.usersExtended
        ? u
        : {
            id: u.id,
            name: u.name,
            email: u.email,
            password_hash: u.password_hash,
            phone: u.phone,
            role: u.role,
          }
    );
    await supabase.from('users').upsert(demoUsers, { onConflict: 'id' });

    const { data: existingCafes, error: cafesErr } = await supabase
      .from('cafes')
      .select('id')
      .limit(1);

    if (!cafesErr && (!existingCafes || existingCafes.length === 0)) {
      await supabase.from('cafes').upsert(fallbackCafes, { onConflict: 'id' });
    }

    const { data: existingPickups, error: pickupsErr } = await supabase
      .from('pickup_requests')
      .select('id')
      .limit(1);

    if (!pickupsErr && (!existingPickups || existingPickups.length === 0)) {
      const seedPickups = fallbackPickups.map((p) =>
        schemaCapabilities.pickupsExtended
          ? p
          : {
              id: p.id,
              cafe_id: p.cafe_id,
              buyer_id: p.buyer_id,
              buyer_name: p.buyer_name,
              buyer_phone: p.buyer_phone,
              quantity_kg: p.quantity_kg,
              price_per_kg: p.price_per_kg,
              total_price: p.total_price,
              pickup_date: p.pickup_date,
              notes: p.notes,
              status: p.status,
              created_at: p.created_at,
            }
      );
      await supabase
        .from('pickup_requests')
        .upsert(seedPickups, { onConflict: 'id' });
    }

    dbReady = true;
    dbErrorMessage = null;
    console.log('✅ Terhubung ke Supabase PostgreSQL dan data siap digunakan.');
    return true;
  } catch (err) {
    dbReady = false;
    dbErrorMessage = err.message;
    console.warn(`⚠️  Gagal memeriksa koneksi Supabase: ${err.message}`);
    return false;
  }
}

function filterAndSortCafes(rows, query) {
  const { lat, lng, radius, search, condition, onlyStock } = query;
  let results = rows.map(mapCafeRow);

  if (lat && lng) {
    const userLat = parseFloat(lat);
    const userLng = parseFloat(lng);
    const maxRadiusKm = radius ? parseFloat(radius) : 0;

    results = results.map((cafe) => {
      const distanceKm = calculateDistanceKm(
        userLat,
        userLng,
        cafe.latitude,
        cafe.longitude
      );
      return { ...cafe, distanceKm: parseFloat(distanceKm.toFixed(2)) };
    });

    if (maxRadiusKm > 0) {
      results = results.filter((c) => c.distanceKm <= maxRadiusKm);
    }

    results.sort((a, b) => a.distanceKm - b.distanceKm);
  }

  if (search) {
    const q = String(search).toLowerCase();
    results = results.filter(
      (c) =>
        c.name.toLowerCase().includes(q) ||
        c.address.toLowerCase().includes(q) ||
        c.description.toLowerCase().includes(q)
    );
  }

  if (condition) {
    results = results.filter((c) => c.condition === condition);
  }

  if (onlyStock === 'true') {
    results = results.filter((c) => c.availableStockKg > 0);
  }

  return results;
}

// ============================================================================
// ROUTES
// ============================================================================

app.get('/api/health', async (req, res) => {
  if (supabase && !dbReady) {
    await checkAndSeedDatabase();
  }
  res.json({
    status: 'ok',
    app: 'PurnaSeduh Backend API',
    version: '1.1.0',
    database: dbReady ? 'supabase_connected' : 'in_memory_fallback',
    supabaseConfigured: Boolean(supabase),
    schemaCapabilities,
    databaseError: dbErrorMessage,
    time: new Date().toISOString(),
  });
});

// --- AUTH ROUTES ---

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password, role } = req.body;
    const normalizedEmail = String(email || '').trim().toLowerCase();
    if (!normalizedEmail || !password) {
      return res.status(400).json({ message: 'Email dan kata sandi wajib diisi.' });
    }

    let userRow = null;
    if (dbReady && supabase) {
      const { data, error } = await supabase
        .from('users')
        .select('*')
        .eq('email', normalizedEmail)
        .maybeSingle();
      if (error) throw error;
      userRow = data;
    } else {
      userRow = fallbackUsers.find((u) => u.email.toLowerCase() === normalizedEmail) || null;
    }

    if (!userRow) {
      return res.status(404).json({
        message: 'Akun belum terdaftar. Silakan daftar sekarang atau coba akun demo.',
      });
    }

    if (role && userRow.role !== role) {
      const registeredAs = userRow.role === 'cafeOwner' ? 'Coffee shop' : 'Pemupuk';
      return res.status(403).json({
        message: `Email ini terdaftar sebagai akun ${registeredAs}. Silakan ganti peran.`,
      });
    }

    if (!verifyPassword(String(password), userRow.password_hash)) {
      return res.status(401).json({ message: 'Kata sandi yang Anda masukkan salah.' });
    }

    const user = mapUserRow(userRow);
    if (user.role === 'cafeOwner' && !user.associatedCafeId && dbReady && supabase) {
      const { data: ownedCafe } = await supabase
        .from('cafes')
        .select('id')
        .eq('owner_id', user.id)
        .limit(1)
        .maybeSingle();
      if (ownedCafe) {
        user.associatedCafeId = ownedCafe.id;
      } else {
        const { data: anyCafe } = await supabase
          .from('cafes')
          .select('id')
          .limit(1)
          .maybeSingle();
        if (anyCafe) user.associatedCafeId = anyCafe.id;
      }
    }
    const token = createToken(user);
    return res.json({ user, token });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

app.post('/api/auth/register', async (req, res) => {
  try {
    const { name, email, phone, password, role, cafeProfile, createdCafeId } = req.body;
    const normalizedEmail = String(email || '').trim().toLowerCase();
    const userRole = role === 'cafeOwner' ? 'cafeOwner' : 'fertilizerMaker';

    if (!name || !normalizedEmail || !phone || !password) {
      return res.status(400).json({ message: 'Lengkapi seluruh data pendaftaran.' });
    }

    if (dbReady && supabase) {
      const { data: existing } = await supabase
        .from('users')
        .select('id')
        .eq('email', normalizedEmail)
        .maybeSingle();

      if (existing) {
        return res.status(409).json({
          message: 'Email sudah terdaftar. Silakan masuk menggunakan akun Anda.',
        });
      }

      const userId = `user-${uuidv4().substring(0, 8)}`;
      const cafeId =
        userRole === 'cafeOwner'
          ? createdCafeId || `cafe-${uuidv4().substring(0, 8)}`
          : null;

      const newUserRow = {
        id: userId,
        name: String(name).trim(),
        email: normalizedEmail,
        password_hash: hashPassword(String(password)),
        phone: String(phone).trim(),
        role: userRole,
        ...(schemaCapabilities.usersExtended
          ? {
              domicile: cafeProfile?.city
                ? String(cafeProfile.city).trim()
                : 'Menteng, Jakarta Pusat',
              associated_cafe_id: cafeId,
            }
          : {}),
      };

      const { error: insertUserErr } = await supabase.from('users').insert(newUserRow);
      if (insertUserErr) throw insertUserErr;

      if (userRole === 'cafeOwner' && cafeProfile && cafeId) {
        const cafeRow = {
          id: cafeId,
          owner_id: userId,
          name: String(cafeProfile.name || 'Coffee Shop Baru').trim(),
          owner_name: String(name).trim(),
          phone: String(phone).trim(),
          address: String(cafeProfile.address || '').trim(),
          latitude: Number(cafeProfile.latitude ?? -6.1944),
          longitude: Number(cafeProfile.longitude ?? 106.8374),
          description: `Mitra coffee shop PurnaSeduh (${cafeProfile.city || 'Jakarta'}).`,
          opening_hours: cafeProfile.openingHours || '09.00–20.00',
          available_stock_kg: 0,
          condition: 'wet',
          price_per_kg: 0,
          requires_container: true,
          image_url: 'assets/images/hero_cafe.jpg',
          rating: 4.8,
          updated_at: new Date().toISOString(),
        };
        await supabase.from('cafes').upsert(cafeRow, { onConflict: 'id' });
      }

      const user = mapUserRow(newUserRow);
      if (cafeId && !user.associatedCafeId) {
        user.associatedCafeId = cafeId;
      }
      return res.status(201).json({ user, token: createToken(user) });
    }

    // Fallback in-memory
    const exists = fallbackUsers.some((u) => u.email.toLowerCase() === normalizedEmail);
    if (exists) {
      return res.status(409).json({
        message: 'Email sudah terdaftar. Silakan masuk menggunakan akun Anda.',
      });
    }
    const userId = `user-${uuidv4().substring(0, 8)}`;
    const cafeId =
      userRole === 'cafeOwner' ? createdCafeId || `cafe-${uuidv4().substring(0, 8)}` : null;

    const newUserRow = {
      id: userId,
      name: String(name).trim(),
      email: normalizedEmail,
      password_hash: hashPassword(String(password)),
      phone: String(phone).trim(),
      role: userRole,
      domicile: cafeProfile?.city ? String(cafeProfile.city).trim() : 'Menteng, Jakarta Pusat',
      associated_cafe_id: cafeId,
    };
    fallbackUsers.push(newUserRow);

    const user = mapUserRow(newUserRow);
    return res.status(201).json({ user, token: createToken(user) });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

app.post('/api/auth/forgot-password', async (req, res) => {
  const { email } = req.body;
  if (!email) {
    return res.status(400).json({ message: 'Email wajib diisi.' });
  }
  return res.json({
    success: true,
    message: 'Tautan pemulihan sudah dikirim.',
  });
});

app.post('/api/auth/change-password', async (req, res) => {
  try {
    const userId = req.body.userId || parseUserIdFromAuthHeader(req);
    const { currentPassword, newPassword } = req.body;

    if (!userId || !currentPassword || !newPassword) {
      return res.status(400).json({ message: 'Data perubahan kata sandi tidak lengkap.' });
    }

    if (dbReady && supabase) {
      const { data: userRow, error } = await supabase
        .from('users')
        .select('*')
        .eq('id', userId)
        .maybeSingle();
      if (error) throw error;
      if (!userRow) {
        return res.status(404).json({ message: 'Akun tidak ditemukan.' });
      }
      if (!verifyPassword(String(currentPassword), userRow.password_hash)) {
        return res.status(401).json({ message: 'Kata sandi saat ini tidak sesuai.' });
      }

      const { error: updErr } = await supabase
        .from('users')
        .update({
          password_hash: hashPassword(String(newPassword)),
          updated_at: new Date().toISOString(),
        })
        .eq('id', userId);
      if (updErr) throw updErr;

      return res.json({ message: 'Kata sandi berhasil diperbarui.' });
    }

    const userRow = fallbackUsers.find((u) => u.id === userId);
    if (!userRow || !verifyPassword(String(currentPassword), userRow.password_hash)) {
      return res.status(401).json({ message: 'Kata sandi saat ini tidak sesuai.' });
    }
    userRow.password_hash = hashPassword(String(newPassword));
    return res.json({ message: 'Kata sandi berhasil diperbarui.' });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

app.put('/api/users/profile', async (req, res) => {
  try {
    const userId = req.body.userId || parseUserIdFromAuthHeader(req);
    const { name, email, phone, domicile } = req.body;
    const normalizedEmail = email ? String(email).trim().toLowerCase() : undefined;

    if (!userId) {
      return res.status(401).json({ message: 'Sesi pengguna tidak ditemukan.' });
    }

    if (dbReady && supabase) {
      const updates = { updated_at: new Date().toISOString() };
      if (name != null) updates.name = String(name).trim();
      if (normalizedEmail != null) updates.email = normalizedEmail;
      if (phone != null) updates.phone = String(phone).trim();
      if (domicile != null && schemaCapabilities.usersExtended) {
        updates.domicile = String(domicile).trim();
      }

      const { data, error } = await supabase
        .from('users')
        .update(updates)
        .eq('id', userId)
        .select('*')
        .maybeSingle();

      if (error) throw error;
      if (!data) return res.status(404).json({ message: 'Pengguna tidak ditemukan.' });
      return res.json({ user: mapUserRow(data) });
    }

    const userRow = fallbackUsers.find((u) => u.id === userId);
    if (!userRow) return res.status(404).json({ message: 'Pengguna tidak ditemukan.' });
    if (name != null) userRow.name = String(name).trim();
    if (normalizedEmail != null) userRow.email = normalizedEmail;
    if (phone != null) userRow.phone = String(phone).trim();
    if (domicile != null) userRow.domicile = String(domicile).trim();
    return res.json({ user: mapUserRow(userRow) });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

app.put('/api/users/preferences', async (req, res) => {
  try {
    const userId = req.body.userId || parseUserIdFromAuthHeader(req);
    const { notifPickup, dailyStockReminder } = req.body;

    if (!userId) {
      return res.status(401).json({ message: 'Sesi pengguna tidak ditemukan.' });
    }

    const current = fallbackPreferences[userId] || {};
    fallbackPreferences[userId] = {
      notifPickup:
        notifPickup != null ? Boolean(notifPickup) : current.notifPickup ?? true,
      dailyStockReminder:
        dailyStockReminder != null
          ? Boolean(dailyStockReminder)
          : current.dailyStockReminder ?? true,
    };

    if (dbReady && supabase) {
      const { data } = await supabase
        .from('users')
        .select('*')
        .eq('id', userId)
        .maybeSingle();
      if (data) {
        return res.json({ user: mapUserRow(data) });
      }
    }

    const userRow = fallbackUsers.find((u) => u.id === userId);
    if (userRow) {
      return res.json({ user: mapUserRow(userRow) });
    }

    return res.json({ preferences: fallbackPreferences[userId] });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

// --- CAFE ROUTES ---

async function handleGetCafes(req, res) {
  try {
    if (dbReady && supabase) {
      const { data, error } = await supabase
        .from('cafes')
        .select('*')
        .order('created_at', { ascending: false });
      if (error) throw error;
      return res.json(filterAndSortCafes(data || [], req.query));
    }
    return res.json(filterAndSortCafes(fallbackCafes, req.query));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
}

app.get('/api/cafes', handleGetCafes);
app.get('/api/cafes/nearby', handleGetCafes);

app.get('/api/cafes/:id', async (req, res) => {
  try {
    if (dbReady && supabase) {
      const { data, error } = await supabase
        .from('cafes')
        .select('*')
        .eq('id', req.params.id)
        .maybeSingle();
      if (error) throw error;
      if (!data) return res.status(404).json({ error: 'Cafe tidak ditemukan' });
      return res.json(mapCafeRow(data));
    }

    const cafe = fallbackCafes.find((c) => c.id === req.params.id);
    if (!cafe) return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    return res.json(mapCafeRow(cafe));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

app.post('/api/cafes', async (req, res) => {
  try {
    const {
      id,
      ownerId,
      name,
      ownerName,
      phone,
      address,
      latitude,
      longitude,
      description,
      openingHours,
      availableStockKg,
      condition,
      pricePerKg,
      requiresContainer,
      imageUrl,
    } = req.body;

    if (!name || !ownerName || !phone || !address || latitude == null || longitude == null) {
      return res.status(400).json({ error: 'Field wajib tidak lengkap' });
    }

    const cafeRow = {
      id: id || `cafe-${uuidv4().substring(0, 8)}`,
      owner_id: ownerId || null,
      name: String(name).trim(),
      owner_name: String(ownerName).trim(),
      phone: String(phone).trim(),
      address: String(address).trim(),
      latitude: parseFloat(latitude),
      longitude: parseFloat(longitude),
      description: description || 'Cafe penyedia ampas kopi organik.',
      opening_hours: openingHours || '09.00–20.00',
      available_stock_kg: parseFloat(availableStockKg || 0),
      condition: condition || 'wet',
      price_per_kg: parseFloat(pricePerKg || 0),
      requires_container: requiresContainer !== false,
      image_url: imageUrl || 'assets/images/hero_cafe.jpg',
      rating: 4.8,
      updated_at: new Date().toISOString(),
    };

    if (dbReady && supabase) {
      const { data, error } = await supabase
        .from('cafes')
        .upsert(cafeRow, { onConflict: 'id' })
        .select('*')
        .single();
      if (error) throw error;
      return res.status(201).json(mapCafeRow(data));
    }

    const idx = fallbackCafes.findIndex((c) => c.id === cafeRow.id);
    if (idx !== -1) fallbackCafes[idx] = cafeRow;
    else fallbackCafes.unshift(cafeRow);
    return res.status(201).json(mapCafeRow(cafeRow));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

app.put('/api/cafes/:id', async (req, res) => {
  try {
    const {
      name,
      ownerName,
      phone,
      address,
      latitude,
      longitude,
      description,
      openingHours,
      availableStockKg,
      condition,
      pricePerKg,
      requiresContainer,
      imageUrl,
    } = req.body;

    const updates = { updated_at: new Date().toISOString() };
    if (name != null) updates.name = name;
    if (ownerName != null) updates.owner_name = ownerName;
    if (phone != null) updates.phone = phone;
    if (address != null) updates.address = address;
    if (latitude != null) updates.latitude = parseFloat(latitude);
    if (longitude != null) updates.longitude = parseFloat(longitude);
    if (description != null) updates.description = description;
    if (openingHours != null) updates.opening_hours = openingHours;
    if (availableStockKg != null) updates.available_stock_kg = parseFloat(availableStockKg);
    if (condition != null) updates.condition = condition;
    if (pricePerKg != null) updates.price_per_kg = parseFloat(pricePerKg);
    if (requiresContainer != null) updates.requires_container = requiresContainer;
    if (imageUrl != null) updates.image_url = imageUrl;

    if (dbReady && supabase) {
      const { data, error } = await supabase
        .from('cafes')
        .update(updates)
        .eq('id', req.params.id)
        .select('*')
        .maybeSingle();
      if (error) throw error;
      if (!data) return res.status(404).json({ error: 'Cafe tidak ditemukan' });
      return res.json(mapCafeRow(data));
    }

    const idx = fallbackCafes.findIndex((c) => c.id === req.params.id);
    if (idx === -1) return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    fallbackCafes[idx] = { ...fallbackCafes[idx], ...updates };
    return res.json(mapCafeRow(fallbackCafes[idx]));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

app.put('/api/cafes/:id/stock', async (req, res) => {
  try {
    const { availableStockKg, condition, pricePerKg } = req.body;
    const updates = { updated_at: new Date().toISOString() };
    if (availableStockKg != null) updates.available_stock_kg = parseFloat(availableStockKg);
    if (condition) updates.condition = condition;
    if (pricePerKg != null) updates.price_per_kg = parseFloat(pricePerKg);

    if (dbReady && supabase) {
      const { data, error } = await supabase
        .from('cafes')
        .update(updates)
        .eq('id', req.params.id)
        .select('*')
        .maybeSingle();
      if (error) throw error;
      if (!data) return res.status(404).json({ error: 'Cafe tidak ditemukan' });
      return res.json(mapCafeRow(data));
    }

    const cafe = fallbackCafes.find((c) => c.id === req.params.id);
    if (!cafe) return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    Object.assign(cafe, updates);
    return res.json(mapCafeRow(cafe));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

// --- PICKUP ROUTES ---

app.get('/api/pickups', async (req, res) => {
  try {
    const { cafeId, buyerId } = req.query;
    if (dbReady && supabase) {
      let query = supabase
        .from('pickup_requests')
        .select('*')
        .order('created_at', { ascending: false });
      if (cafeId) query = query.eq('cafe_id', cafeId);
      if (buyerId) query = query.eq('buyer_id', buyerId);

      const [{ data, error }, { data: cafeRows }] = await Promise.all([
        query,
        supabase.from('cafes').select('id, name, address, phone, price_per_kg, condition'),
      ]);
      if (error) throw error;
      const cafeById = Object.fromEntries((cafeRows || []).map((c) => [c.id, c]));
      return res.json((data || []).map((r) => mapPickupRow(r, cafeById)));
    }

    let results = [...fallbackPickups];
    if (cafeId) results = results.filter((p) => p.cafe_id === cafeId);
    if (buyerId) results = results.filter((p) => p.buyer_id === buyerId);
    return res.json(results.map((r) => mapPickupRow(r)));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

app.post('/api/pickups', async (req, res) => {
  try {
    const {
      id,
      cafeId,
      buyerId,
      buyerEmail,
      buyerName,
      buyerPhone,
      quantityKg,
      pricePerKg,
      totalPrice,
      timeSlot,
      condition,
      pickupDate,
      notes,
      subscriptionId,
    } = req.body;

    const qty = parseFloat(quantityKg || 0);
    if (qty <= 0) {
      return res.status(400).json({ error: 'Jumlah kilogram harus lebih dari 0' });
    }

    if (dbReady && supabase) {
      const { data: cafe, error: cafeErr } = await supabase
        .from('cafes')
        .select('*')
        .eq('id', cafeId)
        .maybeSingle();
      if (cafeErr) throw cafeErr;
      if (!cafe) return res.status(404).json({ error: 'Cafe tidak ditemukan' });

      const pickupRow = {
        id: id || `#PS-${(Date.now() % 9000 + 1000).toString()}`,
        cafe_id: cafeId,
        buyer_id: buyerId || null,
        buyer_name: buyerName || 'Pemupuk',
        buyer_phone: buyerPhone || '-',
        quantity_kg: qty,
        price_per_kg: parseFloat(pricePerKg ?? cafe.price_per_kg ?? 0),
        total_price: parseFloat(totalPrice ?? qty * (cafe.price_per_kg || 0)),
        pickup_date: pickupDate || new Date().toISOString(),
        notes: notes || '',
        status: 'pending',
        created_at: new Date().toISOString(),
        ...(schemaCapabilities.pickupsExtended
          ? {
              cafe_name: cafe.name,
              cafe_address: cafe.address,
              cafe_phone: cafe.phone,
              buyer_email: buyerEmail || null,
              time_slot: timeSlot || '13.00–15.00',
              condition: condition || cafe.condition || 'wet',
              subscription_id: subscriptionId || null,
            }
          : {}),
      };

      const { data: created, error: insertErr } = await supabase
        .from('pickup_requests')
        .upsert(pickupRow, { onConflict: 'id' })
        .select('*')
        .single();
      if (insertErr) throw insertErr;

      const newStock = Math.max(0, Number(cafe.available_stock_kg || 0) - qty);
      await supabase
        .from('cafes')
        .update({ available_stock_kg: newStock, updated_at: new Date().toISOString() })
        .eq('id', cafeId);

      return res.status(201).json(mapPickupRow(created, { [cafe.id]: cafe }));
    }

    const cafe = fallbackCafes.find((c) => c.id === cafeId);
    if (!cafe) return res.status(404).json({ error: 'Cafe tidak ditemukan' });

    const pickupRow = {
      id: id || `#PS-${(Date.now() % 9000 + 1000).toString()}`,
      cafe_id: cafeId,
      cafe_name: cafe.name,
      cafe_address: cafe.address,
      cafe_phone: cafe.phone,
      buyer_id: buyerId || null,
      buyer_email: buyerEmail || null,
      buyer_name: buyerName || 'Pemupuk',
      buyer_phone: buyerPhone || '-',
      quantity_kg: qty,
      price_per_kg: parseFloat(pricePerKg ?? cafe.price_per_kg ?? 0),
      total_price: parseFloat(totalPrice ?? qty * (cafe.price_per_kg || 0)),
      time_slot: timeSlot || '13.00–15.00',
      condition: condition || cafe.condition || 'wet',
      pickup_date: pickupDate || new Date().toISOString(),
      notes: notes || '',
      status: 'pending',
      subscription_id: subscriptionId || null,
      created_at: new Date().toISOString(),
    };
    cafe.available_stock_kg = Math.max(0, cafe.available_stock_kg - qty);
    fallbackPickups.unshift(pickupRow);
    return res.status(201).json(mapPickupRow(pickupRow));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

async function handleUpdatePickupStatus(req, res) {
  try {
    const { status } = req.body;
    const validStatuses = ['pending', 'accepted', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res
        .status(400)
        .json({ error: `Status tidak valid. Pilihan: ${validStatuses.join(', ')}` });
    }

    if (dbReady && supabase) {
      const { data: existing, error: findErr } = await supabase
        .from('pickup_requests')
        .select('*')
        .eq('id', req.params.id)
        .maybeSingle();
      if (findErr) throw findErr;
      if (!existing) {
        return res.status(404).json({ error: 'Permintaan penjemputan tidak ditemukan' });
      }

      if (status === 'cancelled' && existing.status !== 'cancelled') {
        const { data: cafe } = await supabase
          .from('cafes')
          .select('available_stock_kg')
          .eq('id', existing.cafe_id)
          .maybeSingle();
        if (cafe) {
          const restored = Number(cafe.available_stock_kg || 0) + Number(existing.quantity_kg || 0);
          await supabase
            .from('cafes')
            .update({ available_stock_kg: restored, updated_at: new Date().toISOString() })
            .eq('id', existing.cafe_id);
        }
      }

      const { data: updated, error: updErr } = await supabase
        .from('pickup_requests')
        .update({ status, updated_at: new Date().toISOString() })
        .eq('id', req.params.id)
        .select('*')
        .single();
      if (updErr) throw updErr;

      return res.json(mapPickupRow(updated));
    }

    const pickup = fallbackPickups.find((p) => p.id === req.params.id);
    if (!pickup) {
      return res.status(404).json({ error: 'Permintaan penjemputan tidak ditemukan' });
    }
    if (status === 'cancelled' && pickup.status !== 'cancelled') {
      const cafe = fallbackCafes.find((c) => c.id === pickup.cafe_id);
      if (cafe) cafe.available_stock_kg += pickup.quantity_kg;
    }
    pickup.status = status;
    return res.json(mapPickupRow(pickup));
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
}

app.put('/api/pickups/:id/status', handleUpdatePickupStatus);
app.patch('/api/pickups/:id/status', handleUpdatePickupStatus);

// --- FAVORITES ROUTES ---

app.get('/api/favorites', async (req, res) => {
  try {
    const userId = String(req.query.userId || '').trim();
    if (!userId) return res.status(400).json({ error: 'userId wajib diisi' });

    if (dbReady && supabase && schemaCapabilities.favoritesTable) {
      const { data, error } = await supabase
        .from('user_favorites')
        .select('cafe_id')
        .eq('user_id', userId);
      if (error) throw error;
      return res.json({ favoriteCafeIds: (data || []).map((r) => r.cafe_id) });
    }

    return res.json({ favoriteCafeIds: fallbackFavorites[userId] || [] });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

app.post('/api/favorites/toggle', async (req, res) => {
  try {
    const { userId, cafeId } = req.body;
    if (!userId || !cafeId) {
      return res.status(400).json({ error: 'userId dan cafeId wajib diisi' });
    }

    if (dbReady && supabase && schemaCapabilities.favoritesTable) {
      const { data: existing } = await supabase
        .from('user_favorites')
        .select('*')
        .eq('user_id', userId)
        .eq('cafe_id', cafeId)
        .maybeSingle();

      let isFavorite;
      if (existing) {
        await supabase
          .from('user_favorites')
          .delete()
          .eq('user_id', userId)
          .eq('cafe_id', cafeId);
        isFavorite = false;
      } else {
        await supabase.from('user_favorites').insert({ user_id: userId, cafe_id: cafeId });
        isFavorite = true;
      }

      const { data: all } = await supabase
        .from('user_favorites')
        .select('cafe_id')
        .eq('user_id', userId);

      return res.json({
        isFavorite,
        favoriteCafeIds: (all || []).map((r) => r.cafe_id),
      });
    }

    const current = fallbackFavorites[userId] || [];
    let isFavorite;
    if (current.includes(cafeId)) {
      fallbackFavorites[userId] = current.filter((id) => id !== cafeId);
      isFavorite = false;
    } else {
      current.push(cafeId);
      fallbackFavorites[userId] = current;
      isFavorite = true;
    }
    return res.json({ isFavorite, favoriteCafeIds: fallbackFavorites[userId] });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
});

// --- ECO IMPACT ---

app.get('/api/impact', async (req, res) => {
  try {
    let completed = [];
    let cafeCount = 0;

    if (dbReady && supabase) {
      const selectCols = schemaCapabilities.pickupsExtended
        ? 'quantity_kg, actual_quantity_kg'
        : 'quantity_kg';
      const { data: pData } = await supabase
        .from('pickup_requests')
        .select(selectCols)
        .eq('status', 'completed');
      const { count } = await supabase
        .from('cafes')
        .select('id', { count: 'exact', head: true });
      completed = pData || [];
      cafeCount = count || 0;
    } else {
      completed = fallbackPickups.filter((p) => p.status === 'completed');
      cafeCount = fallbackCafes.length;
    }

    const totalKgRecycled = completed.reduce(
      (sum, p) => sum + Number(p.actual_quantity_kg ?? p.quantity_kg ?? 0),
      0
    );
    const co2SavedKg = parseFloat((totalKgRecycled * 0.4).toFixed(2));
    const compostProducedKg = parseFloat((totalKgRecycled * 0.6).toFixed(2));

    res.json({
      totalKgRecycled,
      co2SavedKg,
      compostProducedKg,
      totalPickupsCount: completed.length,
      activePartnersCount: cafeCount,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Start Server
app.listen(PORT, async () => {
  console.log(`☕ PurnaSeduh API server running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
  await checkAndSeedDatabase();
});
