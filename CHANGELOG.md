# Changelog

Changes to VK-Dotfiles, newest first.

## 2026-12-31

### Added
- **Desktop, Asus Laptop, Steam Deck: tools for ESP32 boards** (`arduino-cli`
  and `esptool` from Arch's official repositories, new `vk_esp32` in
  `install-common.sh`). `Install.sh` also adds you to the `uucp` group, which
  owns the serial ports (active after the next login), and downloads
  Espressif's compiler and libraries to `~/.arduino15` (a big download).
  Clean doesn't get them.
- **Desktop: the SteelSeries Alias microphone's light breathes purple**
  (`.local/bin/alias-breathe`, `.config/systemd/user/alias-breathe.service`,
  new `vk_alias_mic` in `install-common.sh`). The microphone only has a fast
  rainbow built in, so a small user service sends it the colors. `Install.sh`
  installs and enables it, with a udev rule
  (`/etc/udev/rules.d/60-steelseries-alias.rules`) that lets the logged-in
  user control the light. Nothing is saved on the microphone: without the
  service the rainbow is back. The color, speed and dimmest point are at the
  top of the script.

## 2026-12-29

### Changed
- **Desktop: HDR only turns on by hand** (`hypr/hyprland/monitors.lua`,
  `render.cm_auto_hdr = 0`). The main monitor no longer switches to HDR by
  itself for fullscreen games and video; <kbd>Super</kbd> + <kbd>Shift</kbd> +
  <kbd>D</kbd> still switches it on and off. README updated.
- **Desktop, Asus Laptop, Steam Deck: Firefox add-on files open in LibreWolf**
  (`mimeapps.list`, `application/x-xpinstall`). Helium is Chromium-based and
  can't install them. Everything else for the web still opens in Helium, the
  default browser. Clean doesn't install LibreWolf and has no entry for them.

## 2026-12-26

### Changed
- **Desktop: the Stream Deck's serial number is no longer in the repo**
  (`.config/opendeck/`, `Install.sh`, `install-common.sh`). OpenDeck names a
  device's profiles after that number; in the repo they're called
  `sd-YOUR-SERIAL` now. After copying the configs, `Install.sh` reads the
  number from the connected Stream Deck Mini and gives the profiles that name
  (new `vk_opendeck_profile`), so the buttons, their images and the OBS page
  are there right away. Without one connected it says so: connect it and run
  `Install.sh` again.

## 2026-12-21

### Changed
- **All profiles: Helium is the default browser** (`hypr/variables.lua`,
  `mimeapps.list`). <kbd>Super</kbd> + <kbd>W</kbd> opens it, and so do links
  and web pages: the same five entries Helium writes when it's made the
  default in its settings (`text/html` and `http`, `https`, `about`,
  `unknown` links), plus XHTML and Firefox add-on files: nothing opens in
  LibreWolf by default any more. It starts without the
  GTK glass like LibreWolf (`solid-gtk.sh`, its launcher entry through
  `vk_app_entries`). LibreWolf stays installed. Clean: Helium replaces Firefox (`Install.sh`, README).
- **All profiles: Helium replaces Chromium** (`Install.sh`). Helium
  (`helium-browser-bin`, Chromium-based) comes from the CachyOS repo, which
  every profile already adds. Running `Install.sh` again
  doesn't remove Chromium from a machine that has it:
  `sudo pacman -Rns chromium` does. The HDR note for YouTube (README,
  Desktop `hypr/hyprland/monitors.lua`) now names Helium.

## 2026-12-11 (4)

### Changed
- **All profiles: popups zip up when they close**
  (`quickshell/common/PopupLayer.qml`, `common/PopupLoader.qml`,
  `common/Theme.qml`). Before, the whole content faded out in 110 ms while
  the panel went back in.
  - **Rows fold away from far to near.** The row farthest from the frame's
    edge goes first, then the next one in, up to the edge. Rows level with
    each other go together, such as a week in the calendar. They go 12 ms
    apart, all within 75 ms.
  - **Each row folds and fades.** It folds to half its height toward the
    edge over 90 ms (new `Theme.curveStandard`, ease in and out) and
    fades over 65 ms. Each row gets a Scale next to its Translate, made
    once and reused.
  - **The panel follows the rows.** Its edge moves from the bottom of one
    band of rows to the next as each starts folding (`edgePath`), so the
    panel shrinks right behind them. After the last row it goes the last
    bit in (60 ms). A calendar-sized popup is half gone after 50 ms and
    closed after about 220 ms. That is about as quick as the opening looks: the
    opening takes 500 ms, but on a 120 fps video almost all of its movement
    happens in the first 75 ms, while the earlier, slower close took about
    300 ms to disappear.
    - Meanwhile the content stays where it is (`holdContent`), so it
      doesn't slide with the panel.
    - Items that hold other rows, like the calendar's month card, don't
      fold. They fade with their last row, and the panel's edge cuts them
      off on the way.
  - **Side panels** (control center, notifications side): the rows fold the
    same way, bottom first, then the panel goes in fast from the start
    (effects curve, 170 ms; the exit curve started too slowly). About
    250 ms in all.
  - **Other cases:**
    - A popup without rows fades as a whole.
    - Closing during the opening cascade continues from wherever each row
      is.
  - `PopupLoader` keeps a closing popup for 400 ms (`closeTime`), which
    covers the longest close (a side panel, about 310 ms at most).
- Picked from four closing styles in a preview ("zip up").
- Tested in a Qt 6 engine with stand-ins for the Quickshell-only parts:
  - a calendar-like popup from the top (the panel follows the folding rows
    down to zero, and the content holds still);
  - a side panel (the rows fold, then the panel slides in);
  - reopening afterwards (every row back to full size).

## 2026-12-11 (3)

### Fixed
- **All profiles: opening a popup is smooth from the first frame**
  (`quickshell/common/PopupLayer.qml`). A video of the calendar at 120 fps
  showed the new curve working (about 1% past and back). But the first
  ~80 ms ran at about 30 fps, because the popup is made at the moment it
  opens, so the start of the animation looked like a jump.
  - A new popup now waits, hidden in the frame, until it has drawn two
    frames (`FrameAnimation`), then it moves. If the frames don't come, it
    opens after 120 ms anyway.
  - `onOpenChanged` leaves a new popup to that start gate, so it doesn't
    start twice.

### Changed
- **The content now comes with the panel instead of after it**
  (`PopupLayer.qml`). The first row starts 30 ms in (was 70 ms).
- **Grids cascade diagonally** (`PopupLayer.qml` `cascadeInto`). A popup
  can name layouts inside its content whose own items should come one by
  one. A grid's items come diagonally, 16 ms a step. The items on the way
  to one still come as rows themselves.
  - Calendar (`popups/CalendarPopup.qml`): the month header, the weekdays
    and the days come one by one, the days diagonally. Before, the whole
    month card faded in as one block.
  - Control center (`controlcenter/ControlCenter.qml`): the quick toggles
    come diagonally.
- Tested in a Qt 6 engine with stand-ins for the Quickshell-only parts:
  - the normal start;
  - the fallback start;
  - a calendar-shaped layout (17 rows, every one ends fully shown and in
    place).

## 2026-12-11 (2)

### Changed
- **All profiles: smoother motion across the whole shell** (`quickshell/`).
  The animations aren't just slower: they use the Material 3 Expressive
  curves and timings that Caelestia and illogical-impulse use, so things
  move, settle and fade in separate ways.
  - **Motion settings in one place** (`common/Theme.qml`, "motion"): five
    curves (`curveSpatial`, `curveFastSpatial`, `curveEffects`,
    `curveDecel`, `curveExit`) and their durations (500, 350, 200 and
    220 ms, with 34 ms between rows). Also `Theme.ease()` for motion that
    is worked out by hand.
    - Spatial goes about 1.5% past its target and settles, for panels,
      notifications and islands.
    - Fast spatial goes about 9% past, for small things only.
    - Effects never overshoots, for fading and colors.
    - Exit starts slowly and speeds up, for closing.
  - **Every popup that grows out of the frame** (`common/PopupLayer.qml`:
    control center, calendar, power menu, launcher, Bluetooth, network,
    mixer, clipboard, wallpaper picker):
    - Opening uses the spatial curve over 500 ms (was out-quint, 280 ms).
      Closing uses the exit curve over 220 ms (was in-cubic, 220 ms).
    - The content now follows the panel row by row: each row fades in and
      slides the last 14–22 px out of the frame's edge, 34 ms after the one
      before. Before, the content was only uncovered as the panel grew.
    - When closing, the content fades out in 110 ms while the panel goes
      back in.
    - The rows are the content's own items, or the items of its single
      layout. Zero-size helpers such as Repeaters are skipped.
    - A row that already has its own transform only fades.
    - Each row's Translate is made once and reused on every later open.
  - **Notifications** (`popups/NotificationPopups.qml`):
    - The panel comes out on the spatial curve and goes back on the exit
      curve (was out-cubic, 240 ms).
    - Its height follows the spatial curve over 400 ms (was linear,
      160 ms).
    - A new notification slides in out of the frame's edge. Only one that
      arrived less than a second ago slides in, so the others don't
      replay when the list changes.
  - **Volume popup** (`popups/Osd.qml`):
    - It opens on the fast spatial curve over 350 ms and closes on the exit
      curve (was out-cubic, 200 ms).
    - The level glides over 250 ms (was linear, 80 ms).
  - **Bar:**
    - Islands grow and shrink on the spatial curve over 400 ms (was
      out-cubic, 250 ms) (`common/Island.qml`).
    - Clickable islands lean in to 104% under the mouse and dip to 95% when
      pressed, on the fast spatial curve.
    - The active workspace pill stretches with a small bounce
      (`bar/Workspaces.qml`).
    - The clock slides on the spatial curve over 400 ms (`bar/Bar.qml`).
      The full-bar check now waits 450 ms, until the islands have settled.
  - **Controls:**
    - Color changes on toggles, round toggles, hover buttons, bar modules
      and icon islands use the effects curve over 200 ms (were linear,
      150–300 ms).
    - The toggle-switch knob moves on the fast spatial curve.
    - Pill sliders glide over 200 ms (was linear, 120 ms).
    - Stat rings move on the spatial curve over 500 ms.
    - The launcher list glides to the selection on the decel curve.
  - Only position, size, scale and opacity animate, with no animated blur,
    so it costs about the same as before.
  - The `PopupLayer` logic was run in a Qt 6 engine with stand-ins for the
    Quickshell-only parts. Rows cascade in and settle exactly in place, the
    content fades out when closing, and reopening reuses the same
    Translates.

## 2026-12-11

### Fixed
- **All profiles: the bar's islands no longer cover the clock when the bar
  fills up** (`quickshell/bar/`). On a side bar with a lot of background
  apps in the tray, the end islands grew over the clock.
  - **The clock moves** (`Bar.qml`). It stays in the middle while it fits
    there. Otherwise it slides (animated) into the space between the start
    islands (workspaces, music) and the end islands. This works on the top
    bar too.
  - **A full side bar gets more compact, one step at a time** (`Bar.qml`,
    `islands.fit()`), and goes back as soon as there is room again:
    1. the tray icons in two columns (`StatusIsland.qml`, `TrayIcon.qml`
       `narrow`);
    2. the clock without the day under it (`Clock.qml` `hideDay`);
    3. the clock without the seconds (`Clock.qml` `hideSeconds`).
  - The check runs 300 ms after the islands change size, once their
    250 ms grow/shrink animation has finished. Each island reports how much
    a step saves (`traySaving`, `daySaving`, `secondsSaving`), so the bar
    works out how long it would be with no steps and picks the fewest steps
    that fit. It doesn't flip back and forth.

## 2026-11-30 (3)

### Changed
- **All profiles: "KDE Connect SMS" is hidden from the app launcher.**
  `org.kde.kdeconnect.sms.desktop` is added to `.local/share/applications`
  in Desktop, Asus Laptop, Steam Deck and Clean. It's a copy of the
  installed entry with `NoDisplay=true`, and it takes the place of the
  system one. The app is still installed: `kdeconnect-sms` still runs from
  a terminal, and KDE Connect can still open it.
  - The comment in `org.kde.kdeconnect.nonplasma.desktop` now says that the
    SMS entry is hidden too. "KDE Connect", which is used to pair a phone
    and for its settings, stays in the launcher.

## 2026-11-30 (2)

### Changed
- **Desktop: new EasyEffects equalizer settings**
  (`.config/easyeffects/db/equalizerrc` and `easyeffectsrc`, replaced with
  the files from the desktop).
  - **Bass, 22–101 Hz** (bands 0–7): now 14, 16, 12, 10, 8, 10, 2 and 6 dB.
    Before it was 16, 12, 10, 11, 12, 10, 3 and 7 dB.
  - **Treble, 3.2–18 kHz** (bands 23–31): now lifted, at 2, 4, 6, 4, 6, 8,
    8, 8 and 10 dB. Before it was flat.
  - The middle stays flat, the left and right channels are the same, and
    the band frequencies and Q are unchanged.
  - `easyeffectsrc`: only the preset use count changed.
- **Desktop: the "Soundbar Bass Boost" preset has the new EQ too**
  (`.local/share/easyeffects/output/Soundbar Bass Boost.json`). Its left and
  right band gains are set to the new values above, and nothing else in the
  preset changed. The HDMI soundbar autoload loads this preset when the
  output changes, which would overwrite the live EQ. With this change, the
  new EQ stays after switching outputs and after a fresh install.

## 2026-11-30

### Removed
- **The temporary eid-mw workaround is no longer needed.** The AUR package
  `eid-mw` is now 5.2.2. It includes the upstream OpenSSL 4.0 fix (commit
  58875f5) and builds as is.
  - Removed `Post Install/eid-mw.sh` and `Post Install/eid-mw-openssl4.patch`.
  - Removed the `vk_eid_mw` step from `Post Install/install-common.sh` and
    its calls in the Desktop, Asus Laptop and Steam Deck `Install.sh`.
  - Removed both files from the README's file overview.

### Changed
- **Desktop, Asus Laptop, Steam Deck: `eid-mw` is back in the AUR package
  list**, in its old place after `github-desktop-bin`. It installs with yay
  like the other AUR apps again. Its build dependencies are cleaned up the
  same way, through `--removemake`.

## 2026-11-21

### Added
- **All profiles: a calculator in the app launcher**
  (`.config/quickshell/popups/Launcher.qml`, the same file in every profile).
  - **What it does:** type a sum (`12*21%`, `2^10`, `sqrt(2)`) or a
    conversion (`5 ft to cm`, `30 celsius to fahrenheit`, `3 GiB to MB`,
    `20 EUR to USD`), and the answer appears above the app list. Enter, or a
    click on the answer, copies it with `wl-copy`, so it also lands in the
    clipboard history, and closes the launcher.
  - **When it calculates:**
    - The text starts like a sum (a number, a bracket, a minus or a maths
      function such as `sqrt(`) and contains an operator, a bracket, or
      `to`/`in`.
    - Or the text starts with `=`, which always calculates.
    - App searches like `7zip`, `4k`, `2fa` or `mp3 to ogg` stay searches.
  - **How:** `qalc -t` runs 120 ms after the last key; a previous run is
    stopped. The answer is its last line. It's left out when it's an error
    or a warning, has no number, or is the same as what was typed.
  - **Note:** for temperatures, type `celsius`/`fahrenheit` or `°C`/`°F`.
    A plain `C` and `F` mean coulomb and farad to qalc.
  - "No apps found" is hidden while an answer shows.
- **All profiles: `libqalculate`** (Arch's official repositories, provides
  `qalc`) in each `Install.sh`'s package list, next to `quickshell`.
