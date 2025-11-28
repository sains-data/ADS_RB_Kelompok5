
# Introduction

Dalam projek ini, kita ingin mengetahui apakah ada perbedaan rata-rata durasi belajar per-
minggu mahasiswa Insitut Teknologi Sumatera antara program studi Fakultas Sains, Fakultas Teknis, dan Fakultas lainnya yang tidak dapat di-generelasasikan.

## Latar Belakang

Penelitian ini dilaksanakan untuk melakukan tugas besar pada kelas Analisis Data Statistik, dimana kita mahasiswa diminta untuk menganalisis data dari survey menggunakan metode - metode statistik yang telah dipelajari dalam kelas dan menunjukkan bahwa mahasiswa mampu meng-implementasi metode statistik pada sebuah kasus.

## Metodologi

Metode utama yang kita gunakan adalah *ANOVA (Analysis Of Variance)* untuk mengetahui apakah perbedaan antar rata-rata program studi *statistically significant*. Setelah itu kita akan menggunakan *Tukey Test* untuk melihat setiap pasangan program studi apakah memiliki perbedaan rata-rata pada tiap pasangannya.

## Key Findings

- Tidak ada perbedaan rata-rata antar program studi menggunakan ANOVA.
- Menggunakan Tukey Test, setiap pasangan perbedaan rata-rata tidak signikan secara statistik.
- Pada tiap program studi, observasi mengandung outlier yang memiliki nilai yang sama.
- Fakultas Sains memiliki rata-rata jam belajar per-minggu paling kecil, jika dibandingkan grup lainnya.


# How to get started

1. Copy the repo
2. Buat projek R baru pada *base repo*
3. Jalankan skrip R

Dependencies:

- R version 4.4.3
- gplots_3.2.0  
- readr_2.1.5   
- stringr_1.5.2 
- ggplot2_4.0.0 
- dplyr_1.1.4  
