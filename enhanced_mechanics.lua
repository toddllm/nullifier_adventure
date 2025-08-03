-- Enhanced Fire, Lava, Water and Darkmatter Mechanics
local S = minetest.get_translator("nullifier_adventure")

-- Make fire spread much faster and more aggressively
minetest.override_item("fire:basic_flame", {
    on_construct = function(pos)
        minetest.get_node_timer(pos):start(0.5) -- Much faster than default
    end,
})

-- Enhanced fire spreading
minetest.register_abm({
    label = "Enhanced fire spreading",
    nodenames = {"fire:basic_flame"},
    neighbors = {"group:flammable"},
    interval = 1, -- Very fast
    chance = 2, -- High chance
    catch_up = false,
    action = function(pos, node, active_object_count, active_object_count_wider)
        -- Spread in all directions including diagonals
        for x = -2, 2 do
            for y = -2, 2 do
                for z = -2, 2 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local nn = minetest.get_node(p).name
                    
                    if minetest.get_item_group(nn, "flammable") > 0 then
                        if math.random(1, 3) == 1 then
                            minetest.set_node(p, {name = "fire:basic_flame"})
                        end
                    end
                end
            end
        end
    end,
})

-- Make lava infinite source
minetest.override_item("default:lava_source", {
    liquid_renewable = true,
    liquid_range = 7, -- Flows further
})

minetest.override_item("default:lava_flowing", {
    liquid_renewable = true,
    liquid_range = 7,
})

-- Make water infinite source (already is by default, but ensure it)
minetest.override_item("default:water_source", {
    liquid_renewable = true,
    liquid_range = 8,
})

-- Register Darkmatter
minetest.register_node("nullifier_adventure:darkmatter_source", {
    description = "Darkmatter Source",
    drawtype = "liquid",
    tiles = {
        {
            name = "default_water_source_animated.png^[colorize:#000000:240",
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 2.0,
            },
        },
    },
    paramtype = "light",
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = true,
    is_ground_content = false,
    drop = "",
    drowning = 1,
    liquidtype = "source",
    liquid_alternative_flowing = "nullifier_adventure:darkmatter_flowing",
    liquid_alternative_source = "nullifier_adventure:darkmatter_source",
    liquid_viscosity = 7,
    liquid_renewable = true,
    liquid_range = 10, -- Spreads very far
    damage_per_second = 5,
    post_effect_color = {a = 240, r = 0, g = 0, b = 0},
    groups = {liquid = 3, not_in_creative_inventory = 1},
})

minetest.register_node("nullifier_adventure:darkmatter_flowing", {
    description = "Flowing Darkmatter",
    drawtype = "flowingliquid",
    tiles = {"default_water.png^[colorize:#000000:240"},
    special_tiles = {
        {
            name = "default_water_flowing_animated.png^[colorize:#000000:240",
            backface_culling = false,
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 0.8,
            },
        },
    },
    paramtype = "light",
    paramtype2 = "flowingliquid",
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = true,
    is_ground_content = false,
    drop = "",
    drowning = 1,
    liquidtype = "flowing",
    liquid_alternative_flowing = "nullifier_adventure:darkmatter_flowing",
    liquid_alternative_source = "nullifier_adventure:darkmatter_source",
    liquid_viscosity = 7,
    liquid_renewable = true,
    liquid_range = 10,
    damage_per_second = 5,
    post_effect_color = {a = 240, r = 0, g = 0, b = 0},
    groups = {liquid = 3, not_in_creative_inventory = 1},
})

