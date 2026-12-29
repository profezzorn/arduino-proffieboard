# Bundled DFU tools

The Windows x64 `proffie-dfu.exe` uses
[dfu-util f9a537c](https://sourceforge.net/p/dfu-util/dfu-util/ci/f9a537c93935d9d536b5ea29b54a226160b2b111/tree/)
and [libusb 1.0.29](https://github.com/libusb/libusb/tree/15a7ebb4d426c5ce196684347d2b7cafad862626).
Linux (x86, x86-64, ARMv7, and ARM64) and macOS (Intel and Apple Silicon) use
[Arduino's 0.11-arduino6 builds](https://github.com/arduino/dfu-util/releases/tag/v0.11-arduino6)
from the same dfu-util revision and
[libusb 1.0.30](https://github.com/libusb/libusb/tree/87a55632db62c9bdc58cd31d3ccfa673f1bb017f).
See the [dfu-util license](windows/proffie-dfu-COPYING.txt) and
[libusb license](windows/proffie-dfu-libusb-COPYING.txt).

The launchers look for `fast` in the DfuSe options printed by `--help`.
The version number alone cannot distinguish builds that support it.
All fallback decisions happen before the device scan. A failed transfer
is never retried automatically.
