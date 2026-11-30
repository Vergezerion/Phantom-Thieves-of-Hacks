const express = require('express');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');
const { Pool } = require('pg');

require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// PostgreSQL Connection Pool
const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5432/purna_seduh'
});

// Test DB Connection
pool.connect((err, client, release) => {
  if (err) {
    console.error('❌ Database connection error:', err.stack);
  } else {
    console.log('✅ Connected to PostgreSQL database successfully');
    release();
  }
});

// --- Utility: Haversine Distance in Kilometers ---
function calculateDistanceKm(lat1, lon1, lat2, lon2) {
  const R = 6371.0;
  const dLat = (lat2 - lat1) * (Math.PI / 180.0);
  const dLon = (lon2 - lon1) * (Math.PI / 180.0);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(lat1 * (Math.PI / 180.0)) *
      Math.cos(lat2 * (Math.PI / 180.0)) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

// --- Routes ---

// Health Check
app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    app: 'PurnaSeduh Backend API',
    version: '1.0.0',
    time: new Date().toISOString()
  });
});

// 1. Get all Cafes with optional GPS radius & keyword search
app.get('/api/cafes', async (req, res) => {
  try {
    const { lat, lng, radius, search, condition, onlyStock } = req.query;

    let query = 'SELECT * FROM cafes WHERE 1=1';
    let params = [];
    let paramIndex = 1;

    if (search) {
      query += ` AND (name ILIKE $${paramIndex} OR address ILIKE $${paramIndex} OR description ILIKE $${paramIndex})`;
      params.push(`%${search}%`);
      paramIndex++;
    }

    if (condition) {
      query += ` AND condition = $${paramIndex}`;
      params.push(condition);
      paramIndex++;
    }

    if (onlyStock === 'true') {
      query += ` AND available_stock_kg > 0`;
    }

    const { rows } = await pool.query(query, params);

    let results = rows.map(c => ({
      id: c.id,
      ownerId: c.owner_id,
      name: c.name,
      ownerName: c.owner_name,
      phone: c.phone,
      address: c.address,
      latitude: parseFloat(c.latitude),
      longitude: parseFloat(c.longitude),
      description: c.description,
      openingHours: c.opening_hours,
      availableStockKg: parseFloat(c.available_stock_kg),
      condition: c.condition,
      pricePerKg: parseFloat(c.price_per_kg),
      requiresContainer: c.requires_container,
      imageUrl: c.image_url,
      rating: parseFloat(c.rating),
      updatedAt: c.updated_at
    }));

    if (lat && lng) {
      const userLat = parseFloat(lat);
      const userLng = parseFloat(lng);
      const maxRadiusKm = radius ? parseFloat(radius) : 0;

      results = results.map(cafe => {
        const distanceKm = calculateDistanceKm(userLat, userLng, cafe.latitude, cafe.longitude);
        return { ...cafe, distanceKm: parseFloat(distanceKm.toFixed(2)) };
      });

      if (maxRadiusKm > 0) {
        results = results.filter(c => c.distanceKm <= maxRadiusKm);
      }

      results.sort((a, b) => a.distanceKm - b.distanceKm);
    }

    res.json(results);
  } catch (err) {
    console.error('Error fetching cafes:', err);
    res.status(500).json({ error: 'Gagal mengambil data cafe' });
  }
});

// 2. Get Cafe by ID
app.get('/api/cafes/:id', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT * FROM cafes WHERE id = $1', [req.params.id]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    }
    const c = rows[0];
    res.json({
      id: c.id,
      ownerId: c.owner_id,
      name: c.name,
      ownerName: c.owner_name,
      phone: c.phone,
      address: c.address,
      latitude: parseFloat(c.latitude),
      longitude: parseFloat(c.longitude),
      description: c.description,
      openingHours: c.opening_hours,
      availableStockKg: parseFloat(c.available_stock_kg),
      condition: c.condition,
      pricePerKg: parseFloat(c.price_per_kg),
      requiresContainer: c.requires_container,
      imageUrl: c.image_url,
      rating: parseFloat(c.rating),
      updatedAt: c.updated_at
    });
  } catch (err) {
    console.error('Error fetching cafe detail:', err);
    res.status(500).json({ error: 'Gagal mengambil detail cafe' });
  }
});

