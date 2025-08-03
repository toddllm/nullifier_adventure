-- Enhanced Villager AI System
-- Makes villagers more active and intelligent

local S = minetest.get_translator("nullifier_adventure")

-- Villager states
local VILLAGER_STATES = {
    IDLE = "idle",
    WANDERING = "wandering",
    WORKING = "working",
    SOCIALIZING = "socializing",
    BUILDING = "building",
    GATHERING = "gathering",
    FLEEING = "fleeing",
    SLEEPING = "sleeping",
    TRADING = "trading",
    FARMING = "farming"
}

-- Villager professions
local PROFESSIONS = {
    "Baker",
    "Farmer",
    "Builder",
    "Miner",
    "Guard",
    "Merchant",
    "Scholar",
    "Blacksmith"
}

-- Enhanced Villager Entity
minetest.register_entity("nullifier_adventure:villager_enhanced", {
    hp_max = 30,
    physical = true,
    collisionbox = {-0.35, 0, -0.35, 0.35, 1.8, 0.35},
    visual = "mesh",
    visual_size = {x = 1, y = 1},
    mesh = "character.b3d",
    textures = {"character.png"},
    makes_footstep_sound = true,
    
    -- Enhanced properties
    profession = nil,
    state = VILLAGER_STATES.IDLE,
    state_timer = 0,
    activity_timer = 0,
    social_timer = 0,
    work_timer = 0,
    home_pos = nil,
    workplace_pos = nil,
    inventory = {},
    relationships = {},
    daily_schedule = {},
    current_task = nil,
    memory = {},
    
    on_activate = function(self, staticdata)
        -- Set random profession
        self.profession = PROFESSIONS[math.random(1, #PROFESSIONS)]
        
        -- Set appearance based on profession
        local texture = "character.png"
        if self.profession == "Baker" then
            texture = "character.png^[colorize:#F5DEB3:50"
        elseif self.profession == "Farmer" then
            texture = "character.png^[colorize:#8B4513:50"
        elseif self.profession == "Guard" then
            texture = "character.png^[colorize:#696969:50"
        elseif self.profession == "Merchant" then
            texture = "character.png^[colorize:#FFD700:30"
        end
        
        self.object:set_properties({textures = {texture}})
        self.object:set_armor_groups({fleshy = 90})
        self.object:set_nametag_attributes({
            text = self.profession .. " Villager",
            color = "#00FF00"
        })
        
        -- Initialize AI state
        self.state = VILLAGER_STATES.IDLE
        self.state_timer = 0
        self.home_pos = self.object:get_pos()
        self.inventory = {}
        self.relationships = {}
        self.memory = {
            last_eat = 0,
            last_sleep = 0,
            last_work = 0,
            last_social = 0,
            known_locations = {}
        }
        
        -- Set daily schedule based on profession
        self:setup_daily_schedule()
    end,
    
    setup_daily_schedule = function(self)
        local time = minetest.get_timeofday()
        
        -- Basic schedule (can be customized per profession)
        self.daily_schedule = {
            {time = 0.2, activity = VILLAGER_STATES.WANDERING},    -- Early morning
            {time = 0.3, activity = VILLAGER_STATES.WORKING},      -- Morning work
            {time = 0.5, activity = VILLAGER_STATES.SOCIALIZING},  -- Noon break
            {time = 0.6, activity = VILLAGER_STATES.WORKING},      -- Afternoon work
            {time = 0.8, activity = VILLAGER_STATES.GATHERING},    -- Evening gathering
            {time = 0.9, activity = VILLAGER_STATES.SLEEPING},     -- Night sleep
        }
    end,
    
    get_current_activity = function(self)
        local time = minetest.get_timeofday()
        local current_activity = VILLAGER_STATES.IDLE
        
        for _, schedule in ipairs(self.daily_schedule) do
            if time >= schedule.time then
                current_activity = schedule.activity
            end
        end
        
        return current_activity
    end,
    
    on_step = function(self, dtime)
        self.state_timer = self.state_timer + dtime
        self.activity_timer = self.activity_timer + dtime
        
        -- Update state based on schedule and circumstances
        if self.activity_timer > 5 then
            self.activity_timer = 0
            
            -- Check for threats
            local pos = self.object:get_pos()
            local objs = minetest.get_objects_inside_radius(pos, 20)
            local threat_detected = false
            
            for _, obj in ipairs(objs) do
                local ent = obj:get_luaentity()
                if ent and (ent.name == "nullifier_adventure:nullifier" or 
                           (ent.damage and ent.damage > 5)) then
                    threat_detected = true
                    break
                end
            end
            
            if threat_detected then
                self.state = VILLAGER_STATES.FLEEING
            else
                -- Follow daily schedule
                local scheduled_activity = self:get_current_activity()
                if self.state ~= scheduled_activity and math.random(1, 3) == 1 then
                    self.state = scheduled_activity
                    self.state_timer = 0
                end
            end
        end
        
        -- Execute behavior based on current state
        self:execute_state_behavior(dtime)
        
        -- Social interactions
        if self.social_timer > 10 then
            self.social_timer = 0
            self:social_interaction()
        else
            self.social_timer = self.social_timer + dtime
        end
    end,
    
    execute_state_behavior = function(self, dtime)
        local pos = self.object:get_pos()
        local vel = self.object:get_velocity()
        
        if self.state == VILLAGER_STATES.IDLE then
            -- Stand around, look at interesting things
            self.object:set_velocity({x = 0, y = vel.y, z = 0})
            
            if math.random(1, 100) == 1 then
                -- Random emote
                local emotes = {
                    "yawns",
                    "stretches",
                    "looks around",
                    "hums a tune",
                    "checks pockets"
                }
                minetest.chat_send_all("* " .. self.profession .. " Villager " .. emotes[math.random(1, #emotes)])
            end
            
        elseif self.state == VILLAGER_STATES.WANDERING then
            -- Explore the area
            if self.state_timer > 3 then
                self.state_timer = 0
                local new_vel = {
                    x = math.random(-2, 2),
                    y = vel.y,
                    z = math.random(-2, 2)
                }
                self.object:set_velocity(new_vel)
                
                -- Remember interesting locations
                local nodes = minetest.find_nodes_in_area(
                    vector.subtract(pos, 10),
                    vector.add(pos, 10),
                    {"default:chest", "default:furnace", "beds:bed", "farming:wheat_8"}
                )
                
                for _, node_pos in ipairs(nodes) do
                    local node = minetest.get_node(node_pos)
                    self.memory.known_locations[minetest.pos_to_string(node_pos)] = node.name
                end
            end
            
        elseif self.state == VILLAGER_STATES.WORKING then
            -- Profession-specific work
            self:do_work(dtime)
            
        elseif self.state == VILLAGER_STATES.SOCIALIZING then
            -- Find other villagers to chat with
            local nearby_villagers = {}
            local objs = minetest.get_objects_inside_radius(pos, 10)
            
            for _, obj in ipairs(objs) do
                local ent = obj:get_luaentity()
                if ent and (ent.name == "nullifier_adventure:villager" or 
                           ent.name == "nullifier_adventure:villager_enhanced") then
                    table.insert(nearby_villagers, obj)
                end
            end
            
            if #nearby_villagers > 0 then
                -- Move towards a villager
                local target = nearby_villagers[math.random(1, #nearby_villagers)]
                local target_pos = target:get_pos()
                local dir = vector.direction(pos, target_pos)
                
                if vector.distance(pos, target_pos) > 3 then
                    self.object:set_velocity({x = dir.x * 1.5, y = vel.y, z = dir.z * 1.5})
                else
                    self.object:set_velocity({x = 0, y = vel.y, z = 0})
                    
                    -- Chat
                    if math.random(1, 50) == 1 then
                        local conversations = {
                            "Nice weather today!",
                            "How's the family?",
                            "Did you hear about the Nullifier?",
                            "The crops are looking good this year.",
                            "Trade has been slow lately.",
                            "I heard Devkorth was seen nearby!",
                            "We should build more houses.",
                            "The mine has good ore deposits."
                        }
                        minetest.chat_send_all(self.profession .. " Villager: " .. 
                            conversations[math.random(1, #conversations)])
                    end
                end
            end
            
        elseif self.state == VILLAGER_STATES.BUILDING then
            -- Simple building behavior
            if self.profession == "Builder" then
                local build_pos = {
                    x = pos.x + math.random(-5, 5),
                    y = pos.y + math.random(0, 3),
                    z = pos.z + math.random(-5, 5)
                }
                
                if math.random(1, 20) == 1 then
                    local materials = {"default:wood", "default:cobble", "default:brick"}
                    minetest.set_node(build_pos, {name = materials[math.random(1, #materials)]})
                    
                    -- Animation
                    minetest.add_particlespawner({
                        amount = 10,
                        time = 0.5,
                        minpos = build_pos,
                        maxpos = build_pos,
                        texture = "default_wood.png",
                    })
                end
            end
            
        elseif self.state == VILLAGER_STATES.GATHERING then
            -- Collect resources
            local gather_radius = 5
            local items = minetest.get_objects_inside_radius(pos, gather_radius)
            
            for _, obj in ipairs(items) do
                local ent = obj:get_luaentity()
                if ent and ent.name == "__builtin:item" then
                    -- Pick up item
                    local stack = ItemStack(ent.itemstring)
                    table.insert(self.inventory, stack:to_string())
                    obj:remove()
                    
                    minetest.chat_send_all("* " .. self.profession .. 
                        " Villager picks up " .. stack:get_name())
                end
            end
            
        elseif self.state == VILLAGER_STATES.FLEEING then
            -- Run away from danger
            local flee_speed = 4
            local safest_dir = {x = 0, y = 0, z = 0}
            
            -- Find safest direction
            local threats = minetest.get_objects_inside_radius(pos, 30)
            for _, obj in ipairs(threats) do
                local ent = obj:get_luaentity()
                if ent and (ent.damage and ent.damage > 0) then
                    local threat_pos = obj:get_pos()
                    local away_dir = vector.direction(threat_pos, pos)
                    safest_dir = vector.add(safest_dir, away_dir)
                end
            end
            
            safest_dir = vector.normalize(safest_dir)
            self.object:set_velocity({
                x = safest_dir.x * flee_speed,
                y = vel.y,
                z = safest_dir.z * flee_speed
            })
            
            -- Scream occasionally
            if math.random(1, 30) == 1 then
                minetest.chat_send_all(self.profession .. " Villager: Help! Save me!")
            end
            
        elseif self.state == VILLAGER_STATES.SLEEPING then
            -- Find a bed or safe spot
            self.object:set_velocity({x = 0, y = vel.y, z = 0})
            
            -- Look for bed
            local beds = minetest.find_nodes_in_area(
                vector.subtract(pos, 20),
                vector.add(pos, 20),
                {"beds:bed", "beds:fancy_bed"}
            )
            
            if #beds > 0 then
                local bed_pos = beds[1]
                local dir = vector.direction(pos, bed_pos)
                
                if vector.distance(pos, bed_pos) > 2 then
                    self.object:set_velocity({x = dir.x, y = vel.y, z = dir.z})
                else
                    -- Sleep animation
                    self.object:set_properties({
                        collisionbox = {-0.35, 0, -0.35, 0.35, 0.3, 0.35}
                    })
                end
            end
            
        elseif self.state == VILLAGER_STATES.TRADING then
            -- Trade with players
            self.object:set_velocity({x = 0, y = vel.y, z = 0})
        end
    end,
    
    do_work = function(self, dtime)
        self.work_timer = self.work_timer + dtime
        
        if self.profession == "Baker" then
            -- Baking behavior
            if self.workplace_pos then
                local dir = vector.direction(self.object:get_pos(), self.workplace_pos)
                self.object:set_velocity({x = dir.x * 2, y = 0, z = dir.z * 2})
                
                if self.work_timer > 20 then
                    self.work_timer = 0
                    -- Produce bread
                    minetest.add_item(self.workplace_pos, "farming:bread")
                    minetest.chat_send_all("* Baker Villager finishes baking bread")
                end
            else
                -- Find workplace (furnace)
                local furnaces = minetest.find_nodes_in_area(
                    vector.subtract(self.object:get_pos(), 20),
                    vector.add(self.object:get_pos(), 20),
                    {"default:furnace", "default:furnace_active"}
                )
                if #furnaces > 0 then
                    self.workplace_pos = furnaces[1]
                end
            end
            
        elseif self.profession == "Farmer" then
            -- Farming behavior
            local farmland = minetest.find_nodes_in_area(
                vector.subtract(self.object:get_pos(), 10),
                vector.add(self.object:get_pos(), 10),
                {"farming:soil", "farming:soil_wet"}
            )
            
            if #farmland > 0 and self.work_timer > 10 then
                self.work_timer = 0
                local farm_pos = farmland[math.random(1, #farmland)]
                local above_pos = {x = farm_pos.x, y = farm_pos.y + 1, z = farm_pos.z}
                
                -- Plant seeds
                if minetest.get_node(above_pos).name == "air" then
                    minetest.set_node(above_pos, {name = "farming:wheat_1"})
                    minetest.chat_send_all("* Farmer Villager plants seeds")
                end
            end
            
        elseif self.profession == "Miner" then
            -- Mining behavior
            if self.work_timer > 15 then
                self.work_timer = 0
                local pos = self.object:get_pos()
                local mine_pos = {
                    x = pos.x + math.random(-3, 3),
                    y = pos.y - 1,
                    z = pos.z + math.random(-3, 3)
                }
                
                local node = minetest.get_node(mine_pos)
                if node.name == "default:stone" or node.name == "default:cobble" then
                    minetest.dig_node(mine_pos)
                    minetest.chat_send_all("* Miner Villager digs " .. node.name)
                end
            end
            
        elseif self.profession == "Guard" then
            -- Patrol behavior
            local patrol_radius = 15
            local angle = minetest.get_gametime() * 0.1
            local patrol_pos = {
                x = self.home_pos.x + math.sin(angle) * patrol_radius,
                y = self.home_pos.y,
                z = self.home_pos.z + math.cos(angle) * patrol_radius
            }
            
            local dir = vector.direction(self.object:get_pos(), patrol_pos)
            self.object:set_velocity({x = dir.x * 1.5, y = 0, z = dir.z * 1.5})
            
            -- Alert on threats
            local objs = minetest.get_objects_inside_radius(self.object:get_pos(), 20)
            for _, obj in ipairs(objs) do
                local ent = obj:get_luaentity()
                if ent and ent.damage and ent.damage > 5 then
                    minetest.chat_send_all("Guard Villager: Threat detected! Everyone take cover!")
                    break
                end
            end
        end
    end,
    
    social_interaction = function(self)
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 5)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local player_name = obj:get_player_name()
                
                -- Update relationship
                if not self.relationships[player_name] then
                    self.relationships[player_name] = 50 -- Neutral
                end
                
                -- Greet player based on relationship
                if self.relationships[player_name] > 75 then
                    minetest.chat_send_player(player_name, self.profession .. 
                        " Villager: Hello, my friend! Good to see you!")
                elseif self.relationships[player_name] < 25 then
                    minetest.chat_send_player(player_name, self.profession .. 
                        " Villager: *looks away nervously*")
                else
                    minetest.chat_send_player(player_name, self.profession .. 
                        " Villager: Greetings, traveler.")
                end
            end
        end
    end,
    
    on_rightclick = function(self, clicker)
        if not clicker or not clicker:is_player() then
            return
        end
        
        local player_name = clicker:get_player_name()
        local pos = self.object:get_pos()
        
        -- Different interactions based on profession
        if self.profession == "Merchant" then
            minetest.chat_send_player(player_name, "Merchant Villager: Would you like to trade?")
            minetest.chat_send_player(player_name, "I have various goods for sale!")
            
            -- Simple trading (give random item)
            if #self.inventory > 0 then
                local item = self.inventory[math.random(1, #self.inventory)]
                local inv = clicker:get_inventory()
                inv:add_item("main", item)
                minetest.chat_send_player(player_name, "Merchant Villager: Here, take this!")
            end
            
        elseif self.profession == "Scholar" then
            local tips = {
                "Did you know? Devkorth is the most powerful entity in existence!",
                "The Nullifier seeks to destroy all reality. Be careful!",
                "Jetpacks allow you to fly without privileges!",
                "Lava now burns flammable materials properly.",
                "Dark matter is a mysterious liquid that flows infinitely."
            }
            minetest.chat_send_player(player_name, "Scholar Villager: " .. 
                tips[math.random(1, #tips)])
                
        elseif self.profession == "Guard" then
            minetest.chat_send_player(player_name, "Guard Villager: Move along, citizen. " ..
                "I'm keeping this area safe.")
                
        else
            -- Generic interaction
            minetest.chat_send_player(player_name, self.profession .. 
                " Villager: Hello! I'm a " .. self.profession .. ".")
        end
        
        -- Improve relationship
        self.relationships[player_name] = (self.relationships[player_name] or 50) + 5
    end,
    
    on_punch = function(self, puncher)
        if puncher and puncher:is_player() then
            local player_name = puncher:get_player_name()
            
            -- Decrease relationship
            self.relationships[player_name] = (self.relationships[player_name] or 50) - 20
            
            minetest.chat_send_player(player_name, self.profession .. 
                " Villager: Why would you do that?!")
            
            -- Alert nearby guards
            local objs = minetest.get_objects_inside_radius(self.object:get_pos(), 30)
            for _, obj in ipairs(objs) do
                local ent = obj:get_luaentity()
                if ent and ent.name == "nullifier_adventure:villager_enhanced" and 
                   ent.profession == "Guard" then
                    minetest.chat_send_all("Guard Villager: Stop! Criminal!")
                end
            end
            
            -- Run away
            self.state = VILLAGER_STATES.FLEEING
            self.state_timer = 0
        end
    end,
})

-- Update existing villager spawning to use enhanced version
minetest.register_craftitem("nullifier_adventure:villager_spawn_egg_enhanced", {
    description = "Enhanced Villager Spawn Egg",
    inventory_image = "default_stone.png^[colorize:#00FF00:50",
    on_use = function(itemstack, user, pointed_thing)
        if pointed_thing.type == "node" then
            local pos = pointed_thing.above
            pos.y = pos.y + 0.5
            minetest.add_entity(pos, "nullifier_adventure:villager_enhanced")
            itemstack:take_item()
            return itemstack
        end
    end,
})

-- Auto-spawn villagers in villages
minetest.register_abm({
    label = "Spawn village inhabitants",
    nodenames = {"beds:bed", "beds:fancy_bed"},
    interval = 300, -- 5 minutes
    chance = 3,
    action = function(pos, node)
        -- Check if villagers already nearby
        local objs = minetest.get_objects_inside_radius(pos, 30)
        local villager_count = 0
        
        for _, obj in ipairs(objs) do
            local ent = obj:get_luaentity()
            if ent and (ent.name == "nullifier_adventure:villager" or 
                       ent.name == "nullifier_adventure:villager_enhanced") then
                villager_count = villager_count + 1
            end
        end
        
        -- Spawn new villager if not too many
        if villager_count < 5 then
            local spawn_pos = {x = pos.x, y = pos.y + 1, z = pos.z}
            minetest.add_entity(spawn_pos, "nullifier_adventure:villager_enhanced")
        end
    end,
})

minetest.log("action", "[Nullifier Adventure] Enhanced villager AI loaded")