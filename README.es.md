<p align="center">
  <a href="README.md"><img alt="English" src="https://img.shields.io/badge/English-555555?style=for-the-badge"></a>
  <a href="README.es.md"><img alt="Español" src="https://img.shields.io/badge/Espa%C3%B1ol-2e7d32?style=for-the-badge"></a>
</p>

<p align="center">
  <img src="fastlane/metadata/android/es-MX/images/featureGraphic.png" alt="Poker Dice Dash" width="100%">
</p>

<p align="center">
  <b>Casino de bolsillo:</b> póker con dados, Texas Hold'em y Blackjack.<br>
  Juega contra bots o con tus amigos en la misma red Wi-Fi. Sin cuentas, sin anuncios y sin servidores: solo se conecta a internet para avisarte de versiones nuevas (se apaga en Ajustes).
</p>

<p align="center">
  <a href="https://github.com/abdiCobos/pokerDiceDash/releases/latest"><img alt="Descargar" src="https://img.shields.io/github/v/release/abdiCobos/pokerDiceDash?label=descargar&color=2e7d32"></a>
  <img alt="Android, Windows y Linux" src="https://img.shields.io/badge/plataformas-Android%20%7C%20Windows%20%7C%20Linux-d4af37">
  <a href="LICENSE"><img alt="Licencia GPL-3.0" src="https://img.shields.io/badge/licencia-GPL--3.0-blue"></a>
</p>

> En español e inglés: sigue el idioma de tu teléfono o lo eliges en Ajustes.

## Capturas

<table>
  <tr>
    <td width="50%"><img src="fastlane/metadata/android/es-MX/images/phoneScreenshots/2_dicedash.png" alt="Dice Dash"><p align="center">Dice Dash: póker con dados</p></td>
    <td width="50%"><img src="fastlane/metadata/android/es-MX/images/phoneScreenshots/3_texas.png" alt="Texas Hold'em"><p align="center">Texas Hold'em</p></td>
  </tr>
  <tr>
    <td width="50%"><img src="fastlane/metadata/android/es-MX/images/phoneScreenshots/4_blackjack.png" alt="Blackjack"><p align="center">Blackjack</p></td>
    <td width="50%"><img src="fastlane/metadata/android/es-MX/images/phoneScreenshots/5_blackjack_result.png" alt="Resultados de Blackjack"><p align="center">Resultados de la ronda</p></td>
  </tr>
</table>

<p align="center">
  <img src="fastlane/metadata/android/es-MX/images/phoneScreenshots/1_menu.png" alt="Menú" width="24%">
  &nbsp;
  <img src="fastlane/metadata/android/es-MX/images/phoneScreenshots/6_lan.png" alt="Jugar en red" width="24%">
</p>

### Elige el ambiente

El juego empieza en el **Casino de lujo**, con candelabros, neón y tragamonedas. En **Ajustes → Ambiente** puedes cambiarlo por la mesa verde **Clásica** de la primera versión, una **Cantina mexicana** con papel picado, tequila y talavera, o un **Garito clandestino** de mala muerte, con mafia y dinero sucio. El menú y todas las mesas cambian con él.

<table>
  <tr>
    <td width="30%"><img src="docs/screenshots/ajustes_casino_es.png" alt="Ajustes: elegir el ambiente"><p align="center">Ajustes: elige el ambiente</p></td>
    <td width="70%"><img src="docs/screenshots/texas_garito.png" alt="Mesa de Texas Hold'em en el Garito clandestino"><p align="center">Texas Hold'em en el Garito clandestino</p></td>
  </tr>
</table>

## Descargar

