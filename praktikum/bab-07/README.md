# Bab 7 Monitoring Resource

Konfigurasi dari lab Ubuntu mencakup Prometheus, cAdvisor, Node Exporter, serta provisioning dan dashboard Grafana. Lihat [materi dosen](../../bab-07.md) dan [cheatsheet](../../cheatsheets/bab-07-cs.md) untuk skenario pengujian.

Siapkan `.env` dari contoh dan sesuaikan akses Grafana terhadap database Bab 6. Periksa konfigurasi sebelum menjalankan stack.

```bash
docker compose --env-file .env.example config --quiet
```

Validasi tersebut memeriksa Compose. Status target scrape, hasil query, dan panel Grafana perlu diverifikasi pada runtime.
