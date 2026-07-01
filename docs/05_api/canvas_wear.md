# Canvas dan Wear API

```lua
berry.canvas.create(owner, width, height, mode)
berry.canvas.add_layer(project_id, layer)
berry.canvas.render(project_id, options)
berry.canvas.create_trace(project_id, projection)
berry.canvas.create_stencil(project_id, options)

berry.wear.register_template(id, def)
berry.wear.apply_design(template_id, canvas_id, mapping)
berry.wear.preview(player, design_id, pose)
```

Canvas memisahkan ukuran fisik, resolusi, rasio, dan target mapping. Wear mapping harus seam-aware dan memiliki fallback untuk client yang tidak mendukung material kompleks.
