# ☕ PurnaSeduh Frontend (Flutter Application)

Dokumentasi ini khusus mencakup arsitektur, struktur kode, dan panduan teknis untuk bagian **Frontend** aplikasi **PurnaSeduh** yang dibangun menggunakan kerangka kerja **Flutter** (mendukung **Android**, **Desktop Windows**, dan **Web**).

---

## 🏗️ Arsitektur & Pola Desain

Aplikasi frontend menggunakan pola **Provider (State Management)** yang bersih dan terstruktur (*separation of concerns*):

```text
lib/
├── main.dart                      # Inisialisasi MultiProvider & MaterialApp
├── core/
│   ├── constants/
│   │   ├── app_constants.dart     # Konstanta global, Enums (UserRole, CoffeeGroundCondition, PickupStatus)
│   │   └── app_theme.dart         # Tema Material 3 dengan palet warna hijau ekologis & coklat kopi
│   └── utils/
│       ├── distance_calculator.dart # Rumus Haversine untuk perhitungan jarak GPS (km / m)
│       └── currency_formatter.dart  # Pemformat mata uang Rupiah (IDR) & tanggal lokal
├── models/
│   ├── cafe_model.dart            # Model data Cafe (koordinat, stok, kondisi ampas, harga)
│   ├── pickup_request_model.dart  # Model data janji penjemputan ampas kopi
│   └── user_profile.dart          # Model profil & peran pengguna (Pembuat Pupuk vs Mitra Cafe)
├── services/
│   ├── location_service.dart      # Layanan GPS perangkat (Geolocator & permission handler)
│   ├── mock_data_service.dart     # Data awal cafe realistis di wilayah Jakarta
│   ├── cafe_repository.dart       # Penyimpanan lokal persisten menggunakan SharedPreferences
│   └── api_service.dart           # Klien HTTP untuk terhubung ke Backend REST API (Node.js)
├── providers/
│   ├── auth_provider.dart         # Pengelolaan peran pengguna aktif & ganti peran
│   ├── location_provider.dart     # Pengelolaan posisi GPS real-time & radius pencarian
│   ├── cafe_provider.dart         # Pengelolaan daftar cafe, filter, pencarian, & update stok
│   └── pickup_provider.dart       # Pengelolaan jadwal penjemputan & statistik eco-impact
└── views/
    ├── common/
    │   ├── responsive_scaffold.dart # Layout adaptif (NavigationRail untuk Desktop / BottomBar untuk Mobile)
    │   └── role_switcher_sheet.dart # Bottom sheet untuk beralih peran (Cafe vs Pemupuk)
    ├── map/
    │   ├── map_explorer_view.dart   # Peta interaktif OpenStreetMap dengan pin cafe & lingkaran radius
    │   └── location_picker_dialog.dart # Dialog interaktif untuk memilih titik GPS cafe pada peta
    ├── cafes/
    │   ├── cafe_list_view.dart      # Daftar semua mitra cafe dengan filter & sortir
    │   ├── cafe_detail_view.dart    # Detail spesifik cafe, ketersediaan ampas, & tombol aksi
    │   ├── cafe_register_view.dart  # Formulir pendaftaran mitra cafe baru & pilih titik GPS
    │   └── cafe_manage_stock_view.dart # Dasbor khusus pemilik cafe untuk update stok harian
    ├── pickup/
    │   ├── create_pickup_dialog.dart  # Form modal penjadwalan penjemputan ampas kopi
    │   └── pickup_requests_view.dart  # Riwayat pemesanan & manajemen status penjemputan
    └── impact/
        └── eco_impact_view.dart     # Dasbor dampak lingkungan (kg ampas, CO2e dicegah, pupuk kompos)
```

---

## 🌟 Fitur Utama Frontend

1. **Peta Interaktif Geospasial (`flutter_map` & OpenStreetMap)**:
   - Tanpa memerlukan API key berbayar.
   - Menampilkan posisi GPS pengguna saat ini dan titik-titik cafe di sekitar dengan indikator stok.
   - Filter radius interaktif (1 km, 3 km, 5 km, 10 km, dan Semua Jarak).

2. **Desain Responsif Multiplatform (`ResponsiveScaffold`)**:
   - **Android / Mobile**: Menggunakan navigasi bawah (`BottomNavigationBar`).
   - **Desktop Windows / Web**: Otomatis mendeteksi layar lebar dan menampilkan *sidebar* di sebelah kiri (`NavigationRail`) beserta *header status GPS*.

3. **Pengalih Peran Instan (`RoleSwitcherSheet`)**:
   - Memungkinkan penguji untuk langsung beralih antara sudut pandang **Pembeli / Pembuat Pupuk** dan **Mitra Cafe** tanpa perlu proses login berulang.

4. **Kalkulator Dampak Lingkungan (`EcoImpactView`)**:
   - Visualisasi grafis kontribusi sirkular ekonomi (kg ampas kopi diselamatkan, emisi $CO_2e$ dicegah, dan estimasi pupuk kompos yang dihasilkan).

---

## 🛠️ Panduan Menjalankan & Menguji Frontend

### 1. Prasyarat
- **Flutter SDK** (versi 3.14.0 atau terbaru, direkomendasikan 3.50+).
- **Dart SDK** (termasuk bersama Flutter).

### 2. Perintah Dasar

```bash
# 1. Unduh semua dependensi
flutter pub get

# 2. Jalankan pengujian (Unit & Widget tests)
flutter test

# 3. Jalankan analisis statis kode (linting)
flutter analyze

# 4. Jalankan aplikasi di Desktop Windows
flutter run -d windows

# 5. Jalankan aplikasi di Android (perangkat / emulator)
flutter run -d android

# 6. Jalankan di Browser Web
flutter run -d edge
```

---

## 🧪 Pengujian (Testing)

Frontend dilengkapi dengan:
- **Unit Tests (`test/unit_test.dart`)**: Menguji rumus jarak Haversine (`GeoDistanceUtil`), pemformatan mata uang, serialisasi JSON model (`CafeModel`, `PickupRequestModel`), dan rumus konversi $CO_2e$.
- **Widget Tests (`test/widget_test.dart`)**: Memastikan widget utama dimuat dengan benar tanpa error.
