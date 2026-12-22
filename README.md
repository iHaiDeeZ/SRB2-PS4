# SRB2-PS4

Sonic Robo Blast 2 2.2.15 ([STJr/SRB2](https://github.com/STJr/SRB2)) for jailbroken PS4 homebrew,
built in WSL Ubuntu with the PacBrew OpenOrbis toolchain (clang 12) and its PS4 SDL2 / SDL2_mixer.

## Install

1. Download `SRB2-PS4-vXX.YY.pkg` from [Releases](../../releases). The game data (`srb2.pk3`,
   `zones.pk3`, `characters.pk3`, `music.pk3` from the official 2.2.15 release) is inside.
2. Copy it to the console (USB or FTP to `/data/pkg`) and install it with GoldHEN's Package Installer.
3. Launch "Sonic Robo Blast 2" from the home screen.

Not yet: on-screen keyboard (player name, console), online play, OpenGL renderer.

SRB2 is a fan game by Sonic Team Junior, not affiliated with SEGA. Sonic the Hedgehog and related
characters are trademarks of SEGA. SRB2 and this port are GPL-2.0 (see LICENSE).

- Graphics: SRB2's software renderer, scaled (square pixels, black bars) into VideoOut buffers.
  No SDL video: its PS4 driver needs Piglet's runtime shader compiler, which retail consoles lack.
- Input: DualShock 4 through SDL's PS4 joystick driver (ScePad), one controller per signed-in user,
  hotplug; players 1 and 2 (split screen, or player 2 as Tails). Buttons are remapped to the
  XInput numbering SRB2's defaults expect.
- Audio: SDL2_mixer (OGG, MOD/XM, MP3, FLAC) on SDL's PS4 audio driver (sceAudioOut, 48 kHz).
- Runtime (port/, from DeCast-S4 / love-ps4): dlmalloc heap in system flexible memory instead of
  the OpenOrbis libc heap (which can't initialize on retail consoles), crash log, linker script
  and eboot segment fixes (toolchain/ps4-love-style.cmake).

## Controls

| DualShock 4 | In game | Menus |
|---|---|---|
| Left stick | move | navigate |
| Right stick | camera (turn / look) | |
| Cross | jump | confirm |
| Square | spin | backspace |
| Circle | custom 1 | back |
| Triangle | custom 2 | |
| L1 / R1 | toggle camera / center view | |
| R2 / L2 | fire ring / fire normal ring | |
| D-pad left / right | previous / next weapon ring | navigate |
| D-pad up / down | toss flag / scores | navigate |
| L3 / R3 | custom 3 / next viewpoint | |
| Options | pause menu | |
| Touchpad click | screenshot | |

Everything is rebindable in Options > Player 1 Controls... / Player 2 Controls....

## Two players

On PS4 every controller belongs to a signed-in user, so turn on the second controller and pick a
user (or a guest) for it when the console asks; that can happen before or during the game. The
first controller becomes player 1 (blue light bar), the second player 2 (orange light bar), with
the same button layout.

- **Multiplayer > Splitscreen...**: split screen, each player with their own controller
  (Multiplayer > Player 2... sets up player 2's name, character and color).
- **Sonic & Tails** (1 Player, character select): player 2 takes over the Tails bot as soon as
  they touch their controller; Tails goes back to the computer when he respawns.

Either controller can open the pause menu (Options) and work the menus.

## On the console

| Path | What |
|---|---|
| `/app0/assets` | game data shipped in the pkg (`srb2.pk3`, `zones.pk3`, `characters.pk3`, `music.pk3`, ...) |
| `/data/srb2` | `config.cfg`, saves, `logs/`, addons, screenshots; a `srb2.pk3` placed here overrides the pkg's data |
| `/data/srb2` | `boot-trace.log`, `crash.log` (port runtime) |

Title ID `SRBP00001`. Install the pkg with GoldHEN's Package Installer.

## Building

```
scripts/clone-srb2.sh             # upstream SRB2 at patches/BASE.txt into ~/srb2ps4-build/src/SRB2, patch applied (branch ps4)
scripts/rebuild-srb2.sh           # configure + build (logs in ~/srb2ps4-build/logs)
scripts/fetch-assets.sh           # game data from the SRB2 2.2.15 release (SRB2-v2215-Full.zip, ~179 MB)
SRB2_VERSION=01.00 scripts/package-srb2.sh [upload]
scripts/save-patch.sh "message"   # commit ~/srb2ps4-build/src/SRB2 and refresh patches/srb2-ps4.patch
python scripts/make-icon.py <SRB2>/srb2.png   # sce_sys/icon0.png
```

Run the scripts from WSL through `~/srb2ps4` (the space in "PS4 Projects" breaks linker flags).

The PS4 code in SRB2 (patches/srb2-ps4.patch) is mostly `src/sdl/ps4/`: `i_video_ps4.c` (replaces
`sdl/i_video.c`: video modes, events, controller remap), `ps4_video.c` (VideoOut presenter),
`ps4_system.c` (modules, paths, kernel log, crash info).
