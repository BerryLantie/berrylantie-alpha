# Storage dan Migrasi

## Lapisan data

1. Engine world/node metadata untuk state lokal ringan.
2. `ModStorage` untuk index dan state domain kecil.
3. File/database khusus untuk UGC, audit besar, dan asset cache.
4. External DB optional untuk server besar.

## Larangan

- Jangan simpan mesh/PNG besar sebagai string player metadata.
- Jangan gunakan nama pemain sebagai satu-satunya foreign key permanen.
- Jangan menulis data tanpa `schema_version`.

## Record dasar

```lua
{
    id = "parcel_000104",
    schema_version = 3,
    created_at = 1780000000,
    updated_at = 1780000100,
    revision = 17,
    data = {},
}
```

## Migrasi

```lua
berry.storage.register_migration("property", 2, 3, function(record)
    record.data.acl_version = record.data.acl_version or 1
    return record
end)
```

Migrasi harus idempotent, dicatat, dapat dry-run, dan diuji dengan fixture lama.
