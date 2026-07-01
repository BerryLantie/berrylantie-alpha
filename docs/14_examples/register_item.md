# Register Item

```lua
berry.item.register("example:giant_puzzle", {
    title = "Giant Puzzle",
    inventory = {footprint = {x=1, y=1}, stack_max = 1},
    wield = {model = "puzzle_folded.glb", scale = 0.15},
    world = {placement = "prefab", footprint = {x=16, y=1, z=16}},
    prefab = "example:giant_puzzle_table",
})
```
