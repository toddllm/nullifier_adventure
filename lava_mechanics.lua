-- Enhanced Lava Mechanics - Makes lava burn flammable objects properly

local S = minetest.get_translator("nullifier_adventure")

-- Define flammable materials
local flammable_groups = {
    "flammable",
    "wood",
    "tree",
    "leaves",
    "wool",
    "plant",
    "grass",
    "dry_grass",
    "flora"
}

-- Check if node is flammable
local function is_flammable(node_name)
    local def = minetest.registered_nodes[node_name]
    if not def then return false end
    
    -- Check groups
    for _, group in ipairs(flammable_groups) do
        if def.groups and def.groups[group] and def.groups[group] > 0 then
            return true
        end
    end
    
    -- Check specific node names
    if string.find(node_name, "wood") or 
       string.find(node_name, "tree") or 
       string.find(node_name, "leaves") or
       string.find(node_name, "grass") or
       string.find(node_name, "flower") or
       string.find(node_name, "sapling") or
       string.find(node_name, "bush") then
        return true
    end
    
    return false
end

-- Check if node is fireproof
local function is_fireproof(node_name)
    local def = minetest.registered_nodes[node_name]
    if not def then return true end
    
    -- Check for fireproof group
    if def.groups and def.groups.unburnable then
        return true
    end
    
    -- Stone, metal, and other non-flammable materials
    if string.find(node_name, "stone") or
       string.find(node_name, "steel") or
       string.find(node_name, "bronze") or
       string.find(node_name, "copper") or
       string.find(node_name, "gold") or
       string.find(node_name, "diamond") or
       string.find(node_name, "mese") or
       string.find(node_name, "obsidian") or
       string.find(node_name, "glass") or
       string.find(node_name, "brick") or
       string.find(node_name, "concrete") then
        return true
    end
    
    return false
end

-- ABM to make lava burn nearby flammable nodes
minetest.register_abm({
    label = "Lava burning",
    nodenames = {"default:lava_source", "default:lava_flowing"},
    neighbors = {"air", "group:flammable"},
    interval = 1,
    chance = 2,
    catch_up = false,
    action = function(pos, node)
        -- Check all adjacent positions
        local positions = {
            {x = pos.x + 1, y = pos.y, z = pos.z},
            {x = pos.x - 1, y = pos.y, z = pos.z},
            {x = pos.x, y = pos.y + 1, z = pos.z},
            {x = pos.x, y = pos.y - 1, z = pos.z},
            {x = pos.x, y = pos.y, z = pos.z + 1},
            {x = pos.x, y = pos.y, z = pos.z - 1},
        }
        
        -- Also check diagonal positions for more realistic fire spread
        for dx = -1, 1 do
            for dy = -1, 1 do
                for dz = -1, 1 do
                    if dx ~= 0 or dy ~= 0 or dz ~= 0 then
                        table.insert(positions, {
                            x = pos.x + dx,
                            y = pos.y + dy,
                            z = pos.z + dz
                        })
                    end
                end
            end
        end
        
        for _, check_pos in ipairs(positions) do
            local check_node = minetest.get_node(check_pos)
            
            if check_node.name == "air" then
                -- Check if there's a flammable node nearby this air node
                local adjacent_positions = {
                    {x = check_pos.x + 1, y = check_pos.y, z = check_pos.z},
                    {x = check_pos.x - 1, y = check_pos.y, z = check_pos.z},
                    {x = check_pos.x, y = check_pos.y + 1, z = check_pos.z},
                    {x = check_pos.x, y = check_pos.y - 1, z = check_pos.z},
                    {x = check_pos.x, y = check_pos.y, z = check_pos.z + 1},
                    {x = check_pos.x, y = check_pos.y, z = check_pos.z - 1},
                }
                
                for _, adj_pos in ipairs(adjacent_positions) do
                    local adj_node = minetest.get_node(adj_pos)
                    if is_flammable(adj_node.name) then
                        -- Set fire
                        if minetest.registered_nodes["fire:basic_flame"] then
                            minetest.set_node(check_pos, {name = "fire:basic_flame"})
                        else
                            -- If fire mod not available, destroy the flammable node
                            minetest.remove_node(adj_pos)
                            minetest.add_particlespawner({
                                amount = 20,
                                time = 0.5,
                                minpos = adj_pos,
                                maxpos = adj_pos,
                                minvel = {x = -1, y = 0, z = -1},
                                maxvel = {x = 1, y = 2, z = 1},
                                texture = "default_lava.png",
                            })
                        end
                        break
                    end
                end
            elseif is_flammable(check_node.name) then
                -- Burn the flammable node directly
                if math.random(1, 3) == 1 then
                    if minetest.registered_nodes["fire:basic_flame"] then
                        minetest.set_node(check_pos, {name = "fire:basic_flame"})
                    else
                        minetest.remove_node(check_pos)
                    end
                    
                    -- Add burning particles
                    minetest.add_particlespawner({
                        amount = 30,
                        time = 1,
                        minpos = vector.subtract(check_pos, 0.5),
                        maxpos = vector.add(check_pos, 0.5),
                        minvel = {x = -0.5, y = 1, z = -0.5},
                        maxvel = {x = 0.5, y = 3, z = 0.5},
                        texture = "default_lava.png",
                        glow = 10,
                    })
                    
                    -- Damage nearby players
                    local objects = minetest.get_objects_inside_radius(check_pos, 2)
                    for _, obj in ipairs(objects) do
                        if obj:is_player() then
                            obj:set_hp(obj:get_hp() - 1)
                        end
                    end
                end
            end
        end
    end,
})

