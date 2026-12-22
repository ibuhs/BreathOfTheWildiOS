# What was changed

This version runs on a newer NX 18 than our [Tears of the Kingdom](https://github.com/ibuhs/TearsOfTheKingdomiOS) and [Age of Calamity](https://github.com/ibuhs/AgeOfCalamityiOS) ports, so its patches are its own.

| Patch | What it holds |
| --- | --- |
| [0001-built-in-cheats.patch](../patches/0001-built-in-cheats.patch) | Cheat switches built into the game's code |
| [0002-shared-engine-fixes.patch](../patches/0002-shared-engine-fixes.patch) | Engine fixes from our other ports (below) |
| [0003-breath-of-the-wild-cheats.patch](../patches/0003-breath-of-the-wild-cheats.patch) | The 1.9.0 code cheats as a table: address, the game's own instruction, the cheat's |

The 60 frames a second are NX 18's own work: its Breath of the Wild profile, made for 1.9.0, keeps the game's speed right at that rate.

## 1. Code cheats in a signed app

**Problem.** Most cheats replace an instruction in the game's code. On an iPhone, an app's code is signed and its pages can never be made writable, so those cheats can't work there.

**Change.** Each instruction a cheat replaces is rewritten, before the app is signed, into a branch to a small stub. The stub reads one word on a page of its own (`main + 0x1e9c000` in this build, from `+0x400`) and runs either the game's instruction or the cheat's. The cheat file only writes that word: `04000000 <address> 00000001`. The host clears it again when the cheat is turned off or its button is let go, so nothing has to be restored (`dm/tools/cheat_sites.py`, `hle_cheats.c`).

**Test.** The engine's cheat tests, 164 of 164 checks (`tools/test.sh`), and the cheats in play on a Mac ([CHEATS.md](CHEATS.md#how-they-were-checked)).

## 2. Cheats that follow pointers wait for a save

**Problem.** With "999999 Rupees" on from the first start, Breath of the Wild crashed while it was starting. Such cheats follow a chain of pointers from the game's program to the save's data, and before a save is loaded that chain leads into something else.

**Change.** Each cheat that starts from such a pointer now first checks that the player is there (`[main + 0x1E13ED0]`, then `+ 0x60`), and does nothing until it is. Cheats can now be left on between sessions.

**Test.** With 12 cheats on from launch on a Mac, the game reached its title, loaded a save without a crash, and the cheats then worked.

## 3. Cheats that undo each other

**Problem.** Some lists hold two versions of a cheat, for example two moon jumps. With both on, one put back what the other wrote, and it looked as if neither worked.

**Change.** Such cheats share a group named "one at a time".

**Test.** With "Moon Jump: Low Gravity (hold X)" on, Link rose about 30 meters.

## 4. The engine fixes from other ports

`0002-shared-engine-fixes.patch` carries fixes made for our other Switch ports:

- **A new render buffer that a game never cleared starts at zero** (`nvn_mtl.m`), off unless a game's profile asks for it. Draws done as compute stay inside their viewport, and old invalid numbers in reused render targets are cleared. Together these ended the white flashes in Hogwarts Legacy.
- **libopus's tables stay each module's own** (`loader.c`, in `0001`): a game whose program carries its own libopus no longer has its voices decoded with the wrong tables (EA SPORTS FC 24, Hogwarts Legacy).
- Scripted button presses on a Mac (`DM_KEYS`, `DM_CTL`) also reach button cheats, so a cheat that needs a held button can be tested there.

## Tests

`tools/test.sh` runs NX 18's own tests for the files these patches change, in under a minute, without game files. Two checks are skipped, `test_entry_forms` and `test_index_is_current`: on this NX 18 commit they fail without our patches too, over another game's profile.
