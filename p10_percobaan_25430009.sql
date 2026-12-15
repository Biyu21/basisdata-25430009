-- =====================================================================
-- Pertemuan 10 - Langkah Percobaan (D) diterapkan pada proyek Perpustakaan AHD
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi P06 + p09_data
--
-- Padanan Kopma -> proyek: barang -> judul buku (lewat eksemplar),
-- detail_penjualan -> detail_peminjaman, nota -> transaksi peminjaman.
-- Jalur ERD mengikuti relasi ERD P03/P05: buku -memiliki-> eksemplar_buku
-- -tercatat dalam-> detail_peminjaman <-memiliki- peminjaman
-- <-melakukan- anggota.
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p10_d01_judul_terpopuler
-- D.1 INNER JOIN: judul paling sering dipinjam (padanan KI-02 Kopma "barang terlaris").
-- Jalur ERD: buku -> eksemplar_buku -> detail_peminjaman -> peminjaman
-- Harapan : BUK-011, BUK-013, BUK-014 masing-masing 5 kali, BUK-012 4,
--           BUK-015 3 (5 teratas, seri diurutkan kode_buku).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT b.kode_buku, b.judul_buku, COUNT(*) AS kali_dipinjam
FROM detail_peminjaman dp
JOIN eksemplar_buku e ON e.id_eksemplar  = dp.id_eksemplar
JOIN buku b           ON b.id_buku       = e.id_buku
JOIN peminjaman p     ON p.id_peminjaman = dp.id_peminjaman
WHERE p.tgl_pinjam >= '2026-09-01' AND p.tgl_pinjam < '2026-12-01'
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
ORDER BY kali_dipinjam DESC, b.kode_buku
LIMIT 5;

-- @shot ss_p10_ta1_populer_tidak_tersedia
-- Titik Analisis 1: judul populer yang saat ini tidak ada eksemplar tersedia
-- (padanan "barang laris yang stoknya di bawah minimum").
-- Jalur ERD: buku -> eksemplar_buku -> detail_peminjaman
-- Harapan : BUK-015 Kimia Dasar (dipinjam 3 kali, 2 eksemplar, 0 tersedia).
--           BUK-016 juga 0 tersedia tetapi baru dipinjam 2 kali.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT b.kode_buku, b.judul_buku,
       COUNT(dp.id_eksemplar)                                         AS kali_dipinjam,
       COUNT(DISTINCT e.id_eksemplar)                                 AS eksemplar,
       COUNT(DISTINCT IF(e.status_eksemplar = 'tersedia', e.id_eksemplar, NULL)) AS tersedia
FROM buku b
JOIN eksemplar_buku e          ON e.id_buku = b.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
HAVING tersedia = 0 AND kali_dipinjam >= 3
ORDER BY kali_dipinjam DESC;

-- @shot ss_p10_d02_anggota_terbanyak
-- D.2 JOIN tiga tabel: anggota dengan item pinjaman terbanyak
-- (padanan KI-04 Kopma "anggota belanja terbesar").
-- Jalur ERD: anggota -> peminjaman -> detail_peminjaman
-- Harapan : AGT012 6 item (3 transaksi), AGT011 4, AGT013 4, AGT014 4,
--           AGT002 3.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_peminjaman) AS transaksi,
       COUNT(*)                        AS item
FROM anggota a
JOIN peminjaman p         ON p.id_anggota    = a.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY item DESC, a.no_anggota
LIMIT 5;

-- @shot ss_p10_d03_left_join_tanpa_pasangan
-- D.3 LEFT JOIN: judul yang belum pernah dipinjam (padanan "barang belum terjual").
-- Jalur ERD: buku -> eksemplar_buku -> detail_peminjaman (sisi opsional 0..N)
-- Harapan : BUK-017 "Literasi Digital untuk Pelajar" (koleksi baru P09).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT b.kode_buku, b.judul_buku, COUNT(dp.id_eksemplar) AS baris_dipinjam
FROM buku b
LEFT JOIN eksemplar_buku e     ON e.id_buku = b.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
HAVING COUNT(dp.id_eksemplar) = 0;
-- Langkah 5: ganti COUNT(dp.id_eksemplar) menjadi COUNT(*).
-- Harapan : hasil kosong; BUK-017 bernilai 2 (bukan 1 seperti Wafer di buku)
--           karena BUK-017 punya 2 eksemplar -> 2 baris hasil LEFT JOIN.
SELECT b.kode_buku, b.judul_buku, COUNT(*) AS baris_dipinjam
FROM buku b
LEFT JOIN eksemplar_buku e     ON e.id_buku = b.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
HAVING COUNT(*) = 0;
SELECT b.kode_buku, e.kode_eksemplar, dp.id_peminjaman
FROM buku b
LEFT JOIN eksemplar_buku e     ON e.id_buku = b.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
WHERE b.kode_buku = 'BUK-017';

-- @shot ss_p10_d04_kartesius
-- D.4 Membuktikan perkalian Kartesius.
-- Harapan : peminjaman 26 baris, detail 38 baris; tanpa syarat 26 x 38 = 988;
--           dengan syarat ON = 38 (setiap detail tepat satu transaksi).
SELECT (SELECT COUNT(*) FROM peminjaman)        AS baris_peminjaman,
       (SELECT COUNT(*) FROM detail_peminjaman) AS baris_detail;
SELECT COUNT(*) AS tanpa_syarat FROM peminjaman, detail_peminjaman;
SELECT COUNT(*) AS dengan_syarat
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman;

-- @shot ss_p10_ta3_deteksi_kartesius
-- Titik Analisis 3: deteksi cepat sebelum agregasi -> bandingkan COUNT(*)
-- hasil JOIN dengan COUNT(DISTINCT kunci tabel paling rinci).
-- Contoh: petugas ke DUA tabel anak sekaligus (peminjaman dan pengembalian).
-- Harapan : baris_join 85 (jumlah max(1,pinjam) x max(1,kembali) per petugas,
--           mis. p08 = 3 x 9 = 27), jauh di atas 26 transaksi unik dan
--           33 pengembalian unik -> ada pelipatan.
SELECT COUNT(*) AS baris_join,
       COUNT(DISTINCT p.id_peminjaman)  AS transaksi_unik,
       COUNT(DISTINCT g.id_pengembalian) AS pengembalian_unik
FROM petugas t
LEFT JOIN peminjaman p   ON p.id_petugas = t.id_petugas
LEFT JOIN pengembalian g ON g.id_petugas = t.id_petugas;
