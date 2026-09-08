# Test Matrix - BerryLantie

Strategi pengujian untuk masing-masing komponen sistem.

---

## Test Environments

| Environment | Target |
|-------------|--------|
| Singleplayer | Development, smoke test |
| Local Server | Multi-connection, persistence |
| Reconnect | Profile, quest state, drag session |
| Restart | World persistence, load order |

---

## P0 - Repository Audit Tests

```text
Test: Mod loading order
Setup: Start fresh world
Expected: No Lua errors on console
```

```text
Test: Engine version detection
Setup: Run on Luanti 5.10 and 5.12+
Expected: Appropriate backend selected
```

---

## P1 - Berry Profile Tests

### Profile Creation & Load

```text
Test: New player joins
Setup: Fresh player name
Expected: Profile created with defaults
```

```text
Test: Returning player joins
Setup: Existing metadata
Expected: Profile loaded, state intact
```

### Profile Persistence

```text
Test: Singleplayer save & reload
Setup: Complete tutorial, exit, restart
Expected: Tutorial state preserved
```

```text
Test: Server reconnect
Setup: Join server, disconnect, reconnect
Expected: Position, profile, quest state restored
```

### .bacc Export Safety

```text
Test: Export profile
Setup: Call export function
Expected: JSON file created, no passwords/keys
```

```text
Test: Import sanitized .bacc
Setup: Import exported file to fresh profile
Expected: Imported values applied, no authority
```

---

## P2 - Camera & Input Tests

### Default Camera

```text
Test: Player join camera
Setup: Fresh join
Expected: Third-person rear view
```

```text
Test: C toggle
Setup: Hold C key
Expected: Switches to first-person, back to third-person
```

### Free Cursor (Enhanced)

```text
Test: Cursor visible
Setup: Enhanced client
Expected: Mouse cursor visible, not center-locked
```

```text
Test: Cursor world selection
Setup: Move cursor over block
Expected: Correct position raycast
```

### Stock Fallback

```text
Test: Center-target selection
Setup: Stock Luanti client
Expected: Usable pointing for arrange
```

```text
Test: RMB hold detection
Setup: Hold right click 0.5s
Expected: Arrange mode activated
```

---

## P3 - Interaction Tests

### LMB Break

```text
Test: Tree break
Setup: Equip axe, break wood
Expected: Drops wood items
```

```text
Test: No accidental movement
Setup: Hold LMB on interactable
Expected: No movement, only dig
```

### RMB Tap

```text
Test: Short click interact
Setup: Tap RMB quickly on chair
Expected: Sit animation
```

```text
Test: No accidental arrange
Setup: Tap RMB < 0.45s
Expected: No drag session
```

### RMB Hold

```text
Test: Hold > 0.45s starts drag
Setup: Hold RMB 0.5s on furniture
Expected: Object follows cursor
```

```text
Test: Cancel with Esc
Setup: Drag active, press Esc
Expected: Object returns, session cancelled
```

---

## P4 - Quick Arrange Tests

### Drag Session

```text
Test: Session created
Setup: Hold RMB on movable object
Expected: Server session, lock active
```

```text
Test: Double-lock prevention
Setup: Two players on same object
Expected: Second player denied
```

### Validation

```text
Test: Valid placement green
Setup: Drag to valid surface
Expected: Green highlight
```

```text
Test: Invalid placement red
Setup: Drag to invalid (air, protected)
Expected: Red highlight, no commit
```

### Parcel Boundary

```text
Test: Parcel exit blocked
Setup: Drag from owned to unowned
Expected: Denied at boundary
```

```text
Test: Guest permission
Setup: Guest with move_furniture perm
Expected: Movement allowed in permit zone
```

### Commit & Rollback

```text
Test: Successful commit
Setup: Valid placement, release RMB
Expected: Object at new position
```

```text
Test: Disconnect rollback
Setup: Drag active, disconnect
Expected: Object restored on reconnect
```

