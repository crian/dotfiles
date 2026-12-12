-- Floating workspace mode: toggles a workspace between tiling and free
-- floating, with tags, cascade placement and persistence.
-- Loaded from hyprland.lua via require("floating_workspaces").setup(mainMod).

local M = {}

-- Per-workspace floating mode, toggled with SUPER + SHIFT + F.
-- While a workspace is in floating mode:
--   * new windows float from their first frame (temporary window rule)
--   * windows the mode floated are tagged, so leaving it tiles only those
--   * windows are placed in a cascade instead of stacking in one spot
--   * windows moved in, or coming back from fullscreen, are arranged to match
--   * floating windows are drawn opaque so overlapping stays readable
-- Modes are saved to $XDG_STATE_HOME/hypr/floating-workspaces and restored.
--
-- Adapted from the approach Omarchy uses in their workspace-modes.lua.

local FLOAT_TAG     = "floating-workspace-floated"
local WORKSPACE_TAG = "floating-workspace"
local OPENED_TAG    = "floating-workspace-opened"
local FLOAT_WIDTH   = "min(1100,monitor_w*0.64)"
local FLOAT_HEIGHT  = "min(760,monitor_h*0.68)"
local CASCADE_STEP  = 36
local CASCADE_SLOTS = 4

-- Apps that float through their own window rules keep their own size and spot.
-- Keep this in sync with the float rules further down.
local OWN_FLOAT_CLASSES =
    "negative:(?:dev\\.noctalia\\.Noctalia|org\\.pulseaudio\\.pavucontrol|xdg-desktop-portal-gtk|steam)"

