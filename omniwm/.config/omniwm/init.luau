-- Ported from ~/.config/aerospace/aerospace.toml.
-- Plain one-key-per-action shortcuts live in settings.luau (hotkeys);
-- this file holds what Settings can't express: binding modes and scripted keys.
local wm = omniwm
local MEH = "Control+Option+Shift+"

-- AeroSpace: ctrl-shift-alt-comma = 'layout accordion horizontal vertical'
-- Closest match is a tabbed column (Niri workspaces only). Option+T keeps working too.
wm.keymap.set(MEH .. "Comma", wm.cmd.toggleColumnTabbed())

-- AeroSpace: ctrl-shift-alt-cmd-tab = 'move-workspace-to-monitor --wrap-around next'
-- Moves the active workspace to the other display (ordered left to right, wrapping).
wm.keymap.set("Hyper+Tab", function(ctx: ConfigContext)
    local monitors, workspaces = ctx.monitors, ctx.workspaces
    if not monitors or #monitors < 2 or not workspaces or not ctx.workspace then return end

    local currentId: string? = nil
    for _, row in workspaces do
        if row.name == ctx.workspace then
            currentId = row.monitor
            break
        end
    end
    if not currentId then return end

    local ordered = table.clone(monitors)
    table.sort(ordered, function(a, b)
        return (if a.frame then a.frame.x else 0) < (if b.frame then b.frame.x else 0)
    end)
    for index, monitor in ordered do
        if monitor.id == currentId then
            local direction = if index == #ordered then "left" else "right"
            wm.dispatch("workspace", "move-to-monitor", ctx.workspace, direction, { force = true })
            return
        end
    end
end, { reads = { "monitors", "workspaces", "frames" }, label = "Move Workspace to Next Monitor" })

-- [mode.resize.binding] ------------------------------------------------------
-- Enter with Meh+R, leave with Return or Escape.
wm.keymap.set(MEH .. "R", wm.keymap.mode("resize"))

local function resizeKey(key: string, axis: "horizontal" | "vertical", operation: "grow" | "shrink", change: string)
    wm.keymap.set(key, function(ctx: ConfigContext)
        if ctx.layout == "dwindle" then
            wm.dispatch(wm.cmd.resize(axis, operation))
        elseif axis == "horizontal" then
            wm.dispatch(wm.cmd.setContainerPrimarySpan(change))
        else
            wm.dispatch(wm.cmd.setWindowSecondarySpan(change))
        end
    end, { mode = "resize", repeatWhileHeld = true, label = `{operation} {axis}` })
end
resizeKey("H", "horizontal", "shrink", "-5%") -- resize width -50
resizeKey("L", "horizontal", "grow", "+5%") -- resize width +50
resizeKey("J", "vertical", "grow", "+5%") -- resize height +50
resizeKey("K", "vertical", "shrink", "-5%") -- resize height -50

local function smartResizeKey(key: string, operation: "grow" | "shrink", change: string)
    wm.keymap.set(key, function(ctx: ConfigContext)
        if ctx.layout == "dwindle" then
            wm.dispatch(wm.cmd.resizeFocused(operation))
        else
            wm.dispatch(wm.cmd.setContainerPrimarySpan(change))
        end
    end, { mode = "resize", repeatWhileHeld = true, label = `{operation} window` })
end
smartResizeKey("Minus", "shrink", "-5%") -- resize smart -50
smartResizeKey("Equal", "grow", "+5%") -- resize smart +50

wm.keymap.set("B", wm.cmd.balanceSizes(), { mode = "resize" })
wm.keymap.set("Return", wm.cmd.exitKeyboardMode(), { mode = "resize" })

-- [mode.service.binding] -----------------------------------------------------
-- Enter with Meh+Semicolon. One-shot: every key runs once and returns to normal,
-- like AeroSpace's [..., 'mode main']. Escape leaves without doing anything
-- (OmniWM reloads its config on save, so there is no reload-config to bind).
wm.keymap.set(MEH .. "Semicolon", wm.keymap.mode("service", { oneShot = true }))

-- r = flatten-workspace-tree (reset layout); balancing sizes is the nearest reset.
wm.keymap.set("R", wm.cmd.balanceSizes(), { mode = "service", label = "Reset layout" })
-- f = layout floating tiling
wm.keymap.set("F", wm.cmd.toggleFocusedWindowFloating(), { mode = "service" })
-- ctrl-shift-alt-h/l = join-with left/right: pull the window into the neighbouring
-- column, or push it out into its own (Niri). join-with up/down has no counterpart.
wm.keymap.set(MEH .. "H", wm.cmd.consumeOrExpelWindowLeft(), { mode = "service" })
wm.keymap.set(MEH .. "L", wm.cmd.consumeOrExpelWindowRight(), { mode = "service" })
-- backspace = close-all-windows-but-current
wm.keymap.set("Delete", function(ctx: ConfigContext)
    local windows = ctx.workspaceWindows
    if not windows or not ctx.windowId then return end
    for _, window in windows do
        if window.id ~= ctx.windowId and not window.scratchpad then
            wm.dispatch("window", "close", window.id)
        end
    end
end, { mode = "service", reads = { "workspaceWindows", "details" }, label = "Close all windows but current" })
