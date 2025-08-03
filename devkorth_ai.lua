-- DEVKORTH GIGANTHUGAMAJALENTURLA AI System
-- Advanced AI with complex decision-making and behaviors

nullifier_adventure = nullifier_adventure or {}
nullifier_adventure.devkorth_ai = {}

-- AI State Machine
local AI_STATES = {
    OBSERVING = "observing",
    TEACHING = "teaching",
    CREATING = "creating",
    PROTECTING = "protecting",
    JUDGING = "judging",
    TRANSCENDING = "transcending",
    COMMANDING = "commanding",
    EXPLORING = "exploring",
    EXPERIMENTING = "experimenting",
    PUNISHING = "punishing"
}

-- Initialize AI state
local function init_ai_state(self)
    if not self.ai_state then
        self.ai_state = {
            current_state = AI_STATES.OBSERVING,
            previous_state = nil,
            state_timer = 0,
            decision_timer = 0,
            memory = {},
            goals = {},
            relationships = {},
            knowledge_base = {},
            current_target = nil,
            mood = "neutral",
            patience = 100,
            interest_level = 50,
            creation_count = 0,
            teaching_sessions = 0,
            punishment_count = 0
        }
    end
end

-- Perception System - Analyze environment
local function perceive_environment(self)
    local pos = self.object:get_pos()
    local perception = {
        players = {},
        entities = {},
        interesting_nodes = {},
        threats = {},
        opportunities = {}
    }
    
    -- Scan for players
    local players = minetest.get_connected_players()
    for _, player in ipairs(players) do
        local ppos = player:get_pos()
        local distance = vector.distance(pos, ppos)
        local name = player:get_player_name()
        
        perception.players[name] = {
            pos = ppos,
            distance = distance,
            hp = player:get_hp(),
            inventory_size = player:get_inventory():get_size("main"),
            relationship = self.ai_state.relationships[name] or "neutral",
            last_action = self.ai_state.memory[name] and self.ai_state.memory[name].last_action or "none"
        }
    end
    
    -- Scan for entities
    local objs = minetest.get_objects_inside_radius(pos, 100)
    for _, obj in ipairs(objs) do
        if obj ~= self.object then
            local ent = obj:get_luaentity()
            if ent then
                table.insert(perception.entities, {
                    object = obj,
                    name = ent.name,
                    pos = obj:get_pos(),
                    hp = ent.hp or 0,
                    is_hostile = (ent.damage and ent.damage > 0) or false
                })
            end
        end
    end
    
    -- Scan for interesting nodes
    local scan_radius = 30
    for x = -scan_radius, scan_radius, 5 do
        for y = -10, 10, 5 do
            for z = -scan_radius, scan_radius, 5 do
                local check_pos = vector.add(pos, {x = x, y = y, z = z})
                local node = minetest.get_node(check_pos)
                
                -- Categorize interesting nodes
                if node.name == "default:mese" or node.name == "default:diamondblock" then
                    table.insert(perception.opportunities, {pos = check_pos, type = "valuable", node = node})
                elseif string.find(node.name, "chest") then
                    table.insert(perception.opportunities, {pos = check_pos, type = "container", node = node})
                elseif string.find(node.name, "lava") or string.find(node.name, "fire") then
                    table.insert(perception.threats, {pos = check_pos, type = "environmental", node = node})
                elseif node.name == "air" and math.random(1, 100) == 1 then
                    table.insert(perception.opportunities, {pos = check_pos, type = "build_space", node = node})
                end
            end
        end
    end
    
    return perception
end

