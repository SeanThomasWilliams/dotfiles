#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
# Treat unset variables as an error when substituting.
# Exit immediately if a command in a pipeline exits with a non-zero status.
set -euo pipefail

INSTALL_DIR="$HOME/bin"
ASDF_VERSION="v0.20.2"
DOWNLOAD_DIR="$HOME/software/asdf"
TARBALL_NAME="asdf-$ASDF_VERSION-linux-amd64.tar.gz"
ASDF_URL="https://github.com/asdf-vm/asdf/releases/download/$ASDF_VERSION/$TARBALL_NAME"

echo "Installing asdf v${ASDF_VERSION}..."

# Create necessary directories
mkdir -p "$DOWNLOAD_DIR" "$INSTALL_DIR"

# Download the tarball
echo "Downloading from ${ASDF_URL}..."
curl -fSsL "$ASDF_URL" -o "$DOWNLOAD_DIR/$TARBALL_NAME" || { echo "Error: Download failed."; exit 1; }

# Extract the tarball
echo "Extracting ${TARBALL_NAME}..."
cd "$DOWNLOAD_DIR" || exit 1 # Change directory for extraction
tar -xvf "$TARBALL_NAME" || { echo "Error: Extraction failed."; exit 1; }

# Copy the binary to the install directory
echo "Copying asdf binary to ${INSTALL_DIR}..."
cp "$DOWNLOAD_DIR/asdf" "$INSTALL_DIR/" || { echo "Error: Copying binary failed."; exit 1; }

# Make the binary executable
chmod +x "$INSTALL_DIR/asdf"

# Clean up downloaded files
echo "Cleaning up..."
rm "$TARBALL_NAME"
rm -rf "$DOWNLOAD_DIR"

echo "asdf ${ASDF_VERSION} installed successfully to ${INSTALL_DIR}."

hash -r

# Verify installation
if command -v asdf &> /dev/null; then
  echo "Verification: asdf is in your PATH."
else
  echo "Verification: asdf is NOT in your PATH. Make sure ${INSTALL_DIR} is in your \$PATH."
fi
