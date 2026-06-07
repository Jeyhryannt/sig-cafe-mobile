# KopiMap Medan
### Aplikasi Peta Cafe Kopi Kota Medan
> Flutter × PostgreSQL × GIS

---

## 1. Apa Itu KopiMap?

KopiMap adalah aplikasi mobile berbasis Flutter untuk menemukan, menjelajahi, dan membandingkan cafe kopi di seluruh Kota Medan. Cara kerjanya seperti "Google Maps khusus cafe" — pengguna bisa melihat semua cafe dalam peta interaktif, mencari berdasarkan nama atau wilayah, membaca ulasan, dan langsung membuka navigasi ke lokasi cafe.

**Tujuan aplikasi:**
- Membantu warga Medan menemukan cafe kopi terbaik sesuai lokasi dan selera
- Menyediakan peta interaktif berbasis GIS (Geographic Information System)
- Menampilkan data real-time dari database: rating, jam buka, harga, fasilitas, ulasan
- Menjadi platform referensi cafe yang terhubung ke web dan database terpusat

---

## 2. Alur & Fitur Aplikasi

Aplikasi terdiri dari 3 tab utama via Bottom Navigation Bar.

### Tab 1 — Beranda (HomeScreen)
Halaman utama dengan highlight dan ringkasan cafe.

- **Stats hero** — total cafe, jumlah kecamatan, rata-rata rating, cafe yang sedang buka
- **Search bar sticky** — cari cafe dari mana saja di halaman beranda
- **Cafe Terdekat** — muncul jika GPS aktif, radius 5 km dari posisi user
- **Rekomendasi** — dihitung dari skor rating + jumlah ulasan + status buka
- **Cafe Unggulan** — cafe dengan rating tertinggi dari seluruh data
- **Grid Kecamatan** — tap kecamatan untuk langsung filter daftar cafe di area tersebut
- **Tombol "Buka Peta"** — pindah ke tab peta interaktif

### Tab 2 — Daftar Cafe (ListScreen)
Daftar lengkap semua cafe dengan filter dan pencarian.

- Search bar real-time berdasarkan nama, alamat, atau kecamatan
- Filter kategori: Semua, Specialty Coffee, Kafe Kekinian, Kafe Klasik, Kafe Study, Kafe Outdoor
- Jumlah hasil pencarian ditampilkan secara dinamis
- Tap cafe card → masuk ke halaman Detail
- Tombol back tersedia saat dibuka dari beranda

### Tab 3 — Peta (MapScreen)
Peta interaktif menggunakan OpenStreetMap via `flutter_map`.

- Semua cafe ditampilkan sebagai marker berwarna di peta
- Tap marker → popup info singkat (nama, alamat, rating, harga)
- Tap popup → buka halaman Detail cafe
- Search bar di atas peta untuk filter marker langsung
- Tombol GPS (kanan bawah) → pindah tampilan ke lokasi user
- Marker user ditampilkan sebagai titik biru dengan efek glow

### Detail Cafe (DetailScreen)
Halaman lengkap satu cafe, dibuka dari beranda, daftar, atau peta.

- Foto (dari `cafe_photos`), nama, rating, kategori, jam buka, harga, alamat, kecamatan
- Daftar fasilitas yang tersedia: WiFi, AC, Parkir, Colokan, dll.
- **Tombol Navigasi** — membuka Google Maps dengan rute ke cafe (pakai `gmaps_url` jika ada, fallback ke koordinat)
- **Tombol Instagram** — membuka profil Instagram cafe di browser (ditampilkan hanya jika cafe punya Instagram)
- Daftar ulasan dari pengguna beserta rating bintang

---

## 3. Hubungan Aplikasi ke Web & Database

### Arsitektur Sistem

```
Flutter App  →  HTTP Request  →  Backend API  →  Query SQL  →  PostgreSQL
Flutter App  ←  JSON Response ←  Backend API  ←  Hasil Data ←  PostgreSQL
```

| Lapisan | Teknologi | Fungsi |
|---|---|---|
| Mobile App | Flutter (Dart) | Tampilan & interaksi pengguna |
| Backend / API | Node.js + Express | Jembatan antara app dan database |
| Database | PostgreSQL + PostGIS | Penyimpanan data cafe, user, ulasan, lokasi GIS |

Flutter **tidak pernah konek langsung ke PostgreSQL**. Semua data lewat REST API backend.

