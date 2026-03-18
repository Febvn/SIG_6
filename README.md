# Laporan Praktikum Sistem Informasi Geografis
## Pertemuan 6: Indexing Spasial dan Optimasi Query

### Disusun Oleh:
- **Nama:** Febrian Valentino Nugroho
- **NIM:** 123140034
- **Program Studi:** Teknik Informatika
- **Mata Kuliah:** Sistem Informasi Geografis (SIG)

---

## I. Tujuan Praktikum
1. Mahasiswa memahami pentingnya spatial indexing untuk meningkatkan performa pencarian data geografis dalam jumlah besar.
2. Mahasiswa mampu membuat dan mengelola indeks spasial menggunakan metode GiST (Generalized Search Tree).
3. Mahasiswa mampu menganalisis rencana eksekusi query (*query plan*) menggunakan perintah `EXPLAIN ANALYZE`.
4. Mahasiswa mampu menerapkan teknik optimasi query, seperti penggunaan `ST_DWithin` sebagai pengganti `ST_Distance`.
5. Mahasiswa memahami konsep filter dua tahap (*Bounding Box* dan *Exact Filter*).

## II. Alat dan Bahan
1. PostgreSQL dengan ekstensi PostGIS.
2. pgAdmin 4.
3. Dataset praktikum sebelumnya (fasilitas_publik, jalan, wilayah).

## III. Langkah Kerja & SQL Query

### 3.1. Analisis Query Tanpa Index (Baseline)
Sebelum membuat indeks, kita akan menjalankan query pencarian fasilitas dalam jarak tertentu dan melihat berapa waktu yang dibutuhkan.

```sql
EXPLAIN ANALYZE 
SELECT nama, jenis 
FROM fasilitas_publik 
WHERE ST_Distance(geom::geography, ST_MakePoint(105.266, -5.397)::geography) < 1000;
```
![Bukti Analisis Query Tanpa Index](PHOTO/1_Analisis%20Query%20Tanpa%20Index%20(Baseline).JPG)

### 3.2. Membuat Spatial Index (GiST)
Kita akan membuat indeks pada kolom `geom` di semua tabel utama untuk mempercepat pencarian berbasis koordinat.

```sql
CREATE INDEX idx_fasilitas_geom ON fasilitas_publik USING GIST (geom);
-- Membuat index untuk tabel jalan
CREATE INDEX idx_jalan_geom ON jalan USING GIST (geom);
-- Membuat index untuk tabel wilayah
CREATE INDEX idx_wilayah_geom ON wilayah USING GIST (geom);
```
![Bukti Membuat Spatial Index](PHOTO/2_.%20Membuat%20Spatial%20Index%20(GiST).JPG)

### 3.3. Analisis Query Setelah Indexing
Jalankan kembali query yang sama dengan langkah 3.1 untuk membandingkan kecepatannya.

```sql
EXPLAIN ANALYZE 
SELECT nama, jenis 
FROM fasilitas_publik 
WHERE ST_Distance(geom::geography, ST_MakePoint(105.266, -5.397)::geography) < 1000;
```
![Bukti Analisis Query Setelah Indexing](PHOTO/3_Analisis%20Query%20Setelah%20Indexing.JPG)

### 3.4. Optimasi Menggunakan ST_DWithin
Salah satu best practice di PostGIS adalah menggunakan `ST_DWithin` karena fungsi ini secara otomatis memanfaatkan indeks spasial (Bounding Box), berbeda dengan `ST_Distance`.

```sql
EXPLAIN ANALYZE 
SELECT nama, jenis 
FROM fasilitas_publik 
WHERE ST_DWithin(geom::geography, ST_MakePoint(105.266, -5.397)::geography, 1000);
```
![Bukti Optimasi Menggunakan ST_DWithin](PHOTO/4_Optimasi%20Menggunakan%20ST_DWithin.JPG)

## IV. Hasil dan Pembahasan

### 4. Analisis EXPLAIN ANALYZE
![Hasil Analisis](PHOTO/hasil.JPG)

**Pembahasan:**
1. **Sequential Scan vs Index Scan:** Pada query awal (3.1), database harus membaca seluruh baris data satu per satu (*Sequential Scan*). Setelah indeks GiST dibuat, database hanya perlu mencari di dalam struktur pohon indeks, sehingga waktu eksekusi turun drastis.
2. **Konsep Bounding Box:** Indeks GiST bekerja dengan membungkus setiap geometri dalam kotak persegi (*Bounding Box*). Pencarian awal dilakukan dengan membandingkan kotak-kotak tersebut secara cepat sebelum melakukan perhitungan presisi pada koordinat aslinya.
3. **Optimasi ST_DWithin:** Hasil praktikum menunjukkan bahwa `ST_DWithin` memberikan performa yang lebih konsisten karena fungsi ini dirancang khusus untuk bekerja bersama indeks GIST melalui operator `&&`.

## V. Kesimpulan
Pemberian indeks pada kolom geometri adalah langkah wajib dalam pengelolaan database spasial profesional. Tanpa indeks, performa sistem akan menurun secara eksponensial seiring bertambahnya jumlah data. Penggunaan metode GiST Index dan fungsi yang mendukung indeks seperti `ST_DWithin` terbukti dapat memangkas waktu pencarian data secara signifikan, yang sangat krusial untuk aplikasi real-time seperti peta navigasi atau sistem pelacakan.

**Repository GitHub:** [https://github.com/Febvn/SIG_6](https://github.com/Febvn/SIG_6)
