-- ============================================================
-- TUGAS PROYEK UAS SISTEM BASIS DATA
-- Nama  : Dika Umami
-- NIM   : 202512001
-- Tema  : Sistem Transaksi & Kasir UMKM - Toko Sembako Dika Dian
-- DBMS  : MySQL CLI / Terminal (Laragon)
-- ============================================================

DROP DATABASE IF EXISTS db_uas_202512001;
CREATE DATABASE db_uas_202512001;
USE db_uas_202512001;

-- 1. Tabel pelanggan
CREATE TABLE pelanggan (
    id_pelanggan VARCHAR(10) PRIMARY KEY,
    nama_pelanggan VARCHAR(100) NOT NULL,
    no_hp VARCHAR(15) UNIQUE,
    alamat VARCHAR(150) NOT NULL DEFAULT 'Bontang'
);

-- 2. Tabel kasir
CREATE TABLE kasir (
    id_kasir VARCHAR(10) PRIMARY KEY,
    nama_kasir VARCHAR(100) NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    shift VARCHAR(10) NOT NULL DEFAULT 'Pagi',
    CONSTRAINT chk_shift CHECK (shift IN ('Pagi', 'Siang', 'Malam'))
);

-- 3. Tabel produk
CREATE TABLE produk (
    id_produk VARCHAR(10) PRIMARY KEY,
    kode_barcode VARCHAR(20) UNIQUE NOT NULL,
    nama_produk VARCHAR(100) NOT NULL,
    kategori VARCHAR(30) NOT NULL,
    satuan VARCHAR(15) NOT NULL,
    harga_jual DECIMAL(12,2) NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    CONSTRAINT chk_harga_produk CHECK (harga_jual > 0),
    CONSTRAINT chk_stok_produk CHECK (stok >= 0)
);

