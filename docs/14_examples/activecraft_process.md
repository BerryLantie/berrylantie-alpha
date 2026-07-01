# ActiveCraft Process

```lua
berry.activecraft.register_process("example:wood_turning", {
    stages = {"mount", "rough", "shape", "hollow", "finish"},
    metrics = {rpm=0, pressure=0, thickness=1},
    actions = {"set_rpm", "move_tool", "change_angle", "inspect"},
    failure_policy = "progressive",
    quality_formula = function(s)
        return berry.activecraft.score_weighted({
            smoothness = s.smoothness,
            symmetry = s.symmetry,
            integrity = s.integrity,
        })
    end,
})
```
