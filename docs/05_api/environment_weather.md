# Environment dan Weather API

```lua
berry.environment.get_region(pos)
berry.environment.get_conditions(pos)
berry.weather.get(player_or_pos)
berry.weather.set_region_override(region_id, state, duration)
berry.season.get(world_time)
```

Weather profile dapat memengaruhi cahaya, awan, hujan, salju, tanaman, drying, dan travel, tetapi visual client harus memiliki fallback.

Creator workshop memakai environment data melalui service, bukan langsung membaca mod weather tertentu.
