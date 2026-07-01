# Custom UI Screen

```lua
berry.ui.register_screen("example/hello", {
    title = "Hello",
    render = function(ctx)
        return berry.ui.card({
            title = "BerryLantie",
            children = {
                berry.ui.button({id="close", label="Close"}),
            },
        })
    end,
    handle = function(ctx, action)
        if action.id == "close" then berry.ui.close(ctx.player) end
    end,
})
```
