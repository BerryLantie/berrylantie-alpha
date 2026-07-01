# Server Authority

Server adalah sumber kebenaran untuk:

- inventory dan material;
- posisi final placement;
- parcel dan properti;
- ACL/key/consent;
- friendship dan trust;
- ownership/adoption hewan;
- hasil ActiveCraft;
- UGC acceptance dan hash;
- transaksi ekonomi;
- audit dan moderation actions.

Client boleh melakukan:

- preview placement;
- smoothing kamera;
- local animation prediction;
- ghost tracing;
- editor viewport;
- UI filtering;
- cache media yang tervalidasi.

## Pola request

```text
Client intent
 -> server validate identity
 -> validate permission
 -> validate state/revision
 -> validate cost/material
 -> apply atomically
 -> emit event
 -> reply authoritative result
```

Request harus memiliki nonce/correlation ID agar retry tidak menggandakan transaksi.
