-- Hyprland configuration (Lua), tested with Hyprland 0.57.x
-- Reference: https://wiki.hypr.land/configuring/
-- Theme colors live in noctalia.lua and are applied at the end of this file.


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@164.96",
    position = "0x0",
    scale    = "1",
    bitdepth = 10,
    cm       = "srgb",
})


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/
-- XDG_* and toolkit backends are set by Hyprland or detected automatically.
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/
-- Noctalia is the desktop shell (bar, notifications, wallpaper, lock screen,
-- polkit agent, OSDs, clipboard); nothing else needs to be autostarted.
-- https://docs.noctalia.dev/noctalia/compositor-settings/hyprland/#autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- See https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in          = 5,
        gaps_out         = 10,
        border_size      = 2,

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing    = true,

        -- Snap windows to screen edges and to each other while dragging
        snap             = {
            enabled      = true,
            respect_gaps = true,
        },

        layout           = "dwindle",
    },

    decoration = {
        rounding         = 12,
        rounding_power   = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 0.89,

        dim_inactive     = true,
        dim_strength     = 0.2,
        -- Dim the rest of the screen while the scratchpad is open
        dim_special      = 0.3,

        shadow           = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        -- Springy deformation on move/resize, kept subtle
        wobble           = {
            enabled   = true,
            intensity = 0.10,
        },

        blur             = {
            enabled  = true,
            -- false: blur samples the real content behind a window.
            -- true (Noctalia default) only blurs the wallpaper.
            xray     = false,
            size     = 5,
            passes   = 3,
            vibrancy = 0.1696,
            -- Menus and the scratchpad get the same frosted look
            popups   = true,
            special  = true,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Border colors are set by noctalia.lua (apply_theme at the end of the file).


------------------
---- ANIMATIONS ----
------------------

-- See https://wiki.hypr.land/configuring/core/animations/

-- Bezier curves
hl.curve("smoothOut", { type = "bezier", points = { { 0.36, 0 }, { 0.66, -0.56 } } })
hl.curve("smoothIn", { type = "bezier", points = { { 0.25, 1 }, { 0.5, 1.05 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("softSnap", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })

-- Windows
hl.animation({ leaf = "windows", enabled = true, speed = 3.5, bezier = "overshot", style = "popin 80%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.5, bezier = "overshot", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5, bezier = "smoothOut", style = "popin 95%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.5, bezier = "softSnap" })

-- Fade
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "smoothIn" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2, bezier = "smoothIn" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2, bezier = "smoothOut" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 2, bezier = "smoothIn" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 2, bezier = "smoothIn" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 2, bezier = "smoothIn" })
hl.animation({ leaf = "fadeDpms", enabled = true, speed = 4, bezier = "smoothIn" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 2, bezier = "softSnap" })

-- Layers
hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "smoothIn", style = "slide right" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "softSnap", style = "slide right" })

-- Workspaces
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "overshot", style = "slidefade 30%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "overshot", style = "slidefadevert 30%" })


----------------
---- LAYOUTS ----
----------------

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
        force_split = 2,
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "slave",
        mfact = 0.50,
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true, -- If true disables the random hyprland logo / anime girl background. :(
        vrr                     = 2,
        -- Honour focus requests from apps instead of dropping them
        focus_on_activate       = true,
    },
})

-- No update / donation popups
hl.config({
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})


--------------------
----  XWAYLAND  ----
--------------------

hl.config({
    xwayland = {
        force_zero_scaling  = true,
        -- Keep pixel-art X11 games crisp instead of smoothing them
        use_nearest_neighbor = true,
    },
})


----------------
----  RENDER  ----
----------------

hl.config({
    render = {
        -- 2 = auto: direct scanout only for fullscreen game content,
        -- cuts latency without breaking normal fullscreen video
        direct_scanout = 2,
    },
})


---------------
---- INPUT ----
---------------

-- The cursor theme is synced from gsettings by default (sync_gsettings_theme),
-- so GTK, Qt, XWayland and Noctalia surfaces share it. The size comes from
-- XCURSOR_SIZE and HYPRCURSOR_SIZE above.
hl.config({
    cursor = {
        hide_on_key_press = true,
    },

    input = {
        kb_layout           = "eu",
        repeat_rate         = 35,
        repeat_delay        = 200,

        follow_mouse        = 1,
        -- Dead zone in the gaps, so crossing one does not steal focus
        follow_mouse_shrink = 5,

        sensitivity         = 0, -- -1.0 - 1.0, 0 means no modification.
        accel_profile       = "flat",
    },
})


