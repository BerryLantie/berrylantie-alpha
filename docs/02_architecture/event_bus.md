# Event Bus

Event bus mengurangi coupling dan memungkinkan audit, UI, quest, serta analytics bereaksi pada kejadian yang sama.

## API dasar

```lua
local token = berry.events.on("property.key_issued", function(ev)
    -- ev.actor, ev.subject, ev.scope, ev.rights
end, {priority = 0})

berry.events.emit("property.key_issued", {
    actor = "afrizal",
    subject = "asmi",
    scope = "room:kitchen",
    rights = {"enter", "use_facility"},
})

berry.events.off(token)
```

## Jenis event

- `before_*`: dapat membatalkan atau memodifikasi request.
- `after_*`: fakta yang sudah terjadi, tidak boleh dibatalkan.
- `state_*`: perubahan state yang dapat direplikasi ke UI.
- `audit_*`: kejadian keamanan atau administrasi.

## Kontrak

Event harus memiliki:

```lua
{
    id = "evt_uuid",
    name = "property.key_issued",
    version = 1,
    timestamp = 1780000000,
    actor = "player_name",
    payload = {},
    correlation_id = "request_uuid",
}
```

Handler tidak boleh melakukan loop berat; pekerjaan besar masuk job queue.
