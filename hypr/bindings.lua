-- Personal keybindings, ported 1:1 from the pre-Quattro bindings.conf.
-- Unbind first: Omarchy 4 defaults claim most of these keys, and duplicate
-- binds on one key all fire (an exec would launch twice).
-- View current bindings: omarchy menu keybindings --print
local function rebind(keys, desc, dispatcher)
  hl.unbind(keys)
  o.bind(keys, desc, dispatcher)
end

-- Application bindings
rebind("SUPER + RETURN", "Terminal", "omarchy-launch-terminal") -- == uwsm-app -- xdg-terminal-exec --dir="$(omarchy-cmd-terminal-cwd)"
rebind("SUPER + SHIFT + RETURN", "Browser", "omarchy-launch-browser")
rebind("SUPER + SHIFT + F", "File manager", { launch = "nautilus --new-window" })
rebind("SUPER + ALT + SHIFT + F", "File manager (cwd)", 'uwsm-app -- nautilus --new-window "$(omarchy-cmd-terminal-cwd)"')
rebind("SUPER + SHIFT + B", "Browser", "omarchy-launch-browser")
rebind("SUPER + SHIFT + ALT + B", "Browser (private)", "omarchy-launch-browser --private")
-- Class is org.telegram.desktop; omarchy-launch-or-focus matches \bpattern\b
-- case-insensitively against class or title, so the bare word is enough.
rebind("SUPER + SHIFT + ALT + G", "Telegram", { launch = "Telegram", focus = "telegram" })
rebind("SUPER + CTRL + G", "Gliff", { launch = "gliff --headless", focus = "gliff" })
rebind("SUPER + SHIFT + W", "Workspace layout", "$HOME/.local/scripts/workspace-layout")
rebind("SUPER + SHIFT + P", "Tmux project", "$HOME/.local/scripts/tmux-project")
rebind("SUPER + SHIFT + M", "Next waiting Claude", "$HOME/.local/scripts/claude-next")

-- Pop-ups: each app lives in its own special workspace (apps defined in the popup script)
rebind("SUPER + SHIFT + SLASH", "Passwords", "$HOME/.local/scripts/popup 1password")
rebind("SUPER + SHIFT + L", "Discord", "$HOME/.local/scripts/popup discord")
rebind("SUPER + SHIFT + S", "Slack", "$HOME/.local/scripts/popup slack")
rebind("SUPER + SHIFT + K", "Notion", "$HOME/.local/scripts/popup notion")
rebind("SUPER + SHIFT + C", "Calendar", "$HOME/.local/scripts/popup calendar")
rebind("SUPER + SHIFT + E", "Email", "$HOME/.local/scripts/popup email")
rebind("SUPER + SHIFT + T", "Activity", "$HOME/.local/scripts/popup activity")
rebind("SUPER + SHIFT + G", "Signal", "$HOME/.local/scripts/popup signal")
rebind("SUPER + SHIFT + N", "Todo", "$HOME/.local/scripts/popup todo")
rebind("SUPER + SHIFT + D", "GitHub dashboard", "$HOME/.local/scripts/popup dash")
rebind("SUPER + SHIFT + X", "X", "$HOME/.local/scripts/popup x")

-- Web apps
rebind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai" })
rebind("SUPER + SHIFT + ALT + A", "ChatGPT", { webapp = "https://chatgpt.com" })
rebind("SUPER + SHIFT + ALT + X", "X Post", { webapp = "https://x.com/compose/post" })

-- Apps I don't use. Dropping our rebind() is not enough -- every key below is
-- also an Omarchy default (bindings/applications.lua), so the default returns
-- the moment our line goes away.
for _, keys in ipairs({
  "SUPER + SHIFT + ALT + E", -- New email (HEY)
  "SUPER + SHIFT + CTRL + G", -- Messenger (Google)
  "SUPER + SHIFT + O", -- Obsidian
}) do
  hl.unbind(keys)
end

-- Pop window out (float & pin): too easy to hit by accident, and it outlasts the tiling layout.
hl.unbind("SUPER + O")
o.bind("SUPER + P", "Float window at 70% and center / tile it again", "$HOME/.local/scripts/window-reshape")

-- Bar panels without a default letter (Omarchy only gives them SUPER+CTRL+<position>)
o.bind("SUPER + CTRL + M", "Agents (Claude usage)", "omarchy-shell shell toggle omarchy.agents")
o.bind("SUPER + CTRL + U", "Tailscale", "omarchy-shell shell toggle omarchy.tailscale")

-- Extra scratchpads, mirroring Omarchy's SUPER+S / SUPER+ALT+S pair
o.bind("SUPER + D", "Toggle scratchpad 2", hl.dsp.workspace.toggle_special("scratchpad2"))
o.bind("SUPER + ALT + D", "Move window to scratchpad 2", hl.dsp.window.move({ workspace = "special:scratchpad2", follow = false }))
o.bind("SUPER + A", "Toggle scratchpad 3", hl.dsp.workspace.toggle_special("scratchpad3"))
o.bind("SUPER + ALT + A", "Move window to scratchpad 3", hl.dsp.window.move({ workspace = "special:scratchpad3", follow = false }))

-- Keep workspace switching on CTRL+1..9 only (SUPER+1..0 freed up).
-- SUPER+SHIFT+code:* (move window to workspace) defaults are left untouched.
-- o.workspaces.focus targets the focused monitor's slot, matching those defaults.
for ws = 1, 10 do
  hl.unbind("SUPER + code:" .. (ws + 9))
end
for ws = 1, 9 do
  o.bind("CTRL + code:" .. (ws + 9), "Switch to workspace " .. ws, o.workspaces.focus(ws))
end
