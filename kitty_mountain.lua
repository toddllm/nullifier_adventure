-- Kitty Mountain - Racing Track and Structure
local S = minetest.get_translator("nullifier_adventure")

-- Kitty Mountain blocks
minetest.register_node("nullifier_adventure:kitty_stone", {
    description = "Kitty Stone",
    tiles = {"default_stone.png^[colorize:#FFB6C1:100"},
    groups = {cracky = 3},
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:race_track", {
    description = "Race Track Block",
    tiles = {"default_stone.png^[colorize:#FFFF00:150^wool_black.png"},
    groups = {cracky = 2},
    sounds = default.node_sound_stone_defaults(),
    walkable = true,
    
    on_walk_over = function(pos, node, player)
        -- Speed boost on track
        player:set_physics_override({
            speed = 3.0,
        })
        
        minetest.after(2, function()
            if player then
                player:set_physics_override({
                    speed = 1.0,
                })
            end
        end)
    end,
})

minetest.register_node("nullifier_adventure:race_booster", {
    description = "Race Booster",
    tiles = {"default_mese_block.png^[colorize:#00FF00:100"},
    groups = {cracky = 2},
    light_source = 10,
    sounds = default.node_sound_stone_defaults(),
    walkable = true,
    
    on_walk_over = function(pos, node, player)
        -- Mega boost
        local look_dir = player:get_look_dir()
        player:add_velocity({
            x = look_dir.x * 50,
            y = 10,
            z = look_dir.z * 50
        })
        
        minetest.sound_play("default_break_glass", {
            pos = pos,
            gain = 1.0,
            pitch = 2.0,
        })
    end,
})

minetest.register_node("nullifier_adventure:race_hazard", {
    description = "Race Hazard",
    tiles = {"default_lava.png^[colorize:#FF00FF:100"},
    groups = {cracky = 2},
    damage_per_second = 10,
    light_source = 8,
    sounds = default.node_sound_stone_defaults(),
})

-- Build Kitty Mountain
function nullifier_adventure.build_kitty_mountain()
    local base_pos = {x = 300, y = 50, z = 300}
    
    minetest.chat_send_all("===============================================")
    minetest.chat_send_all("KITTY MOUNTAIN IS BEING CONSTRUCTED!")
    minetest.chat_send_all("Location: (300, 50, 300)")
    minetest.chat_send_all("===============================================")
    
    -- Mountain base (body)
    for x = -50, 50 do
        for z = -50, 50 do
            for y = 0, 80 do
                -- Taper as it goes up
                local dist = math.sqrt(x*x + z*z)
                local max_dist = 50 - (y / 2)
                
                if dist < max_dist then
                    local pos = {
                        x = base_pos.x + x,
                        y = base_pos.y + y,
                        z = base_pos.z + z
                    }
                    minetest.set_node(pos, {name = "nullifier_adventure:kitty_stone"})
                end
            end
        end
    end
    
    -- Kitty head shape at top
    local head_center = {x = base_pos.x, y = base_pos.y + 80, z = base_pos.z}
    
    -- Head sphere
    for x = -20, 20 do
        for y = -20, 20 do
            for z = -20, 20 do
                if x*x + y*y + z*z < 400 then
                    local pos = {
                        x = head_center.x + x,
                        y = head_center.y + y,
                        z = head_center.z + z
                    }
                    minetest.set_node(pos, {name = "nullifier_adventure:kitty_stone"})
                end
            end
        end
    end
    
    -- Kitty ears
    for ear = -1, 1, 2 do
        for x = -10, 10 do
            for y = 0, 30 do
                for z = -5, 5 do
                    local ear_x = ear * 25
                    local pos = {
                        x = head_center.x + ear_x + x,
                        y = head_center.y + 15 + y,
                        z = head_center.z + z
                    }
                    
                    -- Triangular ear shape
                    if math.abs(x) < (10 - y/3) and math.abs(z) < 5 then
                        minetest.set_node(pos, {name = "nullifier_adventure:kitty_stone"})
                    end
                end
            end
        end
    end
    
    -- Eyes (obsidian)
    local eye_positions = {
        {x = -10, y = 10, z = -18},
        {x = 10, y = 10, z = -18}
    }
    
    for _, eye_pos in ipairs(eye_positions) do
        for x = -3, 3 do
            for y = -3, 3 do
                local pos = {
                    x = head_center.x + eye_pos.x + x,
                    y = head_center.y + eye_pos.y + y,
                    z = head_center.z + eye_pos.z
                }
                if x*x + y*y < 10 then
                    minetest.set_node(pos, {name = "default:obsidian"})
                end
            end
        end
    end
    
    -- Nose (pink wool)
    local nose_pos = {x = head_center.x, y = head_center.y + 5, z = head_center.z - 20}
    for x = -2, 2 do
        for y = -2, 2 do
            minetest.set_node({
                x = nose_pos.x + x,
                y = nose_pos.y + y,
                z = nose_pos.z
            }, {name = "wool:pink"})
        end
    end
    
    -- Create racing track spiraling around the mountain
    nullifier_adventure.create_race_track(base_pos)
end

