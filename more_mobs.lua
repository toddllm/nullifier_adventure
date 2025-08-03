-- Even More Mobs Including Frog
local S = minetest.get_translator("nullifier_adventure")

-- FROG
minetest.register_entity("nullifier_adventure:frog", {
    hp_max = 20,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 0.4, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 0.5, y = 0.3},
    textures = {"default_cactus_side.png^[colorize:#00FF00:150"},
    makes_footstep_sound = true,
    walk_velocity = 1,
    run_velocity = 2,
    jump_height = 8,
    damage = 2,
    drops = {
        {name = "nullifier_adventure:frog_leg", chance = 1, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.jump_timer = 0
        self.state = "stand"
    end,
    
    on_step = function(self, dtime)
        self.jump_timer = self.jump_timer + dtime
        
        -- Hop around
        if self.jump_timer > 2 then
            self.jump_timer = 0
            
            local vel = self.object:get_velocity()
            vel.y = self.jump_height
            
            -- Random direction
            local dir = {
                x = math.random(-1, 1),
                z = math.random(-1, 1)
            }
            
            vel.x = dir.x * 3
            vel.z = dir.z * 3
            
            self.object:set_velocity(vel)
            
            -- Ribbit sound
            minetest.sound_play("default_grass_footstep", {
                pos = self.object:get_pos(),
                gain = 0.5,
                pitch = 2.0,
            })
        end
        
        -- Eat bugs (attack small mobs)
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 3)
        
        for _, obj in ipairs(objs) do
            local ent = obj:get_luaentity()
            if ent and (ent.name == "nullifier_adventure:butterfly" or 
                        ent.name == "nullifier_adventure:firefly") then
                obj:remove()
                self.object:set_hp(self.object:get_hp() + 5)
            end
        end
    end,
})

-- Giant Frog Boss
minetest.register_entity("nullifier_adventure:giant_frog", {
    hp_max = 300,
    physical = true,
    collisionbox = {-2, 0, -2, 2, 3, 2},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 4, y = 3},
    textures = {"default_cactus_side.png^[colorize:#00AA00:200"},
    makes_footstep_sound = true,
    walk_velocity = 3,
    run_velocity = 5,
    jump_height = 15,
    damage = 20,
    armor = 60,
    drops = {
        {name = "nullifier_adventure:giant_frog_tongue", chance = 1, min = 1, max = 1},
        {name = "nullifier_adventure:frog_leg", chance = 1, min = 5, max = 10},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 60})
        self.object:set_nametag_attributes({
            text = "Giant Frog King",
            color = "#00FF00"
        })
        self.jump_timer = 0
        self.tongue_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.jump_timer = self.jump_timer + dtime
        self.tongue_timer = self.tongue_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Massive jump attack
        if self.jump_timer > 3 then
            self.jump_timer = 0
            
            local players = minetest.get_connected_players()
            if #players > 0 then
                local target = players[math.random(1, #players)]
                local target_pos = target:get_pos()
                
                local dir = vector.direction(pos, target_pos)
                
                self.object:set_velocity({
                    x = dir.x * 20,
                    y = self.jump_height,
                    z = dir.z * 20
                })
                
                -- Earthquake on landing
                minetest.after(1.5, function()
                    local land_pos = self.object:get_pos()
                    
                    -- Damage nearby players
                    local objs = minetest.get_objects_inside_radius(land_pos, 10)
                    for _, obj in ipairs(objs) do
                        if obj:is_player() then
                            obj:punch(self.object, 1.0, {
                                full_punch_interval = 1.0,
                                damage_groups = {fleshy = 15}
                            })
                            
                            -- Knockback
                            local ppos = obj:get_pos()
                            local kdir = vector.direction(land_pos, ppos)
                            obj:add_velocity(vector.multiply(kdir, 20))
                        end
                    end
                    
                    -- Ground shake particles
                    minetest.add_particlespawner({
                        amount = 100,
                        time = 0.5,
                        minpos = vector.subtract(land_pos, 5),
                        maxpos = vector.add(land_pos, 5),
                        minvel = {x = 0, y = 5, z = 0},
                        maxvel = {x = 0, y = 10, z = 0},
                        texture = "default_dirt.png",
                    })
                end)
            end
        end
        
        -- Tongue attack
        if self.tongue_timer > 2 then
            self.tongue_timer = 0
            
            local objs = minetest.get_objects_inside_radius(pos, 20)
            for _, obj in ipairs(objs) do
                if obj:is_player() then
                    -- Pull player with tongue
                    local player_pos = obj:get_pos()
                    local dir = vector.direction(player_pos, pos)
                    
                    obj:add_velocity(vector.multiply(dir, 30))
                    
                    minetest.chat_send_player(obj:get_player_name(), 
                        "The Giant Frog's tongue grabs you!")
                    
                    break
                end
            end
        end
    end,
})

