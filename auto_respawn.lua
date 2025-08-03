-- Auto-respawn system for the Nullifier
local S = minetest.get_translator("nullifier_adventure")

-- Check periodically if Nullifier needs respawning
local respawn_timer = 0
minetest.register_globalstep(function(dtime)
    respawn_timer = respawn_timer + dtime
    
    -- Check every 30 seconds
    if respawn_timer > 30 then
        respawn_timer = 0
        
        -- Only respawn if defeated and players are online
        if nullifier_adventure.nullifier_defeated and #minetest.get_connected_players() > 0 then
            -- Reset defeat flag
            nullifier_adventure.nullifier_defeated = false
            nullifier_adventure.command_blocks_destroyed = 0
            
            -- Announce respawn
            minetest.chat_send_all("===============================================")
            minetest.chat_send_all("THE NULLIFIER RISES AGAIN!")
            minetest.chat_send_all("The void cannot be destroyed forever...")
            minetest.chat_send_all("===============================================")
            
            -- Respawn after dramatic pause
            minetest.after(5, function()
                nullifier_adventure.spawn_nullifier_enhanced()
                
                -- Also ensure allies are present
                local arixous_found = false
                local arciledeus_found = false
                
                local all_objects = minetest.get_objects_inside_radius({x=0, y=100, z=0}, 200)
                for _, obj in ipairs(all_objects) do
                    local ent = obj:get_luaentity()
                    if ent then
                        if ent.name == "nullifier_adventure:arixous" then
                            arixous_found = true
                        elseif ent.name == "nullifier_adventure:arciledeus" then
                            arciledeus_found = true
                        end
                    end
                end
                
                if not arixous_found then
                    nullifier_adventure.spawn_arixous()
                end
                
                if not arciledeus_found then
                    nullifier_adventure.spawn_arciledeus()
                end
            end)
        end
    end
end)

-- Ensure battle arena exists on world load
minetest.register_on_mods_loaded(function()
    -- Check if arena exists by looking for a marker node
    local arena_center = {x = 0, y = 95, z = 0}
    local node = minetest.get_node(arena_center)
    
    if node.name ~= "default:obsidian" then
        -- Arena doesn't exist, create it
        minetest.after(2, function()
            create_battle_arena({x = 0, y = 100, z = 0})
            minetest.log("action", "[Nullifier Adventure] Battle arena created at world center")
        end)
    end
end)

-- Player respawn handling
minetest.register_on_respawnplayer(function(player)
    -- Respawn players in the battle arena
    player:set_pos({x = 0, y = 105, z = 0})
    
    -- Give basic supplies on respawn
    local inv = player:get_inventory()
    inv:add_item("main", "farming:bread 3")  -- Emergency cake
    inv:add_item("main", "default:apple 5")
    
    minetest.chat_send_player(player:get_player_name(), 
        "You've been revived in the battle arena! The fight continues!")
    
    return true
end)

-- Continuous battle notifications
local notification_timer = 0
minetest.register_globalstep(function(dtime)
    notification_timer = notification_timer + dtime
    
    -- Every 5 minutes, remind players of the battle
    if notification_timer > 300 then
        notification_timer = 0
        
        if nullifier_adventure.nullifier_spawned and not nullifier_adventure.nullifier_defeated then
            local remaining_blocks = 10 - (nullifier_adventure.command_blocks_destroyed or 0)
            
            if remaining_blocks > 0 then
                minetest.chat_send_all("The Nullifier still threatens our world!")
                minetest.chat_send_all(remaining_blocks .. " command blocks remain to be destroyed!")
            end
        end
    end
end)