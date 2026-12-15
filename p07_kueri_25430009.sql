-- =====================================================================
-- Pertemuan 7 - Milestone Proyek 7: Kueri Satu Tabel
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi hasil P06 + Latihan E.1
--
-- Setiap kueri diberi: kode KI (P02 bagian 6), pertanyaan sehari-hari, dan
-- hasil yang diharapkan yang ditulis SEBELUM kueri dijalankan. Jika hasil
-- nyata berbeda, perbedaannya dicatat pada baris "Hasil nyata".
-- Tanggal acuan CURDATE() = tanggal eksekusi 15-12-2026.
--
-- KI proyek:
--   KI-01 Daftar anggota aktif
--   KI-02 Daftar koleksi buku dan jumlah eksemplarnya
--   KI-03 Daftar buku yang sedang dipinjam
--   KI-04 Daftar peminjaman yang terlambat dikembalikan
--   KI-05 Laporan denda anggota
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p07_q01
-- Q01 | KI-01 | Siapa saja anggota yang masih aktif (boleh meminjam, AB-02)?
-- Harapan : 15 baris, AGT001-AGT015. AGT017 (nonaktif) tidak muncul;
--           AGT016 sudah dipindah ke anggota_arsip pada P06.
SELECT no_anggota, nama_anggota, no_hp_anggota, tgl_daftar_anggota
FROM anggota
WHERE status_anggota = 'aktif'
ORDER BY no_anggota;

-- @shot ss_p07_q02
-- Q02 | KI-01 | Tampilkan label anggota "NAMA (NO)" dalam huruf kapital,
--               tanggal daftar format Indonesia, dan wilayah kecamatan.
--               [fungsi string: CONCAT, UPPER, SUBSTRING_INDEX; tanggal: DATE_FORMAT]
-- Harapan : 16 baris. Wilayah = teks setelah koma terakhir alamat;
--           anggota P05 hanya "Metro", anggota P06 "Metro Pusat/Barat/...".
SELECT CONCAT(UPPER(nama_anggota), ' (', no_anggota, ')')        AS anggota,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y')               AS tgl_daftar,
       TRIM(SUBSTRING_INDEX(alamat_anggota, ',', -1))            AS wilayah,
       status_anggota
FROM anggota
ORDER BY no_anggota;

-- @shot ss_p07_q03
-- Q03 | KI-01 | Anggota mana yang tinggal di Metro Barat atau Metro Timur? [LIKE]
-- Harapan : 3 baris: AGT012 (Metro Barat), AGT013 (Metro Timur),
--           AGT017 (Metro Barat, nonaktif).
SELECT no_anggota, nama_anggota, alamat_anggota, status_anggota
FROM anggota
WHERE alamat_anggota LIKE '%Metro Barat%'
   OR alamat_anggota LIKE '%Metro Timur%'
ORDER BY no_anggota;

-- @shot ss_p07_q04
-- Q04 | KI-02 | Judul apa saja yang termasuk koleksi bidang komputer? [IN]
-- Harapan : 7 baris: BUK-001, BUK-002 (Pemrograman), BUK-003 (Basis Data),
--           BUK-005 (Jaringan), BUK-008 (Web), BUK-011, BUK-012 (Teknologi Informasi).
SELECT kode_buku, judul_buku, kategori_buku
FROM buku
WHERE kategori_buku IN ('Pemrograman', 'Basis Data', 'Jaringan', 'Web', 'Teknologi Informasi')
ORDER BY kategori_buku, kode_buku;

-- @shot ss_p07_q05
-- Q05 | KI-02 | Judul mana yang belum memiliki ISBN (data katalog belum lengkap)? [IS NULL]
-- Harapan : 1 baris: BUK-016 "Kumpulan Cerpen Senja di Metro".
SELECT kode_buku, judul_buku, penulis_buku, penerbit_buku,
       IFNULL(isbn_buku, '(belum ada ISBN)') AS isbn
FROM buku
WHERE isbn_buku IS NULL;

