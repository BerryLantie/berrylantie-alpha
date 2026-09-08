# BerryLantie Implementation Framework

Repository: https://github.com/BerryLantie/berrylantie-alpha

Target milestone: `0.1.0-alpha - First Hearth Loop`
Target engine: Luanti 5.12+ (fallback for 5.10+)

---

## 1. Working Rules for Agent

1. Read this document before implementing.
2. Inspect existing code in `mods/` before creating new files.
3. Work on one task ID at a time (vertical slice).
4. Document limitations honestly.
5. Never store passwords in `.bacc`.
6. Never silently grant public editing access.
7. Run lint/type checks if available.

Status markers:
- `[ ]` Not started
- `[~]` In progress
- `[x]` Complete and tested
- `[!]` Blocked
- `[-]` Deferred

---

## 2. Core Playable Loop (MVP)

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

## 3. Prioritas Implementasi

### P0 - Repository Audit
- [x] **BL-000** Audit mod yang sudah ada
- [x] **BL-001** Deteksi versi Luanti & fitur kamera

### P1 - Storage Akun (Berry Profile)
- [x] **BL-010** Buat `berry_profile` mod
- [x] **BL-011** Schema terverifikasi (no password)
- [x] **BL-012** Persist di player metadata
- [x] **BL-013** Export `.bacc` (opsional, sanitized)

### P2 - Camera & Input Abstraction
- [x] **BL-020** Buat `berry_input` mod (tap/hold detection)
- [x] **BL-021** Default third-person rear view
- [x] **BL-022** Tombol `C` toggle kamera
- [~] **BL-023** Free cursor abstraction (enhanced/fallback)
- [x] **BL-024** Action mapper & accessibility timing

### P3 - Interaction Resolver
- [x] **BL-030** LMB = break/mining (item drop)
- [x] **BL-031** RMB tap pendek = interaksi/objek tunggal
- [x] **BL-032** RMB hold = Quick Arrange (pindah objek)

### P4 - Quick Arrange
- [x] **BL-040** Drag session server-side
- [x] **BL-041** Validasi kolisi & parcel boundary
- [~] **BL-042** Preview tempat valid/invalid (warna)
- [x] **BL-043** Commit/cancel & rollback
- [x] **BL-044** Timeout & disconnect handling

### P5 - Property & Permission
- [x] **BL-050** Parcel ownership system
- [x] **BL-051** Permission matrix (move_furniture, place_blocks, dll)
- [x] **BL-052** Public visit ≠ edit rights

### P6 - Onboarding & Starter Hearth
- [x] **BL-060** State machine onboarding
- [x] **BL-061** Pilih template & foundation
- [x] **BL-062** Grant starter Hearth (one-time)
- [x] **BL-063** Set home spawn point

### P7 - Quest Engine
- [x] **BL-070** Buat `berry_quest` mod (unified engine)
- [x] **BL-071** Tutorial NPC & state (auto-spawn on tutorial step, dialogue formspec, progress_objective fires)
- [x] **BL-072** Quest UI (HUD panel via [fill], formspec journal with Ambil Semua & Fokus Cerdas)
- [x] **BL-073** Daily Quest generator with weighted pool, bonus quest, date-based rotation
- [x] **BL-074** Tutorial quest chain (10 quests: meet guide → gather → craft → place → repair → move → interact → deliver → claim)

### P8 - Daily Quest Pool (Solo) — Expanded
Progress hooks in `berry_daily` + `berry_arrange` + `berry_structure`. 58+ quests across 9 categories:

