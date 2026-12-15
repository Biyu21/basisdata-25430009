-- =====================================================================
-- Pertemuan 9 - Data transaksi tambahan (November 2026)
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon)
-- Prasyarat : install_uts_25430009.sql (P05 + P06 + Latihan P06)
--
-- Milestone 9 meminta setiap laporan ringkasan punya minimal 3 kelompok.
-- Data P05-P06 hanya mencakup dua bulan (September dan Oktober), sehingga
-- laporan per bulan baru punya 2 kelompok. Skrip ini menambah:
--   * 1 anggota baru (AGT018) yang belum pernah meminjam;
--   * 1 judul koleksi baru (BUK-017) + 2 eksemplar yang belum pernah
--     dipinjam (dipakai sebagai kasus "data tanpa pasangan" di P10);
--   * 6 transaksi pada 3 tanggal November (2026-11-03, -10, -17),
--     10 item, semuanya sudah kembali; 3 terlambat -> 3 denda.
-- Transaksi yang masih aktif dari P06 (00017, 00019, 00020) TIDAK diubah.
-- Aturan yang sama dengan P06: id dicari lewat kode alami, data masuk
-- lewat trigger, dan skrip dapat dijalankan ulang.
-- =====================================================================

USE perpus_009;
SET NAMES utf8mb4;

-- 1. DATA INDUK BARU
INSERT IGNORE INTO anggota
  (no_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota)
VALUES
  ('AGT018', 'Salsabila Rahmawati', 'Jl. Kartini No. 22, Metro Pusat', '085788120418', '2026-11-12', 'aktif');

INSERT IGNORE INTO buku
  (kode_buku, isbn_buku, judul_buku, penulis_buku, penerbit_buku, tahun_terbit_buku, kategori_buku)
VALUES
  ('BUK-017', '9786020010017', 'Literasi Digital untuk Pelajar', 'Dewi Kartika Sari', 'Penerbit Lentera Ilmu', 2026, 'Teknologi Informasi');

INSERT IGNORE INTO eksemplar_buku (id_buku, kode_eksemplar, kondisi_eksemplar, status_eksemplar)
SELECT b.id_buku, x.kode_eksemplar, 'baik', 'tersedia'
FROM (SELECT 'EKS023' AS kode_eksemplar UNION ALL SELECT 'EKS024') AS x
JOIN buku b ON b.kode_buku = 'BUK-017';

-- 2. TRANSAKSI NOVEMBER 2026 (jatuh tempo = tgl pinjam + 7 hari, AB-06)

-- PJM-20261103-00021 : AGT002, dilayani p03, 2 item
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20261103-00021', a.id_anggota, p.id_petugas, '2026-11-03', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p03'
WHERE a.no_anggota = 'AGT002'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20261103-00021');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20261103-00021');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS001');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-10' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS003');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-10' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS001: 2026-11-09 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS001');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p06');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-09', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS003: 2026-11-09 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS003');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p06');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-09', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);

-- PJM-20261103-00022 : AGT005, dilayani p06, 1 item
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20261103-00022', a.id_anggota, p.id_petugas, '2026-11-03', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p06'
WHERE a.no_anggota = 'AGT005'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20261103-00022');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20261103-00022');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS012');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-10' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS012: 2026-11-14 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS012');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p08');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-14', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);

-- PJM-20261110-00023 : AGT011, dilayani p03, 3 item
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20261110-00023', a.id_anggota, p.id_petugas, '2026-11-10', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p03'
WHERE a.no_anggota = 'AGT011'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20261110-00023');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20261110-00023');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS014');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-17' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS016');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-17' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS018');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-17' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS014: 2026-11-17 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS014');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p02');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-17', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS016: 2026-11-17 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS016');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p02');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-17', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS018: 2026-11-17 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS018');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p02');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-17', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);

-- PJM-20261110-00024 : AGT007, dilayani p05, 1 item
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20261110-00024', a.id_anggota, p.id_petugas, '2026-11-10', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p05'
WHERE a.no_anggota = 'AGT007'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20261110-00024');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20261110-00024');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS005');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-17' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS005: 2026-11-19 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS005');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p08');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-19', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);