-- More New Mobs

-- Butterfly (Peaceful)
minetest.register_entity("nullifier_adventure:butterfly", {
    hp_max = 5,
    physical = true,
    collisionbox = {-0.1, -0.1, -0.1, 0.1, 0.1, 0.1},
    visual = "sprite",
    visual_size = {x = 0.5, y = 0.5},
    textures = {"flowers_rose.png"},
    makes_footstep_sound = false,
    walk_velocity = 1,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 200})
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        self.timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Flutter movement
        local pos = self.object:get_pos()
        self.object:set_velocity({
            x = math.sin(self.timer * 3) * 2,
            y = math.cos(self.timer * 2),
            z = math.cos(self.timer * 3) * 2
        })
        
        -- Land on flowers
        local node_under = minetest.get_node({x = pos.x, y = pos.y - 1, z = pos.z})
        if minetest.get_item_group(node_under.name, "flower") > 0 then
            self.object:set_velocity({x = 0, y = 0, z = 0})
        end
    end,
})

-- Dragon (Flying Boss)
minetest.register_entity("nullifier_adventure:dragon", {
    hp_max = 1000,
    physical = true,
    collisionbox = {-3, -3, -3, 3, 3, 3},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 6, y = 6},
    textures = {"default_obsidian.png^[colorize:#FF0000:100"},
    makes_footstep_sound = false,
    walk_velocity = 0,
    run_velocity = 0,
    fly = true,
    damage = 40,
    armor = 30,
    drops = {
        {name = "nullifier_adventure:dragon_scale", chance = 1, min = 5, max = 10},
        {name = "nullifier_adventure:dragon_heart", chance = 1, min = 1, max = 1},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 30})
        self.object:set_nametag_attributes({
            text = "Ancient Dragon",
            color = "#FF0000"
        })
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        self.breath_timer = 0
        self.flight_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.breath_timer = self.breath_timer + dtime
        self.flight_timer = self.flight_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Circular flight pattern
        self.object:set_velocity({
            x = math.sin(self.flight_timer * 0.5) * 10,
            y = math.sin(self.flight_timer) * 3,
            z = math.cos(self.flight_timer * 0.5) * 10
        })
        
        -- Fire breath
        if self.breath_timer > 3 then
            self.breath_timer = 0
            
            -- Target nearest player
            local players = minetest.get_connected_players()
            local nearest_player = nil
            local min_dist = 100
            
            for _, player in ipairs(players) do
                local dist = vector.distance(pos, player:get_pos())
                if dist < min_dist then
                    min_dist = dist
                    nearest_player = player
                end
            end
            
            if nearest_player then
                local target_pos = nearest_player:get_pos()
                
                -- Breathe fire in a cone
                for i = 1, 20 do
                    local spread = {
                        x = math.random(-3, 3),
                        y = math.random(-3, 3),
                        z = math.random(-3, 3)
                    }
                    
                    local fire_pos = vector.add(pos, spread)
                    local dir = vector.direction(fire_pos, target_pos)
                    
                    local fire = minetest.add_entity(fire_pos, "nullifier_adventure:dragon_fire")
                    if fire then
                        fire:set_velocity(vector.multiply(dir, 20))
                    end
                end
                
                -- Roar
                minetest.sound_play("default_cool_lava", {
                    pos = pos,
                    gain = 3.0,
                    max_hear_distance = 100,
                })
            end
        end
    end,
})

-- Slime (Splits when killed)
minetest.register_entity("nullifier_adventure:slime_large", {
    hp_max = 60,
    physical = true,
    collisionbox = {-1, 0, -1, 1, 2, 1},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 2, y = 2},
    textures = {"default_clay.png^[colorize:#00FF00:150"},
    makes_footstep_sound = true,
    walk_velocity = 1,
    run_velocity = 2,
    damage = 8,
    armor = 100,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.jump_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.jump_timer = self.jump_timer + dtime
        
        -- Bouncy movement
        if self.jump_timer > 1.5 then
            self.jump_timer = 0
            
            local vel = self.object:get_velocity()
            vel.y = 8
            
            -- Move toward nearest player
            local pos = self.object:get_pos()
            local objs = minetest.get_objects_inside_radius(pos, 20)
            
            for _, obj in ipairs(objs) do
                if obj:is_player() then
                    local player_pos = obj:get_pos()
                    local dir = vector.direction(pos, player_pos)
                    
                    vel.x = dir.x * 5
                    vel.z = dir.z * 5
                    break
                end
            end
            
            self.object:set_velocity(vel)
        end
        
        -- Damage on contact
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 2)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = self.damage}
                })
            end
        end
    end,
    
    on_death = function(self, killer)
        local pos = self.object:get_pos()
        
        -- Split into smaller slimes
        for i = 1, 4 do
            local spawn_pos = {
                x = pos.x + math.random(-2, 2),
                y = pos.y + 1,
                z = pos.z + math.random(-2, 2)
            }
            minetest.add_entity(spawn_pos, "nullifier_adventure:slime_small")
        end
    end,
})

