# KopiMap — Backend Guide
### Panduan Setup Backend & API untuk Developer
> Node.js + Express + PostgreSQL + PostGIS

---

## 1. Gambaran Backend

Backend KopiMap adalah REST API yang berfungsi sebagai **jembatan** antara aplikasi Flutter dan database PostgreSQL. Flutter tidak bisa konek langsung ke PostgreSQL — semua data harus lewat API ini.

**Teknologi yang digunakan:**
- Runtime: Node.js (v18+)
- Framework: Express.js
- Database driver: `node-postgres` (pg)
- Database: PostgreSQL 15 + ekstensi PostGIS
- Autentikasi: JWT (`jsonwebtoken`) + `bcrypt` untuk hash password

---

## 2. Skema Database PostgreSQL

### Setup Awal

```sql
CREATE DATABASE db_cafe_medan;
\c db_cafe_medan
CREATE EXTENSION IF NOT EXISTS postgis;
```

---

### Tabel `roles`

```sql
CREATE TABLE roles (
    id   SERIAL PRIMARY KEY,
    nama VARCHAR(20) NOT NULL UNIQUE  -- 'admin', 'user'
);
INSERT INTO roles (nama) VALUES ('admin'), ('user');
```

---

### Tabel `users`

```sql
CREATE TABLE users (
    id         SERIAL PRIMARY KEY,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    email      VARCHAR(100) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    role_id    INT          NOT NULL DEFAULT 2 REFERENCES roles(id),
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

### Tabel `kecamatan`

```sql
CREATE TABLE kecamatan (
    id   SERIAL PRIMARY KEY,
    nama VARCHAR(50) NOT NULL UNIQUE
);
INSERT INTO kecamatan (nama) VALUES
    ('Medan Kota'), ('Medan Baru'), ('Medan Petisah'),
    ('Medan Barat'), ('Medan Timur'), ('Medan Perjuangan'),
    ('Medan Tembung'), ('Medan Deli'), ('Medan Labuhan'),
    ('Medan Marelan'), ('Medan Belawan'), ('Medan Helvetia'),
    ('Medan Sunggal'), ('Medan Selayang'), ('Medan Tuntungan'),
    ('Medan Johor'), ('Medan Amplas'), ('Medan Denai'),
    ('Medan Area'), ('Medan Polonia'), ('Medan Maimun');
```

---

### Tabel `rentang_harga`

```sql
CREATE TABLE rentang_harga (
    id    SERIAL PRIMARY KEY,
    label VARCHAR(10) NOT NULL UNIQUE
);
INSERT INTO rentang_harga (label) VALUES ('murah'), ('sedang'), ('mahal');
```

---

### Tabel `fasilitas`

```sql
CREATE TABLE fasilitas (
    id   SERIAL PRIMARY KEY,
    nama VARCHAR(50) NOT NULL UNIQUE
);
INSERT INTO fasilitas (nama) VALUES
    ('WiFi'), ('AC'), ('Parkir'), ('Colokan'),
    ('Toilet'), ('Musholla'), ('Live Music'), ('Outdoor Area');