-- Darkmatter spreading - converts everything it touches
minetest.register_abm({
    label = "Darkmatter corruption",
    nodenames = {"nullifier_adventure:darkmatter_source", "nullifier_adventure:darkmatter_flowing"},
    neighbors = {"group:stone", "group:dirt", "group:sand", "group:wood"},
    interval = 2,
    chance = 1,
    action = function(pos, node, active_object_count, active_object_count_wider)
        -- Convert all adjacent nodes to darkmatter
        for x = -1, 1 do
            for y = -1, 1 do
                for z = -1, 1 do
                    if not (x == 0 and y == 0 and z == 0) then
                        local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        local nn = minetest.get_node(p).name
                        
                        if nn ~= "air" and nn ~= "nullifier_adventure:darkmatter_source" and 
                           nn ~= "nullifier_adventure:darkmatter_flowing" and
                           nn ~= "ignore" then
                            minetest.set_node(p, {name = "nullifier_adventure:darkmatter_source"})
                        end
                    end
                end
            end
        end
    end,
})

-- Spawn darkmatter pools randomly
minetest.register_abm({
    label = "Darkmatter spawning",
    nodenames = {"default:stone", "default:dirt"},
    interval = 300,
    chance = 10000,
    action = function(pos, node)
        -- Only spawn below ground
        if pos.y < -20 then
            minetest.set_node(pos, {name = "nullifier_adventure:darkmatter_source"})
            
            -- Create a pool
            for x = -2, 2 do
                for z = -2, 2 do
                    local p = {x = pos.x + x, y = pos.y, z = pos.z + z}
                    if math.random(1, 2) == 1 then
                        minetest.set_node(p, {name = "nullifier_adventure:darkmatter_source"})
                    end
                end
            end
        end
    end,
})

-- Enhanced TNT that's more destructive
minetest.register_node("nullifier_adventure:super_tnt", {
    description = "Super TNT - Extreme Destruction",
    tiles = {"default_tnt_top.png^[colorize:#FF0000:100", "default_tnt_bottom.png",
             "default_tnt_side.png^[colorize:#FF0000:100"},
    groups = {dig_immediate = 2, mesecon = 2, tnt = 1, flammable = 5},
    sounds = default.node_sound_wood_defaults(),
    
    on_punch = function(pos, node, puncher)
        if puncher:get_wielded_item():get_name() == "default:torch" then
            minetest.set_node(pos, {name = "nullifier_adventure:super_tnt_burning"})
            minetest.get_node_timer(pos):start(3)
        end
    end,
    
    on_blast = function(pos, intensity)
        minetest.set_node(pos, {name = "nullifier_adventure:super_tnt_burning"})
        minetest.get_node_timer(pos):start(1)
    end,
})

minetest.register_node("nullifier_adventure:super_tnt_burning", {
    tiles = {
        {
            name = "default_tnt_top_burning_animated.png^[colorize:#FF0000:100",
            animation = {type = "vertical_frames", aspect_w = 16, aspect_h = 16, length = 1}
        },
        "default_tnt_bottom.png", "default_tnt_side.png^[colorize:#FF0000:100"
    },
    light_source = 5,
    drop = "",
    groups = {falling_node = 1, not_in_creative_inventory = 1},
    sounds = default.node_sound_wood_defaults(),
    on_timer = function(pos, elapsed)
        -- Massive explosion
        tnt.boom(pos, {radius = 20, damage_radius = 40})
        
        -- Create fire
        for x = -10, 10 do
            for y = -10, 10 do
                for z = -10, 10 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    if math.random(1, 3) == 1 then
                        local nn = minetest.get_node(p).name
                        if nn == "air" then
                            minetest.set_node(p, {name = "fire:basic_flame"})
                        end
                    end
                end
            end
        end
    end,
})

-- Chain reaction TNT
minetest.register_abm({
    label = "TNT chain reaction",
    nodenames = {"tnt:tnt", "nullifier_adventure:super_tnt"},
    neighbors = {"fire:basic_flame", "default:lava_source", "default:lava_flowing"},
    interval = 1,
    chance = 2,
    action = function(pos, node)
        tnt.burn(pos, node.name == "nullifier_adventure:super_tnt" and 
            "nullifier_adventure:super_tnt_burning" or nil)
    end,
})