-- PJM-20261117-00025 : AGT012, dilayani p02, 2 item
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20261117-00025', a.id_anggota, p.id_petugas, '2026-11-17', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p02'
WHERE a.no_anggota = 'AGT012'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20261117-00025');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20261117-00025');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS015');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-24' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS017');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-24' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS015: 2026-11-24 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS015');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p06');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-24', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS017: 2026-11-28 (baik)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS017');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p06');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-28', 'baik' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);

-- PJM-20261117-00026 : AGT004, dilayani p08, 1 item
INSERT INTO peminjaman (nomor_peminjaman, id_anggota, id_petugas, tgl_pinjam, status_peminjaman)
SELECT 'PJM-20261117-00026', a.id_anggota, p.id_petugas, '2026-11-17', 'aktif'
FROM anggota a JOIN petugas p ON p.kode_petugas = 'p08'
WHERE a.no_anggota = 'AGT004'
  AND NOT EXISTS (SELECT 1 FROM peminjaman q WHERE q.nomor_peminjaman = 'PJM-20261117-00026');
SET @pj = (SELECT id_peminjaman FROM peminjaman WHERE nomor_peminjaman = 'PJM-20261117-00026');
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS002');
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tgl_jatuh_tempo)
SELECT @pj, @e, '2026-11-24' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM detail_peminjaman WHERE id_peminjaman = @pj AND id_eksemplar = @e);
-- kembali EKS002: 2026-11-21 (rusak_ringan)
SET @e  = (SELECT id_eksemplar FROM eksemplar_buku WHERE kode_eksemplar = 'EKS002');
SET @pt = (SELECT id_petugas FROM petugas WHERE kode_petugas = 'p08');
INSERT INTO pengembalian (id_peminjaman, id_eksemplar, id_petugas, tgl_kembali, kondisi_kembali)
SELECT @pj, @e, @pt, '2026-11-21', 'rusak_ringan' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM pengembalian WHERE id_peminjaman = @pj AND id_eksemplar = @e);

-- 3. DENDA untuk pengembalian terlambat (dihitung trg_denda_hitung)
INSERT INTO denda (id_pengembalian, tarif_harian)
SELECT pg.id_pengembalian, 1000
FROM pengembalian pg
JOIN peminjaman pj     ON pj.id_peminjaman = pg.id_peminjaman
JOIN eksemplar_buku ex ON ex.id_eksemplar  = pg.id_eksemplar
WHERE (pj.nomor_peminjaman, ex.kode_eksemplar) IN (
        ('PJM-20261103-00022', 'EKS012'),
        ('PJM-20261110-00024', 'EKS005'),
        ('PJM-20261117-00025', 'EKS017'))
  AND NOT EXISTS (SELECT 1 FROM denda d WHERE d.id_pengembalian = pg.id_pengembalian);

-- Pelunasan denda PJM-20261110-00024 pada hari pengembalian
SET @d = (SELECT d.id_denda FROM denda d
          JOIN pengembalian pg   ON pg.id_pengembalian = d.id_pengembalian
          JOIN peminjaman pj     ON pj.id_peminjaman   = pg.id_peminjaman
          JOIN eksemplar_buku ex ON ex.id_eksemplar    = pg.id_eksemplar
          WHERE pj.nomor_peminjaman = 'PJM-20261110-00024' AND ex.kode_eksemplar = 'EKS005');
UPDATE denda SET status_bayar = 'lunas', tgl_bayar = '2026-11-19' WHERE id_denda = @d;

-- 4. PEMERIKSAAN
SELECT 'anggota' AS nama_tabel, COUNT(*) AS jumlah_baris FROM anggota
UNION ALL SELECT 'petugas',           COUNT(*) FROM petugas
UNION ALL SELECT 'buku',              COUNT(*) FROM buku
UNION ALL SELECT 'eksemplar_buku',    COUNT(*) FROM eksemplar_buku
UNION ALL SELECT 'peminjaman',        COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'pengembalian',      COUNT(*) FROM pengembalian
UNION ALL SELECT 'denda',             COUNT(*) FROM denda;
