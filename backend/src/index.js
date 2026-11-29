const express = require('express');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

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

// --- In-Memory Database (Replace with PostgreSQL/PostGIS or MongoDB in Production) ---
let cafes = [
  {
    id: 'cafe-001',
    name: 'Kopi Kenangan Senja Sabang',
    ownerName: 'Budi Santoso',
    phone: '081234567890',
    address: 'Jl. H. Agus Salim No. 24, Menteng, Jakarta Pusat',
    latitude: -6.182412,
    longitude: 106.824982,
    description: 'Cafe estetik dengan produksi ampas kopi espresso 10-15 kg per hari. Dipisahkan dalam ember bersih.',
    openingHours: '07:00 - 22:00',
    availableStockKg: 14.5,
    condition: 'wet', // wet | dry | mixedFilter
    pricePerKg: 0,
    requiresContainer: true,
    imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=600&q=80',
    rating: 4.9,
    updatedAt: new Date().toISOString()
  },
  {
    id: 'cafe-002',
    name: 'Titik Temu Coffee Kebon Sirih',
    ownerName: 'Sarah Amalia',
    phone: '081398765432',
    address: 'Jl. Kebon Sirih No. 40, Jakarta Pusat',
    latitude: -6.184310,
    longitude: 106.829100,
    description: 'Spesialis pour over & cold brew. Ampas kopi sudah dijemur setengah kering di rooftop.',
    openingHours: '08:00 - 21:00',
    availableStockKg: 9.0,
    condition: 'dry',
    pricePerKg: 0,
    requiresContainer: true,
    imageUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?auto=format&fit=crop&w=600&q=80',
    rating: 4.8,
    updatedAt: new Date().toISOString()
  },
  {
    id: 'cafe-003',
    name: 'Anomali Coffee Menteng',
    ownerName: 'Hendra Gunawan',
    phone: '081122334455',
    address: 'Jl. Teuku Cik Ditiro No. 52, Menteng, Jakarta Pusat',
    latitude: -6.198900,
    longitude: 106.840200,
    description: 'Roastery & Cafe dengan ampas kopi single origin berkualitas tinggi. Bebas kontaminasi gula/susu.',
    openingHours: '07:30 - 23:00',
    availableStockKg: 22.0,
    condition: 'wet',
    pricePerKg: 1000,
    requiresContainer: false,
    imageUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=600&q=80',
    rating: 4.7,
    updatedAt: new Date().toISOString()
  }
];

let pickups = [
  {
    id: 'pickup-001',
    cafeId: 'cafe-001',
    cafeName: 'Kopi Kenangan Senja Sabang',
    cafeAddress: 'Jl. H. Agus Salim No. 24, Menteng, Jakarta Pusat',
    cafePhone: '081234567890',
    buyerName: 'Pak Joko (Komunitas Pupuk Organik)',
    buyerPhone: '081900112233',
    quantityKg: 10.0,
    totalPrice: 0,
    pickupDate: new Date(Date.now() - 2 * 86400000).toISOString(),
    notes: 'Bawa 2 ember cat 20 liter.',
    status: 'completed',
    createdAt: new Date(Date.now() - 3 * 86400000).toISOString()
  }
];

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
app.get('/api/cafes', (req, res) => {
  const { lat, lng, radius, search, condition, onlyStock } = req.query;

  let results = [...cafes];

  // GPS Distance filtering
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

  // Keyword search
  if (search) {
    const q = search.toLowerCase();
    results = results.filter(
      c =>
        c.name.toLowerCase().includes(q) ||
        c.address.toLowerCase().includes(q) ||
        c.description.toLowerCase().includes(q)
    );
  }

  // Condition filter
  if (condition) {
    results = results.filter(c => c.condition === condition);
  }

  // Has stock filter
  if (onlyStock === 'true') {
    results = results.filter(c => c.availableStockKg > 0);
  }

  res.json(results);
});

// 2. Get Cafe by ID
app.get('/api/cafes/:id', (req, res) => {
  const cafe = cafes.find(c => c.id === req.params.id);
  if (!cafe) {
    return res.status(404).json({ error: 'Cafe tidak ditemukan' });
  }
  res.json(cafe);
});

