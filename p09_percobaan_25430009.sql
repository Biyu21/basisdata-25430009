-- =====================================================================
-- Pertemuan 9 - Langkah Percobaan (D) diterapkan pada proyek Perpustakaan AHD
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi P06 + p09_data
--
-- Padanan istilah Kopma -> proyek:
--   nota penjualan  -> transaksi peminjaman (nomor_peminjaman)
--   baris detail    -> item (detail_peminjaman)
--   omzet           -> jumlah item dipinjam / jumlah denda
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p09_d01_mode_dan_data
-- D.1 Aktifkan ONLY_FULL_GROUP_BY untuk sesi, lalu periksa data.
-- Harapan : 26 transaksi, dari 2026-09-01 sampai 2026-11-17.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT @@SESSION.sql_mode AS mode_sesi;
SELECT COUNT(*) AS transaksi, MIN(tgl_pinjam) AS awal, MAX(tgl_pinjam) AS akhir
FROM peminjaman;

-- @shot ss_p09_d02_total_satu_transaksi
-- D.2 "Total satu nota" -> total denda satu transaksi.
-- Harapan : PJM-20260921-00014 -> 2 item kembali terlambat, total denda 6000
--           (3 hari x Rp1.000 x 2 buku), 3000 sudah lunas, 3000 belum.
SELECT p.nomor_peminjaman,
       COUNT(*)                                           AS item_berdenda,
       SUM(d.jumlah_denda)                                AS total_denda,
       SUM(IF(d.status_bayar = 'lunas', d.jumlah_denda, 0)) AS sudah_dibayar
FROM peminjaman p
JOIN pengembalian g ON g.id_peminjaman = p.id_peminjaman
JOIN denda d        ON d.id_pengembalian = g.id_pengembalian
WHERE p.nomor_peminjaman = 'PJM-20260921-00014'
GROUP BY p.id_peminjaman, p.nomor_peminjaman;

-- @shot ss_p09_ta1_error_1055
-- Titik Analisis 1.
-- (a) nomor_peminjaman dihapus dari GROUP BY, sisa p.id_peminjaman.
--     Buku (MariaDB) menyebut ERROR 1055. Harapan saya: ERROR 1055.
SELECT p.nomor_peminjaman, SUM(d.jumlah_denda) AS total_denda
FROM peminjaman p
JOIN pengembalian g ON g.id_peminjaman = p.id_peminjaman
JOIN denda d        ON d.id_pengembalian = g.id_pengembalian
WHERE p.nomor_peminjaman = 'PJM-20260921-00014'
GROUP BY p.id_peminjaman;
-- Hasil nyata: DITERIMA oleh MySQL 8.4.3. MySQL mendeteksi dependensi
--   fungsional: id_peminjaman adalah PRIMARY KEY, jadi nomor_peminjaman
--   pasti tunggal per kelompok. MariaDB tidak melakukan deteksi ini.
-- (b) Kolom yang TIDAK bergantung pada kunci kelompok -> ERROR 1055.
SELECT p.tgl_pinjam, p.nomor_peminjaman, COUNT(*) AS item
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY p.tgl_pinjam;

-- @shot ss_p09_d03_harian_rollup
-- D.3 langkah 4: laporan harian 8-21 September 2026 + baris total (WITH ROLLUP).
-- Harapan : 09-08, 09-09, 09-10 masing-masing 1 transaksi/1 item;
--           09-14 3 transaksi/6 item; 09-21 3 transaksi/5 item;
--           TOTAL 9 transaksi/14 item.
SELECT IF(GROUPING(p.tgl_pinjam), 'TOTAL', p.tgl_pinjam) AS tanggal,
       COUNT(DISTINCT p.id_peminjaman) AS transaksi,
       COUNT(*)                        AS item
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
WHERE p.tgl_pinjam >= '2026-09-08' AND p.tgl_pinjam < '2026-09-22'
GROUP BY p.tgl_pinjam WITH ROLLUP;

-- @shot ss_p09_d04_bulanan_rollup
-- D.3 langkah 5: laporan per bulan.
-- Harapan : 2026-09 16 transaksi/21 item; 2026-10 4/7; 2026-11 6/10;
--           TOTAL 26/38.
-- Hasil nyata (percobaan pertama): ERROR 1055. MySQL 8.4 menolak
--   IF(GROUPING(ekspresi), 'TOTAL', ekspresi) bila kelompoknya berupa
--   EKSPRESI (DATE_FORMAT/SUBSTRING_INDEX) dan ada WITH ROLLUP; dengan
--   kolom biasa (D.3 langkah 4, R02) bentuk itu diterima. Perbaikan:
--   ekspresi ditampilkan apa adanya (baris total bernilai NULL) dan
--   GROUPING() dijadikan kolom penanda baris_total = 1.
SELECT DATE_FORMAT(p.tgl_pinjam, '%Y-%m')                     AS bulan,
       GROUPING(DATE_FORMAT(p.tgl_pinjam, '%Y-%m'))           AS baris_total,
       COUNT(DISTINCT p.id_peminjaman)                     AS transaksi,
       COUNT(*)                                            AS item
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY DATE_FORMAT(p.tgl_pinjam, '%Y-%m') WITH ROLLUP;

