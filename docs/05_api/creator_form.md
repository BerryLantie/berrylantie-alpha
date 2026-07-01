# Creator dan Form API

```lua
berry.creator.create_project(kind, owner, options)
berry.creator.open_project(player, project_id)
berry.creator.save_revision(project_id, changes)
berry.creator.bake(project_id, options)
berry.creator.export(asset_id, format, options)

berry.form.register_medium(id, def)
berry.form.register_tool(id, def)
berry.form.apply_operation(session, operation)
```

Operations harus deterministik atau menyimpan parameter yang cukup untuk replay/undo.

Medium menentukan state machine, volume conservation, tool compatibility, drying/baking behavior, dan failure modes.