// 3. Register New Cafe
app.post('/api/cafes', (req, res) => {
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

  const newCafe = {
    id: `cafe-${uuidv4().substring(0, 8)}`,
    name,
    ownerName,
    phone,
    address,
    latitude: parseFloat(latitude),
    longitude: parseFloat(longitude),
    description: description || 'Cafe penyedia ampas kopi organik.',
    openingHours: openingHours || '08:00 - 22:00',
    availableStockKg: parseFloat(availableStockKg || 0),
    condition: condition || 'wet',
    pricePerKg: parseFloat(pricePerKg || 0),
    requiresContainer: requiresContainer !== false,
    imageUrl: imageUrl || '',
    rating: 4.8,
    updatedAt: new Date().toISOString()
  };

  cafes.unshift(newCafe);
  res.status(201).json(newCafe);
});

// 4. Update Cafe Stock
app.put('/api/cafes/:id/stock', (req, res) => {
  const { availableStockKg, condition, pricePerKg } = req.body;
  const cafe = cafes.find(c => c.id === req.params.id);

  if (!cafe) {
    return res.status(404).json({ error: 'Cafe tidak ditemukan' });
  }

  if (availableStockKg != null) cafe.availableStockKg = parseFloat(availableStockKg);
  if (condition) cafe.condition = condition;
  if (pricePerKg != null) cafe.pricePerKg = parseFloat(pricePerKg);
  cafe.updatedAt = new Date().toISOString();

  res.json(cafe);
});

// 5. Create Pickup Request
app.post('/api/pickups', (req, res) => {
  const {
    cafeId,
    buyerName,
    buyerPhone,
    quantityKg,
    totalPrice,
    pickupDate,
    notes
  } = req.body;

  const cafe = cafes.find(c => c.id === cafeId);
  if (!cafe) {
    return res.status(404).json({ error: 'Cafe tidak ditemukan' });
  }

  const qty = parseFloat(quantityKg || 0);
  if (qty <= 0) {
    return res.status(400).json({ error: 'Jumlah kilogram harus lebih dari 0' });
  }

  const newPickup = {
    id: `pickup-${uuidv4().substring(0, 8)}`,
    cafeId,
    cafeName: cafe.name,
    cafeAddress: cafe.address,
    cafePhone: cafe.phone,
    buyerName,
    buyerPhone,
    quantityKg: qty,
    totalPrice: parseFloat(totalPrice || 0),
    pickupDate: pickupDate || new Date().toISOString(),
    notes: notes || '',
    status: 'pending', // pending | accepted | completed | cancelled
    createdAt: new Date().toISOString()
  };

  // Deduct stock from cafe
  cafe.availableStockKg = Math.max(0, cafe.availableStockKg - qty);

  pickups.unshift(newPickup);
  res.status(201).json(newPickup);
});

// 6. Get Pickup Requests
app.get('/api/pickups', (req, res) => {
  const { cafeId } = req.query;
  if (cafeId) {
    return res.json(pickups.filter(p => p.cafeId === cafeId));
  }
  res.json(pickups);
});

// 7. Update Pickup Status
app.put('/api/pickups/:id/status', (req, res) => {
  const { status } = req.body;
  const pickup = pickups.find(p => p.id === req.params.id);

  if (!pickup) {
    return res.status(404).json({ error: 'Permintaan penjemputan tidak ditemukan' });
  }

  const validStatuses = ['pending', 'accepted', 'completed', 'cancelled'];
  if (!validStatuses.includes(status)) {
    return res.status(400).json({ error: `Status tidak valid. Pilihan: ${validStatuses.join(', ')}` });
  }

  pickup.status = status;
  res.json(pickup);
});

// 8. Eco Impact Metrics
app.get('/api/impact', (req, res) => {
  const completed = pickups.filter(p => p.status === 'completed');
  const totalKgRecycled = completed.reduce((sum, p) => sum + p.quantityKg, 0);
  const co2SavedKg = parseFloat((totalKgRecycled * 0.4).toFixed(2));
  const compostProducedKg = parseFloat((totalKgRecycled * 0.6).toFixed(2));

  res.json({
    totalKgRecycled,
    co2SavedKg,
    compostProducedKg,
    totalPickupsCount: completed.length,
    activePartnersCount: cafes.length
  });
});

// Start Server
app.listen(PORT, () => {
  console.log(`☕ PurnaSeduh API server running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
  console.log(`📍 Nearby cafes endpoint: http://localhost:${PORT}/api/cafes?lat=-6.175&lng=106.827&radius=5`);
});
