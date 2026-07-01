# Export Pipeline

```text
editable project -> validate -> bake -> optimize -> LOD -> collision -> thumbnail -> package -> sign/review -> publish/export
```

Output umum:

- voxel: `.blb`, `.blp`, optional `.vox`;
- smooth model: `.blm`, optional `.glb`, `.obj`, `.stl`;
- canvas: `.blc` + PNG/SVG export;
- clothing: `.blv`;
- pack: `.blkp`.

Server dapat mengizinkan in-game use tetapi menolak external export. Original project dan baked asset memiliki hash berbeda dan hubungan provenance.
