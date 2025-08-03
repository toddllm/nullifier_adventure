-- Magic Staffs and Weapons
local S = minetest.get_translator("nullifier_adventure")

-- Fire Staff (Given to all players automatically)
minetest.register_tool("nullifier_adventure:fire_staff", {
    description = "Fire Staff - Left click to shoot fireballs",
    inventory_image = "default_stick.png^[colorize:#FF4400:150",
    range = 20,
    
    on_use = function(itemstack, user, pointed_thing)
        local pos = user:get_pos()
        pos.y = pos.y + 1.5
        
        local dir = user:get_look_dir()
        local fireball_pos = vector.add(pos, vector.multiply(dir, 1))
        
        -- Create fireball
        local obj = minetest.add_entity(fireball_pos, "nullifier_adventure:staff_fireball")
        if obj then
            obj:set_velocity(vector.multiply(dir, 30))
            local ent = obj:get_luaentity()
            if ent then
                ent.owner = user:get_player_name()
            end
        end
        
        -- Sound effect
        minetest.sound_play("default_place_node_hard", {
            pos = pos,
            gain = 1.0,
            pitch = 0.5,
        })
        
        -- Particles
        minetest.add_particlespawner({
            amount = 20,
            time = 0.1,
            minpos = fireball_pos,
            maxpos = fireball_pos,
            minvel = {x = -2, y = -2, z = -2},
            maxvel = {x = 2, y = 2, z = 2},
            texture = "default_furnace_fire_fg.png",
            glow = 14,
        })
        
        return itemstack
    end,
})

-- Ice Staff
minetest.register_tool("nullifier_adventure:ice_staff", {
    description = "Ice Staff - Freezes enemies and water",
    inventory_image = "default_stick.png^[colorize:#00FFFF:150",
    range = 15,
    
    on_use = function(itemstack, user, pointed_thing)
        local pos = user:get_pos()
        pos.y = pos.y + 1.5
        
        local dir = user:get_look_dir()
        local ice_pos = vector.add(pos, vector.multiply(dir, 1))
        
        -- Ice projectile
        local obj = minetest.add_entity(ice_pos, "nullifier_adventure:ice_shard")
        if obj then
            obj:set_velocity(vector.multiply(dir, 25))
        end
        
        -- Freeze area effect
        for x = -3, 3 do
            for y = -1, 1 do
                for z = -3, 3 do
                    local check_pos = vector.add(user:get_pos(), {x = x, y = y, z = z})
                    local node = minetest.get_node(check_pos)
                    if node.name == "default:water_source" then
                        minetest.set_node(check_pos, {name = "default:ice"})
                    end
                end
            end
        end
        
        return itemstack
    end,
})

-- Lightning Staff
minetest.register_tool("nullifier_adventure:lightning_staff", {
    description = "Lightning Staff - Calls down lightning strikes",
    inventory_image = "default_stick.png^[colorize:#FFFF00:150",
    range = 30,
    
    on_use = function(itemstack, user, pointed_thing)
        if pointed_thing.type ~= "nothing" then
            local strike_pos = pointed_thing.above or pointed_thing.under
            
            -- Lightning effect
            minetest.add_particlespawner({
                amount = 100,
                time = 0.2,
                minpos = {x = strike_pos.x, y = strike_pos.y + 20, z = strike_pos.z},
                maxpos = strike_pos,
                texture = "default_mese_crystal.png",
                glow = 14,
            })
            
            -- Damage area
            local objs = minetest.get_objects_inside_radius(strike_pos, 5)
            for _, obj in ipairs(objs) do
                if obj ~= user then
                    obj:punch(user, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 20}
                    })
                end
            end
            
            -- Thunder sound
            minetest.sound_play("default_dig_metal", {
                pos = strike_pos,
                gain = 2.0,
                max_hear_distance = 100,
            })
        end
        
        return itemstack
    end,
})

