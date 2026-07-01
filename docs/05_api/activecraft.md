# ActiveCraft API

```lua
berry.activecraft.register_process(id, def)
berry.activecraft.start(player_or_party, process_id, inputs)
berry.activecraft.submit(session_id, action)
berry.activecraft.tick(session_id, dt)
berry.activecraft.finish(session_id)
berry.activecraft.cancel(session_id, reason)
```

Process definition:

```lua
{
    stages = {...},
    metrics = {...},
    actions = {...},
    difficulty_profiles = {...},
    quality_formula = function(state) ... end,
    failure_policy = "progressive",
}
```

Input client divalidasi terhadap window waktu, rate, state, dan accessibility mode.
