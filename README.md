# BerryLantie

[![Default License: MIT](https://img.shields.io/badge/Default%20License-MIT-yellow.svg)](LICENSE)
[![Engine: Luanti](https://img.shields.io/badge/Engine-Luanti-5c9c3b.svg)](https://www.luanti.org/)
[![Status: In Development](https://img.shields.io/badge/Status-In%20Development-orange.svg)](#project-status)

> **Build a home. Grow a friendship. Keep the world standing.**

BerryLantie is an in-development **living social construction sandbox** built
for the [Luanti](https://www.luanti.org/) engine.

It combines an editable voxel world, cozy social play, lightweight survival,
collaborative construction, living creatures, and creator-oriented systems.
BerryLantie is not intended to be a direct Minecraft clone or a conventional
life simulator. Its world follows its own rules: objects have weight,
buildings require support, friendships unlock meaningful cooperation, and
damaged structures can be repaired instead of simply disappearing.

![BerryLantie Icon](docs/berrylantie_icon.png)

## Project Status

BerryLantie is currently under active design and development. Some systems in
this document are experimental or planned for later versions.

The first playable versions are intended to focus on:

- exploration and basic survival;
- block placement and structural support;
- scaffolding;
- Sky Nails and Sky Glue;
- the Sky Anchor Puller;
- falling objects, debris, and repair;
- property ownership and safe permissions;
- friendship-based cooperative building;
- at least one signature living creature.

## Core Identity

BerryLantie is a:

> **Living Open-World Social Construction Sandbox**

Its main design pillars are:

1. **Build freely.**
2. **Build logically.**
3. **Build together.**
4. **Live with the world.**
5. **Repair what has been damaged.**

## Editable Voxel World

Players can explore, mine, reshape, and develop the world.

Possible creations include:

- homes and farms;
- workshops and shops;
- roads and bridges;
- railway lines and stations;
- schools and public facilities;
- parks and town squares;
- entire towns and community projects.

Luanti provides the technical foundation. BerryLantie supplies its own visual
language, construction rules, creatures, social systems, world modes, user
interface, and gameplay identity.

## Semi-Realistic Construction

Most ordinary blocks and objects cannot remain suspended without support.
A structure may be supported by:

- terrain;
- foundations;
- pillars;
- structural beams;
- reinforcement;
- scaffolding;
- Sky Nails;
- Sky Glue.

The construction model is designed to be understandable rather than fully
engineering-accurate.

> **Every object should have a reason why it does not fall.**

### Structural Materials

#### Bamboo

- cheap and renewable;
- lightweight and flexible;
- suitable for simple scaffolding;
- easy to move;
- vulnerable to fire and heavy impact.

#### Wood

- easy to obtain and nail;
- suitable for starter homes;
- relatively lightweight;
- vulnerable to fire;
- connections may loosen under high stress.

#### Stone

- heavy and fire-resistant;
- strong before cracking;
- requires stronger support;
- may form dangerous debris when it falls.

#### Metal

- expensive and heavy;
- suitable for large or tall structures;
- resistant to minor explosions;
- may bend before breaking;
- ideal for reinforced frames and industrial scaffolding.

## Scaffolding

Scaffolding is more than a climbing block. It acts as:

- a ladder;
- a working platform;
- temporary structural support;
- a movable construction network.

Planned variants include bamboo, wood, and metal scaffolding. Connected
scaffolding can share support through its network. One anchored segment may
support additional connected sections without requiring every segment to be
individually glued, as long as the network remains within its load capacity.

## Sky Construction

### Sky Nail

The **Sky Nail** is designed for wood, bamboo, furniture, and other lightweight
materials. It allows a compatible object to remain suspended without a normal
pillar or foundation.

### Sky Glue

The **Sky Glue** is a nearly universal construction anchor. It can support many
materials and objects, but it does not make them indestructible. Its effective
strength depends on weight, material, quality, damage, and world conditions.

### Sky Anchor Puller

Sky Nails and hardened Sky Glue are not removed through ordinary hand
interaction. Players use the **Sky Anchor Puller**, a compact pry-like tool with
a thick head and extraction groove.

This makes structural removal intentional and reduces accidental collapses.
When a dangerous anchor is targeted, BerryLantie may warn the player about the
estimated consequences before removal.

## Falling Objects, Debris, and Repair

Unsupported objects may:

- fall;
- tilt;
- crack;
- break into reusable debris;
- damage nearby objects after impact.

Debris may retain information such as its material, color, ownership,
blueprint section, former position, and damage state. Repair tools can use this
information to help restore damaged structures.

Destruction is intended to create recovery gameplay rather than only permanent
loss.

## World Modes

### Peaceful World

A cozy world for building, exploration, creativity, and social play.

- hostile creatures are rare or disabled;
- accidentally hit creatures usually flee instead of attacking;
- survival pressure is minimal;
- structural gravity remains active;
- fireworks and accidents may still damage construction;
- most debris can be recovered.

Peaceful World is safer, but it is not Creative Mode.

### Normal World

The balanced BerryLantie experience.

- hostile creatures may appear in dangerous areas or at night;
- wild creatures may defend themselves;
- fire and weather can damage weak structures;
- towns may experience local threats;
- players balance exploration, survival, construction, and community life.

### Hard / Apocalypse World

A community-focused crisis mode featuring possibilities such as:

- raids and large creature migrations;
- destructive storms and fires;
- damaged infrastructure;
- dangerous environmental zones;
- giant world events and colossal creatures;
- evacuation, defense, salvage, and reconstruction.

The goal is not only to survive personally, but to protect and rebuild the
community.

## Social Systems

BerryLantie treats social interaction as gameplay rather than only chat.
Planned systems include:

- friendship levels from 1 to 20;
- paired, consent-based emotes;
- shared activities;
- collaborative construction;
- town communities and guilds;
- relationship titles;
- property and permission management.

### Friendship Level 3 and BuildBond

At Friendship Level 3, trusted players may unlock **BuildBond**. The property
owner can grant separate permissions such as:

- placing or breaking blocks;
- moving furniture;
- painting and landscaping;
- using scaffolding;
- applying Sky Nails or Sky Glue;
- removing anchors;
- modifying foundations;
- managing permissions.

Dangerous permissions are disabled by default.

Friendship does not automatically grant authority:

```text
Friendship
!= Building permission
!= Storage access
!= Tracking permission
!= Property ownership
```

A town or property may allow access for the owner, invited players, friends,
guild members, trusted builders, or everyone. Public access does not
necessarily include editing rights.

## Starter Home

New players may receive a practical starter home and personal plot rather than
a tiny shelter. The starting property may include:

- a bedroom;
- a living area;
- a small kitchen;
- basic storage;
- a workshop corner;
- a front yard and small garden;
- room for expansion.

The starter home is a beginning, not a permanent limit.

## Living World

BerryLantie creatures are intended to feel like inhabitants rather than only
enemies or resource containers.

### Sprout Pet

A small walking plant companion with roots that can enter soft soil, grip hard
surfaces, bend while being carried, and express mood through movement.

### Elastic Oak

A living walking tree whose flexible roots may become tangled. Players can
help free it without treating the creature as an ordinary monster.

### Living Flora

Living plants may appear as companions, walking trees, spirits, humanoid
plant hybrids, or unusual natural anomalies. Not every encounter is combat;
some creatures require care, rescue, observation, or environmental
interaction.

## Character Style

BerryLantie targets a **soft cuboid anime** style:

- blocky proportions connected to the voxel world;
- lightly beveled limbs;
- expressive anime-inspired faces;
- low-poly 3D hair;
- modular clothing and accessories;
- lightweight rigs suitable for multiplayer.

## Creator and Music Systems

Planned creative systems may include:

- building blueprints;
- furniture and clothing creation;
- painting, sculpture, pottery, and woodworking;
- avatar customization;
- piano, keyboard, violin, guitar, flute, angklung, cajon, drums, and other
  instruments;
- synchronized multiplayer performances;
- custom disc labels and cover art;
- MIDI import and export where legally permitted.

## Installation

### ContentDB

When BerryLantie becomes available on ContentDB:

1. Open Luanti.
2. Select **Content**.
3. Select **Browse Online Content**.
4. Search for **BerryLantie**.
5. Select **Install**.

### Manual Installation

#### 1. Download BerryLantie

Download the repository as a ZIP archive or clone it with Git:

```bash
git clone https://github.com/OWNER/berrylantie.git
```

Replace `OWNER` with the actual GitHub organization or account name.

#### 2. Extract and rename the folder

Extract the downloaded archive and rename the resulting folder to:

```text
berrylantie
```

The game directory must not contain an unnecessary nested folder.

Correct:

```text
berrylantie/
├── game.conf
├── README.md
├── LICENSE
└── mods/
```

Incorrect:

```text
berrylantie/
└── BerryLantie-main/
    ├── game.conf
    └── mods/
```

The `game.conf` file must be located directly inside the `berrylantie`
directory.

---

## Windows

### Recommended method

1. Start Luanti.
2. Open the **About** tab.
3. Select **Open User Data Directory**.
4. Close Luanti before copying the game.
5. Open or create the `games` directory.
6. Copy the `berrylantie` folder into it.

The final structure should be:

```text
<User Data Directory>\
└── games\
    └── berrylantie\
        ├── game.conf
        ├── README.md
        ├── LICENSE
        └── mods\
```

### Windows user-data location

For a Windows installation using the legacy Minetest user-data directory, the
path is commonly:

```text
C:\Users\<Username>\AppData\Roaming\minetest\games\berrylantie
```

For example, when the Windows account name is `Administrator`:

```text
C:\Users\Administrator\AppData\Roaming\minetest\games\berrylantie
```

The same location can be written using the Windows environment variable:

```text
%APPDATA%\minetest\games\berrylantie
```

To open it quickly:

1. Press `Windows + R`.
2. Enter:

```text
%APPDATA%\minetest\games
```

3. Press Enter.
4. Create the `games` directory if it does not already exist.
5. Copy the `berrylantie` folder into it.

Some Luanti installations may use a different user-data directory. When the
path above does not exist, use:

```text
Luanti → About → Open User Data Directory
```

Then place BerryLantie inside its `games` subdirectory.

### Windows portable build

For an older portable or run-in-place build, the game may instead be stored
beside the Luanti executable:

```text
<Luanti installation folder>\games\berrylantie
```

Example:

```text
D:\Games\Luanti\games\berrylantie
```

Do not install BerryLantie inside the `bin` directory.

---

## GNU/Linux

### Recommended user installation

Place BerryLantie in:

```text
~/.minetest/games/berrylantie
```

Example:

```text
/home/alex/.minetest/games/berrylantie
```

The leading dot makes `.minetest` a hidden directory.

To show hidden files in many Linux file managers, press:

```text
Ctrl + H
```

You may also install it from a terminal:

```bash
mkdir -p ~/.minetest/games
cp -r berrylantie ~/.minetest/games/berrylantie
```

If BerryLantie was downloaded as a ZIP archive:

```bash
unzip BerryLantie-main.zip
mv BerryLantie-main berrylantie
mkdir -p ~/.minetest/games
mv berrylantie ~/.minetest/games/
```

Some Luanti packages may use another user-data location. To find the active
location:

```text
Luanti → About → Open User Data Directory
```

Then place the game inside:

```text
<User Data Directory>/games/berrylantie
```

### System-wide installation

A system administrator may install the game into the system-wide Luanti games
directory. The exact path depends on the Linux distribution and package.

A user-local installation is recommended because it:

* does not require root access;
* is easier to update;
* does not modify package-managed files;
* keeps BerryLantie separate from the system installation.

---

## Verify the installation

Before starting Luanti, verify that the directory contains:

```text
berrylantie/
├── game.conf
├── mods/
├── README.md
└── LICENSE
```

The most important file is:

```text
berrylantie/game.conf
```

If the path looks like this:

```text
berrylantie/berrylantie/game.conf
```

move the inner contents one directory upward.

---

## Start BerryLantie

1. Start Luanti.
2. Select **Start Game**.
3. Create a new world.
4. Select **BerryLantie** from the game list.
5. Choose the desired map generator and world settings.
6. Start the world.

BerryLantie is a complete Luanti game. It should be placed in the `games`
directory, not in the `mods` directory.

Correct:

```text
games/berrylantie
```

Incorrect:

```text
mods/berrylantie
```

---

## Updating BerryLantie

Before updating, back up important worlds.

Worlds are normally stored separately from the game directory:

```text
<User Data Directory>/worlds/
```

To update a manual installation:

1. Close Luanti.
2. Back up the existing `berrylantie` directory if it contains local changes.
3. Download the new release.
4. Replace the old game files with the new version.
5. Keep your worlds in the `worlds` directory.
6. Start Luanti and verify the game version.

Do not delete the `worlds` directory when updating BerryLantie.

---

## Troubleshooting

### BerryLantie does not appear in the game list

Check that:

* the folder is named `berrylantie`;
* `game.conf` is directly inside that folder;
* the folder is inside the active Luanti `games` directory;
* Luanti was restarted after installation;
* the archive was fully extracted.

### The `games` folder does not exist

Create it manually inside the Luanti user-data directory:

```text
<User Data Directory>/games/
```

Then copy BerryLantie into it.

### The wrong data directory was used

Open:

```text
Luanti → About → Open User Data Directory
```

This opens the directory currently used by that Luanti installation.

## Compatibility

BerryLantie targets current stable Luanti versions. Individual releases should
state their minimum supported engine version. Older versions may not work when
newer APIs, rendering behavior, networking features, or engine fixes are
required.

## Performance Goals

BerryLantie aims to scale across a wide range of devices through:

- event-driven structural checks;
- no full-world physics scan every frame;
- localized debris simulation;
- lightweight creature behavior;
- low-poly models and texture atlases;
- level-of-detail systems;
- server-authoritative permissions;
- limited active structural regions.

Structural stability should normally be recalculated only after relevant
changes such as block placement, support removal, anchor removal, explosions,
structure movement, area loading, or world events.

## Modding

BerryLantie is built on Luanti and is intended to remain extensible. Mods may
add creatures, furniture, materials, tools, biomes, structures, activities,
instruments, clothing, and world events.

Extensions should respect BerryLantie's ownership rules, server permissions,
compatibility guidelines, and world grammar.

## Contributing

Contributions may include Lua programming, models, textures, sounds, music,
animation, game design, documentation, testing, accessibility, translations,
and performance profiling.

Before implementing a major feature, open an issue or discussion so its design
can be reviewed against BerryLantie's identity and compatibility goals.

A new feature should strengthen at least one of these areas:

- construction;
- creativity;
- social cooperation;
- exploration;
- living ecology;
- world recovery.

## Design Principles

- Realism should create understandable consequences, not unnecessary work.
- Fantasy should provide freedom without removing all rules.
- Friendship should create opportunities, not automatic authority.
- Destruction should create repair gameplay, not only permanent loss.
- Creatures should feel like inhabitants, not merely targets.
- Peaceful gameplay should remain meaningful.
- Multiplayer permissions must be validated by the server.
- BerryLantie should not depend on default Luanti visuals for its identity.

## Licensing

BerryLantie is a **mixed-license open-source project**.

### BerryLantie-original software

Unless stated otherwise, source code created specifically for BerryLantie is
licensed under the **MIT License**.

```text
SPDX-License-Identifier: MIT
```

See [`LICENSE`](LICENSE).

### Open-source heritage

BerryLantie may contain code, textures, sounds, or other material inherited
from Minetest Game and other open-source projects. Those files remain under
their original licenses:

- inherited Minetest Game source code: **LGPL-2.1-or-later**;
- inherited Minetest Game media: **CC-BY-SA-3.0**;
- third-party components: the license stated by their respective authors.

The root MIT License does not relicense inherited or third-party material.
See [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) and the
[`LICENSES`](LICENSES/) directory.

> **BerryLantie grows from open-source roots while keeping every contributor's
> work, license, and attribution visible.**
