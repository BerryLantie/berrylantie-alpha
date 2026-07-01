# Interaction dan Consent API

```lua
berry.interact.register_action(id, def)
berry.consent.request(actor, target, action, context)
berry.consent.respond(request_id, target, decision)
berry.interact.start(session_def)
berry.interact.release(session_id, reason)
```

Definisi aksi:

```lua
berry.interact.register_action("social.hug", {
    requires_consent = true,
    roles = {"initiator", "receiver"},
    max_distance = 2.0,
    timeout = 15,
    release_action = "jump_or_cancel",
})
```

Consent tidak boleh disimpulkan dari friendship saja. Pemain dapat memberi policy otomatis per aksi, tetapi selalu dapat menarik persetujuan.
