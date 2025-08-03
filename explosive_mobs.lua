-- Explosive and Dangerous Mobs
local S = minetest.get_translator("nullifier_adventure")

-- Bombo - Explosive walking bomb
minetest.register_entity("nullifier_adventure:bombo", {
    hp_max = 30,
    physical = true,
    collisionbox = {-0.5, 0, -0.5, 0.5, 1, 0.5},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"default_tnt_side.png"},
    makes_footstep_sound = true,
    walk_velocity = 3,
    run_velocity = 5,
    damage = 5,
    drops = {
        {name = "tnt:gunpowder", chance = 1, min = 2, max = 5},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.fuse_timer = 0
        self.state = "walk"
        self.exploding = false
    end,
    
    on_step = function(self, dtime)
        -- Look for players
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 15)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                -- Start fuse when close
                if dist < 3 and not self.exploding then
                    self.exploding = true
                    self.object:set_properties({
                        textures = {"default_tnt_top_burning_animated.png"},
                        glow = 10,
                    })
                    minetest.sound_play("tnt_ignite", {pos = pos, gain = 1.0})
                end
                
                -- Chase player
                if dist < 15 then
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = self.object:get_velocity().y,
                        z = dir.z * self.run_velocity
                    })
                end
            end
        end
        
        -- Explode countdown
        if self.exploding then
            self.fuse_timer = self.fuse_timer + dtime
            if self.fuse_timer > 2 then
                -- BOOM!
                tnt.boom(pos, {radius = 6, damage_radius = 12})
                self.object:remove()
            end
        end
    end,
    
    on_punch = function(self, puncher)
        -- Explode when hit
        local pos = self.object:get_pos()
        tnt.boom(pos, {radius = 6, damage_radius = 12})
        self.object:remove()
    end,
})

-- Octoroc - Shoots projectiles
minetest.register_entity("nullifier_adventure:octoroc", {
    hp_max = 40,
    physical = true,
    collisionbox = {-0.7, 0, -0.7, 0.7, 1.5, 0.7},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"default_coral_orange.png"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    damage = 8,
    drops = {
        {name = "default:coral_orange", chance = 1, min = 1, max = 3},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.shoot_timer = 0
        self.state = "walk"
    end,
    
    on_step = function(self, dtime)
        self.shoot_timer = self.shoot_timer + dtime
        
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 20)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                -- Shoot rocks
                if self.shoot_timer > 2 and dist < 20 then
                    self.shoot_timer = 0
                    
                    local dir = vector.direction(pos, player_pos)
                    local rock_pos = vector.add(pos, vector.multiply(dir, 1))
                    rock_pos.y = rock_pos.y + 1
                    
                    local rock = minetest.add_entity(rock_pos, "nullifier_adventure:octoroc_rock")
                    if rock then
                        rock:set_velocity(vector.multiply(dir, 15))
                    end
                    
                    minetest.sound_play("default_dig_cracky", {pos = pos, gain = 1.0})
                end
                
                -- Face player
                local yaw = math.atan2(dir.z, dir.x)
                self.object:set_yaw(yaw)
            end
        end
    end,
})

-- Octoroc projectile
minetest.register_entity("nullifier_adventure:octoroc_rock", {
    physical = true,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 0.5, y = 0.5},
    textures = {"default_cobble.png"},
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({immortal = 1})
        self.timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        if self.timer > 5 then
            self.object:remove()
            return
        end
        
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 1)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 8}
                })
                self.object:remove()
                return
            end
        end
        
        -- Check for node collision
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            self.object:remove()
        end
    end,
})

