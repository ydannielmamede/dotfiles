-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki
-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")

------------------
---- MONITORS ----
------------------
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- AOC 24G30E: 1920x1080@180, 10bpc, FreeSync (vrr = 2, apenas tela cheia)
hl.monitor({
  output = "DP-1",
  mode = "1920x1080@180",
  position = "auto",
  scale = "auto",
  bitdepth = 10,
  vrr = 2,
})
---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal = "kitty"
local fileManager = "nautilus"
local ipc = "noctalia msg"
local menu = ipc .. " panel-toggle launcher"

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
  hl.exec_cmd("mqtt-ram-arch")
  -- O uwsm (hyprland-uwsm.desktop) já exporta o ambiente D-Bus/systemd e cria a sessão gráfica.
  if not os.getenv("UWSM_FINALIZE_VARNAMES") then
    hl.exec_cmd(
      "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE DBUS_SESSION_BUS_ADDRESS"
    )
    hl.exec_cmd(
      "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE DBUS_SESSION_BUS_ADDRESS"
    )
    hl.exec_cmd(
      "systemd-run --user --unit=hyprland-session --property=Type=oneshot --property=RemainAfterExit=yes --property=Wants=graphical-session.target --property=Before=graphical-session.target /usr/bin/true"
    )
  end
  -- Rede gerenciada pelo Noctalia; descomente se precisar do ícone de bandeja do NetworkManager
  -- hl.exec_cmd("nm-applet")
  -- hl.exec_cmd("qs -c noctalia-shell")
  hl.exec_cmd("noctalia --daemon")
  hl.exec_cmd(
    "sshfs dannielmamede@192.168.0.81:/home/dannielmamede/ rasp/ -o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,ConnectTimeout=5"
  )

  -- Filtro de luz azul via gammastep é iniciado sob demanda via SUPER+SHIFT+T (6500K já é o padrão neutro)
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- Adwaita is the installed XCursor theme; without this, Hyprland inherited the
-- nonexistent "default" theme and rendered no visible pointer.
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "42")
-- Keep Hyprcursor's size aligned with the XCursor fallback. No HYPRCURSOR_THEME
-- is set because Adwaita is an XCursor theme, not a Hyprcursor theme.
hl.env("HYPRCURSOR_SIZE", "42")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
  general = {
    gaps_in = 4,
    gaps_out = { top = 8, right = 8, bottom = 8, left = 8 },
    border_size = 2,

    -- col = {
    -- 	active_border = "rgb(b4befe)",
    -- 	inactive_border = "rgba(595959aa)",
    -- },

    -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
    resize_on_border = false,

    -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
    allow_tearing = true,

    layout = "dwindle",
  },
  scrolling = {

    column_width = 0.8,
    fullscreen_on_one_column = false,
    -- follow_focus = true,

    -- explicit_column_widths = 0.9,
    focus_fit_method = 1,
  },

  decoration = {
    rounding = 15,
    rounding_power = 2,

    -- Change transparency of focused and unfocused windows
    active_opacity = 1.0,
    inactive_opacity = 1.0,

    shadow = {
      enabled = true,
      range = 4,
      render_power = 3,
      color = 0xee1a1a1a,
    },

    blur = {
      enabled = true,
      size = 3,
      passes = 2,
      vibrancy = 0.1696,
      xray = true,
    },
  },

  animations = {
    enabled = true,
  },
})

-- ==========================================
-- CURVAS DE ANIMAÇÃO (Bézier)
-- Otimizadas para 180Hz: aceleração rápida e desaceleração suave
-- ==========================================
hl.curve("fluid", { type = "bezier", points = { { 0.16, 1.0 }, { 0.3, 1.0 } } })
hl.curve("snappy", { type = "bezier", points = { { 0.2, 0.95 }, { 0.1, 1.0 } } })
hl.curve("easeOutCirc", { type = "bezier", points = { { 0.0, 0.55 }, { 0.45, 1.0 } } })
hl.curve("liner", { type = "bezier", points = { { 0.0, 0.0 }, { 1.0, 1.0 } } })

-- ==========================================
-- ANIMAÇÕES
-- Estilo: Snappy & Fluido com foco em alta taxa de atualização
-- ==========================================
-- Janelas (Popin Suave)
hl.animation({ leaf = "windows", enabled = true, speed = 3.2, bezier = "fluid", style = "popin 75%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.0, bezier = "fluid", style = "popin 75%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5, bezier = "snappy", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "fluid", style = "slide" })

