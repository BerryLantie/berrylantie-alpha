# Registries

Registry menyimpan definisi statis dan menyediakan validasi ID.

## Registry utama

- items
- materials
- actions
- permissions
- UI screens/components
- avatar models/animations
- blueprints/prefabs
- animal species
- activecraft processes
- asset format handlers
- migrations

## ID

Format ID:

```text
namespace:name
namespace:category/name
```

Contoh:

```text
berry:oak_plank
berry:building/oak_cottage
berry:animal/capybara
```

## Registrasi

```lua
berry.registry.register("materials", "berry:oak", {
    version = 1,
    hardness = 0.72,
    grain = "medium",
    tags = {wood = true, turnable = true},
})
```

Definisi dibekukan setelah `bl_finalize`, kecuali registry yang eksplisit mendukung hot reload development.