-- Sheekie - Fast and annoying
minetest.register_entity("nullifier_adventure:sheekie", {
    hp_max = 20,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 0.8, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"default_desert_sand.png"},
    makes_footstep_sound = true,
    walk_velocity = 6,
    run_velocity = 12,
    damage = 4,
    drops = {
        {name = "default:gold_lump", chance = 3, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 120})
        self.state = "walk"
        self.jump_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.jump_timer = self.jump_timer + dtime
        
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 15)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                -- Jump attack
                if self.jump_timer > 1 and dist < 10 then
                    self.jump_timer = 0
                    local vel = self.object:get_velocity()
                    vel.y = 10
                    self.object:set_velocity(vel)
                    
                    -- Scream
                    minetest.sound_play("default_glass_footstep", {
                        pos = pos,
                        gain = 2.0,
                        pitch = 2.0
                    })
                end
                
                -- Zigzag movement
                if dist < 15 then
                    local dir = vector.direction(pos, player_pos)
                    dir.x = dir.x + math.sin(minetest.get_gametime() * 10) * 0.5
                    dir.z = dir.z + math.cos(minetest.get_gametime() * 10) * 0.5
                    
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = self.object:get_velocity().y,
                        z = dir.z * self.run_velocity
                    })
                end
                
                -- Damage on contact
                if dist < 1 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 0.5,
                        damage_groups = {fleshy = self.damage}
                    })
                end
            end
        end
    end,
})

-- Creeper - Classic explosive mob
minetest.register_entity("nullifier_adventure:creeper", {
    hp_max = 50,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.7, 0.4},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"default_cactus_side.png"},
    makes_footstep_sound = false,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 0,
    drops = {
        {name = "tnt:gunpowder", chance = 1, min = 3, max = 8},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.fuse_timer = 0
        self.state = "walk"
        self.exploding = false
        self.powered = math.random(1, 10) == 1 -- 10% chance for charged creeper
        
        if self.powered then
            self.object:set_properties({
                textures = {"default_cactus_side.png^[colorize:#0000FF:100"},
                glow = 5,
            })
        end
    end,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 20)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                -- Start fuse when very close
                if dist < 2.5 and not self.exploding then
                    self.exploding = true
                    self.object:set_properties({
                        glow = 14,
                    })
                    minetest.sound_play("tnt_ignite", {pos = pos, gain = 1.5})
                end
                
                -- Stop if too far
                if dist > 4 and self.exploding then
                    self.exploding = false
                    self.fuse_timer = 0
                    self.object:set_properties({
                        glow = self.powered and 5 or 0,
                    })
                end
                
                -- Silent approach
                if dist < 20 and not self.exploding then
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.walk_velocity,
                        y = self.object:get_velocity().y,
                        z = dir.z * self.walk_velocity
                    })
                end
            end
        end
        
        -- Explode countdown
        if self.exploding then
            self.fuse_timer = self.fuse_timer + dtime
            
            -- Flash white
            if math.floor(self.fuse_timer * 10) % 2 == 0 then
                self.object:set_properties({
                    textures = {"wool_white.png"},
                })
            else
                self.object:set_properties({
                    textures = {self.powered and 
                        "default_cactus_side.png^[colorize:#0000FF:100" or 
                        "default_cactus_side.png"},
                })
            end
            
            if self.fuse_timer > 1.5 then
                -- MEGA BOOM for powered creepers
                local radius = self.powered and 12 or 6
                tnt.boom(pos, {radius = radius, damage_radius = radius * 2})
                self.object:remove()
            end
        end
    end,
})

-- Spawn these mobs naturally
local explosive_mobs = {
    {name = "nullifier_adventure:bombo", chance = 8000, min_height = -100, max_height = 100},
    {name = "nullifier_adventure:octoroc", chance = 10000, min_height = -50, max_height = 50},
    {name = "nullifier_adventure:sheekie", chance = 6000, min_height = 0, max_height = 200},
    {name = "nullifier_adventure:creeper", chance = 12000, min_height = -200, max_height = 50},
}

minetest.register_abm({
    label = "Explosive mob spawning",
    nodenames = {"default:dirt_with_grass", "default:stone", "default:sand"},
    interval = 30,
    chance = 100,
    action = function(pos, node, active_object_count, active_object_count_wider)
        -- Don't spawn if too many mobs
        if active_object_count_wider > 20 then
            return
        end
        
        -- Check if players are near
        if not minetest.get_player_by_name(minetest.get_connected_players()[1]:get_player_name()) then
            return
        end
        
        local spawn_pos = {x = pos.x, y = pos.y + 1, z = pos.z}
        
        for _, mob in ipairs(explosive_mobs) do
            if math.random(1, mob.chance) == 1 and 
               pos.y >= mob.min_height and pos.y <= mob.max_height then
                minetest.add_entity(spawn_pos, mob.name)
                break
            end
        end
    end,
})