# Register Blueprint

```lua
berry.blueprint.register("example:waterside_house", {
    file = "waterside_house.blb",
    category = "building.house",
    placement = {
        strict_boundary = true,
        allow_water = true,
        foundation = {mode="pillar", padding=1, pillar_gap=4},
    },
    construction = {
        materials = {
            ["berry:wood"] = 420,
            ["berry:stone"] = 90,
        },
    },
})
```
