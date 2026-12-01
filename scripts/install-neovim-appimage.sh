#!/bin/bash

set -x

set -eu
set -o pipefail

APPIMAGE="nvim-linux-x86_64.appimage"
APPIMAGE_DIR="$HOME/software/neovim-appimage"

rm -rf "$APPIMAGE_DIR"
mkdir -p "$APPIMAGE_DIR"
cd "$APPIMAGE_DIR"

curl -fSsL -O "https://github.com/neovim/neovim/releases/download/stable/$APPIMAGE"
chmod u+x "$APPIMAGE"
"./$APPIMAGE" --appimage-extract
chmod -R go+rX ~/software/neovim-appimage/squashfs-root/

rm -f "$HOME/bin/nvim"
sudo mkdir -p /usr/local/share/nvim
sudo rm -rvf /usr/local/share/nvim
sudo cp -a "$APPIMAGE_DIR"/squashfs-root/usr/* /usr/
sudo ln -s /usr/share/nvim /usr/local/share/nvim
sudo chmod -Rc go+rX /usr/share/nvim /usr/local/share/nvim /usr/bin/nvim /usr/lib/nvim
