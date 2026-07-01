# Register Animal

```lua
berry.animal.register_species("example:capybara", {
    title = "Capybara",
    model = "capybara.glb",
    habitat = {"wetland", "river"},
    legal_status = "protected_wild",
    trust = {feed=10, pet=25, hold=70, adopt=85},
    interactions = {
        feed = true,
        pet = "trust",
        hold = "owner_or_permission",
    },
})
```
