-- Multiple New Dimensions: Nether, End, Underworld
local S = minetest.get_translator("nullifier_adventure")

-- Dimension Y levels
local NETHER_Y_MIN = -20000
local NETHER_Y_MAX = -19000

local END_Y_MIN = -25000
local END_Y_MAX = -24000

local UNDERWORLD_Y_MIN = -35000
local UNDERWORLD_Y_MAX = -34000

-- NETHER DIMENSION

-- Nether blocks
minetest.register_node("nullifier_adventure:netherrack", {
    description = "Netherrack",
    tiles = {"default_dirt.png^[colorize:#AA0000:200"},
    groups = {cracky = 3, flammable = 1},
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:soul_sand", {
    description = "Soul Sand",
    tiles = {"default_sand.png^[colorize:#4C3C2C:200"},
    groups = {crumbly = 3},
    sounds = default.node_sound_sand_defaults(),
    walkable = true,
    movement_speed_multiplier = 0.5, -- Slows movement
})

minetest.register_node("nullifier_adventure:glowstone", {
    description = "Glowstone",
    tiles = {"default_gold_block.png^[colorize:#FFFF88:100"},
    groups = {cracky = 3},
    light_source = 14,
    sounds = default.node_sound_glass_defaults(),
})

minetest.register_node("nullifier_adventure:nether_brick", {
    description = "Nether Brick",
    tiles = {"default_brick.png^[colorize:#330000:200"},
    groups = {cracky = 2},
    sounds = default.node_sound_stone_defaults(),
})

