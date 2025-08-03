-- Infinite Liquid Flow System
-- Makes water, lava, and dark matter flow infinitely

local S = minetest.get_translator("nullifier_adventure")

-- Configuration
local FLOW_DISTANCE = 16  -- How far liquids will flow
local UPDATE_INTERVAL = 1 -- How often to check for flow updates
local FLOW_CHANCE = 3    -- 1 in X chance to flow each interval

-- Liquid definitions
local liquid_sources = {
    "default:water_source",
    "default:lava_source",
    "nullifier_adventure:dark_matter_source"
}

local liquid_flowing = {
    ["default:water_source"] = "default:water_flowing",
    ["default:lava_source"] = "default:lava_flowing",
    ["nullifier_adventure:dark_matter_source"] = "nullifier_adventure:dark_matter_flowing"
}

-- Register dark matter liquid if it doesn't exist
if not minetest.registered_nodes["nullifier_adventure:dark_matter_source"] then
    minetest.register_node("nullifier_adventure:dark_matter_source", {
        description = "Dark Matter Source",
        drawtype = "liquid",
        tiles = {
            {
                name = "default_water_source_animated.png^[colorize:#000000:200^[colorize:#FF00FF:50",
                animation = {
                    type = "vertical_frames",
                    aspect_w = 16,
                    aspect_h = 16,
                    length = 2.0,
                },
            },
        },
        special_tiles = {
            {
                name = "default_water_source_animated.png^[colorize:#000000:200^[colorize:#FF00FF:50",
                animation = {
                    type = "vertical_frames",
                    aspect_w = 16,
                    aspect_h = 16,
                    length = 2.0,
                },
                backface_culling = false,
            },
        },
        alpha = 200,
        paramtype = "light",
        light_source = 7,
        walkable = false,
        pointable = false,
        diggable = false,
        buildable_to = true,
        is_ground_content = false,
        drop = "",
        drowning = 1,
        liquidtype = "source",
        liquid_alternative_flowing = "nullifier_adventure:dark_matter_flowing",
        liquid_alternative_source = "nullifier_adventure:dark_matter_source",
        liquid_viscosity = 4,
        liquid_renewable = false,
        liquid_range = FLOW_DISTANCE,
        damage_per_second = 4,
        post_effect_color = {a = 200, r = 50, g = 0, b = 50},
        groups = {liquid = 3, puts_out_fire = 1},
        sounds = default.node_sound_water_defaults(),
    })
    
    minetest.register_node("nullifier_adventure:dark_matter_flowing", {
        description = "Flowing Dark Matter",
        drawtype = "flowingliquid",
        tiles = {"default_water.png^[colorize:#000000:200^[colorize:#FF00FF:50"},
        special_tiles = {
            {
                name = "default_water_flowing_animated.png^[colorize:#000000:200^[colorize:#FF00FF:50",
                backface_culling = false,
                animation = {
                    type = "vertical_frames",
                    aspect_w = 16,
                    aspect_h = 16,
                    length = 0.8,
                },
            },
            {
                name = "default_water_flowing_animated.png^[colorize:#000000:200^[colorize:#FF00FF:50",
                backface_culling = true,
                animation = {
                    type = "vertical_frames",
                    aspect_w = 16,
                    aspect_h = 16,
                    length = 0.8,
                },
            },
        },
        alpha = 200,
        paramtype = "light",
        paramtype2 = "flowingliquid",
        light_source = 5,
        walkable = false,
        pointable = false,
        diggable = false,
        buildable_to = true,
        is_ground_content = false,
        drop = "",
        drowning = 1,
        liquidtype = "flowing",
        liquid_alternative_flowing = "nullifier_adventure:dark_matter_flowing",
        liquid_alternative_source = "nullifier_adventure:dark_matter_source",
        liquid_viscosity = 4,
        liquid_renewable = false,
        liquid_range = FLOW_DISTANCE,
        damage_per_second = 4,
        post_effect_color = {a = 200, r = 50, g = 0, b = 50},
        groups = {liquid = 3, not_in_creative_inventory = 1},
        sounds = default.node_sound_water_defaults(),
    })
end

-- Helper function to check if position is valid for liquid flow
local function can_flow_to(pos, liquid_type)
    local node = minetest.get_node(pos)
    local def = minetest.registered_nodes[node.name]
    
    if not def then return false end
    
    -- Can replace air, other liquids (except same type), and buildable_to nodes
    if node.name == "air" or 
       (def.buildable_to and node.name ~= liquid_type) or
       (def.liquidtype and node.name ~= liquid_type) then
        return true
    end
    
    return false
end

