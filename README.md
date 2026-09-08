# BerryLantie

[![Engine: Luanti](https://img.shields.io/badge/Engine-Luanti-5c9c3b.svg)](https://www.luanti.org/)
[![Status: In Development](https://img.shields.io/badge/Status-In%20Development-orange.svg)](#status)

> **Build a home. Grow a friendship. Keep the world standing.**

BerryLantie is an in-development living social construction sandbox for the
[Luanti](https://www.luanti.org/) engine. It combines an editable voxel world,
cozy survival, collaborative construction, daily objectives, living creatures,
property permissions, and repair-focused world design.

BerryLantie is not a direct Minecraft clone or a conventional life simulator.
Its long-term direction includes supported construction, scaffolding, anchors,
falling debris, friendship, and community recovery.

## Status

The current milestone is **`0.1.0-alpha`**. The repository contains a working
prototype with partial systems; it is not yet a finished release.

### Implemented prototype systems

- Berry Profile stored in player metadata, with onboarding state and BACC export;
- third-person camera default and `C` perspective toggle;
- tap/hold input abstraction and RMB Quick Arrange furniture movement;
- parcel ownership, trusted builders, and server-side permission checks;
- starter Hearth templates and home spawn;
- Archana Berry living companion and tutorial quest chain;
- daily quest generation, progress hooks, HUD/journal, and random item rewards;
- scaffolding, bridge repair, crate, and town notice board prototype;
- bubble chat, touch controls, and expanded inventory prototype;
- optional watering can with soil/crop quest tracking and reward integration.

### Partial or not yet implemented

- quest progress is still in memory and does not survive a server restart;
- free cursor support is design-only; stock Luanti uses the fallback interaction;
- Quick Arrange has no visual valid/invalid placement preview;
- parcel permission persistence and some migration paths need hardening;
- friendship, BuildBond, emotes, economy, and event quests are not implemented;
- Sky Nail, Sky Glue, Anchor Puller, falling objects, and debris recovery are
	planned structural systems, not shipped features;
- `berry_wateringcan` is present in the repository but is not enabled by the
	current `game.conf`; it also has no normal craft recipe.

See [`IMPLEMENTATION_STATUS.md`](IMPLEMENTATION_STATUS.md),
[`docs/Core-Concept.md`](docs/Core-Concept.md), and [`TEST_MATRIX.md`](TEST_MATRIX.md)
for more detailed and sometimes lower-level status notes.

## Core gameplay loop

```text
Join
→ Create or load a Berry Profile
→ Receive a starter Hearth
→ Meet Archana Berry
→ Gather and craft
→ Place scaffolding and repair structures
→ Build or rearrange furniture
→ Complete daily objectives
→ Claim random rewards
→ Return later and continue
```

The final step is currently limited by the known in-memory quest persistence
gap. Player profile metadata and several other systems do persist.

## Construction identity

BerryLantie aims for construction rules that are understandable rather than
fully engineering-accurate:

- terrain, foundations, pillars, beams, and scaffolding can support structures;
- bamboo is lightweight and renewable;
- wood is accessible and suitable for starter homes;
- stone is heavy and resistant to fire;
- metal is expensive and suitable for reinforced frames;
- future Sky Nails and Sky Glue will support intentional suspended construction.

The principle is:

> **Every object should have a reason why it does not fall.**

The anchor and falling systems remain planned and are not currently available.

## Social and property rules

BerryLantie separates friendship from authority:

```text
Friendship
!= Building permission
!= Storage access
!= Property ownership
```

Public visiting does not automatically grant editing rights. Parcel permissions
are checked server-side for supported actions such as furniture movement and
block placement. The planned social/friendship layer has not been implemented.

## BerryLantie mods

The following custom mods are enabled by the current `game.conf`:

| Mod | Role |
|---|---|
| `berry_core` | Namespace, logging, and event bus |
| `berry_profile` | Player profile and onboarding |
| `berry_input` | Tap/hold input state |
| `berry_camera` | Camera perspective management |
| `berry_interaction` | RMB tap/hold routing |
| `berry_arrange` | Quick Arrange furniture movement |
| `berry_property` | Parcels and permissions |
| `berry_quest` | Unified quest lifecycle |
| `berry_daily` | Daily quests and reward tables |
| `berry_home` | Starter Hearth construction |
| `berry_quest_ui` | Quest HUD and journal |
| `berry_archana_living` | Archana companion and tutorial |
| `berry_controls` | Touch interaction settings |
| `berry_structure` | Scaffolding and bridge prototype |
| `berry_chat` | Bubble chat |
| `berry_inventory` | Belt, pouch, offhand, and backpack prototype |

`berry_wateringcan` is an optional repository mod and is intentionally listed
separately because it is not enabled in `game.conf` yet. The repository also
contains inherited and third-party mods used by the game; they are not all
BerryLantie-original systems.

## Daily quests and rewards

Daily objectives cover gathering, crafting, planting, construction, furniture,
creatures, exploration, and fishing hooks where their supporting mods are
available. Completing an active quest can grant weighted random Luanti items,
including occasional bonus or jackpot items.

The optional watering can integrates with this system as follows:

1. Filling it advances the `water_source` collection objective.
2. Watering soil or crops advances `farming:soil` or `crop` objectives.
3. Reaching the objective count automatically completes the quest.
4. `berry_quest` adds the reward to the player's inventory and sends a reward
	 notification.

Watering does not grant a reward on every use; the reward belongs to the quest
completion. Quest progress persistence is still a known limitation.

## Installation

BerryLantie is a complete Luanti game. Install it in the `games` directory,
not inside `mods`.

### Windows

1. Start Luanti and open **About → Open User Data Directory**.
2. Close Luanti before copying files.
3. Copy this repository to the `games` directory.

The usual legacy path is:

```text
C:\Users\<Username>\AppData\Roaming\minetest\games\berrylantie
```

For the `Administrator` account:

```text
C:\Users\Administrator\AppData\Roaming\minetest\games\berrylantie
```

Portable Luanti builds may instead use:

```text
<Luanti installation>\games\berrylantie
```

Do not put the game in the `bin` directory.

### GNU/Linux

Place the game in the active Luanti user-data directory, commonly:

```text
~/.minetest/games/berrylantie
```

Use **About → Open User Data Directory** when the installation uses another
location.

### Verify the folder layout

The game file must be directly inside the game folder:

```text
berrylantie/
├── game.conf
├── mods/
├── README.md
└── LICENSE.txt
```

Avoid an extra archive directory such as
`berrylantie/BerryLantie-main/game.conf`.

## Start the game

1. Start Luanti.
2. Select **Start Game**.
3. Create a new world.
4. Select **BerryLantie**.
5. Choose world settings and start the world.

The configured minimum engine version is Luanti/Minetest **5.10**. Development
targets Luanti **5.12+**; compatibility with every engine release is not
guaranteed.

## Useful commands

Player-facing commands include:

- `/berry_profile` — inspect the current Berry Profile;
- `/berry_template` — choose a starter home template;
- `/berry_foundation` — choose a foundation style;
- `/berry_place_hearth` — place the starter Hearth;
- `/berry_camera toggle` — switch camera perspective;
- `/berry_quests` — open the quest journal;
- `/berry_hud_reload` — refresh the quest HUD.

The repository also contains privileged or development commands for parcels,
Archana, structures, and watering-can testing. These should not be treated as
normal player progression commands; for example, `/berry_wateringcan_give`
requires the `give` privilege.

## Updating and backups

Back up worlds before updating the game. Worlds are normally stored separately
from the game directory under the active Luanti user-data directory:

```text
<User Data Directory>/worlds/
```

Replace game files with the new version while keeping the `worlds` directory.
Do not delete worlds during an update.

## Performance and compatibility goals

The project aims to use localized structural checks, lightweight creature
behavior, low-poly assets, server-authoritative permissions, and limited active
simulation regions. These are design goals; profiling and compatibility testing
are still ongoing.

## Contributing

Contributions are welcome in Lua programming, models, textures, sounds,
animation, documentation, testing, accessibility, translations, and profiling.
Before implementing a major feature, compare it with `AGENTS.md` and open an
issue or discussion so the design can be reviewed against the project's goals.

## Licensing

BerryLantie is a mixed-license repository. The root [`LICENSE.txt`](LICENSE.txt)
documents the inherited Minetest Game licensing and attribution requirements.
Individual bundled mods and assets may have their own `LICENSE`, `LICENSE.txt`,
`README`, or attribution files and retain their original licenses.

In particular, do not assume that the root license relicenses every bundled
third-party mod or media asset. Check the relevant mod directory before
redistributing modified or extracted assets.
