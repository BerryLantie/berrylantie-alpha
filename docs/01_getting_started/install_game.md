# Instalasi Game

1. Clone repository BerryLantie.
2. Jalankan script packaging atau buat symlink dari `game/` ke `games/berrylantie`.
3. Pastikan `game.conf` berada langsung di root game package.
4. Jalankan Luanti dan pilih BerryLantie saat membuat dunia.
5. Untuk server, salin `config_templates/minetest.conf.example` menjadi konfigurasi aktif lalu sesuaikan preset.

Contoh symlink Linux:

```bash
ln -s "$PWD/game" "$HOME/.minetest/games/berrylantie"
```

Contoh Windows PowerShell sebagai administrator:

```powershell
New-Item -ItemType Junction `
  -Path "$env:APPDATA\Minetest\games\berrylantie" `
  -Target "$PWD\game"
```

Jangan meletakkan core mod BerryLantie di global `mods/`, karena urutan dan versi game harus terkontrol.
