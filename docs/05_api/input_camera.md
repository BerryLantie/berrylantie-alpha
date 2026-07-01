# Input dan Kamera API

```lua
berry.input.register_action("social.interact", {...})
berry.input.get_binding(player, action)
berry.camera.set_mode(player, "third_person")
berry.camera.push_context(player, "photo", options)
berry.camera.pop_context(player, "photo")
```

Context input mencegah konflik antara gameplay, creator, photo, dan UI.

Mode kamera:

- first_person;
- third_person;
- orbit;
- build;
- photo;
- creator/workbench.

Server hanya memvalidasi aksi; orientasi kamera tetap client-side selama tidak memberi keuntungan ilegal.