| Plataforma | Archivo |
|---|---|
| **Quiver Launcher** | Instálalo y mantenlo al día desde [Quiver Launcher](https://quiverlauncher.com/apps/poker-dice-dash) |
| **Android** | `PokerDiceDash-<versión>.apk` en [Releases](https://github.com/abdiCobos/pokerDiceDash/releases/latest) (pronto también en F-Droid) |
| **Windows 10/11** | Instalador `PokerDiceDash-<versión>-setup.exe` o versión portátil `PokerDiceDash-<versión>-windows-x64.zip` en [Releases](https://github.com/abdiCobos/pokerDiceDash/releases/latest) |
| **Linux de 64 bits** (Debian 12, Ubuntu 22.04 o posterior) | `PokerDiceDash-<versión>-linux-x64.tar.gz` en [Releases](https://github.com/abdiCobos/pokerDiceDash/releases/latest): descomprímelo y ejecuta `poker_dice_dash` |

> **Windows:** el juego no tiene una firma digital de pago, así que SmartScreen puede mostrar «Windows protegió tu PC». Pulsa **Más información → Ejecutar de todas formas**. La primera vez que crees una sala, permite el acceso en **redes privadas**.

## Modos de juego

### 🎲 Dice Dash: póker con dados
Antes de cada jugada tiras dos dados, y algunas combinaciones cambian la mano:

| Dados | Evento |
|---|---|
| 1 + 1 | **Intercambio**: las cartas de todos se mezclan y se reparten otra vez |
| 6 + 6 | **All-in**: quien tira apuesta todas sus fichas |
| 3 + 3 | **Espía**: ves una carta de un rival |
| 6 + 1 | **Carta extra**: recibes una tercera carta y te quedas con las dos mejores |
| Suma 7 | **Dados de la suerte**: el bote crece un 30 % (una vez por mano) |

### 🎰 Eventos sorpresa: dependen del ambiente
En Dice Dash, cada 10 a 15 minutos pasa algo entre una mano y otra, y **lo que pasa depende del ambiente que elijas** en **Ajustes → Ambiente**:

| Ambiente | Evento |
|---|---|
| **Cantina mexicana** | **Pelea de gallos**: apuesta 50, 100 o 200 al favorito (paga x1.5) o al de abajo (paga x3), o pasa |
| **Garito clandestino** | **La redada**: soborna al comandante, esconde fichas, huye, delata a los capos o ríndete. Dale propina al vigía para saber si es de verdad, llama al abogado y cuidado con la cárcel |
| **Casino de lujo** | **La ruleta** con su crupier: rojo o negro, par o impar (pagan x2) o un número (paga x36) |
| **Clásico** | Sin eventos: solo póker con dados |

Texas Hold'em y Blackjack no tienen eventos. En una partida en red, manda el ambiente del anfitrión.

### ♠️ Texas Hold'em
El póker clásico con ciegas, botes paralelos y todo el reglamento.

### 🃏 Blackjack
Pide, plántate, dobla o divide. Blackjack paga 3 a 2, el crupier se planta en 17, regla 5-Card Charlie y seguro cuando el crupier muestra un As.

### 🤖 Bots con personalidad
Tres niveles (fácil, normal y difícil). Calculan sus probabilidades, farolean y cada uno juega distinto.

## Multijugador en red local

- Crea una sala y únete desde otros móviles o PC con Windows y Linux en la **misma red Wi-Fi**; también puedes entrar por IP.
- Póker y Blackjack en red, con contraseña opcional.
- Reconexión automática: si alguien pierde la señal recupera su asiento, y mientras tanto la mesa sigue.
- El anfitrión manda: cada jugador solo recibe sus propias cartas hasta el final de la mano.
- Sin servidores externos: todo ocurre dentro de tu red.

## Compilar desde el código

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) 3.38 o superior.

```bash
git clone https://github.com/abdiCobos/pokerDiceDash.git
cd pokerDiceDash
flutter pub get
flutter run
```

- **APK:** `flutter build apk --release`
- **Windows (ZIP e instalador):** `powershell -ExecutionPolicy Bypass -File windows/packaging/build_release.ps1` (el instalador requiere [Inno Setup 6](https://jrsoftware.org/isinfo.php))
- **Linux (tar.gz):** `bash linux/packaging/build_release.sh` en Linux o WSL
- **Pruebas:** `flutter test`

## Para desarrolladores: el motor por separado

Las reglas de Texas Hold'em y Blackjack del juego también están disponibles como paquete independiente de Dart, **[card_table_engine](https://pub.dev/packages/card_table_engine)**, para que cualquiera pueda usarlas en sus propios juegos sin empezar de cero: evaluador de manos, botes paralelos, mesa completa de Texas Hold'em, mesa de Blackjack y bots. Es Dart puro (funciona en Flutter, servidores y consola) y tiene licencia **MIT**.

```sh
dart pub add card_table_engine
```

Código y documentación: [github.com/abdiCobos/card_table_engine](https://github.com/abdiCobos/card_table_engine)

## Reportar un error

Abre un [issue](https://github.com/abdiCobos/pokerDiceDash/issues). En PC (Windows o Linux), entra en **Ajustes → Copiar registro** y pégalo en el issue: nos dice qué falló. El registro se queda en tu equipo; no se envía nada.

## Licencia

Software libre bajo **GPL-3.0-or-later**. Ver [LICENSE](LICENSE).
La fuente del título, Alfa Slab One, se distribuye bajo la licencia SIL Open Font License (`assets/fonts/AlfaSlabOne-OFL.txt`).
