# Networking dan Replikasi

Luanti menangani replikasi node/entity dasar. BerryLantie menambahkan protokol domain melalui state yang dikirim selektif.

## Prinsip

- Kirim hanya data yang dibutuhkan pemain.
- Jangan mengirim lokasi exact pemain yang tidak mengizinkan trace.
- Creator asset dikirim berdasarkan hash dan cache.
- Pair interaction menggunakan server anchor dan client interpolation.
- UI besar meminta halaman data, bukan seluruh database.

## Interest management

- Nearby: entity dan interaksi fisik.
- Property scope: ACL ringkas untuk area aktif.
- Social scope: status yang diizinkan.
- Creator scope: asset yang terlihat atau sedang diedit.

## Revisi

State mutable menggunakan revision:

```lua
{entity_id = "pet_21", revision = 18, state = {...}}
```

Client mengabaikan update revision lebih lama.
