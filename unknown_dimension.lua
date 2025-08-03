-- The ??? Unknown Dimension
local S = minetest.get_translator("nullifier_adventure")

-- Unknown dimension Y levels
local UNKNOWN_Y_MIN = -40000
local UNKNOWN_Y_MAX = -39000

-- Unknown blocks
minetest.register_node("nullifier_adventure:unknown_matter", {
    description = "??? Unknown Matter",
    tiles = {
        {
            name = "default_water_source_animated.png^[colorize:#000000:200^[colorize:#FFFFFF:50",
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 2.0,
            },
        },
    },
    groups = {cracky = 1, level = 3},
    light_source = 7,
    damage_per_second = 3,
    sounds = default.node_sound_stone_defaults(),
    walkable = true,
    
    on_punch = function(pos, node, puncher)
        -- Random effect
        local effects = math.random(1, 5)
        
        if effects == 1 then
            -- Teleport randomly
            puncher:set_pos({
                x = pos.x + math.random(-50, 50),
                y = pos.y + math.random(-10, 10),
                z = pos.z + math.random(-50, 50)
            })
        elseif effects == 2 then
            -- Spawn random mob
            local mobs = {
                "nullifier_adventure:void_wraith",
                "nullifier_adventure:spider",
                "nullifier_adventure:creeper"
            }
            minetest.add_entity(pos, mobs[math.random(1, #mobs)])
        elseif effects == 3 then
            -- Explosion
            tnt.boom(pos, {radius = 5})
        elseif effects == 4 then
            -- Transform into different block
            local blocks = {
                "default:mese",
                "default:diamondblock",
                "nullifier_adventure:void_stone"
            }
            minetest.set_node(pos, {name = blocks[math.random(1, #blocks)]})
        else
            -- Heal or damage randomly
            if math.random(1, 2) == 1 then
                puncher:set_hp(puncher:get_hp() + 10)
            else
                puncher:set_hp(puncher:get_hp() - 10)
            end
        end
    end,
})

minetest.register_node("nullifier_adventure:question_block", {
    description = "??? Question Block",
    tiles = {"default_gold_block.png^[colorize:#FF00FF:100^default_mese_crystal.png"},
    groups = {cracky = 2},
    light_source = 10,
    sounds = default.node_sound_stone_defaults(),
    
    on_rightclick = function(pos, node, clicker)
        -- Random reward or punishment
        local outcome = math.random(1, 10)
        local name = clicker:get_player_name()
        
        if outcome <= 3 then
            -- Good outcome
            local items = {
                "default:diamondblock 5",
                "nullifier_adventure:void_essence 10",
                "nullifier_adventure:fire_staff",
                "default:mese 20"
            }
            
            local inv = clicker:get_inventory()
            inv:add_item("main", items[math.random(1, #items)])
            minetest.chat_send_player(name, "The ??? grants you a gift!")
            
        elseif outcome <= 6 then
            -- Neutral outcome
            minetest.chat_send_player(name, "The ??? remains silent...")
            
        else
            -- Bad outcome
            local punishments = math.random(1, 4)
            
            if punishments == 1 then
                -- Spawn boss
                minetest.add_entity(pos, "nullifier_adventure:unknown_guardian")
                minetest.chat_send_player(name, "You've awakened the Unknown Guardian!")
            elseif punishments == 2 then
                -- Teleport to void
                clicker:set_pos({x = pos.x, y = UNKNOWN_Y_MIN + 10, z = pos.z})
                minetest.chat_send_player(name, "The ??? banishes you!")
            elseif punishments == 3 then
                -- Remove items
                local inv = clicker:get_inventory()
                inv:set_list("main", {})
                minetest.chat_send_player(name, "The ??? takes everything!")
            else
                -- Transform area
                for x = -5, 5 do
                    for y = -5, 5 do
                        for z = -5, 5 do
                            local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                            if math.random(1, 2) == 1 then
                                minetest.set_node(p, {name = "nullifier_adventure:darkmatter_source"})
                            end
                        end
                    end
                end
            end
        end
        
        -- Remove the block
        minetest.set_node(pos, {name = "air"})
    end,
})

-- Portal to ??? Unknown
minetest.register_node("nullifier_adventure:unknown_portal", {
    description = "Portal to ??? Unknown",
    tiles = {
        {
            name = "default_water_source_animated.png^[colorize:#FFFFFF:100^[colorize:#000000:100",
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 1.0,
            },
        },
    },
    drawtype = "liquid",
    paramtype = "light",
    light_source = 8,
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = false,
    is_ground_content = false,
    drop = "",
    drowning = 0,
    liquidtype = "source",
    liquid_alternative_flowing = "nullifier_adventure:unknown_portal",
    liquid_alternative_source = "nullifier_adventure:unknown_portal",
    liquid_viscosity = 0,
    post_effect_color = {a = 255, r = 128, g = 128, b = 128},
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
                
                if player_pos.y > -10000 then
                    -- Go to Unknown
                    obj:set_pos({x = 0, y = UNKNOWN_Y_MIN + 50, z = 0})
                    local name = obj:get_player_name()
                    minetest.chat_send_player(name, "You enter the ??? Unknown...")
                    minetest.chat_send_player(name, "Reality has no meaning here.")
                    
                    -- Glitchy effects
                    obj:set_sky({
                        base_color = "#808080",
                        type = "plain",
                        clouds = false,
                    })
                    
                    -- Random physics
                    obj:set_physics_override({
                        speed = math.random() * 2,
                        jump = math.random() * 2,
                        gravity = math.random() * 2 - 0.5,
                    })
                else
                    -- Return from Unknown
                    obj:set_pos({x = 0, y = 105, z = 0})
                    obj:set_sky({
                        base_color = nil,
                        type = "regular",
                        clouds = true,
                    })
                    obj:set_physics_override({
                        speed = 1.0,
                        jump = 1.0,
                        gravity = 1.0,
                    })
                end
            end
        end
        return true
    end,
})

-- Unknown Guardian
minetest.register_entity("nullifier_adventure:unknown_guardian", {
    hp_max = 5000,
    physical = true,
    collisionbox = {-3, 0, -3, 3, 8, 3},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 6, y = 7},
    textures = {"default_cloud.png^[colorize:#000000:150^[colorize:#FFFFFF:50"},
    makes_footstep_sound = false,
    walk_velocity = 5,
    run_velocity = 10,
    fly = true,
    damage = 60,
    armor = 30,
    glow = 10,
    
    -- Properties that constantly change
    form_timer = 0,
    ability_timer = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 30})
        self.object:set_nametag_attributes({
            text = "??? UNKNOWN GUARDIAN ???",
            color = "#808080"
        })
        self.object:set_acceleration({x = 0, y = 0, z = 0})
    end,
    
    on_step = function(self, dtime)
        self.form_timer = self.form_timer + dtime
        self.ability_timer = self.ability_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Constantly change form
        if self.form_timer > 2 then
            self.form_timer = 0
            
            -- Random size
            local size = math.random(3, 10)
            self.object:set_properties({
                visual_size = {x = size, y = size},
            })
            
            -- Random texture
            local textures = {
                "default_obsidian.png",
                "default_mese_block.png",
                "wool_white.png",
                "default_lava.png",
                "default_ice.png"
            }
            
            self.object:set_properties({
                textures = {textures[math.random(1, #textures)] .. "^[colorize:#" .. 
                    string.format("%06X", math.random(0, 0xFFFFFF)) .. ":150"},
            })
        end
        
        -- Random abilities
        if self.ability_timer > 1 then
            self.ability_timer = 0
            
            local ability = math.random(1, 10)
            
            if ability == 1 then
                -- Teleport everyone
                local players = minetest.get_connected_players()
                for _, player in ipairs(players) do
                    player:set_pos({
                        x = player:get_pos().x + math.random(-30, 30),
                        y = player:get_pos().y,
                        z = player:get_pos().z + math.random(-30, 30)
                    })
                end
                
            elseif ability == 2 then
                -- Invert gravity
                local objs = minetest.get_objects_inside_radius(pos, 50)
                for _, obj in ipairs(objs) do
                    if obj:is_player() then
                        obj:add_velocity({x = 0, y = 30, z = 0})
                    end
                end
                
            elseif ability == 3 then
                -- Spawn question blocks
                for i = 1, 10 do
                    local block_pos = {
                        x = pos.x + math.random(-20, 20),
                        y = pos.y + math.random(-5, 5),
                        z = pos.z + math.random(-20, 20)
                    }
                    
                    if minetest.get_node(block_pos).name == "air" then
                        minetest.set_node(block_pos, {name = "nullifier_adventure:question_block"})
                    end
                end
                
            elseif ability == 4 then
                -- Reality glitch - swap blocks
                for x = -20, 20, 5 do
                    for y = -10, 10, 5 do
                        for z = -20, 20, 5 do
                            local p1 = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                            local p2 = {x = pos.x - x, y = pos.y - y, z = pos.z - z}
                            
                            local node1 = minetest.get_node(p1)
                            local node2 = minetest.get_node(p2)
                            
                            minetest.set_node(p1, node2)
                            minetest.set_node(p2, node1)
                        end
                    end
                end
                
            elseif ability == 5 then
                -- Time distortion
                minetest.chat_send_all("TIME DISTORTION DETECTED!")
                -- Speed up everything
                minetest.settings:set("time_speed", 1000)
                
                minetest.after(5, function()
                    minetest.settings:set("time_speed", 72)
                end)
                
            else
                -- Basic attack - ??? projectiles
                local players = minetest.get_connected_players()
                for _, player in ipairs(players) do
                    local player_pos = player:get_pos()
                    if vector.distance(pos, player_pos) < 50 then
                        local dir = vector.direction(pos, player_pos)
                        
                        local proj = minetest.add_entity(pos, "nullifier_adventure:unknown_projectile")
                        if proj then
                            proj:set_velocity(vector.multiply(dir, 20))
                        end
                    end
                end
            end
        end
        
        -- Erratic movement
        self.object:set_velocity({
            x = math.random(-10, 10),
            y = math.random(-5, 5),
            z = math.random(-10, 10)
        })
    end,
})

-- Unknown Projectile
minetest.register_entity("nullifier_adventure:unknown_projectile", {
    physical = true,
    collisionbox = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5},
    visual = "sprite",
    visual_size = {x = 2, y = 2},
    textures = {"default_mese_crystal.png^[colorize:#808080:200"},
    glow = 10,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Glitch trail
        minetest.add_particlespawner({
            amount = 10,
            time = 0.1,
            minpos = pos,
            maxpos = pos,
            texture = "default_mese_crystal_fragment.png^[colorize:#" .. 
                string.format("%06X", math.random(0, 0xFFFFFF)) .. ":200",
            glow = 10,
        })
        
        -- Random behavior
        if math.random(1, 10) == 1 then
            -- Change direction
            self.object:set_velocity({
                x = math.random(-20, 20),
                y = math.random(-20, 20),
                z = math.random(-20, 20)
            })
        end
        
        -- Hit detection
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                -- Random effect
                local effect = math.random(1, 5)
                local name = obj:get_player_name()
                
                if effect == 1 then
                    obj:set_hp(1)
                    minetest.chat_send_player(name, "??? sets your health to 1!")
                elseif effect == 2 then
                    obj:set_hp(obj:get_properties().hp_max)
                    minetest.chat_send_player(name, "??? fully heals you!")
                elseif effect == 3 then
                    local inv = obj:get_inventory()
                    inv:add_item("main", "default:diamondblock 10")
                    minetest.chat_send_player(name, "??? gives you diamonds!")
                elseif effect == 4 then
                    obj:set_pos({x = 0, y = 100, z = 0})
                    minetest.chat_send_player(name, "??? teleports you to spawn!")
                else
                    -- Swap inventory randomly
                    local inv = obj:get_inventory()
                    local list = inv:get_list("main")
                    
                    for i = 1, 10 do
                        local idx1 = math.random(1, #list)
                        local idx2 = math.random(1, #list)
                        list[idx1], list[idx2] = list[idx2], list[idx1]
                    end
                    
                    inv:set_list("main", list)
                    minetest.chat_send_player(name, "??? scrambles your inventory!")
                end
                
                self.object:remove()
                return
            end
        end
        
        -- Collision with nodes
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            -- Random block transformation
            minetest.set_node(pos, {name = "nullifier_adventure:unknown_matter"})
            self.object:remove()
        end
    end,
})

-- Generate ??? Unknown dimension
minetest.register_on_generated(function(minp, maxp, seed)
    if maxp.y > UNKNOWN_Y_MAX or minp.y < UNKNOWN_Y_MIN then
        return
    end
    
    local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
    local area = VoxelArea:new{MinEdge = emin, MaxEdge = emax}
    local data = vm:get_data()
    
    local c_unknown = minetest.get_content_id("nullifier_adventure:unknown_matter")
    local c_question = minetest.get_content_id("nullifier_adventure:question_block")
    local c_air = minetest.get_content_id("air")
    
    for z = minp.z, maxp.z do
        for x = minp.x, maxp.x do
            for y = minp.y, maxp.y do
                local vi = area:index(x, y, z)
                
                -- Completely random generation
                local rand = math.random()
                
                if rand < 0.3 then
                    data[vi] = c_unknown
                elseif rand < 0.31 then
                    data[vi] = c_question
                else
                    data[vi] = c_air
                end
                
                -- Random floating islands
                if math.random(1, 1000) == 1 then
                    -- Create sphere of unknown matter
                    local radius = math.random(5, 15)
                    for dx = -radius, radius do
                        for dy = -radius, radius do
                            for dz = -radius, radius do
                                if dx*dx + dy*dy + dz*dz <= radius*radius then
                                    local island_vi = area:index(x + dx, y + dy, z + dz)
                                    if island_vi then
                                        data[island_vi] = c_unknown
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    vm:set_data(data)
    vm:write_to_map()
end)

-- Create portal to Unknown
function nullifier_adventure.create_unknown_portal(pos)
    -- Portal structure
    for y = 0, 5 do
        for x = -2, 2 do
            for z = -2, 2 do
                local portal_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                
                if (x == -2 or x == 2 or z == -2 or z == 2) or (y == 0 or y == 5) then
                    minetest.set_node(portal_pos, {name = "nullifier_adventure:unknown_matter"})
                else
                    minetest.set_node(portal_pos, {name = "nullifier_adventure:unknown_portal"})
                end
            end
        end
    end
    
    minetest.chat_send_all("A PORTAL TO THE ??? UNKNOWN HAS OPENED!")
    minetest.chat_send_all("Enter at your own risk - reality has no rules there!")
end

-- Weapon fragments in Unknown
minetest.register_node("nullifier_adventure:weapon_fragment", {
    description = "Dimension Destroyer Fragment",
    tiles = {"default_mese_block.png^[colorize:#FF0000:200^[crack:2"},
    groups = {cracky = 1, level = 3},
    light_source = 10,
    damage_per_second = 10,
    
    on_rightclick = function(pos, node, clicker)
        local name = clicker:get_player_name()
        minetest.chat_send_player(name, 
            "This fragment still pulses with destructive power...")
        
        -- Give power boost
        clicker:set_physics_override({
            speed = 3.0,
            jump = 3.0,
        })
        
        minetest.after(30, function()
            if clicker then
                clicker:set_physics_override({
                    speed = 1.0,
                    jump = 1.0,
                })
            end
        end)
        
        minetest.set_node(pos, {name = "air"})
    end,
})

-- Spawn weapon fragments in Unknown
minetest.register_abm({
    label = "Weapon fragment spawning",
    nodenames = {"nullifier_adventure:unknown_matter"},
    interval = 300,
    chance = 1000,
    action = function(pos, node)
        if pos.y < UNKNOWN_Y_MIN + 200 and pos.y > UNKNOWN_Y_MIN then
            local above = {x = pos.x, y = pos.y + 1, z = pos.z}
            if minetest.get_node(above).name == "air" then
                minetest.set_node(above, {name = "nullifier_adventure:weapon_fragment"})
            end
        end
    end,
})