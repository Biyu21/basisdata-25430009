# Praktikum Basis Data

## Identitas Mahasiswa

- **Nama:** Abbiyu Hashfi Dzakwan
- **NPM:** `25430009`
- **Kelas:** `A`

## Deskripsi Proyek

Proyek ini merupakan proyek praktikum Basis Data yang dikerjakan secara individu dan dikembangkan secara bertahap dari Pertemuan 1 sampai Pertemuan 16.

Proyek menggunakan tema **Sistem Informasi Perpustakaan AHD** dengan nama basis data `perpus_009`. Pengembangan proyek mencakup analisis kebutuhan data, pemodelan ERD, normalisasi, implementasi struktur basis data, pengujian constraint, pembuatan kueri, serta dokumentasi praktikum.

## Struktur Proyek

Struktur berikut disesuaikan dengan berkas yang ada di repositori saat ini.

```text
basisdata-25430009/
├── README.md
├── p01_lingkungan_25430009.sql
├── p02_kebutuhan_data_25430009.md
├── p03_erd_25430009.drawio
├── p04_erd_25430009.drawio
├── p04_normalisasi_25430009.md
├── p05_ddl_25430009.sql
├── p05_erd_fisik_25430009.drawio
├── p06_data_25430009.sql
├── p06_uji_25430009.sql
├── p06_uji_25430009.md
├── p06_latihan_25430009.sql
├── p05_data_awal_25430009.sql
├── p07_percobaan_25430009.sql
├── p07_kueri_25430009.sql
├── p07_latihan_25430009.sql
├── install_uts_25430009.sql
├── p08_uts_25430009.md
├── p08_verifikasi_25430009.sql
├── p08_modifikasi_25430009.sql
├── p09_data_25430009.sql
├── p09_percobaan_25430009.sql
├── p09_agregasi_25430009.sql
├── p09_latihan_25430009.sql
├── p10_percobaan_25430009.sql
├── p10_join_25430009.sql
├── p10_latihan_25430009.sql
├── Laporan/
│   ├── p01_laporan_25430009.md
│   ├── p02_laporan_25430009.md
│   ├── p03_laporan_25430009.md
│   ├── p04_laporan_25430009.md
│   ├── p05_laporan_25430009.md
│   ├── p06_laporan_25430009.md
│   ├── p07_laporan_25430009.md
│   ├── p08_laporan_25430009.md
│   ├── p09_laporan_25430009.md
│   └── p10_laporan_25430009.md
└── Screenshots/
    ├── p03_erd_25430009.png
    ├── p04_erd_25430009.png
    ├── p05_erd_fisik_25430009.png
    ├── Screenshot_20261002_083752.png
    ├── Screenshot_20261002_083828.png
    ├── Screenshot_20261002_103733.png
    ├── Screenshot_20261002_104056.png
    ├── Screenshot_20261002_105046.png
    ├── Screenshot_20261002_105409.png
    ├── Screenshot_20261002_105501.png
    ├── Screenshot_20261002_111329.png
    ├── Screenshot_20261002_111450.png
    ├── Screenshot_20261002_111742.png
    ├── Screenshot_20261002_111833.png
    ├── Screenshot_20261002_111911.png
    ├── ss_p05_01_hasil_import.jpg
    ├── ss_p05_02_show_create_table.jpg
    ├── ss_p05_03_uji_fk.jpg
    ├── ss_p05_04_uji_unique.jpg
    ├── ss_p05_05_uji_check.jpg
    ├── ss_p06_01_jumlah_baris.jpg
    ├── ss_p06_02_transaksi_baru.jpg
    ├── ss_p06_03_denda.jpg
    ├── ss_p06_04_status_eksemplar.jpg
    ├── ss_p06_05_latihan_arsip.jpg
    ├── ss_p06_uj01.jpg … ss_p06_uj16.jpg
    ├── ss_p07_*.jpg   (tangkapan Command Prompt, Pertemuan 7)
    ├── ss_p08_*.jpg   (instalasi bersih dan simulasi modifikasi)
    ├── ss_p09_*.jpg   (agregasi)
    └── ss_p10_*.jpg   (JOIN)
```

