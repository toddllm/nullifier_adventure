-- Instant Escape System - Alternative approach

-- Create an escape tool that works immediately
minetest.register_tool("nullifier_adventure:escape_crystal", {
    description = "Escape Crystal - Use to teleport up",
    inventory_image = "default_mese_crystal.png^[colorize:#FFFF00:200",
    on_use = function(itemstack, user, pointed_thing)
        if user and user:is_player() then
            local pos = user:get_pos()
            -- Teleport up 20 blocks
            user:set_pos({x = pos.x, y = pos.y + 20, z = pos.z})
            
            -- Effect
            minetest.add_particlespawner({
                amount = 50,
                time = 0.5,
                minpos = pos,
                maxpos = {x = pos.x, y = pos.y + 20, z = pos.z},
                minvel = {x = 0, y = 5, z = 0},
                maxvel = {x = 0, y = 10, z = 0},
                texture = "default_mese_crystal.png",
                glow = 14,
            })
            
            minetest.chat_send_player(user:get_player_name(), "Escaped upward!")
            return itemstack
        end
    end,
    
    on_place = function(itemstack, placer, pointed_thing)
        -- Right click teleports to spawn
        if placer and placer:is_player() then
            placer:set_pos({x = 0, y = 20, z = 0})
            minetest.chat_send_player(placer:get_player_name(), "Teleported to spawn!")
            return itemstack
        end
    end,
})

-- Give escape crystal on respawn
minetest.register_on_respawnplayer(function(player)
    local inv = player:get_inventory()
    if not inv:contains_item("main", "nullifier_adventure:escape_crystal") then
        inv:add_item("main", "nullifier_adventure:escape_crystal")
    end
end)

-- Give escape crystal on join
minetest.register_on_joinplayer(function(player)
    local inv = player:get_inventory()
    if not inv:contains_item("main", "nullifier_adventure:escape_crystal") then
        inv:add_item("main", "nullifier_adventure:escape_crystal")
    end
    
    local name = player:get_player_name()
    minetest.chat_send_player(name, "You have been given an Escape Crystal!")
    minetest.chat_send_player(name, "Left-click: Teleport up 20 blocks")
    minetest.chat_send_player(name, "Right-click: Teleport to spawn")
end)

-- Alternative: Register a simple privilege-free command
minetest.register_chatcommand("e", {
    description = "Quick escape",
    privs = {},
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            local pos = player:get_pos()
            player:set_pos({x = pos.x, y = pos.y + 15, z = pos.z})
            return true, "Escaped!"
        end
    end,
})

-- Create an escape block that can be placed
minetest.register_node("nullifier_adventure:escape_pad", {
    description = "Escape Pad - Stand on it and jump to teleport up",
    tiles = {"default_mese_block.png^[colorize:#00FF00:100"},
    groups = {cracky = 1},
    light_source = 10,
    on_construct = function(pos)
        local meta = minetest.get_meta(pos)
        meta:set_string("infotext", "Escape Pad - Jump while standing on it to teleport up!")
    end,
})

-- ABM for escape pad
minetest.register_abm({
    label = "Escape pad teleport",
    nodenames = {"nullifier_adventure:escape_pad"},
    interval = 0.5,
    chance = 1,
    action = function(pos, node)
        local above = {x = pos.x, y = pos.y + 1, z = pos.z}
        local objs = minetest.get_objects_inside_radius(above, 1)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player = obj
                local control = player:get_player_control()
                
                if control.jump then
                    local ppos = player:get_pos()
                    player:set_pos({x = ppos.x, y = ppos.y + 30, z = ppos.z})
                    
                    -- Effect
                    minetest.add_particlespawner({
                        amount = 100,
                        time = 1,
                        minpos = pos,
                        maxpos = {x = ppos.x, y = ppos.y + 30, z = ppos.z},
                        texture = "default_mese_crystal.png^[colorize:#00FF00:200",
                        glow = 14,
                    })
                    
                    minetest.chat_send_player(player:get_player_name(), "Whoosh! Teleported up!")
                end
            end
        end
    end,
})

-- Recipe for escape pad
minetest.register_craft({
    output = "nullifier_adventure:escape_pad",
    recipe = {
        {"default:mese_crystal", "default:mese_crystal", "default:mese_crystal"},
        {"default:stone", "default:diamondblock", "default:stone"},
        {"default:stone", "default:stone", "default:stone"},
    }
})

-- Simple recipe for escape crystal
minetest.register_craft({
    output = "nullifier_adventure:escape_crystal",
    recipe = {
        {"", "default:mese_crystal", ""},
        {"default:stick", "default:diamond", "default:stick"},
        {"", "default:stick", ""},
    }
})

minetest.log("action", "[Nullifier Adventure] Instant escape system loaded - Check inventory for Escape Crystal!")