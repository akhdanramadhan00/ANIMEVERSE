# AnimeVerse — Fullstack (User + Admin)

Website anime dengan autentikasi sungguhan. Terdiri dari tiga bagian:

```
animeverse-fullstack/
├── database.sql      Skema database (MySQL/MariaDB)
├── frontend/         Website (user + halaman admin)
└── backend/          API Node + Express (auth + admin)
```

Arsitektur: frontend (statis) memanggil backend lewat REST API; backend menyimpan
data di MySQL. Login user & admin memakai form yang sama — hanya akun ber-role
`admin` yang bisa membuka panel admin.

---

## Langkah menjalankan

### 1. Siapkan database
Jalankan/import `database.sql` lewat phpMyAdmin (XAMPP/Laragon) atau MySQL CLI.
Ini membuat database `animeverse` beserta tabelnya.

### 2. Jalankan backend
```
cd backend
copy .env.example .env      (Windows)   |   cp .env.example .env   (Mac/Linux)
```
Buka `.env`, sesuaikan `DB_USER`/`DB_PASSWORD` dengan MySQL-mu, lalu:
```
npm install
npm start
```
Backend berjalan di http://localhost:4000

### 3. Buka frontend
Jalankan lewat server statis kecil supaya `fetch` lancar:
```
cd frontend
python -m http.server 5500
```
Buka http://localhost:5500

> Backend harus tetap berjalan selama memakai website.

---

## Cara membuat admin

1. Daftar akun biasa lewat halaman **Masuk → Daftar** (sandi otomatis di-hash).
2. Jadikan akun itu admin lewat MySQL:
   ```sql
   UPDATE users SET role = 'admin' WHERE email = 'emailkamu@contoh.com';
   ```
3. Login lagi dengan email tersebut → menu **Panel Admin** akan muncul di sidebar.

---

## Fitur panel admin

- Statistik ringkas (total pengguna, admin, item watchlist, pesan belum dibaca).
- Manajemen pengguna: **edit** (nama, email, role) dan **hapus** akun.
- Pesan masuk dari form kontak: tandai dibaca / hapus.

Akses panel diverifikasi di sisi server: endpoint `/api/admin/*` menolak siapa pun
yang bukan admin, jadi tidak bisa ditembus hanya dari sisi browser.

---

## Keamanan yang diterapkan

- Kata sandi disimpan sebagai hash **bcrypt**, bukan teks asli.
- Login menghasilkan token **JWT** yang dikirim di header `Authorization` tiap permintaan.
- Middleware memverifikasi token; untuk rute admin, role dicek ulang dari database.

## Catatan

- Watchlist & riwayat kini tersimpan di **database** saat user login (tersinkron
  per akun lewat backend). Pengunjung yang belum login tetap memakai localStorage.
- Ganti `WA_NUMBER` di `frontend/kontak.html` dengan nomor WhatsApp tujuanmu.
- Ganti `JWT_SECRET` di `backend/.env` dengan kalimat acak yang panjang.