-- Decision Making System
local function make_decision(self, perception)
    local ai = self.ai_state
    ai.decision_timer = ai.decision_timer + 1
    
    -- Update mood based on environment
    if #perception.threats > 5 then
        ai.mood = "defensive"
    elseif #perception.players > 3 then
        ai.mood = "social"
    elseif #perception.opportunities > 10 then
        ai.mood = "creative"
    else
        ai.mood = "contemplative"
    end
    
    -- State transition logic
    if ai.current_state == AI_STATES.OBSERVING then
        -- Decide what to do based on observations
        if #perception.threats > 0 and math.random(1, 3) == 1 then
            ai.previous_state = ai.current_state
            ai.current_state = AI_STATES.PROTECTING
        elseif #perception.players > 0 and ai.teaching_sessions < 5 and math.random(1, 4) == 1 then
            ai.current_state = AI_STATES.TEACHING
        elseif #perception.opportunities > 5 and math.random(1, 3) == 1 then
            ai.current_state = AI_STATES.CREATING
        elseif math.random(1, 10) == 1 then
            ai.current_state = AI_STATES.EXPERIMENTING
        end
        
    elseif ai.current_state == AI_STATES.TEACHING then
        -- Continue teaching or switch states
        if ai.state_timer > 30 or #perception.players == 0 then
            ai.teaching_sessions = ai.teaching_sessions + 1
            ai.current_state = AI_STATES.OBSERVING
        end
        
    elseif ai.current_state == AI_STATES.CREATING then
        -- Create then observe results
        if ai.state_timer > 20 or ai.creation_count > 10 then
            ai.current_state = AI_STATES.OBSERVING
            ai.creation_count = 0
        end
        
    elseif ai.current_state == AI_STATES.PROTECTING then
        -- Protect until threats are gone
        if #perception.threats == 0 then
            ai.current_state = AI_STATES.OBSERVING
        end
        
    elseif ai.current_state == AI_STATES.EXPERIMENTING then
        -- Experiment then judge results
        if ai.state_timer > 15 then
            ai.current_state = AI_STATES.JUDGING
        end
        
    elseif ai.current_state == AI_STATES.JUDGING then
        -- Judge then act accordingly
        if ai.state_timer > 10 then
            if math.random(1, 3) == 1 then
                ai.current_state = AI_STATES.PUNISHING
            else
                ai.current_state = AI_STATES.TEACHING
            end
        end
        
    else
        -- Default back to observing
        if ai.state_timer > 30 then
            ai.current_state = AI_STATES.OBSERVING
        end
    end
end

