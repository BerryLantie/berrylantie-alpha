# Property, ACL, dan Keys API

```lua
berry.property.create(owner, geometry, options)
berry.property.get(id)
berry.property.transfer(id, offer)
berry.property.split(id, geometry)
berry.property.merge(ids)

berry.access.check(request)
berry.access.grant(grant)
berry.access.deny(deny)
berry.access.revoke(id)
berry.access.issue_key(def)
berry.access.validate_key(key_id, context)
```

Request:

```lua
{
    actor = "asmi",
    action = "property.open_door",
    position = pos,
    scope = "room:kitchen",
    object_id = "door_88",
}
```

Urutan evaluasi: policy server -> explicit deny -> object/facility -> room -> building -> parcel -> town -> world default.

Kunci menyimpan ID dan capability server-side, bukan secret yang memberi kuasa tak terbatas.
