#!/usr/bin/env bash
# OPTIONAL. Not needed to use this core, and not how the binaries in this folder were made.
#
# The dfu-util, dfu-suffix and dfu-prefix in tools/macosx are Arduino's own macOS builds, unchanged
# (dfu-util 0.11-arduino6 from https://github.com/arduino/dfu-util, the ones the Arduino IDE installs for its STM32
# boards). Arduino publishes one build for Apple silicon and one for Intel; each file here is those two joined with
# `lipo -create`, nothing compiled.
#
# This script is for anyone who would rather compile the tools themselves. It builds dfu-util 0.9 (the version this
# folder held before) from its release archive, with libusb 1.0.29 linked in statically, for Apple silicon and Intel
# in one file each, so they need nothing outside macOS.
#
# Run on a Mac with the Xcode command-line tools:  bash tools/macosx/build-dfu-util.sh [output folder]
# The output folder defaults to ./dfu-util-self-built, so the files in tools/macosx are not replaced; copy the results
# there yourself if you want to use them. Both downloads are checked against the SHA-256 pinned below before anything
# is built from them.
set -euo pipefail

DFU_UTIL_VERSION=0.9
DFU_UTIL_URL="https://dfu-util.sourceforge.net/releases/dfu-util-$DFU_UTIL_VERSION.tar.gz"
DFU_UTIL_SHA256=36428c6a6cb3088cad5a3592933385253da5f29f2effa61518ee5991ea38f833
LIBUSB_VERSION=1.0.29
LIBUSB_URL="https://github.com/libusb/libusb/releases/download/v$LIBUSB_VERSION/libusb-$LIBUSB_VERSION.tar.bz2"
LIBUSB_SHA256=5977fc950f8d1395ccea9bd48c06b3f808fd3c2c961b44b0c2e6e29fc3a70a85
# macOS 11 is the first release on Apple silicon.
export MACOSX_DEPLOYMENT_TARGET=11.0

[ "$(uname -s)" = Darwin ] || { echo "build-dfu-util.sh builds for macOS and runs only on a Mac." >&2; exit 1; }

out="${1:-$PWD/dfu-util-self-built}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
jobs="$(sysctl -n hw.ncpu)"

fetch() { # url file sha256
  curl -fsSL --retry 3 -o "$work/$2" "$1"
  echo "$3  $work/$2" | shasum -a 256 -c - > /dev/null || { echo "$2 is not the file this script pins (SHA-256 $3)." >&2; exit 1; }
  echo "downloaded $2, SHA-256 checked"
}
fetch "$LIBUSB_URL" "libusb-$LIBUSB_VERSION.tar.bz2" "$LIBUSB_SHA256"
fetch "$DFU_UTIL_URL" "dfu-util-$DFU_UTIL_VERSION.tar.gz" "$DFU_UTIL_SHA256"

# One build per architecture, joined with lipo at the end: macOS's ar cannot put universal objects in a static library.
# Each is configured as a cross build (--host), so configure never has to run an Intel program on an Apple silicon Mac.
for arch in arm64 x86_64; do
  host="$([ "$arch" = arm64 ] && echo aarch64-apple-darwin || echo x86_64-apple-darwin)"
  dir="$work/$arch"
  mkdir -p "$dir"
  tar -xjf "$work/libusb-$LIBUSB_VERSION.tar.bz2" -C "$dir"
  tar -xzf "$work/dfu-util-$DFU_UTIL_VERSION.tar.gz" -C "$dir"

  echo "building libusb $LIBUSB_VERSION for $arch"
  (cd "$dir/libusb-$LIBUSB_VERSION" \
    && ./configure --host="$host" --prefix="$dir/usb" --disable-shared --enable-static CC="cc -arch $arch" > "$dir/libusb-configure.log" \
    && make -j"$jobs" install > "$dir/libusb-make.log") \
    || { tail -40 "$dir"/libusb-*.log >&2; exit 1; }

  # libusb named by path, with the system libraries it uses on macOS (its configure.ac), so the link is static and
  # pkg-config is not needed. memcmp works on macOS: said here, since a cross build cannot try it.
  echo "building dfu-util $DFU_UTIL_VERSION for $arch"
  (cd "$dir/dfu-util-$DFU_UTIL_VERSION" \
    && ./configure --host="$host" CC="cc -arch $arch" ac_cv_func_memcmp_working=yes \
      USB_CFLAGS="-I$dir/usb/include/libusb-1.0" \
      USB_LIBS="$dir/usb/lib/libusb-1.0.a -lobjc -Wl,-framework,IOKit -Wl,-framework,CoreFoundation -Wl,-framework,Security" \
      > "$dir/dfu-util-configure.log" \
    && make -j"$jobs" > "$dir/dfu-util-make.log") \
    || { tail -40 "$dir"/dfu-util-*.log >&2; exit 1; }
done

# Join the two builds of each program into one universal file, signed ad hoc (Apple silicon runs only signed code),
# and check it: both architectures, nothing linked from outside macOS, and it runs and is the pinned version.
for tool in dfu-util dfu-suffix dfu-prefix; do
  dest="$out/$tool"
  lipo -create -output "$dest" "$work/arm64/dfu-util-$DFU_UTIL_VERSION/src/$tool" "$work/x86_64/dfu-util-$DFU_UTIL_VERSION/src/$tool"
  codesign --force --sign - "$dest"
  archs="$(lipo -archs "$dest")"
  case " $archs " in *" arm64 "*) ;; *) echo "$tool has no Apple silicon part: $archs" >&2; exit 1 ;; esac
  case " $archs " in *" x86_64 "*) ;; *) echo "$tool has no Intel part: $archs" >&2; exit 1 ;; esac
  # The libraries are the indented lines; a universal file also gets a header line per architecture.
  if otool -L "$dest" | grep -E '^\s' | grep -v -E '^\s*(/usr/lib/|/System/Library/)'; then
    echo "$tool links a library that is not part of macOS (above)." >&2; exit 1
  fi
  "$dest" -V | head -1 | grep -q "$DFU_UTIL_VERSION" || { echo "$tool does not run, or is not $DFU_UTIL_VERSION." >&2; exit 1; }
  echo "built $dest ($archs)"
done
