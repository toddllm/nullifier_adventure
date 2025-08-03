-- Devkorth Additional Behaviors

-- Door interaction system
local function devkorth_interact_with_doors(self, dtime)
    if not self.door_timer then
        self.door_timer = 0
    end
    
    self.door_timer = self.door_timer + dtime
    
    if self.door_timer > 0.5 then
        self.door_timer = 0
        local pos = self.object:get_pos()
        
        -- Search for doors in radius
        local door_radius = 5
        for x = -door_radius, door_radius do
            for y = -2, 2 do
                for z = -door_radius, door_radius do
                    local check_pos = vector.add(pos, {x = x, y = y, z = z})
                    local node = minetest.get_node(check_pos)
                    
                    -- Check for various door types
                    if string.find(node.name, "door") or string.find(node.name, "gate") then
                        -- Open/close door
                        local meta = minetest.get_meta(check_pos)
                        local door_state = meta:get_int("state") or 0
                        
                        -- Toggle door state
                        if door_state == 0 then
                            -- Open door
                            minetest.swap_node(check_pos, {name = node.name .. "_open", param2 = node.param2})
                            meta:set_int("state", 1)
                            
                            -- Particle effect
                            minetest.add_particlespawner({
                                amount = 20,
                                time = 0.2,
                                minpos = vector.subtract(check_pos, 0.5),
                                maxpos = vector.add(check_pos, 0.5),
                                texture = "default_mese_crystal_fragment.png",
                                glow = 10,
                            })
                        else
                            -- Close door
                            local base_name = string.gsub(node.name, "_open", "")
                            minetest.swap_node(check_pos, {name = base_name, param2 = node.param2})
                            meta:set_int("state", 0)
                        end
                        
                        -- Devkorth can also phase through doors
                        if math.random(1, 3) == 1 then
                            -- Phase through
                            local behind_door = vector.add(check_pos, vector.multiply(self.object:get_velocity(), 2))
                            self.object:set_pos(behind_door)
                            
                            minetest.chat_send_all("DEVKORTH: Physical barriers mean nothing to me")
                        end
                    end
                end
            end
        end
    end
end

-- Register the door interaction behavior
nullifier_adventure = nullifier_adventure or {}
nullifier_adventure.devkorth_behaviors = nullifier_adventure.devkorth_behaviors or {}
nullifier_adventure.devkorth_behaviors.door_interaction = devkorth_interact_with_doors

-- Override doors to be controllable by Devkorth
minetest.register_on_mods_loaded(function()
    -- Make all doors respond to Devkorth
    for name, def in pairs(minetest.registered_nodes) do
        if string.find(name, "door") and def.on_rightclick then
            local old_on_rightclick = def.on_rightclick
            
            minetest.override_item(name, {
                on_construct = function(pos)
                    local meta = minetest.get_meta(pos)
                    meta:set_int("devkorth_controllable", 1)
                    if def.on_construct then
                        def.on_construct(pos)
                    end
                end,
            })
        end
    end
end)

-- Devkorth command to open/close all doors
minetest.register_chatcommand("devkorth_doors", {
    params = "<open|close>",
    description = "Devkorth controls all doors",
    privs = {server = true},
    func = function(name, param)
        local action = param:lower()
        if action ~= "open" and action ~= "close" then
            return false, "Usage: /devkorth_doors <open|close>"
        end
        
        local count = 0
        local radius = 1000
        local player = minetest.get_player_by_name(name)
        if not player then return false end
        
        local ppos = player:get_pos()
        
        for x = -radius, radius, 10 do
            for y = -radius/10, radius/10, 5 do
                for z = -radius, radius, 10 do
                    local pos = vector.add(ppos, {x = x, y = y, z = z})
                    local node = minetest.get_node(pos)
                    
                    if string.find(node.name, "door") then
                        if action == "open" and not string.find(node.name, "_open") then
                            minetest.swap_node(pos, {name = node.name .. "_open", param2 = node.param2})
                            count = count + 1
                        elseif action == "close" and string.find(node.name, "_open") then
                            local base_name = string.gsub(node.name, "_open", "")
                            minetest.swap_node(pos, {name = base_name, param2 = node.param2})
                            count = count + 1
                        end
                    end
                end
            end
        end
        
        minetest.chat_send_all("DEVKORTH: All " .. count .. " doors have been " .. action .. "ed!")
        return true
    end,
})

