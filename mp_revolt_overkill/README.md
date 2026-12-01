# mp_revolt_overkill

A copy of the Revolt mod scripts with overkill class presets added.
`mp_revolt` itself is not changed.

The only changed file is `maps/mp/RevoltMenu/_revoltFuncs.gsc`. It adds
presets 5-8, each an L96A1 plus a second primary, both gold, with no pistol:

| # | Class |
|---|-------|
| 5 | L96A1 + WA2000 |
| 6 | L96A1 + Olympia |
| 7 | L96A1 + SPAS-12 |
| 8 | L96A1 + Skorpion |

Create-a-class can't hold two primaries, so these are given by script on
every spawn through the `revolt_preset` dvar, not written to a CAC slot.

## Building

This folder only has the scripts. To build it as its own mod:

1. Copy this folder to `<Black Ops>/mods/mp_revolt_overkill`.
2. Copy your `mp_revolt` zone source (`mod.csv`) and UI menus over, since
   they aren't in this repo.
3. In `ui_mp/revolt_presets.menu`, add one lobby button per overkill class
   (below), then build `mod.ff` with the mod tools.

Lobby button action for preset 5. For the others, change the number and
name to match 6-8:

```
play "uin_navigation_click" ; setdvar revolt_preset "5" ; setdvar revolt_preset_name "L96A1 + WA2000 OVERKILL" ; setdvar revolt_preset_msg "L96A1 + WA2000 OVERKILL  ->  EVERY SPAWN" ;
```

The lobby buttons only work for the host. Other players can pick these
classes from the in-game Revolt menu (weapons menu -> class preset).