local state_dir  = (os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")) .. "/hypr"
local state_file = state_dir .. "/floating-workspaces"

local floating_modes = {} -- workspace name -> true while floating
local mode_rules     = {} -- workspace name -> { HL.WindowRule, ... }
local cascade        = 0

-- Opaque windows on a floating workspace: a translucent window on top of
-- another one is hard to read, and the global opacity stays for tiled windows.
hl.window_rule({
    name    = "floating-workspace-opaque",
    match   = { tag = WORKSPACE_TAG },
    opacity = "1.0 override 1.0 override",
})

local function windows_on(name)
    local result = {}
    for _, window in ipairs(hl.get_windows()) do
        if window.workspace and window.workspace.name == name then
            result[#result + 1] = window
        end
    end
    return result
end

-- Rule tags carry a trailing "*" in the window's list; static tags do not.
local function has_tag(window, tag)
    local tags = window.tags
    if type(tags) == "string" then
        return tags == tag or tags == tag .. "*"
    end
    for _, value in ipairs(tags or {}) do
        if value == tag or value == tag .. "*" then return true end
    end
    return false
end

local function save_modes()
    os.execute('mkdir -p "' .. state_dir .. '"')
    local file = io.open(state_file, "w")
    if not file then return end
    for name in pairs(floating_modes) do file:write(name, "\n") end
    file:close()
end

local function load_modes()
    local file = io.open(state_file, "r")
    if not file then return end
    for line in file:lines() do
        local name = line:match("^%s*(.-)%s*$")
        if name ~= "" then floating_modes[name] = true end
    end
    file:close()
end

local function usable_area(window)
    local monitor = window.monitor
    if not monitor or not monitor.width then return nil end

    local width = math.floor(monitor.width / (monitor.scale or 1))
    local height = math.floor(monitor.height / (monitor.scale or 1))
    if (monitor.transform or 0) % 2 == 1 then width, height = height, width end

    local reserved = monitor.reserved or {}
    return {
        x = (monitor.x or 0) + (reserved.left or 0),
        y = (monitor.y or 0) + (reserved.top or 0),
        width = width - (reserved.left or 0) - (reserved.right or 0),
        height = height - (reserved.top or 0) - (reserved.bottom or 0),
    }
end

local function next_cascade_step()
    local step = cascade * CASCADE_STEP
    cascade = (cascade + 1) % CASCADE_SLOTS
    return step
end

local function selector(window)
    return "address:" .. window.address
end

local function set_floating(window, floating)
    hl.dispatch(hl.dsp.window.float({
        window = selector(window),
        action = floating and "set" or "unset",
    }))
end

local function set_tag(window, tag, on)
    hl.dispatch(hl.dsp.window.tag({
        window = selector(window),
        tag = (on and "+" or "-") .. tag,
    }))
end

-- Through the shell's notification daemon (Noctalia), so the message lands in
-- its history and follows Do Not Disturb.
local function notify(text)
    text = tostring(text):gsub("'", "")
    hl.exec_cmd("notify-send -a Hyprland -i view-fullscreen -t 2500 'Workspace layout' '" .. text .. "'")
end

-- Float and place a window that was tiled until now.
local function place(window)
    local area = usable_area(window)
    if not area then return end

    local width = math.min(1100, math.floor(area.width * 0.64))
    local height = math.min(760, math.floor(area.height * 0.68))
    local step = next_cascade_step()

    hl.dispatch(hl.dsp.window.resize({
        window = selector(window),
        x = width,
        y = height,
        relative = false,
    }))
    hl.dispatch(hl.dsp.window.move({
        window = selector(window),
        x = area.x + math.floor((area.width - width) / 2) + step,
        y = area.y + math.floor((area.height - height) / 2) + step,
        relative = false,
    }))
end

-- Windows opened while the mode is on float through this rule, from their first
-- frame. The same name updates the rule in place; disabling it would revert the
-- float effect on every window it already floated.
local function enable_open_rule(workspace_name)
    local step = next_cascade_step()

    mode_rules[workspace_name] = {
        hl.window_rule({
            name  = "floating-workspace-" .. workspace_name,
            match = {
                workspace = workspace_name,
                modal     = false,
                class     = OWN_FLOAT_CLASSES,
            },
            float = true,
            size  = FLOAT_WIDTH .. " " .. FLOAT_HEIGHT,
            move  = string.format("(monitor_w-(%s))/2+%d (monitor_h-(%s))/2+%d",
                FLOAT_WIDTH, step, FLOAT_HEIGHT, step),
            tag   = "+" .. OPENED_TAG,
        }),
    }
end

local function disable_open_rules(workspace_name)
    for _, rule in ipairs(mode_rules[workspace_name] or {}) do
        rule:set_enabled(false)
    end
    mode_rules[workspace_name] = {}
end

local function unclaim(window)
    set_tag(window, FLOAT_TAG, false)
    set_tag(window, WORKSPACE_TAG, false)
    if not window.pinned then set_floating(window, false) end
end

local function enter_floating_mode(workspace)
    floating_modes[workspace.name] = true
    enable_open_rule(workspace.name)

    -- Tag first: floating one member of a group floats the whole group.
    local claiming = {}
    for _, window in ipairs(hl.get_workspace_windows(workspace)) do
        if not window.floating and (window.fullscreen or 0) == 0 then
            set_tag(window, FLOAT_TAG, true)
            table.insert(claiming, window)
        else
            set_tag(window, WORKSPACE_TAG, true)
        end
    end

    for _, window in ipairs(claiming) do set_floating(window, true) end
    for _, window in ipairs(claiming) do
        set_tag(window, WORKSPACE_TAG, true)
        place(window)
    end

    save_modes()
    notify("Workspace " .. workspace.name .. " is now floating")
end

local function leave_floating_mode(workspace)
    floating_modes[workspace.name] = nil
    disable_open_rules(workspace.name)

    -- Only windows this mode floated go back to tiling; dialogs stay floating.
    for _, window in ipairs(hl.get_windows({ tag = FLOAT_TAG })) do
        if window.workspace and window.workspace.name == workspace.name then
            unclaim(window)
        end
    end

    -- Windows that floated on their own only carry the workspace tag.
    for _, window in ipairs(hl.get_windows({ tag = WORKSPACE_TAG })) do
        if window.workspace and window.workspace.name == workspace.name then
            set_tag(window, WORKSPACE_TAG, false)
        end
    end

    save_modes()
    notify("Workspace " .. workspace.name .. " is tiled again")
end


function M.setup(mainMod)
    hl.bind(mainMod .. " + SHIFT + F", function()
        local workspace = hl.get_active_workspace()
        if not workspace then return end

        -- Only regular numbered workspaces; special and named ones are left alone.
        local id = tonumber(workspace.id)
        if not id or id < 1 then return end

        if floating_modes[workspace.name] then
            leave_floating_mode(workspace)
        else
            enter_floating_mode(workspace)
        end
    end)
end

-- Bring a single window in line with the mode of the workspace it is on.
local function arrange(window, workspace_name)
    if not window then return end

    if floating_modes[workspace_name] then
        set_tag(window, WORKSPACE_TAG, true)
        if not window.floating and (window.fullscreen or 0) == 0 then
            set_tag(window, FLOAT_TAG, true)
            set_floating(window, true)
            place(window)
        end
    elseif has_tag(window, FLOAT_TAG) then
        unclaim(window)
    end
end

local function arrange_current(window)
    if not window then return end
    local current = hl.get_window(selector(window))
    if current and current.workspace then
        arrange(current, current.workspace.name)
    end
end

-- New windows: the rule floats them, and its tag tells them apart from windows
-- that float on their own (dialogs, apps with their own float rules).
hl.on("window.open", function(window)
    if not window or not window.workspace then return end

    local name = window.workspace.name
    if not floating_modes[name] then return end
    if not has_tag(window, OPENED_TAG) then return end

    set_tag(window, FLOAT_TAG, true)
    set_tag(window, WORKSPACE_TAG, true)

    -- A maximized window gives the workspace up to the newcomer.
    for _, other in ipairs(windows_on(name)) do
        if other.address ~= window.address and (other.fullscreen or 0) == 1 then
            hl.dispatch(hl.dsp.window.fullscreen({
                window = selector(other),
                mode   = "maximized",
                action = "unset",
            }))
        end
    end

    -- The next window opens one cascade step further. Deferred by a tick: the
    -- rule is still being applied to this window, and updating it now would
    -- drop the float effect for it.
    hl.timer(function() enable_open_rule(name) end, { type = "oneshot", timeout = 1 })
end)

-- Windows carried into or out of a floating workspace.
hl.on("window.move_to_workspace", function(window)
    if not window then return end
    -- The move is still being committed; changing the floating state now loses it.
    hl.timer(function() arrange_current(window) end, { type = "oneshot", timeout = 1 })
end)

-- A window leaving fullscreen is arranged once it is back.
hl.on("window.fullscreen", function(window)
    if not window then return end
    hl.timer(function() arrange_current(window) end, { type = "oneshot", timeout = 1 })
end)

-- Restore saved modes: the open rule for new windows, and existing windows
-- brought in line with the mode they are on.
load_modes()
for name in pairs(floating_modes) do
    enable_open_rule(name)

    local claiming = {}
    for _, window in ipairs(windows_on(name)) do
        if not window.floating and (window.fullscreen or 0) == 0 then
            set_tag(window, FLOAT_TAG, true)
            table.insert(claiming, window)
        else
            set_tag(window, WORKSPACE_TAG, true)
        end
    end

    for _, window in ipairs(claiming) do set_floating(window, true) end
    for _, window in ipairs(claiming) do
        set_tag(window, WORKSPACE_TAG, true)
        place(window)
    end
end

return M
