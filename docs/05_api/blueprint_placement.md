# Blueprint dan Placement API

```lua
berry.blueprint.register(id, def)
berry.blueprint.load(path)
berry.placement.preview(player, blueprint_id, transform)
berry.placement.validate(request)
berry.placement.commit(request)
berry.construction.create_project(request)
```

Validation result:

```lua
{
    valid = false,
    reasons = {
        {code = "BL_BOUNDARY_INTERSECT", distance = 0.18},
        {code = "BL_FOUNDATION_REQUIRED", water_depth = 7},
    },
    suggestions = {...},
}
```

Commit harus mengulang validasi server-side. Preview client tidak authoritative.
