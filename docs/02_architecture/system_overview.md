# Ikhtisar Sistem

```text
Luanti Engine
    |
    v
Berry Kernel
    |- core / events / registry / storage / settings / migrations
    |
    +--> Interface: UI, HUD, avatar, camera, input
    +--> World: mapgen, environment, navigation
    +--> Build: parcel, property, ACL, blueprint, placement
    +--> Social: friendship, consent, pair interactions
    +--> Animals: species, AI, ownership, adoption
    +--> Creator: canvas, form, activecraft, export
    +--> Life: inventory, cooking, farming, economy, quests
    +--> Content: nodes, tools, foods, furniture, species
    +--> Compatibility: Minetest Game / Mineclonia adapters
```

## Layering

1. **Kernel** tidak bergantung pada gameplay mods.
2. **Domain systems** bergantung pada kernel, bukan saling mengakses internal state.
3. **Content packs** mendaftarkan data melalui public API.
4. **Compatibility** menerjemahkan API legacy ke API BerryLantie.
5. **UI** membaca view model; logika hak tetap di server.

## Namespace

```lua
berry.core
berry.events
berry.registry
berry.storage
berry.settings
berry.ui
berry.avatar
berry.interact
berry.social
berry.property
berry.access
berry.blueprint
berry.animal
berry.creator
berry.activecraft
berry.audit
berry.compat
```

Global lain dianggap private atau legacy.
