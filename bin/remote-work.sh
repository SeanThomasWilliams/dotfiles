#!/usr/bin/env bash

set -e

# An explicit per-launch host takes precedence over the local alias default.
spice_host_override=${SPICE_VM_HOST-}
if [[ -f "$HOME/.local.alias" ]]; then
  source "$HOME/.local.alias"
fi
SPICE_VM_HOST="${spice_host_override:-${SPICE_VM_HOST:-localhost}}"

# Permit known smart-card readers only. The last rule denies other devices.
USB_FILTER='-1,0x04e6,0x5116,-1,1|-1,0x04e6,0x5814,-1,1|-1,0x04e6,0x581d,-1,1|-1,-1,-1,-1,0'

if ! command -v remote-viewer >/dev/null; then
  printf '%s\n' 'remote-viewer not found; install virt-viewer before launching.' >&2
  exit 127
fi

# Separate launches must not restore PC/SC while another viewer owns the reader.
lock_dir=${XDG_RUNTIME_DIR:-$HOME/.cache}
mkdir -p -- "$lock_dir"
exec 9>"$lock_dir/remote-viewer-pcscd.lock"
if ! flock -n 9; then
  printf '%s\n' 'Another remote-work launcher already owns the local PC/SC handoff.' >&2
  exit 1
fi

restore_pcsc=()
for unit in pcscd.socket pcscd.service; do
  if systemctl is-active --quiet "$unit"; then
    restore_pcsc+=("$unit")
  fi
done

restore_local_pcsc() {
  local status=$?
  trap - EXIT
  if ! sudo -n systemctl start "${restore_pcsc[@]}"; then
    printf '%s\n' 'Could not restore local PC/SC; start the previously active units manually.' >&2
    ((status != 0)) || status=1
  fi
  exit "$status"
}

if ((${#restore_pcsc[@]})); then
  trap restore_local_pcsc EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  trap 'exit 129' HUP
  if ! sudo -n systemctl stop pcscd.socket pcscd.service; then
    printf '%s\n' 'Could not release the local CAC reader: stopping pcscd requires sudo.' >&2
    exit 1
  fi
fi

remote-viewer \
  --spice-usbredir-auto-redirect-filter="$USB_FILTER" \
  --spice-usbredir-redirect-on-connect="$USB_FILTER" \
  --spice-disable-effects=animation \
  "spice://${SPICE_VM_HOST}:5900" "$@"
