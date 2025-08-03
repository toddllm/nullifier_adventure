-- Void Dimension - A Dangerous Alternate Reality
local S = minetest.get_translator("nullifier_adventure")

-- Dimension layer (very deep underground)
local VOID_Y_MIN = -30000
local VOID_Y_MAX = -29000

-- Portal destination
nullifier_adventure.void_spawn = {x = 0, y = VOID_Y_MIN + 100, z = 0}

-- Register void stone
minetest.register_node("nullifier_adventure:void_stone", {
    description = "Void Stone",
    tiles = {"default_obsidian.png^[colorize:#220022:200"},
    groups = {cracky = 1, level = 3},
    sounds = default.node_sound_stone_defaults(),
    light_source = 2,
})

-- Register corrupted void stone
minetest.register_node("nullifier_adventure:void_stone_corrupted", {
    description = "Corrupted Void Stone",
    tiles = {"default_obsidian.png^[colorize:#FF0044:150"},
    groups = {cracky = 1, level = 3},
    damage_per_second = 3,
    sounds = default.node_sound_stone_defaults(),
    light_source = 4,
})

-- Void crystal blocks
minetest.register_node("nullifier_adventure:void_crystal", {
    description = "Void Crystal",
    tiles = {"default_glass.png^[colorize:#FF00FF:100"},
    paramtype = "light",
    light_source = 14,
    groups = {cracky = 2},
    sounds = default.node_sound_glass_defaults(),
})

-- Portal block
minetest.register_node("nullifier_adventure:void_portal", {
    description = "Void Portal",
    tiles = {
        {
            name = "default_water_source_animated.png^[colorize:#FF00FF:200",
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 2.0,
            },
        },
    },
    drawtype = "liquid",
    paramtype = "light",
    light_source = 10,
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = false,
    is_ground_content = false,
    drop = "",
    drowning = 0,
    liquidtype = "source",
    liquid_alternative_flowing = "nullifier_adventure:void_portal",
    liquid_alternative_source = "nullifier_adventure:void_portal",
    liquid_viscosity = 0,
    post_effect_color = {a = 200, r = 120, g = 0, b = 120},
    groups = {not_in_creative_inventory = 1},
})

-- Portal frame
minetest.register_node("nullifier_adventure:void_portal_frame", {
    description = "Void Portal Frame",
    tiles = {"default_obsidian_block.png^[colorize:#FF00FF:100"},
    paramtype = "light",
    light_source = 8,
    groups = {cracky = 1, level = 3},
    sounds = default.node_sound_stone_defaults(),
})

-- Teleportation on entering portal
minetest.register_abm({
    label = "Void Portal Teleport",
    nodenames = {"nullifier_adventure:void_portal"},
    interval = 1,
    chance = 1,
    action = function(pos, node, active_object_count, active_object_count_wider)
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local node_pos = pos
                
                -- Check if player is actually in the portal node
                if math.abs(player_pos.x - node_pos.x) < 0.9 and
                   math.abs(player_pos.z - node_pos.z) < 0.9 and
                   player_pos.y > node_pos.y - 0.5 and
                   player_pos.y < node_pos.y + 1.5 then
                    
                    local name = obj:get_player_name()
                    
                    -- Teleport to void dimension or back
                    if player_pos.y > -1000 then
                        -- Going to void dimension
                        obj:set_pos(nullifier_adventure.void_spawn)
                        minetest.chat_send_player(name, "You enter the Void Dimension... Beware!")
                        
                        -- Apply void effects
                        obj:set_sky({
                            base_color = "#110011",
                            type = "plain",
                            clouds = false,
                        })
                        
                        -- Play ominous sound
                        minetest.sound_play("default_cool_lava", {
                            to_player = name,
                            gain = 0.5,
                            loop = true,
                        })
                    else
                        -- Returning from void dimension
                        obj:set_pos({x = 0, y = 105, z = 10})
                        minetest.chat_send_player(name, "You escape the Void Dimension!")
                        
                        -- Reset sky
                        obj:set_sky({
                            base_color = nil,
                            type = "regular",
                            clouds = true,
                        })
                    end
                end
            end
        end
    end,
})

-- Create portal structure
function nullifier_adventure.create_void_portal(pos)
    -- Portal frame (5x5)
    for x = -2, 2 do
        for y = 0, 4 do
            for z = -2, 2 do
                local frame_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                
                -- Frame edges
                if (x == -2 or x == 2 or z == -2 or z == 2) or
                   (y == 0 or y == 4) then
                    minetest.set_node(frame_pos, {name = "nullifier_adventure:void_portal_frame"})
                elseif y > 0 and y < 4 and x > -2 and x < 2 and z > -2 and z < 2 then
                    -- Portal interior
                    minetest.set_node(frame_pos, {name = "nullifier_adventure:void_portal"})
                end
            end
        end
    end
    
    -- Add decorative crystals
    local crystal_positions = {
        {x = pos.x - 3, y = pos.y, z = pos.z - 3},
        {x = pos.x + 3, y = pos.y, z = pos.z - 3},
        {x = pos.x - 3, y = pos.y, z = pos.z + 3},
        {x = pos.x + 3, y = pos.y, z = pos.z + 3},
    }
    
    for _, cpos in ipairs(crystal_positions) do
        for y = 0, 2 do
            minetest.set_node({x = cpos.x, y = cpos.y + y, z = cpos.z}, 
                {name = "nullifier_adventure:void_crystal"})
        end
    end