-- @shot ss_p09_ta2_count_distinct
-- Titik Analisis 2: COUNT(DISTINCT p.id_peminjaman) vs COUNT(*) pada September.
-- Harapan : 16 vs 21 (selisih 5 = item ke-2 dan ke-3 dalam satu transaksi).
SELECT COUNT(DISTINCT p.id_peminjaman) AS count_distinct_transaksi,
       COUNT(*)                        AS count_bintang,
       COUNT(*) - COUNT(DISTINCT p.id_peminjaman) AS selisih
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
WHERE p.tgl_pinjam >= '2026-09-01' AND p.tgl_pinjam < '2026-10-01';
SELECT p.nomor_peminjaman, COUNT(*) AS baris_setelah_join
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
WHERE p.tgl_pinjam >= '2026-09-01' AND p.tgl_pinjam < '2026-10-01'
GROUP BY p.id_peminjaman, p.nomor_peminjaman
HAVING COUNT(*) > 1;

-- @shot ss_p09_d05_having
-- D.4 langkah 6: HAVING menyaring kelompok.
-- (a) Petugas yang melayani lebih dari 2 transaksi.
--     Harapan : p03 7, p05 6, p02 3, p08 3.
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS transaksi
FROM peminjaman p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 2
ORDER BY transaksi DESC, pt.kode_petugas;
-- (b) Judul yang total dipinjam kurang dari 2 kali.
--     Harapan : BUK-004, BUK-006, BUK-007, BUK-008, BUK-009, BUK-010 (masing-masing 1).
--     BUK-017 (0 kali) TIDAK muncul karena INNER JOIN membuang judul tanpa
--     peminjaman -> dibahas dengan LEFT JOIN di Pertemuan 10.
SELECT b.kode_buku, b.judul_buku, COUNT(*) AS kali_dipinjam
FROM detail_peminjaman dp
JOIN eksemplar_buku e ON e.id_eksemplar = dp.id_eksemplar
JOIN buku b           ON b.id_buku = e.id_buku
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
HAVING COUNT(*) < 2
ORDER BY b.kode_buku;

-- @shot ss_p09_ta3_where_vs_having
-- Titik Analisis 3: rata-rata item per transaksi untuk transaksi SELESAI saja.
-- Syarat "selesai" adalah syarat per baris -> WHERE (disaring sebelum GROUP BY).
-- Harapan : 23 transaksi selesai, 32 item, rata-rata 1,39 item/transaksi.
SELECT COUNT(DISTINCT p.id_peminjaman) AS transaksi_selesai,
       COUNT(*)                        AS item,
       ROUND(COUNT(*) / COUNT(DISTINCT p.id_peminjaman), 2) AS rata_item
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
WHERE p.status_peminjaman = 'selesai';
-- Syarat yang sama di HAVING tanpa GROUP BY kolom status -> ERROR 1054,
-- karena HAVING hanya melihat hasil kelompok, bukan kolom baris asli.
SELECT COUNT(DISTINCT p.id_peminjaman) AS transaksi_selesai, COUNT(*) AS item
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
HAVING p.status_peminjaman = 'selesai';

-- @shot ss_p09_k01_rollup_grouping_1055
-- Kendala: label 'TOTAL' dengan IF(GROUPING(ekspresi), ...) + WITH ROLLUP.
-- (a) Kelompok berupa kolom -> diterima (sama seperti D.3 langkah 4).
SELECT IF(GROUPING(p.status_peminjaman), 'TOTAL', p.status_peminjaman) AS status,
       COUNT(*) AS transaksi
FROM peminjaman p
GROUP BY p.status_peminjaman WITH ROLLUP;
-- (b) Kelompok berupa ekspresi -> ERROR 1055.
SELECT IF(GROUPING(DATE_FORMAT(p.tgl_pinjam, '%Y-%m')), 'TOTAL',
          DATE_FORMAT(p.tgl_pinjam, '%Y-%m')) AS bulan,
       COUNT(*) AS transaksi
FROM peminjaman p
GROUP BY DATE_FORMAT(p.tgl_pinjam, '%Y-%m') WITH ROLLUP;
-- (c) Perbaikan: ekspresi apa adanya + GROUPING() sebagai kolom penanda.
SELECT DATE_FORMAT(p.tgl_pinjam, '%Y-%m')           AS bulan,
       GROUPING(DATE_FORMAT(p.tgl_pinjam, '%Y-%m')) AS baris_total,
       COUNT(*) AS transaksi
FROM peminjaman p
GROUP BY DATE_FORMAT(p.tgl_pinjam, '%Y-%m') WITH ROLLUP;