- [x] **BL-080** Wood collection (all 6 tree types → default:wood/any_wood)
- [x] **BL-081** Stone & ore collection (stone/cobble/sandstone + coal/iron/copper/tin/gold/mese/diamond)
- [x] **BL-082** Crafting (scaffolding + torch/glass/chest/furnace/brick/steel/ladder/paper/stairs/slabs/blocks via pattern: `:stair_`, `:slab_`, `_block`)
- [x] **BL-083** Furniture move via Quick Arrange
- [x] **BL-084** Place blocks (scaffold + torch/sapling/flower tracking via `register_on_placenode`)
- [x] **BL-085** Repair bridge segments
- [x] **BL-086** Water soil/crops (via `berry_wateringcan` LMB)
- [ ] **BL-087** Recover debris (needs `berry_debris` mod)
- [ ] **BL-088** Deliver resident request (needs delivery point node)
- [x] **BL-089** Visit marked location (globalstep skeleton active)
- [x] **BL-090** Terrain collection (sand/gravel/clay/snow/ice/cactus/obsidian)
- [x] **BL-091** Plant collection (bush_stem/dry_shrub/marram_grass + catchable butterflies/fireflies via `register_on_punchnode`)
- [x] **BL-092** Random item reward system — all quests grant 1-2 random Luanti items to inventory on completion
- [x] **BL-093** Reward table — 28 weighted item types (torch/coal/iron/copper/tin/gold/diamond/mese/glass/brick/seed/paper/book/ladder/fence/sand/gravel/cactus/snow/ice/apple/blueberry/chest/sign/obsidian)
- [x] **BL-094** Reward chat notification "🏆 Reward: 8x default:torch, 3x default:iron_lump"
- [x] **BL-095** Creature combat (bees via `group:bee` punchnode + slimes via Creatura death hook + honeycomb drops)
- [x] **BL-096** Furniture: bed move (Quick Arrange `bed` furniture_type + move_object tracking)
- [x] **BL-097** Star fragment / meselamp collection (collect_item via dignode/craft)
- [x] **BL-098** Slime mold & block collection (dignode for ethereal slime nodes)
- [x] **BL-099** Furniture placement tracking (`place_furniture` via `register_on_placenode` — 30+ furniture types: furnace/chest/ladder/bookshelf/fence/gate/lantern/lamp/pot/barrel/chair/crate/armor_stand/door/trapdoor/bed/sign/shelf/cabinet/painting/candle/desk/altar/pillar/planter/art; general quest "Tempatkan 4 Furniture Baru" + 12 specific quests)
- [x] **BL-100** Diligence system — quest count scales with yesterday's performance (5 base, +1 per 2 completed yesterday, max 10), persisted via player metadata, on_quest_complete hook tracks daily completions, scrollable formspec shows up to 10 quests
- [x] **BL-101** Bee quests — "Nekat Pukul 1 Lebah" (daring, count=1) + "Kalahkan 3 Lebah" (defeat via dignode bee_hive tracking)
- [x] **BL-102** Insect catching with net — bug net detection in punchnode handler, "Tangkap 3 Serangga dengan Jaring" quest
- [x] **BL-103** Fishing quests — 7 water-type & biome-specific fishing quests via ethereal fishing rod override (sea/river/swamp/desert/rainforest/mineral + generic), water type detected via node name at catch position, biome via get_biome_data
- [x] **BL-104** Jackpot reward system — 11 rare high-value items, 30% bonus item chance (15% → jackpot), 15% second bonus, 35% quantity multiplier, weighted_pick() utility

### P9 - Structural Prototype
- [x] **BL-105** Bamboo/Wood/Metal scaffolding nodes registered with craft recipes and scaffold group (moved to P9-P10)
- [ ] **BL-106** Sky Nail & Sky Glue (anchor system)
- [ ] **BL-107** Sky Anchor Puller tool
- [ ] **BL-108** Falling & debris (recovery multiplier)

### P10 - Client Fork (C++) — Unified Gesture Pointer
- [x] **BL-CLIENT-001** Gesture state machine header + implementation (`berry_pointer_gesture.h/.cpp`)
- [x] `CursorGuard` RAII helper for cursor save/restore
- [x] Integration patches for `game.cpp`, `inputhandler.h`, `game_internal.h`
- [x] Touch classifier spec mirroring desktop logic
- [x] Build integration guide (`CMakeLists.txt` notes)
- [x] Configurable settings (`berry_pointer_*` in `settingtypes.txt`)
- [ ] **Apply patches to Luanti 5.16.1 source tree**
- [ ] **Build and test on Windows**
- [ ] **Verify: drag suppresses dig/place/interact**
- [ ] **Verify: tap vs hold vs drag on touchscreen**

---

## 4. Module Layout

```
mods/
├── berry_core/       # Namespace, logging, event bus
├── berry_profile/    # Player data storage
├── berry_input/      # Input abstraction
├── berry_camera/     # Camera management
├── berry_pointer/    # Cursor/raycast logic
├── berry_interaction/ # LMB/RMB routing
├── berry_arrange/    # Quick Arrange system
├── berry_property/   # Parcel & permission
├── berry_structure/  # Scaffolding, anchors, falling, bridge segments
├── berry_quest/      # Unified quest engine
├── berry_tutorial/   # NPC tutorial
├── berry_daily/      # Daily quest generator
├── berry_home/       # Starter Hearth templates & placement
├── berry_quest_ui/   # Quest HUD panel & formspec journal
├── berry_tutor/      # Hearth Guide NPC entity
├── berry_controls/   # Touch input (long_dig_short_place) for berry items
└── berry_social/     # Friendship (Lv.1-3), BuildBond
```

