# Bab 9 IAM dengan Keycloak

## Tujuan dan arsitektur

Keycloak menangani autentikasi OpenID Connect dan aplikasi Flask memakai realm roles untuk mengotorisasi endpoint. PostgreSQL menyimpan state Keycloak pada volume Compose. Sisi browser menggunakan Authorization Code dan PKCE S256. Lihat [Bab 9](../../bab-09.md) dan [cheatsheet](../../cheatsheets/bab-09-cs.md).

```bash
bash scripts/generate-env.sh
bash scripts/validate-lab.sh
docker compose up -d --build --wait
```

Gunakan `http://localhost:5000` untuk aplikasi dan `http://keycloak.localhost:8080` sebagai issuer yang dikonfigurasi. Kredensial sintetis dibuat di `.env` lokal. Simpan nilai rahasia di file lokal tersebut.

## Troubleshooting

Layer PostgreSQL Alpine dan Keycloak lama gagal menjalankan file bawaan setelah unduhan sebelumnya terputus. PostgreSQL 17.11 varian Debian dan Keycloak 26.7.3 berhasil menjalankan entrypoint atau Java pada uji image. Flask juga memerlukan `requests` agar integrasi Authlib dapat diimpor.

Flask dan Keycloak memakai jaringan tambahan untuk memublikasikan port loopback pada Docker Desktop. Database hanya bergabung dengan jaringan internal. Mapper realm menyertakan peran aplikasi pada ID token yang divalidasi Authlib.

## Hasil pengujian

Discovery OIDC mengembalikan issuer yang diharapkan, termasuk setelah restart Keycloak. Keycloak mengiklankan S256, dan permintaan login dari Flask membawa challenge PKCE S256. Tanpa sesi, akses ke `/viewer` dialihkan. Skenario browser menggunakan dua akun sintetis dan sesi terpisah.

| Akun lab | `/viewer` | `/admin` |
| --- | --- | --- |
| `mahasiswa1` | HTTP 200 | HTTP 403 |
| `adminlab` | HTTP 200 | HTTP 200 |

Untuk menjalankan uji browser, gunakan Python dengan Playwright dan Microsoft Edge, lalu jalankan `python scripts/verify-rbac.py`. Uji juga memastikan logout menghapus sesi aplikasi. Sesi Keycloak memiliki masa berlaku dan mekanisme logout tersendiri.

[Discovery OIDC](evidence/2026-12-16-oidc.txt) · [Keluaran uji RBAC](evidence/2026-12-16-rbac.txt) · [Akses admin ditolak untuk viewer](assets/screenshots/rbac-mahasiswa1.png) · [Akses admin diterima](assets/screenshots/rbac-adminlab.png)
