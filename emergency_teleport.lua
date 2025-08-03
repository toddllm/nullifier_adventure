-- Emergency Teleportation - Simple and Direct

-- Register basic teleport commands that should work immediately
minetest.register_chatcommand("up", {
    description = "Teleport up 10 blocks",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            local pos = player:get_pos()
            player:set_pos({x = pos.x, y = pos.y + 10, z = pos.z})
            return true, "Teleported up!"
        end
        return false, "Failed to teleport"
    end,
})

minetest.register_chatcommand("surface", {
    description = "Teleport to surface",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            local pos = player:get_pos()
            -- Find surface
            for y = 200, pos.y, -1 do
                local check_pos = {x = pos.x, y = y, z = pos.z}
                local node = minetest.get_node(check_pos)
                local below = minetest.get_node({x = pos.x, y = y - 1, z = pos.z})
                
                if node.name == "air" and below.name ~= "air" and below.name ~= "ignore" then
                    player:set_pos({x = pos.x, y = y, z = pos.z})
                    return true, "Teleported to surface!"
                end
            end
            -- If no surface found, just go up
            player:set_pos({x = pos.x, y = pos.y + 50, z = pos.z})
            return true, "Teleported up 50 blocks"
        end
        return false, "Failed to teleport"
    end,
})

minetest.register_chatcommand("spawn", {
    description = "Teleport to spawn (0, 10, 0)",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            player:set_pos({x = 0, y = 10, z = 0})
            return true, "Teleported to spawn!"
        end
        return false, "Failed to teleport"
    end,
})

-- Log that emergency teleport is loaded
minetest.log("action", "[Nullifier Adventure] Emergency teleportation loaded - Commands: /up, /surface, /spawn")