-- @shot ss_p07_q06
-- Q06 | KI-02 | Judul terbitan 2021-2023 diurutkan dari yang terbaru,
--               beserta umur terbitan (tahun ini - tahun terbit). [BETWEEN, YEAR]
-- Harapan : 10 baris: 2023 (BUK-002, BUK-008, BUK-013), 2022 (BUK-001,
--           BUK-005, BUK-009, BUK-014), 2021 (BUK-003, BUK-006, BUK-015).
SELECT kode_buku, judul_buku, tahun_terbit_buku,
       YEAR(CURDATE()) - tahun_terbit_buku AS umur_tahun
FROM buku
WHERE tahun_terbit_buku BETWEEN 2021 AND 2023
ORDER BY tahun_terbit_buku DESC, kode_buku;

-- @shot ss_p07_q07
-- Q07 | KI-02/KI-03 | Eksemplar mana yang saat ini tidak bisa dipinjam, dan apa
--                     sebabnya? [CASE]
-- Harapan : 8 baris: dipinjam EKS011, EKS013, EKS019, EKS020, EKS022;
--           perbaikan EKS004, EKS008, EKS021.
SELECT kode_eksemplar, kondisi_eksemplar, status_eksemplar,
       CASE status_eksemplar
         WHEN 'dipinjam'  THEN 'Sedang dipinjam anggota'
         WHEN 'perbaikan' THEN CONCAT('Diperbaiki (', REPLACE(kondisi_eksemplar, '_', ' '), ')')
         WHEN 'hilang'    THEN 'Hilang'
       END AS keterangan
FROM eksemplar_buku
WHERE status_eksemplar <> 'tersedia'
ORDER BY status_eksemplar, kode_eksemplar;

-- @shot ss_p07_q08
-- Q08 | KI-03 | Item pinjaman mana yang belum dikembalikan?
-- Harapan : 5 baris: (17, EKS013), (17, EKS020), (19, EKS019), (20, EKS011),
--           (20, EKS022). Tabel ini hanya menyimpan id; nama anggota dan
--           judul buku baru bisa ditampilkan dengan JOIN (Pertemuan 10).
SELECT id_peminjaman, id_eksemplar, tgl_jatuh_tempo, status_detail
FROM detail_peminjaman
WHERE status_detail = 'dipinjam'
ORDER BY id_peminjaman, id_eksemplar;
-- Hasil nyata: 5 baris sesuai, tetapi kolom id_eksemplar berisi 14, 21, 20,
--              12, 23 (bukan 13, 20, 19, 11, 22). Id AUTO_INCREMENT eksemplar
--              P06 bergeser 1 dari nomor kodenya, sehingga kode harus dibaca
--              lewat JOIN, tidak boleh ditebak dari id.

-- @shot ss_p07_q09
-- Q09 | KI-04 | Item mana yang terlambat dan berapa perkiraan dendanya jika
--               dikembalikan hari ini (Rp1.000/hari, AB-07)? [DATEDIFF, FORMAT]
-- Harapan : 5 baris; jatuh tempo 2026-10-09 -> 67 hari (Rp67.000),
--           jatuh tempo 2026-10-27 -> 49 hari (Rp49.000).
SELECT id_peminjaman, id_eksemplar, tgl_jatuh_tempo,
       DATEDIFF(CURDATE(), tgl_jatuh_tempo)                                   AS hari_terlambat,
       CONCAT('Rp', FORMAT(DATEDIFF(CURDATE(), tgl_jatuh_tempo) * 1000, 0, 'id_ID')) AS perkiraan_denda
FROM detail_peminjaman
WHERE status_detail = 'dipinjam'
  AND tgl_jatuh_tempo < CURDATE()
ORDER BY hari_terlambat DESC, id_peminjaman;

-- @shot ss_p07_q10
-- Q10 | KI-04 | Pengembalian apa saja yang tercatat pada Oktober 2026? [rentang tanggal]
-- Harapan : 4 baris: id_pengembalian 20, 21 (2026-10-01), 22 (2026-10-09),
--           23 (2026-10-12).
SELECT id_pengembalian, id_peminjaman, id_eksemplar, tgl_kembali, kondisi_kembali
FROM pengembalian
WHERE tgl_kembali >= '2026-10-01' AND tgl_kembali < '2026-11-01'
ORDER BY tgl_kembali, id_pengembalian;

