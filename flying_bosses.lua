-- Flying Bosses: Light-Flyer, Hyper Buzzer, and Robot Hornet
local S = minetest.get_translator("nullifier_adventure")

-- Light-Flyer Boss
minetest.register_entity("nullifier_adventure:light_flyer", {
    hp_max = 6000,
    physical = true,
    collisionbox = {-2, -1, -2, 2, 3, 2},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 3, y = 3},
    textures = {"default_gold_block.png^[colorize:#FFFF00:200^[brighten"},
    makes_footstep_sound = false,
    walk_velocity = 10,
    run_velocity = 20,
    fly = true,
    fly_in = "air",
    damage = 40,
    armor = 30,
    glow = 14,
    
    -- Light-Flyer properties
    light_beam_timer = 0,
    teleport_timer = 0,
    blinding_timer = 0,
    phase = 1,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 30})
        self.object:set_nametag_attributes({
            text = "LIGHT-FLYER - The Radiant Terror",
            color = "#FFFF00"
        })
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        
        -- Always flying
        self.object:set_velocity({x = 0, y = 5, z = 0})
        
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("LIGHT-FLYER HAS DESCENDED FROM THE SKIES!")
        minetest.chat_send_all("Shield your eyes from its blinding radiance!")
        minetest.chat_send_all("===============================================")
    end,
    
    on_step = function(self, dtime)
        self.light_beam_timer = self.light_beam_timer + dtime
        self.teleport_timer = self.teleport_timer + dtime
        self.blinding_timer = self.blinding_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Maintain flight height
        if pos.y < 150 then
            self.object:add_velocity({x = 0, y = 2, z = 0})
        end
        
        -- Light beam attack
        if self.light_beam_timer > 2 then
            self.light_beam_timer = 0
            
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 100 then
                    -- Create light beam
                    for y = 0, 50 do
                        local beam_pos = {
                            x = player_pos.x,
                            y = player_pos.y + y,
                            z = player_pos.z
                        }
                        
                        minetest.add_particle({
                            pos = beam_pos,
                            velocity = {x = 0, y = -20, z = 0},
                            acceleration = {x = 0, y = 0, z = 0},
                            expirationtime = 1,
                            size = 10,
                            texture = "default_mese_crystal.png^[colorize:#FFFF00:255",
                            glow = 14,
                        })
                    end
                    
                    -- Damage at impact point
                    local objs = minetest.get_objects_inside_radius(player_pos, 3)
                    for _, obj in ipairs(objs) do
                        if obj:is_player() then
                            obj:punch(self.object, 1.0, {
                                full_punch_interval = 1.0,
                                damage_groups = {fleshy = 30}
                            }, nil)
                        end
                    end
                    
                    -- Create explosion of light
                    tnt.boom(player_pos, {radius = 5, damage_radius = 10})
                end
            end
        end
        
        -- Teleport dash
        if self.teleport_timer > 4 then
            self.teleport_timer = 0
            
            -- Flash teleport
            for i = 1, 3 do
                minetest.after(i * 0.3, function()
                    if self.object then
                        local new_pos = {
                            x = pos.x + math.random(-20, 20),
                            y = pos.y + math.random(-5, 5),
                            z = pos.z + math.random(-20, 20)
                        }
                        
                        -- Light trail
                        for j = 1, 20 do
                            local trail_pos = vector.add(
                                vector.multiply(pos, (20 - j) / 20),
                                vector.multiply(new_pos, j / 20)
                            )
                            
                            minetest.add_particle({
                                pos = trail_pos,
                                velocity = {x = 0, y = 0, z = 0},
                                acceleration = {x = 0, y = 0, z = 0},
                                expirationtime = 1,
                                size = 5,
                                texture = "default_mese_crystal.png^[colorize:#FFFF00:200",
                                glow = 14,
                            })
                        end
                        
                        self.object:set_pos(new_pos)
                    end
                end)
            end
        end
        
        -- Blinding flash
        if self.blinding_timer > 6 then
            self.blinding_timer = 0
            
            minetest.chat_send_all("LIGHT-FLYER: SOLAR FLARE!")
            
            -- Blind all players in range
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 50 then
                    local name = player:get_player_name()
                    
                    -- White screen effect
                    player:set_sky({
                        base_color = "#FFFFFF",
                        type = "plain",
                        clouds = false,
                    })
                    
                    minetest.chat_send_player(name, "You've been blinded by the light!")
                    
                    -- Restore vision after 3 seconds
                    minetest.after(3, function()
                        if player then
                            player:set_sky({
                                base_color = nil,
                                type = "regular",
                                clouds = true,
                            })
                        end
                    end)
                end
            end
        end
        
        -- Erratic flight pattern
        local vel = self.object:get_velocity()
        self.object:set_velocity({
            x = math.sin(minetest.get_gametime() * 2) * 15,
            y = vel.y,
            z = math.cos(minetest.get_gametime() * 2) * 15
        })
    end,
})

