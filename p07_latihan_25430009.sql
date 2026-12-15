-- =====================================================================
-- Pertemuan 7 - Latihan dan Modifikasi (E) pada proyek Perpustakaan AHD
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon)
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p07_e01_format_rupiah
-- E.1 Nama dalam huruf kapital dan nominal dalam format "Rp4.000".
-- Proyek tidak punya harga barang, jadi dipakai judul buku (kapital) dan
-- nominal denda. FORMAT(x, 0, 'id_ID') memakai titik sebagai pemisah ribuan.
-- Harapan : 9 baris denda > 0; contoh 4000.00 -> "Rp4.000".
SELECT d.id_denda, d.status_bayar,
       d.jumlah_denda                                       AS nilai_asli,
       CONCAT('Rp', FORMAT(d.jumlah_denda, 0, 'id_ID'))       AS nilai_rupiah,
       CONCAT('Rp', FORMAT(d.jumlah_denda, 0))                AS tanpa_locale
FROM denda d
WHERE d.jumlah_denda > 0
ORDER BY d.id_denda;

SELECT kode_buku, UPPER(judul_buku) AS judul_kapital, LENGTH(judul_buku) AS panjang_judul
FROM buku
ORDER BY LENGTH(judul_buku) DESC
LIMIT 5;

-- @shot ss_p07_e02_or_tanpa_kurung
-- E.2 Kesalahan semantik: OR tanpa tanda kurung.
-- Pertanyaan: anggota AKTIF yang tinggal di Metro Barat atau Metro Timur.
-- (a) SALAH - AND dievaluasi lebih dulu daripada OR, sehingga dibaca:
--     Metro Barat  OR  (Metro Timur AND aktif)
--     -> AGT017 yang nonaktif ikut muncul. Tidak ada galat.
SELECT no_anggota, nama_anggota, alamat_anggota, status_anggota
FROM anggota
WHERE alamat_anggota LIKE '%Metro Barat%'
   OR alamat_anggota LIKE '%Metro Timur%'
  AND status_anggota = 'aktif'
ORDER BY no_anggota;
-- (b) BENAR - kelompokkan syarat OR dengan tanda kurung.
SELECT no_anggota, nama_anggota, alamat_anggota, status_anggota
FROM anggota
WHERE (alamat_anggota LIKE '%Metro Barat%'
    OR alamat_anggota LIKE '%Metro Timur%')
  AND status_anggota = 'aktif'
ORDER BY no_anggota;
