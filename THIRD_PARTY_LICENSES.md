# BerryLantie Licensing Map

BerryLantie grows from original work and open-source roots. The root
[`LICENSE`](LICENSE) file is intentionally a clean MIT License so repository
hosting services can identify the project's default license correctly.

The root MIT License applies only where no more specific file, directory, or
component notice exists. It does **not** replace the original licenses of
inherited or third-party work.

## Original BerryLantie Code

Unless a file, directory, or accompanying notice states otherwise, source code
created specifically for BerryLantie is licensed under the **MIT License**.

```text
SPDX-License-Identifier: MIT
```

Full text:

```text
LICENSE
LICENSES/MIT.txt
```

## Inherited Minetest Game Code

Source code inherited or adapted from Minetest Game remains licensed under the
**GNU Lesser General Public License, version 2.1 or later**.

```text
SPDX-License-Identifier: LGPL-2.1-or-later
```

Original copyright and author notices must remain intact. Files substantially
derived from LGPL-covered code remain subject to the applicable LGPL terms.

Full text:

```text
LICENSES/LGPL-2.1-or-later.txt
```

## Inherited Minetest Game Media

Textures, sounds, and other media inherited from Minetest Game remain licensed
under the **Creative Commons Attribution-ShareAlike 3.0 Unported License**.

```text
SPDX-License-Identifier: CC-BY-SA-3.0
```

Relevant inherited attribution includes, where applicable:

```text
Copyright (C) 2010-2012 celeron55, Perttu Ahola <celeron55@gmail.com>
```

Additional authors may be listed in the corresponding mod or asset directory.
Those notices must also remain available.

The inherited menu header attribution, where that asset is still present, is:

```text
Copyright (C) 2015 paramat
License: CC-BY-SA-3.0
```

Full text:

```text
LICENSES/CC-BY-SA-3.0.txt
```

## Third-Party Components and Assets

Third-party source code, textures, models, sounds, music, fonts, libraries, and
other files may use different licenses. Their own notices take precedence over
the repository's default MIT License.

Licensing information should be stored in at least one appropriate location:

```text
README.md
README.txt
LICENSE
LICENSE.txt
<filename>.license
CREDITS.md
```

## BerryLantie License Rule

> Original BerryLantie work uses MIT by default. Inherited work keeps the
> license and attribution under which it was received.

## Recommended SPDX Markers

New BerryLantie Lua files:

```lua
-- SPDX-License-Identifier: MIT
```

Inherited LGPL Lua files:

```lua
-- SPDX-License-Identifier: LGPL-2.1-or-later
```

Media metadata or adjacent `.license` files:

```text
SPDX-License-Identifier: CC-BY-SA-3.0
```

## No Warranty

BerryLantie and all included components are provided without warranty, subject
to the disclaimers contained in their respective licenses.
