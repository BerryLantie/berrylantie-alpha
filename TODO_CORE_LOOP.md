# TODO: Core Loop Implementation

Berikut adalah checklist implementasi berurutan untuk mencapai **0.1.0-alpha - First Hearth Loop**.

```
Join
→ Buat/muat Berry Profile
→ Dapat starter Hearth
→ Ikuti NPC Tutorial
→ Kumpulkan bahan (LMB break)
→ Craft
→ Pasang scaffolding
→ Perbaiki jembatan
→ Terima Story/Daily berikutnya
→ Keluar & login kembali (persist)
```

---

## P0 - Repository Audit

- [x] **BL-000** Audit mod yang sudah ada
  - List mod BerryLantie di `mods/`
  - Identifikasi mod yang diwarisi dari Minetest Game
  - Catat error startup
  - Identifikasi API yang masih belum ada implementasi

- [x] **BL-001** Deteksi versi Luanti & fitur kamera
  - Cek `minetest.get_version()`
  - Deteksi `set_camera` API (5.12+)
  - Pilih backend input: enhanced/fallback

---

## P1 - Storage Akun (Berry Profile) - BL-010 sd BL-013

- [x] **BL-010** Buat `berry_profile` mod
- [x] **BL-011** Schema terverifikasi
- [x] **BL-012** Persist di player metadata
- [x] **BL-013** Export `.bacc` (opsional)
  - JSON format
  - Tanpa password/privilege
  - `minetest.safe_file_write()`

---

## P2 - Camera & Input - BL-020 sd BL-024

- [x] **BL-020** Buat `berry_input` mod
- [x] **BL-021** Default third-person rear view
- [x] **BL-022** Tombol `C` toggle kamera
- [x] **BL-023** Free cursor abstraction
- [x] **BL-024** Action mapper
  - LMB = break
  - RMB tap = interact
  - RMB hold = arrange

---

## P3 - Interaction Resolver - BL-030 sd BL-032

- [x] **BL-030** LMB = break/mining (default engine behavior)
- [x] **BL-031** RMB tap = interaksi/objek tunggal (engine handles, mod no-ops)
- [x] **BL-032** RMB hold = Quick Arrange
  - Deteksi hold > 0.45s via globalstep
  - Mulai drag session via raycast + berry_arrange.start_drag()

---

## P4 - Quick Arrange - BL-040 sd BL-044

- [~] **BL-040** Drag session server-side
- [~] **BL-041** Validasi kolisi & parcel boundary
- [~] **BL-042** Preview tempat valid/invalid
- [~] **BL-043** Commit/cancel & rollback
- [~] **BL-044** Timeout & disconnect handling

---

## P5 - Property & Permission - BL-050 sd BL-052

- [~] **BL-050** Parcel ownership system
- [~] **BL-051** Permission matrix
- [~] **BL-052** Public visit ≠ edit rights
  - Visitor hanya bisa lihat
  - Edit butuh permission

---

## P6 - Onboarding & Starter Hearth - BL-060 sd BL-063

- [x] **BL-060** State machine onboarding
  - `onboarding_step` di profile
  - State: profile, template, foundation, tutorial
  - Auto-advance on join via `berry_profile.run_onboarding()`

- [x] **BL-061** Pilih template & foundation
  - Template: Berry Cottage, Forest Cabin
  - Foundation: Ground, Pillar, Raft
  - Chat commands: `/berry_template`, `/berry_foundation`

- [x] **BL-062** Grant starter Hearth (one-time)
  - Cek sudah punya Hearth via `selected_home_template == "hearth_granted"`
  - Place structure via `berry_home.place_structure()`
  - Claim parcel via `berry_property.claim_parcel()`

- [x] **BL-063** Set home spawn point
  - `player:set_pos()` via `berry_home.set_home_spawn()`

---

## P7 - Quest Engine - BL-070 sd BL-074

- [x] **BL-070** Buat `berry_quest` mod
  - Quest registration, start, complete, progress tracking
  - Supports: tutorial, story, daily, memo, commission

- [~] **BL-071** Tutorial NPC & state
  - 10 tutorial quests defined
  - NPC entity not yet created (quests use detect-only objectives)

- [~] **BL-072** Story Task implementation
  - Core engine supports it
  - No story quests defined yet

- [~] **BL-073** Memo Task (private reminder)
  - Design in quest engine (kind = "memo")
  - No player-facing UI yet

- [x] **BL-074** Daily Quest generator
  - 3 quest solo + 1 bonus sosial
  - Weighted random selection from pool

---

## P8 - Daily Quest Pool (Solo)

- [ ] **BL-080** Gather 12 wood
- [ ] **BL-081** Gather 10 stone
- [ ] **BL-082** Craft 4 scaffolding
- [ ] **BL-083** Move 3 furniture via Quick Arrange
- [ ] **BL-084** Place 6 blocks di parcel
- [ ] **BL-085** Repair 3 damaged segments
- [ ] **BL-086** Water 5 crops
- [ ] **BL-087** Recover 5 debris
- [ ] **BL-088** Deliver resident request
- [ ] **BL-089** Visit marked location

---

## P9 - Structural Prototype - BL-090 sd BL-093

- [ ] **BL-090** Bamboo/Wood/Metal scaffolding
  - Node definition
  - Support propagation

- [ ] **BL-091** Sky Nail & Sky Glue
  - Anchor tool
  - Material compatibility

- [ ] **BL-092** Sky Anchor Puller tool
  - Hanya tool ini yang bisa remove anchor
  - Warning collapse

- [ ] **BL-093** Falling & debris
  - Unsupported → falling
  - Debris recovery multiplier
  - Peaceful vs Apocalypse rates