-- Self-protection behaviors
local function devkorth_self_protection(self, dtime)
    if not self.protection_timer then
        self.protection_timer = 0
        self.shield_active = false
        self.danger_detected = false
    end
    
    self.protection_timer = self.protection_timer + dtime
    
    if self.protection_timer > 0.2 then
        self.protection_timer = 0
        local pos = self.object:get_pos()
        
        -- Scan for threats
        local threat_radius = 50
        local threats = {}
        
        -- Check for hostile entities
        local objs = minetest.get_objects_inside_radius(pos, threat_radius)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                local ent = obj:get_luaentity()
                if ent then
                    -- Check if entity is hostile
                    if (ent.damage and ent.damage > 0) or 
                       (ent.attack and ent.attack == self.object) or
                       string.find(ent.name or "", "tnt") or
                       string.find(ent.name or "", "arrow") or
                       string.find(ent.name or "", "bullet") then
                        table.insert(threats, {obj = obj, pos = obj:get_pos()})
                    end
                end
            end
        end
        
        -- Check for dangerous nodes (lava, fire, etc)
        for x = -5, 5 do
            for y = -3, 3 do
                for z = -5, 5 do
                    local check_pos = vector.add(pos, {x = x, y = y, z = z})
                    local node = minetest.get_node(check_pos)
                    
                    if string.find(node.name, "lava") or 
                       string.find(node.name, "fire") or
                       node.name == "tnt:tnt" or
                       node.name == "tnt:tnt_burning" then
                        table.insert(threats, {node = node, pos = check_pos})
                    end
                end
            end
        end
        
        -- Activate protection if threats detected
        if #threats > 0 then
            self.danger_detected = true
            
            -- Activate shield
            if not self.shield_active then
                self.shield_active = true
                minetest.chat_send_all("DEVKORTH: Protection protocols activated!")
                
                -- Create shield effect
                minetest.add_particlespawner({
                    amount = 200,
                    time = 1,
                    minpos = vector.subtract(pos, 3),
                    maxpos = vector.add(pos, 3),
                    minvel = {x = -5, y = -5, z = -5},
                    maxvel = {x = 5, y = 5, z = 5},
                    texture = "default_obsidian_glass.png^[colorize:#00FFFF:150",
                    glow = 14,
                })
            end
            
            -- Neutralize threats
            for _, threat in ipairs(threats) do
                if threat.obj then
                    -- Destroy hostile entities
                    threat.obj:remove()
                    
                    -- Create destruction effect
                    minetest.add_particlespawner({
                        amount = 50,
                        time = 0.2,
                        minpos = threat.pos,
                        maxpos = threat.pos,
                        texture = "default_lava.png",
                        glow = 14,
                    })
                elseif threat.node then
                    -- Replace dangerous nodes with safe ones
                    if string.find(threat.node.name, "lava") then
                        minetest.set_node(threat.pos, {name = "default:obsidian"})
                    elseif string.find(threat.node.name, "fire") then
                        minetest.set_node(threat.pos, {name = "air"})
                    elseif string.find(threat.node.name, "tnt") then
                        minetest.set_node(threat.pos, {name = "default:stone"})
                    end
                end
            end
            
            -- Teleport away from overwhelming threats
            if #threats > 10 then
                local safe_pos = {
                    x = pos.x + math.random(-100, 100),
                    y = pos.y + math.random(20, 50),
                    z = pos.z + math.random(-100, 100)
                }
                self.object:set_pos(safe_pos)
                minetest.chat_send_all("DEVKORTH: Relocating to maintain supremacy")
            end
            
            -- Regenerate if damaged (shouldn't happen but just in case)
            self.object:set_hp(self.object:get_properties().hp_max)
            
        else
            -- Deactivate shield when safe
            if self.shield_active then
                self.shield_active = false
                self.danger_detected = false
            end
        end
        
        -- Permanent protective aura
        if self.shield_active then
            -- Create continuous shield effect
            minetest.add_particlespawner({
                amount = 50,
                time = 0.2,
                minpos = vector.subtract(pos, 2),
                maxpos = vector.add(pos, 2),
                minvel = {x = 0, y = 0, z = 0},
                maxvel = {x = 0, y = 0.5, z = 0},
                texture = "default_mese_crystal.png^[colorize:#00FFFF:100",
                glow = 12,
            })
        end
    end
end

-- Auto-healing behavior
local function devkorth_auto_heal(self, dtime)
    -- Devkorth constantly regenerates
    local hp = self.object:get_hp()
    local max_hp = self.object:get_properties().hp_max
    
    if hp < max_hp then
        self.object:set_hp(max_hp)
        
        -- Healing effect
        local pos = self.object:get_pos()
        minetest.add_particlespawner({
            amount = 30,
            time = 0.5,
            minpos = vector.subtract(pos, 1),
            maxpos = vector.add(pos, 1),
            texture = "heart.png^[colorize:#FFFFFF:200",
            glow = 10,
        })
    end
end

-- Register protection behaviors
nullifier_adventure.devkorth_behaviors.self_protection = devkorth_self_protection
nullifier_adventure.devkorth_behaviors.auto_heal = devkorth_auto_heal