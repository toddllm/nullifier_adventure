-- Enhanced Nullifier Boss Implementation with Command Blocks
local S = minetest.get_translator("nullifier_adventure")

-- Command Block positions around the boss arena
nullifier_adventure.command_blocks = {}
nullifier_adventure.nullifier_defeated = false

-- Enhanced Nullifier Boss
minetest.register_entity("nullifier_adventure:nullifier_enhanced", {
    hp_max = 10000,
    physical = true,
    collisionbox = {-5, 0, -5, 5, 15, 5},
    visual = "mesh",
    visual_size = {x = 10, y = 10},
    mesh = "character.b3d",
    textures = {"nullifier_texture.png"},
    makes_footstep_sound = true,
    view_range = 100,
    walk_velocity = 3,
    run_velocity = 6,
    damage = 30,
    armor = 20,
    attack_type = "dogfight",
    drops = {
        {name = "nullifier_adventure:nullifier_core", chance = 1, min = 1, max = 1},
        {name = "nullifier_adventure:master_crystal", chance = 1, min = 5, max = 10},
    },
    
    -- Enhanced properties
    wither_range = 50,
    null_spawn_timer = 0,
    destroy_timer = 0,
    enderman_spawn_timer = 0,
    attack_pattern_timer = 0,
    current_phase = 1,
    invulnerable = true, -- Can only be damaged by destroying command blocks
    command_blocks_destroyed = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({immortal = 1}) -- Immune to direct damage
        self.object:set_nametag_attributes({
            text = "NULLIFIER - Destroyer of Worlds [Invulnerable]",
            color = "#FF0000"
        })
        self.state = "walk"
        self.attack = nil
        self.v_start = false
        self.timer = 0
        
        -- Make it glow ominously
        self.object:set_properties({
            glow = 14,
        })
        
        -- Spawn command blocks around the arena
        self:spawn_command_blocks()
    end,
    
    spawn_command_blocks = function(self)
        local pos = self.object:get_pos()
        nullifier_adventure.command_blocks = {}
        
        -- Spawn 10 command blocks in a circle around the boss
        for i = 1, 10 do
            local angle = (i - 1) * (2 * math.pi / 10)
            local radius = 30
            local block_pos = {
                x = pos.x + radius * math.cos(angle),
                y = pos.y + 5,
                z = pos.z + radius * math.sin(angle)
            }
            
            minetest.set_node(block_pos, {name = "nullifier_adventure:command_block"})
            table.insert(nullifier_adventure.command_blocks, block_pos)
            
            -- Add protective barrier
            for y = -2, 2 do
                for x = -1, 1 do
                    for z = -1, 1 do
                        if not (x == 0 and y == 0 and z == 0) then
                            local barrier_pos = {
                                x = block_pos.x + x,
                                y = block_pos.y + y,
                                z = block_pos.z + z
                            }
                            minetest.set_node(barrier_pos, {name = "nullifier_adventure:nullifier_barrier"})
                        end
                    end
                end
            end
        end
        
        minetest.chat_send_all("10 Command Blocks have spawned! Destroy them all to make the Nullifier vulnerable!")
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Check if all command blocks are destroyed
        if self.invulnerable and self.command_blocks_destroyed >= 10 then
            self.invulnerable = false
            self.object:set_armor_groups({fleshy = 50})
            self.object:set_nametag_attributes({
                text = "NULLIFIER - Destroyer of Worlds [VULNERABLE!]",
                color = "#FFFF00"
            })
            minetest.chat_send_all("THE NULLIFIER IS NOW VULNERABLE! ATTACK!")
        end
        
        -- Spawn Endermen periodically
        self.enderman_spawn_timer = self.enderman_spawn_timer + dtime
        if self.enderman_spawn_timer > 8 then
            self.enderman_spawn_timer = 0
            local pos = self.object:get_pos()
            for i = 1, math.random(3, 6) do
                local spawn_pos = {
                    x = pos.x + math.random(-10, 10),
                    y = pos.y,
                    z = pos.z + math.random(-10, 10)
                }
                minetest.add_entity(spawn_pos, "nullifier_adventure:nullifier_enderman")
            end
            minetest.chat_send_all("The Nullifier summons Endermen!")
        end
        
        -- Spawn Null minions
        self.null_spawn_timer = self.null_spawn_timer + dtime
        if self.null_spawn_timer > 10 then
            self.null_spawn_timer = 0
            local pos = self.object:get_pos()
            for i = 1, math.random(4, 8) do
                local spawn_pos = {
                    x = pos.x + math.random(-15, 15),
                    y = pos.y,
                    z = pos.z + math.random(-15, 15)
                }
                minetest.add_entity(spawn_pos, "nullifier_adventure:null_minion")
            end
        end
        
        -- Enhanced attack patterns
        self.attack_pattern_timer = self.attack_pattern_timer + dtime
        if self.attack_pattern_timer > 5 then
            self.attack_pattern_timer = 0
            self:execute_attack_pattern()
        end
        
        -- Wither effect
        self.destroy_timer = self.destroy_timer + dtime
        if self.destroy_timer > 1 then
            self.destroy_timer = 0
            self:wither_environment()
        end
        
        -- Basic movement and targeting
        self:basic_ai(dtime)
    end,
    
    execute_attack_pattern = function(self)
        local pos = self.object:get_pos()
        local pattern = math.random(1, 5)
        
        if pattern == 1 then
            -- Void Blast - Area damage
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 50 then
                    player:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 10}
                    })
                    -- Add void particles
                    minetest.add_particlespawner({
                        amount = 50,
                        time = 0.5,
                        minpos = player_pos,
                        maxpos = player_pos,
                        minvel = {x = -5, y = -5, z = -5},
                        maxvel = {x = 5, y = 5, z = 5},
                        texture = "default_obsidian.png",
                    })
                end
            end
            minetest.chat_send_all("The Nullifier unleashes a Void Blast!")
            
        elseif pattern == 2 then
            -- Null Wave - Converts nearby blocks
            for x = -20, 20, 2 do
                for z = -20, 20, 2 do
                    local convert_pos = {x = pos.x + x, y = pos.y, z = pos.z + z}
                    local node = minetest.get_node(convert_pos)
                    if node.name ~= "air" and node.name ~= "nullifier_adventure:null_block" then
                        minetest.set_node(convert_pos, {name = "nullifier_adventure:null_block"})
                    end
                end
            end
            minetest.chat_send_all("The Nullifier spreads corruption!")
            
        elseif pattern == 3 then
            -- Gravity Distortion
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 40 then
                    -- Pull players toward Nullifier
                    local dir = vector.direction(player_pos, pos)
                    player:add_velocity(vector.multiply(dir, 15))
                end
            end
            minetest.chat_send_all("The Nullifier distorts gravity!")
            
        elseif pattern == 4 then
            -- Master Crystal Beam
            minetest.chat_send_all("The Nullifier charges its Master Crystals!")
            -- Create devastating beam effects
            
        elseif pattern == 5 then
            -- Summon Boss Minions
            for i = 1, 2 do
                local spawn_pos = {
                    x = pos.x + math.random(-5, 5),
                    y = pos.y,
                    z = pos.z + math.random(-5, 5)
                }
                minetest.add_entity(spawn_pos, "nullifier_adventure:null_champion")
            end
            minetest.chat_send_all("The Nullifier summons Null Champions!")
        end
    end,
    
    wither_environment = function(self)
        local pos = self.object:get_pos()
        local radius = 15
        
        for x = -radius, radius, 3 do
            for y = -5, 5 do
                for z = -radius, radius, 3 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local node = minetest.get_node(p)
                    
                    -- Don't destroy command blocks or barriers
                    if node.name ~= "nullifier_adventure:command_block" and 
                       node.name ~= "nullifier_adventure:nullifier_barrier" and
                       node.name ~= "air" then
                        if math.random(1, 10) == 1 then
                            minetest.set_node(p, {name = "nullifier_adventure:null_block"})
                        end
                    end
                end
            end
        end
    end,
    
    basic_ai = function(self, dtime)
        local all_objects = minetest.get_objects_inside_radius(self.object:get_pos(), 100)
        local pos = self.object:get_pos()
        local closest_player = nil
        local closest_dist = 100
        
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < closest_dist then
                    closest_dist = dist
                    closest_player = obj
                end
                
                -- Direct melee attack if very close
                if dist < 10 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                    
                    -- Massive knockback
                    local dir = vector.direction(pos, player_pos)
                    obj:add_velocity(vector.multiply(dir, 20))
                end
            end
        end
        
        -- Move toward closest player
        if closest_player then
            local player_pos = closest_player:get_pos()
            local dir = vector.direction(pos, player_pos)
            self.object:set_velocity({
                x = dir.x * self.run_velocity,
                y = self.object:get_velocity().y,
                z = dir.z * self.run_velocity
            })
            
            -- Face the player
            local yaw = math.atan2(dir.z, dir.x)
            self.object:set_yaw(yaw)
        end
    end,
    
    on_punch = function(self, puncher)
        if self.invulnerable then
            minetest.chat_send_player(puncher:get_player_name(), 
                "The Nullifier is invulnerable! Destroy the Command Blocks first!")
            -- Punish the attacker
            puncher:punch(self.object, 1.0, {
                full_punch_interval = 1.0,
                damage_groups = {fleshy = 10}
            })
            return
        end
    end,
    
    on_death = function(self, killer)
        local pos = self.object:get_pos()
        
        -- Epic death sequence
        minetest.chat_send_all("THE NULLIFIER HAS BEEN DEFEATED! THE WORLD IS SAVED!")
        
        -- Massive particle effect
        minetest.add_particlespawner({
            amount = 1000,
            time = 2,
            minpos = vector.subtract(pos, 10),
            maxpos = vector.add(pos, 10),
            minvel = {x = -20, y = -20, z = -20},
            maxvel = {x = 20, y = 20, z = 20},
            texture = "default_mese_crystal.png",
            glow = 14,
        })
        
        -- Clean up null blocks
        minetest.after(5, function()
            for x = -100, 100, 5 do
                for y = -20, 50, 5 do
                    for z = -100, 100, 5 do
                        local check_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        local node = minetest.get_node(check_pos)
                        if node.name == "nullifier_adventure:null_block" then
                            minetest.set_node(check_pos, {name = "air"})
                        end
                    end
                end
            end
        end)
        
        nullifier_adventure.nullifier_defeated = true
        nullifier_adventure.nullifier_spawned = false
    end,
})

