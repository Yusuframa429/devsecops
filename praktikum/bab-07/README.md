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

## Integrasi PostgreSQL Bab 6 dan dashboard Grafana

Pastikan database Bab 6 dan stack Bab 7 berjalan. Skrip berikut menghubungkan database ke jaringan monitoring dan memberi role Grafana hak baca pada skema `logs`.

```bash
bash scripts/connect-bab6.sh
python3 scripts/verify-grafana.py
```

Verifier menguji konfigurasi dashboard dan kesehatan datasource melalui API Grafana, lalu menjalankan query agregat PostgreSQL dengan role dashboard. Hasil pengujian lokal menunjukkan lima panel berhasil dimuat, kedua datasource sehat, dan role `grafana_reader` membaca 207 record log dengan hak SELECT serta tanpa hak INSERT.

[Bukti verifikasi datasource](evidence/grafana-datasource.txt)

![Dashboard Grafana lokal menampilkan tiga target sehat dan metrik CPU serta memori](assets/screenshots/02-grafana-dashboard.png)
