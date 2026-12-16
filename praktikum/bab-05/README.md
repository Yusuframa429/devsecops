# Bab 5 PostgreSQL, Backup, dan Restore

## Tujuan dan lingkungan

Menjalankan PostgreSQL dan pgAdmin menggunakan Docker Compose, memeriksa data awal dan persistensi volume, serta menguji backup dan restore. Acuan ada di [Bab 5](../../bab-05.md) dan [cheatsheet](../../cheatsheets/bab-05-cs.md).

## Langkah

1. Siapkan konfigurasi lokal dari template lingkungan dan definisikan PostgreSQL, pgAdmin, serta volume data.
2. Validasi daftar layanan dengan `docker compose config --services`, jalankan stack, lalu periksa skema dan data awal.
3. Ulangi pemeriksaan setelah startup ulang untuk menguji persistensi volume.
4. Jalankan `bash scripts/backup.sh`, periksa checksum, dan uji restore pada database terpisah dengan `scripts/restore-test.sh`.

## Bukti dan pembacaan hasil

- [Daftar layanan](assets/screenshots/01-layanan-compose.png) menampilkan `postgres-db` dan `pgadmin`.
- [Hasil backup dan checksum](assets/screenshots/02-backup-checksum.png) menampilkan berkas dump yang dibuat, berkas checksum, dan hasil `OK` dari `sha256sum --check`.
- Laporan Word juga memperlihatkan tiga baris data sintetis yang sama pada database sumber dan hasil restore. Bukti ini menunjukkan kesesuaian hasil pada tabel sampel. Dump dan baris data tidak dipublikasikan di laporan.

## Kesimpulan

Checksum memeriksa integritas berkas backup, sedangkan query pada database hasil restore menguji apakah data sampel dapat dibaca kembali. Gunakan kedua pemeriksaan untuk menilai hasil pencadangan.
