-- The All and All - Ultimate Merged Entity
local S = minetest.get_translator("nullifier_adventure")

-- The All and All - Merger of Everything
minetest.register_entity("nullifier_adventure:all_and_all", {
    hp_max = 50000, -- Massive health
    physical = true,
    collisionbox = {-5, 0, -5, 5, 10, 5},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 10, y = 10},
    textures = {"default_obsidian.png^[colorize:#FFFFFF:50^[colorize:#FF00FF:50^[colorize:#00FFFF:50"},
    makes_footstep_sound = true,
    walk_velocity = 10,
    run_velocity = 20,
    fly = true,
    damage = 100,
    armor = 10,
    glow = 14,
    
    -- Properties from all entities
    current_form = "merged",
    ability_timer = 0,
    teleport_timer = 0,
    spawn_timer = 0,
    attack_pattern = 1,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({
            fleshy = 10,
            fire = 0,
            water = 0,
            immortal = 0
        })
        
        self.object:set_nametag_attributes({
            text = "THE ALL AND ALL - CONVERGENCE OF EVERYTHING",
            color = "#FFFFFF"
        })
        
        -- Can fly
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        
        -- Announce arrival
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("THE ALL AND ALL HAS AWAKENED!")
        minetest.chat_send_all("ALL REALITIES CONVERGE INTO ONE!")
        minetest.chat_send_all("===============================================")
        
        -- Change sky for dramatic effect
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            player:set_sky({
                base_color = "#FF00FF",
                type = "plain",
                clouds = false,
            })
        end
    end,
    
    on_step = function(self, dtime)
        self.ability_timer = self.ability_timer + dtime
        self.teleport_timer = self.teleport_timer + dtime
        self.spawn_timer = self.spawn_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Constant reality warping effect
        minetest.add_particlespawner({
            amount = 50,
            time = 0.1,
            minpos = vector.subtract(pos, 5),
            maxpos = vector.add(pos, 5),
            minvel = {x = -10, y = -10, z = -10},
            maxvel = {x = 10, y = 10, z = 10},
            texture = "default_mese_crystal.png^[colorize:#FFFFFF:200",
            glow = 14,
        })
        
        -- Use random ability every 2 seconds
        if self.ability_timer > 2 then
            self.ability_timer = 0
            self:use_random_ability()
        end
        
        -- Teleport like Arciledeus
        if self.teleport_timer > 1 then
            self.teleport_timer = 0
            
            local new_pos = {
                x = pos.x + math.random(-30, 30),
                y = pos.y + math.random(-10, 20),
                z = pos.z + math.random(-30, 30)
            }
            
            -- Teleport effect
            for i = 1, 100 do
                minetest.add_particle({
                    pos = pos,
                    velocity = {
                        x = math.random(-20, 20),
                        y = math.random(-20, 20),
                        z = math.random(-20, 20)
                    },
                    acceleration = {x = 0, y = 0, z = 0},
                    expirationtime = 1,
                    size = 3,
                    texture = "default_mese_crystal.png",
                    glow = 14,
                })
            end
            
            self.object:set_pos(new_pos)
        end
        
        -- Spawn copies of other mobs
        if self.spawn_timer > 5 then
            self.spawn_timer = 0
            self:spawn_minions()
        end
        
        -- Basic AI - hunt players
        local players = minetest.get_connected_players()
        if #players > 0 then
            local target = players[math.random(1, #players)]
            local target_pos = target:get_pos()
            
            -- Fly toward target
            local dir = vector.direction(pos, target_pos)
            self.object:set_velocity({
                x = dir.x * self.run_velocity,
                y = dir.y * self.run_velocity,
                z = dir.z * self.run_velocity
            })
            
            -- Face target
            local yaw = math.atan2(dir.z, dir.x)
            self.object:set_yaw(yaw)
        end
    end,
    
    use_random_ability = function(self)
        local ability = math.random(1, 15)
        local pos = self.object:get_pos()
        
        if ability == 1 then
            -- Nullifier's void blast
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 50 then
                    player:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 20}
                    })
                end
            end
            minetest.chat_send_all("The All and All uses VOID BLAST!")
            
        elseif ability == 2 then
            -- Arixous's healing (heals itself)
            self.object:set_hp(self.object:get_hp() + 500)
            minetest.add_particlespawner({
                amount = 100,
                time = 1,
                minpos = pos,
                maxpos = vector.add(pos, {x = 0, y = 10, z = 0}),
                texture = "heart.png",
                glow = 10,
            })
            
        elseif ability == 3 then
            -- Arciledeus's ghost brains
            for i = 1, 10 do
                local brain_pos = {
                    x = pos.x + math.random(-10, 10),
                    y = pos.y + math.random(2, 8),
                    z = pos.z + math.random(-10, 10)
                }
                minetest.add_entity(brain_pos, "nullifier_adventure:ghost_brain")
            end
            
        elseif ability == 4 then
            -- Dragon fire breath
            for i = 1, 30 do
                local fire_pos = vector.add(pos, {
                    x = math.random(-5, 5),
                    y = math.random(-5, 5),
                    z = math.random(-5, 5)
                })
                
                local fire = minetest.add_entity(fire_pos, "nullifier_adventure:dragon_fire")
                if fire then
                    fire:set_velocity({
                        x = math.random(-20, 20),
                        y = math.random(-10, 10),
                        z = math.random(-20, 20)
                    })
                end
            end
            
        elseif ability == 5 then
            -- Creeper explosion
            tnt.boom(pos, {radius = 15, damage_radius = 30})
            
        elseif ability == 6 then
            -- Enderman teleport all players
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local new_pos = {
                    x = player:get_pos().x + math.random(-20, 20),
                    y = player:get_pos().y + math.random(0, 10),
                    z = player:get_pos().z + math.random(-20, 20)
                }
                player:set_pos(new_pos)
                minetest.chat_send_player(player:get_player_name(), 
                    "The All and All warps reality around you!")
            end
            
        elseif ability == 7 then
            -- Spawn command blocks
            for i = 1, 5 do
                local block_pos = {
                    x = pos.x + math.random(-20, 20),
                    y = pos.y,
                    z = pos.z + math.random(-20, 20)
                }
                minetest.set_node(block_pos, {name = "nullifier_adventure:command_block"})
            end
            
        elseif ability == 8 then
            -- Create darkmatter pools
            for i = 1, 10 do
                local dark_pos = {
                    x = pos.x + math.random(-30, 30),
                    y = pos.y - 5,
                    z = pos.z + math.random(-30, 30)
                }
                minetest.set_node(dark_pos, {name = "nullifier_adventure:darkmatter_source"})
            end
            
        elseif ability == 9 then
            -- Time manipulation - speed up everything
            local objs = minetest.get_objects_inside_radius(pos, 50)
            for _, obj in ipairs(objs) do
                if obj ~= self.object then
                    obj:set_velocity(vector.multiply(obj:get_velocity(), 5))
                end
            end
            
        elseif ability == 10 then
            -- Reality tear - create random portals
            local portal_types = {
                "nullifier_adventure:void_portal",
                "nullifier_adventure:nether_portal",
                "nullifier_adventure:end_portal",
                "nullifier_adventure:underworld_portal"
            }
            
            local portal_pos = {
                x = pos.x + math.random(-10, 10),
                y = pos.y,
                z = pos.z + math.random(-10, 10)
            }
            
            minetest.set_node(portal_pos, {
                name = portal_types[math.random(1, #portal_types)]
            })
            
        elseif ability == 11 then
            -- Gravity manipulation
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                player:set_physics_override({
                    gravity = math.random() * 2 - 0.5, -- Random gravity
                })
                
                minetest.after(5, function()
                    if player then
                        player:set_physics_override({
                            gravity = 1.0,
                        })
                    end
                end)
            end
            
        elseif ability == 12 then
            -- Transform blocks
            for x = -20, 20, 5 do
                for y = -10, 10, 5 do
                    for z = -20, 20, 5 do
                        local transform_pos = vector.add(pos, {x = x, y = y, z = z})
                        local node = minetest.get_node(transform_pos)
                        
                        if node.name ~= "air" then
                            local new_blocks = {
                                "default:obsidian",
                                "default:mese",
                                "nullifier_adventure:void_stone",
                                "nullifier_adventure:netherrack",
                                "default:diamondblock"
                            }
                            
                            minetest.set_node(transform_pos, {
                                name = new_blocks[math.random(1, #new_blocks)]
                            })
                        end
                    end
                end
            end
            
        elseif ability == 13 then
            -- Lightning storm
            for i = 1, 20 do
                local strike_pos = {
                    x = pos.x + math.random(-40, 40),
                    y = pos.y,
                    z = pos.z + math.random(-40, 40)
                }
                
                minetest.add_particlespawner({
                    amount = 50,
                    time = 0.1,
                    minpos = {x = strike_pos.x, y = strike_pos.y + 30, z = strike_pos.z},
                    maxpos = strike_pos,
                    texture = "default_mese_crystal.png",
                    glow = 14,
                })
                
                local objs = minetest.get_objects_inside_radius(strike_pos, 5)
                for _, obj in ipairs(objs) do
                    if obj:is_player() then
                        obj:punch(self.object, 1.0, {
                            full_punch_interval = 1.0,
                            damage_groups = {fleshy = 15}
                        })
                    end
                end
            end
            
        elseif ability == 14 then
            -- Summon all bosses
            local bosses = {
                "nullifier_adventure:void_titan",
                "nullifier_adventure:dragon",
                "nullifier_adventure:giant_frog"
            }
            
            local boss_pos = {
                x = pos.x + math.random(-20, 20),
                y = pos.y,
                z = pos.z + math.random(-20, 20)
            }
            
            minetest.add_entity(boss_pos, bosses[math.random(1, #bosses)])
            
        elseif ability == 15 then
            -- Ultimate attack - copy abilities from all mobs
            minetest.chat_send_all("THE ALL AND ALL USES ULTIMATE CONVERGENCE!")
            
            -- Use multiple abilities at once
            self:use_random_ability()
            self:use_random_ability()
            self:use_random_ability()
        end
    end,
    
    spawn_minions = function(self)
        local pos = self.object:get_pos()
        
        -- Spawn random mobs from the entire game
        local all_mobs = {
            "nullifier_adventure:bombo",
            "nullifier_adventure:creeper",
            "nullifier_adventure:zombie_fast",
            "nullifier_adventure:skeleton_mage",
            "nullifier_adventure:void_wraith",
            "nullifier_adventure:nullifier_enderman",
            "nullifier_adventure:spider",
            "nullifier_adventure:slime_large",
            "nullifier_adventure:frog"
        }
        
        for i = 1, 5 do
            local spawn_pos = {
                x = pos.x + math.random(-15, 15),
                y = pos.y,
                z = pos.z + math.random(-15, 15)
            }
            
            minetest.add_entity(spawn_pos, all_mobs[math.random(1, #all_mobs)])
        end
    end,
    
    on_punch = function(self, puncher)
        -- Retaliate with random effect
        self:use_random_ability()
        
        -- Sometimes split into multiple forms
        if math.random(1, 10) == 1 then
            local pos = self.object:get_pos()
            
            minetest.add_entity(vector.add(pos, {x = 5, y = 0, z = 0}), 
                "nullifier_adventure:nullifier_enhanced")
            minetest.add_entity(vector.add(pos, {x = -5, y = 0, z = 0}), 
                "nullifier_adventure:arixous")
            minetest.add_entity(vector.add(pos, {x = 0, y = 0, z = 5}), 
                "nullifier_adventure:arciledeus")
            
            minetest.chat_send_all("The All and All splits into its components!")
        end
    end,
    
    on_death = function(self, killer)
        local pos = self.object:get_pos()
        
        -- Epic death
        minetest.chat_send_all("THE ALL AND ALL HAS BEEN DEFEATED!")
        minetest.chat_send_all("Reality begins to stabilize...")
        
        -- Massive loot explosion
        local loot = {
            "nullifier_adventure:void_essence",
            "nullifier_adventure:master_crystal",
            "nullifier_adventure:dragon_heart",
            "default:diamondblock",
            "default:mese",
            "nullifier_adventure:fire_staff",
            "nullifier_adventure:lightning_staff",
            "nullifier_adventure:void_staff"
        }
        
        for i = 1, 50 do
            local loot_pos = {
                x = pos.x + math.random(-10, 10),
                y = pos.y + math.random(0, 10),
                z = pos.z + math.random(-10, 10)
            }
            
            minetest.add_item(loot_pos, loot[math.random(1, #loot)])
        end
        
        -- Reset sky
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            player:set_sky({
                base_color = nil,
                type = "regular",
                clouds = true,
            })
        end
        
        -- But it will return...
        minetest.after(300, function()
            minetest.chat_send_all("You feel reality beginning to converge again...")
            minetest.add_entity({x = 0, y = 200, z = 0}, "nullifier_adventure:all_and_all")
        end)
    end,
})

-- Command to summon The All and All
minetest.register_chatcommand("summon_all", {
    params = "",
    description = "Summon The All and All (WARNING: EXTREMELY DANGEROUS)",
    privs = {server = true},
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            local pos = player:get_pos()
            pos.y = pos.y + 50
            
            minetest.add_entity(pos, "nullifier_adventure:all_and_all")
            return true, "The All and All has been summoned! Prepare for chaos!"
        end
        return false, "Failed to summon The All and All"
    end,
})

-- Auto-spawn The All and All after 10 minutes
minetest.after(600, function()
    if math.random(1, 2) == 1 then -- 50% chance
        minetest.add_entity({x = 0, y = 200, z = 0}, "nullifier_adventure:all_and_all")
    end
end)