-- 4. Tabel transaksi
CREATE TABLE transaksi (
    id_transaksi VARCHAR(15) PRIMARY KEY,
    tgl_transaksi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_pelanggan VARCHAR(10) NOT NULL,
    id_kasir VARCHAR(10) NOT NULL,
    metode_bayar VARCHAR(20) NOT NULL DEFAULT 'Tunai',
    total_bayar DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_metode_bayar CHECK (metode_bayar IN ('Tunai', 'QRIS', 'Transfer')),
    CONSTRAINT chk_total_bayar CHECK (total_bayar >= 0),
    CONSTRAINT fk_transaksi_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_transaksi_kasir FOREIGN KEY (id_kasir)
        REFERENCES kasir(id_kasir)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 5. Tabel detail_transaksi (Junction / Detail Table untuk memecah M:N)
CREATE TABLE detail_transaksi (
    id_detail INT AUTO_INCREMENT PRIMARY KEY,
    id_transaksi VARCHAR(15) NOT NULL,
    id_produk VARCHAR(10) NOT NULL,
    qty INT NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    CONSTRAINT chk_qty CHECK (qty > 0),
    CONSTRAINT chk_harga_satuan CHECK (harga_satuan > 0),
    CONSTRAINT chk_subtotal CHECK (subtotal = qty * harga_satuan),
    CONSTRAINT fk_detail_transaksi FOREIGN KEY (id_transaksi)
        REFERENCES transaksi(id_transaksi)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detail_produk FOREIGN KEY (id_produk)
        REFERENCES produk(id_produk)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ============================================================
-- PENGISIAN DATA DUMMY REALISTIS (DML - INSERT INTO)
-- ============================================================

-- Data pelanggan (7 baris)
INSERT INTO pelanggan (id_pelanggan, nama_pelanggan, no_hp, alamat) VALUES
('PLG001', 'Pelanggan Umum', NULL, 'Bontang Selatan'),
('PLG002', 'Bu Siti Aminah', '081254001122', 'Jl. Diponegoro RT 016 Berbas Pantai'),
('PLG003', 'Warung Barokah', '081347889900', 'Jl. Sultan Hasanuddin Berbas Tengah'),
('PLG004', 'Pak Hendra Saputra', '085246112233', 'Jl. Imam Bonjol Tanjung Laut'),
('PLG005', 'Bu Rina Marlina', '082155667788', 'Jl. Diponegoro RT 015 Berbas Pantai'),
('PLG006', 'Warung Maju Jaya', '081258990011', 'Jl. Pattimura Api-Api'),
('PLG007', 'Pak Rudi Hartono', '085349223344', 'Jl. Bhayangkara Bontang');

-- Data kasir (5 baris)
INSERT INTO kasir (id_kasir, nama_kasir, username, shift) VALUES
('KSR001', 'Dika Umami', 'dika_kasir', 'Pagi'),
('KSR002', 'Ummi Kulsum', 'ummi_owner', 'Siang'),
('KSR003', 'Dian Pratama', 'dian_kasir', 'Malam'),
('KSR004', 'Sari Wulandari', 'sari_kasir', 'Pagi'),
('KSR005', 'Rizal Fauzi', 'rizal_kasir', 'Siang');

-- Data produk (10 baris sembako realistis Toko Dika Dian)
INSERT INTO produk (id_produk, kode_barcode, nama_produk, kategori, satuan, harga_jual, stok) VALUES
('PRD001', '8991002100011', 'Minyak Goreng Bimoli 1L', 'Kebutuhan Dapur', 'Pouch', 19000.00, 45),
('PRD002', '8991002100028', 'Minyak Goreng Sedaap 1L', 'Kebutuhan Dapur', 'Pouch', 18000.00, 38),
('PRD003', '8991002100035', 'Mi Instan Sarimi Goreng Ayam Kecap', 'Makanan Instan', 'Bungkus', 3500.00, 120),
('PRD004', '8991002100042', 'Mi Instan Sedaap Goreng 91gr', 'Makanan Instan', 'Bungkus', 3500.00, 150),
('PRD005', '8991002100059', 'Susu Kental Manis Indomilk 370gr', 'Minuman & Susu', 'Kaleng', 13000.00, 30),
('PRD006', '8991002100066', 'Golda Coffee Dolce Latte 200ml', 'Minuman', 'Botol', 4000.00, 60),
('PRD007', '8991002100073', 'Air Mineral Pristine 600ml', 'Minuman', 'Botol', 4500.00, 48),
('PRD008', '8991002100080', 'Torabika Creamy Latte', 'Minuman', 'Renceng', 17500.00, 25),
('PRD009', '8991002100097', 'Gula Pasir Gulaku 1kg', 'Kebutuhan Dapur', 'Kg', 18500.00, 40),
('PRD010', '8991002100103', 'Beras Lahap 5kg', 'Sembako Utama', 'Sak', 78000.00, 20);

-- Data transaksi (8 baris)
INSERT INTO transaksi (id_transaksi, tgl_transaksi, id_pelanggan, id_kasir, metode_bayar, total_bayar) VALUES
('TRX20261220001', '2026-12-20 08:15:00', 'PLG002', 'KSR001', 'Tunai', 115000.00),
('TRX20261220002', '2026-12-20 10:30:00', 'PLG001', 'KSR001', 'QRIS', 27000.00),
('TRX20261221001', '2026-12-21 09:00:00', 'PLG003', 'KSR004', 'Transfer', 202000.00),
('TRX20261221002', '2026-12-21 14:20:00', 'PLG004', 'KSR002', 'Tunai', 96500.00),
('TRX20261222001', '2026-12-22 11:45:00', 'PLG005', 'KSR002', 'QRIS', 53000.00),
('TRX20261222002', '2026-12-22 19:10:00', 'PLG006', 'KSR003', 'Transfer', 188500.00),
('TRX20261223001', '2026-12-23 08:50:00', 'PLG007', 'KSR001', 'Tunai', 112500.00),
('TRX20261223002', '2026-12-23 16:05:00', 'PLG001', 'KSR005', 'Tunai', 26000.00);

-- Data detail_transaksi (15 baris rincian item)
INSERT INTO detail_transaksi (id_transaksi, id_produk, qty, harga_satuan, subtotal) VALUES
('TRX20261220001', 'PRD010', 1, 78000.00, 78000.00),
('TRX20261220001', 'PRD009', 2, 18500.00, 37000.00),
('TRX20261220002', 'PRD001', 1, 19000.00, 19000.00),
('TRX20261220002', 'PRD006', 2, 4000.00, 8000.00),
('TRX20261221001', 'PRD001', 5, 19000.00, 95000.00),
('TRX20261221001', 'PRD003', 10, 3500.00, 35000.00),
('TRX20261221001', 'PRD002', 4, 18000.00, 72000.00),
('TRX20261221002', 'PRD010', 1, 78000.00, 78000.00),
('TRX20261221002', 'PRD009', 1, 18500.00, 18500.00),
('TRX20261222001', 'PRD008', 2, 17500.00, 35000.00),
('TRX20261222001', 'PRD007', 4, 4500.00, 18000.00),
('TRX20261222002', 'PRD010', 2, 78000.00, 156000.00),
('TRX20261222002', 'PRD005', 2, 13000.00, 26000.00),
('TRX20261223001', 'PRD001', 3, 19000.00, 57000.00),
('TRX20261223001', 'PRD009', 3, 18500.00, 55500.00),
('TRX20261223002', 'PRD005', 2, 13000.00, 26000.00);