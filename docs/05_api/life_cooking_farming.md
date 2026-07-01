# Life Systems API

## Cooking

```lua
berry.cooking.register_recipe(id, def)
berry.cooking.register_station(id, def)
berry.cooking.start(player, station, recipe)
```

## Farming

```lua
berry.agriculture.register_crop(id, def)
berry.agriculture.get_soil_state(pos)
berry.agriculture.apply_treatment(pos, treatment)
```

## Inventory

```lua
berry.inventory.register_container(id, def)
berry.inventory.can_insert(context)
berry.inventory.transfer(request)
```

## Economy dan quest

```lua
berry.economy.transact(request)
berry.quest.register(id, def)
berry.quest.progress(player, event)
```

Semua transaksi harus atomic dan auditable.
