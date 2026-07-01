# Migrasi Schematic

Legacy schematic table memiliki `size`, sequence `data`, probability, `force_place`, `param2`, dan `yslice_prob`.

Converter:

```text
Lua table -> normalized voxel volume -> canonical node aliases -> anchors -> metadata -> .blb
```

Perbedaan orientation `mts_save` dan `mts_save_up` harus dinormalisasi. Probability disimpan dalam placement/generation layer, bukan menghilangkan node secara permanen saat import.

Tree mapgen dan from-sapling dapat berbagi geometry tetapi berbeda `force_place`, growth anchor, dan environment policy.