## Daftar Pekerjaan Praktikum

| Pertemuan | Kegiatan | Berkas utama |
|---|---|---|
| 1 | Persiapan lingkungan basis data | `p01_lingkungan_25430009.sql`, `Laporan/p01_laporan_25430009.md` |
| 2 | Analisis kebutuhan data dan aturan bisnis | `p02_kebutuhan_data_25430009.md`, `Laporan/p02_laporan_25430009.md` |
| 3 | Pemodelan ERD konseptual | `p03_erd_25430009.drawio`, `Screenshots/p03_erd_25430009.png`, `Laporan/p03_laporan_25430009.md` |
| 4 | Normalisasi UNF–3NF, dependensi fungsional, pemeriksaan BCNF, dan nilai turunan | `p04_normalisasi_25430009.md`, `p04_erd_25430009.drawio`, `Screenshots/p04_erd_25430009.png`, `Laporan/p04_laporan_25430009.md` |
| 5 | Implementasi DDL, constraint, pengujian, dan ERD fisik | `p05_ddl_25430009.sql`, `p05_erd_fisik_25430009.drawio`, `Screenshots/p05_erd_fisik_25430009.png`, `Laporan/p05_laporan_25430009.md` |
| 6 | Pengisian data sampel dengan DML, mode aman, dan skenario uji positif/negatif | `p06_data_25430009.sql`, `p06_uji_25430009.sql`, `p06_uji_25430009.md`, `p06_latihan_25430009.sql`, `Laporan/p06_laporan_25430009.md` |
| 7 | Kueri satu tabel: `SELECT`, penyaringan, fungsi skalar; 14 kueri berkomentar KI dan hasil yang diharapkan | `p07_kueri_25430009.sql`, `p07_percobaan_25430009.sql`, `p07_latihan_25430009.sql`, `Laporan/p07_laporan_25430009.md` |
| 8 | UTS Proyek Tahap 1: skrip instalasi satu perintah, uji instalasi bersih, ringkasan Milestone 1–7 | `install_uts_25430009.sql`, `p05_data_awal_25430009.sql`, `p08_uts_25430009.md`, `p08_verifikasi_25430009.sql`, `p08_modifikasi_25430009.sql`, `Laporan/p08_laporan_25430009.md` |
| 9 | Agregasi, `GROUP BY`, `HAVING`, `WITH ROLLUP`, `ONLY_FULL_GROUP_BY`; 7 laporan ringkasan | `p09_data_25430009.sql`, `p09_agregasi_25430009.sql`, `p09_percobaan_25430009.sql`, `p09_latihan_25430009.sql`, `Laporan/p09_laporan_25430009.md` |
| 10 | `INNER`/`LEFT`/self `JOIN`, JOIN + agregasi, perkalian Kartesius; 7 kueri lintas tabel dengan jalur ERD | `p10_join_25430009.sql`, `p10_percobaan_25430009.sql`, `p10_latihan_25430009.sql`, `Laporan/p10_laporan_25430009.md` |
| 11–16 | Pengembangan lanjutan sesuai modul praktikum | Akan ditambahkan sesuai tahapan pengerjaan |

## ERD Pertemuan 3 — Konseptual

ERD konseptual menggambarkan entitas, atribut, kunci, relasi, dan kardinalitas pada Sistem Informasi Perpustakaan berdasarkan analisis kebutuhan awal.

![ERD Konseptual Sistem Informasi Perpustakaan — Pertemuan 3](Screenshots/p03_erd_25430009.png)

- **Sumber diagram yang dapat diedit:** [`p03_erd_25430009.drawio`](p03_erd_25430009.drawio)
- **Laporan:** [`Laporan/p03_laporan_25430009.md`](Laporan/p03_laporan_25430009.md)

