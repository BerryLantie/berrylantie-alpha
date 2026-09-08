# Berry Skin Converter — PNG ke OBJ + PNG untuk Luanti

Konverter offline untuk skin Minecraft-style menjadi:

- `nama.obj` — mesh karakter statis yang kompatibel dengan subset OBJ Luanti;
- `nama.png` — atlas tekstur yang sudah dinormalisasi;
- `nama.json` — metadata tipe model, ukuran, dan skala.

## Fitur

- Skin modern `64×64` dan kelipatan HD (`128×128`, `256×256`, dan seterusnya).
- Skin legacy `64×32` dan kelipatan HD; otomatis diperluas ke layout modern.
- Tipe lengan `classic/Steve` 4 piksel dan `slim/Alex` 3 piksel.
- Layer luar: topi, jaket, sleeve, dan celana.
- Hanya satu texture slot; tidak membuat `.mtl` karena Luanti tidak mendukung MTL untuk OBJ.
- Output sudah ditriangulasi dan memakai UV V-up standar yang dikonversi Luanti saat import.
- CLI Python dan halaman Web offline tanpa upload.

## CLI

```bash
python -m pip install -r requirements.txt
python berry_skin_converter.py skin.png -o hasil --model auto
```

Contoh slim manual:

```bash
python berry_skin_converter.py alex.png -o hasil --model slim --name archana_alex
```

Tanpa layer pakaian luar:

```bash
python berry_skin_converter.py skin.png -o hasil --no-overlay
```

Tinggi default adalah `18` unit mesh. Untuk entity Luanti, `10 unit mesh = 1 node`, sehingga tinggi visualnya sekitar `1,8 node`.

## Web offline

Buka `web/index.html` langsung di browser, pilih PNG, lalu unduh OBJ dan PNG hasil. Semua pemrosesan dilakukan lokal di browser.

## Memasang ke mod Luanti

Salin:

```text
nama.obj -> mod/models/nama.obj
nama.png -> mod/textures/nama.png
```

Lalu gunakan:

```lua
minetest.register_entity("my_mod:skin_preview", {
    initial_properties = {
        visual = "mesh",
        mesh = "nama.obj",
        textures = {"nama.png"},
        visual_size = {x = 1, y = 1},
        physical = false,
        pointable = true,
        collisionbox = {-0.35, 0, -0.35, 0.35, 1.8, 0.35},
        selectionbox = {-0.45, 0, -0.45, 0.45, 1.8, 0.45},
        backface_culling = true,
    },
})
```

Lihat `luanti_mod_example/` untuk contoh lengkap.

## Batas penting

OBJ hanya menyimpan geometri, UV, dan normal. Ia **tidak menyimpan skeleton atau animasi**. Output ini cocok untuk preview, patung, mannequin, NPC statis, atau tahap antara menuju Blender. Untuk karakter pemain/NPC yang berjalan dan menggerakkan tangan, rig output di Blender lalu ekspor ke glTF atau B3D.

## Kredit dan referensi

- Terinspirasi oleh antarmuka dan ide konversi model lengan dari `811Alex/MCSkinConverter` (MIT), tetapi generator OBJ pada proyek ini merupakan implementasi tersendiri.
- Rumus layout box UV mengikuti layout skin Minecraft yang umum dan pendekatan yang digunakan viewer open-source seperti skinview3d.
- Target OBJ mengikuti dokumentasi subset OBJ Luanti.

Lihat `THIRD_PARTY_NOTICES.md`.
