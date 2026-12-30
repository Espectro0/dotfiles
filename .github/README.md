# dotfiles · moka-daemon

Arch Linux + **Hyprland** (Lua config) themed with **Catppuccin Mocha** (mauve accent).
Minimal, keyboard-driven, hybrid-graphics aware (Intel iGPU + NVIDIA RTX 3050 laptop).

![Desktop](screenshots/1-desktop.png)

## Showcase

<sub>Launcher, bar panels (system, media, Wi-Fi, Bluetooth, audio, battery, GPU, recorder, power), Quickshell desktop widgets and glances.</sub>



https://github.com/user-attachments/assets/f8549729-3b36-4433-8c87-206d1d8410cf



| Terminal + file manager | Clipboard history with image previews |
|---|---|
| ![Ghostty and Dolphin](screenshots/2-terminal-dolphin.png) | ![Clipboard picker](screenshots/3-clipboard.png) |

| Wallpaper picker (`SUPER + W`) | Neovim (NvChad) |
|---|---|
| ![Wallpaper picker](screenshots/6-wallpaper-picker.png) | ![Neovim](screenshots/7-neovim.png) |

| Window switcher (`ALT + Tab`) | Keybind cheatsheet (`SUPER + H`) |
|---|---|
| ![Alt+Tab switcher with live thumbnails](screenshots/8-alt-tab.png) | ![Keybind cheatsheet](screenshots/9-keybinds.png) |

| Emoji picker (`SUPER + .`) | |
|---|---|
| ![Emoji picker](screenshots/10-emoji.png) | |

| Login (SDDM) | fastfetch |
|---|---|
| ![SDDM](screenshots/4-sddm.png) | ![fastfetch](screenshots/5-fastfetch.png) |

## Components