### Endpoint API yang Dipakai Aplikasi

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/cafes` | Ambil semua cafe |
| GET | `/api/cafes/:id` | Detail satu cafe |
| GET | `/api/cafes/nearby?lat=&lng=&radius=` | Cafe terdekat (PostGIS) |
| GET | `/api/cafes/recommended?limit=` | Cafe rekomendasi |
| GET | `/api/cafes/search?q=` | Pencarian cafe |
| GET | `/api/cafes/:id/reviews` | Ulasan cafe |
| POST | `/api/cafes` | Tambah cafe baru (perlu token) |
| POST | `/api/auth/register` | Daftar akun baru |
| POST | `/api/auth/login` | Login & dapat token JWT |

### Format Response JSON

```json
// Untuk list
{ "data": [ { "id": 1, "nama_cafe": "...", "latitude": 3.59, ... } ] }

// Untuk single item
{ "data": { "id": 1, "nama_cafe": "...", ... } }

// Untuk auth
{ "success": true, "token": "...", "user": { "id": 1, "username": "..." } }
```

> **Penting:** Field JSON dari backend harus sesuai dengan `CafeModel.fromJson()` di Flutter. Field kunci yang wajib ada: `id`, `nama_cafe`, `alamat`, `kecamatan`, `latitude`, `longitude`, `no_telepon`, `jam_buka`, `jam_tutup`, `deskripsi`, `rentang_harga`, `status`, `rating_avg`, `jumlah_review`, `photo_url`, `kategori`, `fasilitas`. Field opsional: `gmaps_url`, `instagram`.

### Tabel Database

| Tabel | Isi |
|---|---|
| `roles` | Role pengguna: admin dan user |
| `users` | Akun: username, email, password hash, relasi ke roles |
| `kecamatan` | 21 kecamatan di Kota Medan |
| `rentang_harga` | Label harga: murah, sedang, mahal |
| `fasilitas` | Daftar fasilitas: WiFi, AC, Parkir, Colokan, dll. |
| `cafes` | Data utama cafe: nama, alamat, lokasi (PostGIS), jam buka, status, instagram, gmaps_url |
| `cafe_fasilitas` | Relasi many-to-many cafe ↔ fasilitas |
| `categories` | Kategori cafe: Specialty Coffee, Kafe Kekinian, Kafe Klasik, dll. |
| `cafe_categories` | Relasi many-to-many cafe ↔ kategori |
| `cafe_photos` | Foto-foto cafe, satu foto ditandai sebagai thumbnail |
| `reviews` | Ulasan user: rating (1-5), komentar, satu user satu review per cafe |
| `rating_cafe` | VIEW siap pakai: rata-rata rating dan jumlah review per cafe |

---

## 4. Status Fitur Saat Ini

| Fitur | Status | Keterangan |
|---|---|---|
| Tampilan beranda & stats | ✅ Selesai | Menggunakan data dummy lokal |
| Peta interaktif OpenStreetMap | ✅ Selesai | Marker cafe, search, GPS |
| Daftar cafe + filter + search | ✅ Selesai | Real-time filter di Flutter |
| Detail cafe | ✅ Selesai | Info lengkap cafe |
| Navigasi ke Google Maps | ✅ Selesai | Pakai gmaps_url atau fallback koordinat |
| Tombol Instagram | ✅ Selesai | Buka profil Instagram di browser |
| Login & Register (offline) | ✅ Selesai | SharedPreferences, tanpa backend |
| Koneksi ke backend REST API | ⏳ Menunggu | ApiService sudah siap, BE belum live |
| Data real dari PostgreSQL | ⏳ Menunggu | Tergantung backend aktif |
| Tampil fasilitas di detail | ⏳ Menunggu | Perlu backend + tabel cafe_fasilitas |
| Navigasi turn-by-turn di app | 🔜 Rencana | Lihat BACKEND_GUIDE.md |
| Ulasan & rating dari user | 🔜 Rencana | Perlu autentikasi penuh |
| Fitur tambah cafe | 🔜 Rencana | Perlu backend + role admin |

---

## 5. Cara Menjalankan Aplikasi

**Prasyarat:**
- Flutter SDK 3.x terinstall
- Android Studio / VS Code dengan plugin Flutter & Dart
- Emulator Android atau device fisik
- Path project **tidak boleh mengandung spasi** (gunakan misal `C:\flutter_projects\sig_cafe`)

**Langkah:**

```bash
flutter pub get
flutter run
```

> Saat ini app berjalan dengan **data dummy** (`DummyDataService`). Tidak perlu backend untuk melihat tampilan. Untuk data real, lihat `BACKEND_GUIDE.md`.
