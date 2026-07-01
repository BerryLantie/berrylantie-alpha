# Migration Example

```lua
berry.storage.register_migration("animal", 1, 2, function(record)
    record.data.guardians = record.data.guardians or {record.data.owner}
    record.data.owner = nil
    record.schema_version = 2
    return record
end)
```

Test migration dengan record tanpa owner, owner invalid, dan migration yang dijalankan dua kali.