minetest.register_entity("nullifier_adventure:slime_small", {
    hp_max = 20,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 0.6, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 0.6, y = 0.6},
    textures = {"default_clay.png^[colorize:#00FF00:150"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 4,
    armor = 120,
    drops = {
        {name = "nullifier_adventure:slimeball", chance = 1, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 120})
        self.jump_timer = 0
    end,
    
    on_step = function(self, dtime)
        -- Similar to large slime but faster
        self.jump_timer = self.jump_timer + dtime
        
        if self.jump_timer > 1 then
            self.jump_timer = 0
            
            local vel = self.object:get_velocity()
            vel.y = 6
            
            vel.x = math.random(-4, 4)
            vel.z = math.random(-4, 4)
            
            self.object:set_velocity(vel)
        end
    end,
})

-- Spider (Wall climbing)
minetest.register_entity("nullifier_adventure:spider", {
    hp_max = 40,
    physical = true,
    collisionbox = {-0.7, -0.3, -0.7, 0.7, 0.3, 0.7},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 1, y = 0.5},
    textures = {"wool_dark_grey.png"},
    makes_footstep_sound = true,
    walk_velocity = 3,
    run_velocity = 6,
    damage = 6,
    armor = 80,
    drops = {
        {name = "nullifier_adventure:spider_eye", chance = 1, min = 1, max = 2},
        {name = "farming:string", chance = 1, min = 2, max = 4},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.climb_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.climb_timer = self.climb_timer + dtime
        
        local pos = self.object:get_pos()
        local vel = self.object:get_velocity()
        
        -- Wall climbing ability
        if self.climb_timer > 0.1 then
            self.climb_timer = 0
            
            -- Check for walls
            for _, dir in ipairs({{x=1,z=0}, {x=-1,z=0}, {x=0,z=1}, {x=0,z=-1}}) do
                local wall_pos = vector.add(pos, dir)
                local node = minetest.get_node(wall_pos)
                
                if node.name ~= "air" then
                    -- Climb wall
                    vel.y = 3
                    self.object:set_velocity(vel)
                    break
                end
            end
        end
        
        -- Attack players
        local objs = minetest.get_objects_inside_radius(pos, 20)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 2 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                    
                    -- Poison effect
                    local name = obj:get_player_name()
                    minetest.chat_send_player(name, "You've been poisoned by the spider!")
                end
                
                -- Chase
                if dist < 20 then
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = vel.y,
                        z = dir.z * self.run_velocity
                    })
                end
            end
        end
    end,
})

-- Items
minetest.register_craftitem("nullifier_adventure:frog_leg", {
    description = "Frog Leg",
    inventory_image = "default_stick.png^[colorize:#00FF00:100",
    on_use = minetest.item_eat(2),
})

minetest.register_craftitem("nullifier_adventure:giant_frog_tongue", {
    description = "Giant Frog Tongue - Legendary Material",
    inventory_image = "farming_wheat.png^[colorize:#FF00FF:150",
})

minetest.register_craftitem("nullifier_adventure:dragon_scale", {
    description = "Dragon Scale",
    inventory_image = "default_flint.png^[colorize:#FF0000:150",
})

minetest.register_craftitem("nullifier_adventure:dragon_heart", {
    description = "Dragon Heart - Grants Fire Immunity",
    inventory_image = "default_apple.png^[colorize:#FF0000:200",
    on_use = function(itemstack, user, pointed_thing)
        user:set_armor_groups({fleshy = 100, fire = 0})
        minetest.chat_send_player(user:get_player_name(), 
            "You consume the Dragon Heart and become immune to fire!")
        itemstack:take_item()
        return itemstack
    end,
})

minetest.register_craftitem("nullifier_adventure:slimeball", {
    description = "Slimeball",
    inventory_image = "default_clay_lump.png^[colorize:#00FF00:150",
})

minetest.register_craftitem("nullifier_adventure:spider_eye", {
    description = "Spider Eye",
    inventory_image = "default_coal_lump.png^[colorize:#FF0000:100",
})

-- Dragon fire projectile
minetest.register_entity("nullifier_adventure:dragon_fire", {
    physical = true,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"default_furnace_fire_fg.png"},
    glow = 14,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Check collision
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            -- Set area on fire
            for x = -1, 1 do
                for y = -1, 1 do
                    for z = -1, 1 do
                        local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        if minetest.get_node(p).name == "air" then
                            minetest.set_node(p, {name = "fire:basic_flame"})
                        end
                    end
                end
            end
            self.object:remove()
        end
        
        -- Damage players
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 10}
                })
                self.object:remove()
                return
            end
        end
    end,
})