# Arduino Plugin for [Proffieboard](https://fredrik.hubbe.net/lightsaber/v6/)

## Installing

See the [ProffieOS Documentation](https://pod.hubbe.net/proffieboard-setup.html)

## Alternative installation method for developers

 1. ```cd <SKETCHBOOK>```, where ```<SKETCHBOOK>``` is your Arduino Sketch folder:
  * OS X: ```~/Documents/Arduino```
  * Linux: ```~/Arduino```
  * Windows: ```~/Documents/Arduino```
 2. Create a folder named ```hardware```, if it does not exist, and change directories to it
 3. Clone this repo: ```git clone https://github.com/profezzorn/arduino-proffieboard.git profezzorn/stm32l4```
 4. Restart the Arduino IDE
 5. Make sure you install any drivers you need from the instructions at the top.

## Uploading to Proffieboard V3

**Tools → Uploader** offers three choices on Windows, Linux, and macOS.

- **Proffie Fast** is the default on V3. It uses newer dfu-util with fast polling.
- **Proffie Default** uses the same executable with standard DFU polling.
- **Original dfu-util 0.9** selects the previous executable.

The two Proffie modes fall back to the original uploader if a newer executable
is unavailable for the host. V1 and V2 use the original uploader. On Windows,
the launcher displays a growing bar for each erase or download phase. Linux
and macOS display the progress from dfu-util.

### Bundled DFU tools

The Windows x64 `proffie-dfu.exe` uses
[dfu-util f9a537c](https://sourceforge.net/p/dfu-util/dfu-util/ci/f9a537c93935d9d536b5ea29b54a226160b2b111/tree/)
and [libusb 1.0.29](https://github.com/libusb/libusb/tree/15a7ebb4d426c5ce196684347d2b7cafad862626).
Linux (x86, x86-64, ARMv7, and ARM64) and macOS (Intel and Apple Silicon) use
[Arduino's 0.11-arduino6 builds](https://github.com/arduino/dfu-util/releases/tag/v0.11-arduino6)
from the same dfu-util revision and
[libusb 1.0.30](https://github.com/libusb/libusb/tree/87a55632db62c9bdc58cd31d3ccfa673f1bb017f).
See the [dfu-util license](tools/windows/proffie-dfu-COPYING.txt) and
[libusb license](tools/windows/proffie-dfu-libusb-COPYING.txt).

## Credits

This core is based on the [Arduino STM32L4 Core](https://github.com/GrumpyOldPizza/arduino-STM32L4). For now, the boards from the original core are still supported by this core.
