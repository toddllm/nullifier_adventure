-- Extra Void Dimension Features
local S = minetest.get_translator("nullifier_adventure")

-- Void Corruption - spreads like infection
minetest.register_abm({
    label = "Void Corruption Spread",
    nodenames = {"nullifier_adventure:void_stone_corrupted"},
    neighbors = {"group:stone", "default:dirt", "default:sand"},
    interval = 10,
    chance = 3,
    action = function(pos, node)
        local positions = {
            {x = pos.x + 1, y = pos.y, z = pos.z},
            {x = pos.x - 1, y = pos.y, z = pos.z},
            {x = pos.x, y = pos.y + 1, z = pos.z},
            {x = pos.x, y = pos.y - 1, z = pos.z},
            {x = pos.x, y = pos.y, z = pos.z + 1},
            {x = pos.x, y = pos.y, z = pos.z - 1},
        }
        
        for _, p in ipairs(positions) do
            local n = minetest.get_node(p)
            if n.name ~= "air" and n.name ~= "nullifier_adventure:void_stone_corrupted" then
                minetest.set_node(p, {name = "nullifier_adventure:void_stone_corrupted"})
            end
        end
    end,
})

-- Void Storm Entity
minetest.register_entity("nullifier_adventure:void_storm", {
    physical = false,
    collisionbox = {-5, -5, -5, 5, 5, 5},
    visual = "sprite",
    visual_size = {x = 10, y = 10},
    textures = {"default_cloud.png^[colorize:#FF00FF:200"},
    glow = 14,
    
    on_activate = function(self, staticdata)
        self.timer = 0
        self.storm_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.storm_timer = self.storm_timer + dtime
        
        -- Move randomly
        if self.timer > 5 then
            self.timer = 0
            self.object:set_velocity({
                x = math.random(-5, 5),
                y = math.random(-2, 2),
                z = math.random(-5, 5)
            })
        end
        
        -- Create storm effects
        if self.storm_timer > 0.5 then
            self.storm_timer = 0
            local pos = self.object:get_pos()
            
            -- Lightning strikes
            for i = 1, 3 do
                local strike_pos = {
                    x = pos.x + math.random(-10, 10),
                    y = pos.y - 20,
                    z = pos.z + math.random(-10, 10)
                }
                
                -- Find ground
                for y = strike_pos.y, strike_pos.y - 100, -1 do
                    local check_pos = {x = strike_pos.x, y = y, z = strike_pos.z}
                    local node = minetest.get_node(check_pos)
                    if node.name ~= "air" then
                        -- Strike here
                        minetest.set_node(check_pos, {name = "nullifier_adventure:void_stone_corrupted"})
                        
                        -- Damage nearby players
                        local players = minetest.get_objects_inside_radius(check_pos, 5)
                        for _, obj in ipairs(players) do
                            if obj:is_player() then
                                obj:punch(self.object, 1.0, {
                                    full_punch_interval = 1.0,
                                    damage_groups = {fleshy = 10}
                                })
                                minetest.chat_send_player(obj:get_player_name(), 
                                    "You are struck by void lightning!")
                            end
                        end
                        
                        -- Visual effect
                        minetest.add_particlespawner({
                            amount = 50,
                            time = 0.1,
                            minpos = check_pos,
                            maxpos = {x = check_pos.x, y = pos.y, z = check_pos.z},
                            texture = "default_mese_crystal.png^[colorize:#FF00FF:200",
                            glow = 14,
                        })
                        
                        break
                    end
                end
            end
        end
    end,
})

-- Void Titan - Mini Boss
minetest.register_entity("nullifier_adventure:void_titan", {
    hp_max = 500,
    physical = true,
    collisionbox = {-2, 0, -2, 2, 8, 2},
    visual = "mesh",
    visual_size = {x = 5, y = 5},
    mesh = "character.b3d",
    textures = {"default_obsidian.png^[colorize:#FF00FF:200"},
    makes_footstep_sound = true,
    view_range = 100,
    walk_velocity = 4,
    run_velocity = 8,
    damage = 40,
    armor = 30,
    attack_type = "dogfight",
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 30})
        self.object:set_nametag_attributes({
            text = "VOID TITAN",
            color = "#FF00FF"
        })
        self.object:set_properties({
            glow = 12,
        })
        self.attack_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.attack_timer = self.attack_timer + dtime
        
        -- Special attacks
        if self.attack_timer > 5 then
            self.attack_timer = 0
            
            local pos = self.object:get_pos()
            
            -- Void explosion
            minetest.add_particlespawner({
                amount = 200,
                time = 0.5,
                minpos = vector.subtract(pos, 5),
                maxpos = vector.add(pos, 5),
                texture = "default_obsidian.png",
                glow = 10,
            })
            
            -- Area damage
            local players = minetest.get_objects_inside_radius(pos, 20)
            for _, obj in ipairs(players) do
                if obj:is_player() then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 20}
                    })
                    
                    -- Knockback
                    local player_pos = obj:get_pos()
                    local dir = vector.direction(pos, player_pos)
                    obj:add_velocity(vector.multiply(dir, 30))
                end
            end
            
            -- Summon void wraiths
            for i = 1, 2 do
                local spawn_pos = {
                    x = pos.x + math.random(-5, 5),
                    y = pos.y,
                    z = pos.z + math.random(-5, 5)
                }
                minetest.add_entity(spawn_pos, "nullifier_adventure:void_wraith")
            end
        end
        
        -- Basic AI
        local all_objects = minetest.get_objects_inside_radius(self.object:get_pos(), 50)
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local pos = self.object:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 5 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                end
                
                if dist < 50 then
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
    
    on_death = function(self, killer)
        local pos = self.object:get_pos()
        
        -- Drop void crystals
        for i = 1, math.random(5, 10) do
            minetest.add_item(pos, "nullifier_adventure:void_essence")
        end
        
        minetest.chat_send_all("A Void Titan has been defeated!")
    end,
})