| Role | Program | Config |
|---|---|---|
| Compositor | [Hyprland](https://hypr.land) (Lua config, launched via uwsm) | `.config/hypr/hyprland.lua` |
| Bar | Waybar in "pills": workspaces · CPU/temp/RAM/SSD · now playing + clock · wifi/bluetooth/audio/battery · recorder/caffeine/power profile/NVIDIA · power. Every module opens a rofi panel (see below) | `.config/waybar/` |
| Panels | rofi, frosted Catppuccin panels driven by shell scripts | `.config/rofi/panel.rasi`, `.config/waybar/scripts/menus/` |
| Launcher | rofi (image on the left, search + apps on the right) | `.config/rofi/launcher.rasi` |
| Desktop widgets | [Quickshell](https://quickshell.org): weather, month calendar, GitHub activity (frosted cards on the wallpaper layer) | `.config/quickshell/` |
| System monitor | glances in a floating, blurred Ghostty window (incl. NVIDIA GPU) | `.config/glances/` |
| Screen recorder | wf-recorder (full screen or region, optional system audio) | `.config/waybar/scripts/record.sh` |
| Terminal | Ghostty (slightly translucent, blurred by Hyprland) | `.config/ghostty/` |
| System info | fastfetch with a custom PNG logo (kitty graphics protocol, works in Ghostty) and grouped, icon-keyed modules; runs on every new interactive shell (skipped inside nvim / Claude Code / subshells) | `.config/fastfetch/`, `.zshrc` |
| Notifications | mako | `.config/mako/config` |
| Wallpaper | Quickshell: images and videos, picked from a bottom carousel | `.config/quickshell/wallpaper/`, `scripts/wallpapers.py` |
| Editor | Neovim on [NvChad](https://nvchad.com): oil, flash, surround, rendered Markdown, notebooks (ipynb) | `.config/nvim/` |
| Cloud drives | rclone mounts in `~/mnt/`, as systemd user units | `.config/systemd/user/rclone-mount@.service` |
| Lock / idle | hyprlock + hypridle (dim → lock → screen off → suspend) | `.config/hypr/hyprlock.conf`, `hypridle.conf` |
| Clipboard | cliphist + rofi picker with thumbnails | `.config/hypr/scripts/clipboard.sh`, `.config/rofi/` |
| Window switcher | Quickshell: live thumbnails of every window, most recent first | `.config/quickshell/switcher/` |
| Screenshots | hyprshot, satty (annotate), hyprpicker (colors), tesseract (OCR) | `.config/hypr/scripts/atajo.sh` |
| Emoji | rofimoji | `.config/hypr/scripts/atajo.sh` |
| Battery warnings | systemd user timer, notifies at 20 % and 10 % | `.config/hypr/scripts/bateria.sh`, `.config/systemd/user/bateria.*` |
| GTK apps | adw-gtk3-dark + Catppuccin color overrides | `.config/gtk-3.0/`, `.config/gtk-4.0/` |
| Qt / KDE apps | qt6ct (Fusion) + Catppuccin KDE color scheme, Breeze Dark icons | `.config/qt6ct/`, `.config/kdeglobals`, `.local/share/color-schemes/` |
| Login | SDDM, [catppuccin/sddm](https://github.com/catppuccin/sddm) modified with a frosted-glass look | `.config/system/usr/share/sddm/themes/` |
| Boot | GRUB + [catppuccin/grub](https://github.com/catppuccin/grub), grub-btrfs (Timeshift snapshots in the menu) | `.config/system/boot/`, `.config/system/etc/default/` |
| Font | JetBrainsMono Nerd Font | — |

## Keybinds

`SUPER` is the main modifier. Keyboard layout: `latam`.

| Keys | Action |
|---|---|
| `SUPER + Q` | Terminal (Ghostty) |
| `SUPER + R` | Launcher (press again to close) |
| `SUPER + SHIFT + R` | Start / stop screen recording |
| `SUPER + E` | File manager (Dolphin) |
| `SUPER + C` | Close window |
| `SUPER + V` | Toggle floating |
| `SUPER + SHIFT + V` | Clipboard history |
| `SUPER + W` | Wallpaper picker (←/→, Enter to apply, Esc to close) |
| `Print` | Region screenshot → clipboard |
| `SUPER + L` | Lock screen |
| `SUPER + N` | Dismiss all notifications |
| `SUPER + S` | Scratchpad workspace |
| `SUPER + 1…0` / `SUPER + SHIFT + 1…0` | Go to / move window to workspace |
| `SUPER + M` | Exit Hyprland |
| `ALT + Tab` / `ALT + SHIFT + Tab` | Window switcher (release `ALT` to focus, `Esc` to cancel) |
| `SUPER + F` | Fullscreen |
| `SUPER + SHIFT + arrows` | Move window |
| `SUPER + CTRL + arrows` | Resize window |
| `SUPER + Tab` | Previous workspace |
| `SUPER + G` / `SUPER + CTRL + Tab` | Group windows as tabs / next tab |
| `SHIFT + Print` | Full screen screenshot → clipboard |
| `SUPER + SHIFT + Print` | Region screenshot → satty editor |
| `SUPER + SHIFT + C` | Color picker |
| `SUPER + SHIFT + T` | Copy text from a region (OCR, Spanish + English) |
| `SUPER + .` | Emoji picker |
| `SUPER + Escape` | Power menu |
| `SUPER + SHIFT + N` | Do not disturb |
| `SUPER + SHIFT + L` | Night light |
| `SUPER + SHIFT + B` | Hide / show the bar |
| `SUPER + H` | Keybind cheatsheet |
| NitroSense key | Cycle thermal mode (needs the `modo` helper, not included) |

Volume and brightness keys show an on-screen indicator through mako.

## Bar panels

Clicking a bar module opens a rofi panel (`.config/waybar/scripts/menus/*.sh`, shared helpers in `lib.sh`):

| Module | Panel |
|---|---|
| CPU / temp / RAM / SSD | Usage bars, temperatures, swap, load, uptime, top processes, open glances |
| Now playing | Album art, progress, shuffle / previous / play-pause / next / repeat (any MPRIS player). Scroll = next/previous, right click = play/pause |
| Wi-Fi | SSID, signal, band, local + public IP, gateway, DNS, signal sparkline, speed test, 24 h history, network picker |
| Bluetooth | Devices with battery, connect / disconnect / pair, scan, forget, power |
| Audio | Output + mic volume, mute, choose output / input device, mixer |
| Battery | Charge, time left, power draw, health, cycles, power profile |
| NVIDIA | State, temperature, usage, VRAM, power, monitors and apps keeping it awake (never wakes the dGPU) |
| Record | Full screen / region, with or without system audio → `~/Videos/Recordings` |
| Power | Lock, sleep, log out, reboot, shut down |

Data kept by the Wi-Fi panel (signal log every minute, speed tests) lives in `~/.local/share/netstats/`.
The speed test uses Cloudflare's endpoints with `curl` (no extra packages).

## Desktop widgets (Quickshell)

`.config/quickshell/shell.qml`, started by the user service `desktop-widgets.service`.
Weather top-left, calendar top-right, GitHub bottom-left; on every monitor,
below windows and click-through. Hyprland blurs the cards (layer rule `desktop-widgets`).

Setup on a new machine:

- **Weather** (`scripts/weather.py`, [Open-Meteo](https://open-meteo.com), no API key): the location is detected
  from your IP. To pin a city, set `CITY = "Your City"` at the top of the script.
- **GitHub** (`scripts/github.py`) reads your own account through the GitHub CLI, so log in once:
  `gh auth login`. Without it the widget stays hidden.
- Restart after editing: `systemctl --user restart desktop-widgets`.

## Hybrid graphics notes

- Hyprland renders on the Intel iGPU; the external HDMI port is wired to the NVIDIA GPU.
- Small always-running helpers (desktop widgets and wallpaper, hypridle, polkit agent, launcher) are forced onto Mesa's EGL
  (`__EGL_VENDOR_LIBRARY_FILENAMES=…/50_mesa.json`) so they never load or wake the NVIDIA driver.
- NVIDIA runtime power management (RTD3) is enabled via `modprobe.d` + `udev` rules (see `.config/system/etc/`).
  It works on `linux-lts`; the Waybar GPU module shows whether the dGPU is sleeping and who is using it.
- Games: `prime-run %command%`.
- A Lua `monitor.removed` handler in `hyprland.lua` fixes overlapping workspaces after unplugging HDMI.

## Wallpaper

Wallpapers are **not included** (they aren't mine to redistribute).
Put images or videos (e.g. `.jpg`, `.png`, `.mp4`) in `~/Pictures/wallpapers/` and press `SUPER + W`.

- The choice also updates the lock screen (`~/.cache/wallpaper-picker/lock.png`), so pick one right after installing.
- Videos pause on battery and behind fullscreen windows.
- Needs `ffmpeg` and `qt6-multimedia`.
- The SDDM background is set apart, in the theme's `theme.conf.user` (`backgrounds/wall.jpg`).

The launcher's side image is a square crop of the wallpaper kept in `~/.cache/rofi/launcher.jpg`:

```sh
mkdir -p ~/.cache/rofi
magick ~/Pictures/wallpapers/your-wallpaper.jpg -gravity center -crop 1:1 +repage -resize 600x600 ~/.cache/rofi/launcher.jpg
```

## Layout of this repo

It's a **bare git repository** whose work tree is `$HOME`, so files live in their real locations (no symlinks).

| Path | Contents |
|---|---|
| `.config/…`, `.local/share/…`, `.zshrc` | User configuration |
| `.config/system/` | **Reference copies** of system files (`/etc`, `/boot`, `/usr/share`) and package lists |

```sh
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot status
dot add -u && dot commit -m "message" && dot push
```

## Restore on a fresh install

```sh
git clone --bare https://github.com/Espectro0/dotfiles.git $HOME/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot checkout              # if it complains about existing files, move them away and retry
dot config status.showUntrackedFiles no
sudo pacman -S --needed - < ~/.config/system/pkglist-repo.txt
yay -S --needed - < ~/.config/system/pkglist-aur.txt
sudo pacman -S --needed ffmpeg qt6-multimedia           # wallpaper picker
systemctl --user daemon-reload
systemctl --user enable --now waybar desktop-widgets   # bar + widgets and wallpaper
systemctl --user enable --now bateria.timer            # low battery warnings
gh auth login                                          # for the GitHub widget
```

Files under `.config/system/` must be copied to their real paths manually (with `sudo`) — review them first,
they contain machine-specific values (disk UUIDs, kernel command line).

## Credits

[Catppuccin](https://github.com/catppuccin) palette and the SDDM / GRUB / Ghostty themes (MIT).
