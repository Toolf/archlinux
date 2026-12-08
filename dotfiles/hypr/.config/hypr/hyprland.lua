-- ┌──────────────────────────────────────────────────────────┐
-- │ Hyprland 0.57.2: Gruvbox Dark                            │
-- │ https://wiki.hypr.land                                   │
-- └──────────────────────────────────────────────────────────┘

-- ── Monitors ────────────────────────────────────────────────
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- ── Programs ────────────────────────────────────────────────
local terminal = "kitty"
local fileManager = "thunar"
local browser = "firefox"
local editor = "code"
local menu = [[rofi -show drun -run-command "uwsm app -- {cmd}"]]
local mod = "SUPER"

-- ── Environment ─────────────────────────────────────────────
hl.env("XCURSOR_THEME", "Bibata-Modern-Amber")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Amber")
hl.env("HYPRCURSOR_SIZE", "24")

-- ── Look and feel ───────────────────────────────────────────
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = {
                colors = { "rgba(fabd2fee)", "rgba(fe8019ee)" },
                angle = 45,
            },
            inactive_border = "rgba(504945aa)",
        },
        resize_on_border = true,
        layout = "dwindle",
    },

    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 0.94,

        shadow = {
            enabled = true,
            range = 14,
            render_power = 3,
            color = "rgba(1d2021ee)",
        },

        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            vibrancy = 0.17,
        },
    },

    dwindle = {
        pseudotile = true,
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = "rgb(1d2021)",
    },

    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
        },
    },

    animations = {
        enabled = true,
    },
})

-- ── Animations ──────────────────────────────────────────────
hl.curve("smooth", {
    type = "bezier",
    points = { { 0.05, 0.9 }, { 0.1, 1.05 } },
})

hl.curve("ease", {
    type = "bezier",
    points = { { 0.25, 0.1 }, { 0.25, 1.0 } },
})

hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "smooth" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 6, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 6, bezier = "ease" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "ease", style = "slide" })

-- ── Autostart ───────────────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("uwsm app -- waybar")
    hl.exec_cmd("uwsm app -- mako")
    hl.exec_cmd("uwsm app -- swaybg -i ~/.local/share/wallpapers/current.png -m fill")
    hl.exec_cmd("uwsm app -- hypridle")
    hl.exec_cmd("uwsm app -- nm-applet --indicator")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Amber 24")
    hl.exec_cmd("uwsm app -- awww-daemon")
    hl.exec_cmd("uwsm app -- awww img ~/.local/share/wallpapers/current.png")
end)

-- ── Keybinding helpers ──────────────────────────────────────
local function bind(key, dispatcher, flags)
    hl.bind(mod .. " + " .. key, dispatcher, flags)
end

local function dispatch(key, command, flags)
    bind(key, hl.dsp.exec_cmd("hyprctl dispatch " .. command), flags)
end

local function run(key, command, flags)
    bind(key, hl.dsp.exec_cmd(command), flags)
end

-- Applications
run("RETURN", "uwsm app -- " .. terminal)
run("SPACE", "pkill rofi || " .. menu)
run("E", "uwsm app -- " .. fileManager)
run("B", "uwsm app -- " .. browser)
run("C", "uwsm app -- " .. editor)
run("V", "cliphist list | rofi -dmenu -p Clipboard | cliphist decode | wl-copy")

-- Window management
dispatch("Q", "killactive")
dispatch("T", "togglefloating")
dispatch("F", "fullscreen 0")
dispatch("M", "fullscreen 1")
dispatch("P", "pseudo")
dispatch("S", "layoutmsg togglesplit")

-- Focus: Vim keys and arrows
dispatch("H", "movefocus l")
dispatch("L", "movefocus r")
dispatch("K", "movefocus u")
dispatch("J", "movefocus d")
dispatch("LEFT", "movefocus l")
dispatch("RIGHT", "movefocus r")
dispatch("UP", "movefocus u")
dispatch("DOWN", "movefocus d")

-- Move windows
bind("SHIFT + H", hl.dsp.window.move({ direction = "left" }))
bind("SHIFT + L", hl.dsp.window.move({ direction = "right" }))
bind("SHIFT + K", hl.dsp.window.move({ direction = "up" }))
bind("SHIFT + J", hl.dsp.window.move({ direction = "down" }))

-- Resize windows
dispatch("CTRL + H", "resizeactive -40 0")
dispatch("CTRL + L", "resizeactive 40 0")
dispatch("CTRL + K", "resizeactive 0 -40")
dispatch("CTRL + J", "resizeactive 0 40")

-- Workspaces 1-9
for i = 1, 9 do
    dispatch(tostring(i), "workspace " .. i)
    dispatch("SHIFT + " .. i, "movetoworkspace " .. i)
end
dispatch("0", "workspace 10")
dispatch("SHIFT + 0", "movetoworkspace 10")
dispatch("mouse_down", "workspace e+1")
dispatch("mouse_up", "workspace e-1")

-- Scratchpad
dispatch("GRAVE", "togglespecialworkspace scratch")
dispatch("SHIFT + GRAVE", "movetoworkspace special:scratch")

-- Mouse: Super + left drag moves, Super + right drag resizes
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshots and color picker
run("Print", [[grim - | wl-copy && notify-send "Screenshot copied"]])
run("SHIFT + S", [[grim -g "$(slurp)" - | swappy -f -]])
run("SHIFT + C", "hyprpicker -a")

-- Session
run("ESCAPE", "hyprlock")
run("SHIFT + ESCAPE", "wlogout")
run("SHIFT + R", "hyprctl reload && pkill -SIGUSR2 waybar")
run("SHIFT + M", "uwsm stop")

-- Media keys
local locked_repeat = { locked = true, repeating = true }
local locked = { locked = true }

run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", locked_repeat)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", locked_repeat)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", locked)
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", locked)
run("XF86MonBrightnessUp", "brightnessctl s 5%+", locked_repeat)
run("XF86MonBrightnessDown", "brightnessctl s 5%-", locked_repeat)
run("XF86AudioPlay", "playerctl play-pause", locked)
run("XF86AudioNext", "playerctl next", locked)
run("XF86AudioPrev", "playerctl previous", locked)
