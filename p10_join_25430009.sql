-- =====================================================================
-- Pertemuan 10 - Milestone Proyek 10: Kueri Lintas Tabel (JOIN)
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi P06 + p09_data
--
-- Setiap kueri diberi kode KI (P02), pertanyaan, jalur ERD yang dilalui
-- (relasi ERD P03 / ERD fisik P05), dan hasil yang diharapkan yang ditulis
-- sebelum dijalankan. Tanggal acuan CURDATE() = 15-12-2026.
-- Relasi ERD proyek:
--   anggota 1--0..N peminjaman (melakukan)
--   petugas 1--0..N peminjaman (melayani)
--   peminjaman 1--1..N detail_peminjaman (memiliki)
--   buku 1--1..N eksemplar_buku (memiliki)
--   eksemplar_buku 1--0..N detail_peminjaman (tercatat dalam)
--   detail_peminjaman 1--0..1 pengembalian (dicatat pada)
--   petugas 1--0..N pengembalian (mencatat)
--   pengembalian 1--0..1 denda (dikenai)
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- @shot ss_p10_j01_sedang_dipinjam
-- J01 | KI-03 | Buku apa yang sedang dipinjam, oleh siapa, dan sudah berapa hari lewat jatuh tempo?
-- Jalur ERD : anggota -> peminjaman -> detail_peminjaman -> eksemplar_buku -> buku (INNER JOIN 5 tabel)
-- Harapan  : 5 baris: AGT015 EKS013 (BUK-012) dan EKS020 (BUK-015) lewat 67 hari;
--            AGT013 EKS019 (BUK-015) 67 hari; AGT014 EKS011 (BUK-011) dan
--            EKS022 (BUK-016) 49 hari.
SELECT p.nomor_peminjaman, a.no_anggota, a.nama_anggota,
       e.kode_eksemplar, b.judul_buku, dp.tgl_jatuh_tempo,
       DATEDIFF(CURDATE(), dp.tgl_jatuh_tempo) AS lewat_hari
FROM peminjaman p
JOIN anggota a            ON a.id_anggota    = p.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar_buku e     ON e.id_eksemplar  = dp.id_eksemplar
JOIN buku b               ON b.id_buku       = e.id_buku
WHERE dp.status_detail = 'dipinjam'
ORDER BY lewat_hari DESC, p.nomor_peminjaman, e.kode_eksemplar;

-- @shot ss_p10_j02_koleksi_per_judul
-- J02 | KI-02 | Untuk setiap judul: berapa eksemplar, berapa tersedia, dan berapa kali dipinjam?
-- Jalur ERD : buku -> eksemplar_buku -> detail_peminjaman (LEFT JOIN: judul tanpa riwayat tetap tampil)
-- Harapan  : 17 judul. BUK-011/013/014 dipinjam 5 kali, BUK-012 4, BUK-015 3;
--            BUK-017 2 eksemplar, 2 tersedia, 0 kali. Karena JOIN ke detail
--            melipatgandakan baris eksemplar, eksemplar dihitung dengan
--            COUNT(DISTINCT), bukan COUNT(*).
SELECT b.kode_buku, LEFT(b.judul_buku, 34) AS judul,
       COUNT(DISTINCT e.id_eksemplar)                                            AS eksemplar,
       COUNT(DISTINCT IF(e.status_eksemplar = 'tersedia', e.id_eksemplar, NULL)) AS tersedia,
       COUNT(dp.id_eksemplar)                                                    AS kali_dipinjam
FROM buku b
JOIN eksemplar_buku e          ON e.id_buku = b.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
GROUP BY b.id_buku, b.kode_buku, b.judul_buku
ORDER BY b.kode_buku;

-- @shot ss_p10_j03_terlambat_kembali
-- J03 | KI-04 | Pengembalian mana yang terlambat, siapa peminjamnya, berapa hari, dan berapa dendanya?
-- Jalur ERD : anggota -> peminjaman -> detail_peminjaman -> pengembalian -> denda,
--             detail_peminjaman -> eksemplar_buku
-- Harapan  : 12 baris; 5 hari: PJM-..-00006 (AGT006), PJM-..-00008 (AGT008);
--            4 hari: 00004, 00022, 00025; 3 hari: 00002, 00012, 00014 (2 item),
--            00018; 2 hari: 00010, 00024. Denda = hari x 1000.
SELECT p.nomor_peminjaman, a.no_anggota, e.kode_eksemplar,
       dp.tgl_jatuh_tempo, g.tgl_kembali,
       DATEDIFF(g.tgl_kembali, dp.tgl_jatuh_tempo) AS hari_terlambat,
       d.jumlah_denda, d.status_bayar
FROM pengembalian g
JOIN detail_peminjaman dp ON dp.id_peminjaman = g.id_peminjaman
                         AND dp.id_eksemplar  = g.id_eksemplar