-- Nether Portal
minetest.register_node("nullifier_adventure:nether_portal", {
    description = "Nether Portal",
    tiles = {
        {
            name = "default_water_source_animated.png^[colorize:#AA00AA:200",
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
    light_source = 11,
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = false,
    is_ground_content = false,
    drop = "",
    drowning = 0,
    liquidtype = "source",
    liquid_alternative_flowing = "nullifier_adventure:nether_portal",
    liquid_alternative_source = "nullifier_adventure:nether_portal",
    liquid_viscosity = 0,
    post_effect_color = {a = 200, r = 140, g = 0, b = 140},
    groups = {not_in_creative_inventory = 1},
    
    on_construct = function(pos)
        minetest.get_node_timer(pos):start(1)
    end,
    
    on_timer = function(pos, elapsed)
        -- Teleport players
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                
                if player_pos.y > -5000 then
                    -- Go to Nether
                    obj:set_pos({x = player_pos.x, y = NETHER_Y_MIN + 50, z = player_pos.z})
                    local name = obj:get_player_name()
                    minetest.chat_send_player(name, "Welcome to the Nether!")
                    
                    -- Nether effects
                    obj:set_sky({
                        base_color = "#330000",
                        type = "plain",
                        clouds = false,
                    })
                else
                    -- Return from Nether
                    obj:set_pos({x = player_pos.x, y = 105, z = player_pos.z})
                    obj:set_sky({
                        base_color = nil,
                        type = "regular",
                        clouds = true,
                    })
                end
            end
        end
        return true
    end,
})

-- END DIMENSION

-- End blocks
minetest.register_node("nullifier_adventure:end_stone", {
    description = "End Stone",
    tiles = {"default_sandstone.png^[colorize:#FFFFAA:100"},
    groups = {cracky = 3},
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:purpur_block", {
    description = "Purpur Block",
    tiles = {"default_clay.png^[colorize:#AA77AA:150"},
    groups = {cracky = 2},
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:chorus_plant", {
    description = "Chorus Plant",
    drawtype = "plantlike",
    tiles = {"default_dry_shrub.png^[colorize:#AA77AA:200"},
    paramtype = "light",
    walkable = false,
    groups = {snappy = 3, flammable = 2},
    sounds = default.node_sound_leaves_defaults(),
    
    on_rightclick = function(pos, node, clicker)
        -- Teleport randomly
        local new_pos = {
            x = pos.x + math.random(-10, 10),
            y = pos.y + math.random(-5, 5),
            z = pos.z + math.random(-10, 10)
        }
        clicker:set_pos(new_pos)
        minetest.sound_play("default_grass_footstep", {pos = new_pos})
    end,
})

-- End Portal
minetest.register_node("nullifier_adventure:end_portal", {
    description = "End Portal",
    tiles = {"default_obsidian.png^[colorize:#000044:200"},
    drawtype = "liquid",
    paramtype = "light",
    walkable = false,
    pointable = false,
    buildable_to = false,
    is_ground_content = false,
    drop = "",
    drowning = 0,
    liquidtype = "source",
    liquid_alternative_flowing = "nullifier_adventure:end_portal",
    liquid_alternative_source = "nullifier_adventure:end_portal",
    post_effect_color = {a = 255, r = 0, g = 0, b = 20},
    groups = {not_in_creative_inventory = 1},
    
    on_construct = function(pos)
        -- Instant teleport
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:set_pos({x = 0, y = END_Y_MIN + 50, z = 0})
                obj:set_sky({
                    base_color = "#000011",
                    type = "plain",
                    clouds = false,
                })
                minetest.chat_send_player(obj:get_player_name(), "You enter the End dimension...")
            end
        end
    end,
})

-- UNDERWORLD DIMENSION

-- Underworld blocks
minetest.register_node("nullifier_adventure:brimstone", {
    description = "Brimstone",
    tiles = {"default_stone.png^[colorize:#FF0000:100^[colorize:#000000:50"},
    groups = {cracky = 2},
    damage_per_second = 1,
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:soul_stone", {
    description = "Soul Stone",
    tiles = {"default_stone.png^[colorize:#0000FF:100"},
    groups = {cracky = 3},
    light_source = 5,
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:blood_stone", {
    description = "Blood Stone",
    tiles = {"default_stone.png^[colorize:#AA0000:200"},
    groups = {cracky = 2},
    sounds = default.node_sound_stone_defaults(),
    drop = {
        max_items = 2,
        items = {
            {items = {"nullifier_adventure:blood_gem"}, rarity = 5},
            {items = {"nullifier_adventure:blood_stone"}}
        }
    },
})

-- Underworld Portal
minetest.register_node("nullifier_adventure:underworld_portal", {
    description = "Underworld Portal",
    tiles = {
        {
            name = "default_lava_source_animated.png^[colorize:#000000:150",
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 3.0,
            },
        },
    },
    drawtype = "liquid",
    paramtype = "light",
    light_source = 8,
    walkable = false,
    pointable = false,
    buildable_to = false,
    damage_per_second = 2,
    liquidtype = "source",
    liquid_alternative_flowing = "nullifier_adventure:underworld_portal",
    liquid_alternative_source = "nullifier_adventure:underworld_portal",
    post_effect_color = {a = 220, r = 50, g = 0, b = 0},
    groups = {not_in_creative_inventory = 1},
    
    on_construct = function(pos)
        minetest.get_node_timer(pos):start(1)
    end,
    
    on_timer = function(pos, elapsed)
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:set_pos({x = 0, y = UNDERWORLD_Y_MIN + 50, z = 0})
                obj:set_sky({
                    base_color = "#220000",
                    type = "plain",
                    clouds = false,
                })
                
                -- Underworld curse
                local name = obj:get_player_name()
                minetest.chat_send_player(name, "You descend into the Underworld... Your soul feels heavy.")
                obj:set_physics_override({
                    gravity = 1.5,
                })
            end
        end
        return true
    end,
})

-- Dimension generation
minetest.register_on_generated(function(minp, maxp, seed)
    local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
    local area = VoxelArea:new{MinEdge = emin, MaxEdge = emax}
    local data = vm:get_data()
    
    -- NETHER GENERATION
    if maxp.y <= NETHER_Y_MAX and minp.y >= NETHER_Y_MIN then
        local c_netherrack = minetest.get_content_id("nullifier_adventure:netherrack")
        local c_lava = minetest.get_content_id("default:lava_source")
        local c_glowstone = minetest.get_content_id("nullifier_adventure:glowstone")
        local c_soul_sand = minetest.get_content_id("nullifier_adventure:soul_sand")
        local c_air = minetest.get_content_id("air")
        
        for z = minp.z, maxp.z do
            for x = minp.x, maxp.x do
                for y = minp.y, maxp.y do
                    local vi = area:index(x, y, z)
                    
                    -- Cave-like generation
                    local density = math.sin(x * 0.05) * math.cos(z * 0.05) + math.sin(y * 0.1)
                    
                    if density > 0.2 then
                        data[vi] = c_netherrack
                        
                        -- Random ores
                        if math.random(1, 100) == 1 then
                            data[vi] = c_glowstone
                        elseif math.random(1, 50) == 1 then
                            data[vi] = c_soul_sand
                        end
                    elseif y < NETHER_Y_MIN + 10 and math.random(1, 3) == 1 then
                        -- Lava lakes at bottom
                        data[vi] = c_lava
                    else
                        data[vi] = c_air
                    end
                end
            end
        end
    end
    
    -- END GENERATION
    if maxp.y <= END_Y_MAX and minp.y >= END_Y_MIN then
        local c_end_stone = minetest.get_content_id("nullifier_adventure:end_stone")
        local c_air = minetest.get_content_id("air")
        local c_purpur = minetest.get_content_id("nullifier_adventure:purpur_block")
        
        for z = minp.z, maxp.z do
            for x = minp.x, maxp.x do
                for y = minp.y, maxp.y do
                    local vi = area:index(x, y, z)
                    
                    -- Floating islands
                    local dist = math.sqrt(x*x + z*z)
                    local height = math.sin(dist * 0.01) * 20 + END_Y_MIN + 30
                    
                    if y < height and y > height - 10 then
                        data[vi] = c_end_stone
                        
                        -- Purpur structures
                        if math.random(1, 50) == 1 then
                            data[vi] = c_purpur
                        end
                    else
                        data[vi] = c_air
                    end
                end
            end
        end
    end
    
    -- UNDERWORLD GENERATION
    if maxp.y <= UNDERWORLD_Y_MAX and minp.y >= UNDERWORLD_Y_MIN then
        local c_brimstone = minetest.get_content_id("nullifier_adventure:brimstone")
        local c_soul_stone = minetest.get_content_id("nullifier_adventure:soul_stone")
        local c_blood_stone = minetest.get_content_id("nullifier_adventure:blood_stone")
        local c_lava = minetest.get_content_id("default:lava_source")
        local c_air = minetest.get_content_id("air")
        
        for z = minp.z, maxp.z do
            for x = minp.x, maxp.x do
                for y = minp.y, maxp.y do
                    local vi = area:index(x, y, z)
                    
                    -- Hellish terrain
                    local noise = math.sin(x * 0.1) * math.cos(z * 0.1) + math.random() * 0.2
                    
                    if y < UNDERWORLD_Y_MIN + 20 + noise * 10 then
                        if math.random(1, 10) == 1 then
                            data[vi] = c_blood_stone
                        elseif math.random(1, 20) == 1 then
                            data[vi] = c_soul_stone
                        else
                            data[vi] = c_brimstone
                        end
                    elseif y < UNDERWORLD_Y_MIN + 10 then
                        data[vi] = c_lava
                    else
                        data[vi] = c_air
                    end
                end
            end
        end
    end
    
    vm:set_data(data)
    vm:write_to_map()
end)

-- Dimension-specific mobs

-- Nether Mobs
minetest.register_entity("nullifier_adventure:ghast", {
    hp_max = 100,
    physical = true,
    collisionbox = {-2, -2, -2, 2, 2, 2},
    visual = "sprite",
    visual_size = {x = 4, y = 4},
    textures = {"wool_white.png"},
    makes_footstep_sound = false,
    walk_velocity = 0,
    run_velocity = 0,
    fly = true,
    fly_in = "air",
    damage = 15,
    armor = 80,
    glow = 5,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        self.shoot_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.shoot_timer = self.shoot_timer + dtime
        
        -- Float around
        local pos = self.object:get_pos()
        self.object:set_velocity({
            x = math.sin(minetest.get_gametime()) * 2,
            y = math.cos(minetest.get_gametime() * 0.5),
            z = math.cos(minetest.get_gametime()) * 2
        })
        
        -- Shoot fireballs
        if self.shoot_timer > 3 then
            self.shoot_timer = 0
            
            local objs = minetest.get_objects_inside_radius(pos, 30)
            for _, obj in ipairs(objs) do
                if obj:is_player() then
                    local player_pos = obj:get_pos()
                    local dir = vector.direction(pos, player_pos)
                    
                    local fireball = minetest.add_entity(pos, "nullifier_adventure:ghast_fireball")
                    if fireball then
                        fireball:set_velocity(vector.multiply(dir, 10))
                    end
                    
                    -- Ghast scream
                    minetest.sound_play("default_dug_metal", {
                        pos = pos,
                        gain = 2.0,
                        max_hear_distance = 50,
                    })
                    break
                end
            end
        end
    end,
})

minetest.register_entity("nullifier_adventure:ghast_fireball", {
    physical = true,
    collisionbox = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5},
    visual = "sprite",
    visual_size = {x = 2, y = 2},
    textures = {"default_furnace_fire_fg.png"},
    glow = 14,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Fire trail
        minetest.add_particlespawner({
            amount = 10,
            time = 0.1,
            minpos = pos,
            maxpos = pos,
            minvel = {x = -1, y = -1, z = -1},
            maxvel = {x = 1, y = 1, z = 1},
            texture = "default_furnace_fire_fg.png",
        })
        
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            -- Big explosion
            tnt.boom(pos, {radius = 5, damage_radius = 10})
            self.object:remove()
        end
    end,
})

