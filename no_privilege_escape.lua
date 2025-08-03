-- No-Privilege Escape System
-- Works without any teleport permissions

-- Override player physics to create escape
minetest.register_chatcommand("jump", {
    description = "Super jump to escape",
    privs = {}, -- NO privileges required
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            -- Give temporary super jump
            player:set_physics_override({
                jump = 10,
                speed = 3,
                gravity = 0.1
            })
            
            -- Reset after 5 seconds
            minetest.after(5, function()
                if player then
                    player:set_physics_override({
                        jump = 1,
                        speed = 1,
                        gravity = 1
                    })
                end
            end)
            
            return true, "Super jump activated for 5 seconds! Press space to jump high!"
        end
    end,
})

-- Create ladder blocks
minetest.register_node("nullifier_adventure:instant_ladder", {
    description = "Instant Ladder - Builds upward automatically",
    tiles = {"default_ladder_wood.png"},
    groups = {choppy = 2, oddly_breakable_by_hand = 3},
    sounds = default.node_sound_wood_defaults(),
    
    after_place_node = function(pos, placer, itemstack)
        -- Build ladder upward
        for y = 1, 30 do
            local above = {x = pos.x, y = pos.y + y, z = pos.z}
            local node = minetest.get_node(above)
            if node.name == "air" then
                minetest.set_node(above, {name = "default:ladder_wood"})
            end
        end
        minetest.chat_send_player(placer:get_player_name(), "Ladder built 30 blocks up!")
    end,
})

-- Escape potion that changes physics
minetest.register_craftitem("nullifier_adventure:escape_potion", {
    description = "Escape Potion - Drink to float upward",
    inventory_image = "vessels_glass_bottle.png^[colorize:#00FFFF:150",
    on_use = function(itemstack, user, pointed_thing)
        if user and user:is_player() then
            -- Make player float
            user:set_physics_override({
                gravity = -0.5, -- Negative gravity!
                jump = 3
            })
            
            local name = user:get_player_name()
            minetest.chat_send_player(name, "You're floating! Jump to go higher! Effect lasts 10 seconds.")
            
            -- Reset after 10 seconds
            minetest.after(10, function()
                if user then
                    user:set_physics_override({
                        gravity = 1,
                        jump = 1
                    })
                    minetest.chat_send_player(name, "Floating effect wore off.")
                end
            end)
            
            itemstack:take_item()
            return itemstack
        end
    end,
})

-- Trampoline block
minetest.register_node("nullifier_adventure:trampoline", {
    description = "Super Trampoline - Launches you upward",
    tiles = {"wool_yellow.png^[colorize:#FF00FF:100"},
    groups = {bouncy = 100, fall_damage_add_percent = -100, cracky = 3},
    sounds = default.node_sound_defaults(),
    
    on_punch = function(pos, node, puncher)
        if puncher and puncher:is_player() then
            local vel = puncher:get_velocity()
            puncher:add_velocity({x = 0, y = 50, z = 0})
            minetest.chat_send_player(puncher:get_player_name(), "BOING!")
        end
    end,
})

-- Give items on join
minetest.register_on_joinplayer(function(player)
    local inv = player:get_inventory()
    local name = player:get_player_name()
    
    -- Give escape items
    if not inv:contains_item("main", "nullifier_adventure:escape_potion") then
        inv:add_item("main", "nullifier_adventure:escape_potion 5")
    end
    
    if not inv:contains_item("main", "nullifier_adventure:instant_ladder") then
        inv:add_item("main", "nullifier_adventure:instant_ladder 3")
    end
    
    if not inv:contains_item("main", "nullifier_adventure:trampoline") then
        inv:add_item("main", "nullifier_adventure:trampoline 2")
    end
    
    -- Also give building blocks to help
    inv:add_item("main", "default:dirt 99")
    inv:add_item("main", "default:cobble 99")
    
    minetest.chat_send_player(name, "=== ESCAPE ITEMS GIVEN ===")
    minetest.chat_send_player(name, "- Escape Potions: Drink to float upward")
    minetest.chat_send_player(name, "- Instant Ladders: Place to build ladder up")
    minetest.chat_send_player(name, "- Trampolines: Punch to launch yourself")
    minetest.chat_send_player(name, "- Dirt/Cobble: Build your way out")
    minetest.chat_send_player(name, "- Type /jump for super jump!")
end)

-- Grappling hook
minetest.register_tool("nullifier_adventure:grappling_hook", {
    description = "Grappling Hook - Pulls you upward",
    inventory_image = "default_tool_steelpick.png^[colorize:#00FF00:150",
    on_use = function(itemstack, user, pointed_thing)
        if user and user:is_player() then
            local pos = user:get_pos()
            local dir = user:get_look_dir()
            
            -- Launch player in look direction
            user:add_velocity({
                x = dir.x * 30,
                y = math.abs(dir.y) * 30 + 10, -- Always go somewhat up
                z = dir.z * 30
            })
            
            minetest.chat_send_player(user:get_player_name(), "Whoosh!")
            
            -- Wear
            itemstack:add_wear(65535 / 50)
            return itemstack
        end
    end,
})

-- Simple recipes
minetest.register_craft({
    output = "nullifier_adventure:escape_potion 3",
    recipe = {
        {"", "default:mese_crystal_fragment", ""},
        {"", "vessels:glass_bottle", ""},
        {"", "default:coal_lump", ""},
    }
})

minetest.register_craft({
    output = "nullifier_adventure:instant_ladder",
    recipe = {
        {"default:stick", "", "default:stick"},
        {"default:stick", "default:ladder_wood", "default:stick"},
        {"default:stick", "", "default:stick"},
    }
})

minetest.register_craft({
    output = "nullifier_adventure:trampoline",
    recipe = {
        {"wool:yellow", "wool:yellow", "wool:yellow"},
        {"default:steel_ingot", "default:mese_crystal", "default:steel_ingot"},
        {"default:steel_ingot", "default:steel_ingot", "default:steel_ingot"},
    }
})

minetest.register_craft({
    output = "nullifier_adventure:grappling_hook",
    recipe = {
        {"default:steel_ingot", "", "default:steel_ingot"},
        {"", "default:steel_ingot", ""},
        {"", "default:string", ""},
    }
})

minetest.log("action", "[Nullifier Adventure] No-privilege escape system loaded!")