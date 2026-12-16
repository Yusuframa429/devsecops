# Bab 8 Hardening Container dan Private Registry

## Tujuan dan komponen

Praktikum membangun aplikasi Flask, menjalankannya dengan pembatasan runtime, memindai image dengan Trivy, dan memeriksa distribusi melalui registry TLS lokal. Rujuk [Bab 8](../../bab-08.md) dan [cheatsheet revisi](../../cheatsheets/bab-08-cs.md).

Siapkan `.env` dari contoh dengan password registry lokal dan buat `secrets/app_secret.txt` sebelum menjalankan Compose. Skrip `generate-registry-assets.sh` membuat sertifikat dan hash autentikasi untuk lab.

```bash
bash scripts/generate-registry-assets.sh
docker compose build --pull app
docker compose up -d --wait app registry
bash scripts/verify-hardening.sh
bash scripts/scan-image.sh
```

## Pengujian lokal

Skrip hardening lulus 13 pemeriksaan, termasuk UID 10001, filesystem root read-only, tmpfs, penghapusan capability, seccomp, `NoNewPrivs`, pembatasan resource, dan akses ke secret file. Registry mengembalikan HTTP 401 untuk permintaan tanpa autentikasi. Klien tanpa CA lab menolak sertifikat.

Pemindaian pertama memblokir image karena temuan yang memiliki versi perbaikan. Image dibangun ulang dengan paket Debian yang diperbarui dan paket build Python yang tidak diperlukan di runtime dihapus. Pemindaian ulang lulus security gate Trivy untuk temuan HIGH/CRITICAL yang dapat diperbaiki. Trivy menghasilkan laporan, SBOM CycloneDX, dan checksum.

[Keluaran pemeriksaan hardening](evidence/2026-12-16-hardening.txt) · [Ringkasan Trivy](evidence/2026-12-16-trivy-summary.txt) · [SBOM CycloneDX](evidence/2026-12-16-sbom.cdx.json)

Pada Docker Desktop, push dan pull diuji memakai Skopeo dalam container terisolasi dengan CA lab. Digest konfigurasi dan delapan layer filesystem image hasil pull cocok dengan image yang dipindai. [Keluaran verifikasi registry](evidence/2026-12-16-registry.txt)

![Health endpoint aplikasi setelah image dibangun ulang](assets/screenshots/01-app-health.png)
