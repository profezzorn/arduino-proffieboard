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

## Windows uploads

The Windows uploader displays one growing bar for each erase or download phase
in the Arduino console. On Proffieboard V3, **Tools → Uploader (Windows)**
offers three choices.

- **Proffie Fast** is the default on V3. It uses newer dfu-util with fast polling.
- **Proffie Default** uses the same executable with standard DFU polling.
- **Original dfu-util 0.9** selects the previous executable.

The two Proffie modes fall back to the original uploader when the x64
executable is unavailable. The menu applies to Windows. Other operating
systems continue to use their existing uploaders.

The Windows x64 `proffie-dfu.exe` uses
[dfu-util f9a537c](https://sourceforge.net/p/dfu-util/dfu-util/ci/f9a537c93935d9d536b5ea29b54a226160b2b111/tree/)
and [libusb 1.0.29](https://github.com/libusb/libusb/tree/15a7ebb4d426c5ce196684347d2b7cafad862626).
See the [dfu-util license](tools/windows/proffie-dfu-COPYING.txt) and
[libusb license](tools/windows/proffie-dfu-libusb-COPYING.txt).

## Credits

This core is based on the [Arduino STM32L4 Core](https://github.com/GrumpyOldPizza/arduino-STM32L4). For now, the boards from the original core are still supported by this core.
