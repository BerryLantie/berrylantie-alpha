# Events API

```lua
berry.events.on(name, handler, options)
berry.events.once(name, handler, options)
berry.events.off(token)
berry.events.emit(name, payload, options)
berry.events.defer(name, payload)
```

Options:

```lua
{priority = 0, owner = "bl_quests", version = 1}
```

Cancelable event:

```lua
berry.events.on("before_property_transfer", function(ev)
    if ev.payload.locked then
        return {cancel = true, code = "BL_PROPERTY_LOCKED"}
    end
end)
```

Event names memakai domain: `animal.adopted`, `creator.asset_baked`, `buildbond.finished`.
