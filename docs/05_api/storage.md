# Storage API

```lua
berry.storage.get(domain, id)
berry.storage.put(domain, record, options)
berry.storage.update(domain, id, expected_revision, fn)
berry.storage.delete(domain, id, options)
berry.storage.query(domain, query)
berry.storage.transaction(fn)
```

Optimistic concurrency:

```lua
local updated, err = berry.storage.update("property", id, 17, function(record)
    record.data.title = "Rumah Baru"
    return record
end)
```

Jika revision sudah berubah, kembalikan `BL_REVISION_CONFLICT`.

Data rahasia tidak boleh dikirim melalui API query UI biasa.
