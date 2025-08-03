-- Evolved Creatures with Enhanced Abilities
local S = minetest.get_translator("nullifier_adventure")

-- Override existing zombie behavior
minetest.register_entity(":nullifier_adventure:zombie", {
    hp_max = 100,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.8, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"zombie.png"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 10,
    armor = 80,
    drops = {
        {name = "default:rotten_flesh", chance = 1, min = 1, max = 3},
    },
    
    -- Evolved properties
    block_pickup_timer = 0,
    carried_block = nil,
    throw_timer = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
    end,
    
    on_step = function(self, dtime)
        self.block_pickup_timer = self.block_pickup_timer + dtime
        self.throw_timer = self.throw_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Pick up blocks
        if self.block_pickup_timer > 2 and not self.carried_block then
            self.block_pickup_timer = 0
            
            -- Look for blocks below
            local below_pos = {x = pos.x, y = pos.y - 1, z = pos.z}
            local node = minetest.get_node(below_pos)
            
            if node.name ~= "air" and node.name ~= "ignore" then
                -- Pick up the block
                self.carried_block = node.name
                minetest.set_node(below_pos, {name = "air"})
                
                -- Visual indicator - block above head
                self.object:set_properties({
                    textures = {"zombie.png^" .. node.name},
                })
                
                -- Particles
                minetest.add_particlespawner({
                    amount = 20,
                    time = 0.5,
                    minpos = below_pos,
                    maxpos = below_pos,
                    texture = "default_item_smoke.png",
                })
            end
        end
        
        -- Throw carried block at players
        if self.carried_block and self.throw_timer > 3 then
            self.throw_timer = 0
            
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 20 then
                    -- Throw block
                    local dir = vector.direction(pos, player_pos)
                    local throw_pos = vector.add(pos, {x = 0, y = 1, z = 0})
                    
                    local thrown_block = minetest.add_entity(throw_pos, "nullifier_adventure:thrown_block")
                    if thrown_block then
                        thrown_block:set_velocity(vector.multiply(dir, 15))
                        local ent = thrown_block:get_luaentity()
                        if ent then
                            ent.block_type = self.carried_block
                        end
                    end
                    
                    self.carried_block = nil
                    self.object:set_properties({
                        textures = {"zombie.png"},
                    })
                    break
                end
            end
        end
        
        -- Basic movement toward players
        local players = minetest.get_connected_players()
        if #players > 0 then
            local target = players[math.random(1, #players)]
            local target_pos = target:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            self.object:set_velocity({
                x = dir.x * self.walk_velocity,
                y = self.object:get_velocity().y,
                z = dir.z * self.walk_velocity
            })
        end
    end,
})

-- Thrown block entity
minetest.register_entity("nullifier_adventure:thrown_block", {
    physical = true,
    collisionbox = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5},
    visual = "wielditem",
    visual_size = {x = 0.667, y = 0.667},
    textures = {"default:stone"},
    block_type = "default:stone",
    
    on_activate = function(self, staticdata)
        if self.block_type then
            self.object:set_properties({
                textures = {self.block_type},
            })
        end
    end,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        local node = minetest.get_node(pos)
        
        -- Hit something
        if node.name ~= "air" then
            -- Place block
            minetest.set_node(pos, {name = self.block_type or "default:stone"})
            self.object:remove()
            return
        end
        
        -- Damage players on hit
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 15}
                })
                
                -- Place block at impact
                minetest.set_node(pos, {name = self.block_type or "default:stone"})
                self.object:remove()
                return
            end
        end
    end,
})

