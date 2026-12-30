# Selector de fondos Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `SUPER + W` abre un carrusel para elegir el fondo (imagen, GIF o video).

**Architecture:** Un script Python lista la carpeta, crea miniaturas y guarda la elección. La configuración actual de Quickshell dibuja el fondo (capa `Background`) y el carrusel (capa `Overlay`); los widgets siguen en `Bottom`.

**Tech Stack:** Quickshell 0.3.2, QtMultimedia, Python 3 (solo biblioteca estándar), ffmpeg. Sin paquetes nuevos.

**Spec:** `~/.config/quickshell/docs/2026-12-30-selector-fondos-design.md`

## Global Constraints

- Carpeta: `~/Pictures/wallpapers`. Extensiones (sin distinguir mayúsculas): `jpg jpeg png webp` = `image`, `gif` = `gif`, `mp4 webm mkv mov` = `video`.
- Teclas: flechas izquierda/derecha giran, `Enter` aplica, `Esc` cierra.
- Videos siempre sin sonido y en bucle.
- No despertar la GPU Nvidia: Quickshell lleva el mismo `__EGL_VENDOR_LIBRARY_FILENAMES` que hyprpaper.
- `~/.config` no es un repositorio git: en vez de commits, antes de editar un archivo existente copiarlo a `<archivo>.bak-2026-12-30`.
- Todas las rutas son relativas a `~/.config/`.

## Review Focus

1. Nombres con espacios, comillas, `#` o `%`: se muestran y aplican igual que cualquier otro (Tareas 1 y 2).
2. El fondo guardado fue borrado: se usa el primero de la carpeta, sin pantalla negra (Tarea 1).
3. Carpeta vacía o inexistente: el carrusel dice "No hay fondos en ~/Pictures/wallpapers" y no falla (Tareas 1 y 3).
4. Archivo corrupto: se omite de la lista y los demás siguen (Tarea 1).
5. Conectar o desconectar el HDMI: cada monitor conectado tiene fondo (Tarea 4).

---

### Task 1: Script de fondos

**Files:**
- Create: `quickshell/scripts/wallpapers.py` (ejecutable)
- Test: `quickshell/tests/test_wallpapers.py`

**Interfaces (Produces):**
- `scan(folder: Path, cache: Path) -> list[dict]`: `{"path", "name", "kind", "thumb"}`, ordenado por nombre; `thumb` es un PNG de 480x270 generado con ffmpeg, nombrado por hash de ruta + mtime.
- `apply(path: Path, state: Path, cache: Path) -> dict`: guarda el elemento en `state` (JSON) y escribe `cache/lock.png` (primer fotograma a resolución original).
- `current(folder: Path, state: Path, cache: Path) -> dict | None`: el guardado si existe; si no, aplica y devuelve el primero; `None` si no hay ninguno.
- CLI: `wallpapers.py list | current | apply <ruta>`, JSON por stdout. Valores fijos: `~/Pictures/wallpapers`, `~/.local/state/wallpaper-picker/current.json`, `~/.cache/wallpaper-picker/`.

- [ ] **Step 1: Escribir las pruebas** con `unittest`; los archivos de ejemplo se crean con ffmpeg (`-f lavfi -i color`) en un directorio temporal.
  - `test_scan_kinds_and_order`: `b.gif`, `a.JPG`, `c.mp4`, `notas.txt` → nombres `[a.JPG, b.gif, c.mp4]`, kinds `[image, gif, video]`, cada `thumb` existe.
  - `test_scan_special_names`: `mi fondo #1 100% 'x'.png` aparece con `path` exacto.
  - `test_scan_skips_corrupt`: un `roto.png` con texto dentro no aparece; el resto sí.
  - `test_scan_missing_folder`: devuelve `[]`.
  - `test_apply_writes_state_and_lock`: `current()` devuelve el aplicado y `lock.png` existe.
  - `test_current_deleted_file_falls_back`: tras borrar el aplicado, devuelve el primero restante.
  - `test_current_empty`: `None`.
- [ ] **Step 2:** `python -m unittest discover quickshell/tests -v` → FAIL (módulo inexistente).
- [ ] **Step 3:** Implementar las firmas de arriba.
- [ ] **Step 4:** Repetir el comando → 7 pruebas OK.