## ERD Pertemuan 4 — Hasil Normalisasi

Diagram ini menampilkan rancangan relasi hasil normalisasi yang digunakan sebagai dasar penyesuaian sebelum implementasi DDL.

![ERD hasil normalisasi — Pertemuan 4](Screenshots/p04_erd_25430009.png)

- **Sumber diagram yang dapat diedit:** [`p04_erd_25430009.drawio`](p04_erd_25430009.drawio)
- **Dokumen normalisasi:** [`p04_normalisasi_25430009.md`](p04_normalisasi_25430009.md)
- **Laporan:** [`Laporan/p04_laporan_25430009.md`](Laporan/p04_laporan_25430009.md)

## ERD Pertemuan 5 — Fisik

ERD fisik menggambarkan implementasi struktur basis data Perpustakaan AHD. Diagram perlu sesuai dengan struktur yang benar-benar diterapkan di database `perpus_009`, termasuk tabel, kolom, primary key, foreign key, dan constraint unik yang relevan.

![ERD fisik Sistem Informasi Perpustakaan — Pertemuan 5](Screenshots/p05_erd_fisik_25430009.png)

- **Sumber diagram yang dapat diedit:** [`p05_erd_fisik_25430009.drawio`](p05_erd_fisik_25430009.drawio)
- **Skrip DDL:** [`p05_ddl_25430009.sql`](p05_ddl_25430009.sql)
- **Laporan:** [`Laporan/p05_laporan_25430009.md`](Laporan/p05_laporan_25430009.md)

## Data Sampel dan Pengujian Pertemuan 6

Data sampel Pertemuan 6 melanjutkan isi `perpus_009` hasil Pertemuan 5 (MySQL 8.4.3, Laragon). Tambahannya 7 anggota, 6 judul buku, 12 eksemplar, 10 transaksi peminjaman pada 4 tanggal (`10 × P`, P = 1), 18 item, 13 pengembalian, dan 4 denda, sehingga total menjadi anggota 17, petugas 10, buku 16, eksemplar 22, peminjaman 20, detail 28, pengembalian 23, dan denda 14. Setelah Latihan E.1 memindahkan AGT016 ke tabel `anggota_arsip`, isi `anggota` menjadi 16. Skenario uji dijalankan di tab SQL phpMyAdmin (setiap uji di-`ROLLBACK`) dan didokumentasikan pada `p06_uji_25430009.md`: 16 skenario, 15 LULUS, 1 GAGAL yang dicatat sebagai utang desain untuk Modul 14.

- **Skrip data:** [`p06_data_25430009.sql`](p06_data_25430009.sql)
- **Skenario uji:** [`p06_uji_25430009.md`](p06_uji_25430009.md), [`p06_uji_25430009.sql`](p06_uji_25430009.sql)
- **Latihan pengarsipan:** [`p06_latihan_25430009.sql`](p06_latihan_25430009.sql)
- **Laporan:** [`Laporan/p06_laporan_25430009.md`](Laporan/p06_laporan_25430009.md)
- **Bukti phpMyAdmin:** `Screenshots/ss_p06_01_jumlah_baris.jpg` sampai `ss_p06_05_latihan_arsip.jpg`, serta `ss_p06_uj01.jpg` sampai `ss_p06_uj16.jpg` (satu gambar per skenario uji)

## Kueri Pertemuan 7

Empat belas kueri satu tabel menjawab bagian KI-01 sampai KI-05 yang dapat dijawab dari satu tabel. Setiap kueri diberi komentar kode KI, pertanyaan, dan hasil yang diharapkan sebelum dijalankan. Dua hasil berbeda dari harapan dan dicatat: id eksemplar tidak sama dengan nomor kodenya, dan nama hari mula-mula berbahasa Inggris.

- **Kueri milestone:** [`p07_kueri_25430009.sql`](p07_kueri_25430009.sql)
- **Laporan:** [`Laporan/p07_laporan_25430009.md`](Laporan/p07_laporan_25430009.md)

