-- =====================================================================
-- Data Awal Proyek Perpustakaan AHD (kondisi Pertemuan 5)
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon)
--
-- Berkas ini disusun pada Pertemuan 8 (UTS Proyek Tahap 1). Sampai P06,
-- 10 baris per tabel hasil P05 hanya tersimpan di basis data perpus_009
-- (berasal dari dump phpMyAdmin perpus_009(1).sql), sehingga basis data
-- belum dapat dibangun ulang dari nol hanya dengan skrip di repositori.
-- Isinya disalin dari perpus_009 (baris id 1-10 setiap tabel) dan
-- dimasukkan melalui trigger P05, bukan dengan menonaktifkan validasi:
--   * status eksemplar, status detail, dan status transaksi dihasilkan
--     trigger peminjaman/pengembalian;
--   * jumlah_denda dihitung trg_denda_hitung (hari terlambat x Rp1.000);
--     denda bernilai 0 otomatis berstatus lunas.
-- Hasil akhirnya sama dengan isi perpus_009 sebelum P06.
--
-- Urutan instalasi: p05_ddl -> p05_data_awal (berkas ini) -> p06_data
-- Skrip dapat dijalankan ulang (INSERT IGNORE / WHERE NOT EXISTS).
-- =====================================================================

USE perpus_009;
SET NAMES utf8mb4;

-- 1. DATA INDUK
INSERT IGNORE INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('p01', 'Jokowi',         'admin'),
  ('p02', 'Prabowo',        'pustakawan'),
  ('p03', 'Sari Wulandari', 'petugas'),
  ('p04', 'Doni Kurnia',    'pustakawan'),
  ('p05', 'Rina Amelia',    'petugas'),
  ('p06', 'Agus Setiawan',  'petugas'),
  ('p07', 'Maya Putri',     'pustakawan'),
  ('p08', 'Fajar Hidayat',  'petugas'),
  ('p09', 'Nadia Safitri',  'petugas'),
  ('p10', 'Rizal Maulana',  'admin');

INSERT IGNORE INTO anggota
  (no_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota)
VALUES
  ('AGT001', 'Andi Saputra',    'Jl. Melati No. 1, Metro',      '081234560001', '2026-01-05', 'aktif'),
  ('AGT002', 'Budi Santoso',    'Jl. Mawar No. 2, Metro',       '081234560002', '2026-01-06', 'aktif'),
  ('AGT003', 'Citra Lestari',   'Jl. Kenanga No. 3, Metro',     '081234560003', '2026-01-07', 'aktif'),
  ('AGT004', 'Dewi Anggraini',  'Jl. Dahlia No. 4, Metro',      '081234560004', '2026-01-08', 'aktif'),
  ('AGT005', 'Eko Prasetyo',    'Jl. Teratai No. 5, Metro',     '081234560005', '2026-01-09', 'aktif'),
  ('AGT006', 'Fitri Handayani', 'Jl. Anggrek No. 6, Metro',     '081234560006', '2026-01-10', 'aktif'),
  ('AGT007', 'Gilang Ramadhan', 'Jl. Cempaka No. 7, Metro',     '081234560007', '2026-01-11', 'aktif'),
  ('AGT008', 'Hana Permata',    'Jl. Flamboyan No. 8, Metro',   '081234560008', '2026-01-12', 'aktif'),
  ('AGT009', 'Indra Kurniawan', 'Jl. Pala No. 9, Metro',        '081234560009', '2026-01-13', 'aktif'),
  ('AGT010', 'Jihan Aprilia',   'Jl. Nusa Indah No. 10, Metro', '081234560010', '2026-01-14', 'aktif');

INSERT IGNORE INTO buku
  (kode_buku, isbn_buku, judul_buku, penulis_buku, penerbit_buku, tahun_terbit_buku, kategori_buku)
VALUES
  ('BUK-001', '9786020010001', 'Dasar-Dasar Pemrograman',         'Rina Puspita',     'Informatika Press', 2022, 'Pemrograman'),
  ('BUK-002', '9786020010002', 'Belajar PHP untuk Pemula',        'Agus Setiawan',    'Media Komputindo',  2023, 'Pemrograman'),
  ('BUK-003', '9786020010003', 'Basis Data MySQL',                'Dian Pratama',     'Andi Publisher',    2021, 'Basis Data'),
  ('BUK-004', '9786020010004', 'Algoritma dan Struktur Data',     'Bambang Wijaya',   'Informatika Press', 2020, 'Algoritma'),
  ('BUK-005', '9786020010005', 'Jaringan Komputer',               'Nadia Putri',      'Elex Media',        2022, 'Jaringan'),
  ('BUK-006', '9786020010006', 'Sistem Operasi Modern',           'Fajar Nugroho',    'Andi Publisher',    2021, 'Sistem Operasi'),
  ('BUK-007', '9786020010007', 'Pengantar Kecerdasan Buatan',     'Maya Lestari',     'Media Komputindo',  2024, 'Kecerdasan Buatan'),
  ('BUK-008', '9786020010008', 'Pengembangan Web',                'Rizki Firmansyah', 'Informatika Press', 2023, 'Web'),
  ('BUK-009', '9786020010009', 'Rekayasa Perangkat Lunak',        'Siti Rahmawati',   'Andi Publisher',    2022, 'RPL'),
  ('BUK-010', '9786020010010', 'Analisis dan Perancangan Sistem', 'Hendra Saputra',   'Elex Media',        2020, 'Analisis Sistem');

