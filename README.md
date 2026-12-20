<div align="center">

<img src="assets/banner.svg" alt="BreathOfTheWildiOS: Breath of the Wild, native on iPhone" width="100%">

<br>

[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?logo=discord&logoColor=white)](https://discord.gg/Y5zKSrMETU)
![Platform](https://img.shields.io/badge/platform-iOS%2027.2-black?logo=apple)
![CPU](https://img.shields.io/badge/CPU-native%20ARM64-blue)
![Graphics](https://img.shields.io/badge/graphics-Metal%204-orange)
![iPhone Duo](https://img.shields.io/badge/iPhone%20Duo-30%20FPS-brightgreen)
![Cheats](https://img.shields.io/badge/cheats-196-7fe0c6)
![Version](https://img.shields.io/badge/game-1.6.0-7fe0c6)

**The Nintendo Switch version of The Legend of Zelda: Breath of the Wild, as a native iPhone app.**<br>
Hyrule, 196 built-in cheats, and no emulated CPU.

[Build it](docs/BUILDING.md) · [Cheats](docs/CHEATS.md) · [What was changed](docs/FIXES.md) · [Discord](https://discord.gg/Y5zKSrMETU) · [Tears of the Kingdom](https://github.com/ibuhs/TearsOfTheKingdomiOS) · [Age of Calamity](https://github.com/ibuhs/AgeOfCalamityiOS) · [More native iOS ports](https://github.com/ibuhs/NativeiOSPorts)

</div>

---

The Switch and the iPhone both run ARM64. [NX 18](https://github.com/kencalx/NX18) uses that: it rewrites the few instructions iOS refuses, stands in for the console's system, and draws the game with Metal. NX 18 already plays Breath of the Wild. This repository adds **196 cheats**, gathered from every public list we could find, that work in a signed iPhone app, and scripts that build it in two commands.

> [!IMPORTANT]
> **Bring your own copy of the game.** There is no game code, art, sound or key in this repository. You build the app on your Mac from the game and update you dumped from your own console. Don't share the app you build: it contains your copy of the game.

## At a glance

| | |
| --- | --- |
| 🎮 **Frame rate** | 30 FPS, the game's own rate (the Switch version runs at 30 as well) |
| 🧪 **Cheats** | [196 of them](docs/CHEATS.md), in the in-game menu, all off at first |
| ✨ **Shaders** | All 19,420 are translated on your Mac, not on the phone |
| 🕹️ **Controls** | Game controllers, and NX 18's touch controls |
| 💾 **Memory** | 3.4 GB at most in the sessions below |
| 📦 **App size** | 15.0 GB |

## Performance

Two sessions on an iPhone Duo on 2026-12-20, both with this build. Neither crashed:

| Session | Phone | Cheats on | Average after the first minute | Slowest second |
| --- | --- | --- | --- | --- |
| 8.9 minutes | warm | 18 | **30.0 FPS** | 29.1 FPS |
| 7.8 minutes | warm, then hot for the last 5 minutes | 19 | **30.0 FPS** | 26.2 FPS |

Breath of the Wild runs at 30 frames a second, as on the Switch, and it held that even with the phone hot. It used at most 3.4 GB of memory.

## The cheats

196 cheats in 12 groups: Player · Movement (one jump and one speed at a time) · Combat and Champions · Runes, Horse and Master Cycle · Items · Equipped Gear: Bonuses · Change the Current Bow or Shield (one at a time) · Change the Current Weapon: Weapons (one at a time) · Change the Current Weapon: Items x999 · Change the Current Weapon: Animals, People, Objects · World and Picture · Colors. **[The full list](docs/CHEATS.md)** names each one and says how they were checked.

On an iPhone, the game's code is signed and can't be changed while it runs, and many cheats change code. So each of the 29 cheats that do is built into the game's code as a small switch **before** the app is signed: off, the game runs its own instruction; on, the cheat's. The in-game menu only flips the switch, which iOS allows. The other cheats change only the game's data, as they do on a console.

Cheats that change your save's values (hearts, rupees, items) wait until a save is loaded. Started too early, one of them crashed Breath of the Wild while it was starting; now each checks first that the player is there.

## Getting started

**You need**

- an Apple silicon Mac on macOS 27.2 or later, with Xcode 27.2 or 27.3, [Homebrew](https://brew.sh) and Python 3.12 or later
- an iPhone 18 or later or an iPhone Duo, on iOS 27.2 or later (played on the Duo)
- your own dump of the game, its **1.6.0** update, and your console's `prod.keys`
- about 45 GB free on the Mac besides the game files, and 17 GB on the phone

```sh
brew install xcodegen zstd
git clone https://github.com/ibuhs/BreathOfTheWildiOS.git
cd BreathOfTheWildiOS

# get NX 18 and apply the patches
tools/setup.sh

# build local/BreathOfTheWild.ipa
tools/build.sh ~/Games/BreathoftheWild ~/Games/prod.keys
```

Then sign and install it with your own Apple account. **[The build guide](docs/BUILDING.md)** has every step, the two entitlements the app needs, and what to do when something goes wrong.

## How it works

```mermaid
flowchart LR
  subgraph Mac["On your Mac"]
    A["Your game + 1.6.0 update"] --> B["Rewriter<br/>replaces what iOS refuses,<br/>adds the cheat switches"]
    A --> C["Shader translator<br/>19,420 shaders to Metal"]
    B --> D["Signed app"]
    C --> D
  end
  subgraph Phone["On your iPhone"]
    D --> E["The game's own ARM64 code"]
    E --> F["System stand-in<br/>files, users, sound, input"]
    E --> G["NVN graphics on Metal 4"]
  end
```

| Part | Approach |
| --- | --- |
| **CPU** | The game's own machine code, run directly. Nothing is emulated and no JIT is needed |
| **GPU** | The Switch's NVN graphics calls are carried out with Metal; shaders are translated ahead of time |
| **System** | Reimplemented by NX 18: files, accounts, sound, input, fonts |
| **Cheats** | Small switches built into the game's code before signing, flipped from the in-game menu |

## In this repository

| Path | What it is |
| --- | --- |
| [patches/](patches) | Two patches for NX 18, applied in order. The same two are in all three Zelda repositories |
| [tools/](tools) | `setup.sh`, `build.sh`, `sign.sh` and `test.sh` |
| [mods/](mods) | The cheat list the app is built with |
| [docs/BUILDING.md](docs/BUILDING.md) | From a new Mac to the game on your phone |
| [docs/CHEATS.md](docs/CHEATS.md) | Every cheat, and how they were checked |
| [docs/FIXES.md](docs/FIXES.md) | Every change, its cause and its test |
| `nx18/`, `local/` | The engine and your private builds. Ignored by git |

## Community

Questions, builds and other ports: **[join the Discord](https://discord.gg/Y5zKSrMETU)**. A cheat that does nothing, or something that breaks? Open an issue with your device, where you were in the game, the cheats you had on, and the log from the in-game menu › **Share log**.

## Credits

- **[NX 18](https://github.com/kencalx/NX18)** by kencalx and contributors: the engine this port runs on, with its profile for Breath of the Wild.
- **[NXNative](https://github.com/seedds/nxnative)** by seedds and contributors: the project NX 18 is built on.
- The people who found and shared the cheat codes in the [lists named in CHEATS.md](docs/CHEATS.md#sources).

## License

The patches change NX 18, which is under the MIT License. They are offered under the same terms, and its [notice](third-party/NX18-LICENSE) is included.

The Legend of Zelda: Breath of the Wild belongs to Nintendo. This is an unofficial fan project. It is not affiliated with or endorsed by Nintendo or Apple.
