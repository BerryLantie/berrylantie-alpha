# **Core Concept** (v2)

survival & social gathering kolaborasi Luanti dan Heartopia

setiap pemain harus memiliki tujuan pribadi/*self* *objective* seperti daily quest

dan *collaborative* *objective* misalnya *event*

tambahkan elemen survival sebagai *self* *objective* seperti pada Luanti, misalnya mencari makanan untuk tetap hidup

---

## Mod Implementation Status

| Mod | Status | File | Features |
|---|---|---|---|
| `berry_core` | ✅ | `mods/berry_core/init.lua` | Namespace, logging, event bus |
| `berry_profile` | ✅ | `mods/berry_profile/init.lua` | Player metadata, schema v1, BACC export, onboarding state machine |
| `berry_camera` | ⚠️ | `mods/berry_camera/init.lua` | Third/first person toggle (conflicts with berry_profile/camera.lua) |
| `berry_input` | ✅ | `mods/berry_input/init.lua` | Tap/hold detection (0.45s threshold) |
| `berry_interaction` | ✅ | `mods/berry_interaction/init.lua` | RMB tap vs hold routing (hold → Quick Arrange) |
| `berry_arrange` | ✅ | `mods/berry_arrange/init.lua` | Drag session server-side, permission check, commit/cancel |
| `berry_property` | ⚠️ | `mods/berry_property/init.lua` | Parcel claim (16×16×16), permission matrix, visual markers (permissions in-memory only) |
| `berry_quest` | ⚠️ | `mods/berry_quest/init.lua` | Quest lifecycle, rewards, drop tracking, submission (**in-memory only, no persistence**) |
| `berry_daily` | ✅ | `mods/berry_daily/init.lua` | 63 quest pool, reward table (28 items), 7 tracking hooks |
| `berry_quest_ui` | ✅ | `mods/berry_quest_ui/init.lua` | HUD panel, formspec journal, smart focus, completion notification |
| `berry_wateringcan` | ⚠️ | `mods/berry_wateringcan/init.lua` | 5 variants, LMB water/soil, 6h wet timer (**no craft recipe**) |
| `berry_structure` | ✅ | `mods/berry_structure/init.lua` | 3 scaffolding types, bridge repair, crate, town notice board |
| `berry_home` | ✅ | `mods/berry_home/init.lua` | 2 templates, 5×5 house build, parcel claim, spawn set |
| `berry_chat` | ✅ | `mods/berry_chat/init.lua` | Entity bubble chat, radius culling, history, Archana integration |
| `berry_controls` | ✅ | `mods/berry_controls/init.lua` | Touch interaction (long_dig_short_place) for berry items |
| `berry_inventory` | ⚠️ | `mods/berry_inventory/init.lua` | Belt (10) + pouch (10) + offhand + backpack (128) (**2 conflicting UIs**) |
| `berry_archana_living` | ✅ | `mods/berry_archana_living/` | NPC entity, AI, dialogue, 10 tutorial quests, navigation, learning model |

### Missing / Not Started
| Mod | Reason |
|---|---|
| `berry_social` | Friendship system (Lv.1-3, BuildBond) — not implemented |
| `berry_debris` | Debris recovery — deferred (BL-087) |
| `berry_pointer` | Cursor/raycast logic — not implemented |
| `berry_tutor` | Replaced by `berry_archana_living` |

---

## Masalah dan Solusi (v1)

- **Batasan Jumlah Pemain** ✅
    - pada Heartopia, jumlah pemain maksimal dalam satu server hanya 12<br>ini bukan karena batasan performa, tapi karena desain dunia yang prebuild<br>dan hanya menyediakan 12 slot wilayah pada tempat tertentu untuk pemain
    - masalah ini tidak ada pada Luanti, karena dunianya *voxel based*<br>sehingga setiap wilayah dapat dimodifikasi dan dimiliki oleh pemain (`berry_property`)

- **Sistem Ekonomi** ❌ (not started)
    - pada Heartopia, pemain disulitkan dengan pilihan mata uang yang terlalu banyak<br>ada Kristal Moonlight, Kristal Hati, Bintang Harapan, Mata Uang Event (memiliki batas waktu)<br>dan Koin.
    - pada Luanti bahkan tidak ada sistem mata uang, karena setiap pemain dapat saling<br>berbagi item apapun yang dimilikinya. namun tidak ada item spesial seperti item yang harus<br>dibeli, misalnya koleksi edisi terbatas di Heartopia.
    - **Belum ada implementasi.** Barter antar pemain bisa via chest/shared storage.

- **Alat Utama** ✅
    - pada Luanti, alat merupakan item yang dapat dibuat sendiri dan memiliki *durability*<br>ketika durability alat telah habis, maka alat akan hancur dan pemain harus menggantinya
    - pada Heartopia pemain memiliki alat secara default, alat adalah bagian dari pemain yang<br>tidak dapat hilang. ketika *durability* alat telah habis, pemain dapat memulihkannya<br>menggunakan *item tool repair*.
    - **BerryLantie menggunakan sistem Luanti** (tool durability + craft).<br>Tambahan: `berry_wateringcan` (penyiram dengan 5 varian material, durability 16 uses per isi ulang)

- **Kemampuan Membangun Dunia** ✅
    - pada Luanti, dunia berbasis *voxel cube* 1x1 meter, sehingga pemain bisa bebas membuat<br>apapun menggunakan blok.
    - **BerryLantie**: scaffolding (`berry_structure`) sebagai alat bantu bangun sementara.<br>Quick Arrange (`berry_arrange`) untuk memindahkan furniture tanpa digali ulang.<br>Parcel system (`berry_property`) untuk kepemilikan wilayah 16×16×16.

- **Tujuan (*Objective*)** ✅
    - ***Self* *Objective*** ✅
        - **Luanti** ⚠️
            - **Bertahan hidup dengan membuat rumah** ✅ (`berry_home` — template house 5×5)
            - **Melawan mob** ⚠️ (slime via `livingslimes` + Creatura, lebah via `x_farming:bee`)
            - **Menambang material langka** ✅ (tracking via `berry_daily` dignode hook — 10 jenis ore)
            - **Mengalahkan Boss** ❌ (not implemented)
        - **Heartopia / BerryLantie** ✅
            - **Tugas Harian (Daily Quest)** ✅ (63 quest, 9 kategori, reward random)
            - **Tugas Event (Event Quest)** ❌ (not implemented)
            - **Memancing** ❌ (not implemented)
            - **Berkebun** ✅ (siram tanah/tanaman via `berry_wateringcan`)
            - **Menangkap Serangga** ✅ (kupu-kupu + fireflies via `group:catchable`)
            - **Memotret Burung** ❌ (not implemented)
    - ***Collaborative* *Objective*** ⚠️
        - **Luanti**
            - **Membangun Dunia** ✅ (parcel + scaffolding + furniture)
            - **Bertualang** ❌ (not implemented)
            - **Bertukar Item (barter)** ❌ (not implemented)
            - **Mengalahkan Boss** ❌
        - **Heartopia / BerryLantie**
            - **Membangun Rumah** ✅ (bisa bantu teman bangun — `berry_property` trusted builder)
            - **Pesta** ❌
            - **Acara Kompetitif** ❌

---

## Mod Details

### berry_core (`mods/berry_core/init.lua`)
```
exports: berry = { log(), register_global_listener(), emit_event() }
```
Fungsi: namespace foundation, logging dengan prefix `[Berry]`, global event emitter/listener.
⚠️ Event bus tidak digunakan oleh mod lain — semua komunikasi via direct function call.

### berry_profile (`mods/berry_profile/init.lua` + `camera.lua` + `onboarding.lua`)
```
exports: berry_profile.{get/save/load_profile(), create_default_profile(), export_bacc(),
         update_profile_field(), set_camera_default(), toggle_camera(), bind_camera_key(),
         get_onboarding_step(), advance_onboarding(), run_onboarding()}
```
Fitur:
- Player metadata persistence (schema v1, 15 fields)
- BACC export (sanitized, no password)
- Camera toggle with C key
- Onboarding state machine: profile → choose_template → choose_foundation → place_hearth → tutorial → complete
- Chat commands: `/berry_template`, `/berry_foundation`, `/berry_place_hearth`, `/berry_profile`

⚠️ **Issues:**
- Camera fallback globalstep buggy (hanya polling C untuk player terakhir yang join)
- Tidak ada migration path jika schema berubah
- `run_onboarding` hard-depend pada `berry_home`

### berry_camera (`mods/berry_camera/init.lua`)
```
exports: berry_camera.{set_first_person(), set_third_person(),
         apply_camera_preference(), toggle_perspective()}
```
⚠️ **DUPLICATE** dengan `berry_profile/camera.lua`. Fungsi sama persis.
Hanya menyediakan `/berry_camera toggle` — tidak bind C key.

### berry_input (`mods/berry_input/init.lua`)
```
exports: HOLD_THRESHOLD=0.45, MOVE_THRESHOLD_PIXELS=10, 
         init_player(), reset_hold_state(), start_hold(), update_hold(), check_hold(), get_hold_time(), cancel_hold()
```
Fungsi: state machine tap/hold per player.

### berry_interaction (`mods/berry_interaction/init.lua`)
```
exports: init_rbm_state(), rbm_pressed(), rbm_released(), handle_rbm_tap(), handle_rbm_hold_release()
callbacks: register_globalstep — polls RMB state, tap vs hold (0.45s threshold)
```
Flow:
- RMB tap (<0.45s) → engine place/interact
- RMB hold (>0.45s) → `berry_arrange.start_drag()`

⚠️ `handle_rbm_tap` adalah no-op — tidak bisa track RMB-tap interaction untuk quest.
RMB tap untuk tutorial quest ditangani via `on_rightclick` masing-masing node.

### berry_arrange (`mods/berry_arrange/init.lua`)
```
exports: active_sessions, DRAG_TIMEOUT=10,
         init_session(), is_movable(), check_permission(), start_drag(), update_drag(),
         commit_drag(), cancel_drag(), validate_placement()
```
Fitur:
- Drag session server-side dengan SHA256 session ID
- Permission integration dengan `berry_property`
- Timeout 10 detik + disconnect cleanup
- Furniture type detection: crate, chair, table, bed
- Fire objective ke `berry_daily` + `berry_quest`

⚠️ **Issues:**
- `validate_placement` hanya cek target = air — tidak ada collision detection entity
- Permission hanya di-cek saat init, tidak di re-check saat commit
- Tidak ada preview visual (BL-042 masih `[~]`)
- Redundant: `commit_drag` fire objective ke `berry_daily` DAN `berry_quest`, padahal `berry_daily.fire_objective` sudah panggil `berry_quest.progress_objective`

### berry_property (`mods/berry_property/init.lua`)
```
exports: claim_parcel(), get_parcel_at(), is_in_parcel(), get_permissions(), set_permissions(),
         add_trusted_builder(), show_parcel(), clear_parcel_markers()
callbacks: register_on_shutdown — save parcels, register_on_leaveplayer — clear markers
entity: berry_property:parcel_marker (visual corner cube)
```
Fitur:
- Parcel grid 16×16×16 dengan ID berbasis posisi
- Permission matrix: move_furniture, place_blocks, break_blocks, remove_anchors
- Visual boundary markers (8 corner entities)
- Persistent parcel storage (mod storage)

⚠️ **Issues:**
- Permissions **in-memory only** — lost on restart
- `get_parcel_at` linear scan O(n) — lambat dengan banyak parcel
- Tidak ada `unclaim_parcel` atau transfer ownership
- Tidak ada save saat `add_trusted_builder`

### berry_quest (`mods/berry_quest/init.lua`)
```
exports: QuestKinds = {TUTORIAL, STORY, DAILY, MEMO, COMMISSION},
         register_quest(), get_quest(), get_player_progress(),
         start_quest(), complete_quest(), progress_objective(),
         check_quest_completion(), reject_quest(),
         record_drop(), get_drop_count(),
         get_submittable_quests(), submit_collect_quest()
```
Fitur:
- Quest lifecycle lengkap: register → start → progress → complete → reward
- 10 objective types: talk_to_npc, collect_item, craft_item, place_node, move_object, repair_object, deliver_item, interact_with_object, use_item, visit_position
- Reward: hearth_xp, town_trust, random items (via berry_daily reward table)
- Drop tracking (player_drops table)
- Item submission from inventory (consume items → complete)

⚠️ **CRITICAL ISSUES:**
1. **No persistence** — `player_progress` table in-memory only. ALL quest progress lost on restart.
2. `submit_collect_quest` tidak dipanggil oleh chat command atau formspec handler — tidak ada cara untuk submit quest dari UI. Satu-satunya jalan: tombol di dialog Archana Berry.
3. `progress_objective` hard-depend pada `berry_quest_ui` via pcall (mild).

### berry_daily (`mods/berry_daily/init.lua`)
```
exports: pick_random_reward(), make_rewards(), get_daily_quests(), start_daily_quests(),
         weighted_random(), register_objective_handler(), fire_objective()
callbacks: register_on_dignode, register_on_craft, register_on_placenode, register_on_punchnode,
           register_on_mods_loaded (Creatura hook), register_globalstep (visit_position)
```
Fitur:
- 63 quest definitions in 10 categories
- 28-item weighted random reward table (30% chance bonus quantity)
- 7 tracking hooks:
  1. **dignode** — wood (6 types), stone (4 types), ores (7 types), terrain (sand/gravel/clay/snow/ice/cactus), plants, scaffolding, slime nodes
  2. **craft** — explicit targets + pattern-based (`:stair_`, `:slab_`, `_block`)
  3. **placenode** — scaffold group, torch, sapling, flower, furniture (30+ types via name patterns)
  4. **punchnode** — container/crate, catchable (butterflies/fireflies), bee
  5. **Creatura hook** — slime death tracking
  6. **Watering can** — soil/crop watering (via `berry_wateringcan`)
  7. **Visit position** — landmark proximity (globalstep)
- Extensible handler system: `register_objective_handler()`

⚠️ **Issues:**
- `register_quest` dipanggil setiap kali get_daily_quests generate — duplicate registrations
- visit_position globalstep iterates all players every step — overhead
- Creatura hook monkeypatches internal functions — fragile
- No persistence for generated daily quests across restart

### berry_quest_ui (`mods/berry_quest_ui/init.lua`)
```
exports: refresh(), open(), smart_focus(), accept_all()
callbacks: register_on_joinplayer (HUD after 0.5s), register_on_leaveplayer,
           register_on_player_receive_fields (journal formspec),
           register_globalstep (1s refresh + notification + auto-focus),
           register_chatcommand (/berry_quests, /berry_hud_reload)
craftitem: berry_quest_ui:journal (book to open journal)
```
Fitur:
- HUD panel dengan quest button, badge, info panel (`[fill]` image-based)
- Formspec journal: list quests, select, reject, accept_all, smart_focus
- Completion notification 3s + auto-switch ke quest berikutnya
- Smart Focus: auto-select quest paling progressable
- Warna tema purple/dark

⚠️ **Issues:**
- HUD menggunakan `[fill]` — undocumented, mungkin tidak work di semua versi Luanti
- `smart_focus` cek status "ready_to_turn_in" dan "ready_to_execute" yang tidak pernah di-set oleh code manapun

### berry_wateringcan (`mods/berry_wateringcan/init.lua`)
```
registered nodes: berry_wateringcan:{empty,full,copper_*,gold_*,diamond_*,netherite_*}
entity: berry_wateringcan:preview (mesh preview)
```
Fitur:
- 5 varian material (default, copper, gold, diamond, netherite)
- LMB pada air → isi can (max 16 uses)
- LMB pada soil/crops → siram area 3×3
- Auto-detect farming mod soil types → wet variants
- Particle effects saat menyiram
- Quest objective: `collect_item` (water), `use_item` (soil/crop)
- ABM re-wet soil setiap 15s (mencegah farming mod auto-dry)
- WET_DURATION = 6 jam (configurable via settingtypes.txt)

#### Verifikasi integrasi quest dan reward

Integrasi watering can dengan reward **sudah bekerja melalui jalur berikut**:

1. Mengisi watering can dari node air memanggil `berry_daily.fire_objective`
    dengan `collect_item/water_source`.
2. Menyiram tanah atau tanaman memanggil `berry_daily.fire_objective` dengan
    `use_item/farming:soil` atau `use_item/crop`. Area 3×3 dapat menambah
    beberapa progress dalam satu pemakaian.
3. `berry_daily.fire_objective` meneruskan progress ke
    `berry_quest.progress_objective`.
4. Saat jumlah objective terpenuhi, `berry_quest.check_quest_completion`
    langsung memanggil `complete_quest`.
5. `complete_quest` memasukkan `quest.rewards.items` ke inventory pemain dan
    mengirim chat notification `🏆 Reward: ...`.

Jadi reward **tidak diberikan setiap kali menyiram**; reward diberikan ketika
quest watering yang sedang aktif selesai. Reward tersebut diambil dari weighted
reward table dan dapat memperoleh bonus quantity/item sesuai sistem jackpot.

**Batasan yang terverifikasi:**

- Hanya quest yang sedang aktif dan memiliki objective yang cocok yang akan
  menerima progress.
- Quest watering dipilih secara acak oleh daily quest generator, jadi tidak
  setiap login pasti mendapatkan quest menyiram.
- Progress quest dan reward completion masih disimpan di memory; restart server
  dapat menghilangkan progress quest sebelum persistence diperbaiki.
- Watering can masih belum memiliki craft recipe dan biasanya diberikan melalui
  `/berry_wateringcan_give`.

⚠️ **Issues:**
- **Tidak ada craft recipe** — hanya dapat via `/berry_wateringcan_give` (privileged command)
- Menggunakan `minetest.register_node` bukan tool — punya collision/walkable properties
- Netherite variant pakai material yang tidak ada di MTG

### berry_structure (`mods/berry_structure/init.lua`)
```
registered nodes: scaffolding_wood, scaffolding_bamboo, scaffolding_metal,
                 bridge_segment_damaged, bridge_segment_repaired,
                 crate, town_notice_board
registered crafts: scaffolding wood (4) = 3×3 wood
                   scaffolding bamboo (4) = 3×3 bamboo
```
Fitur:
- 3 scaffolding types (mesh visuals)
- Bridge repair: pasang scaffolding di sebelah damaged segment → auto-repair
- Crate: interact → loot wood
- Town Notice Board: delivery system dengan formspec + submit button

⚠️ **Issues:**
- **Tidak ada craft recipe untuk scaffolding metal**
- Mesh files (.obj) harus exist atau fallback texture tidak ada
- Bridge repair hanya triggered saat placement scaffolding — tidak saat standing di atasnya
- Town notice board formspec pakai `context` inventory list yang tidak supported oleh `show_formspec`

### berry_home (`mods/berry_home/init.lua`)
```
exports: get_templates(), get_foundation_styles(), is_valid_template(), is_valid_foundation(),
         place_structure(), set_home_spawn()
templates: "Berry Cottage" (wood), "Forest Cabin" (junglewood)
foundations: ground, pillar, raft
```
Fitur:
- Build 5×5×4 house dengan furniture (bed, chest, crafting table, torch) — ditempatkan relatif terhadap origin
- Parcel claim otomatis via `berry_property.claim_parcel`
- Set home spawn point (teleport ke hearth + 2 above)

⚠️ **Issues:**
- Foundation parameter diabaikan — selalu build floor rata
- Hanya 2 template, floor plan identik (beda material doang)
- Tidak ada clear-site check sebelum build
- `claim_parcel` dipanggil setelah house dibangun — bisa gagal (parcel sudah di-claim)
- Furniture positions hardcoded, tidak rotate dengan player facing
- `set_home_spawn` reset gravity = 1 setiap kali

### berry_chat (`mods/berry_chat/init.lua`)
```
exports: berry_bubble_chat = { say_object(), say_near(), notice(), broadcast(),
                                history_get(), history_save() }
```
Fitur:
- Entity-based speech bubble (Heartopia-style)
- Bubble stacking + fade-in/out
- Radius culling (default visible range)
- Chat history logging
- Archana Berry integration
- Konfigurasi: visible radius, history limit, hide built-in chat

⚠️ **Issues:**
- 723 lines — file terlalu besar
- Globalstep 0.05s update interval — heavy
- Entity per-player untuk bubble layer — scaling issue

### berry_controls (`mods/berry_controls/init.lua`)
```
callbacks: register_on_mods_loaded — set touch_interaction = "long_dig_short_place"
           untuk semua item/nodes dengan prefix "berry_"
```
Fitur:
- Touch interaction untuk semua berry items: long-press = dig, short-press = place
- Berguna untuk tablet/phone

### berry_inventory (`mods/berry_inventory/init.lua` + `api.lua` + `sfinv_page.lua`)
```
exports: is_tool(), open()
lists: berry_belt (10), berry_pouch (10), berry_offhand (1), berry_backpack (128)
```
Fitur:
- Dual hotbar: belt + pouch + offhand + backpack
- SFINV integration (halaman tersembunyi)
- Active slot highlighting

⚠️ **Issues:**
- `open()` dan `sfinv_page.lua` = 2 UI inventory berbeda — inkonsistensi
- SFINV page hidden dari navigation — tidak bisa diakses
- Tidak ada keybinding

### berry_archana_living (`mods/berry_archana_living/`)
```
files: init.lua, util.lua, bldl.lua, inventory.lua, brain.lua, navigation.lua,
       movement.lua, dialogue.lua, pose.lua, quests.lua, cortex.lua, entity.lua
entity: berry_archana_living:hearth_guide (alias: berry_tutor:hearth_guide)
```
Fitur:
- NPC companion 3D animated (GLTF mesh) — follow/wander/wait behavior
- BLDL learning model (4 phase: imitate → random → phrase → generative)
- Chat learning (tokenization, lexicon, n-gram)
- Navigation + pathfinding + bridge building + terrain clearing
- Persistent inventory bag (32 slots, mod storage)
- Auto-collect dropped items
- Dialogue formspec dengan 10+ tombol interaktif:
  - follow/wait/wander/wave/learn_here/model status
  - start_tutorial/open_daily/open_inventory
  - submit_quests/submit_wood10
- 10 tutorial quests (T001-T010)

⚠️ **Issues:**
- Complexity jauh di luar MVP — "living companion" feature set besar
- BLDL model di mod storage — bisa besar dengan banyak pemain
- Hard-depend pada `berry_quest` meski listed sebagai optional

---

## Interaksi Sosial (v1)

- **Pertemanan** ❌
    - pemain yang saling berteman tidak dapat menyerang satu sama lain
    - pertemanan memungkinkan untuk menggunakan emote kolaborasi seperti bergandengan tangan atau berpelukan
    - **Not implemented.** Blom ada `berry_social` mod.

- **Percakapan** ✅
    - **Percakapan publik** ✅ (built-in Luanti chat)
- **Percakapan bubble** ✅ (`berry_chat` — entity-based, Heartopia-style, radius culling)
- **Email** ❌ (not implemented)

- **Emote** ❌
    - emote individu — not implemented
    - emote kolaborasi — not implemented

---

## Water & Liquid System (Research Notes)

Asuna by EmptyStar has 3 distinct water types with different colors that don't mix:

| Type | Color | Biome | Source |
|---|---|---|---|
| Sea water | Dark blue | Oceans, Shores | `default:water` (MTG default) |
| River water | Sky blue | River biomes | `default:river_water` (MTG default river) |
| Mineral water | Turquoise | Mineral Waters biome | `everness:mineral_water` (Everness mod) |

**Behavior:**
- Each water type is a separate node with a different `liquidtype`
- **They do NOT mix** — at biome borders, they collide and form a sharp visual boundary (different node IDs)
- Engine treats them as incompatible liquids, so they never merge/grade into each other
- This creates the "viscosity" illusion the player observed

**Relevance to BerryLantie:**
- Currently only `default:water` and `default:river_water` are available (from MTG/ethereal mapgen)
- Mineral water would require the Everness mod (or a custom node registered in BerryLantie)
- Adding `everness:mineral_water` to BerryLantie would bring variety to water collection quests
- The "water doesn't mix" mechanic is interesting for environmental puzzles but not yet planned

---


## Mekanika Dasar (v1)

- **Gerakan** ✅
    - berjalan ✅
    - berlari ✅ (built-in Luanti)
    - melompat ✅
    - emote ❌

- **Sudut Pandangan** ✅
    - Default: third-person rear view ✅ (`berry_camera` + `berry_profile/camera.lua`)
    - C key: toggle first-person ✅ (via `berry_profile.bind_camera_key()`)
    - Middle-drag: orbit ✅ (built-in Luanti)
    - Mouse wheel: zoom ✅ (built-in Luanti)

- **Alat (*Tools*)** ✅
    - Pickaxe/axe/shovel/sword (default Luanti, craftable, durability)
    - **berry_wateringcan** ⚠️ (5 varian, **no craft recipe yet**)
    - Bug Net (fireflies:bug_net, craftable via `fireflies` mod)

- **Sumber Daya (*Items*)** ✅
    - Kayu (6 jenis), batu (4 jenis), ore (7 jenis)
    - Terrain: sand, gravel, clay, snow, ice, cactus, obsidian
    - Makanan: apple, blueberry (dari default + farming)
    - Crafted: torch, glass, chest, furnace, brick, steel, ladder, paper, stairs, slabs, blocks
    - Furniture: 30+ jenis detectable via name patterns
    - Lainnya: honeycomb, slime goo, butterfly, firefly

- **Dunia (*level design*)** ✅
    - Open-world, procedurally generated terrain ✅
    - Parcel system: 16×16×16, claim, permission matrix ✅ (`berry_property`)
    - Parcel visual markers: 8 corner cube entities ✅
    - Scaffolding: 3 types (wood/bamboo/metal) ✅ (`berry_structure`)
    - Bridge: damaged → repaired via scaffolding adjacency ✅

- **Input System** ✅
    | Input | Hasil | Mod |
    |---|---|---|
    | LMB | Break/mine, dapat item | Engine |
    | LMB (watering can) | Siram tanah/tanaman/isi air | `berry_wateringcan` |
    | RMB tap (<0.45s) | Place/interact node | Engine + `berry_interaction` |
    | RMB hold (>0.45s) | Quick Arrange (drag furniture) | `berry_arrange` |
    | RMB hold + Q/E | Rotate (future) | — |
    | RMB hold + Shift | Fine movement (future) | — |
    | Esc during drag | Cancel drag | `berry_arrange.cancel_drag()` |

---

## Core Loop (v2)

```
Join
→ Buat/muat Berry Profile (✅ auto-create on join)
→ Dapat starter Hearth (✅ onboarding: pilih template → place → claim parcel)
→ Ikuti NPC Tutorial (✅ Archana Berry, 10 quests T001-T010)
→ Kumpulkan bahan (✅ LMB break, tracked by 63 daily quests)
→ Craft (✅ crafting tracked: scaffolding, torch, glass, stairs, slabs, blocks, dll)
→ Pasang scaffolding & bangun (✅ + furniture placement tracked)
→ Perbaiki jembatan (✅ scaffolding adjacent → auto repair)
→ Siram tanaman (✅ berry_wateringcan LMB)
→ Pancing Ikan (✅ ethereal fishing rod — 6 location-specific quests)
→ Pindahkan furniture (✅ RMB hold → Quick Arrange)
→ Lawan slime/lebah (✅ Creatura hook + bee node tracking)
→ Tangkap serangga pakai jaring (✅ fireflies:bug_net + catchable tracking)
→ Kumpulkan reward (✅ random items ke inventory)
→ Selesaikan Daily Quest (✅ submit via Archana dialogue)
→ Login kembali (⚠️ quest progress IN-MEMORY — hilang jika server restart)
```

### Implemented Daily Quest Categories (70 total)
| Category | Quests | Tracking |
|---|---|---|
| LOGGING/MINING | 10 | dignode + craft |
| TERRAIN/BLOCKS | 6 | dignode |
| CRAFTING | 13 | on_craft (exact + patterns) |
| FARMING/PLANTS | 6 | dignode + watering can |
| PLACING/BUILDING | 4 | on_placenode (scaffold, torch, sapling, flower) |
| STRUCTURE/REPAIR | 2 | arrang + repair hook |
| FURNITURE MOVE | 1 | Quick Arrange commit |
| FURNITURE PLACEMENT | 12 | on_placenode (30+ furniture types) |
| CREATURE/MOBS | 7 | punchnode + Creatura death hook + dignode |
| EXPLORATION | 2 | dignode + globalstep |
| MAGIC/STAR | 1 | dignode + craft |
| FISHING | 7 | fishing rod override (water type + biome detection) |

### Reward System (✅ working)
- 28 weighted item types (torch/coal/iron/copper/tin/gold/diamond/mese/glass/brick/seed/paper/book/ladder/fence/sand/gravel/cactus/snow/ice/apple/blueberry/chest/sign/obsidian)
- 11 jackpot item types (diamond/meselamp/mese/gold/steel/bronze/obsidian/book/chest/copper/tin)
- 1-2 random items per quest (2 untuk bonus quest)
- **35% chance bonus quantity** (1.5× multiplier on item count)
- **30% chance bonus item** — extra unexpected reward (15% of bonus items are jackpot = very rare/valuable)
- **15% chance second bonus item** — double surprise!
- Jackpot items: diamond (weight 3), meselamp (3), mese crystal (4), gold lump (5), steel ingot (6), bronze ingot (5), obsidian (4), book (4), chest (3), copper lump (6), tin lump (6)
- Reward notification: `"🏆 Reward: 8x default:torch, 3x default:iron_lump"`
- Rewards masuk inventory via `inv:add_item`

### Quest Submission (⚠️ limited)
- **Hanya bisa via Archana Berry dialogue** — tombol "Serahkan Misi" di formspec
- Submit consume items dari inventory → complete quest → grant rewards
- Tidak ada UI button untuk submit dari quest journal atau HUD

### New Quests (✅ working)

**Bee — "Nekat" (Daring) & Defeat:**
- `Nekat Pukul 1 Lebah` — hit a bee once (count=1, daring: bee deals 2 damage per punch)
- `Kalahkan 3 Lebah` — survive 3 bee encounters (count=3)
- Tracking via `register_on_punchnode` for `group:bee` + `register_on_dignode` for `group:bee_hive`
- Bee nodes (`x_farming:bee`) are temporary nodes; punching doesn't destroy them, player takes damage instead

**Insect Catching with Bug Net:**
- `Tangkap 3 Serangga dengan Jaring` — catch fireflies/butterflies using `fireflies:bug_net`
- Tracking: `register_on_punchnode` checks if wielded item is `fireflies:bug_net`, fires `catchable_net` objective
- Also fires the regular `catchable` objective simultaneously (compatible with existing catchable quests)
- Bug net crafted from sticks + farming:string (256 uses, instant dig on `group:catchable`)

**Fishing (via Ethereal mod — water-type & biome detection):**
- `Dapatkan 3 Ikan` — generic fishing, works anywhere
- `Mancing di Laut` — fish in sea water (`default:water_source` — saltwater fish, shells, junk)
- `Mancing di Sungai` — fish in river water (`default:river_water_source` — freshwater fish, drift materials)
- `Mancing di Rawa` — fish in swamp biome
- `Mancing di Gurun` — fish in desert biome
- `Mancing di Hutan Hujan` — fish in rainforest biome
- `Mancing di Air Mineral` — fish in mineral water (`everness:mineral_water_source` — rare glowing fish, crystals, mineral jackpot)
- Tracking: `minetest.override_item` wraps `ethereal:fishing_rod`'s `on_use`. Detects catch by checking if bob entity (`ethereal:bob_entity`) existed before use and is removed after. Water type detected by checking node at catch position — fires separate objective per water type.
- 32+ fish species with biome-specific distributions
- Fishing rod crafted from sticks + farming:string; requires worm bait
- 32+ fish species with biome-specific distributions (pufferfish in desert_ocean, clownfish in savanna, etc.)
- Fishing rod crafted from sticks + farming:string; requires worm bait (ethereal:worm crafted from 2× dirt)
- Junk/bonus items also catchable (bowl, stick, string, papyrus, etc.)

### Diligence System (✅ working)
- **Base quests**: 5 misi per hari
- **Bonus quests**: +1 misi per 2 quest yang diselesaikan kemarin (setelah 2 pertama)
  - 0-2 selesai kemarin → 0 bonus = 5 misi hari ini
  - 3-4 selesai kemarin → +1 bonus = 6 misi
  - 5-6 selesai kemarin → +2 bonus = 7 misi
  - 7-8 selesai kemarin → +3 bonus = 8 misi
  - 9+ selesai kemarin → +5 bonus = 10 misi (maks)
- **Tracking**: disimpan di player metadata (`berry_daily:diligence`) — survive restart
- **Persistence**: setiap kali quest selesai, `berry_daily.on_quest_complete` mencatat completed count ke metadata
- **Saat login**: `start_daily_quests` membaca riwayat kemarin, hitung bonus, auto-start quest sesuai jumlah
- **Social/ bonus quest** selalu auto-start terlepas dari count
- UI menunjukkan "X misi aktif" di formspec journal (hanya quest yang sudah diterima)
- Scrollable formspec dengan slot maksimal 10
- Quest yang belum diterima (available) tidak ditampilkan — gunakan "Ambil Semua" untuk memulai quest tambahan
- Quest baru muncul progresif: selesaikan quest aktif, lalu "Ambil Semua" untuk unlock sisanya

---

## Critical Issues (must fix)

| # | Issue | Impact | File |
|---|---|---|---|
| 1 | **Quest progress in-memory only** | Semua progress hilang saat restart server | `berry_quest/init.lua` |
| 2 | **Camera system conflict** | `berry_camera` dan `berry_profile/camera.lua` duplikat | 2 files |
| 3 | **No submit from quest journal** | Player cuma bisa submit via Archana dialogue | `berry_quest_ui/init.lua` |
| 4 | **No watering can recipe** | Hanya bisa via admin command | `berry_wateringcan/init.lua` |
| 5 | **No metal scaffolding recipe** | Hanya wood & bamboo ada craft | `berry_structure/init.lua` |
| 6 | **Permissions not saved** | Permission loss on restart | `berry_property/init.lua` |
| 7 | **RMB-tap not trackable** | Tutorial quest "interact with object" via RMB tap tidak bisa dideteksi oleh sistem quest | `berry_interaction/init.lua` |

---

## Next Steps

1. ⬜ **Persist quest progress** — save `player_progress` ke player metadata atau mod storage
2. ⬜ **Fix camera conflict** — merge atau pilih satu implementasi
3. ⬜ **Add submit button** ke quest journal formspec
4. ⬜ **Add craft recipes** — watering can, metal scaffolding
5. ⬜ **Save permissions** ke mod storage
6. ⬜ **Add RMB-tap tracking** untuk quest objectives
7. ⬜ **Implement `berry_social`** — friendship, emote
