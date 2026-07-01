# Layout Mod

```text
bl_handlink/
├── mod.conf
├── init.lua
├── api.lua
├── logic/
│   ├── request.lua
│   ├── consent.lua
│   ├── pairing.lua
│   ├── movement.lua
│   └── release.lua
├── state/
│   ├── session.lua
│   └── persistence.lua
├── animation/
├── ui/
├── models/
├── textures/
├── sounds/
├── locale/
└── tests/
```

## Aturan

- `api.lua` hanya public surface.
- `logic/` tidak boleh dipanggil lintas mod.
- `state/` mengontrol ownership data.
- UI domain mendaftarkan screen/component ke `berry.ui`.
- `tests/` boleh memakai fake engine adapter.
- `init.lua` maksimal menjadi orchestrator singkat.
