-- Free Teleportation System
-- Allows players to teleport without breaking the jetpack-only flying rule

local S = minetest.get_translator("nullifier_adventure")

-- Teleportation cooldown tracking
local teleport_cooldowns = {}

-- Register teleport command
minetest.register_chatcommand("tp", {
    params = "<x> <y> <z>",
    description = "Teleport to coordinates",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        local x, y, z = string.match(param, "^(-?%d+)%s+(-?%d+)%s+(-?%d+)$")
        if not x or not y or not z then
            return false, "Invalid coordinates. Usage: /tp <x> <y> <z>"
        end
        
        x, y, z = tonumber(x), tonumber(y), tonumber(z)
        
        -- Teleport player
        player:set_pos({x = x, y = y, z = z})
        
        -- Visual effect at departure
        local old_pos = player:get_pos()
        minetest.add_particlespawner({
            amount = 50,
            time = 0.5,
            minpos = vector.subtract(old_pos, 1),
            maxpos = vector.add(old_pos, 1),
            minvel = {x = -5, y = -5, z = -5},
            maxvel = {x = 5, y = 5, z = 5},
            texture = "default_mese_crystal.png^[colorize:#00FFFF:200",
            glow = 14,
        })
        
        -- Visual effect at arrival
        minetest.add_particlespawner({
            amount = 50,
            time = 0.5,
            minpos = {x = x - 1, y = y - 1, z = z - 1},
            maxpos = {x = x + 1, y = y + 1, z = z + 1},
            minvel = {x = -5, y = -5, z = -5},
            maxvel = {x = 5, y = 5, z = 5},
            texture = "default_mese_crystal.png^[colorize:#00FFFF:200",
            glow = 14,
        })
        
        return true, "Teleported to " .. x .. ", " .. y .. ", " .. z
    end,
})

-- Teleport to player command
minetest.register_chatcommand("tpp", {
    params = "<player_name>",
    description = "Teleport to another player",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        local target = minetest.get_player_by_name(param)
        
        if not player then
            return false, "You are not online"
        end
        
        if not target then
            return false, "Player '" .. param .. "' not found"
        end
        
        if name == param then
            return false, "You cannot teleport to yourself"
        end
        
        local pos = target:get_pos()
        player:set_pos(pos)
        
        -- Effects
        minetest.add_particlespawner({
            amount = 30,
            time = 0.5,
            minpos = vector.subtract(pos, 1),
            maxpos = vector.add(pos, 1),
            texture = "default_mese_crystal.png^[colorize:#FF00FF:150",
            glow = 12,
        })
        
        return true, "Teleported to " .. param
    end,
})

-- Teleport home command
minetest.register_chatcommand("home", {
    description = "Teleport to spawn/home position",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        -- Teleport to spawn
        local spawn_pos = minetest.setting_get_pos("static_spawnpoint") or {x = 0, y = 10, z = 0}
        player:set_pos(spawn_pos)
        
        -- Effects
        minetest.add_particlespawner({
            amount = 100,
            time = 1,
            minpos = vector.subtract(spawn_pos, 2),
            maxpos = vector.add(spawn_pos, 2),
            texture = "default_mese_crystal.png^[colorize:#FFFF00:150",
            glow = 14,
        })
        
        return true, "Teleported home!"
    end,
})

-- Emergency unstuck command
minetest.register_chatcommand("unstuck", {
    description = "Teleport up to get unstuck from holes",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        local pos = player:get_pos()
        
        -- Find safe position above
        local safe_y = pos.y
        for y = pos.y + 1, pos.y + 100 do
            local check_pos = {x = pos.x, y = y, z = pos.z}
            local node = minetest.get_node(check_pos)
            local above = minetest.get_node({x = pos.x, y = y + 1, z = pos.z})
            
            if node.name == "air" and above.name == "air" then
                safe_y = y
                break
            end
        end
        
        -- Teleport to safe position
        player:set_pos({x = pos.x, y = safe_y, z = pos.z})
        
        -- Visual effect
        minetest.add_particlespawner({
            amount = 50,
            time = 0.5,
            minpos = vector.subtract(pos, 1),
            maxpos = {x = pos.x + 1, y = safe_y, z = pos.z + 1},
            minvel = {x = 0, y = 5, z = 0},
            maxvel = {x = 0, y = 10, z = 0},
            texture = "default_mese_crystal.png",
            glow = 14,
        })
        
        return true, "Teleported to safety!"
    end,
})

-- Set waypoint command
local waypoints = {}

minetest.register_chatcommand("setwp", {
    params = "<name>",
    description = "Set a waypoint at current position",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        if param == "" then
            return false, "Please provide a waypoint name"
        end
        
        local pos = player:get_pos()
        waypoints[name] = waypoints[name] or {}
        waypoints[name][param] = {
            x = math.floor(pos.x),
            y = math.floor(pos.y),
            z = math.floor(pos.z)
        }
        
        return true, "Waypoint '" .. param .. "' set at " .. 
            math.floor(pos.x) .. ", " .. math.floor(pos.y) .. ", " .. math.floor(pos.z)
    end,
})

