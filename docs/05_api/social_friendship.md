# Social dan Friendship API

```lua
berry.social.get_relationship(a, b)
berry.social.request_friendship(a, b)
berry.social.set_trust_policy(player, policy)
berry.social.record_activity(a, b, activity)
berry.social.set_level(a, b, level, reason)
```

Level 0–5 adalah gate gameplay, bukan ukuran nilai manusia. Trust score internal tidak harus ditampilkan mentah.

Relationship record menyimpan preferensi pasangan seperti sisi berjalan dan tangan, tetapi tidak boleh menyimpan data sensitif di client publik.