-- Layers / UI (Noctalia, Launcher, Notificações)
hl.animation({ leaf = "layers", enabled = true, speed = 3.0, bezier = "snappy", style = "popin 80%" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.8, bezier = "snappy", style = "popin 80%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2.2, bezier = "snappy", style = "popin 85%" })

-- Fades & Transições de Opacidade
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.5, bezier = "fluid" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.5, bezier = "snappy" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 3.0, bezier = "fluid" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 3.0, bezier = "fluid" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 3.0, bezier = "fluid" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 2.5, bezier = "snappy" })

-- Workspaces (Slide Vertical + Fade)
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.2, bezier = "fluid", style = "slidefadevert 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.2, bezier = "fluid", style = "slidefadevert 20%" })

-- Bordas
hl.animation({ leaf = "border", enabled = true, speed = 2.5, bezier = "fluid" })
hl.animation({ leaf = "borderangle", enabled = false, speed = 24.0, bezier = "liner", style = "loop" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
hl.window_rule({
  name = "no-gaps-wtv1",
  match = { float = false, workspace = "w[tv1]" },
  border_size = 0,
  rounding = 0,
})
hl.window_rule({
  name = "no-gaps-f1",
  match = { float = false, workspace = "f[1]" },
  border_size = 0,
  rounding = 0,
})

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
  dwindle = {
    preserve_split = true, -- You probably want this
    force_split = 2,
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
  master = {
    new_status = "master",
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
-- hl.config({
--   scrolling = {
--     fullscreen_on_one_column = false,
--   },
-- })

----------------
----  MISC  ----
----------------

hl.config({
  misc = {
    force_default_wallpaper = 0, -- Set to 0 or 1 to disable the anime mascot wallpapers
    disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
    disable_autoreload = true, -- Evita monitoramento contínuo em disco (use `hyprctl reload` após editar)
    vrr = 2, -- Habilita FreeSync/VRR apenas em tela cheia (evita oscilações no desktop)
  },
  -- Cursor por hardware habilita direct_scanout e evita recomposição contínua na GPU.
  -- Com vrr = 2 no desktop, reduz o risco do bug de cursor invisível em 10-bit/180 Hz (volte para 1 se ocorrer).
  cursor = {
    no_hardware_cursors = 0,
  },
  render = {
    direct_scanout = 2, -- 2 = auto (pula composição em jogos/vídeos em tela cheia)
    new_render_scheduling = true, -- Dynamic triple buffering quando a GPU aperta
  },
})

---------------
---- INPUT ----
---------------

hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "intl",
    kb_model = "",
    kb_options = "",
    kb_rules = "",
    repeat_delay = 200,
    repeat_rate = 25,

    follow_mouse = 1,

    sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

    touchpad = {
      natural_scroll = false,
    },
  },
})

hl.gesture({
  fingers = 3,
  direction = "horizontal",
  action = "workspace",
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
  name = "epic-mouse-v1",
  sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER" -- Define a tecla "Windows" como modificador principal

-- Binds Gerais e Execuções
hl.bind("F11", hl.dsp.window.fullscreen(0))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(ipc .. " settings-toggle"))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(ipc .. " panel-toggle session"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(terminal .. " -e nvim +'lua require(\"fzf-lua\").files()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("~/.local/bin/toggle-layout.sh"))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(ipc .. " theme-mode-toggle"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(terminal .. " -e openclaude"))

-- Layout e Janelas
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.layout("colresize +conf"))
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -25, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 25, y = 0, relative = true }), { repeating = true })

-- Utilitários (Wallpaper, Clipboard, Screenshot, Picker, Filtro de luz azul)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(ipc .. " panel-toggle wallpaper"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(ipc .. " panel-toggle clipboard"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("hyprpicker"))

local gammastep_night = false
hl.bind(mainMod .. " + SHIFT + T", function()
  gammastep_night = not gammastep_night
  if gammastep_night then
    hl.dispatch(hl.dsp.exec_cmd("pkill -x gammastep; gammastep -O 3500 -P -l -30:0 -m wayland"))
  else
    hl.dispatch(hl.dsp.exec_cmd("pkill -x gammastep"))
  end
end)

-- Zoom / Lupa na área do cursor
local zoom_factor = 1.0
local function set_zoom(value)
  zoom_factor = math.max(1.0, math.min(5.0, value))
  hl.config({ cursor = { zoom_factor = zoom_factor } })
end

hl.bind(mainMod .. " + equal", function()
  set_zoom(zoom_factor + 0.25)
end, { repeating = true })
hl.bind(mainMod .. " + minus", function()
  set_zoom(zoom_factor - 0.25)
end, { repeating = true })
hl.bind(mainMod .. " + BackSpace", function()
  set_zoom(1.0)
end)
hl.bind(mainMod .. " + ALT + mouse_up", function()
  set_zoom(zoom_factor + 0.25)
end)
hl.bind(mainMod .. " + ALT + mouse_down", function()
  set_zoom(zoom_factor - 0.25)
end)

-- Mover janelas com teclado (SHIFT + hjkl)
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }))

