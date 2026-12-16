# Praktikum Centralized Logging PMB

Portal Flask menerima pendaftaran sintetis. Worker memproses pendaftaran dan Fluent Bit mengirim log dari layanan ke PostgreSQL. Database transaksi dan database log berjalan terpisah. Skenario lengkap tersedia di [panduan lab](UPSTREAM.md).

## Menjalankan lab

Jalankan dari direktori ini pada Bash dengan Docker Compose.

```bash
bash scripts/setup.sh
bash scripts/validate.sh
docker compose up -d --wait
bash scripts/demo-normal.sh
bash scripts/demo-incident.sh
bash scripts/demo-normal.sh
bash scripts/verify.sh
```

Setup membuat kredensial lokal untuk akun sintetis student. Nilai login tersedia sebagai LAB_LOGIN_PASSWORD di .env. Biarkan semua perintah memakai nama proyek Compose yang sama dengan konfigurasi tersebut supaya pengujian menemukan stack yang sedang berjalan. Portal tersedia di loopback pada port 8080.

## Hasil lokal

Pengujian pada 16 Desember 2026 memakai Docker 29.9.3 dan Ubuntu WSL. Tiga unit test lulus. Build berhasil, portal dan endpoint Fluent Bit merespons, dan tiga transaksi sintetis diverifikasi.

| Pengujian | Hasil teramati |
| --- | --- |
| Baseline | `VERIFIED` dalam satu percobaan |
| Timeout dependency | `FAILED` dengan kode `VERIFY-TIMEOUT` setelah tiga percobaan |
| Recovery | Transaksi baru `VERIFIED` dalam satu percobaan |
| Centralized logging | Tiga transaksi dan 125 record log tercatat saat verifikasi |
| Kerahasiaan log | Skrip verifikasi lulus pada indikator yang diperiksa |
| Outage backend log | Transaksi ketika database log berhenti tetap `VERIFIED`. Setelah database pulih, kronologi transaksi ditemukan dan jumlah log naik dari 234 menjadi 245. |

Untuk mengulang skenario outage dan menyimpan hasil SQL serta metrik buffering, jalankan `bash scripts/run-practicum.sh`. Uji ini mencakup outage singkat dan satu transaksi backlog.

![Portal PMB menampilkan formulir login untuk akun sintetis](assets/screenshots/01-portal-pmb.png)

[Keluaran skenario](evidence/2026-12-16/results.txt) · [Unit test](evidence/2026-12-16/unit-tests.txt) · [Pemeriksaan log](evidence/2026-12-16/secret-check.txt)
