local labs = {}
local enabled = script.active_mods["blueprint-sandboxes"] ~= nil
local mode = settings.startup["lo-sandbox-labs"].value

function labs.contains(surface)
  return enabled and surface and surface.name:match("^bpsb%-lab%-[pf]%-") ~= nil
end

-- Blueprint Sandboxes restores inventory, permissions and force on leaving
-- the lab surface. Do not replace its character or change its force here.
function labs.leave(player, previous_index)
  if player.controller_type == defines.controllers.remote then
    player.exit_remote_view()
    if not labs.contains(player.surface) then return end
    if not labs.contains(player.physical_surface) then
      player.set_controller{type=defines.controllers.remote, surface=player.physical_surface,
                            position=player.physical_position}
      return
    end
  end

  local target, position
  for _, character in pairs(player.get_associated_characters()) do
    if character.valid and not labs.contains(character.surface) then
      target, position = character.surface, character.position
      if target.index == previous_index then break end
    end
  end
  if not target and previous_index then target = game.get_surface(previous_index) end
  if not target or labs.contains(target) then target = game.get_surface("nauvis") end
  if target and not labs.contains(target) then
    player.teleport(position or player.force.get_spawn_position(target), target)
  end
end

function labs.blocked()
  return mode == "block"
end

local forbidden = {
  car = true, ["spider-vehicle"] = true,
  unit = true, ["spider-unit"] = true, ["unit-spawner"] = true,
  turret = true, ["segmented-unit"] = true
}

function labs.register_limits(allowed)
  if not enabled or mode ~= "restrict" then return end
  local events = defines.events

  -- Scripts and robot builds often have no player_index. Never attribute a
  -- shared lab's creations to an arbitrary connected player.
  local function restricted(surface, author)
    if author then return not allowed(author) end
    for _, player in pairs(game.connected_players) do
      if player.surface_index == surface.index and not allowed(player) then return true end
    end
    return false
  end

  local function remove(entity, player_index)
    if not (entity and entity.valid) then return end
    local kind = entity.type == "entity-ghost" and entity.ghost_type or entity.type
    if not forbidden[kind] or not labs.contains(entity.surface) then return end
    if entity.type == "segmented-unit" then return end -- handled as a complete unit below
    local owner = player_index and game.get_player(player_index) or entity.last_user
    if not restricted(entity.surface, owner) then return end
    if entity.type == "car" or entity.type == "spider-vehicle" then
      if entity.get_driver() or entity.get_passenger() then return end
    end
    entity.destroy{raise_destroy=true}
  end

  script.on_event({
    events.on_built_entity, events.on_robot_built_entity,
    events.script_raised_revive, events.on_entity_spawned,
    events.on_trigger_created_entity, events.on_biter_base_built
  }, function(event) remove(event.entity, event.player_index) end)
  script.on_event(events.on_segmented_unit_created, function(event)
    local unit = event.segmented_unit
    if unit.valid and labs.contains(unit.surface) and restricted(unit.surface) then
      unit.destroy{raise_destroy=true}
    end
  end)
end

return labs
