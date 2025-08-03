-- Fly Privilege Manager - Ensures flying is only available through jetpacks

local S = minetest.get_translator("nullifier_adventure")

-- Remove fly privilege from all players on join
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    local privs = minetest.get_player_privs(name)
    
    -- Remove fly privilege if player has it
    if privs.fly then
        privs.fly = nil
        minetest.set_player_privs(name, privs)
        minetest.chat_send_player(name, "Flying is only available through jetpacks!")
    end
end)

-- Continuously monitor and remove fly privileges
local timer = 0
minetest.register_globalstep(function(dtime)
    timer = timer + dtime
    if timer > 5 then -- Check every 5 seconds
        timer = 0
        
        for _, player in ipairs(minetest.get_connected_players()) do
            local name = player:get_player_name()
            local privs = minetest.get_player_privs(name)
            
            -- Check if player has jetpack
            local has_jetpack = false
            local inv = player:get_inventory()
            
            -- Check armor inventory if available
            local armor_inv = inv:get_list("armor")
            if armor_inv then
                for _, stack in ipairs(armor_inv) do
                    if stack:get_name() == "nullifier_adventure:jetpack" then
                        has_jetpack = true
                        break
                    end
                end
            end
            
            -- Also check main inventory
            if not has_jetpack and inv:contains_item("main", "nullifier_adventure:jetpack") then
                has_jetpack = true
            end
            
            -- Remove fly privilege if player doesn't have jetpack
            if privs.fly and not has_jetpack then
                privs.fly = nil
                minetest.set_player_privs(name, privs)
                minetest.chat_send_player(name, "Fly privilege removed. Use a jetpack to fly!")
            end
        end
    end
end)

-- Override grant command to prevent giving fly privilege
local old_grant = minetest.registered_chatcommands["grant"]
if old_grant then
    local old_func = old_grant.func
    minetest.override_chatcommand("grant", {
        func = function(name, param)
            local grantname, grantprivstr = string.match(param, "([^ ]+) (.+)")
            if grantprivstr and string.find(grantprivstr, "fly") then
                minetest.chat_send_player(name, "Warning: Fly privilege can only be granted through jetpacks!")
                -- Remove fly from the privileges string
                grantprivstr = grantprivstr:gsub("fly,?", ""):gsub(",fly", ""):gsub("^fly$", "")
                if grantprivstr == "" then
                    return false, "No valid privileges to grant after removing fly."
                end
                param = grantname .. " " .. grantprivstr
            end
            return old_func(name, param)
        end
    })
end

-- Override grantme command
local old_grantme = minetest.registered_chatcommands["grantme"]
if old_grantme then
    local old_func = old_grantme.func
    minetest.override_chatcommand("grantme", {
        func = function(name, param)
            if string.find(param, "fly") then
                minetest.chat_send_player(name, "Warning: Fly privilege can only be granted through jetpacks!")
                -- Remove fly from the privileges string
                param = param:gsub("fly,?", ""):gsub(",fly", ""):gsub("^fly$", "")
                if param == "" then
                    return false, "No valid privileges to grant after removing fly."
                end
            end
            return old_func(name, param)
        end
    })
end

-- Special exemption for Devkorth
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    -- Devkorth or admin entities should keep fly
    if name == "DEVKORTH" or name == "devkorth" then
        local privs = minetest.get_player_privs(name)
        privs.fly = true
        minetest.set_player_privs(name, privs)
    end
end)