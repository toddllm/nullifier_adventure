-- Epic Nullifier Battle System
local S = minetest.get_translator("nullifier_adventure")

-- Register the epic battle command
minetest.register_chatcommand("start_nullifier_battle", {
    params = "",
    description = "Start the epic Nullifier battle with all characters",
    privs = {server = true},
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        -- Check if battle already started
        if nullifier_adventure.nullifier_spawned then
            return false, "The Nullifier battle has already begun!"
        end
        
        -- Spawn the enhanced Nullifier
        nullifier_adventure.spawn_nullifier_enhanced()
        
        -- Wait a moment then spawn allies
        minetest.after(2, function()
            -- Spawn Arixous as an ally
            nullifier_adventure.spawn_arixous()
            
            -- Spawn Arciledeus 
            nullifier_adventure.spawn_arciledeus()
            
            -- Epic announcement
            minetest.chat_send_all("===============================================")
            minetest.chat_send_all("THE FINAL BATTLE HAS BEGUN!")
            minetest.chat_send_all("Arixous and Arciledeus have joined the fight!")
            minetest.chat_send_all("Remember: Only by destroying all Command Blocks")
            minetest.chat_send_all("can the Nullifier be made vulnerable!")
            minetest.chat_send_all("===============================================")
            
            -- Give all players initial supplies
            local players = minetest.get_connected_players()
            for _, p in ipairs(players) do
                local inv = p:get_inventory()
                
                -- Emergency cake supply for Arciledeus
                inv:add_item("main", "farming:bread 10")
                
                -- Healing items
                inv:add_item("main", "default:apple 20")
                
                -- Tools for destroying command blocks
                inv:add_item("main", "default:pick_diamond")
                
                -- Building blocks for defense
                inv:add_item("main", "default:obsidian 64")
            end
            
            minetest.chat_send_all("Emergency supplies distributed to all players!")
        end)
        
        -- Create epic battle arena
        local pos = player:get_pos()
        create_battle_arena(pos)
        
        return true, "The Nullifier battle has begun! Prepare for the ultimate challenge!"
    end,
})

-- Create battle arena
function create_battle_arena(center_pos)
    local arena_size = 100
    local wall_height = 20
    
    -- Create floor
    for x = -arena_size, arena_size, 5 do
        for z = -arena_size, arena_size, 5 do
            local pos = {
                x = center_pos.x + x,
                y = center_pos.y - 5,
                z = center_pos.z + z
            }
            minetest.set_node(pos, {name = "default:obsidian"})
        end
    end
    
    -- Create walls
    for i = -arena_size, arena_size, 5 do
        for y = 0, wall_height do
            -- North wall
            minetest.set_node({
                x = center_pos.x + i,
                y = center_pos.y + y,
                z = center_pos.z - arena_size
            }, {name = "default:obsidian_glass"})
            
            -- South wall
            minetest.set_node({
                x = center_pos.x + i,
                y = center_pos.y + y,
                z = center_pos.z + arena_size
            }, {name = "default:obsidian_glass"})
            
            -- East wall
            minetest.set_node({
                x = center_pos.x + arena_size,
                y = center_pos.y + y,
                z = center_pos.z + i
            }, {name = "default:obsidian_glass"})
            
            -- West wall
            minetest.set_node({
                x = center_pos.x - arena_size,
                y = center_pos.y + y,
                z = center_pos.z + i
            }, {name = "default:obsidian_glass"})
        end
    end
    
    -- Add lighting
    for x = -arena_size, arena_size, 20 do
        for z = -arena_size, arena_size, 20 do
            minetest.set_node({
                x = center_pos.x + x,
                y = center_pos.y + wall_height - 1,
                z = center_pos.z + z
            }, {name = "default:meselamp"})
        end
    end
end

-- Quick spawn commands for testing
minetest.register_chatcommand("spawn_nullifier", {
    params = "",
    description = "Spawn the enhanced Nullifier boss",
    privs = {server = true},
    func = function(name, param)
        nullifier_adventure.spawn_nullifier_enhanced()
        return true, "Enhanced Nullifier spawned!"
    end,
})

minetest.register_chatcommand("spawn_arixous", {
    params = "",
    description = "Spawn Arixous ally",
    privs = {server = true},
    func = function(name, param)
        nullifier_adventure.spawn_arixous()
        return true, "Arixous spawned!"
    end,
})

minetest.register_chatcommand("spawn_arciledeus", {
    params = "",
    description = "Spawn Arciledeus",
    privs = {server = true},
    func = function(name, param)
        nullifier_adventure.spawn_arciledeus()
        return true, "Arciledeus spawned! Keep cake handy!"
    end,
})

-- Give cake command for Arciledeus interactions
minetest.register_chatcommand("give_cake", {
    params = "",
    description = "Give yourself cake to appease Arciledeus",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            local inv = player:get_inventory()
            inv:add_item("main", "farming:bread 10")
            return true, "Emergency cake rations provided!"
        end
        return false, "Player not found"
    end,
})