end

-- Generate void dimension terrain
minetest.register_on_generated(function(minp, maxp, seed)
    -- Only generate in void dimension layer
    if maxp.y < VOID_Y_MIN or minp.y > VOID_Y_MAX then
        return
    end
    
    local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
    local area = VoxelArea:new{MinEdge = emin, MaxEdge = emax}
    local data = vm:get_data()
    
    local c_void_stone = minetest.get_content_id("nullifier_adventure:void_stone")
    local c_void_corrupted = minetest.get_content_id("nullifier_adventure:void_stone_corrupted")
    local c_void_crystal = minetest.get_content_id("nullifier_adventure:void_crystal")
    local c_air = minetest.get_content_id("air")
    
    -- Generate twisted terrain
    for z = minp.z, maxp.z do
        for x = minp.x, maxp.x do
            -- Create floating islands
            local island_density = math.sin(x * 0.05) * math.cos(z * 0.05)
            
            for y = minp.y, maxp.y do
                local vi = area:index(x, y, z)
                
                local height_factor = (y - VOID_Y_MIN) / 100
                local noise = math.sin(x * 0.1) * math.cos(z * 0.1) * math.sin(y * 0.2)
                
                if noise + island_density > 0.3 then
                    -- Corrupted areas
                    if math.random(1, 10) == 1 then
                        data[vi] = c_void_corrupted
                    else
                        data[vi] = c_void_stone
                    end
                    
                    -- Random crystals
                    if math.random(1, 100) == 1 then
                        data[vi] = c_void_crystal
                    end
                else
                    data[vi] = c_air
                end
            end
        end
    end
    
    vm:set_data(data)
    vm:write_to_map()
end)

-- Spawn structures in void dimension
local function spawn_void_structures()
    local pos = nullifier_adventure.void_spawn
    
    -- Create spawn platform
    for x = -10, 10 do
        for z = -10, 10 do
            minetest.set_node({x = pos.x + x, y = pos.y - 1, z = pos.z + z}, 
                {name = "nullifier_adventure:void_stone"})
        end
    end
    
    -- Add return portal
    nullifier_adventure.create_void_portal({x = pos.x, y = pos.y, z = pos.z})
    
    -- Add lighting
    for x = -10, 10, 5 do
        for z = -10, 10, 5 do
            minetest.set_node({x = pos.x + x, y = pos.y + 5, z = pos.z + z}, 
                {name = "nullifier_adventure:void_crystal"})
        end
    end
end

-- Initialize void dimension structures
minetest.after(10, spawn_void_structures)

-- Dangerous void creatures
minetest.register_entity("nullifier_adventure:void_wraith", {
    hp_max = 100,
    physical = true,
    collisionbox = {-0.5, 0, -0.5, 0.5, 2, 0.5},
    visual = "mesh",
    visual_size = {x = 1.5, y = 1.5},
    mesh = "character.b3d",
    textures = {"default_obsidian.png^[colorize:#FF00FF:150"},
    makes_footstep_sound = false,
    view_range = 50,
    walk_velocity = 6,
    run_velocity = 12,
    damage = 20,
    armor = 50,
    attack_type = "dogfight",
    glow = 10,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 50})
        self.object:set_nametag_attributes({
            text = "Void Wraith",
            color = "#FF00FF"
        })
        self.state = "attack"
        self.phase_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.phase_timer = self.phase_timer + dtime
        
        -- Phase in and out of reality
        if self.phase_timer > 2 then
            self.phase_timer = 0
            if math.random(1, 3) == 1 then
                -- Phase out
                self.object:set_properties({
                    physical = false,
                    collisionbox = {0, 0, 0, 0, 0, 0},
                })
                
                -- Teleport
                local pos = self.object:get_pos()
                pos.x = pos.x + math.random(-10, 10)
                pos.z = pos.z + math.random(-10, 10)
                self.object:set_pos(pos)
                
                -- Phase back in
                minetest.after(0.5, function()
                    if self.object then
                        self.object:set_properties({
                            physical = true,
                            collisionbox = {-0.5, 0, -0.5, 0.5, 2, 0.5},
                        })
                    end
                end)
            end
        end
        
        -- Attack players
        local pos = self.object:get_pos()
        local all_objects = minetest.get_objects_inside_radius(pos, 30)
        
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 3 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                    
                    -- Void drain effect
                    local player_name = obj:get_player_name()
                    minetest.chat_send_player(player_name, "The void drains your life force!")
                end
                
                -- Chase player
                if dist < 30 then
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = dir.y * 3,
                        z = dir.z * self.run_velocity
                    })
                end
            end
        end
    end,
})

-- Spawn void creatures
local void_spawn_timer = 0
minetest.register_globalstep(function(dtime)
    void_spawn_timer = void_spawn_timer + dtime
    
    if void_spawn_timer > 10 then
        void_spawn_timer = 0
        
        -- Check for players in void dimension
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            local pos = player:get_pos()
            
            if pos.y < VOID_Y_MIN + 200 and pos.y > VOID_Y_MIN then
                -- Spawn void creatures near player
                for i = 1, math.random(1, 3) do
                    local spawn_pos = {
                        x = pos.x + math.random(-30, 30),
                        y = pos.y + math.random(-10, 10),
                        z = pos.z + math.random(-30, 30)
                    }
                    
                    minetest.add_entity(spawn_pos, "nullifier_adventure:void_wraith")
                end
            end
        end
    end
end)