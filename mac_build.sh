#!/bin/bash
# Cemu (gyro-pointer fork) build a Macen. Futtatás: Terminálban egy sorban, lásd a chatet.
set -e
echo "== 1/5 Xcode eszközök"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install || true
  echo ">> Telepítsd a felugró ablakban az Xcode eszközöket, utána futtasd újra ugyanezt a parancsot."
  exit 1
fi
echo "== 2/5 Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  [ -x /opt/homebrew/bin/brew ] || [ -x /usr/local/bin/brew ] || \
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; LIB=/opt/homebrew/lib; else eval "$(/usr/local/bin/brew shellenv)"; LIB=/usr/local/lib; fi
brew install automake boost cmake git libtool nasm ninja pkgconf
echo "== 3/5 MoltenVK"
if [ ! -f "$LIB/libMoltenVK.dylib" ]; then
  T=$(mktemp -d); cd "$T"
  curl -L -O https://github.com/KhronosGroup/MoltenVK/releases/download/v1.4.1/MoltenVK-macos-privateapi.tar
  tar xf MoltenVK-macos-privateapi.tar
  D=$(find . -path "*dynamic/dylib/macOS/libMoltenVK.dylib" | head -1); [ -n "$D" ] || D=$(find . -name libMoltenVK.dylib | head -1)
  sudo mkdir -p "$LIB" /usr/local/lib; sudo cp "$D" "$LIB/"; sudo cp "$D" /usr/local/lib/
fi
echo "== 4/5 Forráskód"
cd ~
if [ -d Cemu-gyro/.git ]; then cd Cemu-gyro && git pull && git submodule update --init --recursive
else git clone --recursive https://github.com/AsdElek1/Cemu Cemu-gyro && cd Cemu-gyro; fi
echo "== 5/5 Fordítás (ez a hosszú rész, akár 1 óra)"
caffeinate -i cmake -S . -B build -DCMAKE_BUILD_TYPE=release -G Ninja -DMACOS_BUNDLE=ON -DCMAKE_MAKE_PROGRAM="$(command -v ninja)"
caffeinate -i cmake --build build
echo ""
echo "KÉSZ: $(find ~/Cemu-gyro/bin -maxdepth 3 -name '*.app' | head -1)"
open ~/Cemu-gyro/bin
