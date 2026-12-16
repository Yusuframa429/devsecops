# Bab 7 Monitoring Resource

Konfigurasi dari lab Ubuntu mencakup Prometheus, cAdvisor, Node Exporter, serta provisioning dan dashboard Grafana. Lihat [materi dosen](../../bab-07.md) dan [cheatsheet](../../cheatsheets/bab-07-cs.md) untuk skenario pengujian.

Siapkan `.env` dari contoh dan sesuaikan akses Grafana terhadap database Bab 6. Periksa konfigurasi sebelum menjalankan stack.

```bash
docker compose --env-file .env.example config --quiet
```

## Hasil runtime

Setelah pemindahan disk Docker pada 16 Desember 2026, cAdvisor sempat gagal menemukan mount cgroup. Konfigurasi memakai namespace cgroup host untuk membaca metrik host melalui runtime Docker. Sesudah container dibuat ulang, Prometheus dan Grafana merespons, ketiga target scrape berstatus `up`, empat kueri PromQL mengembalikan data, dan `promtool` memvalidasi konfigurasi serta kedua berkas aturan. Skrip juga memberi waktu agar scrape pertama selesai sebelum menilai status target.

[Keluaran verifikasi monitoring](evidence/2026-12-16-monitoring.txt)

![Ketiga target Prometheus berstatus UP pada stack lokal](assets/screenshots/01-prometheus-targets.png)

Pemeriksaan ini mencakup kesehatan Grafana dan data Prometheus. Integrasi datasource PostgreSQL dan panel Grafana belum diperiksa sampai tingkat tampilan.
