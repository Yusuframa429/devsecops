# Bab 6 Centralized Logging

Konfigurasi berasal dari lab Ubuntu yang digunakan saat praktikum. Generator mengirim event melalui Fluent Bit ke PostgreSQL. Direktori `queries/` memuat analisis utama, sedangkan `exercises/` memuat latihan parsing, redaksi, dan retensi. Gunakan [materi dosen](../../bab-06.md) dan [cheatsheet](../../cheatsheets/bab-06-cs.md) sebagai rujukan.

Siapkan `.env` dari contoh dengan nilai lokal. Periksa konfigurasi sebelum memulai lab.

```bash
docker compose --env-file .env.example config --quiet
```

Perintah tersebut memvalidasi konfigurasi Compose. Pada pengujian runtime 16 Desember 2026, PostgreSQL dihentikan dan generator berjalan selama 25 detik. Sesudah pemulihan, query PostgreSQL menunjukkan jumlah record naik dari 117 ke 184. [Keluaran uji buffering](evidence/2026-12-16-buffering.txt)

Uji ini menunjukkan record baru tersimpan setelah database pulih. Hitungan agregat mencakup log setelah layanan kembali aktif. Pengujian tersebut belum mengukur duplikasi maupun membuktikan bahwa setiap event dalam rentang outage diterima.