-- Create the racing track
function nullifier_adventure.create_race_track(base_pos)
    minetest.chat_send_all("Building the KITTY MOUNTAIN RACE TRACK!")
    
    -- Spiral track around the mountain
    local track_radius = 55
    local track_width = 5
    local total_height = 100
    local loops = 5
    
    for i = 0, loops * 360, 5 do
        local angle = i * math.pi / 180
        local height = (i / (loops * 360)) * total_height
        
        -- Track platform
        for w = -track_width, track_width do
            for t = -1, 1 do
                local x = math.cos(angle) * (track_radius + w)
                local z = math.sin(angle) * (track_radius + w)
                
                local track_pos = {
                    x = base_pos.x + x,
                    y = base_pos.y + height + t,
                    z = base_pos.z + z
                }
                
                if t == 0 then
                    -- Main track
                    if w == 0 then
                        -- Center line with boosters
                        if i % 90 == 0 then
                            minetest.set_node(track_pos, {name = "nullifier_adventure:race_booster"})
                        else
                            minetest.set_node(track_pos, {name = "nullifier_adventure:race_track"})
                        end
                    else
                        minetest.set_node(track_pos, {name = "nullifier_adventure:race_track"})
                    end
                elseif t == 1 then
                    -- Safety barriers on outer edge
                    if w == track_width then
                        minetest.set_node(track_pos, {name = "default:fence_wood"})
                    end
                end
            end
        end
        
        -- Add hazards randomly
        if math.random(1, 20) == 1 then
            local hazard_pos = {
                x = base_pos.x + math.cos(angle) * track_radius + math.random(-3, 3),
                y = base_pos.y + height,
                z = base_pos.z + math.sin(angle) * track_radius + math.random(-3, 3)
            }
            minetest.set_node(hazard_pos, {name = "nullifier_adventure:race_hazard"})
        end
    end
    
    -- Finish line at the top
    local finish_y = base_pos.y + total_height
    for x = -10, 10 do
        for z = -10, 10 do
            minetest.set_node({
                x = base_pos.x + x,
                y = finish_y,
                z = base_pos.z + z - 30
            }, {name = "wool:white"})
            
            -- Checkered pattern
            if (x + z) % 2 == 0 then
                minetest.set_node({
                    x = base_pos.x + x,
                    y = finish_y,
                    z = base_pos.z + z - 30
                }, {name = "wool:black"})
            end
        end
    end
    
    -- Victory platform
    for x = -5, 5 do
        for z = -5, 5 do
            minetest.set_node({
                x = base_pos.x + x,
                y = finish_y + 1,
                z = base_pos.z + z - 35
            }, {name = "default:goldblock"})
        end
    end
    
    -- Add race checkpoint system
    nullifier_adventure.add_race_checkpoints(base_pos)
end

-- Add checkpoints
function nullifier_adventure.add_race_checkpoints(base_pos)
    -- Checkpoint positions along the track
    local checkpoints = {}
    
    for i = 1, 5 do
        local angle = (i * 72) * math.pi / 180
        local height = (i / 5) * 100
        
        local checkpoint_pos = {
            x = base_pos.x + math.cos(angle) * 55,
            y = base_pos.y + height + 5,
            z = base_pos.z + math.sin(angle) * 55
        }
        
        -- Checkpoint arch
        for y = 0, 10 do
            for x = -5, 5 do
                if y == 0 or y == 10 or x == -5 or x == 5 then
                    minetest.set_node({
                        x = checkpoint_pos.x + x,
                        y = checkpoint_pos.y + y,
                        z = checkpoint_pos.z
                    }, {name = "default:meselamp"})
                end
            end
        end
        
        table.insert(checkpoints, checkpoint_pos)
    end
end

-- Racing vehicle
minetest.register_entity("nullifier_adventure:race_kart", {
    hp_max = 100,
    physical = true,
    collisionbox = {-0.5, 0, -0.5, 0.5, 1, 0.5},
    visual = "mesh",
    mesh = "boats_boat.obj",
    textures = {"default_wood.png^[colorize:#FF0000:100"},
    driver = nil,
    
    on_rightclick = function(self, clicker)
        if not clicker:is_player() then
            return
        end
        
        if self.driver then
            -- Dismount
            self.driver = nil
            clicker:set_detach()
            clicker:set_physics_override({
                speed = 1.0,
                jump = 1.0,
            })
        else
            -- Mount
            self.driver = clicker
            clicker:set_attach(self.object, "", {x = 0, y = 5, z = 0}, {x = 0, y = 0, z = 0})
            clicker:set_physics_override({
                speed = 2.0,
                jump = 1.5,
            })
            
            minetest.chat_send_player(clicker:get_player_name(), 
                "Hold forward to race! Jump to boost!")
        end
    end,
    
    on_step = function(self, dtime)
        if self.driver then
            local ctrl = self.driver:get_player_control()
            local yaw = self.object:get_yaw()
            local vel = self.object:get_velocity()
            
            -- Steering
            if ctrl.left then
                yaw = yaw + 0.1
                self.object:set_yaw(yaw)
            elseif ctrl.right then
                yaw = yaw - 0.1
                self.object:set_yaw(yaw)
            end
            
            -- Acceleration
            if ctrl.up then
                local dir = {
                    x = -math.sin(yaw),
                    z = math.cos(yaw)
                }
                
                vel.x = dir.x * 20
                vel.z = dir.z * 20
            else
                -- Friction
                vel.x = vel.x * 0.9
                vel.z = vel.z * 0.9
            end
            
            -- Jump boost
            if ctrl.jump then
                vel.y = 10
            end
            
            self.object:set_velocity(vel)
        end
    end,
})

-- Auto-build Kitty Mountain
minetest.after(10, function()
    nullifier_adventure.build_kitty_mountain()
    
    -- Spawn race karts at the start
    local start_pos = {x = 300, y = 52, z = 355}
    for i = -2, 2 do
        minetest.add_entity({
            x = start_pos.x + i * 3,
            y = start_pos.y,
            z = start_pos.z
        }, "nullifier_adventure:race_kart")
    end
    
    minetest.chat_send_all("Race karts are available at the base of Kitty Mountain!")
end)