-- Jetpack Implementation

local S = minetest.get_translator("nullifier_adventure")

-- Jetpack item
minetest.register_tool("nullifier_adventure:jetpack", {
    description = "Devkorth's Jetpack - Hold jump to fly!",
    inventory_image = "jetpack.png",
    groups = {armor_torso = 1},
    armor_groups = {fleshy = 10},
    on_use = function(itemstack, user, pointed_thing)
        minetest.chat_send_player(user:get_player_name(), "Equip the jetpack as armor to use it!")
        return itemstack
    end,
})

-- Jetpack flight mechanics
local jetpack_users = {}
local jetpack_equipped = {}

minetest.register_globalstep(function(dtime)
    for _, player in ipairs(minetest.get_connected_players()) do
        local name = player:get_player_name()
        local inv = player:get_inventory()
        
        -- Check if player has jetpack equipped
        local has_jetpack = false
        local armor_inv = inv:get_list("armor")
        
        if armor_inv then
            for _, stack in ipairs(armor_inv) do
                if stack:get_name() == "nullifier_adventure:jetpack" then
                    has_jetpack = true
                    break
                end
            end
        else
            -- Check main inventory if no armor mod
            if inv:contains_item("main", "nullifier_adventure:jetpack") then
                has_jetpack = true
            end
        end
        
        -- Grant or revoke fly privilege based on jetpack
        local privs = minetest.get_player_privs(name)
        if has_jetpack and not jetpack_equipped[name] then
            -- Player just equipped jetpack
            jetpack_equipped[name] = true
            privs.fly = true
            minetest.set_player_privs(name, privs)
            minetest.chat_send_player(name, "Jetpack equipped! You can now fly!")
        elseif not has_jetpack and jetpack_equipped[name] then
            -- Player removed jetpack
            jetpack_equipped[name] = false
            privs.fly = false
            minetest.set_player_privs(name, privs)
            minetest.chat_send_player(name, "Jetpack removed. Flying disabled.")
        end
        
        if has_jetpack then
            local control = player:get_player_control()
            local vel = player:get_velocity()
            
            if control.jump then
                -- Fly up
                player:add_velocity({x = 0, y = 4, z = 0})
                
                -- Add particles
                local pos = player:get_pos()
                minetest.add_particlespawner({
                    amount = 10,
                    time = 0.1,
                    minpos = {x = pos.x - 0.2, y = pos.y - 0.5, z = pos.z - 0.2},
                    maxpos = {x = pos.x + 0.2, y = pos.y - 0.5, z = pos.z + 0.2},
                    minvel = {x = -0.5, y = -2, z = -0.5},
                    maxvel = {x = 0.5, y = -4, z = 0.5},
                    minacc = {x = 0, y = -1, z = 0},
                    maxacc = {x = 0, y = -2, z = 0},
                    minexptime = 0.5,
                    maxexptime = 1,
                    minsize = 1,
                    maxsize = 2,
                    texture = "default_flame.png",
                })
                
                jetpack_users[name] = true
            elseif control.sneak and jetpack_users[name] then
                -- Hover
                player:set_velocity({x = vel.x * 0.9, y = 0, z = vel.z * 0.9})
            else
                jetpack_users[name] = false
            end
            
            -- Horizontal boost
            if control.up then
                local dir = player:get_look_dir()
                player:add_velocity({x = dir.x * 2, y = 0, z = dir.z * 2})
            end
        else
            jetpack_users[name] = false
        end
    end
end)

-- Clean up on player leave
minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    jetpack_users[name] = nil
    jetpack_equipped[name] = nil
end)

-- Recipe (for testing)
minetest.register_craft({
    output = "nullifier_adventure:jetpack",
    recipe = {
        {"default:steel_ingot", "default:mese", "default:steel_ingot"},
        {"default:steel_ingot", "default:furnace", "default:steel_ingot"},
        {"default:torch", "", "default:torch"},
    }
})