-- Command Block
minetest.register_node("nullifier_adventure:command_block", {
    description = "Nullifier Command Block - Destroy to weaken the Nullifier!",
    tiles = {"default_obsidian.png^default_mese_crystal.png"},
    groups = {cracky = 1},
    light_source = 14,
    sounds = default.node_sound_stone_defaults(),
    
    after_dig_node = function(pos, oldnode, oldmetadata, digger)
        nullifier_adventure.command_blocks_destroyed = 
            (nullifier_adventure.command_blocks_destroyed or 0) + 1
        
        local remaining = 10 - nullifier_adventure.command_blocks_destroyed
        
        if remaining > 0 then
            minetest.chat_send_all("Command Block destroyed! " .. remaining .. " remaining!")
        else
            minetest.chat_send_all("ALL COMMAND BLOCKS DESTROYED! THE NULLIFIER IS VULNERABLE!")
        end
        
        -- Remove surrounding barriers
        for y = -2, 2 do
            for x = -1, 1 do
                for z = -1, 1 do
                    local barrier_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local node = minetest.get_node(barrier_pos)
                    if node.name == "nullifier_adventure:nullifier_barrier" then
                        minetest.set_node(barrier_pos, {name = "air"})
                    end
                end
            end
        end
        
        -- Spawn angry Endermen when destroyed
        for i = 1, 3 do
            local spawn_pos = {
                x = pos.x + math.random(-3, 3),
                y = pos.y,
                z = pos.z + math.random(-3, 3)
            }
            minetest.add_entity(spawn_pos, "nullifier_adventure:nullifier_enderman")
        end
    end,
})