-- Hyper Buzzer Boss
minetest.register_entity("nullifier_adventure:hyper_buzzer", {
    hp_max = 5000,
    physical = true,
    collisionbox = {-1.5, -1, -1.5, 1.5, 2, 1.5},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 2.5, y = 2.5},
    textures = {"wool_yellow.png^wool_black.png^[colorize:#FFFF00:100"},
    makes_footstep_sound = false,
    walk_velocity = 15,
    run_velocity = 30,
    fly = true,
    damage = 35,
    armor = 40,
    glow = 8,
    
    -- Hyper Buzzer properties
    buzz_timer = 0,
    swarm_timer = 0,
    sonic_timer = 0,
    zigzag_phase = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 40})
        self.object:set_nametag_attributes({
            text = "HYPER BUZZER - The Sonic Swarm",
            color = "#FFFF00"
        })
        
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("HYPER BUZZER SWARMS INTO BATTLE!")
        minetest.chat_send_all("Its hypersonic buzz shatters the air!")
        minetest.chat_send_all("===============================================")
        
        -- Constant buzzing sound effect
        self.buzz_sound = minetest.sound_play("default_glass_footstep", {
            object = self.object,
            gain = 2.0,
            pitch = 3.0,
            loop = true,
        })
    end,
    
    on_step = function(self, dtime)
        self.buzz_timer = self.buzz_timer + dtime
        self.swarm_timer = self.swarm_timer + dtime
        self.sonic_timer = self.sonic_timer + dtime
        self.zigzag_phase = self.zigzag_phase + dtime * 10
        
        local pos = self.object:get_pos()
        
        -- Hyper speed zigzag pattern
        local vel = {
            x = math.sin(self.zigzag_phase) * 25,
            y = math.cos(self.zigzag_phase * 0.7) * 5,
            z = math.cos(self.zigzag_phase) * 25
        }
        self.object:set_velocity(vel)
        
        -- Afterimage effect
        if self.buzz_timer > 0.1 then
            self.buzz_timer = 0
            
            minetest.add_particle({
                pos = pos,
                velocity = {x = 0, y = 0, z = 0},
                acceleration = {x = 0, y = 0, z = 0},
                expirationtime = 0.5,
                size = 10,
                texture = "wool_yellow.png^[colorize:#FFFF00:100",
                glow = 5,
            })
        end
        
        -- Summon mini buzzers
        if self.swarm_timer > 5 then
            self.swarm_timer = 0
            
            minetest.chat_send_all("HYPER BUZZER: SWARM ATTACK!")
            
            for i = 1, 5 do
                local swarm_pos = {
                    x = pos.x + math.random(-5, 5),
                    y = pos.y + math.random(-2, 2),
                    z = pos.z + math.random(-5, 5)
                }
                
                minetest.add_entity(swarm_pos, "nullifier_adventure:mini_buzzer")
            end
        end
        
        -- Sonic boom attack
        if self.sonic_timer > 8 then
            self.sonic_timer = 0
            
            minetest.chat_send_all("HYPER BUZZER: SONIC BOOM!")
            
            -- Create expanding shockwave
            for r = 1, 30 do
                minetest.after(r * 0.1, function()
                    for angle = 0, math.pi * 2, math.pi / 8 do
                        local wave_pos = {
                            x = pos.x + math.cos(angle) * r,
                            y = pos.y,
                            z = pos.z + math.sin(angle) * r
                        }
                        
                        minetest.add_particle({
                            pos = wave_pos,
                            velocity = {x = 0, y = 0, z = 0},
                            acceleration = {x = 0, y = 0, z = 0},
                            expirationtime = 0.5,
                            size = 3,
                            texture = "default_mese_crystal.png^[colorize:#FFFF00:150",
                            glow = 10,
                        })
                        
                        -- Damage players in shockwave
                        if r == 20 then
                            local objs = minetest.get_objects_inside_radius(wave_pos, 3)
                            for _, obj in ipairs(objs) do
                                if obj:is_player() then
                                    obj:punch(self.object, 1.0, {
                                        full_punch_interval = 1.0,
                                        damage_groups = {fleshy = 20}
                                    }, nil)
                                    
                                    -- Disorient
                                    obj:add_velocity({
                                        x = math.random(-20, 20),
                                        y = 10,
                                        z = math.random(-20, 20)
                                    })
                                end
                            end
                        end
                    end
                end)
            end
        end
    end,
    
    on_die = function(self, killer)
        if self.buzz_sound then
            minetest.sound_stop(self.buzz_sound)
        end
    end,
})

