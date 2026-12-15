-- =====================================================================
-- Pertemuan 8 - Verifikasi instalasi bersih
-- Nama : Abbiyu Hashfi Dzakwan | NPM : 25430009 | Kelas : A
--
-- Membandingkan isi perpus_009 (basis data kerja) dengan perpus_009_uji
-- (hasil install_uts_25430009.sql pada basis data kosong). Perbandingan
-- memakai kunci alami (no_anggota, kode_buku, kode_eksemplar,
-- nomor_peminjaman, kode_petugas), bukan id AUTO_INCREMENT, karena id
-- boleh berbeda selama relasinya sama. Dijalankan dengan akun root karena
-- membaca dua basis data.
-- Harapan: setiap baris bernilai 0 pada kedua arah selisih.
-- Baris "-- @shot" hanya penanda pemotongan tangkapan layar CMD.
-- =====================================================================

-- @shot ss_p08_03_verifikasi_isi
SELECT 'anggota' AS tabel,
  (SELECT COUNT(*) FROM (
     SELECT no_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota FROM perpus_009.anggota
     EXCEPT
     SELECT no_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota FROM perpus_009_uji.anggota) x) AS hanya_di_kerja,
  (SELECT COUNT(*) FROM (
     SELECT no_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota FROM perpus_009_uji.anggota
     EXCEPT
     SELECT no_anggota, nama_anggota, alamat_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota FROM perpus_009.anggota) x) AS hanya_di_uji
UNION ALL
SELECT 'buku',
  (SELECT COUNT(*) FROM (
     SELECT kode_buku, isbn_buku, judul_buku, penulis_buku, penerbit_buku, tahun_terbit_buku, kategori_buku FROM perpus_009.buku
     EXCEPT
     SELECT kode_buku, isbn_buku, judul_buku, penulis_buku, penerbit_buku, tahun_terbit_buku, kategori_buku FROM perpus_009_uji.buku) x),
  (SELECT COUNT(*) FROM (
     SELECT kode_buku, isbn_buku, judul_buku, penulis_buku, penerbit_buku, tahun_terbit_buku, kategori_buku FROM perpus_009_uji.buku
     EXCEPT
     SELECT kode_buku, isbn_buku, judul_buku, penulis_buku, penerbit_buku, tahun_terbit_buku, kategori_buku FROM perpus_009.buku) x)
UNION ALL
SELECT 'eksemplar_buku',
  (SELECT COUNT(*) FROM (
     SELECT e.kode_eksemplar, b.kode_buku, e.kondisi_eksemplar, e.status_eksemplar
     FROM perpus_009.eksemplar_buku e JOIN perpus_009.buku b ON b.id_buku = e.id_buku
     EXCEPT
     SELECT e.kode_eksemplar, b.kode_buku, e.kondisi_eksemplar, e.status_eksemplar
     FROM perpus_009_uji.eksemplar_buku e JOIN perpus_009_uji.buku b ON b.id_buku = e.id_buku) x),
  (SELECT COUNT(*) FROM (
     SELECT e.kode_eksemplar, b.kode_buku, e.kondisi_eksemplar, e.status_eksemplar
     FROM perpus_009_uji.eksemplar_buku e JOIN perpus_009_uji.buku b ON b.id_buku = e.id_buku
     EXCEPT
     SELECT e.kode_eksemplar, b.kode_buku, e.kondisi_eksemplar, e.status_eksemplar
     FROM perpus_009.eksemplar_buku e JOIN perpus_009.buku b ON b.id_buku = e.id_buku) x)
UNION ALL
SELECT 'peminjaman',
  (SELECT COUNT(*) FROM (
     SELECT p.nomor_peminjaman, a.no_anggota, t.kode_petugas, p.tgl_pinjam, p.status_peminjaman
     FROM perpus_009.peminjaman p
     JOIN perpus_009.anggota a ON a.id_anggota = p.id_anggota
     JOIN perpus_009.petugas t ON t.id_petugas = p.id_petugas
     EXCEPT
     SELECT p.nomor_peminjaman, a.no_anggota, t.kode_petugas, p.tgl_pinjam, p.status_peminjaman
     FROM perpus_009_uji.peminjaman p
     JOIN perpus_009_uji.anggota a ON a.id_anggota = p.id_anggota
     JOIN perpus_009_uji.petugas t ON t.id_petugas = p.id_petugas) x),
  (SELECT COUNT(*) FROM (
     SELECT p.nomor_peminjaman, a.no_anggota, t.kode_petugas, p.tgl_pinjam, p.status_peminjaman
     FROM perpus_009_uji.peminjaman p
     JOIN perpus_009_uji.anggota a ON a.id_anggota = p.id_anggota
     JOIN perpus_009_uji.petugas t ON t.id_petugas = p.id_petugas
     EXCEPT
     SELECT p.nomor_peminjaman, a.no_anggota, t.kode_petugas, p.tgl_pinjam, p.status_peminjaman
     FROM perpus_009.peminjaman p
     JOIN perpus_009.anggota a ON a.id_anggota = p.id_anggota
     JOIN perpus_009.petugas t ON t.id_petugas = p.id_petugas) x)
