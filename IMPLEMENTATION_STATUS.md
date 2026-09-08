# Implementation Status - BerryLantie Alpha

Tracking status implementasi fitur dari rancangan ke produk akhir.

---

## Status Key

- 🟢 **Complete** - Implemented, tested, verified
- 🟡 **Partial** - Partial implementation, needs more work
- 🔴 **Design-only** - Only in docs/spec, no code
- ⚪ **Not Started** - No implementation yet

---

## Repository Baseline

| Mod | Status | Catatan |
|-----|--------|---------|
| Minetest Game (inherited) | 🟢 | Works as base |
| BerryLantie custom mods | 🟡 | Framework created, partial implementation |

---

## P0 - Repository Audit

| Task | Status | File |
|------|--------|------|
| BL-000 Audit repository | 🟢 | `mods/berry_profile/init.lua` created |
| BL-001 Engine feature detection | 🟡 | Camera toggle implemented, fallback needed |

---

## P1 - Berry Profile (Storage Akun)

| Task | Status | File |
|------|--------|------|
| BL-010 berry_profile mod | 🟡 | `mods/berry_profile/init.lua` |
| BL-011 Schema validation | 🟡 | Basic schema in init.lua |
| BL-012 Player metadata persist | 🟡 | `player:get_meta()` used |
| BL-013 .bacc export | 🟡 | Export function in init.lua |

---

## P2 - Camera & Input

| Task | Status | File |
|------|--------|------|
| BL-020 berry_input mod | 🟡 | `mods/berry_input/init.lua` |
| BL-021 Default third-person | 🟡 | `mods/berry_camera/init.lua` |
| BL-022 C toggle camera | 🟡 | Implemented with set_camera |
| BL-023 Free cursor abstraction | 🔴 | Design documented, not implemented |
| BL-024 Action mapper | 🟡 | berry_input has tap/hold logic |

---

## P3 - Interaction Resolver

| Task | Status | File |
|------|--------|------|
| BL-030 LMB break | 🟡 | Uses default Minetest dig |
| BL-031 RMB tap interact | 🟡 | `mods/berry_interaction/init.lua` |
| BL-032 RMB hold arrange | 🟡 | `mods/berry_interaction/init.lua` |

---

## P4 - Quick Arrange System

| Task | Status | File |
|------|--------|------|
| BL-040 Drag session | 🟡 | `mods/berry_arrange/init.lua` |
| BL-041 Collision & boundary | 🟡 | Parcel check implemented |
| BL-042 Preview valid/invalid | 🔴 | No visual feedback yet |
| BL-043 Commit/cancel | 🟡 | Functions in init.lua |
| BL-044 Timeout/disconnect | 🟡 | Timeout logic exists |

---

## P5 - Property & Permission

| Task | Status | File |
|------|--------|------|
| BL-050 Parcel ownership | 🟡 | `mods/berry_property/init.lua` |
| BL-051 Permission matrix | 🟡 | Basic permissions in init.lua |
| BL-052 Public visit ≠ edit | 🟡 | Parcel flags implemented |

---

## P6 - Onboarding & Starter Hearth

| Task | Status | File |
|------|--------|------|
| BL-060 Onboarding state machine | 🟡 | `mods/berry_profile/onboarding.lua` |
| BL-061 Template selection | 🟡 | `mods/berry_profile/onboarding.lua` - chat commands |
| BL-062 Grant starter Hearth | 🟡 | `mods/berry_home/init.lua` |
| BL-063 Set home spawn | 🟡 | `mods/berry_home/init.lua` |

---

## P7 - Quest Engine

| Task | Status | File |
|------|--------|------|
| BL-070 berry_quest mod | 🟡 | `mods/berry_quest/init.lua` |
| BL-071 Tutorial NPC | 🟡 | `mods/berry_tutorial/tutorial_quests.lua` |
| BL-072 Story Task | 🟡 | Core engine supports it |
| BL-073 Memo Task | 🟡 | Design in quest engine |
| BL-074 Daily Quest generator | 🟡 | `mods/berry_daily/init.lua` |

---

## P8 - Daily Quest Pool

| Quest | Status | File |
|-------|--------|------|
| BL-080 Gather 12 wood | 🟡 | `mods/berry_daily/quests/gather_wood.lua` |
| BL-081 Gather 10 stone | 🔴 | Not implemented |
| BL-082 Craft 4 scaffolding | 🔴 | Not implemented |
| BL-083 Move 3 furniture | 🟡 | Progress tracking exists |
| BL-084 Place 6 blocks | 🔴 | Not implemented |
| BL-085 Repair 3 segments | 🔴 | Not implemented |
| BL-086 Water 5 crops | 🔴 | Not implemented |
| BL-087 Recover 5 debris | 🔴 | Not implemented |
| BL-088 Deliver request | 🔴 | Not implemented |
| BL-089 Visit location | 🔴 | Not implemented |

---

## P9 - Structural Prototype

| Task | Status | File |
|------|--------|------|
| BL-090 Scaffolding types | ⚪ | Not implemented |
| BL-091 Sky Nail & Sky Glue | ⚪ | Not implemented |
| BL-092 Sky Anchor Puller | ⚪ | Not implemented |
| BL-093 Falling & debris | ⚪ | Not implemented |

---

## Milestone Gate: 0.1.0-alpha

Release siap jika semua ✅:

- [ ] Player starts in third-person view
- [ ] `C` switches perspective
- [ ] Enhanced client has free cursor
- [ ] Stock fallback is playable
- [ ] LMB breaks with drops
- [ ] RMB tap interacts/place one block
- [ ] RMB hold Quick Arrange works
- [ ] No tablet required for arrange
- [ ] Parcel permissions enforced
- [ ] Berry Profile persists
- [ ] Starter Hearth granted once
- [ ] Tutorial completable
- [ ] Story Chapter 1 works
- [ ] Daily quests work
- [ ] Progress survives restart
- [ ] Peaceful fully solo-playable
- [ ] No plaintext passwords
- [ ] No duplicate rewards