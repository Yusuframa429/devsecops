# Tugas 1 Infrastruktur Virtualisasi Proxmox

## Tujuan

Identifikasi peran perangkat pada jaringan praktikum, lalu siapkan satu mesin virtual Debian dan satu container Debian di Proxmox VE. Dokumentasikan konfigurasi waktu pada lingkungan yang digunakan.

## Topologi dan lingkungan

Router utama menghubungkan jaringan praktikum ke uplink. Switch backbone mendistribusikan koneksi ke router kelompok. Proxmox VE menyediakan lingkungan virtualisasi yang diakses dari jaringan kelompok. Laporan sumber mengusulkan NAT dan beberapa kemungkinan penempatan host Proxmox sebagai analisis topologi. Konfigurasi NAT dan keanggotaan cluster belum terverifikasi.

Proxmox VE menjalankan mesin virtual melalui KVM dan container melalui LXC. Mesin virtual menggunakan kernel Debian sendiri. Container menjalankan ruang pengguna Debian dengan kernel host.

## Langkah pengerjaan

1. Identifikasi antarmuka WAN, sambungan backbone, dan koneksi perangkat ke jaringan kelompok.
2. Buat VM Debian. Pilih media instalasi dan tinjau pengaturan sistem, disk, CPU, memori, dan jaringan sebelum konfirmasi.
3. Buat container Debian. Pilih templat lalu tinjau pengaturan umum, disk, CPU, memori, jaringan, dan DNS sebelum konfirmasi.
4. Tinjau pengaturan NTP pada klien dan container sesuai bagian sinkronisasi waktu di laporan sumber.

## Bukti dan verifikasi

| Bukti sumber | Cara membaca |
| --- | --- |
| [Pengaturan memori VM](assets/screenshots/01-memori-vm.png) | Tab Memory memperlihatkan alokasi 4096 MiB. |
| [Pengaturan disk LXC](assets/screenshots/02-disk-lxc.png) | Tab Disks memperlihatkan root filesystem pada penyimpanan `local-lvm` dengan ukuran 30 GiB. |
| [Pengaturan CPU LXC](assets/screenshots/03-cpu-lxc.png) | Tab CPU memperlihatkan alokasi satu core. |

Tangkapan layar membuktikan nilai yang disiapkan di wizard. Laporan sumber memperlihatkan klien NTP pada status `waiting`, sehingga sinkronisasi belum dapat dinyatakan berhasil dari rekaman tersebut. Detail jaringan internal dan tampilan yang memuat kredensial dikeluarkan dari versi publik.

## Kesimpulan

Proxmox menyediakan alur terpisah untuk menyiapkan VM dan container. Verifikasi akhir tetap memerlukan pemeriksaan boot, konektivitas, serta sumber waktu dari masing-masing instance.
