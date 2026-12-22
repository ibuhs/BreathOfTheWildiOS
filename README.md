<div align="center">

<img src="assets/banner.svg" alt="BreathOfTheWildiOS: Breath of the Wild, native on iPhone" width="100%">

<br>

[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?logo=discord&logoColor=white)](https://discord.gg/Y5zKSrMETU)
![Platform](https://img.shields.io/badge/platform-iOS%2027.2-black?logo=apple)
![CPU](https://img.shields.io/badge/CPU-native%20ARM64-blue)
![Graphics](https://img.shields.io/badge/graphics-Metal%204-orange)
![iPhone Duo](https://img.shields.io/badge/iPhone%20Duo-60%20FPS-brightgreen)
![Cheats](https://img.shields.io/badge/cheats-157-7fe0c6)
![Version](https://img.shields.io/badge/game-1.9.0-7fe0c6)

**The Nintendo Switch version of The Legend of Zelda: Breath of the Wild, as a native iPhone app.**<br>
Hyrule at 60 frames a second, 157 built-in cheats, and no emulated CPU.

[Build it](docs/BUILDING.md) · [Cheats](docs/CHEATS.md) · [What was changed](docs/FIXES.md) · [Discord](https://discord.gg/Y5zKSrMETU) · [Tears of the Kingdom](https://github.com/ibuhs/TearsOfTheKingdomiOS) · [Age of Calamity](https://github.com/ibuhs/AgeOfCalamityiOS) · [More native iOS ports](https://github.com/ibuhs/NativeiOSPorts)

</div>

---

The Switch and the iPhone both run ARM64. [NX 18](https://github.com/kencalx/NX18) uses that: it rewrites the few instructions iOS refuses, stands in for the console's system, and draws the game with Metal. NX 18 already plays Breath of the Wild **1.9.0** at 60 FPS, twice the Switch version's rate. This repository adds **157 cheats** that work in a signed iPhone app, and scripts that build it in two commands.

> [!IMPORTANT]
> **Bring your own copy of the game.** There is no game code, art, sound or key in this repository. You build the app on your Mac from the game and update you dumped from your own console. Don't share the app you build: it contains your copy of the game.

## At a glance

| | |
| --- | --- |
| 🎮 **Frame rate** | 60 FPS, with the game at its normal speed (the Switch version runs at 30)
| 🖼️ **Resolution** | 1600 × 1120, shown at 1920 × 1344: the shape of the Duo's screen. 85% of that once the phone is warm | |
| 🧪 **Cheats** | [157 of them](docs/CHEATS.md), in the in-game menu, all off at first |
| ✨ **Shaders** | All 19,592 are translated on your Mac, not on the phone |
| 🕹️ **Controls** | Game controllers, and NX 18's touch controls |
| 💾 **Memory** | 3.2 GB at most in the session below |
| 📦 **App size** | 14.8 GB |

## Performance

One session on an iPhone Duo on 2026-12-22, 5.6 minutes from opening the app, with Frame Generation off and no crash:

| Time since launch | Average | Phone |
| --- | --- | --- |
| 1:04 to 2:05 | **58.7 FPS** | cool |
| 2:05 to 3:10, with two visits to the in-game menu | 46.3 FPS | cool |
| 3:10 to 4:10 | **59.9 FPS** | cool |
| 4:10 to 5:11 | **58.7 FPS** | warm from 4:30 |
| 5:11 to 5:36 | **59.0 FPS** | warm |

The first minute, the start and the loading screens, is left out. The picture was at full resolution until 4:40. Then the phone was warm, and NX 18 lowered it to 85% to hold 60 FPS. A longer session, or a hot phone, was not measured with this version. NX 18 holds a game at 30 FPS while the phone is hot.

It used at most 3.2 GB of memory.

## The cheats

157 cheats in 13 groups: Player · Movement · Combat and Champions · Runes, Horse and Master Cycle · Items · Hearts, Rupees and Carrying Slots · Highlighted Item · Items (by value) · Equipped Gear: Bonuses · Change the Current Bow or Shield · Change the Current Weapon: Weapons, Items x999, and Animals, People, Objects. **[The full list](docs/CHEATS.md)** names each one and says how they were checked.

On an iPhone, the game's code is signed and can't be changed while it runs, and many cheats change code. So each of the 32 cheats that do is built into the game's code as a small switch **before** the app is signed: off, the game runs its own instruction; on, the cheat's. The in-game menu only flips the switch, which iOS allows. The other cheats change only the game's data, as they do on a console.

Cheats that change your save's values (hearts, rupees, items) wait until a save is loaded. Started too early, one of them crashed Breath of the Wild while it was starting; now each checks first that the player is there.

> [!NOTE]
> This port was made for **1.6.0** before, at 30 FPS and with 196 cheats. That version is [still here](https://github.com/ibuhs/BreathOfTheWildiOS/tree/f0d9684). Its saves load in 1.9.0; going back was not tried, so keep a copy of yours first.

## Getting started

**You need**

- an Apple silicon Mac on macOS 27.2 or later, with Xcode 27.2 or 27.3, [Homebrew](https://brew.sh) and Python 3.12 or later
- an iPhone 18 or later or an iPhone Duo, on iOS 27.2 or later (played on the Duo)
- your own dump of the game, its **1.9.0** update, and your console's `prod.keys`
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
    A["Your game + 1.9.0 update"] --> B["Rewriter<br/>replaces what iOS refuses,<br/>adds the cheat switches"]
    A --> C["Shader translator<br/>19,592 shaders to Metal"]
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
| [patches/](patches) | Three patches for NX 18, applied in order |
| [tools/](tools) | `setup.sh`, `build.sh`, `sign.sh` and `test.sh` |
| [mods/](mods) | The cheat list the app is built with |
| [docs/BUILDING.md](docs/BUILDING.md) | From a new Mac to the game on your phone |
| [docs/CHEATS.md](docs/CHEATS.md) | Every cheat, and how they were checked |
| [docs/FIXES.md](docs/FIXES.md) | Every change, its cause and its test |
| `nx18/`, `local/` | The engine and your private builds. Ignored by git |

## Community

Questions, builds and other ports: **[join the Discord](https://discord.gg/Y5zKSrMETU)**. A cheat that does nothing, or something that breaks? Open an issue with your device, where you were in the game, the cheats you had on, and the log from the in-game menu › **Share log**.

## Credits

- **[NX 18](https://github.com/kencalx/NX18)** by kencalx and contributors: the engine this port runs on, with its profile for Breath of the Wild 1.9.0, which makes 60 FPS possible.
- **[NXNative](https://github.com/seedds/nxnative)** by seedds and contributors: the project NX 18 is built on.
- The people who found and shared the cheat codes in the [lists named in CHEATS.md](docs/CHEATS.md#sources).

## License

The patches change NX 18, which is under the MIT License. They are offered under the same terms, and its [notice](third-party/NX18-LICENSE) is included.

The Legend of Zelda: Breath of the Wild belongs to Nintendo. This is an unofficial fan project. It is not affiliated with or endorsed by Nintendo or Apple.