-- Enhanced Creeper - can break bedrock
minetest.register_entity(":nullifier_adventure:creeper", {
    hp_max = 80,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.7, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"creeper.png"},
    makes_footstep_sound = false,
    walk_velocity = 3,
    run_velocity = 6,
    damage = 50,
    armor = 90,
    
    -- Enhanced explosion properties
    explosion_timer = 0,
    exploding = false,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 90})
    end,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Check for nearby players
        local players = minetest.get_connected_players()
        local explode = false
        
        for _, player in ipairs(players) do
            local player_pos = player:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if dist < 3 and not self.exploding then
                self.exploding = true
                explode = true
                
                -- Start hissing
                minetest.sound_play("tnt_ignite", {
                    pos = pos,
                    gain = 1.0,
                })
            elseif dist < 10 then
                -- Move toward player
                local dir = vector.direction(pos, player_pos)
                self.object:set_velocity({
                    x = dir.x * self.run_velocity,
                    y = self.object:get_velocity().y,
                    z = dir.z * self.run_velocity
                })
            end
        end
        
        -- Explosion countdown
        if self.exploding then
            self.explosion_timer = self.explosion_timer + dtime
            
            -- Flash white
            self.object:set_properties({
                textures = {"creeper.png^[brighten"},
            })
            
            -- Grow before explosion
            local scale = 1 + (self.explosion_timer / 2)
            self.object:set_properties({
                visual_size = {x = scale, y = scale},
            })
            
            if self.explosion_timer > 1.5 then
                -- BEDROCK-BREAKING EXPLOSION
                local radius = 8
                
                -- Custom explosion that breaks everything
                for x = -radius, radius do
                    for y = -radius, radius do
                        for z = -radius, radius do
                            if x*x + y*y + z*z <= radius*radius then
                                local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                                local node = minetest.get_node(p)
                                
                                -- Break EVERYTHING including bedrock
                                if node.name ~= "air" then
                                    minetest.set_node(p, {name = "air"})
                                    
                                    -- Drop items
                                    if math.random(1, 3) == 1 then
                                        minetest.add_item(p, node.name)
                                    end
                                end
                            end
                        end
                    end
                end
                
                -- Damage all entities
                local objs = minetest.get_objects_inside_radius(pos, radius * 2)
                for _, obj in ipairs(objs) do
                    local damage = 100 - (vector.distance(pos, obj:get_pos()) * 5)
                    if damage > 0 then
                        obj:punch(self.object, 1.0, {
                            full_punch_interval = 1.0,
                            damage_groups = {fleshy = damage}
                        })
                    end
                end
                
                -- Explosion effects
                minetest.add_particlespawner({
                    amount = 300,
                    time = 0.5,
                    minpos = vector.subtract(pos, radius),
                    maxpos = vector.add(pos, radius),
                    minvel = {x = -20, y = -20, z = -20},
                    maxvel = {x = 20, y = 20, z = 20},
                    texture = "tnt_smoke.png",
                })
                
                minetest.sound_play("tnt_explode", {
                    pos = pos,
                    gain = 2.0,
                    max_hear_distance = 128,
                })
                
                self.object:remove()
            end
        end
    end,
})

-- Enhanced Skeleton - armor-piercing arrows
minetest.register_entity(":nullifier_adventure:skeleton", {
    hp_max = 80,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.8, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"skeleton.png"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 15,
    armor = 90,
    
    -- Enhanced arrow properties
    arrow_timer = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 90})
    end,
    
    on_step = function(self, dtime)
        self.arrow_timer = self.arrow_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Shoot armor-piercing arrows
        if self.arrow_timer > 2 then
            self.arrow_timer = 0
            
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 30 then
                    -- Shoot arrow
                    local dir = vector.direction(pos, player_pos)
                    local arrow_pos = vector.add(pos, {x = 0, y = 1.5, z = 0})
                    
                    local arrow = minetest.add_entity(arrow_pos, "nullifier_adventure:piercing_arrow")
                    if arrow then
                        arrow:set_velocity(vector.multiply(dir, 40))
                        arrow:set_acceleration({x = 0, y = -5, z = 0})
                    end
                    
                    minetest.sound_play("default_dig_choppy", {
                        pos = pos,
                        gain = 1.0,
                    })
                    break
                end
            end
        end
    end,
})

-- Armor-piercing arrow
minetest.register_entity("nullifier_adventure:piercing_arrow", {
    physical = true,
    collisionbox = {-0.1, -0.1, -0.1, 0.1, 0.1, 0.1},
    visual = "sprite",
    visual_size = {x = 0.5, y = 0.5},
    textures = {"default_tool_steelsword.png"},
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Arrow trail
        minetest.add_particle({
            pos = pos,
            velocity = {x = 0, y = 0, z = 0},
            expirationtime = 0.1,
            size = 1,
            texture = "default_mese_crystal.png",
            glow = 5,
        })
        
        -- Check collision with nodes
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            -- Pierce through metal blocks
            if string.find(node.name, "steel") or string.find(node.name, "copper") or 
               string.find(node.name, "bronze") or string.find(node.name, "gold") then
                -- Break the metal
                minetest.set_node(pos, {name = "air"})
                minetest.add_item(pos, node.name)
                
                -- Continue flying with reduced speed
                local vel = self.object:get_velocity()
                self.object:set_velocity(vector.multiply(vel, 0.7))
            else
                -- Stick in non-metal blocks
                self.object:remove()
            end
        end
        
        -- Hit entities
        local objs = minetest.get_objects_inside_radius(pos, 0.5)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                -- IGNORE ARMOR - Direct damage
                if obj:is_player() then
                    -- Bypass armor completely
                    local hp = obj:get_hp()
                    obj:set_hp(hp - 25)
                    
                    -- Pierce through and continue
                    local vel = self.object:get_velocity()
                    self.object:set_velocity(vector.multiply(vel, 0.5))
                else
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 30}
                    })
                    self.object:remove()
                end
                
                return
            end
        end
    end,
})