JOIN peminjaman p         ON p.id_peminjaman = dp.id_peminjaman
JOIN anggota a            ON a.id_anggota    = p.id_anggota
JOIN eksemplar_buku e     ON e.id_eksemplar  = dp.id_eksemplar
LEFT JOIN denda d         ON d.id_pengembalian = g.id_pengembalian
WHERE g.tgl_kembali > dp.tgl_jatuh_tempo
ORDER BY hari_terlambat DESC, p.nomor_peminjaman, e.kode_eksemplar;

-- @shot ss_p10_j04_denda_per_anggota
-- J04 | KI-05 | Laporan denda per anggota: total, sudah dibayar, dan tunggakan. [JOIN + agregasi]
-- Jalur ERD : anggota -> peminjaman -> pengembalian -> denda
--             (pengembalian.id_peminjaman menunjuk transaksi lewat FK komposit ke detail)
-- Harapan  : 10 anggota dengan denda > 0; AGT012 7000 (tunggakan 7000),
--            AGT013 6000 (dibayar 3000), AGT006 dan AGT008 5000; ...;
--            jumlah seluruh total = 41000, tunggakan = 33000.
SELECT a.no_anggota, a.nama_anggota,
       COUNT(*)                                                    AS catatan,
       SUM(d.jumlah_denda)                                         AS total_denda,
       SUM(IF(d.status_bayar = 'lunas', d.jumlah_denda, 0))        AS dibayar,
       SUM(IF(d.status_bayar = 'belum_bayar', d.jumlah_denda, 0))  AS tunggakan
FROM anggota a
JOIN peminjaman p   ON p.id_anggota      = a.id_anggota
JOIN pengembalian g ON g.id_peminjaman   = p.id_peminjaman
JOIN denda d        ON d.id_pengembalian = g.id_pengembalian
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
HAVING SUM(d.jumlah_denda) > 0
ORDER BY total_denda DESC, a.no_anggota;

-- @shot ss_p10_j05_tanpa_pasangan
-- J05 | KI-01/KI-02 | Anggota mana yang belum pernah meminjam, dan eksemplar mana
--                     yang belum pernah dipinjam? [LEFT JOIN ... IS NULL]
-- Jalur ERD : anggota -> peminjaman (0..N); eksemplar_buku -> detail_peminjaman (0..N)
-- Harapan  : anggota: AGT018 (daftar 2026-11-12); eksemplar: EKS023, EKS024 (BUK-017).
SELECT a.no_anggota, a.nama_anggota, a.tgl_daftar_anggota, a.status_anggota
FROM anggota a
LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota
WHERE p.id_peminjaman IS NULL;
SELECT e.kode_eksemplar, b.kode_buku, b.judul_buku, e.status_eksemplar
FROM eksemplar_buku e
JOIN buku b                    ON b.id_buku = e.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
WHERE dp.id_peminjaman IS NULL
ORDER BY e.kode_eksemplar;

-- @shot ss_p10_j06_self_join_penerbit
-- J06 | KI-02 | Pasangan judul dari penerbit yang sama (bahan rak/pameran per penerbit). [SELF JOIN]
-- Jalur ERD : buku -> buku (pasangan pada kolom penerbit_buku, b1.id_buku < b2.id_buku)
-- Harapan  : 10 pasangan: Andi Publisher 3 (003-006, 003-009, 006-009),
--            Informatika Press 3 (001-004, 001-008, 004-008), Elex Media 1
--            (005-010), Media Komputindo 1 (002-007), Penerbit Cakrawala 1
--            (013-015), Penerbit Lentera Ilmu 1 (011-017).
SELECT b1.penerbit_buku, b1.kode_buku AS buku_1, b2.kode_buku AS buku_2,
       LEFT(b1.judul_buku, 28) AS judul_1, LEFT(b2.judul_buku, 28) AS judul_2
FROM buku b1
JOIN buku b2 ON b2.penerbit_buku = b1.penerbit_buku
            AND b1.id_buku < b2.id_buku
ORDER BY b1.penerbit_buku, b1.kode_buku, b2.kode_buku;

-- @shot ss_p10_j07_beban_petugas
-- J07 | PB-03/PB-04 | Berapa transaksi yang dilayani dan pengembalian yang dicatat setiap petugas?
-- Jalur ERD : peminjaman <- petugas -> pengembalian (dua relasi anak dari petugas)
-- Harapan  : p06 2 pinjam / 11 kembali, p08 3 / 9, p02 3 / 6, p03 7 / 1,
--            p05 6 / 1, petugas lain 1 / 1. COUNT(*) ikut ditampilkan untuk
--            menunjukkan pelipatan (p08 = 27, p06 = 22, p02 = 18).
SELECT t.kode_petugas, t.nama_petugas,
       COUNT(DISTINCT p.id_peminjaman)   AS transaksi_dilayani,
       COUNT(DISTINCT g.id_pengembalian) AS pengembalian_dicatat,
       COUNT(*)                          AS baris_join_salah
FROM petugas t
LEFT JOIN peminjaman p   ON p.id_petugas = t.id_petugas
LEFT JOIN pengembalian g ON g.id_petugas = t.id_petugas
GROUP BY t.id_petugas, t.kode_petugas, t.nama_petugas
ORDER BY pengembalian_dicatat DESC, t.kode_petugas;
