-- Converted from hyprland.conf
local HOME = os.getenv("HOME")
local shaders = HOME .. "/.config/hypr/shaders/"

----------------
-- MONITORS
----------------
hl.monitor({ output = "", mode = "1920x1080@60", position = "auto", scale = 1 })

----------------
-- MY PROGRAMS
----------------
local terminal    = "kitty"
local fileManager = ".local/bin/strata"
local menu        = "rofi -show drun"

----------------
-- AUTOSTART
----------------
hl.on("hyprland.start", function()
    hl.exec_cmd([[fish -c "rfkill block bluetooth"]])
    hl.exec_cmd("copyq")
    hl.exec_cmd("wpaperd")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("/usr/lib/gsd-usb-protection")
    hl.exec_cmd("/usr/lib/gvfsd")
    hl.exec_cmd("fcitx5 -d")
end)

----------------
-- ENVIRONMENT
----------------
hl.env("HYPRSHOT_DIR", HOME .. "/Pictures/Screenshots/")
hl.env("WLR_NO_HARDWARE_CURSORS", "1")
hl.env("XCURSOR_THEME", "aosp-cursors")
hl.env("XCURSOR_SIZE", "20")
hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")

----------------
-- LOOK AND FEEL
----------------
hl.config({
    xwayland = { force_zero_scaling = true },

    general = {
        gaps_in = 0,
        gaps_out = 2,
        border_size = 0,
        col = {
            active_border = "rgba(89b4ffff)",
            inactive_border = "rgba(1e1e2eaa)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        active_opacity = 1.0,
        inactive_opacity = 0.8,
        shadow = { enabled = false, range = 4, render_power = 3, color = 0xee1a1a1a },
        blur = { enabled = false, size = 5, passes = 3, vibrancy = 0.2 },
    },

    dwindle = { preserve_split = true },
    master = { new_status = "master" },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        font_family = "Itim",
        splash_font_family = "Itim",
        vrr = 1,
    },

    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0.2,
        natural_scroll = true,
        touchpad = { natural_scroll = false },
    },
})

----------------
-- ANIMATIONS (only used if enabled = true above)
----------------
hl.config({ animations = { enabled = true } })

local function curve(name, x1, y1, x2, y2)
    hl.curve(name, { type = "bezier", points = { { x1, y1 }, { x2, y2 } } })
end

curve("durma", 1, 1, 1, 1)
curve("firlat", 0.25, 1, 0.5, 1)
curve("firlama", 0.05, 0.9, 0.1, 1.05)
curve("wind", 0.05, 0.9, 0.1, 1.0)
curve("winIn", 0.05, 0.9, 0.1, 1.01)
curve("winOut", 0.7, 0, 0.1, 1.0)
curve("linear", 0.0, 0.0, 1.0, 1.0)
curve("liner", 1, 1, 1, 1)
curve("almostLinear", 0.5, 0.5, 0.75, 1.0)

local function anim(leaf, speed, bezier, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end

anim("windows", 10, "wind", "slide")
anim("windowsIn", 4, "winIn", "slide")
anim("windowsMove", 4, "wind", "slide")
anim("layers", 20, "default", "fade") -- 20 = 2 seconds
anim("layersIn", 5, "firlat", "slide bottom")
anim("layersOut", 4, "firlat", "slide bottom")
anim("border", 1, "liner")
anim("borderangle", 60, "durma", "loop")
anim("workspaces", 5, "wind", "slide")
anim("fadeIn", 1.73, "almostLinear")
anim("fadeOut", 1.46, "almostLinear")
anim("fade", 3.03, "almostLinear")

----------------
-- KEYBINDINGS
----------------
local mod = "ALT"
local modShift = "ALT + SHIFT"
local modSuper = "ALT + SUPER"

local function run(keys, cmd, flags)
    hl.bind(keys, hl.dsp.exec_cmd(cmd), flags)
end

-- Change the screen shader ("" turns it off)
local function shader(keys, path)
    hl.bind(keys, function()
        hl.config({ decoration = { screen_shader = path } })
    end)
end

-- Windows and apps
run(mod .. " + SPACE", terminal)
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.exit())
run(mod .. " + E", fileManager)
hl.bind(mod .. " + W", hl.dsp.window.float({ action = "toggle" }))
run(mod .. " + A", menu)
run(mod .. " + F", "rofi -show recursivebrowser")
hl.bind(modShift .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + S", hl.dsp.layout("togglesplit"))
run(mod .. " + B", "firefox")
run(mod .. " + C", "code")
run(mod .. " + P", "namida")
run(modShift .. " + P", "killall namida")
run(mod .. " + D", HOME .. "/.local/bin/define")

-- Lock, bar, system
run(modSuper .. " + O", "hyprlock")
run(modShift .. " + W", "waybar")
run(modShift .. " + K", "pkill waybar") -- clashes with resize up, see below
run(modSuper .. " + S", "systemctl suspend")
run(mod .. " + O", "playerctl play-pause")
run("mouse:276", "playerctl play-pause")

-- Grayscale and night mode
shader(mod .. " + G", shaders .. "grayscale.frag")
shader(modShift .. " + G", "")
shader(mod .. " + N", shaders .. "eye_comfort.frag")
shader(modShift .. " + N", "")

-- Wallpaper
run(mod .. " + I", "hyprpaper & ~/.config/hypr/change_wallpapers.sh")
run(modShift .. " + I", "pkill hyprpaper")

-- Screenshots, clipboard, OCR
run("PRINT", "hyprshot -m output")
run("SHIFT + PRINT", [[mkdir -p ~/Pictures/Screenshots && grim -g "$(slurp)" - | tee ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy -t image/png]])
run(modShift .. " + V", [[fish -c 'set -l files; for f in ~/Pictures/Screenshots/*.png ~/Pictures/Screenshots/*.jpg; if test -e $f; set files $files $f; end; end; if test (count $files) -gt 0; set file (printf "%s\n" $files | sort -r | head -n 1); imv $file; else; notify-send "No screenshots found."; end']])
run(mod .. " + V", "copyq show")
run(modShift .. " + E", [[grim -g "$(slurp)" - | tesseract stdin stdout -l eng | wl-copy]])
run(modShift .. " + F", [[mkdir -p ~/Pictures/Screenshots && grim -g "$(slurp)" - | satty --filename - --output-filename ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png]])

-- Focus, swap, resize (h j k l)
local dirs = {
    { key = "H", dir = "left",  x = -50, y = 0 },
    { key = "L", dir = "right", x = 50,  y = 0 },
    { key = "K", dir = "up",    x = 0,   y = -50 },
    { key = "J", dir = "down",  x = 0,   y = 50 },
}

for _, d in ipairs(dirs) do
    hl.bind(mod .. " + " .. d.key, hl.dsp.focus({ direction = d.dir }))
    hl.bind(modSuper .. " + " .. d.key, hl.dsp.window.swap({ direction = d.dir }))
    hl.bind(modShift .. " + " .. d.key, hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }))
end

-- Workspaces 1 to 10 (key 0 = workspace 10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(modShift .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Drag / resize with the mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume and brightness keys
local held = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+", held)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", held)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", held)
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", held)
run("XF86MonBrightnessUp", "brightnessctl s 1%+", held)
run("XF86MonBrightnessDown", "brightnessctl s 1%-", held)

----------------
-- WINDOW RULES
----------------
hl.window_rule({
    name = "sober-keep-awake",
    match = { class = "^(org.vinegarhq.Sober)$" },
    idle_inhibit = "focus",
})
