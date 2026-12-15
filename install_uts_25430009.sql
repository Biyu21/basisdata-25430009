-- =====================================================================
-- install_uts_25430009.sql - UTS Proyek Tahap 1 (Pertemuan 8)
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
--
-- Membangun basis data proyek Perpustakaan AHD (perpus_009) dari nol
-- dengan satu perintah. Jalankan dari folder repositori:
--
--   cd basisdata-25430009
--   mysql -u root -p < install_uts_25430009.sql
--
-- (akun root dipakai karena p05_ddl membuat basis data; akun kerja
--  dev_009 dibuat oleh p01_lingkungan dan hanya berhak atas perpus_009.*)
--
-- Urutan:
--   1. p05_ddl_25430009.sql        struktur, constraint, trigger (Milestone 5)
--   2. p05_data_awal_25430009.sql  10 baris awal per tabel (data P05)
--   3. p06_data_25430009.sql       data sampel lanjutan (Milestone 6)
--   4. p06_latihan_25430009.sql    pengarsipan anggota (Latihan P06 E.1)
-- Skenario uji P06 (p06_uji_25430009.sql) dan kueri P07 hanya membaca
-- atau di-ROLLBACK, sehingga tidak perlu dijalankan saat instalasi.
-- =====================================================================

SOURCE p05_ddl_25430009.sql;
SOURCE p05_data_awal_25430009.sql;
SOURCE p06_data_25430009.sql;
SOURCE p06_latihan_25430009.sql;

-- Pemeriksaan akhir instalasi -----------------------------------------
SELECT DATABASE() AS basis_data, VERSION() AS versi_server, NOW() AS waktu_instalasi;

SELECT 'anggota' AS nama_tabel, COUNT(*) AS jumlah_baris FROM anggota
UNION ALL SELECT 'anggota_arsip',     COUNT(*) FROM anggota_arsip
UNION ALL SELECT 'petugas',           COUNT(*) FROM petugas
UNION ALL SELECT 'buku',              COUNT(*) FROM buku
UNION ALL SELECT 'eksemplar_buku',    COUNT(*) FROM eksemplar_buku
UNION ALL SELECT 'peminjaman',        COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'pengembalian',      COUNT(*) FROM pengembalian
UNION ALL SELECT 'denda',             COUNT(*) FROM denda;

SELECT COUNT(*) AS jumlah_trigger
FROM information_schema.triggers
WHERE trigger_schema = DATABASE();
