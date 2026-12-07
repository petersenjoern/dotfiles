# Mouseless on Omarchy — compatibility status

Tracking whether [mouseless.click](https://mouseless.click) is usable on this
machine (Arch / Omarchy / Hyprland). Installed and licensed.

**Last reviewed: 2026-12-07** against Mouseless **v1.1.0** (released 2026-10-26,
still the newest release).

Companion to `mouseless-input-access.sh` in this directory, which handles the
uinput/udev side.

---

## Verdict

**Working on eDP-1 since 2026-12-07**: grid cells land and click. DP-4 (scale
1.667) is untested. It needs four workarounds, all in the dotfiles:

1. **Flatpak overrides** (`env/.local/share/flatpak/overrides/net.sonuscape.mouseless`):
   drop the `xdg-run/wayland-1` mount so it starts (#625), drop the restricted
   Wayland socket, and set `GDK_SCALE=1`. See question 1.
2. **`wayland-0` hard link** to the raw socket, made by
   `env/.local/scripts/mouseless-start`, which `hypr/hyprland.lua` runs at
   login. Without it the app has no layer-shell and can't move the cursor.
3. **`--overlay-renderer cairo`**, passed by the same script (question 2).
4. **No `keyboard_layout` block in the config.** The pre-1.0 Windows beta
   config mapped physical keys to the wrong characters (F → nothing, Space →
   `a`), so no grid cell ever matched. `mouseless/config.yaml` is now the
   migrated 1.1.0 config without it.

Label mode, v1.1.0's headline feature, is not available on Hyprland yet
("more Wayland environments ... very soon"), so this is grid-only.

## This machine

    Omarchy    4.0.0.alpha (quattro)
    Hyprland   0.56.2, Lua config
    Bar        quickshell, layer namespace `omarchy-bar`, anchored top, 26px
    GPU        no NVIDIA module loaded → webview is the default renderer
    Socket     WAYLAND_DISPLAY=wayland-1
    Flatpak    installed 2026-12-07, Mouseless 1.1.0 from the sonuscape remote

    eDP-1   2880x1920   scale 2.00    logical 1440x960    at 0,0
    DP-4    3840x2160   scale 1.667   logical 2304x1296   at 1440,0

DP-4 is now the Lenovo at 1.667 (`hypr/monitors.lua`), not the Dell at 1.5.
Bar, GPU and remapper facts were not re-checked in this review.

## What changed in v1.1.0 that matters here

- Cairo grid text is no longer pixelated on scaled displays (#639). Cairo is
  required here, and eDP-1 is at 200%. The bundled fonts still fall back to the
  system sans under cairo.
- Combined keyboard+pointer devices no longer get their pointer events
  swallowed (#627). The NuPhy Air75 V2 is one (it exposes a `Mouse` interface).
  Over USB it needs a new udev rule to keep its DPI, which
  `mouseless-input-access.sh` now writes. Hyprland per-device settings would
  need a second `device` block for the virtual device; none are set here.
- Mouseless no longer drops a keyboard intermittently and stops responding.
- `Initial overlay monitor: with_mouse` now works on Wayland (#604).
- `Clear keyboard state` now releases a stuck drag after sleep/wake. This
  is not the #615 stuck-modifier fix.
- Grid keymap commands are renamed `toggle/enter/exit grid mode` (were
  `... overlay`).

## History: what was broken, and when it got fixed

The Omarchy report is [#489](https://github.com/cymian/mouseless/issues/489)
(Dec 2025, Hyprland 0.52, v0.5.0-preview.2): overlay drawn half off-screen.
**v1.0.0-preview.3** (2026-05-15) moved the overlay to `wlr-layer-shell` on
Wayland, which fixed that. **v1.0.0** (2026-07-07) fixed dead modifiers on
Hyprland ([#523](https://github.com/cymian/mouseless/issues/523)) and added
`excluded_input_devices`. Arch-family Hyprland users in
[#549](https://github.com/cymian/mouseless/issues/549) reported it working
(CachyOS + Hyprland + Quickshell, 2026-05-19, with cairo).

#489 is still open. On 2026-09-23 an Omarchy user reported clicks landing
about two cells up and to the left, which they didn't see on plain Arch +
Hyprland. On 2026-11-12 another Omarchy user traced it to
`text-scaling-factor`. No maintainer reply yet. See question 3.

## Open questions for this setup

### 1. `wayland-1` socket — worked around, needs the start script

[#625](https://github.com/cymian/mouseless/issues/625) (2026-08-31, open, not
mentioned in v1.1.0 notes). The v1.1.0 manifest mounts
`xdg-run/wayland-{0,1,2,3}:ro` but has no `sockets=wayland`. Inside the
sandbox `/run/user/1000/wayland-1` is a flatpak symlink, and bwrap refuses to
mount onto it:

    bwrap: Can't mount on symlink destination /run/user/1000/wayland-1

The issue's workaround (`--nofilesystem=xdg-run/wayland-1`) makes it start,
but on this machine the app then has no Wayland at all and runs under
XWayland. There it moves the cursor with `hyprctl`, which isn't in the
sandbox: the grid shows, but every cell logs
`hyprctl positioning failed: ... 'hyprctl'` and nothing moves.

`--socket=wayland` doesn't help: that is flatpak's restricted socket, which
doesn't offer layer-shell, so the wrapper's `GtkLayerShell.is_supported()`
probe fails and it passes `--use-layer-shell false`.

What works: a hard link of the raw socket at `$XDG_RUNTIME_DIR/wayland-0`.
The manifest mounts `wayland-0`, and the wrapper picks the first of
`wayland-0..3` that is a socket. The link dies at logout, so
`mouseless-start` recreates it each login. Check the startup log for
`wlr_layer_shell  enabled`.

### 2. Top-bar offset — still broken, cairo workaround

Not fixed in v1.0.0 and not mentioned in v1.1.0.
[#601](https://github.com/cymian/mouseless/issues/601) (Manjaro KDE, open):
overlay leaves a panel-height gap and clicks shift by the same amount;
`overlay_offset` doesn't help because it moves the hit-test layout but not the
rendered surface.

`--overlay-renderer cairo` is the workaround that worked for the closest match
to this machine (CachyOS + Hyprland + Quickshell top bar, #549). Cairo drops
`highlight_animation`, the `dots`/`dashed` line styles and
`always_show_subgrid`. One KDE user saw cairo turn the overlay into a titled
window; not reported under Hyprland.

### 3. Omarchy click drift — `text-scaling-factor`, not affected here

Cause found in [#489](https://github.com/cymian/mouseless/issues/489)
(2026-11-12, Hyprland 0.56.2, v1.1.0 flatpak): `omarchy-display-text-size`
sets the GTK `text-scaling-factor`, and WebKitGTK applies it as zoom to the
overlay webview. At `1.1818` the `-d` log showed `dpr` of `2 × 1.1818` and a
layout space 1.18× too small, so every click fell short toward the origin.
Same mechanism as [#618](https://github.com/cymian/mouseless/issues/618).

Workaround, verified by the reporter with `hyprctl cursorpos`: set
**Mouse scaling → custom** to the `text-scaling-factor` value, and update it
whenever the Omarchy text size changes.

    gsettings get org.gnome.desktop.interface text-scaling-factor

This machine reads `1.0` (2026-12-07), so no correction is needed.
`hypr/monitors.lua` also exports `GDK_SCALE=2` session-wide; it's no longer
the suspect, but the tracked overrides file sets `GDK_SCALE=1` as a
precaution.

### 4. Mixed per-monitor scale (2.0 + 1.667)

Still no report either way, and 1.667 is a harder ratio than the 1.5 in the
last review. The manual corrections on the `System / Debug` page are global:
"Mouse scaling" for the leftmost monitor, "Mouse screen offset scaling" for
the others, "Overlay scaling", `--dpi-scale`, `overlay_offset`. The docs give
no guidance for fractional or mixed scaling. Test both monitors.

### 5. Modifier stuck after suspend — open

[#615](https://github.com/cymian/mouseless/issues/615) (CachyOS + Hyprland
0.56.0, ThinkPad internal keyboard, open): suspend with a modifier held and
every key arrives as `Super+<key>` after resume. Killing the app clears it:

    flatpak kill net.sonuscape.mouseless; sleep 0.5; mouseless-start

### 6. Key-remapper conflicts — not applicable

[#581](https://github.com/cymian/mouseless/issues/581) (xremap/keyd, open).
No keyd, xremap or kanata ran here as of 2026-09-03.

## Distribution: flatpak only

- **flatpak** — the only Linux channel. Needs `omarchy pkg add flatpak` plus
  the `org.gnome.Platform//50` runtime (~400MB).
- **AppImage** — dead-ended at `v1.0.0-preview.5`.
- **AUR** — `mouseless` / `mouseless-bin` are
  [jbensmann/mouseless](https://github.com/jbensmann/mouseless), an unrelated
  key remapper.

Install on a new machine (Omarchy has no flatpak-app command, so only the
first line goes through its CLI). Run `dev-env-omarchy` afterwards for the
overrides, config and start script, then log out and back in:

    omarchy pkg add flatpak
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak remote-add --user --if-not-exists sonuscape https://dl.sonuscape.net/flatpak/sonuscape.flatpakrepo
    flatpak install --user net.sonuscape.mouseless//stable

`omarchy update` doesn't touch flatpaks; update with `flatpak update --user`.

## Config location

The app reads and saves
`~/.var/app/net.sonuscape.mouseless/data/mouseless/configs/config.yaml`
(`~/.mouseless` is mounted read-only), and logs to `.../data/mouseless/logs/`.
`dev-env-omarchy` deploys `mouseless/config.yaml` there. Settings changed in
the app only reach the repo if copied back.

## Host setup — done

The Omarchy 4 upgrade (31 Aug) dropped the `input` group membership;
`mouseless-input-access.sh` was re-run on 2026-11-11.

| Check | State |
|---|---|
| `input` group membership | present |
| `/dev/uinput` | `root:input 660` |
| `99-mouseless-input.rules` | present, with the v1.1.0 pointer rule |
| `uinput` module | loaded + in `/etc/modules-load.d/` |
| brltty udev conflict | brltty not installed — N/A |

The script uses the `input` group for `/dev/uinput`. The current docs create a
separate `mouseless` group for it instead. Either works; the script keeps
`input` so one group covers both.

## Hyprland config — done

`hypr/windows.lua` carries the maintainer-recommended overlay rule, in
Omarchy 4's Lua syntax:

    hl.layer_rule({ match = { namespace = "mouseless-overlay" }, no_anim = true, animation = "none" })

Confirm the real namespace with `hyprctl layers` once it runs.

Not added yet: the virtual pointer gets Hyprland's adaptive acceleration by
default. The #489 reporter made it 1:1 with the block below. Add it if pointer
moves feel off, and confirm device names with `hyprctl devices`.

    for _, name in ipairs({ "mouseless-virtual-mouse", "mouseless-virtual-device-1" }) do
      hl.device({ name = name, accel_profile = "flat", sensitivity = 0 })
    end

---

## Checks

Debug run: `mouseless-start -d`. Done on 2026-12-07:

1. **Starts**, with `wlr_layer_shell enabled` in the startup log.
2. **Grid covers the whole of eDP-1**, bar included.
3. **Cells land and click on eDP-1** (scale 2.0).

Still to check:

4. **Click accuracy on DP-4** (scale 1.667), same grid positions. A different
   error ratio per monitor means mixed fractional scaling is unsupported and
   the global corrections can't fix it. If so, wait: the
   [roadmap](https://mouseless.click/docs/roadmap_and_issues.html) lists
   "single overlay spanning multiple monitors".
5. **NuPhy**: the 2026-12-07 log grabbed only the laptop keyboard
   (`AT Translated Set 2 keyboard`). Check it grabs the NuPhy over USB and
   Bluetooth, and that its pointer speed is unchanged.
6. **Suspend with Super held**, resume, type (#615).
7. **First login with `mouseless-start`**: it runs and the `wayland-0` link
   exists.

## Sources

- [Getting started – Linux](https://mouseless.click/docs/getting_started.html#linux)
- [Wayland configuration](https://mouseless.click/docs/wayland_configuration.html)
- [Troubleshooting](https://mouseless.click/docs/troubleshooting.html)
- [Roadmap](https://mouseless.click/docs/roadmap_and_issues.html)
- [Releases](https://github.com/cymian/mouseless/releases) ·
  [v1.1.0](https://github.com/cymian/mouseless/releases/tag/v1.1.0)
- Issues: [#489 Omarchy](https://github.com/cymian/mouseless/issues/489) ·
  [#523 Hyprland modifiers](https://github.com/cymian/mouseless/issues/523) ·
  [#549 preview.3 feedback](https://github.com/cymian/mouseless/issues/549) ·
  [#577 v1.0.0 Linux feedback](https://github.com/cymian/mouseless/issues/577) ·
  [#581 xremap conflict](https://github.com/cymian/mouseless/issues/581) ·
  [#601 KDE panel gap](https://github.com/cymian/mouseless/issues/601) ·
  [#615 stuck modifier after suspend](https://github.com/cymian/mouseless/issues/615) ·
  [#618 GDK scaling breaks clicks](https://github.com/cymian/mouseless/issues/618) ·
  [#625 wayland-1 socket](https://github.com/cymian/mouseless/issues/625) ·
  [#627 combined devices](https://github.com/cymian/mouseless/issues/627) ·
  [#648 v1.1.0 Linux feedback](https://github.com/cymian/mouseless/issues/648)