---

## 5. Camera & Cursor Requirements

### Default Behavior
- Third-person rear view (`third`)
- Cursor visible & bebas (tidak lock tengah)
- `C` = toggle ke first-person
- Mouse wheel = zoom
- Middle-drag = orbit kamera

### Input Contract
| Input | Hasil |
|---|---|
| LMB | Break/mine, dapat item |
| RMB tap (<0.45s) | Interaksi/objek tunggal |
| RMB hold (>0.45s) | Quick Arrange (drag objek) |
| RMB hold + Q/E | Rotate objek |
| RMB hold + Shift | Fine movement |
| RMB hold + Ctrl | Disable snap |
| Esc while dragging | Cancel |

---

## 6. Profile Schema (Berry Profile)

```lua
{
    schema_version = 1,
    profile_id = "server-generated-uuid",
    player_name = "LuantiName",
    display_name = "PlayerName",
    created_at = 0,
    updated_at = 0,
    hearth_level = 1,
    hearth_xp = 0,
    town_trust = 0,
    town_tokens = 0,
    onboarding_step = "profile",
    tutorial_state = "not_started",
    selected_home_template = nil,
    selected_foundation_style = nil,
    camera_preference = "third",
    cursor_preference = "free"
}
```

Storage priority: Player Metadata → Mod Storage → `.bacc` export

---

## 7. Quest Engine Schema

```lua
{
    id = "tutorial_repair_bridge",
    kind = "tutorial",
    title = "Perbaiki Jembatan",
    description = "Gunakan scaffolding untuk mendukung jembatan rusak.",
    prerequisites = {"tutorial_craft_scaffolding"},
    objectives = {
        {type="place_node", group="berry_scaffolding", count=2},
        {type="repair_object", target="bridge_segment", count=3}
    },
    rewards = {hearth_xp=30, town_trust=5},
    repeatable = false
}
```

Supported objective types: `talk_to_npc`, `collect_item`, `craft_item`, `place_node`, `move_object`, `repair_object`, `deliver_item`, `interact_with_object`, `use_item`, `visit_position`

---

## 8. Tutorial Jalur NPC

1. **T001** - Temui Archana Berry (talk_to_npc → berry_tutor:hearth_guide, skin: archanaberry.png)
2. **T002** - Kumpulkan 6 wood (collect_item → default:wood)
3. **T003** - Craft workbench (craft_item → default:crafting_table)
4. **T004** - Craft scaffolding (craft_item → berry_structure:scaffolding_wood)
5. **T005** - Pasang scaffolding di bawah jembatan (place_node, scaffold group)
6. **T006** - Repair 3 bridge segment (repair_object via scaffolding adjacency)
7. **T007** - Move crate via RMB hold (move_object via berry_arrange)
8. **T008** - Interaksi crate via RMB tap (interact_with_object → berry_structure:crate)
9. **T009** - Deliver ke Town Notice Board (deliver_item → berry_structure:town_notice_board)
10. **T010** - Klaim reward pertama (interact_with_object → berry_structure:town_notice_board)

---

## 9. Definition of Done

Task selesai jika:
- [ ] Code load tanpa Lua error
- [ ] Singleplayer playable
- [ ] Local server works (jika relevan)
- [ ] Persist survive reconnect/restart
- [ ] Permission diverifikasi server-side
- [ ] Cancel/fail path handled
- [ ] No duplicate reward/object
- [ ] Todo status updated

---

## 10. Prompt for Agent

```
Read AGENTS.md completely.

Inspect existing mods before coding. Select only first unchecked highest-priority task.

Important gameplay rules:
- Default third-person rear view
- C switches perspective
- Enhanced client: free cursor (not center-locked)
- Stock Luanti: center-target fallback (usable)
- LMB = break with drops
- RMB tap = interact/place one block
- RMB hold = Quick Arrange (no tablet)
- Public visit ≠ edit rights
- Never store passwords in .bacc

For selected task:
1. Explain minimal vertical slice plan
2. List files to change
3. Implement
4. Add test/manual verification
5. Run checks
6. Update task status
7. Report what works, what tested, limitations
```