// 3. Register New Cafe
app.post('/api/cafes', async (req, res) => {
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
      imageUrl
    } = req.body;

    if (!name || !ownerName || !phone || !address || latitude == null || longitude == null) {
      return res.status(400).json({ error: 'Field wajib tidak lengkap' });
    }

    const id = `cafe-${uuidv4().substring(0, 8)}`;
    const query = `
      INSERT INTO cafes (id, name, owner_name, phone, address, latitude, longitude, description, opening_hours, available_stock_kg, condition, price_per_kg, requires_container, image_url)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
      RETURNING *;
    `;
    const values = [
      id,
      name,
      ownerName,
      phone,
      address,
      parseFloat(latitude),
      parseFloat(longitude),
      description || 'Cafe penyedia ampas kopi organik.',
      openingHours || '08:00 - 22:00',
      parseFloat(availableStockKg || 0),
      condition || 'wet',
      parseFloat(pricePerKg || 0),
      requiresContainer !== false,
      imageUrl || ''
    ];

    const { rows } = await pool.query(query, values);
    const c = rows[0];
    res.status(201).json({
      id: c.id,
      name: c.name,
      ownerName: c.owner_name,
      phone: c.phone,
      address: c.address,
      latitude: parseFloat(c.latitude),
      longitude: parseFloat(c.longitude),
      description: c.description,
      openingHours: c.opening_hours,
      availableStockKg: parseFloat(c.available_stock_kg),
      condition: c.condition,
      pricePerKg: parseFloat(c.price_per_kg),
      requiresContainer: c.requires_container,
      imageUrl: c.image_url,
      rating: parseFloat(c.rating),
      updatedAt: c.updated_at
    });
  } catch (err) {
    console.error('Error registering cafe:', err);
    res.status(500).json({ error: 'Gagal mendaftarkan cafe' });
  }
});

// 4. Update Cafe Stock
app.put('/api/cafes/:id/stock', async (req, res) => {
  try {
    const { availableStockKg, condition, pricePerKg } = req.body;
    const { id } = req.params;

    const query = `
      UPDATE cafes
      SET available_stock_kg = COALESCE($1, available_stock_kg),
          condition          = COALESCE($2, condition),
          price_per_kg       = COALESCE($3, price_per_kg),
          updated_at         = NOW()
      WHERE id = $4
      RETURNING *;
    `;
    const { rows } = await pool.query(query, [
      availableStockKg != null ? parseFloat(availableStockKg) : null,
      condition || null,
      pricePerKg != null ? parseFloat(pricePerKg) : null,
      id
    ]);

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    }

    const c = rows[0];
    res.json({
      id: c.id,
      name: c.name,
      availableStockKg: parseFloat(c.available_stock_kg),
      condition: c.condition,
      pricePerKg: parseFloat(c.price_per_kg),
      updatedAt: c.updated_at
    });
  } catch (err) {
    console.error('Error updating stock:', err);
    res.status(500).json({ error: 'Gagal memperbarui stok' });
  }
});

