<p align="center">
  <a href="README.md"><img alt="English" src="https://img.shields.io/badge/English-2e7d32?style=for-the-badge"></a>
  <a href="README.es.md"><img alt="Español" src="https://img.shields.io/badge/Espa%C3%B1ol-555555?style=for-the-badge"></a>
</p>

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/featureGraphic.png" alt="Poker Dice Dash" width="100%">
</p>

<p align="center">
  <b>A pocket casino:</b> poker with dice, Texas Hold'em and Blackjack.<br>
  Play against bots or with your friends on the same Wi-Fi network. No accounts, no ads, no servers: it only goes online to tell you about new versions (switch it off in Settings).
</p>

<p align="center">
  <a href="https://github.com/abdiCobos/pokerDiceDash/releases/latest"><img alt="Download" src="https://img.shields.io/github/v/release/abdiCobos/pokerDiceDash?label=download&color=2e7d32"></a>
  <img alt="Android, Windows and Linux" src="https://img.shields.io/badge/platforms-Android%20%7C%20Windows%20%7C%20Linux-d4af37">
  <a href="LICENSE"><img alt="GPL-3.0 license" src="https://img.shields.io/badge/license-GPL--3.0-blue"></a>
</p>

> In English and Spanish: it follows your device language, or pick one in Settings.

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2_dicedash.png" alt="Dice Dash"><p align="center">Dice Dash: poker with dice</p></td>
    <td width="50%"><img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3_texas.png" alt="Texas Hold'em"><p align="center">Texas Hold'em</p></td>
  </tr>
  <tr>
    <td width="50%"><img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4_blackjack.png" alt="Blackjack"><p align="center">Blackjack</p></td>
    <td width="50%"><img src="fastlane/metadata/android/en-US/images/phoneScreenshots/5_blackjack_result.png" alt="Blackjack results"><p align="center">Round results</p></td>
  </tr>
</table>

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1_menu.png" alt="Menu" width="24%">
  &nbsp;
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/6_lan.png" alt="LAN play" width="24%">
</p>

### Pick the scene

The game starts in the **luxury casino**, with chandeliers, neon and slot machines. In **Settings → Scene** you can switch to the **Classic** plain green table of the first version, a **Mexican cantina** with papel picado, tequila and talavera tiles, or a seedy **underground den** run by the mob. The menu and every table change with it.

<table>
  <tr>
    <td width="30%"><img src="docs/screenshots/ajustes_casino_en.png" alt="Settings: pick the scene"><p align="center">Settings: pick the scene</p></td>
    <td width="70%"><img src="docs/screenshots/texas_garito.png" alt="Texas Hold'em table in the underground den"><p align="center">Texas Hold'em in the underground den</p></td>
  </tr>
</table>

## Download

| Platform | File |
|---|---|
| **Quiver Launcher** | Install and update it from [Quiver Launcher](https://quiverlauncher.com/apps/poker-dice-dash) |
| **Android** | `PokerDiceDash-<version>.apk` from [Releases](https://github.com/abdiCobos/pokerDiceDash/releases/latest) (F-Droid coming soon) |
| **Windows 10/11** | Installer `PokerDiceDash-<version>-setup.exe` or portable `PokerDiceDash-<version>-windows-x64.zip` from [Releases](https://github.com/abdiCobos/pokerDiceDash/releases/latest) |
| **Linux 64-bit** (Debian 12, Ubuntu 22.04 or newer) | `PokerDiceDash-<version>-linux-x64.tar.gz` from [Releases](https://github.com/abdiCobos/pokerDiceDash/releases/latest): extract it and run `poker_dice_dash` |

> **Windows:** the game has no paid code-signing certificate, so SmartScreen may show "Windows protected your PC". Click **More info → Run anyway**. The first time you host a room, allow access on **private networks**.

## Game modes

### 🎲 Dice Dash: poker with dice
Before each move you roll two dice, and some combinations change the hand:

| Dice | Event |
|---|---|
| 1 + 1 | **Swap**: everyone's cards are shuffled and dealt again |
| 6 + 6 | **All-in**: the roller bets all their chips |
| 3 + 3 | **Spy**: you see one of an opponent's cards |
| 6 + 1 | **Extra card**: you get a third card and keep the best two |
| Sum 7 | **Lucky dice**: the pot grows by 30 % (once per hand) |

### 🎰 Random events: they depend on the scene
In Dice Dash, every 10 to 15 minutes something happens between two hands, and **what happens depends on the scene you picked** in **Settings → Scene**:

| Scene | Event |
|---|---|
| **Mexican cantina** | **Cockfight**: bet 50, 100 or 200 on the favourite (pays x1.5) or the underdog (pays x3), or pass |
| **Underground den** | **Police raid**: bribe the comandante, hide your chips, run, snitch on the bosses or give up. Tip the lookout to find out if it is real, call the lawyer, and watch out for jail |
| **Luxury casino** | **Roulette** with a croupier: red or black, even or odd (pay x2) or a single number (pays x36) |
| **Classic** | No events: just poker with dice |

Texas Hold'em and Blackjack have no events. In a network game, the host's scene decides.

### ♠️ Texas Hold'em
Classic poker with blinds, side pots and the full rulebook.

### 🃏 Blackjack
Hit, stand, double down or split. Blackjack pays 3 to 2, the dealer stands on 17, 5-Card Charlie rule, and insurance when the dealer shows an Ace.

### 🤖 Bots with personality
Three levels (easy, normal and hard). They work out their odds, bluff, and each one plays differently.

## Local network multiplayer

- Host a room and join from other phones or Windows and Linux PCs on the **same Wi-Fi network**; you can also join by IP.
- Poker and Blackjack over the network, with an optional password.
- Automatic reconnection: if someone loses signal they get their seat back, and the table keeps going meanwhile.
- The host is in charge: each player only receives their own cards until the hand ends.
- No external servers: everything stays inside your network.

## Building from source

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.38 or newer.

```bash
git clone https://github.com/abdiCobos/pokerDiceDash.git
cd pokerDiceDash
flutter pub get
flutter run
```

- **APK:** `flutter build apk --release`
- **Windows (ZIP and installer):** `powershell -ExecutionPolicy Bypass -File windows/packaging/build_release.ps1` (the installer needs [Inno Setup 6](https://jrsoftware.org/isinfo.php))
- **Linux (tar.gz):** `bash linux/packaging/build_release.sh` on Linux or WSL
- **Tests:** `flutter test`

## For developers: the engine on its own

The game's Texas Hold'em and Blackjack rules are also available as a standalone Dart package, **[card_table_engine](https://pub.dev/packages/card_table_engine)**, so anyone can use them in their own games instead of starting from scratch: hand evaluator, side pots, a full Texas Hold'em table, a Blackjack table and bots. It is pure Dart (works in Flutter, on servers and in the console) and **MIT** licensed.

```sh
dart pub add card_table_engine
```

Code and docs: [github.com/abdiCobos/card_table_engine](https://github.com/abdiCobos/card_table_engine)

## Reporting a bug

Open an [issue](https://github.com/abdiCobos/pokerDiceDash/issues). On a PC (Windows or Linux), go to **Settings → Copy log** and paste it into the issue: it tells us what went wrong. The log stays on your computer; nothing is sent anywhere.

## License

Free software under **GPL-3.0-or-later**. See [LICENSE](LICENSE).
The title font, Alfa Slab One, is distributed under the SIL Open Font License (`assets/fonts/AlfaSlabOne-OFL.txt`).
