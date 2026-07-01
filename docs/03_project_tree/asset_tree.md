# Asset Tree

```text
assets/
├── source/
│   ├── blender/
│   ├── svg/
│   ├── ui/
│   ├── audio/
│   ├── textures/
│   └── fonts/
├── generated/
│   ├── models/
│   ├── textures/
│   ├── atlases/
│   ├── audio/
│   └── manifests/
└── licenses/
```

File sumber tidak boleh ditaruh langsung di `game/mods/*/models`. Pipeline build menyalin atau mengonversi output final, membuat hash, serta menyusun attribution.

Setiap aset wajib memiliki asal/lisensi yang dapat ditelusuri.
