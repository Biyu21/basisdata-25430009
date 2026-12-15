-- =====================================================================
-- Pertemuan 8 - Simulasi modifikasi langsung (persiapan UTS)
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
--
-- Latihan mandiri dua permintaan dari bank modifikasi (bagian D buku),
-- dijalankan pada basis data uji perpus_009_uji hasil install_uts,
-- BUKAN pada perpus_009, agar basis data kerja tetap sama dengan skrip.
-- Dijalankan sekali; ADD COLUMN/ADD CONSTRAINT akan galat bila diulang.
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

-- @shot ss_p08_05_mod_kolom_status_petugas
-- Bank modifikasi no. 1: kolom baru wajib diisi dengan nilai bawaan.
-- Dipilih tabel petugas, sekaligus menyelesaikan utang desain UD-06-03
-- (petugas yang berhenti dinonaktifkan, bukan dihapus).
USE perpus_009_uji;
ALTER TABLE petugas
  ADD COLUMN status_petugas ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif'
  AFTER peran_petugas;
UPDATE petugas SET status_petugas = 'nonaktif' WHERE kode_petugas = 'p09';
SELECT status_petugas, COUNT(*) AS jumlah_petugas
FROM petugas
GROUP BY status_petugas;
SELECT kode_petugas, nama_petugas, peran_petugas, status_petugas
FROM petugas
WHERE kode_petugas IN ('p08', 'p09', 'p10');

-- @shot ss_p08_06_mod_check_denda
-- Bank modifikasi no. 2: CHECK baru untuk aturan bisnis, lalu buktikan
-- penolakannya. AB-10: total denda = hari terlambat x tarif harian,
-- sehingga jumlah_denda harus kelipatan tarif_harian.
USE perpus_009_uji;
ALTER TABLE denda
  ADD CONSTRAINT ck_denda_kelipatan_tarif CHECK (MOD(jumlah_denda, tarif_harian) = 0);
UPDATE denda SET jumlah_denda = 2500 WHERE id_denda = 2;
SELECT id_denda, tarif_harian, jumlah_denda, status_bayar
FROM denda
WHERE id_denda = 2;
