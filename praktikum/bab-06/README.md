# Bab 6 Centralized Logging

Konfigurasi berasal dari lab Ubuntu yang digunakan saat praktikum. Generator mengirim event melalui Fluent Bit ke PostgreSQL. Direktori `queries/` memuat analisis utama, sedangkan `exercises/` memuat latihan parsing, redaksi, dan retensi. Gunakan [materi dosen](../../bab-06.md) dan [cheatsheet](../../cheatsheets/bab-06-cs.md) sebagai rujukan.

Siapkan `.env` dari contoh dengan nilai lokal. Periksa konfigurasi sebelum memulai lab.

```bash
docker compose --env-file .env.example config --quiet
```

Perintah tersebut memvalidasi konfigurasi Compose. Hasil runtime untuk aliran log, perintah SQL, redaksi, dan buffering masih perlu direkam.
