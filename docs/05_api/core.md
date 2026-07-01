# Core API

## ID

```lua
local id = berry.core.new_id("parcel")
berry.core.validate_id("berry:oak_plank")
```

## Result

```lua
return berry.core.ok(value)
return berry.core.err("BL_ACCESS_DENIED", "Tidak memiliki izin", {scope = scope})
```

## Time

Server time digunakan untuk expiry; jangan percaya timestamp client.

```lua
local now = berry.core.now()
```

## Immutable copy

```lua
local def = berry.core.deep_copy(source)
berry.core.freeze(def)
```

## Feature detection

```lua
if berry.core.has_feature("dynamic_media") then ... end
```
