# `game.conf`

Template rekomendasi:

```ini
title = BerryLantie
description = A creative social voxel sandbox with living worlds, creator tools, property, and animals.
author = Archana Berry
min_minetest_version = 5.8
textdomain = berrylantie
```

Field di atas dibaca atau relevan untuk package game. Field BerryLantie tambahan boleh ditambahkan, tetapi harus dianggap **custom metadata** dan dibaca oleh `bl_boot`, bukan diasumsikan sebagai field engine:

```ini
berry_api_version = 1
berry_default_preset = hearth
berry_asset_format_version = 1
```

Jangan menaruh feature toggles dalam `game.conf`; gunakan settings.