-- Teleport to waypoint command
minetest.register_chatcommand("wp", {
    params = "<name>",
    description = "Teleport to a saved waypoint",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        if not waypoints[name] or not waypoints[name][param] then
            return false, "Waypoint '" .. param .. "' not found"
        end
        
        local pos = waypoints[name][param]
        player:set_pos(pos)
        
        -- Effect
        minetest.add_particlespawner({
            amount = 40,
            time = 0.5,
            minpos = vector.subtract(pos, 1.5),
            maxpos = vector.add(pos, 1.5),
            texture = "default_mese_crystal.png^[colorize:#00FF00:150",
            glow = 12,
        })
        
        return true, "Teleported to waypoint '" .. param .. "'"
    end,
})

-- List waypoints command
minetest.register_chatcommand("listwp", {
    description = "List all your waypoints",
    func = function(name, param)
        if not waypoints[name] then
            return true, "You have no waypoints set"
        end
        
        local list = "Your waypoints:\n"
        for wp_name, pos in pairs(waypoints[name]) do
            list = list .. "  " .. wp_name .. ": " .. 
                pos.x .. ", " .. pos.y .. ", " .. pos.z .. "\n"
        end
        
        return true, list
    end,
})

-- Random teleport command (for exploration)
minetest.register_chatcommand("rtp", {
    description = "Random teleport within 1000 blocks",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        -- Check cooldown
        local last_tp = teleport_cooldowns[name] or 0
        local current_time = minetest.get_gametime()
        if current_time - last_tp < 30 then
            return false, "Random teleport on cooldown. Wait " .. 
                math.ceil(30 - (current_time - last_tp)) .. " seconds."
        end
        
        -- Generate random position
        local pos = player:get_pos()
        local new_x = pos.x + math.random(-1000, 1000)
        local new_z = pos.z + math.random(-1000, 1000)
        local new_y = pos.y
        
        -- Find safe Y position
        for y = 200, -50, -1 do
            local check_pos = {x = new_x, y = y, z = new_z}
            local node = minetest.get_node(check_pos)
            local below = minetest.get_node({x = new_x, y = y - 1, z = new_z})
            local above = minetest.get_node({x = new_x, y = y + 1, z = new_z})
            
            if node.name == "air" and above.name == "air" and below.name ~= "air" then
                new_y = y
                break
            end
        end
        
        -- Teleport
        player:set_pos({x = new_x, y = new_y, z = new_z})
        teleport_cooldowns[name] = current_time
        
        -- Big effect for random teleport
        minetest.add_particlespawner({
            amount = 200,
            time = 2,
            minpos = {x = new_x - 3, y = new_y - 1, z = new_z - 3},
            maxpos = {x = new_x + 3, y = new_y + 3, z = new_z + 3},
            minvel = {x = -10, y = -10, z = -10},
            maxvel = {x = 10, y = 10, z = 10},
            texture = "default_mese_crystal.png^[colorize:#" .. 
                string.format("%06X", math.random(0, 0xFFFFFF)) .. ":200",
            glow = 14,
        })
        
        return true, "Randomly teleported to " .. 
            math.floor(new_x) .. ", " .. math.floor(new_y) .. ", " .. math.floor(new_z)
    end,
})

-- Teleportation stone item
minetest.register_tool("nullifier_adventure:teleport_stone", {
    description = "Teleportation Stone - Right-click to teleport forward",
    inventory_image = "default_mese_crystal.png^[colorize:#00FFFF:150",
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then
            return
        end
        
        local pos = user:get_pos()
        local dir = user:get_look_dir()
        local distance = 20
        
        -- Calculate teleport destination
        local new_pos = {
            x = pos.x + dir.x * distance,
            y = pos.y + dir.y * distance,
            z = pos.z + dir.z * distance
        }
        
        -- Check if destination is safe
        local node = minetest.get_node(new_pos)
        if node.name ~= "air" then
            -- Find nearest air space
            for d = distance, 1, -1 do
                local check_pos = {
                    x = pos.x + dir.x * d,
                    y = pos.y + dir.y * d,
                    z = pos.z + dir.z * d
                }
                if minetest.get_node(check_pos).name == "air" then
                    new_pos = check_pos
                    break
                end
            end
        end
        
        -- Teleport
        user:set_pos(new_pos)
        
        -- Effect
        minetest.add_particlespawner({
            amount = 30,
            time = 0.3,
            minpos = pos,
            maxpos = new_pos,
            texture = "default_mese_crystal.png^[colorize:#00FFFF:200",
            glow = 12,
        })
        
        -- Wear out the stone slightly
        itemstack:add_wear(65535 / 100) -- 100 uses
        return itemstack
    end,
})

-- Recipe for teleport stone
minetest.register_craft({
    output = "nullifier_adventure:teleport_stone",
    recipe = {
        {"default:mese_crystal", "default:diamond", "default:mese_crystal"},
        {"default:diamond", "default:obsidian", "default:diamond"},
        {"default:mese_crystal", "default:diamond", "default:mese_crystal"},
    }
})

-- Help command for teleportation
minetest.register_chatcommand("tphelp", {
    description = "Show teleportation commands",
    func = function(name, param)
        local help = [[
=== Teleportation Commands ===
/tp <x> <y> <z> - Teleport to coordinates
/tpp <player> - Teleport to another player
/home - Teleport to spawn point
/unstuck - Teleport up to get unstuck
/rtp - Random teleport (30s cooldown)
/setwp <name> - Set a waypoint
/wp <name> - Teleport to waypoint
/listwp - List your waypoints

Craft a Teleport Stone for portable teleportation!
]]
        return true, help
    end,
})

minetest.log("action", "[Nullifier Adventure] Free teleportation system loaded")