-- Void Staff
minetest.register_tool("nullifier_adventure:void_staff", {
    description = "Void Staff - Teleports and creates void rifts",
    inventory_image = "default_stick.png^[colorize:#FF00FF:150",
    range = 50,
    
    on_use = function(itemstack, user, pointed_thing)
        if pointed_thing.type ~= "nothing" then
            local teleport_pos = pointed_thing.above or pointed_thing.under
            teleport_pos.y = teleport_pos.y + 1
            
            -- Teleport with particles
            local old_pos = user:get_pos()
            
            minetest.add_particlespawner({
                amount = 50,
                time = 0.2,
                minpos = old_pos,
                maxpos = old_pos,
                texture = "default_mese_crystal_fragment.png^[colorize:#FF00FF:150",
                glow = 10,
            })
            
            user:set_pos(teleport_pos)
            
            minetest.add_particlespawner({
                amount = 50,
                time = 0.2,
                minpos = teleport_pos,
                maxpos = teleport_pos,
                texture = "default_mese_crystal_fragment.png^[colorize:#FF00FF:150",
                glow = 10,
            })
            
            -- Create void rift at old position
            minetest.add_entity(old_pos, "nullifier_adventure:void_rift")
        end
        
        return itemstack
    end,
})

-- Nature Staff
minetest.register_tool("nullifier_adventure:nature_staff", {
    description = "Nature Staff - Grows plants and summons animals",
    inventory_image = "default_stick.png^[colorize:#00FF00:150",
    range = 10,
    
    on_use = function(itemstack, user, pointed_thing)
        local pos = user:get_pos()
        
        -- Grow plants in area
        for x = -5, 5 do
            for z = -5, 5 do
                local p = {x = pos.x + x, y = pos.y - 1, z = pos.z + z}
                local node = minetest.get_node(p)
                
                if node.name == "default:dirt" then
                    minetest.set_node(p, {name = "default:dirt_with_grass"})
                    
                    -- Random plants
                    local above = {x = p.x, y = p.y + 1, z = p.z}
                    if minetest.get_node(above).name == "air" and math.random(1, 3) == 1 then
                        local plants = {
                            "default:grass_1", "default:grass_2", "default:grass_3",
                            "flowers:rose", "flowers:tulip", "flowers:dandelion_yellow"
                        }
                        minetest.set_node(above, {name = plants[math.random(1, #plants)]})
                    end
                end
            end
        end
        
        -- Summon friendly animal
        local animals = {
            "nullifier_adventure:frog",
            "nullifier_adventure:butterfly",
            "nullifier_adventure:deer"
        }
        
        local spawn_pos = vector.add(pos, {x = math.random(-3, 3), y = 1, z = math.random(-3, 3)})
        minetest.add_entity(spawn_pos, animals[math.random(1, #animals)])
        
        return itemstack
    end,
})

-- Staff projectiles
minetest.register_entity("nullifier_adventure:staff_fireball", {
    physical = true,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"default_furnace_fire_fg.png"},
    glow = 14,
    owner = nil,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Fire trail
        minetest.add_particle({
            pos = pos,
            velocity = {x = 0, y = 0, z = 0},
            acceleration = {x = 0, y = 1, z = 0},
            expirationtime = 0.5,
            size = 2,
            texture = "default_furnace_fire_fg.png",
            glow = 10,
        })
        
        -- Check collision
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            -- Explosion
            tnt.boom(pos, {radius = 3, damage_radius = 6})
            
            -- Set fire
            for x = -2, 2 do
                for y = -2, 2 do
                    for z = -2, 2 do
                        local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        if minetest.get_node(p).name == "air" and math.random(1, 2) == 1 then
                            minetest.set_node(p, {name = "fire:basic_flame"})
                        end
                    end
                end
            end
            
            self.object:remove()
        end
        
        -- Hit entities
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            local ent = obj:get_luaentity()
            if obj:is_player() and obj:get_player_name() ~= self.owner then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 8}
                })
                self.object:remove()
                return
            elseif ent and ent.name ~= "nullifier_adventure:staff_fireball" then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 8}
                })
                self.object:remove()
                return
            end
        end
    end,
})

