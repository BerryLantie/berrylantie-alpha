# Access Key

```lua
local key, err = berry.access.issue_key({
    issuer = "afrizal",
    subject = "asmi",
    scope = "room:kitchen",
    rights = {"enter", "open_door", "use_facility"},
    expires_at = 0,
    revocable = true,
})
```

Item key hanya menampilkan representasi; validasi selalu membaca state server.
