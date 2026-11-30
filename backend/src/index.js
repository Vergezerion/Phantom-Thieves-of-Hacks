const express = require('express');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');
const { createClient } = require('@supabase/supabase-js');

require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Initialize Supabase Client
const supabaseUrl = process.env.SUPABASE_URL || 'https://your-project.supabase.co';
const supabaseKey = process.env.SUPABASE_KEY || 'your-supabase-key';
const supabase = createClient(supabaseUrl, supabaseKey);

console.log('✅ Supabase client initialized');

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
    app: 'PurnaSeduh Backend API (Supabase)',
    version: '1.0.0',
    time: new Date().toISOString()
  });
});

// 1. Get all Cafes with optional GPS radius & keyword search
app.get('/api/cafes', async (req, res) => {
  try {
    const { lat, lng, radius, search, condition, onlyStock } = req.query;

    let query = supabase.from('cafes').select('*');

    if (search) {
      query = query.or(`name.ilike.%${search}%,address.ilike.%${search}%,description.ilike.%${search}%`);
    }

    if (condition) {
      query = query.eq('condition', condition);
    }

    if (onlyStock === 'true') {
      query = query.gt('available_stock_kg', 0);
    }

    const { data: rows, error } = await query;
    if (error) throw error;

    let results = (rows || []).map(c => ({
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
    const { data: rows, error } = await supabase
      .from('cafes')
      .select('*')
      .eq('id', req.params.id);

    if (error) throw error;
    if (!rows || rows.length === 0) {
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
    const newCafe = {
      id,
      name,
      owner_name: ownerName,
      phone,
      address,
      latitude: parseFloat(latitude),
      longitude: parseFloat(longitude),
      description: description || 'Cafe penyedia ampas kopi organik.',
      opening_hours: openingHours || '08:00 - 22:00',
      available_stock_kg: parseFloat(availableStockKg || 0),
      condition: condition || 'wet',
      price_per_kg: parseFloat(pricePerKg || 0),
      requires_container: requiresContainer !== false,
      image_url: imageUrl || '',
      rating: 4.8
    };

    const { data: rows, error } = await supabase
      .from('cafes')
      .insert([newCafe])
      .select();

    if (error) throw error;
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

    const updates = {
      updated_at: new Date().toISOString()
    };
    if (availableStockKg != null) updates.available_stock_kg = parseFloat(availableStockKg);
    if (condition) updates.condition = condition;
    if (pricePerKg != null) updates.price_per_kg = parseFloat(pricePerKg);

    const { data: rows, error } = await supabase
      .from('cafes')
      .update(updates)
      .eq('id', id)
      .select();

    if (error) throw error;
    if (!rows || rows.length === 0) {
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

    // 1. Get Cafe
    const { data: cafeRows, error: cafeErr } = await supabase
      .from('cafes')
      .select('*')
      .eq('id', cafeId);

    if (cafeErr) throw cafeErr;
    if (!cafeRows || cafeRows.length === 0) {
      return res.status(404).json({ error: 'Cafe tidak ditemukan' });
    }
    const cafe = cafeRows[0];

    // 2. Insert Pickup Request
    const pickupId = `pickup-${uuidv4().substring(0, 8)}`;
    const newPickup = {
      id: pickupId,
      cafe_id: cafeId,
      buyer_name: buyerName,
      buyer_phone: buyerPhone,
      quantity_kg: qty,
      total_price: parseFloat(totalPrice || 0),
      pickup_date: pickupDate || new Date().toISOString(),
      notes: notes || '',
      status: 'pending'
    };

    const { data: pickupRows, error: pickupErr } = await supabase
      .from('pickup_requests')
      .insert([newPickup])
      .select();

    if (pickupErr) throw pickupErr;

    // 3. Deduct Stock
    const newStock = Math.max(0, parseFloat(cafe.available_stock_kg) - qty);
    await supabase
      .from('cafes')
      .update({ available_stock_kg: newStock, updated_at: new Date().toISOString() })
      .eq('id', cafeId);

    const p = pickupRows[0];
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
    console.error('Error creating pickup:', err);
    res.status(500).json({ error: 'Gagal membuat permintaan penjemputan' });
  }
});

// 6. Get Pickup Requests
app.get('/api/pickups', async (req, res) => {
  try {
    const { cafeId } = req.query;
    let query = supabase
      .from('pickup_requests')
      .select('*, cafes(name, address, phone)');

    if (cafeId) {
      query = query.eq('cafe_id', cafeId);
    }

    const { data: rows, error } = await query.order('created_at', { ascending: false });
    if (error) throw error;

    const results = (rows || []).map(p => ({
      id: p.id,
      cafeId: p.cafe_id,
      cafeName: p.cafes?.name || '',
      cafeAddress: p.cafes?.address || '',
      cafePhone: p.cafes?.phone || '',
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
  try {
    const { status } = req.body;
    const { id } = req.params;

    const validStatuses = ['pending', 'accepted', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: `Status tidak valid. Pilihan: ${validStatuses.join(', ')}` });
    }

    // Get current pickup
    const { data: pickupRows, error: fetchErr } = await supabase
      .from('pickup_requests')
      .select('*')
      .eq('id', id);

    if (fetchErr) throw fetchErr;
    if (!pickupRows || pickupRows.length === 0) {
      return res.status(404).json({ error: 'Permintaan penjemputan tidak ditemukan' });
    }
    const oldPickup = pickupRows[0];

    // Update status
    const { data: updatedRows, error: updateErr } = await supabase
      .from('pickup_requests')
      .update({ status, updated_at: new Date().toISOString() })
      .eq('id', id)
      .select();

    if (updateErr) throw updateErr;

    // If status changed to completed, log eco impact
    if (status === 'completed' && oldPickup.status !== 'completed') {
      const impactId = `impact-${uuidv4().substring(0, 8)}`;
      const kg = parseFloat(oldPickup.quantity_kg);
      await supabase
        .from('eco_impact_logs')
        .insert([{
          id: impactId,
          pickup_id: id,
          coffee_ground_kg: kg,
          co2_saved_kg: kg * 0.4,
          compost_produced_kg: kg * 0.6
        }]);
    }

    const p = updatedRows[0];
    res.json({
      id: p.id,
      cafeId: p.cafe_id,
      status: p.status,
      updatedAt: p.updated_at
    });
  } catch (err) {
    console.error('Error updating pickup status:', err);
    res.status(500).json({ error: 'Gagal memperbarui status penjemputan' });
  }
});

// 8. Eco Impact Metrics
app.get('/api/impact', async (req, res) => {
  try {
    const { data: impactRows, error: impactErr } = await supabase
      .from('eco_impact_logs')
      .select('coffee_ground_kg, co2_saved_kg, compost_produced_kg');

    if (impactErr) throw impactErr;

    const { count: cafesCount, error: cafeErr } = await supabase
      .from('cafes')
      .select('*', { count: 'exact', head: true });

    if (cafeErr) throw cafeErr;

    let totalKgRecycled = 0;
    let co2SavedKg = 0;
    let compostProducedKg = 0;

    (impactRows || []).forEach(log => {
      totalKgRecycled += parseFloat(log.coffee_ground_kg || 0);
      co2SavedKg += parseFloat(log.co2_saved_kg || 0);
      compostProducedKg += parseFloat(log.compost_produced_kg || 0);
    });

    res.json({
      totalKgRecycled: parseFloat(totalKgRecycled.toFixed(2)),
      co2SavedKg: parseFloat(co2SavedKg.toFixed(2)),
      compostProducedKg: parseFloat(compostProducedKg.toFixed(2)),
      totalPickupsCount: (impactRows || []).length,
      activePartnersCount: cafesCount || 0
    });
  } catch (err) {
    console.error('Error fetching impact metrics:', err);
    res.status(500).json({ error: 'Gagal mengambil data dampak lingkungan' });
  }
});

// Start Server
app.listen(PORT, () => {
  console.log(`☕ PurnaSeduh API server (Supabase) running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
  console.log(`📍 Nearby cafes endpoint: http://localhost:${PORT}/api/cafes?lat=-6.175&lng=106.827&radius=5`);
});
