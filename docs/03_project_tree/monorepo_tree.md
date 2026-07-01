# Monorepo Tree

```text
BerryLantie/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── VERSION
├── game/
├── studio/
├── tools/
├── assets/
├── schemas/
├── server/
├── tests/
├── docs/
├── vendor/
├── patches/
├── scripts/
└── dist/
```

## Fungsi

- `game/`: package yang dapat dijalankan Luanti.
- `studio/`: editor eksternal atau embedded creator tooling.
- `tools/`: import/export/lint/pack/migrate.
- `assets/source/`: sumber Blender, SVG, audio project.
- `assets/generated/`: hasil build yang tidak diedit manual.
- `schemas/`: definisi machine-readable format dan record.
- `server/`: deployment, profiles, moderation config.
- `vendor/`: upstream read-only.
- `patches/`: patch yang dapat direbase.
- `dist/`: output rilis, tidak menjadi source of truth.
