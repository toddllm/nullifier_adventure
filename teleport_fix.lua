-- Teleport Fix - Ensure commands are registered

minetest.after(0, function()
    -- Re-register commands after server fully starts
    if not minetest.registered_chatcommands["up"] then
        minetest.register_chatcommand("up", {
            description = "Teleport up 10 blocks to escape",
            func = function(name, param)
                local player = minetest.get_player_by_name(name)
                if player then
                    local pos = player:get_pos()
                    player:set_pos({x = pos.x, y = pos.y + 10, z = pos.z})
                    return true, "Teleported up 10 blocks!"
                end
                return false, "Player not found"
            end,
        })
    end
    
    -- Also add a simpler version
    if not minetest.registered_chatcommands["escape"] then
        minetest.register_chatcommand("escape", {
            description = "Emergency escape from hole",
            privs = {},  -- No privileges required
            func = function(name, param)
                local player = minetest.get_player_by_name(name)
                if player then
                    local pos = player:get_pos()
                    -- Go up until we find air
                    local new_y = pos.y + 5
                    for y = pos.y + 5, pos.y + 100, 5 do
                        local check = {x = pos.x, y = y, z = pos.z}
                        if minetest.get_node(check).name == "air" then
                            new_y = y
                            break
                        end
                    end
                    player:set_pos({x = pos.x, y = new_y, z = pos.z})
                    return true, "Escaped!"
                end
                return false, "Cannot escape"
            end,
        })
    end
    
    minetest.log("action", "[Nullifier Adventure] Teleport commands registered: /up, /escape, /surface, /spawn")
end)

-- Also register on player join as backup
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    minetest.chat_send_player(name, "Teleport commands available: /up, /escape, /surface, /spawn")
end)