UNION ALL
SELECT 'detail_peminjaman',
  (SELECT COUNT(*) FROM (
     SELECT p.nomor_peminjaman, e.kode_eksemplar, d.tgl_jatuh_tempo, d.status_detail
     FROM perpus_009.detail_peminjaman d
     JOIN perpus_009.peminjaman p ON p.id_peminjaman = d.id_peminjaman
     JOIN perpus_009.eksemplar_buku e ON e.id_eksemplar = d.id_eksemplar
     EXCEPT
     SELECT p.nomor_peminjaman, e.kode_eksemplar, d.tgl_jatuh_tempo, d.status_detail
     FROM perpus_009_uji.detail_peminjaman d
     JOIN perpus_009_uji.peminjaman p ON p.id_peminjaman = d.id_peminjaman
     JOIN perpus_009_uji.eksemplar_buku e ON e.id_eksemplar = d.id_eksemplar) x),
  (SELECT COUNT(*) FROM (
     SELECT p.nomor_peminjaman, e.kode_eksemplar, d.tgl_jatuh_tempo, d.status_detail
     FROM perpus_009_uji.detail_peminjaman d
     JOIN perpus_009_uji.peminjaman p ON p.id_peminjaman = d.id_peminjaman
     JOIN perpus_009_uji.eksemplar_buku e ON e.id_eksemplar = d.id_eksemplar
     EXCEPT
     SELECT p.nomor_peminjaman, e.kode_eksemplar, d.tgl_jatuh_tempo, d.status_detail
     FROM perpus_009.detail_peminjaman d
     JOIN perpus_009.peminjaman p ON p.id_peminjaman = d.id_peminjaman
     JOIN perpus_009.eksemplar_buku e ON e.id_eksemplar = d.id_eksemplar) x)
UNION ALL
SELECT 'pengembalian+denda',
  (SELECT COUNT(*) FROM (
     SELECT p.nomor_peminjaman, e.kode_eksemplar, t.kode_petugas, g.tgl_kembali, g.kondisi_kembali,
            dn.tarif_harian, dn.jumlah_denda, dn.status_bayar, dn.tgl_bayar
     FROM perpus_009.pengembalian g
     JOIN perpus_009.peminjaman p ON p.id_peminjaman = g.id_peminjaman
     JOIN perpus_009.eksemplar_buku e ON e.id_eksemplar = g.id_eksemplar
     JOIN perpus_009.petugas t ON t.id_petugas = g.id_petugas
     LEFT JOIN perpus_009.denda dn ON dn.id_pengembalian = g.id_pengembalian
     EXCEPT
     SELECT p.nomor_peminjaman, e.kode_eksemplar, t.kode_petugas, g.tgl_kembali, g.kondisi_kembali,
            dn.tarif_harian, dn.jumlah_denda, dn.status_bayar, dn.tgl_bayar
     FROM perpus_009_uji.pengembalian g
     JOIN perpus_009_uji.peminjaman p ON p.id_peminjaman = g.id_peminjaman
     JOIN perpus_009_uji.eksemplar_buku e ON e.id_eksemplar = g.id_eksemplar
     JOIN perpus_009_uji.petugas t ON t.id_petugas = g.id_petugas
     LEFT JOIN perpus_009_uji.denda dn ON dn.id_pengembalian = g.id_pengembalian) x),
  (SELECT COUNT(*) FROM (
     SELECT p.nomor_peminjaman, e.kode_eksemplar, t.kode_petugas, g.tgl_kembali, g.kondisi_kembali,
            dn.tarif_harian, dn.jumlah_denda, dn.status_bayar, dn.tgl_bayar
     FROM perpus_009_uji.pengembalian g
     JOIN perpus_009_uji.peminjaman p ON p.id_peminjaman = g.id_peminjaman
     JOIN perpus_009_uji.eksemplar_buku e ON e.id_eksemplar = g.id_eksemplar
     JOIN perpus_009_uji.petugas t ON t.id_petugas = g.id_petugas
     LEFT JOIN perpus_009_uji.denda dn ON dn.id_pengembalian = g.id_pengembalian
     EXCEPT
     SELECT p.nomor_peminjaman, e.kode_eksemplar, t.kode_petugas, g.tgl_kembali, g.kondisi_kembali,
            dn.tarif_harian, dn.jumlah_denda, dn.status_bayar, dn.tgl_bayar
     FROM perpus_009.pengembalian g
     JOIN perpus_009.peminjaman p ON p.id_peminjaman = g.id_peminjaman
     JOIN perpus_009.eksemplar_buku e ON e.id_eksemplar = g.id_eksemplar
     JOIN perpus_009.petugas t ON t.id_petugas = g.id_petugas
     LEFT JOIN perpus_009.denda dn ON dn.id_pengembalian = g.id_pengembalian) x);
