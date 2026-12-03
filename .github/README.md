# dotfiles — moka-daemon

Arch Linux + Hyprland (Lua config) · Catppuccin Mocha (mauve) · Acer Nitro ANV15-51 (Intel iGPU + RTX 3050)

## Contenido
| Ruta | Qué es |
|---|---|
| `.config/hypr/` | Hyprland (`hyprland.lua`), hyprlock, hypridle, hyprpaper, hyprtoolkit (tema de hyprlauncher), scripts |
| `.config/waybar/` | Barra: config, estilo, menús (apps, power, calendario), script de GPU |
| `.config/mako/` | Notificaciones |
| `.config/ghostty/` | Terminal |
| `.config/rofi/` | Tema del selector del portapapeles |
| `.config/qt6ct/`, `.config/kdeglobals`, `.local/share/color-schemes/` | Tema Qt/KDE (Dolphin) |
| `.config/gtk-3.0/`, `.config/gtk-4.0/` | Colores GTK |
| `.config/uwsm/env` | Variables de la sesión |
| `.config/systemd/user/` | cliphist + drop-ins para forzar la Intel |
| `.config/system/` | **Copias** de archivos de sistema (`/etc`, `/boot`, `/usr/share`) y lista de paquetes |

## Uso (repo bare)
```sh
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot status
dot add ~/.config/waybar
dot commit -m "mensaje"
dot push
```

## Restaurar en una instalación nueva
```sh
git clone --bare https://github.com/Espectro0/dotfiles.git $HOME/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot checkout            # si avisa de archivos existentes, muévelos y repite
dot config status.showUntrackedFiles no
sudo pacman -S --needed - < ~/.config/system/pkglist-repo.txt
```
Los archivos de `.config/system/` se copian a mano a su ruta real (con `sudo`), revisándolos antes.
