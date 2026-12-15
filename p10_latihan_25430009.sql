-- =====================================================================
-- Pertemuan 10 - Latihan dan Modifikasi (E) pada proyek Perpustakaan AHD
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi P06 + p09_data
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p10_e01_transaksi_oktober
-- E.1 Setiap item transaksi Oktober beserta nama petugas pelayan, nama anggota,
-- dan petugas pencatat pengembalian. Item yang belum kembali tetap tampil
-- dengan keterangan "Belum kembali" (padanan "pembeli umum tetap tampil").
-- Jalur ERD: petugas -> peminjaman <- anggota; peminjaman -> detail_peminjaman
--            -> eksemplar_buku; detail_peminjaman -> pengembalian (0..1) -> petugas
-- Harapan : 7 baris; 5 "Belum kembali" (00017 x2, 00019 EKS019, 00020 x2);
--           00018 EKS015 kembali 2026-10-12 dan 00019 EKS017 kembali
--           2026-10-09, keduanya dicatat Prabowo (p02).
SELECT p.nomor_peminjaman, t.nama_petugas AS dilayani, a.nama_anggota,
       e.kode_eksemplar,
       IFNULL(DATE_FORMAT(g.tgl_kembali, '%d-%m-%Y'), 'Belum kembali') AS kembali,
       IFNULL(t2.nama_petugas, '-')                                     AS dicatat
FROM peminjaman p
JOIN petugas t            ON t.id_petugas    = p.id_petugas
JOIN anggota a            ON a.id_anggota    = p.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar_buku e     ON e.id_eksemplar  = dp.id_eksemplar
LEFT JOIN pengembalian g  ON g.id_peminjaman = dp.id_peminjaman
                         AND g.id_eksemplar  = dp.id_eksemplar
LEFT JOIN petugas t2      ON t2.id_petugas   = g.id_petugas
WHERE p.tgl_pinjam >= '2026-10-01' AND p.tgl_pinjam < '2026-11-01'
ORDER BY p.nomor_peminjaman, e.kode_eksemplar;

-- @shot ss_p10_e02_bukti_ab04
-- E.2 Membuktikan AB-04 proyek (maksimal 3 item per transaksi) dengan data.
-- Jalur ERD: anggota -> peminjaman -> detail_peminjaman
-- Harapan : 5 transaksi teratas: PJM-20260914-00013 (AGT012) dan
--           PJM-20261110-00023 (AGT011) tepat 3 item, sisanya 2 item;
--           kueri HAVING COUNT(*) > 3 menghasilkan Empty set.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT p.nomor_peminjaman, a.no_anggota, COUNT(*) AS jumlah_item
FROM peminjaman p
JOIN anggota a            ON a.id_anggota    = p.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY p.id_peminjaman, p.nomor_peminjaman, a.no_anggota
ORDER BY jumlah_item DESC, p.nomor_peminjaman
LIMIT 5;
SELECT p.nomor_peminjaman, COUNT(*) AS jumlah_item
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY p.id_peminjaman, p.nomor_peminjaman
HAVING COUNT(*) > 3;
