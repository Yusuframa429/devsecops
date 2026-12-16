# Bab 4 Reverse Proxy dan Terminasi TLS

## Tujuan dan arsitektur

Menempatkan Nginx di depan Apache dan aplikasi Flask. Nginx menangani HTTPS di sisi klien dan meneruskan rute web serta API ke layanan yang sesuai. Lihat [Bab 4](../../bab-04.md).

## Langkah dan pengujian

Laporan sumber mencakup penyiapan direktori konfigurasi, halaman Apache, aplikasi Flask, Dockerfile, rute Nginx, dan sertifikat lab. Setelah Compose dijalankan, layanan diperiksa melalui halaman web, respons API, dan pemeriksaan sertifikat.

```bash
docker compose config --services
docker compose up -d --build
curl --cacert certs/lab.crt -i https://localhost:8443/api/health
openssl s_client -connect localhost:8443 -servername localhost </dev/null
```

Contoh `curl` di atas memeriksa layanan menggunakan sertifikat lab sebagai trust anchor. Sesuaikan lokasi sertifikat publik dengan konfigurasi lokal. Rekaman eksekusi sumber menggunakan `curl -k` untuk menguji respons endpoint dan mencatat bahwa sertifikatnya self-signed. Status HTTP 200 dan isi `healthy` membuktikan rute backend merespons. Bukti tersebut belum mencakup validasi trust browser.

![Respons endpoint HTTPS dan metadata sertifikat lab](assets/screenshots/01-uji-https.png)

## Kesimpulan

Proxy berhasil meneruskan permintaan HTTPS ke aplikasi pada pengujian sumber. Kunci privat dan tangkapan layar yang memuat material sensitif tidak disertakan.