```text
Test: Timeout rollback
Setup: Drag active, no update 15s
Expected: Session cancelled, object restored
```

---

## P5 - Property Tests

### Parcel Ownership

```text
Test: Claim parcel
Setup: Unclaimed area
Expected: Parcel assigned to player
```

```text
Test: Owner override
Setup: Owner claims again
Expected: No duplicate parcel
```

### Permissions

```text
Test: Visitor no build
Setup: Visitor in owned parcel
Expected: Cannot place/break/move
```

```text
Test: Trusted builder
Setup: Trusted player with move_furniture
Expected: Can move furniture only
```

---

## P6 - Onboarding Tests

### State Machine

```text
Test: First join flow
Setup: New player, no profile
Expected: Profile → Template → Foundation → Tutorial
```

```text
Test: Resume onboarding
Setup: Mid-onboarding disconnect/reconnect
Expected: State restored, continue from last step
```

### Starter Hearth

```text
Test: One-time grant
Setup: Claim starter Hearth, reconnect
Expected: Not granted again
```

```text
Test: Safe placement retry
Setup: Failed placement, try again
Expected: Can retry, no duplication
```

---

## P7 - Quest Engine Tests

### Tutorial Quest

```text
Test: T001-T010 sequence
Setup: Fresh player
Expected: All objectives completable in order
```

```text
Test: Quest persistence
Setup: Complete T003, exit, restart
Expected: T004 unlocked next session
```

### Story Task

```text
Test: Chapter progress
Setup: Complete bridge repair
Expected: Workshop opens, NPC schedule changes
```

### Memo Task

```text
Test: Create memo
Setup: Add memo task
Expected: Appears in memo list, no reward
```

```text
Test: Max 20 memos
Setup: Add 21 memos
Expected: Oldest purged or rejected
```

### Daily Quest

```text
Test: Daily set generation
Setup: New day login
Expected: 3 solo + 1 optional quest
```

```text
Test: Solo-only filtering
Setup: Generate in Peaceful
Expected: No social quest in core set
```

---

## P8 - Daily Quest Tests

| Quest ID | Test Scenario |
|----------|---------------|
| BL-080 | Gather 12 wood → verify count |
| BL-081 | Gather 10 stone → verify count |
| BL-082 | Craft 4 scaffolding → verify craft count |
| BL-083 | Move 3 furniture → verify Quick Arrange count |
| BL-084 | Place 6 blocks → verify parcel placement |
| BL-085 | Repair 3 segments → verify repair progress |
| BL-086 | Water 5 crops → verify growth progress |
| BL-087 | Recover 5 debris → verify recovery count |
| BL-088 | Deliver request → verify delivery |
| BL-089 | Visit location → verify position trigger |

---

## P9 - Structural Tests

### Scaffolding

```text
Test: Support propagation
Setup: Build connected scaffolding
Expected: All connected segments supported
```

```text
Test: Isolated segment falls
Setup: One scaffold floating with no support
Expected: Falls when unsupported
```

### Sky Anchors

```text
Test: Nail removal only with Puller
Setup: Use hand on Sky Nail
Expected: No action
```

```text
Test: Puller removes anchor
Setup: Use Sky Anchor Puller
Expected: Anchor removed, may cause collapse
```

### Falling & Debris

```text
Test: Unsupported block falls
Setup: Remove supporting block
Expected: Object falls, becomes debris
```

```text
Test: Peaceful recovery
Setup: Recover wood in Peaceful
Expected: Higher recovery rate
```

```text
Test: Apocalypse recovery
Setup: Recover wood in Apocalypse
Expected: Lower recovery rate
```

---

## Performance Thresholds

| Metric | Target |
|--------|--------|
| Drag update rate | ≤ 15 server updates/sec |
| Session memory | ≤ 1KB per active drag |
| Quest check overhead | ≤ 1ms per action |
| Parcel lookup | ≤ 5ms |
| No full-world scans | Per mapblock only |