# Bab 1 Fondasi DevSecOps

## Tujuan dan lingkungan

Menetapkan baseline alat dan direktori kerja pada Debian serta memahami bagaimana bukti mendukung keputusan keamanan. Acuan praktikum ada di [Bab 1](../../bab-01.md).

## Langkah dan hasil

```bash
mkdir -p ~/devsecops-lab/{app,policy,reports,sbom,keys}
cd ~/devsecops-lab
docker version
docker compose version
```

Perintah pertama menyiapkan lokasi aplikasi, kebijakan, laporan, SBOM, dan material kunci. Dua perintah terakhir mencatat versi klien, daemon, serta plugin Compose. Tangkapan layar laporan memperlihatkan bagian Client dan Server Docker Engine 29.8.1 serta Compose v5.5.1.

![Output versi Docker dan Docker Compose](assets/screenshots/01-versi-docker.png)

Keluaran historis menunjukkan bahwa klien dapat berkomunikasi dengan daemon saat perintah dijalankan. Opsi keamanan host dan permission direktori perlu dicatat terpisah sebelum hasil baseline dinyatakan lengkap.

## Evaluasi

DevSecOps menempatkan kontrol keamanan sepanjang siklus pengembangan. Scanner membantu mendeteksi masalah. Pemilik risiko menentukan prioritas, pengembang memperbaiki temuan, dan tim platform menjaga build serta registry. Keputusan yang dapat diaudit memerlukan hubungan antara artefak, versi alat, konfigurasi, waktu, dan hasil verifikasi. Contohnya adalah log gate yang menunjukkan rilis diblokir, verifikasi signature pada digest artefak, atau waiver dengan pemilik dan tanggal kedaluwarsa.
