# Compatibility API

```lua
berry.compat.register_adapter(id, def)
berry.compat.item.alias(canonical, upstream)
berry.compat.material.alias(canonical, upstream)
berry.compat.call_legacy(api, method, ...)
berry.compat.warn_deprecated(old, replacement)
```

Adapter memiliki version range dan capability report.

```lua
berry.compat.register_adapter("mineclonia", {
    detect = function() return core.get_modpath("mcl_core") ~= nil end,
    capabilities = {items = true, mobs = true, inventory = true},
})
```

Domain mods tidak boleh memeriksa `mcl_*` secara langsung.