- README: the app launcher section describes the calculator.
- **All profiles: "Touch your YubiKey".** While a YubiKey (or another FIDO
  key) waits for a touch, the shell shows it.
  - **The panel:** grows out of the top of the frame on the focused monitor,
    in the middle (under the clock with the bar on top). It shows the key with
    a pulsing ring, "Touch your YubiKey" and what's asking.
  - **The bar:** a blinking key in the status island at the same time, for
    the other monitor.
  - **What it reacts to:** `sudo` or a login with pam-u2f, a website or SSH
    with a FIDO2 key (`U2F`); GPG signing, decrypting or SSH through
    gpg-agent (`GPG`); challenge-response (`MAC`).
  - **When it goes:** as soon as the key stops waiting. The detector can't
    tell a touch from a cancel or a timeout, so there's no "done" message.
  - **How it works:** new `services/YubiKey.qml` connects to
    `yubikey-touch-detector`'s socket (`$XDG_RUNTIME_DIR/yubikey-touch-detector.socket`,
    5-letter messages such as `U2F_1`/`U2F_0`). The panel is the new
    `popups/YubikeyTouch.qml`, drawn in the frame's own window like the
    volume popup (`shell.qml`), and the icon is in `bar/StatusIsland.qml`.
    Without the detector, the service quietly retries every 30 s.
  - **Install:** `yubikey-touch-detector` (Arch's official repositories) is
    in every profile's package list. On Clean it's new and works with any
    FIDO key, because systemd's own rules give your user access. The new
    `vk_touch_detector` step in `install-common.sh` turns on its socket as a
    user service (`systemctl --user enable --now yubikey-touch-detector.socket`).
- **All profiles: the phone, through KDE Connect.**
  - **Bar:** the phone's battery shows while it's in reach, in the accent
    colour while charging. A click opens the control center.
  - **Control center:** a phone card under the quick toggles, shown only with
    a paired phone. It has the name, battery, "Connected" or "Not in reach",
    and four buttons:
    - *Ring*: find my phone.
    - *Clipboard*: sends this PC's clipboard.
    - *Send files*: a `kdialog` file picker, then `kdeconnect-cli --share`.
    - *Files*: mounts the phone over sshfs and opens the folder with
      `xdg-open`. KDE Connect's own "browse" opens a `kdeconnect://` address
      only KDE's file manager understands.
  - **New `services/Phone.qml` and `scripts/phone.sh`:** the script talks to
    KDE Connect's service over D-Bus with `busctl` (part of systemd). Names
    checked against KDE Connect's source:
    - `org.kde.kdeconnect.daemon.devices`;
    - the device's `name` and `isReachable`;
    - the battery plugin's `charge` and `isCharging`;
    - `findmyphone.ring`, `clipboard.sendClipboard`, `sftp.mountAndWait` /
      `mountPoint`.

    It reports changes as JSON lines, checking every 10 s. Without KDE
    Connect it idles (`sleep infinity`) instead of being restarted over and
    over.
  - **Phone notifications** come through the shell's own notification
    server. For messages, KDE Connect offers a *Reply* button that opens its
    small reply window. The popups can't take typing, so the notification
    server keeps inline replies off on purpose.
  - **Phone music** shows in the music island and media card by itself:
    KDE Connect offers the phone's player as a media player on the desktop.
  - **Thunar:** *Send To* > *Send via KDE Connect* comes with the
    `kdeconnect` package.
  - **Hyprland:** `kdeconnectd` starts at login (`execs.lua`). KDE Connect's
    own windows (reply, pairing) and the "Send to phone" picker float
    (`rules.lua`).
  - **Launcher:** KDE Connect's tray indicator is hidden
    (`.local/share/applications/org.kde.kdeconnect.nonplasma.desktop`).
    "KDE Connect" (pairing, settings) and "KDE Connect SMS" stay.
  - **Install:** `kdeconnect`, `sshfs` and `kdialog` (official repositories)
    in every profile's package list, plus a new `kdeconnect` firewall rule in
    `vk_firewall`: an app profile in `/etc/ufw/applications.d/vk-kdeconnect`
    for 1714–1764 TCP and UDP, called by every profile.
- README: the phone and YubiKey features, and the program list.

## 2026-11-20

### Added
- **All profiles: the GitHub CLI** (`github-cli` from Arch's official
  repositories, the `gh` command), next to `git` in each `Install.sh`'s
  package list. It lets you work with repositories, pull requests, issues
  and releases from a terminal. Sign in once with `gh auth login`. No config
  is added: `gh` keeps its settings and sign-in in `~/.config/gh`, which isn't
  part of the dotfiles.

## 2026-11-19 (4)

### Changed
- **All profiles: the network panel now does everything nmtui does**
  (`.config/quickshell/popups/NetworkPanel.qml`, the same file in every
  profile). nmtui often misbehaved, and the panel's "More settings" link
  opened it in a terminal. The panel is now three pages; Wi-Fi scanning and
  connecting still use Quickshell's Networking module, and the rest runs
  NetworkManager's `nmcli`.
  - **Main page:**
    - Wired connections and the Wi-Fi list, as before.
    - New **Hidden network...** row: joins a network by its name (SSID),
      with an optional password (`nmcli device wifi connect ... hidden yes`).
    - New **VPN** section: every saved VPN and WireGuard connection, with an
      on/off switch (`nmcli connection up/down`) and its state.
  - **The cog: connection settings.**
    - **Saved connections:** every saved connection, with its type and
      whether it's connected (nmtui's "Edit a connection"). The loopback
      connection is left out.
    - **Import a VPN:** a WireGuard `.conf` or OpenVPN `.ovpn` file (`~`
      works) via `nmcli connection import`. The new connection is switched
      off and set not to connect at login, so nothing goes through a VPN
      until you switch it on. If OpenVPN fails because its plugin is
      missing, the panel says to install `networkmanager-openvpn`.
    - **Hostname:** the PC's name, checked as a valid hostname and set with
      `hostnamectl`. It asks for your password through the shell's polkit
      dialog (nmtui's "Set system hostname").
  - **One connection** (click it in the list):
    - Connect or disconnect (nmtui's "Activate a connection").
    - Name and *Connect automatically*.
    - The Wi-Fi password, for WPA/WPA3 networks; left empty, it stays the
      same.
    - Wired and Wi-Fi connections also get:
      - **IPv4:** *Automatic (DHCP)* or *Manual (static)*, with address and
        gateway. An address without a prefix gets `/24`, and it's checked
        before saving.
      - **DNS servers**, plus *Only these DNS servers* to ignore the
        router's. Switching that on without any servers is refused, because
        it would leave you with no DNS.
      - **IPv6:** Automatic or Off.
    - **Delete**, which needs two clicks.
    - Saving changes a connected connection and reconnects it, so the new
      settings apply at once (nmtui left that to you).
  - The list refreshes by itself on NetworkManager changes (`nmcli monitor`,
    only while the panel is open). Errors from NetworkManager show under
    the page.
  - New shared building blocks, as their own files in `common/` (like the
    rest of the shell's building blocks; as inline components in the panel,
    Quickshell failed to load them with "SwitchRow is not a type"):
    `LabeledField.qml` (a text field with a label), `PillButton.qml` (text
    buttons), `ChoiceRow.qml` (one of a few choices), `SwitchRow.qml` (a
    setting with a switch), `PageTitle.qml` (title with back arrow or cog)
    and `StatusLine.qml` (the message under a page). The scroll areas cap the
    settings and edit pages at 560 px, so they fit on the Steam Deck's
    screen.
- **nmtui is no longer opened anywhere.** Removed `Session.networkSettings()`
  (`services/Session.qml`) and the floating window rule for nmtui
  (`hypr/hyprland/rules.lua`) in every profile. nmtui itself stays installed
  as part of NetworkManager. The `Install.sh` comments and the README's
  description of the network panel are updated.

## 2026-11-19 (3)

I rechecked every tweak against the hardware it's meant for: the most
performance on AC or on a desktop PC, and battery saving only on battery.

### Fixed
- **Clean: NVIDIA plus built-in graphics is treated as hybrid graphics only on
  laptops.** Until now, any PC with an NVIDIA card plus built-in graphics was
  handled like a hybrid laptop. That included desktop PCs whose CPU has
  built-in graphics enabled (Ryzen 7000 and newer, most Intel).
  - What went wrong: they got `nvidia-prime` and none of Hyprland's NVIDIA
    settings, so video decoding went to the weak built-in chip instead of the
    NVIDIA card the monitors are plugged into.
  - **Install** (`vk_hw_drivers`): `nvidia-prime` is now installed only on a
    laptop (`hw_is_laptop`) with built-in graphics plus NVIDIA.
  - **`env.lua`** (Clean's `.config/hypr/hyprland/env.lua`): it now detects a
    laptop at runtime, the same way as the install (a system battery
    `BAT0`/`BAT1`/`BAT2`/`BATT`/`BATC`, or a portable chassis type). The NVIDIA
    settings are set on every desktop PC with an NVIDIA card, and on a laptop
    whose only graphics chip is NVIDIA. On a laptop with built-in graphics plus
    NVIDIA, they stay off: the desktop runs on the built-in chip, and
    `prime-run` starts games on NVIDIA.
  - Tested with simulated hardware: a desktop with Ryzen built-in graphics
    plus NVIDIA, an Intel laptop with NVIDIA, NVIDIA only, and AMD only.
- **Asus Laptop: the keyboard backlight dims on any laptop**
  (`.config/hypr/hypridle.conf`). The idle dimming used the fixed device
  `asus::kbd_backlight`, so on another make it did nothing. It now uses
  `*::kbd_backlight`, like Clean already did. The README no longer lists it
  under "Things to change".

### Changed
- **auto-cpufreq config made for each machine** (`vk_auto_cpufreq` in
  `install-common.sh`, used by the laptop, the Deck and Clean on a laptop).
  Besides the governor, energy preference and boost, it now adds what the
  hardware has:
  - **Firmware power profile** (`platform_profile`): `performance` on AC
    (higher power limits and fan speeds, e.g. Asus' Performance mode), and
    `low-power`, `quiet` or `cool` on battery. Only names listed in
    `/sys/firmware/acpi/platform_profile_choices`, matched exactly, so
    `balanced-performance` doesn't count as `performance`.
  - **Intel CPUs:** `energy_perf_bias` set to `performance` on AC and `power`
    on battery.
  - **Intel with HWP dynamic boost:** `hwp_dynamic_boost` on (AC) and off
    (battery), only when
    `/sys/devices/system/cpu/intel_pstate/hwp_dynamic_boost` exists.
  - A setting the PC doesn't have is left out, so auto-cpufreq never tries to
    write one. The Deck has no firmware profile and an AMD CPU, so it keeps
    the plain config.
- **Clean on a desktop PC gets all of the desktop's full-speed tweaks**
  (`run-all-common.sh`, new `DESKTOP_PC`: the desktop profile, or Clean when
  `hw_is_laptop` is false). It used to get only the performance governor. Now
  it also gets:
  - `nowatchdog`;
  - the chipset's hardware watchdog blacklisted;
  - the HDA audio power-save turned off.

  The laptop, the Deck and Clean on a laptop keep battery saving. LACT's GPU
  overclocking (`amdgpu.ppfeaturemask`) stays a desktop-profile option.
- **Chipset watchdog by CPU maker:** `sp5100_tco` on AMD, `iTCO_wdt` on Intel
  (`/etc/modprobe.d/blacklist-watchdog.conf`). It used to be AMD only.
- `run-all-common.sh` and `run-all-clean.sh` comments, the verification, the
  summary and the reboot reminder now say "desktop PCs" where these tweaks
  apply. The README describes the same.

## 2026-11-19 (2)

Each profile now gets the tuning for the hardware it runs on.

### Added
- **`Post Install/hw-detect.sh`** (new). It holds the hardware detection that
  `install-common.sh` and `run-all-common.sh` share, so both detect the same
  way. It only reads `/proc` and `/sys`.
  - `hw_cpu_vendor`: AMD, Intel or other.
  - `hw_gpus` and `hw_gpu_vendors`: every graphics chip on the PCI bus, also
    one whose driver isn't loaded yet.
  - `hw_nvidia_supported`: GTX 16 / RTX 20 or newer, which is what NVIDIA's
    590+ driver still supports (PCI device id 0x1e00 and up).
  - `hw_is_laptop`: a system battery (not a mouse's or a controller's) or a
    portable chassis type.
- **`vk_hw_drivers [lib32]`** (`install-common.sh`). It adds the graphics
  drivers for the detected chips to the package list.
  - **AMD:** `vulkan-radeon`.
  - **Intel:** `vulkan-intel` and `intel-media-driver`.
  - **NVIDIA, Turing or newer:** `nvidia-utils` and `libva-nvidia-driver`,
    plus `nvidia-prime` when there's a second, built-in graphics chip.
  - **NVIDIA, Pascal or older:** `vulkan-nouveau`, with a warning that NVIDIA's
    legacy driver is `nvidia-580xx-dkms` in the AUR.
  - With `lib32`, also the 32-bit versions. Intel laptops also get
    `thermald` (enabled).
- **`vk_nvidia_sleep`.** When the NVIDIA driver is installed, it keeps the
  graphics memory in RAM during sleep (`NVreg_PreserveVideoMemoryAllocations=1`
  in `/etc/modprobe.d/nvidia-sleep.conf`) and enables NVIDIA's suspend,
  hibernate and resume services.
- **`vk_auto_cpufreq`.** It writes `/etc/auto-cpufreq.conf`; until now
  auto-cpufreq ran on its defaults.
  - **On AC:** the `performance` governor, energy preference `performance`,
    boost always on.
  - **On battery:** `powersave`, energy preference `power`, boost off.
  - It works the same on Intel and AMD.

### Changed
- **Asus Laptop: the graphics drivers are detected.** Until now it always
  installed Intel's (`vulkan-intel`, `lib32-vulkan-intel`,
  `intel-media-driver`), so an AMD laptop would have had no Vulkan driver.
  - It now calls `vk_hw_drivers lib32` and gets Intel's or AMD's drivers,
    and on an Intel CPU also thermald.
  - It writes the auto-cpufreq config (full speed on AC, longest battery life
    on battery).
- **Steam Deck: the auto-cpufreq config.** It now runs at full speed on AC
  and saves battery on battery, with boost off. It already had only AMD
  drivers and AMD tuning.
- **Clean: detects the hardware.** Until now it relied on archinstall's
  graphics driver and had no power settings.
  - **Drivers:** `vk_hw_drivers` installs the drivers for every graphics chip
    it finds; with the gaming extras, the 32-bit ones too.
  - **Laptop or desktop:**
    - On a laptop: auto-cpufreq with the same config, the other power daemons
      masked, and thermald on Intel.
    - On a desktop PC: the CPU always on `performance`, now and at every boot,
      like the desktop profile.
  - **NVIDIA as the only card:** Clean's `.config/hypr/hyprland/env.lua`
    detects that at runtime and sets `LIBVA_DRIVER_NAME=nvidia`,
    `NVD_BACKEND=direct`, `__GLX_VENDOR_LIBRARY_NAME=nvidia` and a 12 GB
    NVIDIA shader cache (`__GL_SHADER_DISK_CACHE_SIZE`,
    `__GL_SHADER_DISK_CACHE_SKIP_CLEANUP`).
  - **Built-in graphics plus NVIDIA:** none of those variables are set, so the
    desktop stays on the built-in chip, and `prime-run` starts a game on the
    NVIDIA card.
  - `run-all-common.sh` installs the CachyOS kernel's NVIDIA module
    (`linux-cachyos-nvidia-open`) when only the driver's libraries were
    installed for a supported card.
- **Desktop: watchdogs off.** `nowatchdog` is added to the kernel command line
  (the kernel's lockup detectors), and `/etc/modprobe.d/blacklist-watchdog.conf`
  keeps the AMD chipset's hardware watchdog (`sp5100_tco`) from loading. Both
  are only useful to catch a hung system, and the hardware watchdog can delay
  shutdowns. Takes effect after a reboot. Everything else on the desktop was
  already AMD-specific (LACT, RADV, OverDrive, the V-Cache switch,
  amd-pstate-epp on `performance`) or helps any hardware, and stays.
- `run-all-common.sh` tune group G is now "CPU governor and watchdogs". The
  governor part runs on the desktop and on Clean on a desktop PC. The
  verification and the summary list `blacklist-watchdog.conf`.
- `gamemode.ini` on the laptop, the Deck and Clean explains that auto-cpufreq
  is in charge of the governor there. GameMode can't skip setting it, so it
  switches to performance when a game starts, and on battery auto-cpufreq
  switches back a few seconds later.
- Desktop and Steam Deck `env.lua`: the shader-cache comment now says "AMD's
  Mesa driver".

### Fixed
- **Removing the old kernel when Arch's NVIDIA module is installed**
  (`run-all-common.sh`, both the immediate removal and the one-shot service
  after the next boot). Arch names the module for its `linux` kernel
  `nvidia-open`, not `linux-nvidia-open`. That package depends on `linux`, so
  removing `linux` failed. It's now removed together with its kernel (also
  `nvidia` for `linux`, and `nvidia-lts` / `nvidia-lts-open` for
  `linux-lts`).

## 2026-11-19

Performance for games, first tried on the desktop with a test script and
then added here. Documented in the new README section "Gaming".

### Added
- **All profiles: Minecraft and Wine/Proton games outside Steam count as
  games** (`.config/hypr/hyprland/rules.lua`). Until now only Steam games and
  gamescope got the game rule. Two new rules:
  - **Minecraft:** windows titled `Minecraft 1.x` or, when modded,
    `Minecraft* 1.x`.
  - **Wine/Proton:** windows whose class ends in `.exe`, which covers Heroic,
    Faugus and plain Wine.

  They get the same treatment as Steam games: opaque, tearing allowed (lower
  input lag), and the game content type, so VRR follows the game and not the
  cursor. Idle and the lock screen wait only while these windows are
  fullscreen (`idle_inhibit = "fullscreen"`), because their launchers are
  `.exe` windows too and shouldn't keep the screen awake. Steam games keep
  `always`.
- **All profiles: GameMode is configured.**
  - **`.config/gamemode.ini`** is new. While a game runs with GameMode, it
    gets nice -10 (`renice=10`) and the highest best-effort disk priority
    (`ioprio=0`). The CPU governor is `performance` during the game, as
    before.
  - GPU settings aren't touched: on the desktop they would fight with LACT.
    Core pinning stays at GameMode's default.
  - Its start and end commands run the new `.config/gamemode/hook.sh`
    (desktop: also the V-Cache switch, below).
  - **`vk_gamemode`** is a new step in `Post Install/install-common.sh`,
    called by every `Install.sh`:
    - It adds you to the `gamemode` group, which renice needs. This takes
      effect after you log in again.
    - It makes the hook executable.
    - If Heroic is already set up (running the install again, with Heroic
      closed), it turns on Heroic's "Use GameMode" in Heroic's defaults and
      in every installed game's settings (`~/.config/heroic`).
    - A new install has no Heroic settings yet, and creating that file would
      lose Heroic's own defaults (its Wine prefix folder). So on a new
      install you turn it on in Heroic's Settings once, as the README says.
    - On Clean without the gaming extras, GameMode isn't installed, so this
      step removes the copied `gamemode.ini` and hook again.
  - **Steam** (`gamemoderun %command%`) and **Faugus** (the GameMode box per
    game) are turned on per game. The README explains how.
- **Desktop: 3D V-Cache preference while gaming** (Desktop's
  `.config/gamemode/hook.sh`; `vk_gamemode x3d` in the Desktop's
  `Install.sh`). The 9950X3D has the extra cache on one of its two CCDs, and
  it's the only CPU with one across the profiles.
  - When GameMode starts, the hook switches the CPU to prefer the cache CCD
    (`amd_x3d_mode` = `cache`), which most games, Minecraft included, run
    better on.
  - When the last game ends, it restores the mode the CPU had before. That's
    normally `frequency`, the faster clocks for everything else.
  - `vk_gamemode x3d` writes `/etc/udev/rules.d/90-vk-x3d-mode.rules`, which
    lets the `gamemode` group write that setting at every boot, and applies
    the permission right away when the driver is already loaded. On a CPU
    without the setting (no ACPI device `AMDI0101`) it skips this with a
    warning.
  - The other profiles' hooks only do the Quickshell part (next item).
- **All profiles: Quickshell pauses while gaming** (new
  `.config/quickshell/services/GameMode.qml`; `services/Cava.qml`,
  `popups/Osd.qml`).
  - The music visualizer (cava) and the Caps Lock check (five reads a
    second) pause while GameMode runs.
  - The hook tells Quickshell with `qs ipc call gamemode setActive
    true|false`. When Quickshell starts, it asks `gamemoded -s` itself, so a
    restart mid-game is handled; without gamemode installed, nothing pauses.
  - When the Caps Lock check resumes after a game, it doesn't show the Caps
    Lock popup.
- **Desktop, Asus Laptop, Steam Deck: Prism Launcher tuned** (new
  `vk_prism_tune` in `install-common.sh`, called by these three
  `Install.sh`).
  - GameMode is on (`EnableFeralGamemode=true`).
  - New global Java arguments, used by every instance without its own: G1
    with short pauses (Aikar's flags), huge pages where Java asks for them
    (`-XX:+UseTransparentHugePages`, which matches the THP `madvise`
    setting), and the starting memory touched at launch
    (`-XX:+AlwaysPreTouch`). The result is fewer garbage-collection stutters.
  - G1 instead of ZGC: ZGC's flags stop Minecraft versions on Java 8 or 17
    from starting, while G1's flags work on every Java version Minecraft
    uses.
  - Running the install again replaces Prism's global Java arguments.
  - Clean has no Prism Launcher.
- **Desktop: the CPU always runs on the `performance` governor** (`Post
  Install/run-all-common.sh`, new tune group G, desktop only).
  - The default is `powersave`, and GameMode used to switch back to it after
    every game.
  - Now `/etc/tmpfiles.d/cpu-governor.conf` sets `performance` on every core
    now and at every boot. On AMD's amd-pstate-epp driver this also sets the
    energy preference to performance, so the cores ramp up straight away.
    Idle cores still sleep, so the cost is a few watts at idle.
  - The desktop's `gamemode.ini` also sets `desiredgov` and `defaultgov` to
    `performance`, so GameMode never switches back to `powersave`.
  - The final verification checks every core and lists the file.
  - The laptop and the Deck keep the default, to save battery.

### Fixed
- `run-all-common.sh`: the code comment above the audio checks in the
  verification said "Section H"; it's group F. Comment only, nothing
  changes when it runs.

## 2026-11-18 (27)

### Added
- **All profiles: nvtop** (`Install.sh`), a terminal GPU monitor like btop
  for the graphics card: usage, memory, clocks, temperature and the processes
  using it (AMD, Intel and NVIDIA). Run `nvtop` in a terminal; like btop it's
  hidden from the app launcher (new `.local/share/applications/nvtop.desktop`
  with `NoDisplay=true`).

## 2026-11-18 (26)

### Removed
- **Desktop, Asus Laptop, Steam Deck: darktable** (`Install.sh`,
  `mimeapps.list`). The package is no longer installed, and its file
  associations are gone: its own `.dtstyle` files and the HDR image formats it
  opened (`image/aces`, `image/vnd.radiance`, `image/x-portable-floatmap`,
  `image/x-hdr`), which now fall back to the system's default apps. RAW
  photos still open in RapidRAW. Clean never had it.

## 2026-11-18 (25)

### Security
- **Desktop: the PipeWire Audio Control OpenDeck plugin's `ws` library
  updated from 8.19.0 to 8.23.0** (`.config/opendeck/plugins/
  com.sfgrimes.pipewire-audio.sdPlugin/node_modules/ws`, `package-lock.json`).
  GitHub's Dependabot reported two advisories for the bundled version:
  CVE-2026-48779 (high: a peer can exhaust memory with many tiny WebSocket
  fragments; fixed in 8.21.0) and CVE-2026-45736 (moderate: uninitialized
  memory in `close()` with a typed-array reason; fixed in 8.20.1). The plugin
  only talks to OpenDeck on localhost, so the real risk was small. The update
  stays within the plugin's own version range (`^8.18.0`, same major
  version, no API changes); `package.json` and the plugin's code are
  unchanged. Checked: the plugin's code still parses, and the new `ws`
  connects and exchanges messages like the plugin does.

## 2026-11-18 (24)

### Fixed
- **All profiles: KDE / Kirigami apps are dark again** (`vk_kde_dark` in
  `Post Install/install-common.sh`, every `Install.sh`). Apps made with KDE's
  Kirigami, like the WiVRn dashboard, take their colors from KDE's color
  scheme (`~/.config/kdeglobals`), not from Kvantum. Since qt6ct's custom
  palette was turned off for the Kvantum glass (2026-11-18), nothing gave
  them dark colors and they showed Breeze's light ones. The install now
  copies Breeze Dark (`/usr/share/color-schemes/BreezeDark.colors`, from the
  `breeze` package) to `~/.config/kdeglobals` when there is none yet; an
  existing one is kept. Normal Qt apps keep the Kvantum glass.

## 2026-11-18 (23)

### Added
- **Desktop: the OpenDeck setup** (new `.config/opendeck/`, `Install.sh`):
  the Stream Deck's profiles (Default and OBS) with their button images,
  OpenDeck's settings, and three plugins: Linux Media
  (`me.amankhanna.oampris`, 1.4.0, x86_64 only), Multi OBS Controller
  (`dev.theca11.multiobs`, 0.8.2, MIT) and PipeWire Audio Control
  (`com.sfgrimes.pipewire-audio`, 1.2.0, GPL-3.0). The config copy puts them
  in `~/.config/opendeck`. Left out: the OpenDeck Starter Pack (it comes with
  OpenDeck itself, matching its version), the plugins' ARM binary, and the
  logs. About 12 MB.
- The OBS plugin's settings are in the repo **without the OBS WebSocket
  password** (the repo is public): on a new install, enter it once in the
  plugin's settings. On a PC that already has it, `Install.sh` keeps the
  existing file (`KEEP_IF_EXISTS`), so the password stays.

## 2026-11-18 (22)

### Fixed
- **All profiles but Clean: Prism Launcher gets the frosted glass again**
  (`vk_prism_icons` in `Post Install/install-common.sh`, README). Prism only
  uses the desktop's Qt style (Kvantum, with the glass) with its "System"
  widget theme; its own "Dark" / "Bright" themes and the plain Qt styles bring
  their own solid colors. The install now sets `ApplicationTheme=system` in
  `prismlauncher.cfg`, next to the icon theme.
- The same step added `IconTheme=` to `prismlauncher.cfg` right after the
  file's last character, so a file without a newline at the end got the key
  glued to its last line, breaking both settings. Keys are now
  set by a helper (`vk_prism_set`) that replaces the line, or adds it on a
  line of its own.
- **All profiles: every Qt app gets the Kvantum style**
  (`hypr/hyprland/env.lua`: `QT_STYLE_OVERRIDE=kvantum`). Prism Launcher
  still had no glass with its "System" theme: it didn't get the Kvantum style
  from qt6ct, and only `QT_STYLE_OVERRIDE=kvantum` brought the glass back.
  Set for the whole session, it also reaches Qt 5 apps, which can't use
  qt6ct (`QT_QPA_PLATFORMTHEME=qt6ct` is Qt 6 only).
- **All profiles: File Roller starts without the GTK glass**, like LACT
  (`Install.sh`, `vk_app_entries` in `Post Install/install-common.sh`,
  `hypr/scripts/solid-gtk.sh`): it was see-through without blur. Its entry
  (hidden from the launcher; it opens archives) now runs it through
  `solid-gtk.sh`. `vk_app_entries` starts from the profile's own entry when
  it has one (File Roller's hidden one), else from the app's, so the hidden
  entry stays hidden.

## 2026-11-18 (21)

### Fixed
- **Desktop: Faugus Launcher starts without the GTK glass**, like LACT
  (`Install.sh`, `hypr/scripts/solid-gtk.sh`): its window showed the
  wallpaper through it without blur. `Install.sh` now also makes its two
  launcher entries (`io.github.Faugus.faugus-launcher` and its `.shortcut`
  entry) from the app's own, with `solid-gtk.sh` in front of the command, so
  it opens in its normal, solid dark theme.

## 2026-11-18 (20)

### Changed
- **`Post Install/eid-mw.sh` leaves nothing behind.** Everything happens in
  one temporary folder that's removed when the script ends, also after a
  failure: makepkg's build, source, package and log folders
  (`BUILDDIR`, `SRCDEST`, `PKGDEST`, `SRCPKGDEST`, `LOGDEST`) all point into
  it, whatever `makepkg.conf` says. The build-only dependencies it installs
  (like `autoconf-archive`) are removed at the end: only the packages that
  are new since the script started, installed as a dependency and needed by
  nothing (orphans you already had are left alone). Before, the `makepkg -so`
  step's build dependencies stayed installed.

## 2026-11-18 (19)

### Fixed
- **Desktop, Asus Laptop, Steam Deck: the Belgian eID middleware installs
  again** (new `Post Install/eid-mw.sh` and
  `Post Install/eid-mw-openssl4.patch`; `vk_eid_mw` in
  `Post Install/install-common.sh`; `Install.sh`). The AUR package
  (`eid-mw` 5.1.31) no longer builds against OpenSSL 4.0: the eID Viewer's
  `verify.c` reads ASN1 strings directly ("invalid use of incomplete typedef
  'ASN1_IA5STRING'"). The eID team fixed it upstream in commit 58875f5 (in
  5.1.32 and 5.2.x), but the AUR package isn't updated yet. `eid-mw` is no
  longer in the profiles' AUR list; `Install.sh` runs `eid-mw.sh` right after
  the AUR apps instead, fully unattended. It downloads the AUR package
  (`yay -G`), unpacks the source (`makepkg -so`, importing the eID signing
  key if it's missing; if the keyserver fails, the PGP check is skipped and
  the sha256 check still applies), applies the upstream patch only while the
  source still has the old code, then builds and installs it
  (`makepkg -seir`). Already installed: skipped. Once the AUR package has a
  fixed version the patch step skips itself; then the script can go and
  `eid-mw` can return to the AUR list. The patch is kept in the repo (7
  lines, LGPL-3.0 like eid-mw), so the build doesn't depend on downloading
  it.

## 2026-11-18 (18)

### Changed
- **All profiles: pavucontrol opens as a normal tiled window**
  (`hypr/hyprland/rules.lua`): the rule that made it float, centered at
  60 % x 70 %, is removed.

## 2026-11-18 (17)

### Changed
- **All profiles: pavucontrol is hidden from the app launcher** (new
  `.local/share/applications/org.pulseaudio.pavucontrol.desktop`, with
  `NoDisplay=true`, like Kvantum Manager). The volume popup's **pavucontrol**
  button opens it (click the bar's volume icon or Ctrl + Alt + V);
  `pavucontrol` still opens it from a terminal.

## 2026-11-18 (16)

### Changed
- **One desktop for every profile: Quickshell.** The waybar `Desktop/`
  profile is removed and `Desktop Quickshell/` is now `Desktop/`. The Asus
  Laptop, Steam Deck and Clean profiles get the same Quickshell shell instead
  of waybar, swaync, the Python bar popups, rofi, awww, blueman, flameshot and
  hyprpolkitagent: the frame with the bar, control center, notifications,
  popups, app launcher, wallpaper picker, clipboard history, mixer, window
  switcher, workspace overview, screenshots, password dialog, the pastel login
  screen and the GTK/Qt glass (Kvantum). Their own settings stay: monitors,
  keyboard layout, touchpad gestures, lid lock, backlight dimming, media and
  brightness keys, the battery on the lock screen, and on the Steam Deck the
  rotation, touch gestures, on-screen keyboard, Tailscale and autologin.
  (Merged per file from the old Desktop → Desktop Quickshell changes onto each
  profile, so their own changes were kept.)
- **Quickshell works on any machine** (all profiles):
  - `services/BarState.qml`: with an empty `outputs` map every monitor gets
    a bar (Asus Laptop, Steam Deck, Clean); the desktop keeps DP-1 (main)
    and DP-2 (right).
  - `services/Connectivity.qml`: the network icon follows the first
    connected interface when the named one isn't there (laptop, Steam Deck
    and Clean name none; the desktop keeps `eno1`).
  - `scripts/stats.sh`: the CPU temperature sensor is found by its driver
    (k10temp, zenpower or coretemp) instead of a fixed AMD path.
- **New: battery and brightness** (all profiles, shown only where there is
  one): a battery module in the bar (new `services/Battery.qml`, UPower;
  in the accent color from 30 %, red from 15 %) and a brightness slider in the control
  center with the battery's charge and time left (new
  `services/Brightness.qml`, brightnessctl). The brightness keys already
  showed the on-screen popup.
- **New: tablet mode** (`BarState.tablet`, on for the Steam Deck): an
  on-screen keyboard button in the bar (`osk-toggle.sh`) and a rotate button
  in the control center (`rotate.sh`), which were waybar's and swaync's.
- **Steam Deck:** the Quickshell launcher replaces nwg-drawer (Super, or a
  swipe up from the bottom edge); a swipe down opens the control center. The
  scripts `app-drawer.sh` and `backlight-device.sh` (swaync's brightness
  slider) are gone.
- **Clean:** Firefox starts without the GTK glass (like LibreWolf: its
  address bar suggestions would have no background).
- `Install.sh` (Asus Laptop, Steam Deck, Clean): the Quickshell packages
  (`quickshell`, `kvantum`, `kvantum-qt5`) instead of `waybar`, `swaync`,
  `rofi`, `awww`, `flameshot`, `blueman`, `hyprpolkitagent`,
  `python-gobject`, `gtk4-layer-shell`, `libayatana-indicator`,
  `nwg-drawer` (Steam Deck), `otf-codenewroman-nerd` and the Steam Deck's
  unused `playerctl`; the same install steps as the desktop (pastel tuigreet,
  the files kept on a re-run, the Kvantum glass).
- Steam Deck: `upower` added to `Install.sh`, so the battery shows in the
  bar and the control center (Quickshell reads it from UPower; the laptop and
  Clean already had it).
- README: four profiles, one "The desktop shell (Quickshell)" section instead
  of "The bar" and "Desktop Quickshell"; keybinds, Steam Deck, colors and
  "Things to change" updated.

## 2026-11-18 (15)

### Changed
- **All profiles: one shared install script** (new
  `Post Install/install-common.sh`, every profile's `Install.sh`). The five
  `Install.sh` files were about 400 to 700 lines each and mostly the same
  code. The shared steps are now functions in `install-common.sh`, written
  once: sudo and the YubiKey questions, multilib, the CachyOS repos, the
  pacman and AUR installs, earlyoom, Oh My Zsh, the cleanup, the services,
  greetd and tuigreet (plain, pastel or with autologin), the NAS share, the
  printer, the firewall rules, smartd, the config copy, the lock screen's
  password field, the app entries, the EasyEffects presets, the Prism icons,
  the Thunar bookmarks, the Kvantum glass, the post-install scripts and the
  summary. Each profile's `Install.sh` keeps only its package lists,
  services, the files it keeps on a re-run and its own steps (the Steam
  Deck's power button and touchscreen, Clean's gaming question), and calls
  the shared steps in order. About 900 lines less in total; a fix to a
  shared step now reaches every profile.
- Checked with a dry run of every profile, old and new script side by side
  (every command stubbed and logged, the configs copied into an empty home):
  the same commands with the same files written, in the same order, and the
  same configs in the home folder. The differences:
  - every profile now builds AUR packages without the review/clean questions
    and removes build-only dependencies afterwards (`--answerdiff None
    --answerclean None --removemake`; before, only Desktop Quickshell);
  - `/media/TrueNAS` is created together with its fstab line (a few steps
    earlier), and the Steam Deck's autologin user is written straight into
    greetd's config instead of a placeholder replaced afterwards.

### Removed
- **Desktop Quickshell: `otf-codenewroman-nerd`** (only rofi and swaync use
  it, and this profile has neither). **All profiles:
  `ttf-firacode-nerd`** (no config uses it).
- **All profiles: Solaar no longer starts at login** (`hypr/hyprland/execs.lua`,
  README). The G502 X keeps its onboard profiles, so Solaar can't restore the
  DPI anyway; the autostart line is commented out again, as before
  2026-11-18 (6).

## 2026-11-18 (14)

### Removed
- **All profiles but Clean: rarely used filesystem tools** (`Install.sh` in
  Desktop, Desktop Quickshell, Asus Laptop, Steam Deck). Only the common ones
  stay: `btrfs-progs` (Btrfs), `e2fsprogs` (ext4), `dosfstools` (FAT),
  `exfatprogs` (exFAT) and `ntfs-3g` (NTFS). Removed: `bcachefs-tools`,
  `f2fs-tools`, `jfsutils`, `mtd-utils`, `nilfs-utils`, `udftools` and
  `xfsprogs` (without them, Partition Manager can't create, check or
  resize those filesystems).
- **Desktop and Desktop Quickshell: `auto-cpufreq`** (`Install.sh`): a laptop
  power tool with little use on a desktop. The package, its service and the
  step that masked the other power daemons (power-profiles-daemon, tuned,
  TLP) for it are gone from these two profiles; the Asus Laptop and Steam
  Deck keep it.
- **Desktop, Desktop Quickshell, Asus Laptop: `calf`** (`Install.sh`).
  EasyEffects only uses the LSP plugins now (the equalizer); calf's effects
  (limiter, exciter, bass enhancer) aren't used.

### Changed
- **Asus Laptop: `lsp-plugins-lv2`** (`Install.sh`), so EasyEffects'
  equalizer works there too, like on the desktop profiles.

## 2026-11-18 (13)

### Changed
- **Desktop and Desktop Quickshell: EasyEffects presets that switch with the
  output** (new `.local/share/easyeffects/`, `easyeffects/db/easyeffectsrc`,
  `Install.sh`).
  - Two output presets, each an equalizer: **Soundbar Bass Boost** (the
    low-end boost, +16 dB at 22 Hz to +7 dB at 102 Hz) and **Earbuds Flat**
    (`.local/share/easyeffects/output/`).
  - Autoload rules (`.local/share/easyeffects/autoload/output/`): the HDMI
    7.1 output (the soundbar, `hdmi-surround71-extra3`, profile "HDMI /
    DisplayPort 4") loads Soundbar Bass Boost, the USB audio interface's
    speakers (`Generic_USB_Audio ... HiFi__Speaker__sink`) load Earbuds Flat.
    Any other output falls back to Earbuds Flat
    (`outputAutoloadingFallbackPreset` in `easyeffectsrc`).
  - `easyeffectsrc`: the input is the SteelSeries Alias again, and it keeps
    which preset was loaded last.
  - `Install.sh` copies the presets and rules into
    `~/.local/share/easyeffects`, where EasyEffects keeps them (presets with
    the same name are replaced).

## 2026-11-18 (12)

### Changed
- **All profiles: `wallust` instead of `wallust-git`** (`Install.sh` in
  Desktop, Desktop Quickshell, Asus Laptop, Steam Deck and Clean). The
  stable AUR package downloads its source from Codeberg, which was down when
  it last failed to resolve (the 2026-11-18 entry); Codeberg is back, so every
  profile installs the latest stable wallust again instead of the
  development version. On a PC that has `wallust-git`, yay asks to replace
  it.
- Desktop Quickshell: `wallust/wallust.toml` uses
  `fallback_generator = "interpolate"`, the name the stable wallust knows
  (`"interpolation"` is the development version's name; stable wallust
  stopped with "unknown variant `interpolation`" and made no colors).
- **Desktop Quickshell: the volume popup hides devices itself again,
  separate from pavucontrol** (`popups/Mixer.qml`, `services/Audio.qml`,
  README). Its **Edit** button is back: click a device to hide it from the
  popup's lists (remembered in
  `~/.local/state/quickshell/.../hidden-audio-devices.json`), again to show
  it. That only hides it in the popup, so it also works for devices
  pavucontrol can't turn off (one output of a card whose other outputs are
  used). Next to it a **pavucontrol** button opens pavucontrol (on its
  Output Devices tab) as the separate, full mixer.
- **Desktop Quickshell: the bar moves smoothly between top and left**
  (`bar/Bar.qml`, `services/BarState.qml`). Super + B used to make the bar
  jump. Now the bar first goes back into the frame (its side thins down to
  the frame's border while the islands slide out past the screen edge and
  fade, 220 ms), then grows out of its new edge (320 ms, slowing down at the
  end). A bar also grows out like that when Quickshell starts. A second
  Super + B during the switch is ignored.

## 2026-11-18 (11)

### Changed
- **Desktop Quickshell: fewer workspace dots** (`bar/Workspaces.qml`). The
  bars show only the workspaces that have windows, plus the focused one
  (still the same on both bars, all monitors' workspaces in order, the
  focused one the pill), instead of always 1 to 10.
- **Desktop Quickshell: six workspace dots at least** (`bar/Workspaces.qml`):
  the bars always show workspaces 1 to 6 (`minDots`), and further up to the
  highest workspace that has windows or the focus (four dots were too few).
- **Desktop Quickshell: the overview (Super + Tab) shows only the focused
  monitor's workspaces** (`popups/OverviewScreen.qml`, `popups/Overview.qml`,
  README), instead of a row for each monitor. Without a second row its
  monitor name is hidden and the thumbnails get that room.

## 2026-11-18 (10)

### Changed
- **Desktop and Desktop Quickshell: new EasyEffects settings**
  (`easyeffects/db/`). The bass enhancer is replaced by an equalizer
  (`equalizerrc`: a 32-band equalizer boosting the low end, +16 dB at 22 Hz
  to +7 dB at 102 Hz, the same on both channels) on the HDMI 7.1 output
  (`hdmi-surround71-extra3`), and the input is now the USB audio interface's
  line input (`Generic_USB_Audio ... HiFi__Line__source`) instead of the
  SteelSeries Alias. `bassEnhancerrc` is removed. The tray icon setting is no
  longer in `easyeffectsrc` (EasyEffects' own default applies).
- **Desktop Quickshell: every bar shows all workspaces**
  (`bar/Workspaces.qml`). The workspace dots on each monitor's bar showed only
  that monitor's workspaces (1, 3, 5, 7, 9 and 2, 4, 6, 8, 10); now both bars
  show 1 to 10 in order, the same on both bars. Only the focused workspace
  (the one with the keyboard, on either monitor) is the accent pill; clicking
  a dot goes to that workspace on its own monitor.

## 2026-11-18 (9)

### Changed
- **Desktop Quickshell: Kvantum Manager is hidden from the app launcher**
  (new `.local/share/applications/kvantummanager.desktop`, with
  `NoDisplay=true`, like "About Xfce"). The Qt glass theme is made by
  `hypr/scripts/kvantum-glass.sh` at every wallpaper change, so there's
  nothing to set in it; `kvantummanager` still opens it from a terminal.

### Fixed
- **Desktop and Desktop Quickshell: EasyEffects' equalizer works**
  (`Install.sh`). The equalizer (and the compressor, delay and loudness
  effects) come from the LSP plugins, an optional dependency of the
  `easyeffects` package that wasn't installed; `lsp-plugins-lv2` is now in
  the package list, next to `calf`.
- **Desktop and Desktop Quickshell: EasyEffects no longer crashes when it
  starts** (`hypr/hyprland/execs.lua`, `easyeffects/db/easyeffectsrc`).
  EasyEffects 8.3.2 can crash (a segfault in Qt's QML engine) when it starts
  with its window open on the Output page while it restores its effects
  ([easyeffects#5456](https://github.com/wwmm/easyeffects/issues/5456), not
  fixed yet). It now starts hidden in the background at login
  (`easyeffects --hide-window --service-mode`, which also keeps its effects
  working with the window closed); opening it from the app launcher or its
  tray icon (now turned on) shows the window of the one that's running.

## 2026-11-18 (8)

### Fixed
- **Desktop Quickshell: LibreWolf's address bar suggestions have a
  background** (`hypr/scripts/solid-gtk.sh`, `Install.sh`,
  `hypr/variables.lua`). The `userChrome.css` from the previous change didn't
  help, so LibreWolf now starts without the GTK glass, like LACT: in its
  normal look, with its address bar colors from the plain GTK theme.
  `librewolf-chrome.sh` (and its run in `wallpaper.sh` and `Install.sh`) is
  gone; the part it wrote into a profile's `chrome/userChrome.css` (between
  the "vk-dotfiles" lines) can be deleted.
- `solid-gtk.sh` now gives the app a full mirror of `~/.config` (a link to
  everything in it: fonts, default apps, the Downloads folder setting, other
  apps' settings, ...) with only the glass (`gtk.css`) left out of the GTK
  folders, instead of just the GTK settings and the app's own folder. So an
  app started through it finds all its settings as before.
- `Install.sh` makes the LACT and LibreWolf launcher entries in
  `~/.local/share/applications` from the apps' own (`/usr/share/applications`,
  with every action and file type kept), with `solid-gtk.sh` in front of
  every command, instead of a LACT entry in the repo. Super + W starts
  LibreWolf through it too.

## 2026-11-18 (7)

### Fixed
- **Desktop Quickshell: Quickshell starts again** (`shell.qml`). The popup
  loaders from the previous change (`PopupLoader`, in `common/`) were used in
  `shell.qml` without importing `qs.common`, so the whole shell failed to load
  ("PopupLoader is not a type").
- **Desktop Quickshell: LibreWolf's address bar suggestions have a
  background again** (new `hypr/scripts/librewolf-chrome.sh`, run by
  `wallpaper.sh` at login and every wallpaper change, and by `Install.sh`).
  LibreWolf takes its address bar colors from GTK, and the GTK glass
  (`gtk-3.0/gtk.css`) made those see-through, so the suggestions were drawn
  over the page with no background. The script writes a `userChrome.css` part
  (between "vk-dotfiles" marker lines; the rest of the file is kept) into
  every LibreWolf profile (`~/.librewolf` and `~/.config/librewolf/librewolf`)
  that gives the address bar and its suggestions a solid background in the
  wallpaper's colors, and turns on
  `toolkit.legacyUserProfileCustomizations.stylesheets` in the profile's
  `user.js`. Takes effect when LibreWolf is started again.
- **Desktop Quickshell: the app launcher scrolls quickly**
  (`popups/Launcher.qml`). On Wayland a mouse wheel notch also comes with a
  small pixel distance, which the last version used instead of its own
  "three apps per notch", so it still crawled. Now a wheel notch (no scroll
  phase) moves three apps, gliding there in 150 ms; touchpads still scroll by
  their own distance. All rows are made up front (`cacheBuffer`), so
  scrolling never waits for icons to load, and rows passing under a still
  mouse no longer move the selection (which made the list jump back).

- **Desktop Quickshell: LACT is no longer see-through without blur**
  (new `hypr/scripts/solid-gtk.sh`, new
  `.local/share/applications/io.github.ilya_zlobintsev.LACT.desktop`). LACT
  got the GTK glass like the other GTK 4 apps, but Hyprland doesn't blur
  behind it, so the wallpaper showed through sharp, whatever GTK renderer or
  theme it used (an `opaque` window rule didn't change that). LACT now starts
  without the glass, in its normal solid dark theme: `solid-gtk.sh` gives it a
  GTK config folder of its own (`~/.config/vk-solid`) with the GTK settings
  but without the glass `gtk.css`, and links LACT's own config folder in.

### Changed
- **All profiles: Prism Launcher's icons are the packs made for it**
  (`Install.sh`), instead of Papirus (which didn't match). `Install.sh`
  downloads the icon packs from Prism Launcher's official
  [Themes](https://github.com/PrismLauncher/Themes) repository (Fluent Dark,
  Ore UI, OSX, iOS, Twemoji; each with its own license file) into
  `~/.local/share/PrismLauncher/iconthemes`, picks Fluent Dark (flat, light
  line icons that fit the dark desktop) in `prismlauncher.cfg`, and removes
  the old "papirus" theme. The others can be picked in Prism's Settings >
  Appearance.

## 2026-11-18 (6)

### Fixed
- **Desktop Quickshell: the popups open and close smoothly again**
  (`common/PopupLayer.qml`, new `common/PopupLoader.qml`, `shell.qml`). Since
  the popups are drawn in the frame's window they appeared and disappeared at
  once: the grow animation was a `Behavior`, which doesn't run for the value
  set right after the popup is created, and the loader dropped the popup the
  moment it closed. Now the popup starts its own animation (out in 280 ms,
  slowing down at the end; back in 220 ms, speeding up), also right after it's
  created, and each popup's loader (`PopupLoader`) keeps it 300 ms after it
  closes so it can go back into the frame first.

### Changed
- **Desktop Quickshell: modern Qt buttons** (`hypr/scripts/kvantum-glass.sh`,
  `Install.sh`). The Qt glass theme ("VKGlass", was "KvArcDark#") is now made
  from Orchis Dark, the Kvantum version of the GTK apps' Orchis theme: rounded,
  flat buttons, fields and tabs like the GTK apps, with the same see-through
  glass in the wallpaper's colors. `Install.sh` downloads it from
  [Orchis-kde](https://github.com/vinceliuice/Orchis-kde) (GPL-3.0) into
  `~/.config/Kvantum/Orchis` and adds `kvantum` and `kvantum-qt5`; without it
  the script falls back to KvArcDark. The theme's own buttons are kept (no
  more button color override).
- **Desktop Quickshell: pavucontrol is back** (`Install.sh`,
  `popups/Mixer.qml`, `services/Audio.qml`, `hypr/hyprland/rules.lua`). The
  mixer's Edit button (its own list of hidden devices) is replaced by a
  **Devices** button that opens pavucontrol on its Configuration tab: a sound
  card's profile "Off" hides its outputs and inputs from the mixer, the bar
  and every app, picking a profile shows them again (WirePlumber remembers
  it). The mixer lists every device PipeWire has; the old hidden-devices file
  (`~/.local/state/quickshell/.../hidden-audio-devices.json`) isn't used any
  more. pavucontrol floats, centered, at 60 % x 70 %.
- **All profiles: Prism Launcher uses the Papirus icons** (`Install.sh`): a
  "Papirus" icon theme in `~/.local/share/PrismLauncher/iconthemes/papirus`
  (Papirus-Dark, with Prism's Breeze Dark icons where Papirus has none),
  selected in `prismlauncher.cfg` (`IconTheme=papirus`).
- **All profiles: Solaar starts at login** (`hypr/hyprland/execs.lua`), hidden
  in the tray, so the DPI and other settings set in it are set again every
  time the mouse connects (after it sleeps, is turned on, or a reboot).
  Solaar only does that while it runs. For a G502 X (or another mouse with
  onboard profiles), set "Onboard Profiles" to "Disabled" in Solaar once;
  otherwise the mouse goes back to its profile's DPI when it wakes up.
- README: the Kvantum, mixer, Prism Launcher and Solaar notes.

## 2026-11-18 (5)

### Changed
- **Desktop and Desktop Quickshell: `opendeck` instead of `opendeck-bin`**
  (`Install.sh`). OpenDeck (the Stream Deck app) is now in Arch's official
  `extra` repository (2.14.2), so it moved from the AUR list to the pacman
  list: no AUR download or build any more. On a PC that has `opendeck-bin`,
  pacman asks to replace it. No other profile installs OpenDeck.

## 2026-11-18 (4)

### Fixed
- **Desktop Quickshell: the Caps Lock and mic popups show again**
  (`popups/Osd.qml`). The volume popup worked because it watches the volume
  itself; the Caps Lock and mic popups depended on `qs ipc call` from
  `hypr/scripts/osd.sh`, which didn't reach it. Now the popup watches those
  too: the microphone's mute through PipeWire (`Audio.micMuted`), and Caps
  Lock through the keyboards' Caps Lock lights
  (`/sys/class/leds/*::capslock/brightness`, read 5 times a second by a
  small bash loop that only prints a change).
- `hypr/hyprland/keybinds.lua`: the Caps Lock keybind is gone (nothing
  needs it any more).
- `hypr/scripts/osd.sh`: never passes an empty argument to
  `qs ipc call` ("-" instead), in case an empty one was what kept the calls
  from arriving.
- **Desktop Quickshell: popups close smoothly** (`common/PopupLayer.qml`,
  `shell.qml`). They used to vanish at once; now they go back into the frame
  the way they came out (220 ms, speeding up), and open a bit more smoothly
  (280 ms, slowing down at the end). A popup keeps its screen and side while
  it closes (`shownScreen`), stops taking clicks and the keyboard at once,
  and its loader in `shell.qml` keeps it loaded until it's back in
  (`leaving`). Opening it again while it closes turns it around.
- **Desktop Quickshell: faster mouse-wheel scrolling in the app launcher**
  (`popups/Launcher.qml`): three apps per wheel notch, at once (Qt's own
  wheel scrolling moved only a few pixels); touchpads scroll by their own
  distance.

### Changed
- **Desktop Quickshell: the workspace overview shows both monitors again,
  together** (`popups/OverviewScreen.qml`, `popups/Overview.qml`). It still
  opens only on the focused monitor, but shows every monitor's workspaces
  there, a row per monitor (left to right as the monitors are placed), each
  thumbnail in its monitor's shape, all the same height. Up / Down jump to
  the same place in the other monitor's row; dragging a window onto the
  other monitor's workspaces works again.
- **Desktop Quickshell: frosted glass for Qt apps** through Kvantum. New
  `hypr/scripts/kvantum-glass.sh` writes "KvArcDark#" (Kvantum's KvArcDark
  with see-through windows: `translucent_windows=true`,
  `reduce_window_opacity=58`, i.e. 42 % opaque like the frame; solid menus;
  no Kvantum blur, Hyprland blurs) in the wallpaper's colors (window the
  background at 55 %, views clear, text the foreground, selection and links
  the accent) to `~/.config/Kvantum`, and makes it the Kvantum theme. It runs
  from `Install.sh` and after wallust in `hypr/scripts/wallpaper.sh`.
  `qt5ct.conf` / `qt6ct.conf`: `style=kvantum`, `custom_palette=false` (was
  Fusion / Breeze with their own palettes). `Install.sh` installs `kvantum`
  and `kvantum-qt5`. Kvantum keeps video players and editors (VLC, Kdenlive,
  ...) solid on purpose (its `opaque` list).

## 2026-11-18 (3)

### Fixed
- **Desktop Quickshell: the mouse pointer no longer jumps to the middle of
  the monitor** when the workspace changes (scrolling over the bar's
  workspaces, keybinds, the overview): `cursor.no_warps = true`
  (`hypr/hyprland/input.lua`, in pcall).
- **Desktop Quickshell: wallpapers aren't squished any more**
  (`background/WallpaperLayer.qml`). The wallpaper images had
  `sourceSize` set to the screen's size, and an AnimatedImage scales its
  frames to exactly that size, which stretched every wallpaper that isn't the
  screen's shape before the crop. Without it, `PreserveAspectCrop` crops the
  picture as it is.
- **Desktop Quickshell: the wallpaper picker's borders aren't cut off at the
  corners** (`popups/WallpaperPicker.qml`). The thumbnail is now clipped to
  the round corners (`ClippingRectangle`) and the border drawn on top of it,
  instead of a square-clipped picture covering the border's corners.
- **Desktop Quickshell: the volume popup shows** (`popups/Osd.qml`). It now
  appears whenever the volume or mute changes, whatever changed it (the
  keys, scrolling on the volume icon, the mixer, an app), besides the
  `qs ipc call osd show ...` calls of `hypr/scripts/osd.sh` (mic, Caps
  Lock). It ignores the first 3 s, while PipeWire reports the starting
  values.
- **Desktop Quickshell: app icons from Papirus-Dark** in the launcher, tray,
  switcher and overview (`//@ pragma IconTheme Papirus-Dark` in
  `shell.qml`). Quickshell took Qt's icon theme (qt6ct: breeze-dark); Qt
  apps keep that.

### Changed
- **Desktop Quickshell: popups are part of the frame.** The control center,
  calendar, power menu, mixer, Bluetooth and network panels, launcher,
  wallpaper picker and clipboard (`common/PopupLayer.qml`), the
  notifications (`popups/NotificationPopups.qml`) and the volume popup
  (`popups/Osd.qml`) are no longer layers of their own: they're drawn in the
  frame's own window of their screen (`bar/Bar.qml`, registered in the new
  `common/FrameHosts.qml`). So they're the same glass with exactly the same
  blur as the frame, and they open by growing out of the frame's edge (the
  glass grows, the content slides out with it; 260 ms) instead of sliding in
  as a separate layer.
  - While a popup is open the frame takes every click on the screen (a click
    outside closes the popup), takes the keyboard (at once for the launcher,
    wallpaper picker and clipboard), and moves to the overlay layer, so the
    popup also shows over fullscreen apps. The notifications only take
    clicks on their panel; the volume popup takes none.
  - The notifications and the volume popup grow out of the frame and go back
    in when they're done. As part of the frame they don't show over
    fullscreen apps.
  - The password dialog and the window switcher still float in the middle of
    the screen, now as `common/FloatingPopup.qml`.
  - `hypr/hyprland/rules.lua`: the per-popup slide animations are gone (the
    popups animate themselves); the frame layers (`vk-top`, `vk-left`,
    `vk-right`) get `no_anim`, so moving above fullscreen apps doesn't look
    like they open again.
- **Desktop Quickshell: the workspace overview shows only the monitor that
  has the focus** when it opens (`popups/Overview.qml`), not both. Dragging
  a window to the other monitor's workspaces is gone with it.
- **Desktop Quickshell: frosted glass in GTK apps.** New
  `gtk-3.0/gtk.css` (Thunar, Ristretto, file dialogs and other GTK 3 apps)
  and `gtk-4.0/gtk.css` (GTK 4 / libadwaita apps such as Papers and File
  Roller): the window is 42 % opaque glass in the wallpaper's colors, the
  parts inside it let the glass through, selection in the accent, menus and
  popovers stay solid. Hyprland blurs behind them like behind foot. The
  colors are in `vk-colors.css` next to them, written by wallust at every
  wallpaper change (new `wallust/templates/gtk-colors.template`, two targets
  in `wallust.toml`) and kept by a reinstall (`KEEP_IF_EXISTS`). Qt and
  Electron apps can't be made see-through this way.
- **Desktop and Desktop Quickshell: AMD GPU overclocking.** The desktop
  post-install (`Post Install/run-all-common.sh`, desktop profile only, when
  an AMD graphics card is found in `/sys/class/drm`) adds
  `amdgpu.ppfeaturemask=0xfff7ffff` to the kernel command line: the
  kernel's default mask plus OverDrive (bit 14), so LACT (already installed,
  `lactd` enabled) can change the GPU's clocks, voltage offset and power
  limit. Not `0xffffffff`, which also turns on features the kernel leaves
  off. The final check verifies it on the cmdline and in the UKI.
- **All profiles: "About Xfce" is hidden from the app launcher**
  (`.local/share/applications/xfce4-about.desktop` with `NoDisplay=true`;
  it comes with Thunar's libxfce4ui).

## 2026-11-18 (2)

### Changed
- **Desktop Quickshell: the app launcher is always alphabetical**
  (`popups/Launcher.qml`). Apps are sorted A to Z (case and accents
  ignored, numbers in order), also while searching: typing only leaves out
  the apps that don't match their name, description, keywords, categories
  or id. Before, apps you started often came first and search results were
  ranked by how well they matched; that ranking and its counter file
  (`~/.local/state/quickshell/.../launcher-usage.json`, no longer read or
  written) are gone.
- README and the launcher's comment explain how to hide an app: a copy of
  its `.desktop` file in `~/.local/share/applications` with
  `NoDisplay=true` (Quickshell leaves out NoDisplay and Hidden entries).

## 2026-11-18

### Fixed
- **Desktop Quickshell: back to `wallust-git`** (`Install.sh`). The stable
  AUR `wallust` package from 2026-11-16 (3) doesn't resolve when
  installing, so the profile installs `wallust-git` again, as before.
  Checked every profile that uses wallust: Desktop, Desktop Quickshell,
  Asus Laptop, Steam Deck and Clean all install `wallust-git`.

## 2026-11-16 (3)

### Fixed
- **Desktop Quickshell: ready for Hyprland 0.57**, which only takes Lua
  dispatchers over its IPC (the old `workspace N` / `movetoworkspace N`
  syntax is gone).
  - `bar/Workspaces.qml`: clicking a workspace dot uses
    `BarState.focusWorkspace()`, which always sends a Lua dispatcher,
    instead of Quickshell's `workspace.activate()`, which only does when it
    detects the Lua config (it asks Hyprland which config it uses).
  - `services/BarState.qml` (`focusWorkspace`) and `popups/Overview.qml`
    (dragging a window to another workspace) always send Lua dispatchers
    (`hl.dsp.focus(...)`, `hl.dsp.window.move(...)`) instead of falling back
    to the old syntax when Quickshell doesn't detect the Lua config.
  - `popups/Overview.qml`: the window list from `hyprctl clients -j` reads
    each window's workspace whether Hyprland gives it as an object
    (`{ id, name }`) or as the number (0.57 changed the IPC workspace data),
    so the overview doesn't show every workspace as empty.
  - `services/BarState.qml`: workaround for quickshell-mirror/quickshell#1427.
    Hyprland 0.57 names the workspace in its `focusedmon` event (focus moved
    to another monitor) by number, and Quickshell 0.3.2 looks it up by name,
    so for a named or special workspace the monitor's active workspace stays
    empty until the next switch (no dot lit in the bar, no active thumbnail
    in the overview). On every `focusedmon` event the monitors are read
    again (`Hyprland.refreshMonitors()`). The numbered workspaces 1-10 were
    not affected.
  - The Hyprland Lua config itself needs no changes for 0.57 (checked
    against its changelog: no `dampening` springs, no `scroll_factor`,
    numeric workspace rules, Lua `hyprctl dispatch` calls).

### Changed
- **Desktop Quickshell: smoother install** (`Install.sh`).
  - `wallust-git` → `wallust` (AUR, the latest stable release instead of
    the development version). On a PC that has `wallust-git`, yay asks to
    replace it.
  - yay no longer asks to review or clean every build
    (`--answerdiff None --answerclean None`) and removes build-only
    dependencies afterwards (`--removemake`); it still asks before
    installing.
  - Removed `libayatana-indicator`: a library for old-style tray panels;
    the Quickshell tray doesn't use it.

## 2026-11-16 (2)

### Changed
- **Desktop Quickshell: the login screen follows the wallpaper, in pastel.**
  tuigreet (on greetd, the text console) now starts through
  `/usr/local/bin/vk-tuigreet`, which `Install.sh` writes (and points
  `/etc/greetd/config.toml` at).
  - **Colors:** wallust writes the wallpaper's 16 colors as plain hex to
    `/var/lib/vk-greeter/palette` at every wallpaper change (new
    `wallust/templates/console-palette.template` and its entry in
    `wallust/wallust.toml`). `Install.sh` creates `/var/lib/vk-greeter`,
    owned by you (wallust runs as you), readable by the greeter, and fills
    the palette from your `quickshell/colors.json` (or the profile's) until
    the first wallpaper change.
  - **Pastel:** `vk-tuigreet` loads those colors into the console
    (`ESC ] P`, console_codes(4)) made pastel with awk: every color keeps
    its hue, with saturation at most 45 % and lightness at least 78 %
    (white 90 %, the dark gray for hints 55 %). Color 0, the background,
    is always black. A black and white wallpaper gives a gray login
    screen. tuigreet's theme names the console colors (magenta =
    color5, the accent), so it takes the wallpaper's.
  - **Look:** `--time` (`21:47 · Mon 16 Nov`), the hostname as greeting,
    `--remember` / `--remember-session`, a `•` per password character,
    `--window-padding 2 --container-padding 2`, and the theme
    `border=magenta;text=gray;prompt=magenta;time=gray;greet=gray;action=darkgray;button=magenta;input=white`.
    The session is still `start-hyprland`.

## 2026-11-16

### Changed
- **Desktop Quickshell: more frosted glass.** The glass is more see-through
  and the blur behind it stronger.
  - `quickshell/common/Theme.qml`: the frame and everything that grows out of
    it (control center, popups, notifications, the volume popup, the
    switcher) from 72 % to 42 % opaque (`frame`, `panel`); the bar's islands
    from 48 % to 28 % (`glass`).
  - `hypr/hyprland/decoration.lua`: blur `size` 2 → 6 and `passes` 2 → 3 (a
    much stronger, smooth blur), `noise` 0.02 → 0.03 (a bit more grain) and
    `vibrancy` 0.17 → 0.2 (a bit more of the colors behind it). Hyprland's
    blur settings are global, so see-through windows (foot) blur this much
    too.
  - `hypr/hyprland/rules.lua`: comment updated (the layer rule's
    `ignore_alpha = 0.2` stays below the new opacities, so all glass is
    still blurred).
  - **foot** gets the same frosted glass: `alpha` 0.8 → 0.32 (a bit more
    see-through than the frame) in `foot/foot.ini`, `foot/colors-dark.ini` and
    `wallust/templates/foot.template`. `blur=yes` stays, so foot asks
    Hyprland for the (now stronger) blur behind it.
    New `alpha-mode=matching`: cells a program paints in foot's own
    background color (btop, nvim, other full-screen programs) are
    see-through too, instead of only the cells nothing is painted in.

## 2026-11-11 (4)

### Removed
- **OpenCode is gone from every profile that had it** (Desktop, Desktop
  Quickshell, Steam Deck, Asus Laptop; Clean never had it).
  - `Install.sh` no longer downloads and runs the OpenCode installer
    (`curl https://opencode.ai/install | bash`), which ran a script straight
    from the internet without checking it.
  - `.zshrc` no longer adds `~/.opencode/bin` to `PATH`.
  - The `.config/opencode/` folder (`opencode.jsonc`, `tui.json`,
    `themes/wallust.json`) is removed.
  - wallust no longer makes an OpenCode theme: `wallust/templates/opencode.template`
    and its three lines in `wallust/wallust.toml` are removed, and
    `opencode/themes/wallust.json` is off the list of files `Install.sh`
    keeps on a re-run.
  - README: the mentions of OpenCode are removed.
  - On a machine that already has it, remove it yourself with
    `rm -rf ~/.opencode ~/.config/opencode`.

## 2026-11-11 (3)

### Changed
- **Desktop Quickshell: the bar is now a rounded frame around the screen,
  and popups grow out of it** (inspired by the Caelestia shell's frame; the
  islands, icons and fonts stay the same).
  - **Frame** (`bar/Bar.qml`): one layer over the whole screen draws one
    piece of glass along every edge (`Theme.frame`): the bar's side is 46 px
    on top (8 + 30 + 8) or 54 px at the side (8 + 38 + 8) and holds the
    islands, the other three sides are an 8 px border. The desktop inside
    has 24 px round corners (QtQuick.Shapes, curve renderer). Only the frame
    takes clicks (a mask over its four sides); the desktop inside goes to
    the windows. Four invisible `frame-zone` layers (one per side) keep the
    frame's space free, so windows sit inside it with Hyprland's 10 px gap.
    The main monitor's bar still switches between top and left (Super + B);
    DP-2 keeps its bar on the right.
  - **Popups join the frame** (new `common/FramePanel.qml`, used by
    `common/PopupLayer.qml`): a panel starts at the frame's inner edge with a
    22 px rounded join on each side and 22 px round outer corners, in the
    frame's color, so frame and panel read as one piece. `PopupLayer` gets
    `attach` (the side it grows out of; the bar's side by default) and
    places the panel along that side (`start` / `center` / `end`, clear of
    the desktop's round corners); `fullHeight` fills the whole side and takes
    the desktop's corners.
    - control center: the whole right side (with a side bar: the bar's side)
    - calendar, power menu, mixer, Bluetooth, network: out of the bar's side
      (calendar in the middle, the others at the end)
    - app launcher, wallpaper picker, clipboard: out of the bottom, in the
      middle (they were floating in the middle of the screen)
    - notifications (`popups/NotificationPopups.qml`): one panel holding the
      cards, out of the right side at the top with the bar on top, out of the
      bar's side at the bottom with a side bar; the cards inside are lighter
      cards (`NotificationCard`)
    - volume popup (`popups/Osd.qml`): out of the right side in the middle,
      vertical (icon, a level bar going up, the value), click-through
    - the password dialog and window switcher still float in the middle as
      rounded panels of their own
  - **Animations** (`hypr/hyprland/rules.lua`): every popup slides out of the
    side it grows out of; its layer is named after that side
    (`vk-<popup>-top/-bottom/-left/-right`, `vk-notifications-left/-right`).
    The volume popup slides in from the right.
- **Desktop Quickshell: every color follows the wallpaper**
  (`common/Theme.qml`). Before, only the accent did; the text, glass, edges,
  cards, sliders and the power red were fixed.
  - accent: wallust's color5, its lightness kept at 60-80 % so dark text on
    it stays readable; `onAccent` (text on the accent) is a very dark shade
    of it
  - text: the palette's foreground, kept at least 85 % light and only
    slightly tinted; dim / faint text, edges, highlights, cards, buttons,
    hover and slider tracks are that text color at low opacity
  - glass: the palette's background hue at 8.5 % lightness (islands 48 %,
    frame and popups 72 % opaque); `solid` (5 %) behind the wallpaper and in
    the overview's thumbnails; `shade` dims the overview and switcher
  - red for power and warnings: as colorful as the wallpaper
    (`warn`, `warnLight` for the power menu's confirm text)
  - black and white wallpapers: when the strongest of color1-6 has almost no
    color (saturation x brightness under 0.12) the shell turns gray (text,
    glass and accent without a hue; the power red muted) instead of
    tinting it with a made-up color
  - replaced the last fixed colors: round toggles, session buttons, pill
    sliders, switches, the switcher's preview shade, the overview's dim,
    thumbnails and window tiles, the screenshot flash (now the text color)
    and the wallpaper layer's background
- **wallust** (`wallust/wallust.toml`): `fallback_generator = "interpolation"`,
  so a wallpaper with few colors (black and white, one color) still gets a
  full palette (shades between the colors it has) instead of failing with
  "not enough colors".
- README: the frame, where each popup opens, and how the colors work.

## 2026-11-11 (2)

### Changed
- **Desktop Quickshell: rofi, awww, pavucontrol and hyprpolkitagent replaced
  by Quickshell.** All new parts use the shell's glass (`common/Theme.qml`)
  and wallust accent, and open on the focused monitor.
  - **App launcher** (`popups/Launcher.qml`, tap Super:
    `menu = "qs ipc call launcher toggle"` in `hypr/variables.lua`; tapping
    again closes it): in the middle of the screen, 480 px wide, a search
    field and 8 rows (icon, name, generic name). Search matches the name
    first (start of the name, then the start of a word, then anywhere), then
    the generic name, description, keywords and categories. Apps you start
    often rank higher (counts in Quickshell's state folder,
    `~/.local/state/quickshell/.../launcher-usage.json`). Up/Down/Tab, Enter
    or a click starts the app (terminal apps in foot), Escape closes it. It
    reads the installed `.desktop` files and skips NoDisplay ones, so the
    overrides in `.local/share/applications` still hide the helper apps.
  - **Wallpaper picker** (`popups/WallpaperPicker.qml`, Super + Shift + W and
    the control center's wallpaper toggle): 720 px, a search field and a
    3-column grid of thumbnails (scaled down to 320 px so a big folder opens
    fast) of every jpg/jpeg/png/gif in `~/Pictures/Wallpapers` (subfolders
    too, sorted, like `wallpaper.sh`), with the name under each. The
    current wallpaper is outlined and selected when it opens. Arrow keys,
    Enter or a click runs `hypr/scripts/wallpaper.sh` with it.
  - **Wallpaper** (`background/WallpaperLayer.qml`, `services/Wallpaper.qml`):
    drawn by Quickshell on the background layer of every monitor, cropped to
    fill it, fading over (0.6 s) when it changes; GIFs play. It shows the
    file in `hypr/colors/current-wallpaper.conf` and follows changes to it.
  - **`hypr/scripts/wallpaper.sh`** no longer waits for awww-daemon or runs
    `awww img`: at login there's nothing to do (Quickshell shows the saved
    wallpaper), and a new wallpaper is written to `current-wallpaper.conf`
    first (so it shows at once), then wallust makes the colors.
  - **Clipboard history** (`popups/Clipboard.qml`, Super + Shift + H):
    `cliphist list` in a 560 px list with a search field, newest first;
    images show as "Image · 23 KiB png 800x600". Enter or a click copies the
    entry again (`cliphist decode | wl-copy`), Ctrl + Delete removes it
    (`cliphist delete`) and the list reloads. cliphist and wl-clipboard stay.
  - **Volume mixer** (`popups/Mixer.qml`, the bar's volume icon and
    Ctrl + Alt + V): next to the volume icon, like the other popups. Output:
    the volume slider of the speakers and, with more than one output, a list
    to pick the default one; Apps: a volume slider (click the icon to mute)
    with the app's icon, name and what it plays, for every app playing
    sound; Input: the microphone's slider and, with more than one, a list
    to pick it. **Edit** (top right) lists every output and input with an
    eye: click one to hide it from the lists (a GPU's HDMI outputs, a webcam
    mic, ...), again to show it; the device in use always shows ("In use").
    Hidden devices are remembered by their PipeWire node name in Quickshell's
    state folder (`~/.local/state/quickshell/.../hidden-audio-devices.json`),
    so per PC and kept across reinstalls. `services/Audio.qml` gained the
    lists of outputs, inputs and app streams, the hidden devices, and the
    default output/input switch.
  - **Polkit dialog** (`popups/PolkitDialog.qml`, Quickshell's polkit
    agent in `shell.qml`): when an app asks for admin rights, a dialog in
    the middle of the focused monitor with the app's icon, what it wants
    (message and action id), a password field (the prompt as its
    placeholder), the extra message ("touch your key" with the YubiKey login,
    in red on errors, "Wrong password, try again" after a failed try), and
    Cancel / Authenticate. Enter confirms, Escape cancels.
  - **Popups in the middle of the screen** (`common/PopupLayer.qml`:
    `centered`, and `typing`, which takes the keyboard at once for the search
    or password field). Typing goes to them until they close.
  - **`hypr/hyprland/rules.lua`:** the mixer slides in from the bar like the
    other popups; the launcher, wallpaper picker, clipboard and polkit dialog
    rise from the bottom (as rofi did). The rofi layer rules and the
    pavucontrol window rule are gone. The wallpaper's layer is named
    `wallpaper`, so the blur rule for `vk-*` skips it.
  - **Removed:** rofi, awww, pavucontrol and hyprpolkitagent from
    `Install.sh`; `.config/rofi/`, the wallust template `colors-rofi.template`
    (and its `wallust.toml` entry, and `rofi/colors/colors.rasi` from the
    files kept on a re-run), `hypr/scripts/wallpaper-picker.sh` and
    `hypr/scripts/clipboard.sh`, the `rofi.desktop`,
    `rofi-theme-selector.desktop` and `org.pulseaudio.pavucontrol.desktop`
    overrides, and the `awww-daemon` and `hyprpolkitagent` lines in
    `execs.lua`. gnome-keyring stays (the login store for Claude Desktop and
    Element, not a polkit agent).
- **Desktop Quickshell: blueman, flameshot and nmtui replaced** (the
  `nmtui` window stays installed with NetworkManager, for VPNs and static IPs).
  - **Bluetooth panel** (`popups/BluetoothPanel.qml`): the bar's Bluetooth
    icon (was blueman-manager) and a right click on the control center's
    Bluetooth toggle. An on/off switch; "My devices": every paired device
    with its icon, "Connected · 85%" (battery when it reports one),
    "Connecting...", Connect / Disconnect and Forget; "Available": Search /
    Stop turns on BlueZ discovery (stopped again when the panel closes) and
    lists new devices with a name; clicking one pairs it, then trusts it (so
    it reconnects by itself) and connects. A note says to use bluetoothctl
    for devices that ask for a PIN code (Quickshell has no PIN agent yet).
  - **Network panel** (`popups/NetworkPanel.qml`): the bar's network icon
    and the control center's Network toggle (were nmtui). Each wired device
    ("Ethernet · eno1", connected with its IPv4 address from `ip -4 addr`,
    or "Cable unplugged or not connected"). On a PC with Wi-Fi (for the
    laptop and Steam Deck profiles later): a Wi-Fi switch, a warning when a
    hardware switch blocks it, the networks around (scanning only while the
    panel is open), connected first then by signal strength, with signal
    bars, "Connected" / "Connecting..." / "Saved", Disconnect and Forget;
    clicking one connects, and when it needs a password (or the saved one is
    wrong) a password field opens in its row. "More settings (VPN, static
    IP) in nmtui" opens nmtui in foot.
  - **Window switcher** (`popups/WindowSwitcher.qml`,
    `services/WindowHistory.qml`): Alt + Tab / Alt + Shift + Tab
    (`qs ipc call switcher next|prev`). Live previews (Hyprland's toplevel
    export) of every window, 248 x 196 cards with the app icon, title and
    workspace, most recently used first (the order windows got focus since
    Quickshell started), in the middle of the focused monitor. It opens on
    the previous window (Shift + Tab: the last one); Tab / Shift + Tab or the
    arrow keys move, letting go of Alt switches (the switcher has the
    keyboard; an Alt release keybind, `switcher commit`, catches it too),
    Enter or a click switches, Escape closes it. Switching activates the
    window through the Wayland foreign-toplevel protocol, so Hyprland goes to
    its workspace. It fades in and out (`rules.lua`).
  - **Screenshots** (`hypr/scripts/screenshot.sh`, Print; replaces
    `flameshot full`): grim captures both monitors as one image to
    `~/Pictures/Screenshots/Screenshot_<date>_<time>.png`, wl-copy puts it on
    the clipboard, Quickshell flashes the screens white
    (`popups/ScreenshotFlash.qml`, `qs ipc call screenshot flash`; clicks go
    through, not blurred), and a notification shows the picture with Open
    and Show in folder (Thunar). Shift + Print (flameshot's area selection)
    is gone.
  - **Removed:** flameshot and blueman from `Install.sh`, their
    `.local/share/applications` overrides (`org.flameshot.Flameshot.desktop`,
    `blueman-manager.desktop`), the blueman window rule, and
    `Session.bluetoothSettings()`. `rules.lua`: the Bluetooth and network
    panels slide in like the mixer.
- **Desktop Quickshell: workspace overview** (`popups/Overview.qml`,
  `popups/OverviewScreen.qml`; Super + Tab, `qs ipc call overview toggle`,
  or a middle click on the bar's workspaces island). Opens on both monitors
  at once (one Overlay layer per monitor with a bar, `vk-overview`: blurred
  and dimmed behind, zooming in with `popin 95%`). Each monitor shows its own
  workspaces from `BarState.workspaces` (DP-1: 1, 3, 5, 7, 9; DP-2: 2, 4, 6,
  8, 10) as thumbnails in the monitor's shape, as big as fit (the best number
  of columns is worked out per monitor), with the wallpaper and every window
  at its real position and size (from `hyprctl clients -j`, read when it
  opens, every second while open, and after a move) as a live preview
  (Hyprland toplevel export; the app's icon until the preview is there). The
  active workspace is outlined in the accent, empty ones say "Empty", each
  has "Workspace N · N windows" under it.
  - Click a workspace: go there. Click a window: focus it (Hyprland goes to
    its workspace). Middle-click a window: close it.
  - Drag a window (after 8 px, so a shaky click is still a click) onto any
    workspace thumbnail, also on the other monitor: it moves there. The
    window is focused first and then moved with
    `hl.dsp.window.move({ workspace = ... })`, like Super + Alt + 1-0; the
    overview stays open and updates.
  - The focused monitor has a search field and the keyboard: typing filters
    the windows by title or app (the others dim to 25%), Enter goes to the
    first match; with nothing typed, the arrow keys pick a workspace and
    Enter goes there. Escape clears the search, then closes it. A click on
    the dimmed background closes it too.
  - `BarState`: `overviewOpen` and `toggleOverview()`; opening any other
    popup closes it and the other way round.
- **Desktop Quickshell bar: memory as a percentage** (`13.1/31G` -> `41%`),
  like CPU usage, on the top and side bars; the control center keeps memory
  used / total under its ring.
- README: the Desktop Quickshell profile row, "What's inside" and the Desktop
  Quickshell section list the launcher, wallpaper picker, wallpaper,
  clipboard history, mixer and polkit dialog.

## 2026-11-11

### Added
- **Desktop Quickshell profile** (`Desktop Quickshell/`): the Desktop profile
  with the bar, notifications and the bar's popups made in Quickshell
  (`.config/quickshell/`) instead of waybar, swaync and the Python popups.
  Everything else is a copy of `Desktop/`: monitors, apps, services, the
  `.zshrc` (Oh My Zsh plugins, aliases, `clean`, fastfetch at every new
  terminal), foot, rofi, hyprlock, btop and the other wallust templates; its
  `Install.sh` runs the same `Post Install/run-all-desktop.sh`.
  - **Bar:** the same glass islands as the waybar bar (dark glass with a light
    edge and top highlight, Ubuntu + Symbols Nerd Font, the same Material
    Design icons, 30 px high on top / 38 px wide on the side, 6 px between
    islands): workspaces as dots (the active one a 24 px pill in the accent,
    occupied brighter than empty, urgent red; click to go there, scroll for
    the next/previous; DP-1 shows 1, 3, 5, 7, 9 and DP-2 2, 4, 6, 8, 10),
    music island (6-bar cava visualizer + title, hover for the artist and
    previous / play-pause / next; only while a player has a title), clock
    (`Tue 10 Nov · 21:47:05`; stacked on a side bar), CPU / temperature /
    memory, tray + Bluetooth + network + volume, stay awake (idle
    inhibitor), notifications (an accent pill while there are any) and
    power.
  - **Memory as used / total** in the bar (`13.1/31G`, used in GiB with one
    decimal and the total rounded; on a side bar `/31G` sits under the
    value). Used = total - available, like waybar's memory module.
  - **Every status icon opens its program:** CPU, temperature and memory ->
    btop in foot; Bluetooth -> blueman-manager (right click: Bluetooth on or
    off; shows a connected device's battery like waybar did); network ->
    nmtui in foot; volume -> pavucontrol (scroll: 1% steps, right click:
    mute); tray icons -> their app (right click or menu-only apps: their
    menu, middle click: second action, scroll passed on).
  - **Calendar popup on the clock:** a month view (Monday first, today in
    the accent, days of the months around it dimmed), arrows or the scroll
    wheel change the month, clicking the month's name goes back to today.
    Under the clock with the bar on top, next to it with a side bar.
  - **Control center** (the bell or Super + N), replacing the swaync panel:
    an overlay layer (not a window: Hyprland doesn't tile it, it floats over
    everything, fullscreen apps too). Full height next to the bar (right side
    under a top bar, along a side bar), 410 px wide. From the top: hostname
    and uptime with session buttons (lock, suspend, restart, shut down;
    restart and shut down need a second click within 3 s, the subtitle then
    says "Click again to ..."), six round quick toggles (network: opens nmtui;
    Bluetooth on/off, right click blueman-manager; do not disturb; stay awake;
    bar top/left; wallpaper picker), CPU usage and memory as 270° ring gauges
    with the percentage inside (memory with used / total GiB under it) and the
    CPU temperature between them (click the card for btop), volume and
    microphone pill sliders (drag, click, scroll in 5% steps, click the icon
    to mute), the music player (visualizer, title, artist · app, buttons,
    progress bar to seek) while a player has a track, and the notifications
    folded into one row ("2 notifications · pacman, Element"; click it for
    the cards and Clear all). A click outside, the bell again or Escape
    closes it.
  - **Notifications:** Quickshell is the notification daemon (swaync is no
    longer installed). Popups next to the bell on the focused monitor (top
    right under a top bar, bottom corner next to a side bar), newest nearest
    the bell, at most 5. Normal ones stay 8 s, low 6 s, critical until closed
    (swaync's timeouts); hovering a popup keeps it. Clicking runs the default
    action and closes it, action buttons are shown, middle click closes.
    While the control center is open no popups appear. Do not disturb (right
    click the bell or the toggle) hides popups except critical ones, so a
    failing disk (smartd) still shows.
  - **Power menu** on the power button: the same as before (lock, suspend,
    log out, restart, shut down; the last three need a second click).
  - **Volume popup:** `hypr/scripts/osd.sh` shows the volume, mic and Caps
    Lock popup through `qs ipc call osd show ...` instead of `osd.py`; same
    place (top left next to the bar, top right next to DP-2's right bar),
    same look, hides after 1.2 s.
  - **Bar position:** Super + B runs `qs ipc call bar toggle` (also a toggle
    in the control center); saved in `~/.config/quickshell/bar-position`,
    which `Install.sh` keeps. DP-2 keeps its bar on the right edge. The
    popups follow the bar of the monitor they open on.
  - **Colors:** new wallust template `colors-quickshell.template` writes
    `~/.config/quickshell/colors.json` (kept by `Install.sh`, default
    included); Quickshell watches it and recolors without a restart, so
    `wallpaper.sh` no longer reloads waybar, swaync or the volume popup. The
    accent is color5, as before.
  - **Hyprland:** `execs.lua` starts `qs` instead of waybar and swaync;
    Super + R runs the new `hypr/scripts/restart-quickshell.sh` (replaces
    `restart-waybar-swaync.sh`); Super + N runs `qs ipc call controlCenter
    toggle`. `rules.lua`: one blur rule for every `vk-*` layer
    (ignore_alpha 0.2), slide animations for the control center, calendar
    and power menu by the bar's edge, the notifications slide in from the
    right, the volume popup fades.
  - **`Install.sh`:** installs `quickshell` instead of waybar, swaync,
    playerctl, python-gobject and gtk4-layer-shell (cava, wireplumber and
    NetworkManager stay); earlyoom never closes `qs`/`quickshell` (instead of
    waybar/swaync); the waybar/swaync color and position files are replaced by
    `quickshell/colors.json` and `quickshell/bar-position` in the files kept
    on a re-run; `bar-position.sh --files-only` is gone; `quickshell/scripts`
    is made executable instead of `swaync/scripts`.
  - Left out compared to `Desktop/`: `waybar/`, `swaync/`, the waybar and
    swaync wallust templates and `restart-waybar-swaync.sh`.
- README: the Desktop Quickshell profile in the profile table, a
  "Desktop Quickshell" section, the Quickshell row in "What's inside", its
  files in "Things to change for your setup" and the structure.

## 2026-11-08

### Changed
- **The YubiKey setup is optional, chosen at the start of the install**
  (Desktop, Asus Laptop, Steam Deck). Right after the password, `Install.sh`
  asks two questions, both defaulting to no: *Use a YubiKey for login, sudo
  and the lock screen?* and *Unlock the encrypted disk with a YubiKey at
  boot?*. The rest of the install then runs without stopping. At the end it
  runs `Post Install/yubikey-setup.sh` with only the parts you said yes to,
  or skips it (the summary then says "skipped (not chosen at the start)").
  Before, the script always ran and asked y/N at every step.
- **`yubikey-setup.sh` takes `--login` and/or `--disk`** to run only those
  parts: `--login` = registering the keys + the PAM setup (steps 1 and 2),
  `--disk` = the LUKS disk unlock (step 3). With an option, a chosen part
  starts without its "do it now?" question; the questions that show what will
  change or remove something (the PAM plan, more keys, replacing PIN keys on
  the Deck) are still asked. Without options it works as before (all steps,
  each asks first). The closing message only mentions the parts that ran.
  README updated.

### Added
- **Password field on the lock screen when it unlocks with a password**
  (all profiles). `hyprlock.conf` has no input field, because with the
  YubiKey login the lock screen only takes a key touch; without it you had to
  type your password blind. New `hypr/hyprlock-password.conf` holds the field
  (280x50, under the date, outlined in the wallust accent `$purple`, white
  text, red on a wrong password with the attempt count, "Password"
  placeholder). Desktop, Asus Laptop, Steam Deck: `Install.sh` adds
  `source = $HOME/.config/hypr/hyprlock-password.conf` to your
  `~/.config/hypr/hyprlock.conf` when you don't choose the YubiKey login
  (once, it isn't added twice), and `yubikey-setup.sh` removes that line again
  when it makes the lock screen key-only. Clean profile: `hyprlock.conf`
  always loads it (it never uses the YubiKey). The repo's `hyprlock.conf`
  in the three personal profiles is unchanged, so after an install without
  the YubiKey login your copy has one extra line.

## 2026-10-30

### Changed
- **The volume popup sits in the top left corner** (all profiles), with the
  top and the left bar alike, instead of centered under the top bar or at the
  bottom center with a side bar (`waybar/scripts/osd.py`). Its gap to the bar
  is the 14 px of the other popups (`popup_common.py`'s `GAP`): 52 px from the
  top under a top bar, 60 px from the left next to a left bar (68 px on the
  Steam Deck's wider bar), and 10 px from the screen edge along the bar, like
  the power menu. Next to a right bar (DP-2 on the desktop) it's the mirror
  image, top right, so it stays next to that bar. Also applies to the
  microphone, brightness and Caps Lock popups, which use the same window. The
  comment at the top of `bar-position.sh` is updated to match.
- **Side bars: the notification panel and popups line up with the calendar**
  (all profiles). With the bar on the left or right, the panel sat 52 px and
  the popups 46 px from the screen edge, against 60 px for the calendar, music
  popup and power menu (measured on the desktop). `waybar/scripts/bar-position.sh`
  now gives them a 14 px margin on the bar's side (`popup_common.py`'s `GAP`):
  `control-center-margin-left`/`-right` 6 -> 14, and popup margin
  `0 0 46px 14px` (left) or `0 14px 46px 0` (right). swaync counts from where
  the bar's space ends, so the same values fit every bar width: 60 px on a
  38 px bar, 68 px on the Steam Deck's 46 px bar, matching its calendar. The
  popup window stays 360 px wide, so popup cards are 14 px narrower (346 px)
  with a side bar. The top layout is unchanged.
- **The clock shows seconds** (all profiles). Top bar: `HH:MM:SS`
  (`waybar/layouts/top.jsonc`); side bars: the seconds as a third line under
  the hours and minutes (`left.jsonc`, `right.jsonc`). `modules.jsonc` sets
  the clock's `interval` to 1 second (waybar's default is 60).
- **Steam Deck: the clock sits right after the workspaces** instead of in the
  middle of the bar (`waybar/layouts/top.jsonc`, `left.jsonc`, `right.jsonc`:
  workspaces, clock, music island; the center is empty). The calendar popup
  (`waybar/scripts/calendar.py`) opens where the clock was tapped, centered on
  it and kept on the screen, like the music popup, instead of at the bar's
  center.

### Added
- **Clean profile** (`Clean/`): the desktop of this repo for anyone's
  machine, without my personal apps and settings. It's based on the Asus
  Laptop profile (any monitor, battery shown when there is one), with:
  - `Install.sh` installing only what the config uses (Hyprland and its
    tools, waybar + popups, swaync, rofi, foot, wallust, Thunar, btop,
    pavucontrol, blueman, NetworkManager, zsh, themes, cursor, fonts, Firefox
    for Super + W) plus greetd/tuigreet, earlyoom, smartd notifications and
    ufw (no extra rules). No graphics drivers: archinstall picks those.
    An existing `.zshrc` is saved as `.zshrc.bak` before it's replaced.
  - Hardware left on auto: every monitor at its preferred mode with no
    workspace pinning, the network interface, the temperature sensor (first
    thermal zone, with the Intel/AMD sensor paths in a comment), keyboard
    backlight dimming for any `*::kbd_backlight` device, US keyboard layout.
  - Left out: my apps and their launcher entries, file associations (only
    folders -> Thunar and links -> Firefox), autostart apps, Super + D
    (Discord), app-specific window rules (Moonlight, GIMP), OpenCode and its
    wallust template, EasyEffects, the `download` alias, the swaync brightness
    slider (its default device only exists on some laptops), Syncthing, the
    NAS share, the printer, my firewall rules, the `/media` folders, Secure
    Boot (off by default, `SECURE_BOOT=1` in `run-all-clean.sh` turns it on)
    and the YubiKey setup.
  - Gaming extras are the user's choice: `Install.sh` asks once at its start
    (so the rest runs unattended). Yes adds Steam, gamemode and MangoHud, and
    passes `--gaming` to `run-all-clean.sh` for the 32-bit gamemode/MangoHud,
    Proton-CachyOS, Heroic and ntsync. Run on its own, `run-all-clean.sh`
    asks too (or takes `--gaming` / `--no-gaming`; no terminal: no extras).
    The 12 GB Mesa shader cache (`env.lua`) is kept either way.
  - `Post Install/run-all-clean.sh`: CachyOS repo, kernel, boot splash,
    unified kernel images and the performance tuning, Secure Boot off.
- **`GAMING` switch in `run-all-common.sh`**: tune group C (32-bit
  gamemode/MangoHud, Proton-CachyOS, Heroic, ntsync) and its checks run only
  with `GAMING=1`, the default, so the Desktop, Laptop and Steam Deck
  profiles are unchanged.
- **Power menu popup** (all profiles): the bar's power button opens
  `waybar/scripts/power.py` instead of a plain rofi list. Same blurred glass
  as the calendar and music popups, right next to the power button (top
  right with the bar on top, the bottom corner with a side bar), sliding in
  from the bar's edge (`vk-power-top` / `-left` / `-right` in `rules.lua`).
  Rows with icons: Lock and Suspend, a divider, then Log out, Restart and
  Shut down (red icons for the last two). Log out, Restart and Shut down
  need a second click: the first turns the row red ("Click again to
  restart"), and it resets after 3 seconds. Lock goes through
  `loginctl lock-session` (hypridle's `lock_cmd`, so hyprlock never starts
  twice). A click outside, a second click on the button or Esc closes it.
- **DP-2 always has its bar on the right edge** (Desktop). The rotated
  monitor is too narrow for a top bar with the clock in the middle (the
  islands pushed it off-center), so it gets the vertical layout on its right
  edge. `waybar/config.jsonc` is now a list with one bar per monitor: DP-1
  still follows <kbd>Super</kbd> + <kbd>B</kbd> (top or left), DP-2 uses the
  new `layouts/right.jsonc` (a mirrored `left.jsonc`, layer name
  `vk-right`). The laptop and Steam Deck have one screen and keep one bar;
  they get `right.jsonc` too, unused.
  - The calendar and music popups open next to the right bar and slide in
    from the right (`vk-calendar-right` / `vk-music-right` in `rules.lua`);
    the volume popup shows at the bottom of the screen there. The popups
    find their monitor's bar edge in `config.jsonc`
    (`popup_common.bar_position`).
  - The right bar's visualizer is the left bar's mirrored: the bars grow to
    the left, away from the screen edge (`cava.sh 6 vertical flip`: the
    characters are drawn rotated 180° with Pango gravity, right-aligned).
  - Notification bell and <kbd>Super</kbd> + <kbd>N</kbd> run the new
    `waybar/scripts/notifications.sh`: swaync has one position for all
    monitors, so it first points the panel at the bell of the bar on the
    focused monitor (`bar-position.sh --swaync-only top|left|right`, then
    `swaync-client -R`; swaync reads its position each time the panel opens),
    then opens it. On DP-2 the panel opens bottom right, next to the bell.
    Notification popups use the position the panel last had.

### Removed
- `waybar/scripts/power-menu.sh`, the rofi power menu (replaced by the power
  menu popup above). The notification panel's restart / shut down buttons
  still confirm through `swaync/scripts/power.sh`.

### Fixed
- **The music island disappears when nothing is playing** (all profiles).
  It used to leave an empty glass pill: Waybar 0.15 can't hide a group whose
  modules are all hidden (its `empty` class only exists in newer versions).
  The island's glass is now drawn by its modules instead of the group
  (`waybar/style.css`): the visualizer starts the pill, the title ends it,
  and with the hover drawer open the pill runs on to the last button. With
  no player every one of them is hidden, so nothing is drawn. In the side
  bars the segments stack top to bottom, and only the top one has the
  glass's top highlight (on the others it showed as a white line between the
  visualizer and the music icon).
- **foot is blurred** (all profiles). foot asks the compositor itself what
  to blur (ext-background-effect-v1), and its own `blur` option is off by
  default; on Hyprland 0.56 that request wins over Hyprland's window blur, so
  foot was never blurred. `foot.ini` sets `blur=yes`. Its background is 80%
  solid (`alpha=0.8`, was 0.9), set in `foot.ini`, `colors-dark.ini` and the
  wallust template (so a new wallpaper keeps it).
- **`Install.sh` installs `wireplumber`** (all profiles). The volume keys'
  popup (`hypr/scripts/osd.sh`, since SwayOSD was replaced) uses its `wpctl`
  to change and read the volume, but no script installed it: it only came
  with archinstall's PipeWire audio option (which installs `wireplumber`
  with PipeWire). Nothing changes on a PipeWire system (`--needed` skips it);
  it makes sure the volume keys work on any fresh install.
- Each running visualizer (`cava.sh`) uses its own config and title files in
  `$XDG_RUNTIME_DIR` (by process ID) and removes them when it stops. Two bars
  shared one set before, so one restarting could clear the other's title for
  a moment.

## 2026-10-29

### Added
- **New bar: blurred "dynamic island" layout** (all profiles: Desktop, Asus
  Laptop, Steam Deck). Waybar is now a row of separate islands of dark,
  blurred glass with the wallpaper's accent color (wallust `color5`):
  workspaces, music, clock, CPU / temperature / RAM, tray + Bluetooth +
  network + volume (+ battery on the laptop and Deck, + the on-screen keyboard
  button on the Deck), idle inhibitor, notifications and power.
  - Workspaces are dots; the active one stretches into a pill.
  - Music island: a [cava](https://github.com/karlstav/cava) visualizer
    (`waybar/scripts/cava.sh`) next to the track title. It shows exactly while
    a player has a title (flat bars when paused or silent) and hides with the
    title. Hovering the title slides out the artist and previous /
    play-pause / next (a waybar group "drawer"). Clicking the title, artist or
    visualizer opens the music popup (below).
  - CPU usage, CPU temperature and RAM sit in one island; clicking any of them
    opens btop. Volume shows a `%`.
  - Notification bell (swaync): click opens the panel, right-click toggles do
    not disturb; unread notifications turn the bell into an accent pill.
  - Idle inhibitor is its own island, left of the bell.
  - Power button: a rofi menu (lock, suspend, log out, reboot, shut down;
    reboot and shut down still ask for confirmation via `power.sh`).
  - Text in Ubuntu and icons from Symbols Nerd Font, with icons one size
    larger than the text: the icon font's glyphs sit lower than a
    Nerd-patched text font's, so the enlarged icons line up with the numbers.
  - The config is split: `waybar/config.jsonc` only includes
    `layouts/current.jsonc` (the edge in use), `layouts/top.jsonc` /
    `layouts/left.jsonc` (sizes and one-line or stacked formats) and
    `modules.jsonc` (everything else, per profile).
- **The bar can sit on the top or the left edge**: <kbd>Super</kbd> +
  <kbd>B</kbd> (`waybar/scripts/bar-position.sh`) switches it, for an OLED
  screen. The notification panel and popups move with it (top right under the
  bell / bottom left next to it), and so do the calendar, music and volume
  popups. The chosen edge is kept when `Install.sh` runs again.
- **Calendar popup**: clicking the clock opens a calendar
  (`waybar/scripts/calendar.py`, GTK4 + gtk4-layer-shell) in the same blurred
  glass, with week numbers and today in the accent color. A click outside it,
  a second click on the clock or <kbd>Esc</kbd> closes it; it slides in and
  out from the bar's edge. Replaces waybar's hover calendar.
- **Music popup**: clicking the music island opens a popup
  (`waybar/scripts/music.py`) with the cover, title, artist, album, a progress
  bar you can drag to seek, and previous / play-pause / next. It uses
  playerctl as its own process (like the bar's music modules) and caches web
  covers in `$XDG_RUNTIME_DIR`.
- **Own volume / brightness / Caps Lock popup** (`waybar/scripts/osd.py`,
  called by `hypr/scripts/osd.sh`), replacing SwayOSD (see Removed). Same
  glass as the other popups, on the focused monitor, at the same pixel
  distance from the bar on every monitor (SwayOSD could only use one fraction
  of the screen height, so it sat much lower on the rotated, taller DP-2).
  Holding a key updates one popup. `osd.sh` now changes the levels itself
  (`wpctl`, `brightnessctl`).
- All popups share `waybar/scripts/popup_common.py`: the glass style, the
  monitor they open on, and their distance from the bar (`GAP`, read together
  with the bar's size from each profile's layout files).
- Packages: `cava`, `python-gobject`, `gtk4-layer-shell`,
  `ttf-ubuntu-font-family`, `ttf-nerd-fonts-symbols`.

### Changed
- **Side bar visualizer turned on its side** (all profiles): with the bar on
  the left, cava shows the same six bars as the top bar, rotated 90°: one bar
  per line (`▏`..`█`), growing to the right, with a little line height as the
  gap between them. It's drawn smaller there (7 px, 9 px on the Deck) so the
  six lines stay compact. `cava.sh` takes `vertical` as a second argument and
  then sends JSON, which can hold several lines (`layouts/left.jsonc`:
  `"return-type": "json"`).
- **Narrower volume popup** (all profiles): the level bar is 100 px instead of
  150 px, with less padding and spacing around the icon and percentage.
- **Blur works on swaync, and everything is blurred the same.** swaync is a
  GTK4 app, and on Hyprland 0.56 a GTK4 app tells the compositor which areas to
  blur (ext-background-effect); that replaces the layer rules, and GTK only
  marks areas whose CSS has a `backdrop-filter`. swaync's style had none, so
  it was never blurred. `swaync/style.css` now marks the panel and the
  notification popups; the popup cards themselves can't be marked (swaync
  draws them in an animated list), so the popups' scroll area is.
  - Hyprland blur (`decoration.lua`): size 2, 2 passes (smooth, lighter than
    before), with a little noise and vibrancy for a frosted look, and `xray`
    off, so blurred layers and windows show what's really behind them instead
    of only the wallpaper.
  - Layer rules (`rules.lua`): the bar is matched by its layer name
    (`vk-top` / `vk-left`: waybar uses the config's `name` as namespace).
    Blur rules hold only `blur` / `ignore_alpha`; extras (popup blur, xray,
    animations) are separate and in `pcall`, so an option Hyprland doesn't
    accept can't drop the blur. Rofi's rule is split the same way.
- **swaync restyled** to match the bar: dark glass panel, darker solid cards
  inside it (readable on any background), a "Do not disturb" switch under the
  title, "Clear all" button. The panel opens under the bell (top right) and is
  380 px wide; popups are 360 px wide. Laptop and Deck keep their brightness
  slider (and the Deck its rotate button).
- **Steam Deck**: the new bar is bigger for the touchscreen (36 px tall,
  larger text, icons and dots); it now also shows CPU, temperature and RAM.

### Removed
- **SwayOSD** (all profiles): replaced by the bar's own popup (see Added). Its
  config folder, package, autostart and wallust colors are gone. On the
  laptop, keyboard backlight changes no longer show a popup (SwayOSD showed
  those by itself).

### Fixed
- **Waybar no longer crashes when music starts** (all profiles: Desktop,
  Asus Laptop, Steam Deck). Waybar's built-in `mpris` module crashed waybar
  (segfault in libplayerctl) the first time music started playing, so the bar
  had to be restarted by hand. It's replaced by `custom/mpris`, which runs
  `playerctl --follow metadata` as its own process, so a playerctl problem
  can't take the bar down. Clicking the title toggles play/pause. Titles are
  escaped (`markup_escape`), so a title with `&` or `<` still shows, and both
  music modules restart after 5 seconds if playerctl exits
  (`restart-interval`). This replaces the `mpris` module from 2026-10-22.
- **Fresh installs no longer stop at the pacman step** (all profiles).
  `Install.sh` wrote `/etc/default/earlyoom` before installing earlyoom; that
  file belongs to the earlyoom package, so pacman refused the whole install.
  It's now written after the pacman install.
- **HDR stays on when you change the wallpaper** (Desktop). wallust rewrites
  `hypr/hyprland/border-colors.lua`, which reloads the Hyprland config, and
  the reload put DP-1 back to SDR. The HDR toggle now keeps its state in
  `$XDG_RUNTIME_DIR/hypr-dp1-hdr`; every login still starts in SDR.
- **Restarting waybar (Super + R) no longer leaves playerctl running**
  (all profiles). The music modules' `playerctl --follow` processes don't
  exit with waybar, so every restart left another set behind;
  `restart-waybar-swaync.sh` now stops them with waybar.
- **Steam Deck BIOS updates**: a prepared update that didn't install at the
  next restart was reported as "ready" forever and never tried again. The
  boot it was prepared in is now saved with it; after a restart without the
  new version it's reported as failed and prepared again. Sleep, shutdown
  and the power button are blocked while the update is written
  (`systemd-inhibit`), and the "BIOS update ready" notification says to
  connect the charger before restarting.

### Changed
- **Desktop main monitor (DP-1) runs SDR by default, with HDR when needed.**
  It runs at 280 Hz (was 165 Hz). `render.cm_auto_hdr` switches it to HDR
  by itself while a fullscreen game or video shows HDR content, and
  <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>D</kbd> switches it by hand
  (needed for HDR on YouTube in Chromium, which only offers HDR when the
  screen is already in HDR mode). DP-2 never switches to HDR. The HDR
  brightness values come from the monitor's EDID; `sdr_min_luminance = 0`
  keeps SDR blacks black while in HDR. README updated.
- **Running `Install.sh` again keeps your wallpaper and colors** (all
  profiles). The chosen wallpaper (`hypr/colors/current-wallpaper.conf`), the
  files wallust generates from it, and settings apps save themselves
  (btop, and Thunar on the Deck) are only copied when they don't exist yet.
- **Each Desktop bar shows five dots for its own monitor's workspaces**: DP-1
  shows 1, 3, 5, 7, 9 and DP-2 shows 2, 4, 6, 8, 10 (the split from the
  workspace rules in `monitors.lua`), instead of 1-5 on both bars.
- **Desktop file associations** (`mimeapps.list`) cover every file type the
  installed apps can open (about 1,100 entries, alias names included):
  - web pages and links (also XHTML and browser add-ons): LibreWolf
  - all text and code (everything the system treats as text, also shell,
    Perl, Ruby, Lua, fish scripts, CSV, JSON, XML, YAML, TOML, logs): VSCodium
  - images: Ristretto for every type it can open (its gdk-pixbuf/glycin
    loaders: also AVIF, HEIC/HEIF, JPEG XL, SVG, ICO, TGA, ...), editor
    formats (XCF, PSD, JPEG 2000, ...) in GIMP
  - RAW photos (all 30 RAW types, also Canon CR3, CR2, Nikon NEF, Sony ARW,
    DNG, Fuji RAF): RapidRAW. Its own entry has no file argument and lists no
    file types, so the new `.local/share/applications/RapidRAW.desktop`
    overrides it with `Exec=RapidRAW %f` (RapidRAW opens the file straight in
    the editor) and the RAW types; `Install.sh` copies it. darktable stays
    available under "Open with" and keeps the HDR formats (ACES, Radiance, PFM)
  - all video and audio, and playlists: VLC
  - PDF and comic books: Papers; office documents: LibreOffice (Writer, Calc,
    Impress, Draw, Math); archives and disk images: File Roller
  - 3D prints (STL, OBJ, 3MF): OrcaSlicer; CAD (STEP, IGES, FreeCAD): FreeCAD
  - Windows programs and installers: Faugus; `.jar`: Java; torrents and magnet
    links: qBittorrent; certificates and keys: the certificate viewer
  - app links (Steam, Discord, Element, Heroic, GitHub Desktop, Claude,
    nxm, ...) go to their own app; Kdenlive and Audacity projects to their apps.
- **Asus Laptop and Steam Deck get the same file associations** as the
  Desktop, built from the apps their `Install.sh` installs. RapidRAW is now
  installed there too (AUR `rapidraw-bin`), so RAW photos open in it as on
  the Desktop. Windows programs (`.exe`, `.msi`, shortcuts), Wine help files,
  BSManager and OpenDeck links have no default there, since Faugus, Wine,
  BSManager and OpenDeck are Desktop-only.
- **Helper apps are hidden from the app launcher** (all profiles). The new
  `.local/share/applications/` folder holds copies of their entries with
  `NoDisplay=true`: Qt tools (Assistant, Designer, Linguist, QDBusViewer),
  qt5ct/qt6ct, nwg-look, Breeze style settings, Blueman, pavucontrol, CUPS,
  btop, foot client/server, Flameshot, G'MIC, lstopo, qv4l2/qvidcap,
  xgps/xgpsspeed, rofi and its theme selector, Thunar's bulk rename and
  settings, thunar-volman, File Roller, Papers, Ristretto, the VSCodium URL
  handler, and LibreOffice Base, Draw, Math and the start center (the apps
  still open their files). Claude Desktop's entry keeps its login in the
  GNOME keyring (`--password-store=gnome-libsecret`), and RapidRAW's entry is
  there too. `Install.sh` copies the folder in every profile.
- **Logging in is lighter** (all profiles). `wallpaper.sh` at login only shows
  the saved wallpaper; wallust, the waybar/swaync reload and the swayosd
  restart now run only for a new wallpaper, or when a wallust template
  changed since the colors were made.
- **`Install.sh`** (all profiles):
  - asks before removing orphaned packages (it removed them without asking,
    on every run);
  - switches the login screen to greetd also when another one (e.g. sddm) is
    enabled;
  - masks power-profiles-daemon, tuned and TLP when they're installed, so they
    don't fight auto-cpufreq over the CPU settings;
  - installs `faugus-launcher`, `jdownloader2`, `auto-cpufreq`,
    `claude-desktop` and `claude-code` with pacman (they're in the CachyOS
    repo), and the AUR packages the desktop needs (wallust, the cursor theme,
    qt6ct-kde, and lisgd on the Deck) before the optional ones, so a failed
    build can't leave them out;
  - installs and enables NetworkManager (the Wi-Fi button and waybar use
    `nmcli`/`nmtui`).
- **Asus Laptop**: `upower` (critical-battery action, keyboard backlight in
  swayosd) and `intel-media-driver` (hardware video decoding) are installed;
  the disk temperature warning is at 80 °C instead of 70 °C (laptop NVMe
  drives often pass 70 °C under load); waybar's network module matches any
  Wi-Fi card (`wl*`) and the temperature module reads the CPU package sensor
  (coretemp).
- **`yubikey-setup.sh`** saves a `.bak-yubikey` copy of `/etc/pam.d/system-auth`,
  `/etc/pam.d/hyprlock`, `/etc/crypttab.initramfs` and `/etc/kernel/cmdline`
  before changing them for the first time, and keeps keys saved on more than
  one line of `u2f_keys` (older setups) instead of dropping all but the first.

## 2026-10-22

### Changed
- **Waybar music module uses the built-in `mpris` module** (all profiles:
  Desktop, Asus Laptop, Steam Deck). The
  `custom/music` module (`waybar-module-music`) is replaced by Waybar's own
  `mpris` module, which shows the track title (max 20 characters) and hides
  itself when nothing is playing. A new `custom/playpause` button to its left
  shows the pause icon while playing and the play icon while paused, and
  toggles playback on click (`playerctl --follow status` / `playerctl
  play-pause`). `style.css` styles `#mpris` and `#custom-playpause` like the
  old `#custom-music`.

### Removed
- **`waybar-module-music-git`** from the AUR packages of all profiles;
  `playerctl` is added to the Desktop and Steam Deck packages instead (the
  Asus Laptop already had it).

## 2026-10-18

### Added
- **Thunar sidebar bookmarks** (all profiles: Desktop, Asus Laptop, Steam
  Deck). After copying the configs, `Install.sh` creates
  `~/.config/gtk-3.0/bookmarks` with Documents, Downloads, Music and
  Pictures, in that order, built from `$HOME` at install time
  (`file://$HOME/<Folder>`), so it works for any username; no bookmarks file
  is kept in the repo. Missing folders are created first. An existing
  bookmarks file is kept: only missing lines are added (also lines that
  carry a label count as present), so running the script twice gives the
  same result. Failures go through `warn()`. README updated. A search of
  the repo found no other hardcoded home paths or usernames (the TrueNAS
  share `192.168.1.9:/mnt/Data/axel` is a path on the server and stays).
- **Battery on the lock screen** (Asus Laptop and Steam Deck). hyprlock shows
  the battery icon and percentage in the bottom-left corner, in the same
  color and font as the date, updated every 30 seconds. New script
  `hypr/scripts/lock-battery.sh` reads `/sys/class/power_supply/BAT*`: the
  icon follows the charge in 10% steps (same Nerd Font icons as waybar), and
  shows the charging icon (󰂄) while charging or full. Without a battery it
  shows nothing.
- **Keyboard button in the Steam Deck's waybar.** A new `custom/keyboard`
  button (󰌌) at the right end of the bar shows or hides the on-screen
  keyboard (`osk-toggle.sh`). Tap it to close the keyboard, instead of
  swiping over the keys, which typed stray letters. README updated.
- **Tailscale on the Steam Deck.** `Install.sh` installs `tailscale`, enables
  `tailscaled.service` and makes your user the Tailscale operator
  (`tailscale set --operator=$USER`), so it can be controlled without sudo.
  `hypr/hyprland/execs.lua` starts Tailscale's own tray app
  (`tailscale systray`, beta, Tailscale 1.88+) at login: log in,
  connect/disconnect and pick an exit node from its icon in waybar. The
  firewall (ufw) allows everything that comes in over the tailnet
  (`allow in on tailscale0`) and UDP 41641, so devices can connect directly
  instead of through Tailscale's relays. First login: from the tray icon, or
  `tailscale up`.
- **Steam Deck locks when it goes to sleep.** `hypr/hypridle.conf` runs
  `loginctl lock-session` before sleep (power button or the 30-minute idle
  sleep), so hyprlock is shown when the Deck wakes up. It still doesn't lock
  while only idle (the screen dims and turns off). Unlocking stays a YubiKey
  touch, the same key the Deck needs to boot. README updated.
- **Claude Desktop starts at login, in the tray** (all profiles:
  Desktop, Asus Laptop, Steam Deck). `hypr/hyprland/execs.lua` runs
  `claude-desktop --startup` when Hyprland starts. `--startup` starts the app
  without opening its window; it waits as an icon in waybar's tray, and a click
  on that icon opens it. Claude Desktop itself was already installed by
  `Install.sh` (AUR package `claude-desktop`); only the autostart is new.

### Changed
- **Claude Desktop autostart uses the GNOME keyring** (all profiles). The
  (still commented-out) line in `hypr/hyprland/execs.lua` is now
  `claude-desktop --startup --password-store=gnome-libsecret`, so the app
  keeps its login in the GNOME keyring (gnome-keyring is installed by
  `Install.sh`). With a YubiKey-only login the keyring isn't unlocked at
  login, so the app may ask for the keyring password when it starts.
- **CachyOS repos are added before your apps are installed** (all profiles),
  so a fresh install downloads and installs everything once instead of
  twice. Before, `Install.sh` installed all apps from the Arch repos and
  stage 1 of `run-all-<profile>.sh` added the CachyOS repos afterwards; the
  official CachyOS installer ends with `pacman -Syu`, which then downloaded
  and reinstalled almost every package to switch it to the CachyOS build.
  Now `Install.sh` runs the new `Post Install/cachyos-repo.sh` right after
  enabling multilib and before the big `pacman -Syu --needed`, so the
  installer only switches the base system from archinstall and your apps are
  installed as CachyOS builds straight away (AUR packages that the CachyOS
  repo also has come prebuilt from it). `Install.sh` stops if the repo setup
  fails. `cachyos-repo.sh` holds the code that was in stage 1 (download and
  run the official installer, then check the repos and the keyring); stage 1
  of `run-all-common.sh` now calls it, so when Install.sh already added the
  repos it only checks them, and run on its own it still adds them. README
  updated.
- **Claude Desktop no longer starts at login, for now** (all profiles:
  Desktop, Asus Laptop, Steam Deck). The `claude-desktop --startup` line in
  `hypr/hyprland/execs.lua` is commented out so the app can be set up first;
  remove the `-- ` in front of it to turn the autostart back on. The app is
  still installed by `Install.sh`.
- **Steam Deck: the on-screen keyboard no longer pops up by itself** in text
  fields; it's opened and closed only with the keyboard button in waybar.
  `hypr/hyprland/execs.lua` turns off squeekboard's automatic popup at login
  (`gsettings set org.gnome.desktop.a11y.applications
  screen-keyboard-enabled false`) instead of starting `osk-auto.sh`, which is
  removed: it only turned the popup off while a USB or Bluetooth keyboard was
  connected, and with the popup always off it has nothing left to do.
  `osk-toggle.sh` comments and README updated.
- **Bigger waybar on the Steam Deck**, so it's easier to tap: font 15px →
  18px, more padding inside the bar (7px → 8px) and around each module
  (5px → 7px), tray icons 14 → 17. (First tried at 20px, which was too big.)
- **Steam Deck: the swipe up from the bottom edge opens the app launcher**
  (nwg-drawer) instead of the on-screen keyboard. Swiping over the keys typed
  stray letters, and lisgd can't keep the touch away from squeekboard, so
  the keyboard is now opened and closed only with the waybar button (or
  pops up by itself in text fields). The swipe from the left edge no
  longer does anything (left free for later), so the launcher opens with
  the bottom swipe or the Super key. The unused `keyboard` action is removed from
  `hypr/scripts/touch-gestures.sh`, as is the left-edge gesture; comments in `osk-auto.sh` and
  `app-drawer.sh` and the README are updated. This replaces today's earlier
  keyboard-swipe changes.
- **Steam Deck waybar: CPU and RAM usage removed** to make room in the bigger
  bar (`cpu` and `memory` modules and their styles). btop still shows them.

### Removed
- **Unused Hyprland color file** (all profiles). `hypr/colors/colors.lua`
  defined `color0`…`color15`, `background` and `foreground` for Hyprland, but
  no setting used them (the window borders come from
  `hypr/hyprland/border-colors.lua`, which wallust writes separately). Removed
  together: the file, `require("colors/colors")` in `hypr/hyprland.lua`
  (deleting only the file made Hyprland fail with "module 'colors/colors' not
  found"), `wallust/templates/colors-lua.template` and its `colors-lua` entry
  in `wallust/wallust.toml`. Hyprland gets exactly the same settings as
  before, border colors included; the other wallust colors (hyprlock, waybar,
  swaync, SwayOSD, rofi, foot, btop, OpenCode, nwg-drawer) are unchanged.
  README updated.
- **Cleanup steps for older versions of the setup**, which a fresh install
  never needs:
  - `Post Install/run-all-common.sh`: step F, which removed `RADV_PERFTEST`
    and `MESA_NO_ERROR` from `/etc/environment` (only an older version of the
    script added them), and its unused `ENV_FILE` variable. The audio step
    is now F (was G), and its parts F.1 / F.2 (were labelled H.1 / H.2).
  - `Post Install/yubikey-setup.sh`: merging several `user:...` lines in the
    YubiKey key file into one (older setups added the 2nd key as a second
    line; the script always writes one line), and removing `pam_u2f` lines
    from `/etc/pam.d/sudo`, `greetd` and `system-login` (older setups put
    them there; the key is now added once, to `system-auth`). The check that
    those apps include `system-auth` stays.

### Fixed
- **Steam Deck: Thunar couldn't be navigated with the touchscreen.** A tap
  only selected a folder instead of opening it: Thunar opens items with a
  double-click by default, and two taps don't count as a double-click. New
  `.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml` (Steam Deck only)
  turns on Thunar's single-click mode (`misc-single-click`), so a tap opens a
  folder or file, and turns off selecting an item by hovering over it
  (`misc-single-click-timeout` = 0). To select files without opening them,
  drag a box around them from an empty spot, or use Ctrl+A. Install.sh
  copies the file with the rest of `.config`. README updated.
- **Wrong comment in the Secure Boot step** of
  `Post Install/run-all-common.sh`: it said "unfreeze and retry once", but
  the code makes the firmware's Secure Boot variables writable, enrolls once
  and makes them read-only again; there is no retry. Comment only.
