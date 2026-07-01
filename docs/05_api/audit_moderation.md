# Audit dan Moderasi API

```lua
berry.audit.record(event)
berry.audit.query(filter)
berry.audit.rollback(selector, options)
berry.moderation.report(reporter, subject, evidence)
berry.moderation.review(asset_or_event, decision)
berry.moderation.quarantine(asset_id, reason)
```

Audit event menyimpan actor, action, scope, before/after hash, correlation ID, dan source mod. Data sensitif memiliki retention dan access policy.

Rollback harus scope-aware agar tidak membatalkan perubahan sah pemain lain.
