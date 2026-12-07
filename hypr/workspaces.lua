-- Work follows the external monitor. Omarchy keeps the laptop's workspaces on
-- the laptop when a monitor is plugged in, and appends an unplugged monitor's
-- workspaces after the laptop's own, shifting their numbers. Here they move to
-- the new monitor on plug-in and come back under the same slot on unplug;
-- Omarchy's reconcile still runs afterwards and settles the rest.
local workspaces = o.workspaces
local SLOTS = workspaces.slots
local omarchy_reconcile = workspaces.reconcile

local function internal(monitor)
  return monitor.name:match("^eDP") ~= nil
end

local function block_of_id(id)
  return (id - 1) // SLOTS
end

local function block_of(monitor)
  return block_of_id(workspaces.workspace_id(monitor, 1))
end

local function windowed(workspace)
  return not workspace.special and workspace.id > 0 and (workspace.windows or 0) > 0
end

-- Give each workspace its slot in the monitor's block. An empty workspace in
-- the way steps aside to a slot nobody wants; a slot holding windows leaves the
-- workspace to Omarchy, which appends it after the monitor's own.
local function bring(ids, monitor)
  local base = block_of(monitor) * SLOTS
  local wanted = {}
  for _, id in ipairs(ids) do
    wanted[base + (id - 1) % SLOTS + 1] = true
  end

  for _, id in ipairs(ids) do
    local target = base + (id - 1) % SLOTS + 1
    local occupant = hl.get_workspace(target)
    if occupant and not windowed(occupant) then
      for free = base + SLOTS, base + 1, -1 do
        if not wanted[free] and not hl.get_workspace(free) then
          hl.dispatch(hl.dsp.workspace.change_id({ workspace = tostring(target), id = free }))
          occupant = nil
          break
        end
      end
    end

    if not occupant then
      if hl.get_workspace(id).monitor.name ~= monitor.name then
        hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(id), monitor = monitor.name }))
      end
      hl.dispatch(hl.dsp.workspace.change_id({ workspace = tostring(id), id = target }))
    end
  end
end

workspaces.reconcile = function(added, gone)
  local monitor = added and hl.get_monitor(added)

  if monitor and not internal(monitor) then
    local ids = {}
    for _, workspace in ipairs(hl.get_workspaces()) do
      if windowed(workspace) and workspace.monitor and internal(workspace.monitor)
        and block_of_id(workspace.id) == block_of(workspace.monitor) then
        ids[#ids + 1] = workspace.id
      end
    end
    bring(ids, monitor)
  elseif gone then
    -- Hyprland has already moved the unplugged monitor's workspaces somewhere.
    local owned = {}
    for _, other in ipairs(hl.get_monitors()) do
      if other.name ~= gone then
        owned[block_of(other)] = true
      end
    end

    local guests = {}
    for _, workspace in ipairs(hl.get_workspaces()) do
      if windowed(workspace) and workspace.monitor and not owned[block_of_id(workspace.id)] then
        local name = workspace.monitor.name
        guests[name] = guests[name] or {}
        table.insert(guests[name], workspace.id)
      end
    end

    for name, ids in pairs(guests) do
      bring(ids, hl.get_monitor(name))
    end
  end

  omarchy_reconcile(added, gone)
end
