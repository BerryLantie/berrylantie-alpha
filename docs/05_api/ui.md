# UI API

`berry.ui` adalah satu-satunya router/formspec owner utama.

```lua
berry.ui.register_screen("property/access", {
    title = "Access",
    permission = "property.manage_access",
    render = function(ctx) return {...} end,
    handle = function(ctx, action) ... end,
})

berry.ui.open(player, "property/access", {property_id = id})
berry.ui.close(player)
berry.ui.notify(player, {...})
```

Komponen:

```lua
berry.ui.button(...)
berry.ui.card(...)
berry.ui.grid(...)
berry.ui.modal(...)
berry.ui.avatar(...)
berry.ui.progress(...)
```

UI action membawa token dan revision agar server dapat menolak form stale.