-- Satu eksemplar per judul. Semua dimulai 'baik' + 'tersedia';
-- kondisi rusak EKS004/EKS008 diisi trigger saat pengembalian.
INSERT IGNORE INTO eksemplar_buku (id_buku, kode_eksemplar, kondisi_eksemplar, status_eksemplar)
SELECT b.id_buku, CONCAT('EKS', SUBSTRING(b.kode_buku, 5)), 'baik', 'tersedia'
FROM buku b
WHERE b.kode_buku BETWEEN 'BUK-001' AND 'BUK-010';

-- 2. TRANSAKSI P05: 10 transaksi (2026-09-01 s.d. 2026-09-10),
--    masing-masing 1 item, jatuh tempo = tgl pinjam + 7 hari,
--    dilayani dan dikembalikan oleh petugas p01-p10.
-- PJM-20260901-00001: AGT001, EKS001, kembali 2026-09-08 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260901-00001', a.id_anggota, p.id_petugas, '2026-09-01', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p01'
WHERE a.no_anggota = 'AGT001'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260901-00001');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260901-00001');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS001');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p01');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-08' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-08', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260902-00002: AGT002, EKS002, kembali 2026-09-12 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260902-00002', a.id_anggota, p.id_petugas, '2026-09-02', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p02'
WHERE a.no_anggota = 'AGT002'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260902-00002');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260902-00002');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS002');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p02');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-09' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-12', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260903-00003: AGT003, EKS003, kembali 2026-09-10 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260903-00003', a.id_anggota, p.id_petugas, '2026-09-03', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p03'
WHERE a.no_anggota = 'AGT003'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260903-00003');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260903-00003');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS003');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p03');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-10' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-10', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260904-00004: AGT004, EKS004, kembali 2026-09-15 (rusak_ringan)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260904-00004', a.id_anggota, p.id_petugas, '2026-09-04', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p04'
WHERE a.no_anggota = 'AGT004'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260904-00004');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260904-00004');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS004');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p04');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-11' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-15', 'rusak_ringan' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260905-00005: AGT005, EKS005, kembali 2026-09-12 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260905-00005', a.id_anggota, p.id_petugas, '2026-09-05', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p05'
WHERE a.no_anggota = 'AGT005'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260905-00005');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260905-00005');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS005');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p05');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-12' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-12', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260906-00006: AGT006, EKS006, kembali 2026-09-18 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260906-00006', a.id_anggota, p.id_petugas, '2026-09-06', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p06'
WHERE a.no_anggota = 'AGT006'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260906-00006');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260906-00006');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS006');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p06');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-13' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-18', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260907-00007: AGT007, EKS007, kembali 2026-09-14 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260907-00007', a.id_anggota, p.id_petugas, '2026-09-07', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p07'
WHERE a.no_anggota = 'AGT007'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260907-00007');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260907-00007');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS007');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p07');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-14' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-14', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260908-00008: AGT008, EKS008, kembali 2026-09-20 (rusak_berat)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260908-00008', a.id_anggota, p.id_petugas, '2026-09-08', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p08'
WHERE a.no_anggota = 'AGT008'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260908-00008');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260908-00008');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS008');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p08');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-15' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-20', 'rusak_berat' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260909-00009: AGT009, EKS009, kembali 2026-09-16 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260909-00009', a.id_anggota, p.id_petugas, '2026-09-09', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p09'
WHERE a.no_anggota = 'AGT009'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260909-00009');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260909-00009');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS009');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p09');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-16' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-16', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- PJM-20260910-00010: AGT010, EKS010, kembali 2026-09-19 (baik)
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20260910-00010', a.id_anggota, p.id_petugas, '2026-09-10', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p10'
WHERE a.no_anggota = 'AGT010'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20260910-00010');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20260910-00010');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS010');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p10');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-09-17' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-09-19', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @pg = (SELECT id_pengembalian FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT @pg, 1000 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM denda WHERE id_pengembalian = @pg);
-- 3. PEMERIKSAAN: setiap tabel berisi 10 baris
SELECT 'anggota' AS nama_tabel, COUNT(*) AS jumlah_baris FROM anggota
UNION ALL SELECT 'petugas',           COUNT(*) FROM petugas
UNION ALL SELECT 'buku',              COUNT(*) FROM buku
UNION ALL SELECT 'eksemplar_buku',    COUNT(*) FROM eksemplar_buku
UNION ALL SELECT 'peminjaman',        COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'pengembalian',      COUNT(*) FROM pengembalian
UNION ALL SELECT 'denda',             COUNT(*) FROM denda;
