# BerryLantie API

API publik berada di namespace `berry`. Dokumen ini mendefinisikan kontrak usulan untuk mod internal dan eksternal.

## Versioning

```lua
berry.api.version == 1
berry.api.require({min = 1, max = 1})
```

API private diberi awalan `_` dan tidak dijamin stabil.

## Error pattern

Fungsi mutasi sebaiknya mengembalikan:

```lua
local result, err = berry.property.create(...)
if not result then
    -- err.code, err.message, err.details
end
```

Jangan gunakan exception sebagai alur normal.