-- Nullifier Barrier (protects command blocks)
minetest.register_node("nullifier_adventure:nullifier_barrier", {
    description = "Nullifier Barrier",
    drawtype = "glasslike",
    tiles = {"default_obsidian_glass.png"},
    paramtype = "light",
    sunlight_propagates = true,
    groups = {unbreakable = 1},
    sounds = default.node_sound_glass_defaults(),
})

-- Null Block (corrupted terrain)
minetest.register_node("nullifier_adventure:null_block", {
    description = "Null Block",
    tiles = {"default_obsidian.png^[colorize:#440044:150"},
    groups = {cracky = 3},
    sounds = default.node_sound_stone_defaults(),
    damage_per_second = 2,
})

-- Nullifier Enderman
minetest.register_entity("nullifier_adventure:nullifier_enderman", {
    hp_max = 40,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 2.8, 0.3},
    visual = "mesh",
    visual_size = {x = 1, y = 1.5},
    mesh = "character.b3d",
    textures = {"default_obsidian.png"},
    makes_footstep_sound = true,
    view_range = 30,
    walk_velocity = 4,
    run_velocity = 8,
    damage = 8,
    armor = 80,
    attack_type = "dogfight",
    teleport_timer = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.object:set_properties({
            glow = 5,
        })
        self.state = "walk"
        self.attack = nil
        self.timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.teleport_timer = self.teleport_timer + dtime
        
        -- Teleport ability
        if self.teleport_timer > 3 then
            self.teleport_timer = 0
            local pos = self.object:get_pos()
            local new_pos = {
                x = pos.x + math.random(-10, 10),
                y = pos.y,
                z = pos.z + math.random(-10, 10)
            }
            
            -- Teleport particles
            minetest.add_particlespawner({
                amount = 20,
                time = 0.2,
                minpos = pos,
                maxpos = pos,
                texture = "default_mese_crystal_fragment.png",
            })
            
            self.object:set_pos(new_pos)
            
            minetest.add_particlespawner({
                amount = 20,
                time = 0.2,
                minpos = new_pos,
                maxpos = new_pos,
                texture = "default_mese_crystal_fragment.png",
            })
        end
        
        -- Attack nearby players
        local all_objects = minetest.get_objects_inside_radius(self.object:get_pos(), 20)
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local pos = self.object:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 3 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                end
                
                -- Move towards player
                if dist < 20 then
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = self.object:get_velocity().y,
                        z = dir.z * self.run_velocity
                    })
                end
            end
        end
    end,
})