-- Mini Buzzer (summoned by Hyper Buzzer)
minetest.register_entity("nullifier_adventure:mini_buzzer", {
    hp_max = 50,
    physical = true,
    collisionbox = {-0.3, -0.3, -0.3, 0.3, 0.3, 0.3},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"wool_yellow.png^[colorize:#FFFF00:150"},
    fly = true,
    damage = 10,
    
    on_activate = function(self, staticdata)
        self.timer = 0
        self.target = nil
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Find nearest player
        if not self.target then
            local players = minetest.get_connected_players()
            local nearest_dist = 100
            
            for _, player in ipairs(players) do
                local dist = vector.distance(pos, player:get_pos())
                if dist < nearest_dist then
                    nearest_dist = dist
                    self.target = player
                end
            end
        end
        
        -- Chase target
        if self.target and self.target:get_pos() then
            local target_pos = self.target:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            self.object:set_velocity(vector.multiply(dir, 20))
            
            -- Explode on contact
            if vector.distance(pos, target_pos) < 2 then
                tnt.boom(pos, {radius = 3})
                self.object:remove()
            end
        end
        
        -- Limited lifespan
        if self.timer > 10 then
            self.object:remove()
        end
    end,
})

-- Robot Hornet Boss
minetest.register_entity("nullifier_adventure:robot_hornet", {
    hp_max = 7000,
    physical = true,
    collisionbox = {-2.5, -1, -2.5, 2.5, 4, 2.5},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 4, y = 4},
    textures = {"default_steel_block.png^[colorize:#FF0000:50^default_mese_crystal.png"},
    makes_footstep_sound = false,
    walk_velocity = 8,
    run_velocity = 16,
    fly = true,
    damage = 45,
    armor = 20,
    glow = 10,
    
    -- Robot Hornet properties
    missile_timer = 0,
    laser_timer = 0,
    shield_timer = 0,
    repair_timer = 0,
    shield_active = false,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 20})
        self.object:set_nametag_attributes({
            text = "ROBOT HORNET - The Mechanical Menace",
            color = "#FF0000"
        })
        
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("ROBOT HORNET SYSTEMS ONLINE!")
        minetest.chat_send_all("TARGET ACQUIRED. ELIMINATION PROTOCOL ACTIVE.")
        minetest.chat_send_all("===============================================")
        
        -- Mechanical sounds
        self.engine_sound = minetest.sound_play("default_cool_lava", {
            object = self.object,
            gain = 1.0,
            pitch = 0.5,
            loop = true,
        })
    end,
    
    on_step = function(self, dtime)
        self.missile_timer = self.missile_timer + dtime
        self.laser_timer = self.laser_timer + dtime
        self.shield_timer = self.shield_timer + dtime
        self.repair_timer = self.repair_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Hover pattern
        local hover_height = 130 + math.sin(minetest.get_gametime() * 0.5) * 10
        if pos.y < hover_height then
            self.object:add_velocity({x = 0, y = 2, z = 0})
        elseif pos.y > hover_height + 5 then
            self.object:add_velocity({x = 0, y = -2, z = 0})
        end
        
        -- Homing missiles
        if self.missile_timer > 3 then
            self.missile_timer = 0
            
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 80 then
                    -- Launch missile
                    local missile_pos = {
                        x = pos.x + math.random(-2, 2),
                        y = pos.y - 1,
                        z = pos.z + math.random(-2, 2)
                    }
                    
                    local missile = minetest.add_entity(missile_pos, "nullifier_adventure:homing_missile")
                    if missile then
                        local ent = missile:get_luaentity()
                        if ent then
                            ent.target = player
                        end
                    end
                    
                    minetest.sound_play("default_dug_metal", {
                        pos = pos,
                        gain = 1.0,
                        pitch = 2.0,
                    })
                end
            end
        end
        
        -- Laser sweep
        if self.laser_timer > 5 then
            self.laser_timer = 0
            
            minetest.chat_send_all("ROBOT HORNET: LASER SWEEP INITIATED")
            
            -- Sweeping laser beam
            for angle = 0, math.pi * 2, math.pi / 20 do
                minetest.after(angle, function()
                    if self.object then
                        for dist = 1, 40 do
                            local laser_pos = {
                                x = pos.x + math.cos(angle) * dist,
                                y = pos.y,
                                z = pos.z + math.sin(angle) * dist
                            }
                            
                            minetest.add_particle({
                                pos = laser_pos,
                                velocity = {x = 0, y = 0, z = 0},
                                acceleration = {x = 0, y = 0, z = 0},
                                expirationtime = 0.2,
                                size = 3,
                                texture = "default_mese_crystal.png^[colorize:#FF0000:255",
                                glow = 14,
                            })
                            
                            -- Damage check
                            local objs = minetest.get_objects_inside_radius(laser_pos, 2)
                            for _, obj in ipairs(objs) do
                                if obj:is_player() then
                                    obj:punch(self.object, 1.0, {
                                        full_punch_interval = 1.0,
                                        damage_groups = {fleshy = 15}
                                    }, nil)
                                end
                            end
                        end
                    end
                end)
            end
        end
        
        -- Energy shield
        if self.shield_timer > 10 then
            self.shield_timer = 0
            self.shield_active = not self.shield_active
            
            if self.shield_active then
                minetest.chat_send_all("ROBOT HORNET: SHIELDS ACTIVATED")
                self.object:set_armor_groups({fleshy = 100})
                
                -- Shield visual
                minetest.add_particlespawner({
                    amount = 50,
                    time = 10,
                    minpos = vector.subtract(pos, 3),
                    maxpos = vector.add(pos, 3),
                    texture = "default_mese_crystal.png^[colorize:#00FFFF:100",
                    glow = 10,
                })
            else
                minetest.chat_send_all("ROBOT HORNET: SHIELDS DEACTIVATED")
                self.object:set_armor_groups({fleshy = 20})
            end
        end
        
        -- Self-repair
        if self.repair_timer > 15 then
            self.repair_timer = 0
            
            local hp = self.object:get_hp()
            if hp < self.hp_max then
                self.object:set_hp(hp + 500)
                
                minetest.chat_send_all("ROBOT HORNET: SELF-REPAIR PROTOCOL")
                
                -- Repair particles
                minetest.add_particlespawner({
                    amount = 30,
                    time = 2,
                    minpos = vector.subtract(pos, 2),
                    maxpos = vector.add(pos, 2),
                    texture = "default_tool_steelpick.png",
                    glow = 5,
                })
            end
        end
        
        -- Movement pattern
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
    
    on_die = function(self, killer)
        if self.engine_sound then
            minetest.sound_stop(self.engine_sound)
        end
        
        minetest.chat_send_all("ROBOT HORNET: CRITICAL SYSTEM FAILURE")
        
        -- Explosion on death
        tnt.boom(self.object:get_pos(), {radius = 10})
    end,
})

