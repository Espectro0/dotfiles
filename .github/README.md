# dotfiles · moka-daemon

Arch Linux + **Hyprland** (Lua config) themed with **Catppuccin Mocha** (mauve accent).
Minimal, keyboard-driven, hybrid-graphics aware (Intel iGPU + NVIDIA RTX 3050 laptop).

![Desktop](screenshots/1-desktop.png)

| Terminal + file manager | Clipboard history with image previews |
|---|---|
| ![Ghostty and Dolphin](screenshots/2-terminal-dolphin.png) | ![Clipboard picker](screenshots/3-clipboard.png) |

| Login (SDDM) |
|---|
| ![SDDM](screenshots/4-sddm.png) |

## Components

| Role | Program | Config |
|---|---|---|
| Compositor | [Hyprland](https://hypr.land) (Lua config, launched via uwsm) | `.config/hypr/hyprland.lua` |
| Bar | Waybar (Arch menu, workspaces, clock + calendar, wifi, audio, bluetooth, battery, power profile, NVIDIA status, power menu) | `.config/waybar/` |
| Launcher | hyprlauncher | `.config/hypr/hyprtoolkit.conf` |
| Terminal | Ghostty (slightly translucent, blurred by Hyprland) | `.config/ghostty/` |
| Notifications | mako | `.config/mako/config` |
| Wallpaper | hyprpaper | `.config/hypr/hyprpaper.conf` |
| Lock / idle | hyprlock + hypridle (dim → lock → screen off → suspend) | `.config/hypr/hyprlock.conf`, `hypridle.conf` |
| Clipboard | cliphist + rofi picker with thumbnails | `.config/hypr/scripts/clipboard.sh`, `.config/rofi/` |
| Screenshots | hyprshot | — |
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
| `SUPER + R` | Launcher |
| `SUPER + E` | File manager (Dolphin) |
| `SUPER + C` | Close window |
| `SUPER + V` | Toggle floating |
| `SUPER + SHIFT + V` | Clipboard history |
| `Print` | Region screenshot → clipboard |
| `SUPER + L` | Lock screen |
| `SUPER + N` | Dismiss all notifications |
| `SUPER + S` | Scratchpad workspace |
| `SUPER + 1…0` / `SUPER + SHIFT + 1…0` | Go to / move window to workspace |
| `SUPER + M` | Exit Hyprland |

## Hybrid graphics notes

- Hyprland renders on the Intel iGPU; the external HDMI port is wired to the NVIDIA GPU.
- Small always-running helpers (hyprpaper, hypridle, polkit agent, launcher) are forced onto Mesa's EGL
  (`__EGL_VENDOR_LIBRARY_FILENAMES=…/50_mesa.json`) so they never load or wake the NVIDIA driver.
- NVIDIA runtime power management (RTD3) is enabled via `modprobe.d` + `udev` rules (see `.config/system/etc/`).
  It works on `linux-lts`; the Waybar GPU module shows whether the dGPU is sleeping and who is using it.
- Games: `prime-run %command%`.
- A Lua `monitor.removed` handler in `hyprland.lua` fixes overlapping workspaces after unplugging HDMI.

## Wallpaper

The wallpaper is **not included** (it isn't mine to redistribute).
Put your own image at `~/Pictures/wallpapers/` and update the path in
`hyprpaper.conf`, `hyprlock.conf`, and the SDDM theme's `theme.conf.user` (`backgrounds/wall.jpg`).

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
```

Files under `.config/system/` must be copied to their real paths manually (with `sudo`) — review them first,
they contain machine-specific values (disk UUIDs, kernel command line).

## Credits

[Catppuccin](https://github.com/catppuccin) palette and the SDDM / GRUB / Ghostty themes (MIT).