### Task 2: Dibujar el fondo

**Files:**
- Create: `quickshell/wallpaper/Wallpaper.qml`, `quickshell/wallpaper/logic.js`, `systemd/user/desktop-widgets.service.d/intel-only.conf`
- Modify: `quickshell/shell.qml` (instanciar `Wallpaper {}` dentro de `ShellRoot`)
- Test: `quickshell/tests/tst_logic.qml`

**Interfaces:**
- Consumes: `wallpapers.py current`.
- Produces: `Wallpaper { property var item; function reload() }`; en `logic.js`: `fileUrl(path) -> string`, `shouldPause(onBattery: bool, fullscreen: bool) -> bool`.

- [ ] **Step 1: Pruebas:** `fileUrl("/a/mi fondo #1 100%.png") === "file:///a/mi%20fondo%20%231%20100%25.png"`; `shouldPause` es `false` solo con `(false, false)`.
- [ ] **Step 2:** `QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input quickshell/tests/tst_logic.qml` → FAIL.
- [ ] **Step 3:** Implementar. Un `PanelWindow` por `Quickshell.screens`, capa `Background`, sin input, recorte tipo "cover". `Image`, `AnimatedImage` o `MediaPlayer`+`VideoOutput` (sin `AudioOutput`) según `kind`. Pausa con `UPower.onBattery` o `hasFullscreen` del workspace activo **de ese monitor**.
- [ ] **Step 4:** Repetir las pruebas → PASS.
- [ ] **Step 5:** Crear el drop-in con la misma línea `Environment=` de `systemd/user/hyprpaper.service.d/intel-only.conf`.
- [ ] **Step 6:** `systemctl --user daemon-reload && systemctl --user disable --now hyprpaper.service && systemctl --user restart desktop-widgets.service`. Verificar: `hyprctl layers` muestra el fondo en ambos monitores, los widgets se ven encima y `quickshell log` no tiene errores. Para volver atrás: `systemctl --user enable --now hyprpaper.service`.

### Task 3: Carrusel y atajo

**Files:**
- Create: `quickshell/wallpaper/Picker.qml`
- Modify: `quickshell/shell.qml`, `quickshell/wallpaper/logic.js`, `hypr/hyprland.lua` (junto a los demás atajos, línea ~340)
- Test: `quickshell/tests/tst_logic.qml`

**Interfaces:**
- Consumes: `wallpapers.py list | apply`, `Wallpaper.reload()`, `fileUrl`.
- Produces: `IpcHandler { target: "wallpaper"; function toggle(): void }`; `step(index: int, delta: int, count: int) -> int`.

- [ ] **Step 1: Pruebas:** `step(0,-1,5) === 4`, `step(4,1,5) === 0`, `step(0,1,0) === 0`.
- [ ] **Step 2:** Ejecutar qmltestrunner → FAIL.
- [ ] **Step 3:** Implementar `step` y `Picker.qml`: ventana abajo en el monitor enfocado, capa `Overlay`, teclado exclusivo; `PathView` circular con 5 miniaturas, la central a escala 1.0 y las laterales a 0.65; animación al girar y al abrir. Abre centrado en el fondo actual y vuelve a leer la carpeta cada vez. Lista vacía: mensaje del Review Focus 3.
- [ ] **Step 4:** Añadir `hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("qs ipc call wallpaper toggle"))`.
- [ ] **Step 5:** Pruebas → PASS; `hyprctl reload && systemctl --user restart desktop-widgets.service`; `hyprctl configerrors` vacío.

### Task 4: Pantalla de bloqueo y comprobación final

**Files:**
- Modify: `hypr/hyprlock.conf:20` → `path = ~/.cache/wallpaper-picker/lock.png`

- [ ] **Step 1:** Cambiar la línea y confirmar que `lock.png` existe.
- [ ] **Step 2:** Con un GIF y un video de prueba, comprobar con el usuario: `SUPER + W`, flechas, `Enter`, `Esc`; `SUPER + L` muestra el mismo fondo; pausa al desenchufar y en pantalla completa; HDMI desconectado y reconectado; persiste tras cerrar sesión y entrar.
- [ ] **Step 3:** Borrar los archivos de prueba.
