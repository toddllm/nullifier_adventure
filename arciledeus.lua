-- Arciledeus Implementation
local S = minetest.get_translator("nullifier_adventure")

-- Arciledeus - The Speed Entity
minetest.register_entity("nullifier_adventure:arciledeus", {
    hp_max = 500,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.8, 0.4},
    visual = "mesh",
    visual_size = {x = 1, y = 1},
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#00FFFF:100"},
    makes_footstep_sound = false,
    view_range = 100,
    walk_velocity = 20,
    run_velocity = 70,
    damage = 5,
    armor = 50,
    
    -- Arciledeus properties
    speed_mode = "normal",
    phantom_timer = 0,
    cake_detection_timer = 0,
    ghost_brain_timer = 0,
    attack_mode = false,
    target_player = nil,
    friendly_to_cake_holders = true,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 50})
        self.object:set_nametag_attributes({
            text = "Arciledeus - The Swift Guardian",
            color = "#00FFFF"
        })
        self.object:set_properties({
            glow = 10,
        })
        
        -- Add cape texture overlay
        self.object:set_properties({
            textures = {"character.png^[colorize:#00FFFF:100^nullifier_adventure_cape.png"},
        })
        
        self.state = "wander"
        self.timer = 0
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Cake detection
        self.cake_detection_timer = self.cake_detection_timer + dtime
        if self.cake_detection_timer > 0.5 then
            self.cake_detection_timer = 0
            self:detect_cake_status()
        end
        
        -- Ghost brain illusions
        self.ghost_brain_timer = self.ghost_brain_timer + dtime
        if self.ghost_brain_timer > 5 then
            self.ghost_brain_timer = 0
            self:create_ghost_brains()
        end
        
        -- Phantom behavior
        self.phantom_timer = self.phantom_timer + dtime
        if self.phantom_timer > 2 then
            self.phantom_timer = 0
            self:phantom_behavior()
        end
        
        -- Movement AI
        self:movement_ai(dtime)
    end,
    
    detect_cake_status = function(self)
        local pos = self.object:get_pos()
        local players = minetest.get_connected_players()
        
        for _, player in ipairs(players) do
            local player_pos = player:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if dist < 50 then
                local inv = player:get_inventory()
                local has_cake = false
                
                -- Check for cake in inventory
                for i = 1, inv:get_size("main") do
                    local stack = inv:get_stack("main", i)
                    if stack:get_name():find("cake") then
                        has_cake = true
                        break
                    end
                end
                
                if not has_cake and not self.attack_mode then
                    -- Enter phantom attack mode
                    self.attack_mode = true
                    self.target_player = player
                    self.object:set_properties({
                        textures = {"character.png^[colorize:#FFFFFF:200^nullifier_adventure_cape.png"},
                    })
                    minetest.chat_send_player(player:get_player_name(), 
                        "Arciledeus detects you have no cake! *angry squeaking*")
                elseif has_cake and self.attack_mode and self.target_player == player then
                    -- Calm down
                    self.attack_mode = false
                    self.target_player = nil
                    self.object:set_properties({
                        textures = {"character.png^[colorize:#00FFFF:100^nullifier_adventure_cape.png"},
                    })
                    minetest.chat_send_player(player:get_player_name(), 
                        "Arciledeus is pleased you have cake! *happy squeaking*")
                end
            end
        end
    end,
    
    phantom_behavior = function(self)
        if self.attack_mode and self.target_player then
            local pos = self.object:get_pos()
            local target_pos = self.target_player:get_pos()
            
            if vector.distance(pos, target_pos) < 5 then
                -- Phantom attack: grab, stun, lick
                self.target_player:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 2}
                })
                
                -- Stun effect
                self.target_player:add_velocity({x = 0, y = 5, z = 0})
                
                -- Make squeaking and ghostly sounds
                minetest.sound_play("default_grass_footstep", {
                    pos = pos,
                    gain = 2.0,
                    pitch = 2.0,
                })
                
                minetest.chat_send_player(self.target_player:get_player_name(), 
                    "*Arciledeus grabs and licks you frantically* GET CAKE!")
            end
        end
    end,
    
    create_ghost_brains = function(self)
        local pos = self.object:get_pos()
        
        -- Create floating brain illusions
        for i = 1, math.random(3, 6) do
            local brain_pos = {
                x = pos.x + math.random(-10, 10),
                y = pos.y + math.random(2, 5),
                z = pos.z + math.random(-10, 10)
            }
            
            minetest.add_entity(brain_pos, "nullifier_adventure:ghost_brain")
        end
    end,
    
    movement_ai = function(self, dtime)
        local pos = self.object:get_pos()
        local vel = self.object:get_velocity()
        
        if self.attack_mode and self.target_player then
            -- Ultra-fast pursuit mode
            local target_pos = self.target_player:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            self.object:set_velocity({
                x = dir.x * 50,
                y = dir.y * 20,
                z = dir.z * 50
            })
            
            -- Face target
            local yaw = math.atan2(dir.z, dir.x)
            self.object:set_yaw(yaw)
            
            -- Leave speed trail
            minetest.add_particle({
                pos = pos,
                velocity = {x = 0, y = 0, z = 0},
                acceleration = {x = 0, y = 0, z = 0},
                expirationtime = 0.5,
                size = 3,
                texture = "default_mese_crystal.png^[colorize:#00FFFF:150",
                glow = 10,
            })
        else
            -- Normal wandering at super speed
            if math.random(1, 20) == 1 then
                self.object:set_velocity({
                    x = math.random(-30, 30),
                    y = math.random(-10, 10),
                    z = math.random(-30, 30)
                })
            end
            
            -- Random teleportation
            if math.random(1, 100) == 1 then
                local new_pos = {
                    x = pos.x + math.random(-50, 50),
                    y = pos.y + math.random(-10, 20),
                    z = pos.z + math.random(-50, 50)
                }
                
                -- Teleport effect
                for i = 1, 20 do
                    minetest.add_particle({
                        pos = pos,
                        velocity = {x = math.random(-5, 5), y = math.random(-5, 5), z = math.random(-5, 5)},
                        acceleration = {x = 0, y = 0, z = 0},
                        expirationtime = 1,
                        size = 2,
                        texture = "default_mese_crystal.png",
                        glow = 14,
                    })
                end
                
                self.object:set_pos(new_pos)
            end
        end
    end,
    
    on_rightclick = function(self, clicker)
        if clicker:is_player() then
            local inv = clicker:get_inventory()
            local has_cake = false
            
            for i = 1, inv:get_size("main") do
                local stack = inv:get_stack("main", i)
                if stack:get_name():find("cake") then
                    has_cake = true
                    break
                end
            end
            
            if has_cake then
                minetest.chat_send_player(clicker:get_player_name(), 
                    "Arciledeus: *happy squeaking* You have cake! I protect you!")
                
                -- Give speed boost
                clicker:set_physics_override({
                    speed = 2.0,
                })
                
                minetest.after(30, function()
                    if clicker then
                        clicker:set_physics_override({
                            speed = 1.0,
                        })
                    end
                end)
            else
                minetest.chat_send_player(clicker:get_player_name(), 
                    "Arciledeus: *angry squeaking* NO CAKE?! UNACCEPTABLE!")
                self.attack_mode = true
                self.target_player = clicker
            end
        end
    end,
})