---------------------
---- KEYBINDINGS ----
---------------------

-- See https://wiki.hypr.land/configuring/core/binds/

local mainMod = "SUPER"         -- Sets "Windows" key as main modifier
local ipc     = "noctalia msg " -- Noctalia IPC helper

hl.config({
    binds = {
        -- Pressing mainMod + <workspace> twice jumps back to the previous one
        workspace_back_and_forth         = 1,
        -- Close the scratchpad when switching workspaces
        hide_special_on_workspace_change = true,
        -- Arrow keys keep working while a window is fullscreen
        movefocus_cycles_fullscreen      = true,
    },
})

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("ghostty"), { description = "Terminal" })
-- Floating scratch terminal. Ghostty ignores --class on Wayland, and with
-- single-instance enabled the new window would be created by the existing
-- process, where exec rules do not apply.
hl.bind(mainMod .. " + SHIFT + Return",
    hl.dsp.exec_cmd("ghostty --gtk-single-instance=false",
        { float = true, size = "960 540", center = true }),
    { description = "Floating terminal" })
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(ipc .. "panel-toggle session"), { description = "Session panel" })
hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.window.kill(), { description = "Kill window" })
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit(), { description = "Exit Hyprland" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("luciole"), { description = "File manager" })
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo(), { description = "Toggle pseudotile" })
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pin({ action = "toggle" }), { description = "Pin window" })
hl.bind(mainMod .. " + C", hl.dsp.window.center(), { description = "Center window" })
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"), { description = "Toggle split direction" }) -- dwindle only
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlayout"), { description = "Cycle layouts" })
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ last = true }), { description = "Focus last window" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("chromium"), { description = "Browser" })
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("chromium --incognito"), { description = "Browser (private)" })

-- Fullscreen and maximize, matching Umbriel (Mod+F / Mod+M, Mod+Ctrl+F as alias)
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "Toggle fullscreen" })
hl.bind(mainMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Toggle maximize" })
hl.bind(mainMod .. " + CTRL + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Toggle maximize" })

-- Window groups
hl.bind(mainMod .. " + G", hl.dsp.group.toggle(), { description = "Toggle group" })
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.group.next(), { description = "Next window in group" })
hl.bind("ALT + G", hl.dsp.group.prev(), { description = "Previous window in group" })

-- Noctalia IPC, see https://docs.noctalia.dev/noctalia/compositor-settings/hyprland/
-- Bare SUPER opens the launcher, like Umbriel. release = true makes it fire
-- only when SUPER was not part of a combo.
hl.bind("Super_L", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"), { release = true, description = "Launcher" })
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"), { description = "Clipboard" })
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(ipc .. "settings-toggle"), { description = "Settings" })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"), { description = "Control center" })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(ipc .. "panel-toggle wallpaper"), { description = "Wallpaper selector" })
hl.bind("ALT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold"), { description = "Window switcher" })
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold reverse"), { description = "Window switcher (reverse)" })

-- Screenshot menu (Noctalia plugin)
hl.bind("Print", hl.dsp.exec_cmd(ipc .. "panel-toggle crian/screenshot-menu:panel"), { description = "Screenshot menu" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(ipc .. "screenshot-region --annotate"), { description = "Screenshot region" })

-- Lock screen
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(ipc .. "session lock"), { description = "Lock session" })

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

-- Swap the focused window with its neighbour
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.swap({ direction = "left" }), { description = "Swap left" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }), { description = "Swap right" })
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.swap({ direction = "up" }), { description = "Swap up" })
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.swap({ direction = "down" }), { description = "Swap down" })

-- Switch workspaces with mainMod + [1-9]
-- Move active window to a workspace with mainMod + SHIFT + [1-9]
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }),
        { description = "Workspace " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }),
        { description = "Move window to workspace " .. i })
end

