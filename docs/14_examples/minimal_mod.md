# Minimal Mod

`mod.conf`:

```ini
name = my_berry_mod
depends = bl_core, bl_registry
```

`init.lua`:

```lua
berry.api.require({min = 1, max = 1})

berry.events.on("player.ready", function(ev)
    core.log("action", "Berry player ready: " .. ev.payload.name)
end)
```
