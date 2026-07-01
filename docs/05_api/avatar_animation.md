# Avatar dan Animasi API

```lua
berry.avatar.register_model(id, def)
berry.avatar.set_model(player, id)
berry.avatar.set_layer(player, slot, asset_id)
berry.avatar.play(player, animation, options)
berry.avatar.attach(player, target, socket, options)
berry.avatar.detach(player, reason)
```

Definisi model:

```lua
{
    mesh = "berry_human.glb",
    skeleton = "berry:humanoid_v1",
    sockets = {left_hand = "Hand.L", right_hand = "Hand.R"},
    animations = {idle = {...}, walk = {...}, hug_a = {...}},
    collisionbox = {...},
    eye_height = 1.55,
}
```

Pair animations harus menentukan role A/B dan safe release transform.