-- Void Essence - Powerful crafting material
minetest.register_craftitem("nullifier_adventure:void_essence", {
    description = "Void Essence - Concentrated void energy",
    inventory_image = "default_mese_crystal.png^[colorize:#FF00FF:200",
    groups = {not_in_creative_inventory = 0},
})

-- Automatic void events
local void_event_timer = 0
minetest.register_globalstep(function(dtime)
    void_event_timer = void_event_timer + dtime
    
    if void_event_timer > 60 then -- Every minute
        void_event_timer = 0
        
        -- Check for players in void dimension
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            local pos = player:get_pos()
            
            if pos.y < -29000 and pos.y > -30000 then
                -- Random void events
                local event = math.random(1, 4)
                
                if event == 1 then
                    -- Spawn void storm
                    local storm_pos = {
                        x = pos.x + math.random(-50, 50),
                        y = pos.y + 30,
                        z = pos.z + math.random(-50, 50)
                    }
                    minetest.add_entity(storm_pos, "nullifier_adventure:void_storm")
                    minetest.chat_send_player(player:get_player_name(), 
                        "A VOID STORM approaches!")
                    
                elseif event == 2 then
                    -- Spawn void titan
                    local titan_pos = {
                        x = pos.x + math.random(-40, 40),
                        y = pos.y,
                        z = pos.z + math.random(-40, 40)
                    }
                    minetest.add_entity(titan_pos, "nullifier_adventure:void_titan")
                    minetest.chat_send_player(player:get_player_name(), 
                        "A VOID TITAN emerges from the darkness!")
                    
                elseif event == 3 then
                    -- Void surge - temporary buff/debuff
                    minetest.chat_send_player(player:get_player_name(), 
                        "You feel the void surge through you!")
                    player:set_physics_override({
                        speed = 2.0,
                        jump = 2.0,
                        gravity = 0.5,
                    })
                    
                    minetest.after(30, function()
                        if player then
                            player:set_physics_override({
                                speed = 1.0,
                                jump = 1.0,
                                gravity = 1.0,
                            })
                        end
                    end)
                end
            end
        end
    end
end)

-- Void artifacts
minetest.register_node("nullifier_adventure:void_artifact", {
    description = "Ancient Void Artifact",
    tiles = {"default_obsidian.png^default_mese_block.png^[colorize:#FF00FF:150"},
    groups = {cracky = 1, level = 3},
    light_source = 14,
    sounds = default.node_sound_stone_defaults(),
    
    on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if clicker:is_player() then
            local name = clicker:get_player_name()
            
            -- Grant temporary powers
            minetest.chat_send_player(name, "You touch the artifact and gain void powers!")
            
            -- Void immunity
            clicker:set_armor_groups({immortal = 1})
            
            minetest.after(60, function()
                if clicker then
                    clicker:set_armor_groups({fleshy = 100})
                    minetest.chat_send_player(name, "The void powers fade...")
                end
            end)
            
            -- Remove artifact
            minetest.set_node(pos, {name = "air"})
            
            -- Spawn guardians
            for i = 1, 5 do
                local guard_pos = {
                    x = pos.x + math.random(-10, 10),
                    y = pos.y,
                    z = pos.z + math.random(-10, 10)
                }
                minetest.add_entity(guard_pos, "nullifier_adventure:void_wraith")
            end
        end
    end,
})

-- Place artifacts in void dimension
minetest.register_on_generated(function(minp, maxp, seed)
    if maxp.y < -29000 and minp.y > -30000 then
        if math.random(1, 10) == 1 then
            local pos = {
                x = math.random(minp.x, maxp.x),
                y = math.random(minp.y, maxp.y),
                z = math.random(minp.z, maxp.z)
            }
            
            minetest.set_node(pos, {name = "nullifier_adventure:void_artifact"})
        end
    end
end)