-- ============================================================
--  AnimeVerse — Skema Database (MySQL / MariaDB)
--  Cocok untuk XAMPP, Laragon, atau phpMyAdmin.
--  Cara pakai:
--    1) Buka phpMyAdmin / MySQL CLI
--    2) Jalankan/import seluruh file ini
-- ============================================================

CREATE DATABASE IF NOT EXISTS animeverse
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE animeverse;

-- ------------------------------------------------------------
--  Tabel: users  (akun + autentikasi)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  nama        VARCHAR(100)  NOT NULL,
  email       VARCHAR(150)  NOT NULL UNIQUE,
  password    VARCHAR(255)  NOT NULL,                 -- hasil hash bcrypt, BUKAN teks asli
  role        ENUM('user','admin') NOT NULL DEFAULT 'user',
  created_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
--  Tabel: watchlist  (anime yang disimpan tiap user)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS watchlist (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  user_id      INT           NOT NULL,
  anime_id     INT           NOT NULL,                -- id anime dari AniList
  title        VARCHAR(255)  NOT NULL,
  cover_image  VARCHAR(500),
  score        INT,
  genres       VARCHAR(255),                          -- dipisah koma, mis. "Action,Adventure"
  added_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_watchlist_user_anime (user_id, anime_id),   -- cegah duplikat
  CONSTRAINT fk_watchlist_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
);

-- ------------------------------------------------------------
--  Tabel: history  (riwayat anime yang dibuka tiap user)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS history (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  user_id      INT           NOT NULL,
  anime_id     INT           NOT NULL,
  title        VARCHAR(255)  NOT NULL,
  cover_image  VARCHAR(500),
  score        INT,
  viewed_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_history_user_anime (user_id, anime_id),
  CONSTRAINT fk_history_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
);

-- ------------------------------------------------------------
--  Tabel: messages  (pesan dari form kontak — untuk dashboard admin)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS messages (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  nama        VARCHAR(100)  NOT NULL,
  email       VARCHAR(150)  NOT NULL,
  pesan       TEXT          NOT NULL,
  is_read     TINYINT(1)    NOT NULL DEFAULT 0,        -- 0 = belum dibaca, 1 = sudah
  created_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  CATATAN
-- ============================================================
-- 1) Daftarlah dulu lewat aplikasi (password akan otomatis di-hash),
--    lalu jadikan akunmu admin dengan perintah berikut:
--
--      UPDATE users SET role = 'admin' WHERE email = 'emailkamu@contoh.com';
--
-- 2) Saat menyimpan riwayat berulang, backend sebaiknya memakai:
--      INSERT INTO history (...) VALUES (...)
--      ON DUPLICATE KEY UPDATE viewed_at = CURRENT_TIMESTAMP;
--    supaya anime yang sama tidak ganda, hanya waktunya diperbarui.