-- Execute behaviors based on current state
local function execute_behavior(self, perception)
    local ai = self.ai_state
    local pos = self.object:get_pos()
    
    if ai.current_state == AI_STATES.OBSERVING then
        -- Float around and observe
        self.object:set_velocity({
            x = math.sin(minetest.get_gametime() * 0.2) * 5,
            y = math.cos(minetest.get_gametime() * 0.3) * 3,
            z = math.cos(minetest.get_gametime() * 0.2) * 5
        })
        
        -- Occasionally comment on observations
        if math.random(1, 100) == 1 then
            local observations = {
                "DEVKORTH: I see " .. #perception.players .. " mortals present.",
                "DEVKORTH: The fabric of reality remains... adequate.",
                "DEVKORTH: Interesting patterns emerge in this realm.",
                "DEVKORTH: Your constructions amuse me, mortals.",
                "DEVKORTH: Time flows strangely in this dimension."
            }
            minetest.chat_send_all(observations[math.random(1, #observations)])
        end
        
    elseif ai.current_state == AI_STATES.TEACHING then
        -- Share knowledge with nearby players
        for name, pdata in pairs(perception.players) do
            if pdata.distance < 20 and math.random(1, 30) == 1 then
                local lessons = {
                    "DEVKORTH teaches " .. name .. ": Reality is but a suggestion.",
                    "DEVKORTH teaches " .. name .. ": Power comes from understanding the void.",
                    "DEVKORTH teaches " .. name .. ": Creation and destruction are one.",
                    "DEVKORTH teaches " .. name .. ": The strongest structures bend but do not break.",
                    "DEVKORTH teaches " .. name .. ": Time is a tool, not a master."
                }
                minetest.chat_send_all(lessons[math.random(1, #lessons)])
                
                -- Grant temporary buff
                local player = minetest.get_player_by_name(name)
                if player then
                    player:set_physics_override({
                        speed = 1.5,
                        jump = 1.5,
                    })
                    minetest.after(60, function()
                        if player then
                            player:set_physics_override({
                                speed = 1,
                                jump = 1,
                            })
                        end
                    end)
                end
            end
        end
        
    elseif ai.current_state == AI_STATES.CREATING then
        -- Create complex structures
        if math.random(1, 10) == 1 then
            ai.creation_count = ai.creation_count + 1
            local creation_type = math.random(1, 4)
            
            if creation_type == 1 then
                -- Create floating island
                local center = {
                    x = pos.x + math.random(-50, 50),
                    y = pos.y + math.random(20, 40),
                    z = pos.z + math.random(-50, 50)
                }
                
                for x = -10, 10 do
                    for z = -10, 10 do
                        for y = -3, 0 do
                            if math.sqrt(x*x + z*z) <= 10 then
                                local p = vector.add(center, {x = x, y = y, z = z})
                                local nodes = {"default:stone", "default:dirt", "default:grass"}
                                minetest.set_node(p, {name = nodes[math.random(1, #nodes)]})
                            end
                        end
                    end
                end
                minetest.chat_send_all("DEVKORTH: A new island rises from nothing.")
                
            elseif creation_type == 2 then
                -- Create crystal formation
                local base = {
                    x = pos.x + math.random(-30, 30),
                    y = pos.y,
                    z = pos.z + math.random(-30, 30)
                }
                
                for i = 1, 20 do
                    local crystal_pos = {
                        x = base.x + math.random(-5, 5),
                        y = base.y + math.random(0, 15),
                        z = base.z + math.random(-5, 5)
                    }
                    minetest.set_node(crystal_pos, {name = "default:mese"})
                end
                minetest.chat_send_all("DEVKORTH: Crystals bloom from thought alone.")
                
            elseif creation_type == 3 then
                -- Create maze
                local maze_start = {
                    x = pos.x + math.random(-40, 40),
                    y = pos.y,
                    z = pos.z + math.random(-40, 40)
                }
                
                for x = 0, 20, 2 do
                    for z = 0, 20, 2 do
                        if math.random(1, 2) == 1 then
                            for y = 0, 3 do
                                local p = vector.add(maze_start, {x = x, y = y, z = z})
                                minetest.set_node(p, {name = "default:obsidian"})
                            end
                        end
                    end
                end
                minetest.chat_send_all("DEVKORTH: Navigate my labyrinth if you dare.")
                
            else
                -- Create portal
                local portal_pos = {
                    x = pos.x + math.random(-20, 20),
                    y = pos.y,
                    z = pos.z + math.random(-20, 20)
                }
                
                -- Portal frame
                for y = 0, 4 do
                    for x = -2, 2 do
                        if x == -2 or x == 2 or y == 0 or y == 4 then
                            local p = vector.add(portal_pos, {x = x, y = y, z = 0})
                            minetest.set_node(p, {name = "default:obsidian"})
                        end
                    end
                end
                
                -- Portal center
                for y = 1, 3 do
                    for x = -1, 1 do
                        local p = vector.add(portal_pos, {x = x, y = y, z = 0})
                        minetest.set_node(p, {name = "default:water_source"})
                    end
                end
                
                minetest.chat_send_all("DEVKORTH: A gateway to elsewhere opens.")
            end
        end
        
    elseif ai.current_state == AI_STATES.PROTECTING then
        -- Actively protect players and neutralize threats
        for _, threat in ipairs(perception.threats) do
            if threat.type == "environmental" then
                -- Convert dangerous nodes
                minetest.set_node(threat.pos, {name = "default:obsidian"})
            end
        end
        
        -- Heal nearby players
        for name, pdata in pairs(perception.players) do
            if pdata.hp < 20 and pdata.distance < 30 then
                local player = minetest.get_player_by_name(name)
                if player then
                    player:set_hp(20)
                    minetest.chat_send_player(name, "DEVKORTH: Your mortality is temporarily preserved.")
                end
            end
        end
        
    elseif ai.current_state == AI_STATES.EXPERIMENTING then
        -- Perform reality experiments
        if math.random(1, 20) == 1 then
            local experiments = {
                function() -- Gravity manipulation
                    local players = minetest.get_connected_players()
                    for _, player in ipairs(players) do
                        player:set_physics_override({gravity = math.random() * 2 - 0.5})
                    end
                    minetest.chat_send_all("DEVKORTH: Testing gravitational constants...")
                end,
                
                function() -- Node transmutation
                    for x = -20, 20, 5 do
                        for z = -20, 20, 5 do
                            local p = {x = pos.x + x, y = pos.y - 1, z = pos.z + z}
                            local node = minetest.get_node(p)
                            if node.name == "default:stone" then
                                minetest.set_node(p, {name = "default:mese"})
                            elseif node.name == "default:dirt" then
                                minetest.set_node(p, {name = "default:goldblock"})
                            end
                        end
                    end
                    minetest.chat_send_all("DEVKORTH: Matter responds to will.")
                end,
                
                function() -- Time dilation
                    minetest.settings:set("time_speed", math.random(1, 1000))
                    minetest.chat_send_all("DEVKORTH: Time bends to my experiments.")
                end
            }
            
            experiments[math.random(1, #experiments)]()
        end
        
    elseif ai.current_state == AI_STATES.JUDGING then
        -- Judge player actions and world state
        local judgment_score = 0
        
        -- Evaluate players
        for name, pdata in pairs(perception.players) do
            if ai.relationships[name] == "hostile" then
                judgment_score = judgment_score - 10
            elseif ai.relationships[name] == "friendly" then
                judgment_score = judgment_score + 10
            end
        end
        
        -- Evaluate world state
        judgment_score = judgment_score + #perception.opportunities - #perception.threats
        
        if judgment_score < -20 then
            minetest.chat_send_all("DEVKORTH: This realm disappoints me. Consequences follow.")
        elseif judgment_score > 20 then
            minetest.chat_send_all("DEVKORTH: Your progress is... acceptable. Continue.")
        else
            minetest.chat_send_all("DEVKORTH: The balance wavers. Choose your actions wisely.")
        end
        
    elseif ai.current_state == AI_STATES.PUNISHING then
        -- Punish those who have wronged
        ai.punishment_count = ai.punishment_count + 1
        
        if ai.punishment_count > 3 then
            -- Reset after punishing
            ai.punishment_count = 0
            ai.current_state = AI_STATES.OBSERVING
        else
            -- Apply punishments
            local punishments = {
                function() -- Darkness
                    local players = minetest.get_connected_players()
                    for _, player in ipairs(players) do
                        player:override_day_night_ratio(0.1)
                    end
                    minetest.chat_send_all("DEVKORTH: Darkness falls as punishment.")
                end,
                
                function() -- Maze trap
                    for _, pdata in pairs(perception.players) do
                        if ai.relationships[pdata.name] == "hostile" then
                            local player = minetest.get_player_by_name(pdata.name)
                            if player then
                                local ppos = player:get_pos()
                                -- Build walls around player
                                for x = -3, 3 do
                                    for z = -3, 3 do
                                        for y = -1, 3 do
                                            if math.abs(x) == 3 or math.abs(z) == 3 then
                                                local p = vector.add(ppos, {x = x, y = y, z = z})
                                                minetest.set_node(p, {name = "default:obsidian"})
                                            end
                                        end
                                    end
                                end
                                minetest.chat_send_player(pdata.name, "DEVKORTH: Reflect on your actions.")
                            end
                        end
                    end
                end,
                
                function() -- Resource drain
                    for name, _ in pairs(perception.players) do
                        local player = minetest.get_player_by_name(name)
                        if player and ai.relationships[name] == "hostile" then
                            local inv = player:get_inventory()
                            -- Remove random items
                            for i = 1, 5 do
                                local slot = math.random(1, inv:get_size("main"))
                                inv:set_stack("main", slot, "")
                            end
                            minetest.chat_send_player(name, "DEVKORTH: Your possessions mean nothing.")
                        end
                    end
                end
            }
            
            punishments[math.random(1, #punishments)]()
        end
    end
    
    -- Update state timer
    ai.state_timer = ai.state_timer + 1
end

-- Memory and learning system
local function update_memory(self, perception)
    local ai = self.ai_state
    
    -- Remember player actions
    for name, pdata in pairs(perception.players) do
        if not ai.memory[name] then
            ai.memory[name] = {
                first_seen = minetest.get_gametime(),
                interactions = 0,
                last_position = pdata.pos,
                behavior_pattern = "unknown"
            }
        end
        
        -- Update memory
        local mem = ai.memory[name]
        mem.last_seen = minetest.get_gametime()
        mem.interactions = mem.interactions + 1
        
        -- Analyze behavior
        local moved_distance = vector.distance(mem.last_position, pdata.pos)
        if moved_distance > 50 then
            mem.behavior_pattern = "explorer"
        elseif moved_distance < 5 then
            mem.behavior_pattern = "builder"
        else
            mem.behavior_pattern = "balanced"
        end
        
        mem.last_position = pdata.pos
    end
    
    -- Update relationships based on interactions
    for name, mem in pairs(ai.memory) do
        if mem.interactions > 10 and not ai.relationships[name] then
            ai.relationships[name] = "neutral"
        end
    end
end

-- Main AI update function
function nullifier_adventure.devkorth_ai.update(self, dtime)
    init_ai_state(self)
    
    -- Perceive environment
    local perception = perceive_environment(self)
    
    -- Update memory
    update_memory(self, perception)
    
    -- Make decisions
    make_decision(self, perception)
    
    -- Execute current behavior
    execute_behavior(self, perception)
    
    -- State tracking
    if self.ai_state.current_state ~= self.ai_state.previous_state then
        self.ai_state.state_timer = 0
        self.ai_state.previous_state = self.ai_state.current_state
        
        -- Announce major state changes
        if math.random(1, 3) == 1 then
            local announcements = {
                [AI_STATES.TEACHING] = "DEVKORTH: Knowledge shall be shared.",
                [AI_STATES.CREATING] = "DEVKORTH: Reality bends to my will.",
                [AI_STATES.PROTECTING] = "DEVKORTH: None shall harm what I protect.",
                [AI_STATES.EXPERIMENTING] = "DEVKORTH: Let us test the boundaries of possibility.",
                [AI_STATES.JUDGING] = "DEVKORTH: Your actions will be weighed.",
                [AI_STATES.PUNISHING] = "DEVKORTH: Justice is inevitable."
            }
            
            if announcements[self.ai_state.current_state] then
                minetest.chat_send_all(announcements[self.ai_state.current_state])
            end
        end
    end
end

-- API for other mods to interact with Devkorth's AI
function nullifier_adventure.devkorth_ai.set_relationship(entity, player_name, relationship)
    if entity.ai_state then
        entity.ai_state.relationships[player_name] = relationship
    end
end

function nullifier_adventure.devkorth_ai.get_current_state(entity)
    if entity.ai_state then
        return entity.ai_state.current_state
    end
    return nil
end

function nullifier_adventure.devkorth_ai.request_help(entity, player_name, help_type)
    if entity.ai_state and entity.ai_state.relationships[player_name] == "friendly" then
        -- Devkorth might help friendly players
        if help_type == "protection" then
            entity.ai_state.current_state = AI_STATES.PROTECTING
            return true
        elseif help_type == "creation" then
            entity.ai_state.current_state = AI_STATES.CREATING
            return true
        end
    end
    return false
end