# Building BreathOfTheWildiOS

From your own game files to an app on your iPhone. The iPhone build took 22 minutes on an M5 Max once the game was unpacked and its shaders read: 11½ for the shaders, 7 for the pipeline archive. A Mac with fewer cores takes longer, and a first build also unpacks the game.

## What you need

| | |
| --- | --- |
| **Mac** | Apple silicon, macOS 27.2 or later, about 45 GB free besides the game files |
| **Xcode** | 27.2 or 27.3, with its iOS platform (Xcode › Settings › Components) |
| **Tools** | [Homebrew](https://brew.sh), Python 3.12 or later |
| **iPhone** | iPhone 18 or later or iPhone Duo, iOS 27.2 or later, about 17 GB free, Developer Mode on |
| **Game** | The Legend of Zelda: Breath of the Wild for Switch, title ID `01007EF00011E000`, from your own console |
| **Update** | Version **1.9.0** (`v1114112`). The cheats are for this version: its program's build ID starts with `CD57B23FA4BBAD65` |
| **Keys** | `prod.keys` from your own console |

`.xci`, `.nsp` and `.nsz` files all work. Put the game, its update and any DLC you own in one folder with nothing else in it.

## 1. Get the tools

```sh
sudo xcode-select -s /Applications/Xcode.app
xcodebuild -downloadComponent MetalToolchain
brew install xcodegen zstd

git clone https://github.com/ibuhs/BreathOfTheWildiOS.git
cd BreathOfTheWildiOS
tools/setup.sh
```

`setup.sh` downloads NX 18 into `nx18/` at commit `ef81b67a` (branch `x3-preview`), applies the three patches, and makes a Python environment inside that folder. If your `python3` is older than 3.12, name a newer one: `PYTHON=/opt/homebrew/bin/python3 tools/setup.sh`.

`tools/test.sh` runs the engine tests for this port's changes in under a minute. It needs no game files.

## 2. Build

```sh
tools/build.sh ~/Games/BreathoftheWild ~/Games/prod.keys
```

The result is `local/BreathOfTheWild.ipa`, 14.8 GB and not signed. The [cheats](CHEATS.md) are in it, all off. Put `NO_CHEATS=1` in front of the command to leave their list out; the switches stay in the code, off.

## 3. Sign and install

The app needs two entitlements, because the game uses more memory and address space than iOS gives an app by default:

- **Increased Memory Limit**
- **Extended Virtual Addressing**

With a paid Apple Developer account, make an App ID with both, then a development profile for it and your phone:

```sh
IDENTITY="Apple Development: Your Name" \
PROFILE=~/Downloads/botw.mobileprovision \
BUNDLE_ID=com.example.botw \
DEVICE=<id from: xcrun devicectl list devices> \
tools/sign.sh
```

Leave `DEVICE` out to sign without installing. Use a cable if you can: it is faster than Wi-Fi, and keep the phone unlocked while it installs. Delete `local/signed` afterwards to get the space back. Installing again with the same bundle ID keeps your saves. A save made in 1.6.0 loads in 1.9.0; going back was not tried, so keep a copy first.

With AltStore, SideStore or another sideloading tool, use the IPA as it is and see NX 18's notes on the [Increased Memory Limit](https://github.com/kencalx/NX18#increased-memory-limit).

## 4. Play

Open the in-game menu › **Cheats** for the [cheats](CHEATS.md). Load your save before you turn on cheats that change hearts, rupees or items: they wait for it anyway.

## Testing on a Mac

```sh
tools/build.sh ~/Games/BreathoftheWild ~/Games/prod.keys mac
```

It prints the command that starts the game in a window. Don't run the Mac version while an iPhone build of the game is going.

## When something goes wrong

| What you see | What to do |
| --- | --- |
| `setup.sh` stops at a patch | Delete the `nx18` folder and run it again. The patches fit commit `ef81b67a` only |
| The build stops and names the Metal compiler | Select Xcode 27.2 or 27.3 with `xcode-select`, and install the Metal toolchain (step 1) |
| iOS closes the game at once | An entitlement is missing. Check the profile for both from step 3 |
| The cheats are missing from the menu | The update is not 1.9.0. The cheats belong to that version's program only |
| You changed `mods/` and nothing changed in the app | The build keeps a cheat file it already copied into `local/build/cheats`. Delete that file and build again |
| `No space left on device` while signing | Unpacking needs about 17 GB beside the IPA. Delete `local/signed` from an earlier try. macOS also keeps a full copy of each app it installs in `~/Library/Containers/com.apple.CoreDevice.CoreDeviceService/Data/Library/Caches/AppInstallationBinaryDeltas`, which can be deleted while nothing installs |

Still stuck? **[Ask on Discord](https://discord.gg/Y5zKSrMETU)**.
