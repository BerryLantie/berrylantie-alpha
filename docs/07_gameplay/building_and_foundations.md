# Building dan Foundation

Placement pipeline:

```text
load blueprint -> transform preview -> permission -> boundary -> collision -> terrain/water -> foundation -> material -> commit
```

Foundation modes:

- outline;
- filled rectangle/polygon;
- pillar;
- raft/pontoon;
- hover;
- terrain conform;
- custom player-authored style.

Parameter:

```lua
{
  padding = 1,
  footprint = "outline",
  pillar_gap = 4,
  pillar_width = 1,
  max_depth = 64,
  braces = true,
  material = "berry:oak",
}
```

Dekorasi air seperti railing, lampu, tangga, dock, dan tanaman bersifat modul opsional, bukan otomatis wajib.