-- End Mobs
minetest.register_entity("nullifier_adventure:enderman", {
    hp_max = 80,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 2.8, 0.3},
    visual = "mesh",
    visual_size = {x = 1, y = 1.5},
    mesh = "character.b3d",
    textures = {"default_obsidian.png"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 6,
    damage = 10,
    armor = 60,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 60})
        self.teleport_timer = 0
        self.angry = false
    end,
    
    on_step = function(self, dtime)
        self.teleport_timer = self.teleport_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Check if player is looking at enderman
        local objs = minetest.get_objects_inside_radius(pos, 20)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                player_pos.y = player_pos.y + 1.5
                
                local look_dir = obj:get_look_dir()
                local eye_pos = vector.add(player_pos, vector.multiply(look_dir, 0.1))
                local to_enderman = vector.direction(eye_pos, pos)
                
                local dot = vector.dot(look_dir, to_enderman)
                
                if dot > 0.9 then
                    -- Player is looking at enderman!
                    self.angry = true
                    minetest.sound_play("default_break_glass", {
                        pos = pos,
                        gain = 2.0,
                        pitch = 0.5,
                    })
                end
                
                if self.angry then
                    -- Attack
                    local dist = vector.distance(pos, player_pos)
                    if dist < 2 then
                        obj:punch(self.object, 1.0, {
                            full_punch_interval = 1.0,
                            damage_groups = {fleshy = self.damage}
                        })
                    else
                        -- Chase
                        local dir = vector.direction(pos, player_pos)
                        self.object:set_velocity({
                            x = dir.x * self.run_velocity,
                            y = self.object:get_velocity().y,
                            z = dir.z * self.run_velocity
                        })
                    end
                end
            end
        end
        
        -- Teleport
        if self.teleport_timer > 3 then
            self.teleport_timer = 0
            
            local new_pos = {
                x = pos.x + math.random(-15, 15),
                y = pos.y + math.random(-5, 5),
                z = pos.z + math.random(-15, 15)
            }
            
            -- Teleport particles
            minetest.add_particlespawner({
                amount = 30,
                time = 0.2,
                minpos = pos,
                maxpos = pos,
                texture = "default_mese_crystal_fragment.png^[colorize:#440044:200",
            })
            
            self.object:set_pos(new_pos)
            
            minetest.add_particlespawner({
                amount = 30,
                time = 0.2,
                minpos = new_pos,
                maxpos = new_pos,
                texture = "default_mese_crystal_fragment.png^[colorize:#440044:200",
            })
        end
    end,
})

