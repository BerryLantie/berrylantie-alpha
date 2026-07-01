# Animals API

```lua
berry.animal.register_species(id, def)
berry.animal.spawn(species_id, pos, options)
berry.animal.get(id)
berry.animal.interact(player, animal_id, action)
berry.animal.adopt(player, animal_id, contract)
berry.animal.transfer(animal_id, offer)
berry.animal.set_protection(animal_id, policy)
berry.animal.trace(request)
```

Species definition mencakup habitat, diet, AI profile, legal status, trust thresholds, carry sockets, dan interaction permissions.

Setiap tindakan memeriksa status hewan, wilayah, owner/guardian, trust, consent/policy, dan kondisi fisik.