## Instalasi Ulang dan UTS Pertemuan 8

Basis data proyek dapat dibangun dari nol dengan satu perintah dari folder repositori:

```text
mysql -u root -p < p01_lingkungan_25430009.sql   (sekali: basis data + akun dev_009)
mysql -u root -p < install_uts_25430009.sql      (P05 DDL + data awal + data P06 + latihan P06)
mysql -u dev_009 -p < p09_data_25430009.sql      (opsional: data November untuk P09–P10)
```

Data awal P05, yang sebelumnya hanya ada di dump phpMyAdmin, kini tersedia sebagai `p05_data_awal_25430009.sql`. Instalasi bersih pada `perpus_009_uji` berhasil pada percobaan pertama dan isinya identik dengan `perpus_009` (verifikasi `EXCEPT` dua arah).

- **Ringkasan Milestone 1–7:** [`p08_uts_25430009.md`](p08_uts_25430009.md)
- **Laporan:** [`Laporan/p08_laporan_25430009.md`](Laporan/p08_laporan_25430009.md)

## Agregasi Pertemuan 9 dan JOIN Pertemuan 10

Pertemuan 9 menambah 6 transaksi November (total 26 transaksi, 38 item, 17 denda), satu anggota, dan satu judul baru yang belum pernah dipinjam. Tujuh laporan ringkasan memakai `HAVING` dan `WITH ROLLUP` di bawah `ONLY_FULL_GROUP_BY`. Pertemuan 10 menjawab KI lintas tabel dengan 7 kueri `JOIN` (lima tabel, `LEFT JOIN` data tanpa pasangan, self join, dan JOIN + agregasi), masing-masing dengan jalur ERD.

- **Laporan ringkasan:** [`p09_agregasi_25430009.sql`](p09_agregasi_25430009.sql), [`Laporan/p09_laporan_25430009.md`](Laporan/p09_laporan_25430009.md)
- **Kueri JOIN:** [`p10_join_25430009.sql`](p10_join_25430009.sql), [`Laporan/p10_laporan_25430009.md`](Laporan/p10_laporan_25430009.md)

## Dokumentasi dan Bukti Praktikum

Laporan praktikum disimpan pada folder `Laporan/`. Gambar ERD dan tangkapan layar bukti pelaksanaan disimpan pada folder `Screenshots/`. Nama file pada tautan Markdown harus sama persis dengan nama file di repositori agar gambar dapat terlihat pada VS Code Preview dan GitHub.

Bukti pengujian Pertemuan 5 meliputi hasil implementasi, tampilan `SHOW CREATE TABLE`, pengujian foreign key, pengujian UNIQUE, dan pengujian CHECK. Tangkapan layar yang digunakan pada laporan sebaiknya berasal dari eksekusi sebenarnya.

Bukti Pertemuan 6 diambil dari phpMyAdmin Laragon dengan akun `dev_009`. Isinya meliputi jumlah baris per tabel, transaksi baru, denda, status eksemplar, hasil Latihan E.1, dan 16 skenario uji positif/negatif.

Bukti Pertemuan 7–10 diambil dari Command Prompt dengan klien `mysql` (akun `dev_009`; akun `root` untuk instalasi dan basis data uji). Setiap gambar memuat baris prompt dengan tanggal/jam sistem dan NPM, hasil `CURRENT_USER()` dan `NOW()`, teks kueri, serta hasilnya.

## Teknologi dan Perangkat

- **DBMS:** MySQL 8.4.3 (Laragon).
- **Pemodelan ERD:** Draw.io (diagrams.net).
- **Dokumentasi:** Markdown.
- **Kontrol versi:** Git dan GitHub.

## Status Proyek

Dokumentasi dan berkas utama untuk Pertemuan 1–10 telah tersedia. Pengembangan berikutnya akan dilanjutkan sesuai modul Pertemuan 11–16, lalu diperbarui seiring penyelesaian setiap pertemuan.