-- Override liquid flow properties
minetest.register_on_mods_loaded(function()
    -- Extend liquid range for all registered liquids
    for source, flowing in pairs(liquid_flowing) do
        if minetest.registered_nodes[source] then
            minetest.override_item(source, {
                liquid_range = FLOW_DISTANCE,
                liquid_renewable = false,
            })
        end
        
        if minetest.registered_nodes[flowing] then
            minetest.override_item(flowing, {
                liquid_range = FLOW_DISTANCE,
                liquid_renewable = false,
            })
        end
    end
end)

-- ABM for infinite liquid flow
minetest.register_abm({
    label = "Infinite liquid flow",
    nodenames = liquid_sources,
    interval = UPDATE_INTERVAL,
    chance = FLOW_CHANCE,
    catch_up = false,
    action = function(pos, node)
        local flowing_type = liquid_flowing[node.name]
        if not flowing_type then return end
        
        -- Check all directions for flow
        local flow_positions = {
            -- Direct neighbors (higher priority)
            {pos = {x = pos.x + 1, y = pos.y, z = pos.z}, priority = 1},
            {pos = {x = pos.x - 1, y = pos.y, z = pos.z}, priority = 1},
            {pos = {x = pos.x, y = pos.y, z = pos.z + 1}, priority = 1},
            {pos = {x = pos.x, y = pos.y, z = pos.z - 1}, priority = 1},
            {pos = {x = pos.x, y = pos.y - 1, z = pos.z}, priority = 2}, -- Down has high priority
        }
        
        -- Add diagonal flow for more natural spreading
        for dx = -1, 1, 2 do
            for dz = -1, 1, 2 do
                table.insert(flow_positions, {
                    pos = {x = pos.x + dx, y = pos.y, z = pos.z + dz},
                    priority = 3
                })
            end
        end
        
        -- Sort by priority
        table.sort(flow_positions, function(a, b) return a.priority < b.priority end)
        
        -- Try to flow
        for _, flow_data in ipairs(flow_positions) do
            local flow_pos = flow_data.pos
            
            if can_flow_to(flow_pos, node.name) then
                -- Special handling for flowing down
                if flow_data.priority == 2 then
                    -- Flow straight down as source
                    minetest.set_node(flow_pos, {name = node.name})
                else
                    -- Flow horizontally as flowing liquid
                    minetest.set_node(flow_pos, {name = flowing_type, param2 = 7})
                end
                
                -- Add flow particles
                minetest.add_particlespawner({
                    amount = 5,
                    time = 0.5,
                    minpos = flow_pos,
                    maxpos = flow_pos,
                    minvel = {x = -0.2, y = -0.5, z = -0.2},
                    maxvel = {x = 0.2, y = -1, z = 0.2},
                    texture = "default_water.png",
                })
                
                -- Only flow to one position per update
                break
            end
        end
    end,
})

-- ABM to convert flowing liquid back to source (infinite source)
minetest.register_abm({
    label = "Infinite liquid source conversion",
    nodenames = {"default:water_flowing", "default:lava_flowing", "nullifier_adventure:dark_matter_flowing"},
    interval = UPDATE_INTERVAL * 2,
    chance = FLOW_CHANCE * 2,
    catch_up = false,
    action = function(pos, node)
        -- Count nearby source blocks
        local source_count = 0
        local source_type = nil
        
        for dx = -1, 1 do
            for dy = -1, 1 do
                for dz = -1, 1 do
                    if dx ~= 0 or dy ~= 0 or dz ~= 0 then
                        local check_pos = {x = pos.x + dx, y = pos.y + dy, z = pos.z + dz}
                        local check_node = minetest.get_node(check_pos)
                        
                        for source, flowing in pairs(liquid_flowing) do
                            if flowing == node.name and check_node.name == source then
                                source_count = source_count + 1
                                source_type = source
                            end
                        end
                    end
                end
            end
        end
        
        -- Convert to source if enough nearby sources
        if source_count >= 2 and source_type then
            minetest.set_node(pos, {name = source_type})
        end
    end,
})

-- Command to create liquid sources
minetest.register_chatcommand("liquid", {
    params = "<water|lava|darkmatter>",
    description = "Create an infinite liquid source at your position",
    privs = {server = true},
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end
        
        local pos = player:get_pos()
        pos.y = pos.y + 1
        
        if param == "water" then
            minetest.set_node(pos, {name = "default:water_source"})
            return true, "Created infinite water source"
        elseif param == "lava" then
            minetest.set_node(pos, {name = "default:lava_source"})
            return true, "Created infinite lava source"
        elseif param == "darkmatter" then
            minetest.set_node(pos, {name = "nullifier_adventure:dark_matter_source"})
            return true, "Created infinite dark matter source"
        else
            return false, "Unknown liquid type. Use: water, lava, or darkmatter"
        end
    end,
})

minetest.log("action", "[Nullifier Adventure] Infinite liquid flow system loaded")