-- Ghost Dog Brain Illusion
minetest.register_entity("nullifier_adventure:ghost_brain", {
    physical = false,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"default_mese_crystal.png^[colorize:#FF69B4:150"},
    glow = 10,
    
    -- Properties
    float_timer = 0,
    lifetime = 0,
    target_player = nil,
    
    on_activate = function(self, staticdata)
        self.object:set_acceleration({x = 0, y = 0.5, z = 0})
        self.lifetime = math.random(10, 20)
    end,
    
    on_step = function(self, dtime)
        self.float_timer = self.float_timer + dtime
        self.lifetime = self.lifetime - dtime
        
        if self.lifetime <= 0 then
            self.object:remove()
            return
        end
        
        -- Floating motion
        local pos = self.object:get_pos()
        local vel = self.object:get_velocity()
        
        -- Sine wave floating
        vel.y = math.sin(self.float_timer * 2) * 0.5
        self.object:set_velocity(vel)
        
        -- Drift toward nearest player
        local players = minetest.get_connected_players()
        local closest_player = nil
        local closest_dist = 20
        
        for _, player in ipairs(players) do
            local player_pos = player:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if dist < closest_dist then
                closest_dist = dist
                closest_player = player
            end
        end
        
        if closest_player then
            local target_pos = closest_player:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            self.object:add_velocity({
                x = dir.x * 0.5,
                y = 0,
                z = dir.z * 0.5
            })
            
            -- Infect player if touched
            if closest_dist < 1 then
                minetest.chat_send_player(closest_player:get_player_name(), 
                    "The ghost brain touches your mind... You feel strange...")
                
                -- Apply temporary confusion effect
                closest_player:set_physics_override({
                    speed = 0.5,
                    jump = 0.5,
                })
                
                minetest.after(5, function()
                    if closest_player then
                        closest_player:set_physics_override({
                            speed = 1.0,
                            jump = 1.0,
                        })
                    end
                end)
                
                self.object:remove()
            end
        end
        
        -- Particle trail
        minetest.add_particle({
            pos = pos,
            velocity = {x = 0, y = 0, z = 0},
            acceleration = {x = 0, y = -0.5, z = 0},
            expirationtime = 1,
            size = 1,
            texture = "default_mese_crystal_fragment.png^[colorize:#FF69B4:100",
            glow = 8,
        })
    end,
})

-- Spawn Arciledeus function
function nullifier_adventure.spawn_arciledeus()
    local spawn_pos = {x = 0, y = 20, z = 0}
    local pos = {
        x = spawn_pos.x + math.random(-50, 50),
        y = spawn_pos.y + 20,
        z = spawn_pos.z + math.random(-50, 50)
    }
    
    minetest.add_entity(pos, "nullifier_adventure:arciledeus")
    minetest.chat_send_all("Arciledeus has arrived! Keep cake with you at all times!")
end