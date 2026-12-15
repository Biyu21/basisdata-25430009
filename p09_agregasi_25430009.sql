-- =====================================================================
-- Pertemuan 9 - Milestone Proyek 9: Laporan Ringkasan (Agregasi)
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi P06 + p09_data
--
-- Semua laporan dijalankan dengan ONLY_FULL_GROUP_BY aktif (sudah ada di
-- sql_mode global server dan ditegaskan lagi per sesi). Setiap laporan
-- diberi kode KI (P02), pertanyaan, dan hasil yang diharapkan yang ditulis
-- sebelum dijalankan. Label baris total memakai GROUPING() (MySQL 8).
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- @shot ss_p09_r01_anggota_wilayah
-- R01 | KI-01 | Berapa anggota per wilayah, dan berapa yang masih aktif? [WITH ROLLUP]
-- Harapan : 6 wilayah + TOTAL. Metro 10 (aktif 10), Metro Barat 2 (aktif 1,
--           AGT017 nonaktif), Metro Pusat 2 (AGT011, AGT018), Metro Selatan 1,
--           Metro Timur 1, Metro Utara 1; TOTAL 17 anggota, 16 aktif.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
-- Hasil nyata (percobaan pertama): ERROR 1055. MySQL 8.4 menolak
--   IF(GROUPING(ekspresi), 'TOTAL', ekspresi) bila kelompoknya berupa
--   EKSPRESI (DATE_FORMAT/SUBSTRING_INDEX) dan ada WITH ROLLUP; dengan
--   kolom biasa (D.3 langkah 4, R02) bentuk itu diterima. Perbaikan:
--   ekspresi ditampilkan apa adanya (baris total bernilai NULL) dan
--   GROUPING() dijadikan kolom penanda baris_total = 1.
SELECT TRIM(SUBSTRING_INDEX(alamat_anggota, ',', -1))            AS wilayah,
       GROUPING(TRIM(SUBSTRING_INDEX(alamat_anggota, ',', -1)))  AS baris_total,
       COUNT(*)                                             AS anggota,
       SUM(status_anggota = 'aktif')                        AS aktif,
       SUM(status_anggota = 'nonaktif')                     AS nonaktif
FROM anggota
GROUP BY TRIM(SUBSTRING_INDEX(alamat_anggota, ',', -1)) WITH ROLLUP;

-- @shot ss_p09_r02_koleksi_kategori
-- R02 | KI-02 | Berapa judul dan eksemplar per kategori, dan berapa yang siap dipinjam? [WITH ROLLUP]
-- Harapan : 14 kategori + TOTAL 17 judul / 24 eksemplar / 15 tersedia.
--           Teknologi Informasi terbanyak: 3 judul, 6 eksemplar, 4 tersedia.
--           Algoritma, Web, Sains, Sastra: 0 tersedia.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT IF(GROUPING(b.kategori_buku), 'TOTAL', b.kategori_buku) AS kategori,
       COUNT(DISTINCT b.id_buku)              AS judul,
       COUNT(*)                               AS eksemplar,
       SUM(e.status_eksemplar = 'tersedia')   AS tersedia
FROM buku b
JOIN eksemplar_buku e ON e.id_buku = b.id_buku
GROUP BY b.kategori_buku WITH ROLLUP;

-- @shot ss_p09_r03_peminjaman_bulanan
-- R03 | KI-03 | Berapa transaksi dan item per bulan, dan berapa item yang belum kembali? [WITH ROLLUP]
-- Harapan : 2026-09 16/21/0; 2026-10 4/7/5; 2026-11 6/10/0; TOTAL 26/38/5.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT DATE_FORMAT(p.tgl_pinjam, '%Y-%m')                 AS bulan,
       GROUPING(DATE_FORMAT(p.tgl_pinjam, '%Y-%m'))       AS baris_total,
       COUNT(DISTINCT p.id_peminjaman)                AS transaksi,
       COUNT(*)                                       AS item,
       SUM(dp.status_detail = 'dipinjam')             AS belum_kembali
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY DATE_FORMAT(p.tgl_pinjam, '%Y-%m') WITH ROLLUP;

