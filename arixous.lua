-- Arixous Implementation - The Cellular Evolution Entity
local S = minetest.get_translator("nullifier_adventure")

-- Arixous Forms
local EQUINE_FORM = 1
local DRACONIC_FORM = 2
local MECHANICAL_FORM = 3

-- Arixous - Multi-forme Entity
minetest.register_entity("nullifier_adventure:arixous", {
    hp_max = 2000,
    physical = true,
    collisionbox = {-1, 0, -1, 1, 3, 1},
    visual = "mesh",
    visual_size = {x = 2, y = 2},
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#FFD700:100^[colorize:#FF69B4:50"},
    makes_footstep_sound = true,
    view_range = 100,
    walk_velocity = 3,
    run_velocity = 6,
    damage = 0, -- Arixous doesn't attack allies
    armor = 10,
    
    -- Arixous properties
    current_form = EQUINE_FORM,
    form_timer = 0,
    heal_timer = 0,
    protect_timer = 0,
    cellular_assembly = 30,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 10})
        self:update_form()
        self.state = "protect"
        self.timer = 0
    end,
    
    update_form = function(self)
        if self.current_form == EQUINE_FORM then
            -- Equine Form - 30% assembly
            self.object:set_properties({
                collisionbox = {-0.8, 0, -0.8, 0.8, 2, 0.8},
                visual_size = {x = 1.5, y = 1.5},
                textures = {"character.png^[colorize:#E6E6FA:150^[colorize:#FFB6C1:100"},
                hp_max = 1000,
            })
            self.object:set_nametag_attributes({
                text = "Arixous - Equine Form (Harmony Bearer)",
                color = "#FFB6C1"
            })
        elseif self.current_form == DRACONIC_FORM then
            -- Draconic Form - 50% assembly
            self.object:set_properties({
                collisionbox = {-1.5, 0, -1.5, 1.5, 4, 1.5},
                visual_size = {x = 3, y = 3},
                textures = {"character.png^[colorize:#191970:150^[colorize:#9400D3:100"},
                hp_max = 1500,
            })
            self.object:set_nametag_attributes({
                text = "Arixous - Draconic Form (Balance Keeper)",
                color = "#9400D3"
            })
        elseif self.current_form == MECHANICAL_FORM then
            -- Mechanical Form - 100% assembly
            self.object:set_properties({
                collisionbox = {-2, 0, -2, 2, 6, 2},
                visual_size = {x = 4, y = 4},
                textures = {"character.png^[colorize:#C0C0C0:150^[colorize:#00FF00:50"},
                hp_max = 3000,
            })
            self.object:set_nametag_attributes({
                text = "Arixous - Mechanical Form (Evolution Engine)",
                color = "#00FF00"
            })
        end
        
        self.object:set_properties({
            glow = 12,
        })
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Form transformation based on threat level
        self.form_timer = self.form_timer + dtime
        if self.form_timer > 10 then
            self.form_timer = 0
            self:assess_threat_and_transform()
        end
        
        -- Healing aura
        self.heal_timer = self.heal_timer + dtime
        if self.heal_timer > 2 then
            self.heal_timer = 0
            self:healing_aura()
        end
        
        -- Protection abilities
        self.protect_timer = self.protect_timer + dtime
        if self.protect_timer > 1 then
            self.protect_timer = 0
            self:protect_allies()
        end
        
        -- Movement AI
        self:ally_ai(dtime)
    end,
    
    assess_threat_and_transform = function(self)
        local pos = self.object:get_pos()
        local threat_level = 0
        
        -- Count hostile entities
        local all_objects = minetest.get_objects_inside_radius(pos, 50)
        for _, obj in ipairs(all_objects) do
            local ent = obj:get_luaentity()
            if ent and (ent.name:find("nullifier") or ent.name:find("null_")) then
                threat_level = threat_level + 1
            end
        end
        
        -- Transform based on threat
        local old_form = self.current_form
        
        if threat_level >= 10 then
            self.current_form = MECHANICAL_FORM
            self.cellular_assembly = 100
        elseif threat_level >= 5 then
            self.current_form = DRACONIC_FORM
            self.cellular_assembly = 50
        else
            self.current_form = EQUINE_FORM
            self.cellular_assembly = 30
        end
        
        if old_form ~= self.current_form then
            self:update_form()
            self:transformation_effect()
        end
    end,
    
    transformation_effect = function(self)
        local pos = self.object:get_pos()
        
        -- Cellular reorganization particles
        minetest.add_particlespawner({
            amount = 100,
            time = 1,
            minpos = vector.subtract(pos, 2),
            maxpos = vector.add(pos, 2),
            minvel = {x = -5, y = 0, z = -5},
            maxvel = {x = 5, y = 5, z = 5},
            texture = "default_mese_crystal.png^[colorize:#FFD700:150",
            glow = 14,
        })
        
        local form_names = {
            [EQUINE_FORM] = "Equine Form - Healing and Harmony",
            [DRACONIC_FORM] = "Draconic Form - Balance and Protection", 
            [MECHANICAL_FORM] = "Mechanical Form - Maximum Power"
        }
        
        minetest.chat_send_all("Arixous transforms into " .. form_names[self.current_form] .. "!")
    end,
    
    healing_aura = function(self)
        local pos = self.object:get_pos()
        
        if self.current_form == EQUINE_FORM then
            -- Strongest healing in Equine form
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 20 then
                    local hp = player:get_hp()
                    local max_hp = player:get_properties().hp_max
                    if hp < max_hp then
                        player:set_hp(math.min(hp + 5, max_hp))
                        
                        -- Healing particles
                        minetest.add_particlespawner({
                            amount = 20,
                            time = 0.5,
                            minpos = player_pos,
                            maxpos = vector.add(player_pos, {x = 0, y = 2, z = 0}),
                            texture = "heart.png",
                            glow = 10,
                        })
                    end
                end
            end
        end
    end,
    
    protect_allies = function(self)
        local pos = self.object:get_pos()
        
        if self.current_form == DRACONIC_FORM then
            -- Create protective barriers
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 30 then
                    -- Damage reduction buff
                    local player_name = player:get_player_name()
                    
                    -- Create protective particle effect
                    minetest.add_particlespawner({
                        amount = 10,
                        time = 1,
                        minpos = player_pos,
                        maxpos = vector.add(player_pos, {x = 0, y = 2, z = 0}),
                        texture = "default_obsidian_glass.png^[colorize:#9400D3:100",
                        glow = 8,
                    })
                end
            end
        elseif self.current_form == MECHANICAL_FORM then
            -- Data Stream protection - analyze and counter threats
            local all_objects = minetest.get_objects_inside_radius(pos, 40)
            for _, obj in ipairs(all_objects) do
                local ent = obj:get_luaentity()
                if ent and ent.name:find("null") then
                    -- Weaken hostile entities
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 10}
                    })
                    
                    -- Data disruption effect
                    local ent_pos = obj:get_pos()
                    minetest.add_particlespawner({
                        amount = 30,
                        time = 0.2,
                        minpos = ent_pos,
                        maxpos = ent_pos,
                        texture = "default_mese_crystal_fragment.png^[colorize:#00FF00:150",
                        glow = 12,
                    })
                end
            end
        end
    end,
    
    ally_ai = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Find players to protect
        local players = minetest.get_connected_players()
        local closest_player = nil
        local closest_dist = 100
        
        for _, player in ipairs(players) do
            local player_pos = player:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if dist < closest_dist then
                closest_dist = dist
                closest_player = player
            end
        end
        
        if closest_player and closest_dist > 10 then
            -- Move toward players to protect them
            local target_pos = closest_player:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            self.object:set_velocity({
                x = dir.x * self.walk_velocity,
                y = self.object:get_velocity().y,
                z = dir.z * self.walk_velocity
            })
            
            -- Face the player
            local yaw = math.atan2(dir.z, dir.x)
            self.object:set_yaw(yaw)
        elseif not closest_player then
            -- Patrol behavior
            if math.random(1, 50) == 1 then
                self.object:set_velocity({
                    x = math.random(-3, 3),
                    y = 0,
                    z = math.random(-3, 3)
                })
            end
        end
        
        -- Special abilities based on form
        if self.current_form == EQUINE_FORM then
            -- Leave prismatic light trail
            minetest.add_particle({
                pos = pos,
                velocity = {x = 0, y = 0, z = 0},
                acceleration = {x = 0, y = -1, z = 0},
                expirationtime = 2,
                size = 2,
                texture = "default_mese_crystal.png^[colorize:#FFB6C1:100",
                glow = 10,
            })
        elseif self.current_form == DRACONIC_FORM then
            -- Cosmic fire particles
            if math.random(1, 10) == 1 then
                minetest.add_particle({
                    pos = vector.add(pos, {x = 0, y = 2, z = 0}),
                    velocity = {x = math.random(-1, 1), y = 2, z = math.random(-1, 1)},
                    acceleration = {x = 0, y = 0.5, z = 0},
                    expirationtime = 1,
                    size = 3,
                    texture = "default_furnace_fire_fg.png^[colorize:#9400D3:150",
                    glow = 12,
                })
            end
        end
    end,
    
    on_rightclick = function(self, clicker)
        if clicker:is_player() then
            local form_messages = {
                [EQUINE_FORM] = "Arixous (Equine): Peace and healing flow through all things. Let me mend your wounds.",
                [DRACONIC_FORM] = "Arixous (Draconic): Balance must be maintained. I shall protect you from the darkness.",
                [MECHANICAL_FORM] = "Arixous (Mechanical): Systems analyzed. Optimal protection protocols engaged."
            }
            
            minetest.chat_send_player(clicker:get_player_name(), form_messages[self.current_form])
            
            -- Grant temporary buffs based on form
            if self.current_form == EQUINE_FORM then
                -- Full heal
                clicker:set_hp(clicker:get_properties().hp_max)
            elseif self.current_form == DRACONIC_FORM then
                -- Fire resistance
                minetest.chat_send_player(clicker:get_player_name(), 
                    "You feel protected by cosmic flames!")
            elseif self.current_form == MECHANICAL_FORM then
                -- Speed boost
                clicker:set_physics_override({
                    speed = 1.5,
                    jump = 1.5,
                })
                
                minetest.after(60, function()
                    if clicker then
                        clicker:set_physics_override({
                            speed = 1.0,
                            jump = 1.0,
                        })
                    end
                end)
            end
        end
    end,
})

-- Spawn Arixous function
function nullifier_adventure.spawn_arixous()
    local spawn_pos = {x = 0, y = 20, z = 0}
    local pos = {
        x = spawn_pos.x + math.random(-30, 30),
        y = spawn_pos.y + 10,
        z = spawn_pos.z + math.random(-30, 30)
    }
    
    minetest.add_entity(pos, "nullifier_adventure:arixous")
    minetest.chat_send_all("Arixous has arrived to aid in the battle against the Nullifier!")
    minetest.chat_send_all("Arixous can transform between three forms based on threat level.")
end