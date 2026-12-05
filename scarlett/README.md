# scarlett: catch the Scarlett Solo coming back silent

The Focusrite Scarlett Solo Gen 3 (serial `Y7JWE2Q9B8387E`) sits on a Realtek
RTS5411 hub that drops and reconnects as a whole (KVM / monitor input switch). Once
(2026-12-05 07:19) it re-enumerated cleanly but sent exact digital zeros until it
was power-cycled. This catches that and tries a software reset.

| file | what |
| --- | --- |
| `bin/scarlett-check` | records ~1.25 s from the Mic1 source, ignores the first 0.25 s; exit 0 live, 1 all zeros, 2 can't tell (missing / muted / no data) |
| `bin/scarlett-reset` | rebind snd-usb-audio on the Scarlett (usbfs DISCONNECT/CONNECT), then USB reset of the Scarlett alone (USBDEVFS_RESET); re-checks after each, stops when live. `--if-silent`, `--only rebind\|reset` |
| `bin/scarlett-guard` | what the unit runs: wait for PipeWire, check, reset once if silent, re-check, `notify-send` |
| `systemd/scarlett-guard.service` | user oneshot unit |
| `udev/70-scarlett-guard.rules` | for this serial only: `uaccess` on its `/dev/bus/usb` node, and starts the user unit on add |

## Install

```sh
./install.sh               # user part: ~/.local/bin, ~/.config/systemd/user
sudo ./install-udev.sh     # root part: the udev rule, applied to the Scarlett now
```

## Use

```sh
scarlett-check                         # is it live?
scarlett-reset --if-silent             # reset only if it is silent
journalctl --user -u scarlett-guard    # what the trigger did
```

## Notes

- Only the Scarlett's own device node is opened. Never the hub, YubiKey, webcam or NIC.
- No per-port power cycling: the hub's `wHubCharacteristics` can't be read without
  root, and if its port power is ganged, switching it would cut the YubiKey too.
  To find out: `sudo dnf install uhubctl && sudo uhubctl -l 5-2.3` (read-only listing).
- A guard stamp in `$XDG_RUNTIME_DIR` limits it to one reset per 2 minutes.
- Test the silent path without touching the device: load a null source
  (`pactl load-module module-null-sink sink_name=scarlett_fake media.class=Audio/Source/Virtual`)
  and run with `SCARLETT_SOURCE=scarlett_fake`. Notifications are then prefixed `[test …]`.