minetest.register_entity("nullifier_adventure:ice_shard", {
    physical = true,
    collisionbox = {-0.1, -0.1, -0.1, 0.1, 0.1, 0.1},
    visual = "sprite",
    visual_size = {x = 0.5, y = 0.5},
    textures = {"default_ice.png"},
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Ice trail
        minetest.add_particle({
            pos = pos,
            velocity = {x = 0, y = -1, z = 0},
            expirationtime = 0.5,
            size = 1,
            texture = "default_snowball.png",
        })
        
        -- Check collision
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            -- Freeze area
            for x = -2, 2 do
                for y = -1, 1 do
                    for z = -2, 2 do
                        local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        local n = minetest.get_node(p)
                        if n.name == "default:water_source" then
                            minetest.set_node(p, {name = "default:ice"})
                        elseif n.name == "default:lava_source" then
                            minetest.set_node(p, {name = "default:obsidian"})
                        end
                    end
                end
            end
            self.object:remove()
        end
        
        -- Hit entities
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 6}
                })
                
                -- Freeze effect
                if obj:is_player() then
                    obj:set_physics_override({
                        speed = 0.3,
                    })
                    
                    minetest.after(3, function()
                        if obj then
                            obj:set_physics_override({
                                speed = 1.0,
                            })
                        end
                    end)
                end
                
                self.object:remove()
                return
            end
        end
    end,
})

-- Void Rift entity
minetest.register_entity("nullifier_adventure:void_rift", {
    physical = false,
    collisionbox = {-1, -1, -1, 1, 1, 1},
    visual = "sprite",
    visual_size = {x = 3, y = 3},
    textures = {"default_obsidian.png^[colorize:#FF00FF:150"},
    glow = 10,
    
    on_activate = function(self, staticdata)
        self.timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Disappear after 10 seconds
        if self.timer > 10 then
            self.object:remove()
            return
        end
        
        local pos = self.object:get_pos()
        
        -- Suck in nearby objects
        local objs = minetest.get_objects_inside_radius(pos, 10)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                local obj_pos = obj:get_pos()
                local dir = vector.direction(obj_pos, pos)
                
                if obj:is_player() then
                    obj:add_velocity(vector.multiply(dir, 3))
                else
                    obj:add_velocity(vector.multiply(dir, 5))
                end
                
                -- Damage if too close
                if vector.distance(pos, obj_pos) < 2 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 0.5,
                        damage_groups = {fleshy = 5}
                    })
                end
            end
        end
        
        -- Particles
        minetest.add_particlespawner({
            amount = 10,
            time = 0.1,
            minpos = vector.subtract(pos, 1),
            maxpos = vector.add(pos, 1),
            minvel = {x = -2, y = -2, z = -2},
            maxvel = {x = 2, y = 2, z = 2},
            texture = "default_mese_crystal_fragment.png^[colorize:#FF00FF:200",
            glow = 10,
        })
    end,
})

-- Fire staff must be found in the world now (handled by game_fixes.lua)

-- Spawn other staffs in chests randomly
minetest.register_abm({
    label = "Staff spawning in chests",
    nodenames = {"default:chest"},
    interval = 60,
    chance = 10,
    action = function(pos, node)
        local meta = minetest.get_meta(pos)
        local inv = meta:get_inventory()
        
        local staffs = {
            "nullifier_adventure:ice_staff",
            "nullifier_adventure:lightning_staff",
            "nullifier_adventure:void_staff",
            "nullifier_adventure:nature_staff"
        }
        
        if math.random(1, 3) == 1 then
            inv:add_item("main", staffs[math.random(1, #staffs)])
        end
    end,
})