-- Fix for players phasing through ground when flying
local S = minetest.get_translator("nullifier_adventure")

-- Anti-phase system
local phase_check_timer = 0

minetest.register_globalstep(function(dtime)
    phase_check_timer = phase_check_timer + dtime
    
    -- Check every 0.1 seconds
    if phase_check_timer > 0.1 then
        phase_check_timer = 0
        
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            local pos = player:get_pos()
            local node_at_feet = minetest.get_node(pos)
            local node_below = minetest.get_node({x = pos.x, y = pos.y - 1, z = pos.z})
            
            -- If player is inside a solid block
            if node_at_feet.name ~= "air" and 
               node_at_feet.name ~= "ignore" and
               not string.find(node_at_feet.name, "water") and
               not string.find(node_at_feet.name, "portal") then
                
                -- Find nearest air space above
                local found_air = false
                for y = 1, 10 do
                    local check_pos = {x = pos.x, y = pos.y + y, z = pos.z}
                    local check_node = minetest.get_node(check_pos)
                    
                    if check_node.name == "air" then
                        player:set_pos(check_pos)
                        found_air = true
                        
                        local name = player:get_player_name()
                        minetest.chat_send_player(name, 
                            "Anti-phase protection activated - moved to safe location")
                        break
                    end
                end
                
                -- If no air above, try to sides
                if not found_air then
                    for x = -2, 2 do
                        for z = -2, 2 do
                            if x ~= 0 or z ~= 0 then
                                local side_pos = {x = pos.x + x, y = pos.y + 1, z = pos.z + z}
                                local side_node = minetest.get_node(side_pos)
                                
                                if side_node.name == "air" then
                                    player:set_pos(side_pos)
                                    found_air = true
                                    break
                                end
                            end
                        end
                        if found_air then break end
                    end
                end
            end
            
            -- Extra protection for high-speed movement
            local velocity = player:get_velocity()
            if velocity then
                local speed = vector.length(velocity)
                
                -- If moving very fast, check ahead
                if speed > 20 then
                    local look_dir = player:get_look_dir()
                    local check_ahead = vector.add(pos, vector.multiply(look_dir, 5))
                    local node_ahead = minetest.get_node(check_ahead)
                    
                    if node_ahead.name ~= "air" and node_ahead.name ~= "ignore" then
                        -- Slow down to prevent phasing
                        player:add_velocity(vector.multiply(velocity, -0.5))
                        
                        local name = player:get_player_name()
                        minetest.chat_send_player(name, 
                            "Speed reduced to prevent collision!")
                    end
                end
            end
        end
    end
end)

-- Enhanced flying control
minetest.register_on_joinplayer(function(player)
    -- Give better physics to prevent phasing
    player:set_physics_override({
        speed = 1.0,
        jump = 1.0,
        gravity = 1.0,
        sneak = true,
        sneak_glitch = false,
        new_move = true, -- Better collision detection
    })
end)

-- Solid ground detector tool
minetest.register_tool("nullifier_adventure:phase_detector", {
    description = "Phase Detector - Shows if you're in solid ground",
    inventory_image = "default_tool_diamondpick.png^[colorize:#00FF00:100",
    
    on_use = function(itemstack, user, pointed_thing)
        local pos = user:get_pos()
        local node = minetest.get_node(pos)
        
        local name = user:get_player_name()
        minetest.chat_send_player(name, "Current node: " .. node.name)
        
        if node.name ~= "air" then
            minetest.chat_send_player(name, "WARNING: You are inside a solid block!")
            
            -- Auto-fix position
            for y = 1, 10 do
                local check_pos = {x = pos.x, y = pos.y + y, z = pos.z}
                if minetest.get_node(check_pos).name == "air" then
                    user:set_pos(check_pos)
                    minetest.chat_send_player(name, "Moved to safe position")
                    break
                end
            end
        end
        
        return itemstack
    end,
})

-- Collision barriers for important areas
minetest.register_node("nullifier_adventure:phase_barrier", {
    description = "Phase Barrier - Prevents phasing",
    drawtype = "glasslike",
    tiles = {"default_glass.png^[colorize:#00FFFF:50"},
    paramtype = "light",
    sunlight_propagates = true,
    walkable = true,
    pointable = false,
    diggable = false,
    buildable_to = false,
    is_ground_content = false,
    groups = {unbreakable = 1, not_in_creative_inventory = 1},
    collision_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5},
    },
})

-- Add barriers under important structures
minetest.after(5, function()
    -- Add barrier layer under spawn arena
    for x = -100, 100, 10 do
        for z = -100, 100, 10 do
            minetest.set_node({x = x, y = 94, z = z}, 
                {name = "nullifier_adventure:phase_barrier"})
        end
    end
end)

-- Improved jetpack with anti-phase
minetest.override_item("nullifier_adventure:jetpack", {
    on_use = function(itemstack, user, pointed_thing)
        local name = user:get_player_name()
        
        -- Toggle flying with better collision
        local privs = minetest.get_player_privs(name)
        if privs.fly then
            privs.fly = nil
            minetest.chat_send_player(name, "Jetpack deactivated")
        else
            privs.fly = true
            minetest.chat_send_player(name, "Jetpack activated! Anti-phase protection enabled")
        end
        
        minetest.set_player_privs(name, privs)
        
        -- Add anti-phase protection
        user:set_physics_override({
            speed = 2.0,
            jump = 1.5,
            gravity = 0.5,
            sneak = true,
            sneak_glitch = false,
            new_move = true,
        })
        
        return itemstack
    end,
})