# Localization

Setiap mod memiliki `locale/` dengan textdomain sendiri atau domain BerryLantie yang konsisten.

Aturan:

- UI menyimpan localization key, bukan string hardcoded.
- `.po` berada di folder locale dan tidak dikirim sebagai texture/media biasa.
- Asset UGC menyimpan title/description per locale optional.
- Dialogue `.bld` mereferensikan localization keys.
- Placeholder menggunakan named arguments bila framework mendukung.
