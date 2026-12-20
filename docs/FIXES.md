# What was changed

The same two patches are in all three Zelda repositories ([Breath of the Wild](https://github.com/ibuhs/BreathOfTheWildiOS), [Tears of the Kingdom](https://github.com/ibuhs/TearsOfTheKingdomiOS), [Age of Calamity](https://github.com/ibuhs/AgeOfCalamityiOS)): they are the engine all three apps were built with.

| Patch | What it holds |
| --- | --- |
| [0001-shared-engine.patch](../patches/0001-shared-engine.patch) | The built-in cheat switches, and our engine fixes from other ports (below) |
| [0002-zelda-cheats.patch](../patches/0002-zelda-cheats.patch) | Each of the three games' code cheats as a table: address, the game's own instruction, the cheat's |

## 1. Code cheats in a signed app

**Problem.** Most cheats replace an instruction in the game's code. On an iPhone, an app's code is signed and its pages can never be made writable, so those cheats can't work there.

**Change.** Each instruction a cheat replaces is rewritten, before the app is signed, into a branch to a small stub. The stub reads one word on a page of its own (`main + 0x2d6c000` in this build, from `+0x400`) and runs either the game's instruction or the cheat's. The cheat file only writes that word: `04000000 <address> 00000001`. The host clears it again when the cheat is turned off or its button is let go, so nothing has to be restored (`dm/tools/cheat_sites.py`, `hle_cheats.c`).

**Test.** The engine's cheat tests, 164 of 164 checks (`tools/test.sh`), and the cheats in play on a Mac ([CHEATS.md](CHEATS.md#how-they-were-checked)).

## 2. Cheats that follow pointers wait for a save

**Problem.** With "999999 Rupees" on from the first start, Breath of the Wild crashed while it was starting. Such cheats follow a chain of pointers from the game's program to the save's data, and before a save is loaded that chain leads into something else.

**Change.** Each cheat that starts from such a pointer now first checks that the player is there (`[[main + 0x2CC5DE8] + 0x30] + 0x10` for Breath of the Wild), and does nothing until it is. Cheats can now be left on between sessions.

**Test.** Breath of the Wild with 41 cheats on and Tears of the Kingdom with 73 on from launch both loaded a save without a crash, and the cheats then worked.

## 3. Cheats that undo each other

**Problem.** Some lists hold two versions of a cheat, for example two moon jumps. With both on, one put back what the other wrote, and it looked as if neither worked.

**Change.** Such cheats share a group named "one at a time".

**Test.** With only "Moon Jump (hold X)" on, Link rose above the treetops in Breath of the Wild.

## 4. The engine fixes from other ports

`0001-shared-engine.patch` also carries the engine changes made for our other Switch ports. Each is off unless a game's profile or a setting asks for it, except the first two:

- **The Mac host builds again** under Swift 6.4: the Swift plugins' path is given to the compiler.
- **libopus's tables stay each module's own** (`loader.c`): a game whose program carries its own libopus no longer has its voices decoded with the wrong tables (EA SPORTS FC 24, Hogwarts Legacy).
- Data that shares a 16 KB page with code is moved off it (`mod_layout.py`), and jump tables the rewriter refused are copied (EA SPORTS FC 24).
- A game that picks its own user at start, the frame-rate lock for 60 FPS, the friends and online-module answers a few games need (EA SPORTS FC 24, FC 27, Tomb Raider, Shrek 2).
- Two iPhone builds at once no longer wipe each other's generated files, and Unity's memory sizes are also found when an older compiler loads them (Subnautica: Below Zero).
- A sound check for crackle, `DM_AUDIO_CHECK=1`, off by default.
- Scripted button presses on a Mac (`DM_KEYS`, `DM_CTL`) also reach button cheats, so a cheat that needs a held button can be tested there.

## Tests

`tools/test.sh` runs NX 18's own tests for the files these patches change, in under a minute, without game files. One check is skipped: it expects every build a profile names in its code tables to be one of the profile's listed versions. NX 18's Breath of the Wild profile lists 1.9.0, and the cheats here are for 1.6.0, the update this port was played with. Listing 1.6.0 in the profile would change how the game is built, so it was left as it is.
