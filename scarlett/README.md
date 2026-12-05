# scarlett: catch the Scarlett Solo coming back silent

The Focusrite Scarlett Solo Gen 3 (serial `Y7JWE2Q9B8387E`) sits on a hub behind a
KVM switch shared with a MacBook. Every switch to the Mac and back re-enumerates it,
and in between macOS drives it (sample rate, stream state). Once (2026-12-05 07:19)
it came back cleanly enumerated but sending exact digital zeros until it was
power-cycled. This catches that and tries a software reset.

| file | what |
| --- | --- |
| `bin/scarlett-check` | records ~1.25 s from the Mic1 source, ignores the first 0.25 s; exit 0 live, 1 all zeros, 2 can't tell (missing / muted / no data) |
| `bin/scarlett-reset` | escalates, re-checking after each step and stopping once live: **restream** (PipeWire profile off, raw ALSA capture at 44.1 kHz so the clock gets a new rate and a fresh stream, profile back on at 48 kHz), **rebind** (snd-usb-audio re-probe via usbfs), **reset** (USB reset of the Scarlett alone). `--if-silent`, `--only STEP` |
| `bin/scarlett-guard` | what the unit runs: wait for PipeWire, check, reset once if silent, re-check, `notify-send` |
| `systemd/scarlett-guard.service` | user oneshot, `WantedBy=` the Scarlett's ALSA device (by serial) |
| `udev/70-scarlett-guard.rules` | this serial only: `uaccess` on its `/dev/bus/usb` node, and a second trigger for the user unit |

Restream goes first because a re-enumeration (what the KVM switch back already is)
has left it silent before: the stream/clock state is the suspect, not the USB link.

## Install

```sh
./install.sh               # user part: ~/.local/bin, ~/.config/systemd/user, enable
sudo ./install-udev.sh     # root part: the udev rule (needed for rebind / reset)
```

Without the udev rule the trigger and restream still work; rebind and reset are skipped.

## Use

```sh
scarlett-check                         # is it live?
scarlett-reset --if-silent             # reset only if it is silent
journalctl --user -u scarlett-guard    # what the trigger did
```

## Notes

- Only the Scarlett is acted on (its ALSA card and its own USB node, found by serial).
  Never the hub, the YubiKey, the webcam or the NIC.
- No per-port power cycling: the hub's `wHubCharacteristics` can't be read without
  root, and if its port power is ganged, switching it would cut the YubiKey too.
  To find out: `sudo dnf install uhubctl && sudo uhubctl -l 5-2.3` (read-only listing).
- A stamp in `$XDG_RUNTIME_DIR` limits the guard to one reset per 2 minutes. A rebind or
  reset re-plugs the device and starts the guard again; it then just finds it live.
- Each step drops the mic for ~2 s; PipeWire keeps it as the default source.
- Test the silent path without a silent device: load a null source
  (`pactl load-module module-null-sink sink_name=scarlett_fake media.class=Audio/Source/Virtual`)
  and run with `SCARLETT_SOURCE=scarlett_fake`. Notifications are then prefixed `[test …]`.