-- Make dropped items burn in lava
minetest.register_abm({
    label = "Item burning in lava",
    nodenames = {"default:lava_source", "default:lava_flowing"},
    interval = 1,
    chance = 1,
    action = function(pos, node)
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            local ent = obj:get_luaentity()
            if ent and ent.name == "__builtin:item" then
                -- Check if item is fireproof
                local item = ent.itemstring
                if item and not is_fireproof(item:match("^[^%s]+")) then
                    obj:remove()
                    
                    -- Burning effect
                    minetest.add_particlespawner({
                        amount = 10,
                        time = 0.2,
                        minpos = pos,
                        maxpos = pos,
                        minvel = {x = -0.5, y = 1, z = -0.5},
                        maxvel = {x = 0.5, y = 2, z = 0.5},
                        texture = "default_furnace_fire_fg.png",
                        glow = 10,
                    })
                end
            end
        end
    end,
})

-- Override lava damage to be more severe
if minetest.registered_nodes["default:lava_source"] then
    minetest.override_item("default:lava_source", {
        damage_per_second = 8,
    })
end

if minetest.registered_nodes["default:lava_flowing"] then
    minetest.override_item("default:lava_flowing", {
        damage_per_second = 8,
    })
end

-- Register unburnable group for special items
minetest.register_on_mods_loaded(function()
    -- Make certain items fireproof
    local fireproof_items = {
        "nullifier_adventure:devkorth_block",
        "nullifier_adventure:devkorth_tool",
        "default:obsidian",
        "default:obsidianbrick",
        "default:obsidian_glass",
    }
    
    for _, itemname in ipairs(fireproof_items) do
        if minetest.registered_nodes[itemname] then
            local groups = minetest.registered_nodes[itemname].groups or {}
            groups.unburnable = 1
            minetest.override_item(itemname, {groups = groups})
        elseif minetest.registered_tools[itemname] then
            local groups = minetest.registered_tools[itemname].groups or {}
            groups.unburnable = 1
            minetest.override_item(itemname, {groups = groups})
        end
    end
end)

minetest.log("action", "[Nullifier Adventure] Enhanced lava burning mechanics loaded")