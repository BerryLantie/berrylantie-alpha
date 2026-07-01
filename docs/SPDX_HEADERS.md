# SPDX Header Examples

Use a short SPDX marker in each new source file whenever practical.

## Original BerryLantie Lua

```lua
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 BerryLantie contributors
```

## Inherited or Derived LGPL Lua

```lua
-- SPDX-License-Identifier: LGPL-2.1-or-later
```

Keep the original author and copyright notices in derived files.

## JSON

```json
{
  "license": "MIT"
}
```

JSON does not support comments, so record licensing in the manifest or an
adjacent `.license` file.

## Models, Textures, Sounds, and Music

Create an adjacent file such as:

```text
sprout_pet.glb.license
```

Example contents:

```text
SPDX-License-Identifier: CC-BY-SA-3.0
Copyright: Example Artist
Source: https://example.invalid/source
Changes: Retopologized and recolored for BerryLantie
```