-- Null Champion (stronger minion)
minetest.register_entity("nullifier_adventure:null_champion", {
    hp_max = 200,
    physical = true,
    collisionbox = {-0.5, 0, -0.5, 0.5, 2, 0.5},
    visual = "mesh",
    visual_size = {x = 1.5, y = 1.5},
    mesh = "character.b3d",
    textures = {"null_minion_texture.png^[colorize:#FF0000:50"},
    makes_footstep_sound = true,
    view_range = 40,
    walk_velocity = 3,
    run_velocity = 5,
    damage = 15,
    armor = 60,
    attack_type = "dogfight",
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 60})
        self.object:set_nametag_attributes({
            text = "Null Champion",
            color = "#FF0000"
        })
        self.object:set_properties({
            glow = 10,
        })
    end,
    
    on_step = function(self, dtime)
        -- Similar AI to null minions but stronger
        local all_objects = minetest.get_objects_inside_radius(self.object:get_pos(), 30)
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local pos = self.object:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 4 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                end
                
                if dist < 30 then
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = self.object:get_velocity().y,
                        z = dir.z * self.run_velocity
                    })
                end
            end
        end
    end,
})

-- Master Crystal drop
minetest.register_craftitem("nullifier_adventure:master_crystal", {
    description = "Master Crystal Fragment",
    inventory_image = "default_mese_crystal.png^[colorize:#FF00FF:100",
    groups = {not_in_creative_inventory = 0},
})

-- Enhanced spawn function
function nullifier_adventure.spawn_nullifier_enhanced()
    -- Clear any existing command blocks
    nullifier_adventure.command_blocks_destroyed = 0
    
    -- Spawn at center of arena
    local pos = {
        x = 0,
        y = 110,
        z = 0
    }
    
    -- Create arena platform
    for x = -50, 50, 5 do
        for z = -50, 50, 5 do
            local platform_pos = {x = pos.x + x, y = pos.y - 5, z = pos.z + z}
            minetest.set_node(platform_pos, {name = "default:obsidian"})
        end
    end
    
    minetest.add_entity(pos, "nullifier_adventure:nullifier_enhanced")
    nullifier_adventure.nullifier_spawned = true
    
    -- Epic announcement
    minetest.chat_send_all("===============================================")
    minetest.chat_send_all("THE NULLIFIER HAS AWAKENED!")
    minetest.chat_send_all("Location: " .. minetest.pos_to_string(pos))
    minetest.chat_send_all("WARNING: Destroy all 10 Command Blocks to make it vulnerable!")
    minetest.chat_send_all("===============================================")
end