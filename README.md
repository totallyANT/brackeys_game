# Slime Knight

A short 2D platformer made with Godot 4.8. Stomp slimes, collect coins, buy new
knight colors and beat the giant slime at the end.

![Title screen](docs/title.png)

| Level 1 | Knight shop | The boss |
|---|---|---|
| ![Level 1](docs/level1.png) | ![Knight shop](docs/shop.png) | ![Giant slime boss](docs/boss.png) |

## Features

- Four levels, the last one a boss fight
- Springs, spikes, crumbling platforms and spiked slimes
- A checkpoint flag in each of the first three levels
- Three medals per level: finish it, find every coin, beat the target time
- Coins that carry over between levels and buy four extra knight colors
- Progress and settings saved automatically

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | A / D or Left / Right | Left stick or D-pad |
| Jump | Space, W or Up | A |
| Roll | Shift | B |
| Pause | Esc | Start |

Land on slimes to squash them. Spiked slimes hurt when stomped, so roll past
them instead. Rolling does not protect you from spikes.

## Running it

1. Install [Godot 4.8](https://godotengine.org/download) (the standard version).
2. Clone this repository.
3. In Godot's project manager, choose **Import** and pick `project.godot`.
4. Press **F5**.

To build the web version, install the export templates (**Editor > Manage Export
Templates**), create a `build/web` folder, then use **Project > Export > Web**.

## Project layout

| Folder | Contents |
|---|---|
| `scenes/` | Levels, menus and reusable objects |
| `scripts/` | The game code |
| `assets/` | Tileset, menu theme and the knight recolor shader |
| `brackeys_platformer_assets/` | Art, sound, music and fonts |
| `addons/godot_ai/` | Editor plugin used during development; left out of the web build |
| `docs/` | Screenshots for this page |

## Credits

The art, sound, music and fonts come from the Brackeys platformer asset pack,
released under Creative Commons Zero (CC0):

- Knight, slimes, platforms and coin: analogStudios_
- World tileset and fruit: RottingPixels
- Sounds: Brackeys, Asbjørn Thirslund
- Music: Brackeys, Sofia Thirslund
- Fonts: Jayvee Enaguas (HarvettFox96)

Links are in [LICENSE & CREDITS.txt](<brackeys_platformer_assets/LICENSE & CREDITS.txt>).