-- @shot ss_p09_r04_keterlambatan_bulanan
-- R04 | KI-04 | Per bulan pengembalian: berapa item kembali, berapa terlambat,
--               total dan rata-rata hari terlambat? [WITH ROLLUP, AVG]
-- Harapan : 2026-09 19 kembali / 6 terlambat / 22 hari;
--           2026-10 4 / 3 / 9 hari; 2026-11 10 / 3 / 10 hari;
--           TOTAL 33 / 12 / 41 hari (sama dengan total denda Rp41.000).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT DATE_FORMAT(g.tgl_kembali, '%Y-%m')                        AS bulan_kembali,
       GROUPING(DATE_FORMAT(g.tgl_kembali, '%Y-%m'))              AS baris_total,
       COUNT(*)                                                         AS item_kembali,
       SUM(g.tgl_kembali > dp.tgl_jatuh_tempo)                          AS terlambat,
       SUM(GREATEST(DATEDIFF(g.tgl_kembali, dp.tgl_jatuh_tempo), 0))    AS total_hari,
       ROUND(AVG(NULLIF(GREATEST(DATEDIFF(g.tgl_kembali, dp.tgl_jatuh_tempo), 0), 0)), 2)
                                                                        AS rata_hari_terlambat
FROM pengembalian g
JOIN detail_peminjaman dp ON dp.id_peminjaman = g.id_peminjaman
                         AND dp.id_eksemplar  = g.id_eksemplar
GROUP BY DATE_FORMAT(g.tgl_kembali, '%Y-%m') WITH ROLLUP;

-- @shot ss_p09_r05_denda_bulanan
-- R05 | KI-05 | Per bulan pengembalian: jumlah catatan denda, total, sudah dibayar,
--               dan sisa tagihan. [SUM, MIN, MAX, WITH ROLLUP]
-- Harapan : 2026-09 11 baris, total 22000, lunas 3000, sisa 19000;
--           2026-10 3 baris, 9000, 3000, 6000;
--           2026-11 3 baris, 10000, 2000, 8000;
--           TOTAL 17 baris, 41000, 8000, 33000; MIN 0, MAX 5000.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT DATE_FORMAT(g.tgl_kembali, '%Y-%m')                   AS bulan_kembali,
       GROUPING(DATE_FORMAT(g.tgl_kembali, '%Y-%m'))         AS baris_total,
       COUNT(*)                                                    AS catatan_denda,
       SUM(d.jumlah_denda)                                         AS total_denda,
       SUM(IF(d.status_bayar = 'lunas', d.jumlah_denda, 0))        AS sudah_dibayar,
       SUM(IF(d.status_bayar = 'belum_bayar', d.jumlah_denda, 0))  AS sisa_tagihan,
       MIN(d.jumlah_denda)                                         AS terkecil,
       MAX(d.jumlah_denda)                                         AS terbesar
FROM denda d
JOIN pengembalian g ON g.id_pengembalian = d.id_pengembalian
GROUP BY DATE_FORMAT(g.tgl_kembali, '%Y-%m') WITH ROLLUP;

-- @shot ss_p09_r06_anggota_tunggakan
-- R06 | KI-05 | Anggota mana yang tunggakan dendanya minimal Rp5.000? [HAVING]
-- Harapan : AGT012 7000 (2 denda), AGT006 5000 (1), AGT008 5000 (1).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT a.no_anggota, a.nama_anggota,
       COUNT(*)            AS denda_belum_bayar,
       SUM(d.jumlah_denda) AS tunggakan
FROM anggota a
JOIN peminjaman p   ON p.id_anggota = a.id_anggota
JOIN pengembalian g ON g.id_peminjaman = p.id_peminjaman
JOIN denda d        ON d.id_pengembalian = g.id_pengembalian
WHERE d.status_bayar = 'belum_bayar'
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
HAVING SUM(d.jumlah_denda) >= 5000
ORDER BY tunggakan DESC, a.no_anggota;

-- @shot ss_p09_r07_anggota_aktif_meminjam
-- R07 | KI-01/KI-03 | Anggota mana yang meminjam lebih dari sekali, berapa
--                     transaksi dan item, kapan terakhir meminjam? [HAVING, MAX]
-- Harapan : 9 anggota; AGT012 paling sering (3 transaksi, 4 item,
--           terakhir 2026-11-17); AGT001, AGT002, AGT004, AGT005, AGT007,
--           AGT011, AGT013, AGT014 masing-masing 2 transaksi.
-- Hasil nyata: 9 anggota sesuai, tetapi AGT012 meminjam 6 item, bukan 4.
--           Saya lupa PJM-20260914-00013 berisi 3 item (batas AB-04);
--           3 + 1 + 2 = 6. Urutan berikutnya ditentukan jumlah item
--           (AGT011, AGT013, AGT014 = 4 item).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_peminjaman) AS transaksi,
       COUNT(*)                        AS item,
       MAX(p.tgl_pinjam)               AS terakhir_pinjam
FROM anggota a
JOIN peminjaman p         ON p.id_anggota = a.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
HAVING COUNT(DISTINCT p.id_peminjaman) > 1
ORDER BY transaksi DESC, item DESC, a.no_anggota;