-- Mover o foco (hjkl)
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "d" }))

-- Workspaces: Trocar e Mover janelas (0-9)
for i = 1, 10 do
  local key = i % 10
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Workspace Especial (Scratchpads)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + backslash", hl.dsp.workspace.toggle_special("term"))
hl.bind(mainMod .. " + SHIFT + backslash", hl.dsp.window.move({ workspace = "special:term" }))

hl.bind(mainMod .. " + N", hl.dsp.workspace.toggle_special("notes"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.window.move({ workspace = "special:notes" }))

local special_programs = {
  ["special:term"] = { terminal, { float = true, size = { 1200, 720 } } },
  ["special:notes"] = { terminal .. " -e nvim", { float = true, size = { 1200, 720 } } },
}

hl.on("workspace.created", function(ws)
  if not ws.is_empty then
    return
  end

  local program = special_programs[ws.addressable_name]
  if not program then
    return
  end

  local cmd, rules = table.unpack(program)
  local launch_rules = {}
  for k, v in pairs(rules) do
    launch_rules[k] = v
  end
  launch_rules.workspace = ws.addressable_name .. " silent"

  hl.exec_cmd(cmd, launch_rules)
end)

-- Scroll do mouse para navegar em workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Movimentação e Redimensionamento com Mouse (bindm)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioMute",
  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioMicMute",
  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
  { locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
  -- Ignore maximize requests from all apps. You'll probably like this.
  name = "suppress-maximize-events",
  match = { class = ".*" },

  suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
  -- Fix some dragging issues with XWayland
  name = "fix-xwayland-drags",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },

  no_focus = true,
})

-- Mantém sombras apenas em janelas flutuantes (economiza renderização nas janelas tiled)
hl.window_rule({
  name = "no-shadow-tiled",
  match = { float = false },
  no_shadow = true,
})

-- Blur limpo nos overlays e painéis do Noctalia (sem vazar nas bordas transparentes)
hl.layer_rule({
  name = "noctalia-blur",
  match = {
    namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
  },
  blur = true,
  blur_popups = false,
  ignore_alpha = 0.5,
})

-- Hyprland-run windowrule
hl.window_rule({
  name = "move-hyprland-run",
  match = { class = "hyprland-run" },

  move = "20 monitor_h-120",
  float = true,
})

hl.window_rule({
  match = { class = "dev.noctalia.Noctalia" },
  float = true,
  size = { 1080, 920 },
})

-- Picture-in-Picture automático (flutuante, fixo nos workspaces, no canto inferior direito)
hl.window_rule({
  name = "picture-in-picture",
  match = {
    title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture|[Ii]magem em [Ii]magem)(.*)$]],
  },
  float = true,
  pin = true,
  keep_aspect_ratio = true,
  size = { 480, 270 },
  move = "monitor_w-window_w-20 monitor_h-window_h-20",
  no_initial_focus = true,
  suppress_event = "activate",
})

-- Regras de performance e tearing para jogos (180Hz / baixa latência)
hl.window_rule({
  name = "games-content",
  match = { content = "game" },
  immediate = true,
  no_blur = true,
  no_anim = true,
  no_shadow = true,
  idle_inhibit = "fullscreen",
})

hl.window_rule({
  name = "games-class",
  match = { class = "^(steam_app_.*|gamescope)$" },
  immediate = true,
  no_blur = true,
  no_anim = true,
  no_shadow = true,
  idle_inhibit = "fullscreen",
})

-- For Noctalia Color templates
local noctalia = require("noctalia")
noctalia.apply_theme()

-- Sobrescreve active_border com gradiente estático em 45° (borderangle desabilitado para economizar GPU)
-- (definido aqui porque noctalia.lua é gerado automaticamente pelo Noctalia)
hl.config({
  general = {
    col = {
      active_border = {
        colors = { noctalia.colors.primary, noctalia.colors.secondary },
        angle = 45,
      },
    },
  },
})