// 5. Create Pickup Request
app.post('/api/pickups', async (req, res) => {
  const client = await pool.connect();
  try {
    const {
      cafeId,
      buyerName,
      buyerPhone,
      quantityKg,
      totalPrice,
      pickupDate,
      notes
    } = req.body;

    const qty = parseFloat(quantityKg || 0);
    if (qty <= 0) {
      return res.status(400).json({ error: 'Jumlah kilogram harus lebih dari 0' });
    }

    await client.query('BEGIN');

    // Check cafe and stock
    const cafeRes = await client.query('SELECT * FROM cafes WHERE id = $1 FOR UPDATE', [cafeId]);
    if (cafeRes.rows.length === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    }
    const cafe = cafeRes.rows[0];

    const id = `pickup-${uuidv4().substring(0, 8)}`;
    const insertPickupQuery = `
      INSERT INTO pickup_requests (id, cafe_id, buyer_name, buyer_phone, quantity_kg, total_price, pickup_date, notes, status)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, 'pending')
      RETURNING *;
    `;
    const pickupValues = [
      id,
      cafeId,
      buyerName,
      buyerPhone,
      qty,
      parseFloat(totalPrice || 0),
      pickupDate || new Date().toISOString(),
      notes || ''
    ];

    const pickupRes = await client.query(insertPickupQuery, pickupValues);

    // Deduct stock
    await client.query(
      'UPDATE cafes SET available_stock_kg = GREATEST(available_stock_kg - $1, 0), updated_at = NOW() WHERE id = $2',
      [qty, cafeId]
    );

    await client.query('COMMIT');

    const p = pickupRes.rows[0];
    res.status(201).json({
      id: p.id,
      cafeId: p.cafe_id,
      cafeName: cafe.name,
      cafeAddress: cafe.address,
      cafePhone: cafe.phone,
      buyerName: p.buyer_name,
      buyerPhone: p.buyer_phone,
      quantityKg: parseFloat(p.quantity_kg),
      totalPrice: parseFloat(p.total_price),
      pickupDate: p.pickup_date,
      notes: p.notes,
      status: p.status,
      createdAt: p.created_at
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Error creating pickup:', err);
    res.status(500).json({ error: 'Gagal membuat permintaan penjemputan' });
  } finally {
    client.release();
  }
});

// 6. Get Pickup Requests
app.get('/api/pickups', async (req, res) => {
  try {
    const { cafeId } = req.query;
    let query = `
      SELECT p.*, c.name AS cafe_name, c.address AS cafe_address, c.phone AS cafe_phone
      FROM pickup_requests p
      JOIN cafes c ON p.cafe_id = c.id
    `;
    let params = [];
    if (cafeId) {
      query += ` WHERE p.cafe_id = $1`;
      params.push(cafeId);
    }
    query += ` ORDER BY p.created_at DESC`;

    const { rows } = await pool.query(query, params);
    const results = rows.map(p => ({
      id: p.id,
      cafeId: p.cafe_id,
      cafeName: p.cafe_name,
      cafeAddress: p.cafe_address,
      cafePhone: p.cafe_phone,
      buyerName: p.buyer_name,
      buyerPhone: p.buyer_phone,
      quantityKg: parseFloat(p.quantity_kg),
      totalPrice: parseFloat(p.total_price),
      pickupDate: p.pickup_date,
      notes: p.notes,
      status: p.status,
      createdAt: p.created_at
    }));

    res.json(results);
  } catch (err) {
    console.error('Error fetching pickups:', err);
    res.status(500).json({ error: 'Gagal mengambil riwayat penjemputan' });
  }
});

// 7. Update Pickup Status
app.put('/api/pickups/:id/status', async (req, res) => {
  const client = await pool.connect();
  try {
    const { status } = req.body;
    const { id } = req.params;

    const validStatuses = ['pending', 'accepted', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: `Status tidak valid. Pilihan: ${validStatuses.join(', ')}` });
    }

    await client.query('BEGIN');

    const pickupRes = await client.query('SELECT * FROM pickup_requests WHERE id = $1 FOR UPDATE', [id]);
    if (pickupRes.rows.length === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ error: 'Permintaan penjemputan tidak ditemukan' });
    }
    const pickup = pickupRes.rows[0];

    const updateRes = await client.query(
      'UPDATE pickup_requests SET status = $1, updated_at = NOW() WHERE id = $2 RETURNING *',
      [status, id]
    );

    // If completed, log eco impact
    if (status === 'completed' && pickup.status !== 'completed') {
      const impactId = `impact-${uuidv4().substring(0, 8)}`;
      const kg = parseFloat(pickup.quantity_kg);
      await client.query(
        'INSERT INTO eco_impact_logs (id, pickup_id, coffee_ground_kg, co2_saved_kg, compost_produced_kg) VALUES ($1, $2, $3, $4, $5) ON CONFLICT DO NOTHING',
        [impactId, id, kg, kg * 0.4, kg * 0.6]
      );
    }

    await client.query('COMMIT');
    const p = updateRes.rows[0];
    res.json({
      id: p.id,
      cafeId: p.cafe_id,
      status: p.status,
      updatedAt: p.updated_at
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Error updating pickup status:', err);
    res.status(500).json({ error: 'Gagal memperbarui status penjemputan' });
  } finally {
    client.release();
  }
});

// 8. Eco Impact Metrics
app.get('/api/impact', async (req, res) => {
  try {
    const impactRes = await pool.query(`
      SELECT 
        COALESCE(SUM(coffee_ground_kg), 0) AS total_kg_recycled,
        COALESCE(SUM(co2_saved_kg), 0) AS co2_saved_kg,
        COALESCE(SUM(compost_produced_kg), 0) AS compost_produced_kg,
        COUNT(*) AS total_pickups_count
      FROM eco_impact_logs;
    `);

    const cafesRes = await pool.query('SELECT COUNT(*) AS count FROM cafes');

    const impact = impactRes.rows[0];
    res.json({
      totalKgRecycled: parseFloat(impact.total_kg_recycled),
      co2SavedKg: parseFloat(impact.co2_saved_kg),
      compostProducedKg: parseFloat(impact.compost_produced_kg),
      totalPickupsCount: parseInt(impact.total_pickups_count, 10),
      activePartnersCount: parseInt(cafesRes.rows[0].count, 10)
    });
  } catch (err) {
    console.error('Error fetching impact metrics:', err);
    res.status(500).json({ error: 'Gagal mengambil data dampak lingkungan' });
  }
});

// Start Server
app.listen(PORT, () => {
  console.log(`☕ PurnaSeduh API server running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
  console.log(`📍 Nearby cafes endpoint: http://localhost:${PORT}/api/cafes?lat=-6.175&lng=106.827&radius=5`);
});
