# Transport dan Navigasi API

```lua
berry.navigation.pin(player, target, options)
berry.navigation.route(player, target, options)
berry.navigation.clear(player, route_id)
berry.trace.request(actor, subject, precision)

berry.transport.register_vehicle(id, def)
berry.transport.mount(player, vehicle, seat)
berry.transport.plan_route(vehicle, destination)
```

Trace result dapat berupa exact, blurred region, delayed, atau denied berdasarkan policy.

Pet tracking adalah capability terpisah dari player tracking.
