# Berry Archana Living AI — Complete v0.4

Paket mod siap pakai untuk Luanti 5.16.x. Versi ini mengganti gerakan `follow/wander` lama dengan navigasi bertahap, memori hambatan, tas milik Archana sendiri, pembelajaran konsep jembatan, serta world-edit yang dibatasi agar Archana tidak lagi menebang pohon atau merusak lingkungan secara acak.

## Instalasi

1. Tutup Luanti.
2. Hapus/nonaktifkan salinan lama `berry_tutorial`, `berry_tutor`, dan `berry_archana_living`.
3. Ekstrak folder `berry_archana_living` langsung ke:
   `games/berrylantie/mods/berry_archana_living/`
4. Pastikan jalurnya tepat:
   `.../mods/berry_archana_living/init.lua`
5. Jalankan world. `debug.txt` seharusnya memuat:
   - `[berry_cortex] safe semantic cortex loaded`
   - `[berry_archana_living] complete v0.4 loaded`

Model, tas, konsep, dan kemampuan navigasi disimpan dalam:
`<world>/berry_data/archana/archana_world.bldl`

## Perintah utama

- `/berry_call_archana` — membatalkan `jalan duluan/wander`, menetapkan owner, mereset rute lama, lalu membuat Archana benar-benar mencari jalan ke pemain.
- `/archana_follow`
- `/archana_wait`
- `/archana_wander` — eksplorasi frontier dengan radius yang bertambah seiring keberhasilan navigasi.
- `/berry_archana_bag` — lihat isi tas Archana.
- `/berry_give_archana [jumlah]` — berikan item yang sedang dipegang ke tas Archana.
- `/berry_archana_pickup` — minta Archana mengambil item jatuh terdekat ke tasnya sendiri.
- `/archana_bridge on|off`
- `/archana_softclear on|off`
- `/archana_autocollect on|off`
- `/archana_model` — lihat skill navigasi, keberhasilan, kegagalan, confidence jembatan, dan isi tas.
- `/archana_kill` — hapus tubuh Archana; BLDL dan tas tetap tersimpan.

## Perubahan perilaku

### Follow yang benar

`/berry_call_archana` selalu mengubah mode menjadi `follow`, walaupun sebelumnya `wander`. Saat masih jauh, target awal adalah posisi pemain sebenarnya. Setelah dekat, Archana kembali ke posisi alami di belakang/samping pemain.

### Navigasi dan dead end

Urutan penyelesaian hambatan:

1. A* ke target.
2. Cari detour kiri/kanan yang aman.
3. Lompat bila hanya satu blok.
4. Gunakan konsep jembatan jika melihat gap dan mempunyai bahan.
5. Setelah benar-benar tersangkut, hapus maksimal beberapa blok terrain lokal.
6. Batu alam baru boleh dibuka setelah tersangkut lama; kayu/pohon tidak pernah dihancurkan otomatis.

Keberhasilan dan kegagalan disimpan di `profile.navigation`. Radius eksplorasi bertambah secara perlahan, bukan random tanpa arah.

### Tas Archana sendiri

Drop dari blok yang dihancurkan Archana masuk langsung ke `archana_bag`, bukan inventory pemain. Ini juga berlaku pada creative mode karena drop dihitung melalui node drop table dan disimpan langsung ke BLDL.

Untuk tumpuan/jembatan, prioritas bahan:

1. tanah/soil/dirt;
2. batu/cobble/stone;
3. material crumbly aman;
4. kayu/plank hanya jika tidak ada pilihan lain dan `allow_emergency_wood` aktif.

Ore, diamond, mese, metal, mesin, chest, pintu, furniture, dan objek berharga tidak digunakan sebagai tumpuan.

### Tidak lagi merusak saat owner offline

Ketika owner offline, Personal Archana berhenti dengan aman. Ia tidak menggali, mengambil barang, atau menaruh blok. Periodic auto-dig lama telah dihapus sepenuhnya.

### Belajar konsep jembatan

Ketika pemain menaruh beberapa blok berurutan di atas air/udara, Archana meningkatkan `bridge.confidence`. Setelah dua segmen berdekatan, ia mulai mengenali pola “membuat jalur di atas jurang”. Saat mengikuti pemain dan menemukan gap yang serupa, ia dapat memakai bahan dari tas sendiri untuk membuat satu segmen per langkah.

### Mengamati tanpa membeo

Archana merekam ringkasan semantik aksi `dig/place`, benda yang dilihat, dan konsep jembatan. Ia tidak otomatis meniru semua tindakan pemain. Aksi dunia hanya terjadi karena navigasi, perintah eksplisit, atau mode bantu yang sengaja diaktifkan oleh sistem lain.

## Pose/kepala

Pose memakai `set_bone_override` relatif. Posisi bone tidak dipaksa ke `{0,0,0}`, sehingga kepala dan anggota tubuh tidak terpisah dari model.

- `/archana_pose <nama> <bone> <x> <y> <z>`
- `/archana_playpose <nama>`
- `/archana_forgetpose <nama>`
- `/archana_clear_pose`