-- Scratchpad on SUPER+Space, like Umbriel (SUPER+S is the control center)
hl.bind(mainMod .. " + Space", hl.dsp.workspace.toggle_special("magic"), { description = "Toggle scratchpad" })
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.move({ workspace = "special:magic" }),
    { description = "Move window to scratchpad" })

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Resize mode: arrows resize the focused window, Escape leaves
hl.bind(mainMod .. " + ALT + R", hl.dsp.submap("resize"), { description = "Enter resize mode" })
hl.define_submap("resize", function()
    hl.bind("right", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true })
    hl.bind("left", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
    hl.bind("down", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true })
    hl.bind("up", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })
    hl.bind("Escape", hl.dsp.submap("reset"), { description = "Leave resize mode" })
end)

-- Media keys (volume/brightness through Noctalia for matching OSDs)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"), { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"), { locked = true, repeating = true, description = "Mute" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(ipc .. "mic-mute"), { locked = true, repeating = true, description = "Mute microphone" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"), { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"), { locked = true, repeating = true, description = "Brightness down" })

-- Media keys through Noctalia, which talks MPRIS directly (no playerctl needed)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(ipc .. "media next"), { locked = true, description = "Next track" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(ipc .. "media toggle"), { locked = true, description = "Play/pause" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(ipc .. "media toggle"), { locked = true, description = "Play/pause" })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd(ipc .. "media stop"), { locked = true, description = "Stop playback" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(ipc .. "media previous"), { locked = true, description = "Previous track" })
hl.bind("XF86AudioMedia", hl.dsp.exec_cmd(ipc .. "media toggle"), { locked = true, description = "Media key" })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/window-rules/

hl.window_rule({
    -- Ignore maximize requests from all apps.
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    -- Steam games and CS2: fullscreen, no blur, tearing, confined pointer
    name            = "steam-games-fullscreen",
    match           = { class = "^(steam_app_.*|cs2)$" },
    fullscreen      = true,
    opacity         = "1 1",
    immediate       = true,
    no_blur         = true,
    confine_pointer = true,
})

hl.window_rule({
    -- Any window reporting game content (native games, non-Steam launchers)
    name            = "game-content",
    match           = { content = "game" },
    fullscreen      = true,
    opacity         = "1 1",
    immediate       = true,
    no_blur         = true,
    confine_pointer = true,
    idle_inhibit    = "fullscreen",
})

hl.window_rule({
    -- Keep fullscreen content opaque (borderless games, fullscreen video)
    name  = "fullscreen-opaque",
    match = { fullscreen = true },
    opacity = "1 1",
})

hl.window_rule({
    name = "Steam Property Float",
    match = {
        class = "^(steam)$",
        title = "negative:^(Steam)$",
    },
    float = true,
})

hl.window_rule({
    name = "Steam Friends",
    match = { title = "Friends List" },
    float = true,
    opacity = "1 1",
    size = "800 800",
    move = "200 200",
})

hl.window_rule({
    name = "Steam Settings",
    match = { title = "Steam Settings" },
    float = true,
    opacity = "1 1",
})

hl.window_rule({
    name  = "xdg-desktop-portal-gtk-float",
    match = { class = "^(xdg-desktop-portal-gtk)$" },
    float = true,
    size = "800 600",
})

hl.window_rule({
    name  = "pavucontrol-float",
    match = { class = "^(org.pulseaudio.pavucontrol)$" },
    float = true,
    size = "1120 630",
})


--------------------
----  NOCTALIA  ----
--------------------

-- Shell integration, see https://docs.noctalia.dev/noctalia/compositor-settings/hyprland/

-- Settings window: floating, size relative to the monitor
hl.window_rule({
    name  = "noctalia-settings",
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size = "monitor_w*0.5625 monitor_h*0.85",
})

-- Noctalia animates its own surfaces; Hyprland's layer animations would
-- fight it and cause flickering.
hl.layer_rule({
    name = "noctalia-no-anim",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    no_anim = true,
})

hl.layer_rule({
    name = "noctalia-blur",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})

-- Per-workspace floating mode, see floating_workspaces.lua
require("floating_workspaces").setup(mainMod)

-- The theme must load last so it overrides the colors.
local theme = require("noctalia")
theme.apply_theme()

-- Inner glow in the theme's accent color; the alpha keeps it subtle.
hl.config({
    decoration = {
        glow = {
            enabled      = true,
            range        = 8,
            render_power = 3,
            color        = theme.colors.primary:gsub("rgb%((.-)%)", "rgba(%1aa)"),
        },
    },
})
