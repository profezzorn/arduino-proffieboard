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

## Uploading to Proffieboard

Choose your board in the Arduino IDE, then select **Tools → Uploader**.

- **Proffie Fast** uses fast polling. This is the default on V3.
- **Proffie Default** uses the newer dfu-util with standard polling.
- **Original dfu-util 0.9** is the default on V1 and V2.

Windows, Linux and macOS show one growing progress bar per erase or download
phase. If the selected uploader is unavailable, the launcher tries a compatible
tool with standard polling before starting the upload.

## Credits

This core is based on the [Arduino STM32L4 Core](https://github.com/GrumpyOldPizza/arduino-STM32L4). For now, the boards from the original core are still supported by this core.
