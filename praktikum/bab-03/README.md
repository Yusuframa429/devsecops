# Bab 3 Jaringan dan Penyimpanan Compose

## Tujuan dan arsitektur

Menjalankan Nginx, Flask, dan PostgreSQL melalui Compose. Nginx meneruskan permintaan ke Flask. Flask menjalankan query terhadap PostgreSQL untuk endpoint kesehatan. Halaman statis tersedia melalui bind mount. Lihat [Bab 3](../../bab-03.md) untuk materi jaringan, volume, bind mount, dan tmpfs.

## Langkah dan verifikasi

Laporan sumber mencatat pembuatan `compose.yaml`, aplikasi Flask, Dockerfile dan konfigurasi Nginx, lalu validasi, startup, pengujian endpoint, dan pemeriksaan log.

```bash
docker compose config --services
docker compose up -d --build
curl -fsS http://localhost:8080/
curl -i http://localhost:8080/health
curl -fsS http://localhost:8080/static.html
docker compose logs --tail 100
```

- [Daftar layanan Compose](assets/screenshots/01-layanan-compose.png) menampilkan tiga layanan yang dikenali, yaitu `db`, `app`, dan `web`.
- [Output pengujian endpoint](assets/screenshots/02-verifikasi-endpoint.png) menunjukkan versi PostgreSQL dari respons utama, status HTTP 200 dengan `healthy` pada endpoint kesehatan, serta HTML dari bind mount. Hasil ini membuktikan alur permintaan melalui proxy, aplikasi, dan database pada eksekusi sumber.

## Evaluasi

User-defined bridge mendukung resolusi nama layanan dan pemisahan jaringan. Batasi cakupan bind mount dan gunakan mode read-only bila layanan hanya membaca file. Volume bernama bertahan setelah `docker compose down` dan dihapus dengan opsi `-v`. Kondisi `service_healthy` menunggu pemeriksaan kesiapan. Backup PostgreSQL sebaiknya dibuat dengan mekanisme basis data dan diuji melalui restore pada lingkungan terpisah.
