# Register Furniture

```lua
berry.furniture.register("example:oak_chair", {
    title = "Oak Chair",
    prefab = "example:oak_chair_prefab",
    footprint = {x=1, z=1},
    points = {
        seat = {pos={x=0,y=0.55,z=0}, facing=0},
        grab = {pos={x=0,y=0.8,z=-0.3}},
    },
    actions = {"sit", "move", "inspect"},
})
```
