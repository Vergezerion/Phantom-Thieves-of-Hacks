# PurnaSeduh REST API Backend

Backend REST API untuk menghubungkan cafe penghasil ampas kopi dengan pembeli dan pembuat pupuk organik berdasarkan lokasi GPS.

## 🚀 Fitur Utama
1. **Manajemen Mitra Cafe**: Pendaftaran cafe baru dengan titik koordinat GPS (`latitude`, `longitude`).
2. **Pencarian Geospasial Berbasis Radius**: Menghitung jarak pengguna ke cafe dengan formula Haversine (km) dan filter radius (1 km, 3 km, 5 km, 10 km, dll).
3. **Manajemen Stok Harian**: Cafe dapat memperbarui stok ampas kopi harian (kg), kondisi (basah/kering), dan harga (gratis/berbayar).
4. **Pemesanan & Jadwal Penjemputan**: Pembuat pupuk dapat mengajukan jadwal penjemputan dengan stok terpotong otomatis.
5. **Kalkulator Dampak Lingkungan (Eco-Impact)**: Menghitung total kg ampas kopi yang dialihkan dari TPA, emisi $CO_2e$ yang dicegah, dan estimasi pupuk kompos yang dihasilkan.

---

## 🛠️ Instalasi & Menjalankan Server

1. Masuk ke direktori `backend/`:
   ```bash
   cd backend
   ```
2. Pasang dependensi:
   ```bash
   npm install
   ```
3. Jalankan server:
   ```bash
   npm start
   # atau untuk mode auto-reload:
   npm run dev
   ```
Server akan berjalan di `http://localhost:3000`.

---

## 🚀 Menghubungkan ke Supabase (Cloud PostgreSQL)

1. Buat project baru di [Supabase](https://supabase.com/).
2. Masuk ke menu **SQL Editor** di dashboard Supabase.
3. Salin isi file `init_db.sql` lalu *Run* untuk membuat tabel dan memasukkan data dummy.
4. Ambil **Connection String** (URI) dari **Project Settings > Database > Connection string > URI**.
5. Salin `.env.example` menjadi `.env` di folder `backend/` dan masukkan URI Supabase ke variabel `DATABASE_URL`:
   ```env
   DATABASE_URL=postgresql://postgres:[YOUR-PASSWORD]@db.[YOUR-PROJECT-REF].supabase.co:5432/postgres
   ```

---

## 📡 Daftar Endpoint API

| Method | Endpoint | Deskripsi |
|---|---|---|
| `GET` | `/api/health` | Cek status server |
| `GET` | `/api/cafes?lat=-6.175&lng=106.827&radius=5` | Cari cafe dalam radius tertentu (diurutkan dari terdekat) |
| `GET` | `/api/cafes/:id` | Detail spesifik cafe |
| `POST` | `/api/cafes` | Daftarkan cafe baru dengan koordinat GPS |
| `PUT` | `/api/cafes/:id/stock` | Perbarui stok ampas harian cafe |
| `POST` | `/api/pickups` | Buat permintaan/jadwal penjemputan ampas kopi |
| `GET` | `/api/pickups?cafeId=...` | Lihat daftar riwayat penjemputan |
| `PUT` | `/api/pickups/:id/status` | Ubah status penjemputan (`accepted`, `completed`, `cancelled`) |
| `GET` | `/api/impact` | Ringkasan statistik dampak lingkungan & pengurangan emisi |