-- @shot ss_p07_q11
-- Q11 | KI-05 | Denda mana yang belum dibayar, dalam format rupiah? [FORMAT, IS NULL]
-- Harapan : 7 baris: id 2 (Rp3.000), 4 (Rp4.000), 6 (Rp5.000), 8 (Rp5.000),
--           10 (Rp2.000), 13 (Rp3.000), 14 (Rp3.000); tgl_bayar semua NULL.
SELECT id_denda, id_pengembalian,
       CONCAT('Rp', FORMAT(jumlah_denda, 0, 'id_ID')) AS denda,
       status_bayar,
       IFNULL(DATE_FORMAT(tgl_bayar, '%d-%m-%Y'), '-')  AS tgl_bayar
FROM denda
WHERE status_bayar = 'belum_bayar'
ORDER BY id_denda;

-- @shot ss_p07_q12
-- Q12 | KI-05 | Lima denda terbesar beserta kategorinya
--               (ringan <= Rp3.000, sedang <= Rp5.000, berat > Rp5.000). [CASE, ORDER BY, LIMIT]
-- Harapan : id 6 (5000), 8 (5000), 4 (4000), 2 (3000), 11 (3000);
--           kategori: sedang, sedang, sedang, ringan, ringan.
SELECT id_denda, jumlah_denda,
       CASE WHEN jumlah_denda <= 3000 THEN 'ringan'
            WHEN jumlah_denda <= 5000 THEN 'sedang'
            ELSE 'berat' END AS kategori,
       status_bayar
FROM denda
WHERE jumlah_denda > 0
ORDER BY jumlah_denda DESC, id_denda
LIMIT 5;

-- @shot ss_p07_q13
-- Q13 | KI-03/KI-04 | Pada tanggal berapa saja perpustakaan mencatat transaksi? [DISTINCT]
-- Harapan : 14 tanggal: 2026-09-01 s.d. 2026-09-10 (data P05) serta
--           2026-09-14, 2026-09-21, 2026-10-02, 2026-10-20 (data P06).
-- Hasil nyata (percobaan pertama): 14 tanggal sesuai, tetapi DAYNAME()
--           mengembalikan nama hari bahasa Inggris (Tuesday, Monday, ...),
--           karena lc_time_names bawaan sesi = en_US.
-- Perbaikan: ubah bahasa nama hari/bulan untuk sesi ini ke id_ID.
SET lc_time_names = 'id_ID';
SELECT DISTINCT tgl_pinjam, DAYNAME(tgl_pinjam) AS hari
FROM peminjaman
ORDER BY tgl_pinjam;

-- @shot ss_p07_q14
-- Q14 | KI-04 | Transaksi mana yang masih aktif dan sudah berapa hari berjalan? [DATEDIFF, CASE]
-- Harapan : 3 baris: PJM-20261002-00017, PJM-20261002-00019 (74 hari),
--           PJM-20261020-00020 (56 hari); semuanya > 7 hari -> "lewat jatuh tempo".
SELECT nomor_peminjaman, tgl_pinjam,
       DATEDIFF(CURDATE(), tgl_pinjam) AS lama_hari,
       CASE WHEN DATEDIFF(CURDATE(), tgl_pinjam) > 7 THEN 'lewat jatuh tempo'
            ELSE 'masih dalam masa pinjam' END AS keterangan
FROM peminjaman
WHERE status_peminjaman = 'aktif'
ORDER BY tgl_pinjam, nomor_peminjaman;

-- =====================================================================
-- KI yang BELUM dapat dijawab utuh dengan satu tabel:
--   KI-02 jumlah eksemplar per judul   -> agregasi (P09) + JOIN buku (P10)
--   KI-03 judul + nama peminjam         -> JOIN 5 tabel (P10)
--   KI-04 keterlambatan yang sudah dikembalikan (tgl_kembali vs jatuh tempo
--         berada di dua tabel)          -> JOIN pengembalian-detail (P10)
--   KI-05 total denda per anggota       -> JOIN + SUM/GROUP BY (P09-P10)
-- =====================================================================
