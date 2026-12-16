# Bab 2 Instalasi Docker dan Image Web Statis

## Tujuan dan lingkungan

Memasang Docker Engine pada Ubuntu dan membuat image web statis turunan Nginx. Lihat [Bab 2](../../bab-02.md) untuk langkah instalasi lengkap.

## Konfigurasi dan pengujian

Laporan sumber menggunakan `nginx:1.26-alpine` sebagai base image dan menyalin `index.html` sebagai layer tambahan pada `pens-web:1.0`. Perintah berikut dapat dipakai untuk mengulangi pengecekan dari direktori web yang berisi Dockerfile dan halaman statis.

```bash
docker build -t pens-web:1.0 .
docker run --rm -p 127.0.0.1:8080:80 pens-web:1.0
```

`docker build` menghasilkan image dengan tag yang disebutkan. `-p` menerbitkan port 80 container pada port loopback host 8080. Dari terminal lain, gunakan `curl -fsS http://127.0.0.1:8080/` untuk membaca halaman.

- [Halaman bawaan Nginx](assets/screenshots/01-halaman-nginx.png) memperlihatkan respons web dari image dasar.
- [Halaman Docker Lab PENS](assets/screenshots/02-web-statis.png) memperlihatkan konten statis hasil kustomisasi. Bilah browser dipotong untuk menyembunyikan alamat internal.

## Evaluasi

Tag image dapat berpindah sehingga pencatatan digest membantu reproduksibilitas. Docker memakai containerd untuk siklus hidup container dan runc sebagai runtime OCI yang berinteraksi dengan kernel. Keanggotaan grup Docker memberikan kewenangan tinggi terhadap host. VM menyediakan kernel guest tersendiri, sedangkan container berbagi kernel host. Instruksi `EXPOSE` mendokumentasikan port dan publikasi port dilakukan oleh `-p` atau konfigurasi Compose.
