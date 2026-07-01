# Registry API

```lua
berry.registry.register(kind, id, definition)
berry.registry.get(kind, id)
berry.registry.list(kind, filter)
berry.registry.exists(kind, id)
berry.registry.alias(kind, old_id, new_id)
```

Registrasi gagal pada ID duplikat kecuali explicit override development. Definisi minimal harus mempunyai `version`, `title`, dan `owner_mod` yang diinjeksi otomatis.

```lua
berry.registry.register("actions", "property.open_door", {
    version = 1,
    title = "Open door",
    audit = true,
})
```