```

---

### Tabel `cafes` (utama)

```sql
CREATE TABLE cafes (
    id               SERIAL PRIMARY KEY,
    nama_cafe        VARCHAR(100) NOT NULL,
    alamat           TEXT         NOT NULL,
    kecamatan_id     INT          NOT NULL REFERENCES kecamatan(id),
    lokasi           GEOGRAPHY(POINT, 4326) NOT NULL,
    no_telepon       VARCHAR(15)  NOT NULL,
    jam_buka         TIME         NOT NULL,
    jam_tutup        TIME         NOT NULL,
    deskripsi        TEXT         NOT NULL,
    rentang_harga_id INT          NOT NULL REFERENCES rentang_harga(id),
    status           VARCHAR(10)  NOT NULL DEFAULT 'pending'
                         CHECK (status IN ('aktif', 'tutup', 'pending')),
    added_by         INT          NOT NULL REFERENCES users(id),
    created_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_cafes_lokasi ON cafes USING GIST(lokasi);
```

**Tambahkan kolom Instagram dan Google Maps URL setelah tabel dibuat:**

```sql
ALTER TABLE cafes ADD COLUMN instagram VARCHAR(100);
ALTER TABLE cafes ADD COLUMN gmaps_url  TEXT;
```

> Kedua kolom ini `NULL`-able — tidak semua cafe wajib punya Instagram atau link Google Maps. Jika `gmaps_url` tersedia, Flutter akan pakai itu untuk navigasi. Jika tidak ada, Flutter fallback ke koordinat `latitude`/`longitude`.

> **Cara insert koordinat:**
> ```sql
> INSERT INTO cafes (nama_cafe, lokasi, ...)
> VALUES ('Nama Cafe', ST_SetSRID(ST_MakePoint(98.6722, 3.5952), 4326), ...);
> -- ST_MakePoint(longitude, latitude) -- longitude dulu!
> ```

---

### Tabel `cafe_fasilitas`

```sql
CREATE TABLE cafe_fasilitas (
    cafe_id      INT NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    fasilitas_id INT NOT NULL REFERENCES fasilitas(id) ON DELETE CASCADE,
    PRIMARY KEY (cafe_id, fasilitas_id)
);
```

---

### Tabel `categories` dan `cafe_categories`

```sql
CREATE TABLE categories (
    id            SERIAL PRIMARY KEY,
    nama_kategori VARCHAR(50) NOT NULL UNIQUE
);
INSERT INTO categories (nama_kategori) VALUES
    ('Specialty Coffee'), ('Kafe Kekinian'),
    ('Kafe Klasik'), ('Kafe Study'), ('Kafe Outdoor');

CREATE TABLE cafe_categories (
    cafe_id     INT NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    category_id INT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (cafe_id, category_id)
);
```

---

### Tabel `cafe_photos`

```sql
CREATE TABLE cafe_photos (
    id           SERIAL PRIMARY KEY,
    cafe_id      INT       NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    url_foto     TEXT      NOT NULL,
    is_thumbnail BOOLEAN   NOT NULL DEFAULT FALSE,
    uploaded_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

### Tabel `reviews`

```sql
CREATE TABLE reviews (
    id         SERIAL PRIMARY KEY,
    cafe_id    INT       NOT NULL REFERENCES cafes(id) ON DELETE CASCADE,
    user_id    INT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating     INT       NOT NULL CHECK (rating BETWEEN 1 AND 5),
    komentar   TEXT      NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (cafe_id, user_id)
);
```

---

### VIEW `rating_cafe`

```sql
CREATE VIEW rating_cafe AS
SELECT
    c.id        AS cafe_id,
    c.nama_cafe,
    COUNT(r.id)                      AS jumlah_review,
    ROUND(AVG(r.rating)::numeric, 2) AS rating_avg
FROM cafes c
LEFT JOIN reviews r ON r.cafe_id = c.id
GROUP BY c.id, c.nama_cafe;
```

---

### Diagram Relasi Antar Tabel

```
roles
  |
users ──────────── cafes ──── cafe_fasilitas ──── fasilitas
                     |
          +----------+----------+
          |          |          |
    cafe_photos  cafe_categories  reviews
                      |
                  categories
```

---

## 3. Struktur Folder Backend

```
backend/
  ├── server.js           <- entry point, jalankan ini
  ├── .env                <- konfigurasi (DB, JWT secret, PORT)
  ├── db/
  │   └── index.js        <- koneksi pool ke PostgreSQL
  ├── routes/
  │   ├── cafes.js        <- semua endpoint /api/cafes/*
  │   └── auth.js         <- /api/auth/register & /api/auth/login
  └── middleware/
      └── auth.js         <- verifikasi JWT token
```

---

## 4. File Konfigurasi

### .env

```env
PORT=3000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=db_cafe_medan
DB_USER=postgres
DB_PASS=password_kamu
JWT_SECRET=rahasia_jwt_ganti_dengan_string_acak_panjang
```

### db/index.js

```js
const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  host:     process.env.DB_HOST,
  port:     process.env.DB_PORT,
  database: process.env.DB_NAME,
  user:     process.env.DB_USER,
  password: process.env.DB_PASS,
});

module.exports = pool;
```

---

## 5. Endpoint /api/cafes

### GET /api/cafes — Semua Cafe

```js
router.get('/', async (req, res) => {
  const { rows } = await pool.query(`
    SELECT
      c.id, c.nama_cafe, c.alamat,
      k.nama                              AS kecamatan,
      ST_Y(c.lokasi::geometry)            AS latitude,
      ST_X(c.lokasi::geometry)            AS longitude,
      c.no_telepon, c.jam_buka, c.jam_tutup, c.deskripsi,
      c.instagram, c.gmaps_url,
      rh.label                            AS rentang_harga,
      c.status,
      rc.rating_avg, rc.jumlah_review,
      (SELECT url_foto FROM cafe_photos
       WHERE cafe_id = c.id AND is_thumbnail = TRUE LIMIT 1) AS photo_url,
      STRING_AGG(DISTINCT cat.nama_kategori, ', ') AS kategori,
      STRING_AGG(DISTINCT f.nama, ', ')            AS fasilitas
    FROM cafes c
    JOIN kecamatan      k   ON k.id       = c.kecamatan_id
    JOIN rentang_harga  rh  ON rh.id      = c.rentang_harga_id
    JOIN rating_cafe    rc  ON rc.cafe_id = c.id
    LEFT JOIN cafe_categories cc  ON cc.cafe_id    = c.id
    LEFT JOIN categories      cat ON cat.id        = cc.category_id
    LEFT JOIN cafe_fasilitas  cf  ON cf.cafe_id    = c.id
    LEFT JOIN fasilitas       f   ON f.id          = cf.fasilitas_id
    WHERE c.status = 'aktif'
    GROUP BY c.id, k.nama, rh.label, rc.rating_avg, rc.jumlah_review
    ORDER BY rc.rating_avg DESC NULLS LAST
  `);
  res.json({ data: rows });
});
```

---

### GET /api/cafes/nearby — Cafe Terdekat (PostGIS)

```js
router.get('/nearby', async (req, res) => {
  const { lat, lng, radius = 5, limit = 8 } = req.query;
  const { rows } = await pool.query(`
    SELECT
      c.id, c.nama_cafe, c.alamat,
      k.nama                              AS kecamatan,
      ST_Y(c.lokasi::geometry)            AS latitude,
      ST_X(c.lokasi::geometry)            AS longitude,
      c.instagram, c.gmaps_url,
      rh.label                            AS rentang_harga,
      rc.rating_avg, rc.jumlah_review,
      ST_Distance(
        c.lokasi::geography,
        ST_SetSRID(ST_MakePoint($2, $1), 4326)::geography
      ) / 1000.0                          AS distance_km,
      (SELECT url_foto FROM cafe_photos
       WHERE cafe_id = c.id AND is_thumbnail = TRUE LIMIT 1) AS photo_url
    FROM cafes c
    JOIN kecamatan     k  ON k.id       = c.kecamatan_id
    JOIN rentang_harga rh ON rh.id      = c.rentang_harga_id
    JOIN rating_cafe   rc ON rc.cafe_id = c.id
    WHERE c.status = 'aktif'
      AND ST_DWithin(
        c.lokasi::geography,
        ST_SetSRID(ST_MakePoint($2, $1), 4326)::geography,
        $3 * 1000
      )
    ORDER BY distance_km ASC
    LIMIT $4
  `, [lat, lng, radius, limit]);
  res.json({ data: rows });
});
```

> `$1=lat`, `$2=lng`. `ST_MakePoint` selalu longitude dulu baru latitude. Radius km dikonversi ke meter (`* 1000`).

---

### GET /api/cafes/search — Pencarian

```js
router.get('/search', async (req, res) => {
  const q = `%${(req.query.q || '').toLowerCase()}%`;
  const { rows } = await pool.query(`
    SELECT
      c.id, c.nama_cafe, c.alamat,
      k.nama                          AS kecamatan,
      ST_Y(c.lokasi::geometry)        AS latitude,
      ST_X(c.lokasi::geometry)        AS longitude,
      c.instagram, c.gmaps_url,
      rh.label                        AS rentang_harga,
      rc.rating_avg, rc.jumlah_review,
      (SELECT url_foto FROM cafe_photos
       WHERE cafe_id = c.id AND is_thumbnail = TRUE LIMIT 1) AS photo_url
    FROM cafes c
    JOIN kecamatan     k  ON k.id       = c.kecamatan_id
    JOIN rentang_harga rh ON rh.id      = c.rentang_harga_id
    JOIN rating_cafe   rc ON rc.cafe_id = c.id
    WHERE c.status = 'aktif' AND (
      LOWER(c.nama_cafe) LIKE $1 OR
      LOWER(c.alamat)    LIKE $1 OR
      LOWER(k.nama)      LIKE $1
    )
    ORDER BY c.nama_cafe ASC
  `, [q]);
  res.json({ data: rows });
});
```

---

### GET /api/cafes/:id — Detail Satu Cafe

```js
router.get('/:id', async (req, res) => {
  const { rows } = await pool.query(`
    SELECT
      c.id, c.nama_cafe, c.alamat,
      k.nama                          AS kecamatan,
      ST_Y(c.lokasi::geometry)        AS latitude,
      ST_X(c.lokasi::geometry)        AS longitude,
      c.no_telepon, c.jam_buka, c.jam_tutup, c.deskripsi,
      c.instagram, c.gmaps_url,
      rh.label                        AS rentang_harga,
      c.status, c.created_at,
      rc.rating_avg, rc.jumlah_review,
      COALESCE(
        JSON_AGG(DISTINCT JSONB_BUILD_OBJECT(
          'url', cp.url_foto,
          'is_thumbnail', cp.is_thumbnail
        )) FILTER (WHERE cp.id IS NOT NULL), '[]'
      ) AS photos,
      COALESCE(
        JSON_AGG(DISTINCT cat.nama_kategori)
        FILTER (WHERE cat.id IS NOT NULL), '[]'
      ) AS kategori,
      COALESCE(
        JSON_AGG(DISTINCT f.nama)
        FILTER (WHERE f.id IS NOT NULL), '[]'
      ) AS fasilitas
    FROM cafes c
    JOIN kecamatan     k  ON k.id       = c.kecamatan_id
    JOIN rentang_harga rh ON rh.id      = c.rentang_harga_id
    JOIN rating_cafe   rc ON rc.cafe_id = c.id
    LEFT JOIN cafe_photos     cp  ON cp.cafe_id    = c.id
    LEFT JOIN cafe_categories cc  ON cc.cafe_id    = c.id
    LEFT JOIN categories      cat ON cat.id        = cc.category_id
    LEFT JOIN cafe_fasilitas  cf  ON cf.cafe_id    = c.id
    LEFT JOIN fasilitas       f   ON f.id          = cf.fasilitas_id
    WHERE c.id = $1
    GROUP BY c.id, k.nama, rh.label, rc.rating_avg, rc.jumlah_review
  `, [req.params.id]);

  if (!rows.length) return res.status(404).json({ message: 'Cafe tidak ditemukan' });
  res.json({ data: rows[0] });
});
```

---

### GET /api/cafes/:id/reviews — Ulasan Cafe

```js
router.get('/:id/reviews', async (req, res) => {
  const { rows } = await pool.query(`
    SELECT
      r.id, r.rating, r.komentar, r.created_at,
      u.username
    FROM reviews r
    JOIN users u ON u.id = r.user_id
    WHERE r.cafe_id = $1
    ORDER BY r.created_at DESC
  `, [req.params.id]);
  res.json({ data: rows });
});
```

---

## 6. Endpoint /api/auth

### POST /api/auth/register

```js
const bcrypt = require('bcrypt');

router.post('/register', async (req, res) => {
  try {
    const { username, email, password } = req.body;
    const hash = await bcrypt.hash(password, 10);
    await pool.query(
      `INSERT INTO users(username, email, password, role_id)
       VALUES($1, $2, $3, 2)`,
      [username, email.toLowerCase(), hash]
    );
    res.json({ success: true, message: 'Registrasi berhasil' });
  } catch (err) {
    if (err.code === '23505') {
      res.status(400).json({ success: false, message: 'Email atau username sudah terdaftar' });
    } else {
      res.status(500).json({ success: false, message: 'Terjadi kesalahan server' });
    }
  }
});
```

### POST /api/auth/login

```js
const jwt = require('jsonwebtoken');

router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const { rows } = await pool.query(`
      SELECT u.*, r.nama AS role_nama
      FROM users u
      JOIN roles r ON r.id = u.role_id
      WHERE u.email = $1
    `, [email.toLowerCase()]);

    const user = rows[0];
    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ success: false, message: 'Email atau password salah' });
    }

    const token = jwt.sign(
      { id: user.id, role: user.role_nama },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );
    res.json({
      success: true,
      token,
      user: { id: user.id, username: user.username, role: user.role_nama }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Terjadi kesalahan server' });
  }
});
```

---

## 7. Menghubungkan ke Flutter

### Ubah Base URL di ApiService

Buka `lib/services/api_service.dart`:

```dart
// Emulator Android (server di PC yang sama):
static const String _baseUrl = 'http://10.0.2.2:3000/api';

// Device fisik (ganti dengan IP komputer kamu di WiFi yang sama):
static const String _baseUrl = 'http://192.168.1.XXX:3000/api';

// Production:
static const String _baseUrl = 'https://api.kopimap.com/api';
```

### Switch dari Dummy ke API Real

Di `lib/services/cafe_provider.dart`:

```dart
// Sebelum (dummy):
final DummyDataService _service = DummyDataService();

// Sesudah (API real):
final ApiService _service = ApiService();
```

### Sesuaikan CafeModel.fromJson()

```dart
factory CafeModel.fromJson(Map<String, dynamic> json) => CafeModel(
  id:           json['id'],
  name:         json['nama_cafe'],
  address:      json['alamat'],
  district:     json['kecamatan'],
  latitude:     double.parse(json['latitude'].toString()),
  longitude:    double.parse(json['longitude'].toString()),
  phone:        json['no_telepon'],
  openTime:     json['jam_buka'],
  closeTime:    json['jam_tutup'],
  description:  json['deskripsi'],
  priceLabel:   json['rentang_harga'],
  status:       json['status'],
  avgRating:    double.parse((json['rating_avg'] ?? '0').toString()),
  reviewCount:  int.parse((json['jumlah_review'] ?? '0').toString()),
  photoUrl:     json['photo_url'],
  categoryName: json['kategori'] ?? '',
  facilities:   json['fasilitas'] ?? '',
  instagram:    json['instagram'],    // nullable
  gmapsUrl:     json['gmaps_url'],    // nullable
);
```

### Checklist Koneksi

- Server backend sudah jalan (`node server.js`)
- PostgreSQL aktif dan database `db_cafe_medan` sudah ada
- Kolom `instagram` dan `gmaps_url` sudah di-ALTER ke tabel `cafes`
- Port 3000 tidak diblokir firewall
- HP dan laptop di jaringan WiFi yang sama (device fisik)
- Windows: tambahkan exception port 3000 di Windows Firewall

---

## 8. Rencana Pengembangan Selanjutnya

### A. Navigasi Turn-by-Turn di Detail Cafe (Prioritas Utama)

**Fase 1 — mudah:** Tampilkan estimasi jarak dan waktu tempuh di dalam app sebelum user tap navigasi. Hitung dari koordinat cafe vs posisi GPS user menggunakan `geolocator` yang sudah terpasang.

**Fase 2 — menengah:** Tampilkan polyline rute di MapScreen menggunakan OSRM API (gratis, tanpa API key):

```
GET http://router.project-osrm.org/route/v1/driving/
    {lng_user},{lat_user};{lng_cafe},{lat_cafe}?overview=full&geometries=geojson
```

**Fase 3 — lanjut:** Animasi marker user bergerak mengikuti GPS real-time di dalam peta app.

Package tambahan:
```yaml
flutter_polyline_points: ^2.0.0
```

### B. Sistem Ulasan & Rating dari User

- Form tulis ulasan di DetailScreen (perlu login)
- Endpoint `POST /api/cafes/:id/reviews`
- Constraint `UNIQUE (cafe_id, user_id)` sudah ada — satu user tidak bisa review dua kali
- VIEW `rating_cafe` otomatis menghitung ulang rata-rata setiap kali diquery

### C. Fitur Tambah Cafe

- Form tambah cafe: nama, alamat, tap-to-pin lokasi di peta, pilih fasilitas, pilih kategori, isi link Instagram dan Google Maps (opsional)
- Upload foto ke server, simpan ke `cafe_photos` (`is_thumbnail = TRUE` untuk foto utama)
- Status cafe baru otomatis = `pending`, perlu disetujui admin sebelum tampil

### D. Filter & Sorting Lanjutan

- Filter "Buka Sekarang" berdasarkan `jam_buka` dan `jam_tutup` vs jam saat ini
- Filter fasilitas: WiFi, AC, Parkir, dll. (query ke tabel `cafe_fasilitas`)
- Filter rentang harga: murah / sedang / mahal
- Sort: terdekat, rating tertinggi, terbaru ditambahkan, paling banyak diulas

### E. Halaman Profil & Favorit User

- Tambah tabel: `CREATE TABLE favorites(user_id INT, cafe_id INT, PRIMARY KEY(user_id, cafe_id));`
- Riwayat ulasan yang pernah ditulis user
- Tampilkan menu admin khusus jika `role_nama = 'admin'`

### F. Dashboard Web Admin

- Approve / reject cafe berstatus `pending`
- Edit data cafe termasuk drag lokasi di peta, isi/ubah link Instagram dan Google Maps
- Import data cafe massal dari file CSV/Excel
- Statistik: cafe terpopuler, kecamatan dengan cafe terbanyak

> Semua pengembangan menggunakan database `db_cafe_medan` yang sama. Cukup tambahkan endpoint dan tabel baru — tidak perlu membuat sistem baru dari awal.

---

## 9. Checklist Sebelum Deploy ke Produksi

- [ ] Ganti `JWT_SECRET` di `.env` dengan string acak yang panjang dan aman
- [ ] Aktifkan HTTPS (Nginx + Let's Encrypt)
- [ ] Tambahkan rate limiting di Express (`express-rate-limit`)
- [ ] Aktifkan CORS hanya untuk domain yang diizinkan
- [ ] Ubah `_baseUrl` Flutter ke domain produksi (`https://`)
- [ ] Hapus `android:usesCleartextTraffic="true"` dari AndroidManifest
- [ ] Setup backup otomatis PostgreSQL
- [ ] Semua cafe baru wajib di-review admin sebelum status diubah ke `aktif`
