local labs = require("labs")
local events = defines.events
local unlock = "lo-sandbox-unlock"
local code = settings.startup["lo-sandbox-code"].value
local trusted = {}
for name in settings.startup["lo-sandbox-allowed"].value:gmatch("%S+") do
  trusted[name] = true
end

local function allowed(player)
  return trusted[player.name] or (storage.grants and storage.grants[player.index] == player.name)
end

local function classic()
  local level = script.level
  return level.mod_name == "base" and level.level_name == "sandbox" and not level.is_simulation
end

local pause_interval = 5 * 60

local function update_pause()
  local lock = false
  if classic() and settings.startup["lo-sandbox-pause"].value then
    for _, player in pairs(game.connected_players) do
      if not allowed(player) then lock = true; break end
    end
  end
  if lock ~= storage.watch_pause then
    storage.watch_pause = lock
    script.on_nth_tick(pause_interval, lock and update_pause or nil)
  end
  -- Do not release a pause belonging to the player or another mod.
  if lock and not game.tick_paused then
    game.tick_paused = true
    storage.paused = true
  elseif not lock and storage.paused then
    game.tick_paused = false
    storage.paused = nil
  end
end

local function enforce(player, previous_index)
  if allowed(player) or script.level.is_simulation or script.level.is_tutorial then return end
  if labs.contains(player.surface) then
    if labs.blocked() then labs.leave(player, previous_index) end
    return
  end
  if classic() then return end
  if player.controller_type == defines.controllers.editor then
    player.toggle_map_editor()
  end
  if player.cheat_mode then player.cheat_mode = false end
end

local function read_code(player)
  local value = player.mod_settings[unlock].value
  if value == "" then return end
  if value == code then storage.grants[player.index] = player.name end
  player.mod_settings[unlock] = {value=""}
end

local function configure()
  if storage.code ~= code then
    storage.code = code
    storage.grants = {}
  end
  for _, player in pairs(game.connected_players) do read_code(player) end
  for _, player in pairs(game.connected_players) do enforce(player) end
  update_pause()
end

script.on_init(configure)
script.on_load(function()
  if storage.watch_pause then script.on_nth_tick(pause_interval, update_pause) end
end)
script.on_configuration_changed(configure)
script.on_event(events.on_player_removed, function(event)
  storage.grants[event.player_index] = nil
end)

local function check_access(event)
  local player = game.get_player(event.player_index)
  if not player then return end
  read_code(player)
  enforce(player)
  update_pause()
end

script.on_event(events.on_runtime_mod_setting_changed, function(event)
  if event.setting == unlock and event.player_index then check_access(event) end
end)
script.on_event(events.on_player_joined_game, check_access)
script.on_event(events.on_player_left_game, update_pause)
script.on_event(events.on_player_changed_surface, function(event)
  local player = game.get_player(event.player_index)
  if player and labs.contains(player.surface) then enforce(player, event.surface_index) end
end)

-- Entering the map editor can pause the simulation before the next tick.
script.on_event({events.on_player_toggled_map_editor, events.on_player_cheat_mode_enabled}, function(event)
  local player = game.get_player(event.player_index)
  if player and not labs.contains(player.surface) then enforce(player) end
end)
labs.register_limits(allowed)