-- Homing Missile
minetest.register_entity("nullifier_adventure:homing_missile", {
    physical = true,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"default_steel_block.png^[colorize:#FF0000:200"},
    glow = 10,
    
    on_activate = function(self, staticdata)
        self.timer = 0
        self.target = nil
        
        -- Smoke trail
        self.smoke_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.smoke_timer = self.smoke_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Smoke trail
        if self.smoke_timer > 0.05 then
            self.smoke_timer = 0
            
            minetest.add_particle({
                pos = pos,
                velocity = {x = 0, y = 1, z = 0},
                acceleration = {x = 0, y = 0, z = 0},
                expirationtime = 1,
                size = 3,
                texture = "default_item_smoke.png",
            })
        end
        
        -- Home in on target
        if self.target and self.target:get_pos() then
            local target_pos = self.target:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            -- Accelerating missile
            local speed = 10 + (self.timer * 5)
            self.object:set_velocity(vector.multiply(dir, speed))
            
            -- Explode on impact
            if vector.distance(pos, target_pos) < 2 then
                tnt.boom(pos, {radius = 5, damage_radius = 10})
                self.object:remove()
            end
        end
        
        -- Hit terrain
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            tnt.boom(pos, {radius = 5})
            self.object:remove()
        end
        
        -- Self-destruct after 10 seconds
        if self.timer > 10 then
            tnt.boom(pos, {radius = 3})
            self.object:remove()
        end
    end,
})

-- Auto-spawn flying bosses
minetest.after(20, function()
    -- Spawn at different heights around Kitty Mountain
    local spawn_positions = {
        {x = 350, y = 200, z = 300, boss = "nullifier_adventure:light_flyer"},
        {x = 250, y = 180, z = 350, boss = "nullifier_adventure:hyper_buzzer"},
        {x = 300, y = 160, z = 250, boss = "nullifier_adventure:robot_hornet"}
    }
    
    for _, spawn_data in ipairs(spawn_positions) do
        minetest.add_entity(spawn_data, spawn_data.boss)
    end
    
    minetest.chat_send_all("===============================================")
    minetest.chat_send_all("THE SKY DARKENS WITH FLYING TERRORS!")
    minetest.chat_send_all("Light-Flyer, Hyper Buzzer, and Robot Hornet")
    minetest.chat_send_all("have arrived at Kitty Mountain!")
    minetest.chat_send_all("===============================================")
end)