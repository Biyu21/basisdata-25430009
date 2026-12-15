-- =====================================================================
-- Pertemuan 7 - Langkah Percobaan (D) diterapkan pada proyek Perpustakaan AHD
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
-- Basis data : perpus_009 (MySQL 8.4.3, Laragon) - isi hasil P06 + Latihan E.1
--
-- Buku memakai studi kasus Kopma. Seperti di P06, langkah yang sama
-- diterapkan pada data proyek. Semua kueri hanya membaca (SELECT).
-- Tanggal acuan CURDATE() = tanggal eksekusi (15-12-2026).
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

USE perpus_009;

-- @shot ss_p07_d01_padanan_ki03
-- D.1 langkah 1 (padanan KI-03 Kopma "barang di bawah stok minimum"):
-- Pertanyaan: item pinjaman mana yang sudah melewati jatuh tempo dan belum
--             kembali, diurutkan dari yang paling lama terlambat?
-- Harapan   : 5 baris (status_detail = 'dipinjam'); 3 item jatuh tempo
--             2026-10-09 (67 hari) di atas, 2 item jatuh tempo 2026-10-27 (49 hari).
SELECT id_peminjaman, id_eksemplar, tgl_jatuh_tempo,
       DATEDIFF(CURDATE(), tgl_jatuh_tempo) AS hari_terlambat
FROM detail_peminjaman
WHERE status_detail = 'dipinjam'
  AND tgl_jatuh_tempo < CURDATE()
ORDER BY hari_terlambat DESC, id_peminjaman, id_eksemplar;

-- @shot ss_p07_d02_penyaringan
-- D.1 langkah 2: tiga penyaringan lain (IN, BETWEEN, IS NULL)
-- (a) IN      : buku kategori Pemrograman atau Basis Data.
--     Harapan : BUK-001, BUK-002, BUK-003 (3 baris).
SELECT kode_buku, judul_buku, kategori_buku
FROM buku
WHERE kategori_buku IN ('Pemrograman', 'Basis Data')
ORDER BY kode_buku;
-- (b) BETWEEN : transaksi pada rentang 14-21 September 2026.
--     Harapan : 6 transaksi (00011-00016).
SELECT nomor_peminjaman, tgl_pinjam, status_peminjaman
FROM peminjaman
WHERE tgl_pinjam BETWEEN '2026-09-14' AND '2026-09-21'
ORDER BY tgl_pinjam, nomor_peminjaman;
-- (c) IS NULL : denda yang belum memiliki tanggal bayar.
--     Harapan : 7 baris (5 denda P05 + 2 denda P06), semua belum_bayar.
SELECT id_denda, id_pengembalian, jumlah_denda, status_bayar, tgl_bayar
FROM denda
WHERE tgl_bayar IS NULL
ORDER BY id_denda;

-- @shot ss_p07_ta1_alias_where
-- Titik Analisis 1: alias kolom dipakai di WHERE -> ERROR 1054.
SELECT id_peminjaman, id_eksemplar,
       DATEDIFF(CURDATE(), tgl_jatuh_tempo) AS hari_terlambat
FROM detail_peminjaman
WHERE hari_terlambat > 0;
-- Syarat setara tanpa alias: ulangi ekspresinya di WHERE.
SELECT id_peminjaman, id_eksemplar,
       DATEDIFF(CURDATE(), tgl_jatuh_tempo) AS hari_terlambat
FROM detail_peminjaman
WHERE DATEDIFF(CURDATE(), tgl_jatuh_tempo) > 0
  AND status_detail = 'dipinjam';

-- @shot ss_p07_d03_label_anggota
-- D.2 langkah 3: anggota yang namanya mengandung huruf "a", label mudah dibaca.
-- Harapan : 5 anggota dengan tgl daftar terbaru: AGT015, AGT014, AGT013,
--           AGT012, AGT011; hp tidak ada yang "-" (semua anggota punya HP).
SELECT CONCAT(nama_anggota, ' (', no_anggota, ')')      AS anggota,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y')      AS tgl_daftar,
       IFNULL(no_hp_anggota, '-')                       AS hp,
       CASE status_anggota WHEN 'aktif' THEN 'Boleh meminjam (AB-02)'
                           ELSE 'Tidak boleh meminjam' END AS keterangan
FROM anggota
WHERE nama_anggota LIKE '%a%'
ORDER BY tgl_daftar_anggota DESC
LIMIT 5;

-- @shot ss_p07_ta2_null
-- Titik Analisis 2: perbandingan dengan NULL.
-- (a) "= NULL" selalu bernilai UNKNOWN -> 0 baris.
SELECT kode_buku, judul_buku, isbn_buku FROM buku WHERE isbn_buku = NULL;
-- (b) Cara benar: IS NULL -> BUK-016.
SELECT kode_buku, judul_buku, isbn_buku FROM buku WHERE isbn_buku IS NULL;
-- (c) NULL berbeda dengan string kosong ''.
SELECT SUM(isbn_buku IS NULL) AS isbn_null,
       SUM(isbn_buku = '')    AS isbn_kosong,
       COUNT(isbn_buku)       AS isbn_terisi,
       COUNT(*)               AS total_buku
FROM buku;

-- @shot ss_p07_d04_lama_keanggotaan
-- D.3 langkah 4: lama keanggotaan (hari) dan kategori baru (< 180 hari) / lama.
-- Harapan : 16 baris; hanya AGT015 (daftar 2026-08-03, 134 hari) "baru",
--           sisanya "lama"; AGT017 paling lama (806 hari).
SELECT no_anggota, nama_anggota, tgl_daftar_anggota,
       DATEDIFF(CURDATE(), tgl_daftar_anggota) AS lama_hari,
       IF(DATEDIFF(CURDATE(), tgl_daftar_anggota) < 180, 'baru', 'lama') AS kategori
FROM anggota
ORDER BY lama_hari DESC;

-- @shot ss_p07_d05_denda_per_baris
-- D.3 langkah 5 (padanan subtotal per baris detail nota):
-- Hitungan per baris pada denda: hari terlambat = jumlah_denda / tarif_harian.
-- Harapan : 14 baris; hari_terlambat 0, 2, 3, 4, atau 5; hari x tarif = jumlah_denda.
SELECT id_denda, id_pengembalian, tarif_harian,
       FLOOR(jumlah_denda / tarif_harian)                  AS hari_terlambat,
       FLOOR(jumlah_denda / tarif_harian) * tarif_harian   AS hitung_ulang,
       jumlah_denda, status_bayar
FROM denda
ORDER BY id_denda;
