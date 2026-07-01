# Settings API

```lua
berry.settings.get(name)
berry.settings.get_bool(name)
berry.settings.get_number(name)
berry.settings.get_effective(name)
berry.settings.watch(name, callback)
berry.settings.apply_preset(name)
```

Server policy dapat mengunci setting:

```lua
berry.settings.lock("berry_allow_public_asset_uploads", false, "public_server_policy")
```

Mod tidak boleh diam-diam mengubah nilai administrator.