-- Create portal structures
function nullifier_adventure.create_nether_portal(pos)
    -- Build obsidian frame
    for y = 0, 4 do
        for x = -1, 1 do
            if x == -1 or x == 1 or y == 0 or y == 4 then
                minetest.set_node({x = pos.x + x, y = pos.y + y, z = pos.z}, 
                    {name = "default:obsidian"})
            else
                minetest.set_node({x = pos.x + x, y = pos.y + y, z = pos.z}, 
                    {name = "nullifier_adventure:nether_portal"})
            end
        end
    end
end

function nullifier_adventure.create_end_portal(pos)
    -- Create end portal frame in ground
    for x = -2, 2 do
        for z = -2, 2 do
            if math.abs(x) == 2 or math.abs(z) == 2 then
                minetest.set_node({x = pos.x + x, y = pos.y, z = pos.z + z}, 
                    {name = "nullifier_adventure:end_stone"})
            else
                minetest.set_node({x = pos.x + x, y = pos.y, z = pos.z + z}, 
                    {name = "nullifier_adventure:end_portal"})
            end
        end
    end
end

function nullifier_adventure.create_underworld_portal(pos)
    -- Ritual circle
    for i = 0, 7 do
        local angle = i * math.pi / 4
        local x = math.floor(math.cos(angle) * 3 + 0.5)
        local z = math.floor(math.sin(angle) * 3 + 0.5)
        
        minetest.set_node({x = pos.x + x, y = pos.y, z = pos.z + z}, 
            {name = "nullifier_adventure:blood_stone"})
    end
    
    -- Portal in center
    for x = -1, 1 do
        for z = -1, 1 do
            minetest.set_node({x = pos.x + x, y = pos.y, z = pos.z + z}, 
                {name = "nullifier_adventure:underworld_portal"})
        end
    end
end

-- Auto-spawn dimension portals
minetest.after(10, function()
    -- Nether portal
    nullifier_adventure.create_nether_portal({x = -20, y = 100, z = 0})
    minetest.chat_send_all("A NETHER PORTAL has opened to the left of spawn!")
    
    -- End portal
    nullifier_adventure.create_end_portal({x = 0, y = 99, z = 20})
    minetest.chat_send_all("An END PORTAL has opened behind spawn!")
    
    -- Underworld portal
    nullifier_adventure.create_underworld_portal({x = 0, y = 99, z = -20})
    minetest.chat_send_all("An UNDERWORLD PORTAL has opened in front of spawn!")
end)