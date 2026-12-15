-- =====================================================================
-- Pertemuan 9 - Latihan dan Modifikasi (E) pada proyek Perpustakaan AHD
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi P06 + p09_data
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p09_e01_tagihan_transaksi
-- E.1 (padanan "total nota + diskon dibandingkan dengan bayar, kembalian > Rp4.000"):
-- total denda setiap transaksi dibandingkan dengan yang sudah dibayar;
-- tampilkan transaksi yang sisa tagihannya lebih dari Rp4.000.
-- Harapan : PJM-20260906-00006 (5000) dan PJM-20260908-00008 (5000).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT p.nomor_peminjaman,
       COUNT(*)                                                    AS item_berdenda,
       SUM(d.jumlah_denda)                                         AS total_denda,
       SUM(IF(d.status_bayar = 'lunas', d.jumlah_denda, 0))        AS dibayar,
       SUM(d.jumlah_denda) - SUM(IF(d.status_bayar = 'lunas', d.jumlah_denda, 0)) AS sisa
FROM peminjaman p
JOIN pengembalian g ON g.id_peminjaman = p.id_peminjaman
JOIN denda d        ON d.id_pengembalian = g.id_pengembalian
GROUP BY p.id_peminjaman, p.nomor_peminjaman
HAVING sisa > 4000
ORDER BY p.nomor_peminjaman;

-- @shot ss_p09_e02_kategori_bulan_rollup
-- E.2 Item dipinjam per kategori per bulan dengan WITH ROLLUP
-- (dibatasi 3 kategori terbanyak agar mudah dibaca).
-- Harapan : Matematika 2026-09 2, 2026-10 1, 2026-11 2, subtotal 5;
--           Sejarah 2/1/2, subtotal 5; Teknologi Informasi 5/2/2, subtotal 9;
--           TOTAL 19. Baris NULL = baris ringkasan buatan ROLLUP.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT b.kategori_buku,
       DATE_FORMAT(p.tgl_pinjam, '%Y-%m') AS bulan,
       COUNT(*)                           AS item,
       GROUPING(b.kategori_buku)                      AS g_kategori,
       GROUPING(DATE_FORMAT(p.tgl_pinjam, '%Y-%m'))   AS g_bulan
FROM detail_peminjaman dp
JOIN peminjaman p     ON p.id_peminjaman = dp.id_peminjaman
JOIN eksemplar_buku e ON e.id_eksemplar  = dp.id_eksemplar
JOIN buku b           ON b.id_buku       = e.id_buku
WHERE b.kategori_buku IN ('Teknologi Informasi', 'Matematika', 'Sejarah')
GROUP BY b.kategori_buku, DATE_FORMAT(p.tgl_pinjam, '%Y-%m') WITH ROLLUP;
