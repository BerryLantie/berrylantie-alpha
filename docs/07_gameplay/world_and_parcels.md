# World dan Parcel

Dunia tidak dibatasi 18 plot tetap. Parcel dapat dibentuk dari satu atau beberapa box/polygon-index yang didukung implementation.

Hierarchy:

```text
World -> Region -> Town -> Parcel -> Building -> Floor -> Room -> Facility -> Object
```

## Operasi

- claim/purchase;
- expand;
- split/merge;
- lease/borrow;
- co-own;
- transfer/gift;
- archive dormant property;
- designate public/community use.

Boundary placement memakai strict intersection dan optional clearance. Menyentuh garis dapat ditolak meskipun hanya sebagian kecil.
