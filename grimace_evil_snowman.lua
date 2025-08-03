-- Grimace the Evil Snowman and Ultimate Weapon
local S = minetest.get_translator("nullifier_adventure")

-- Grimace's Lair blocks
minetest.register_node("nullifier_adventure:frozen_obsidian", {
    description = "Frozen Obsidian",
    tiles = {"default_obsidian.png^[colorize:#00FFFF:100"},
    groups = {cracky = 1, level = 3},
    sounds = default.node_sound_stone_defaults(),
})

minetest.register_node("nullifier_adventure:evil_ice", {
    description = "Evil Ice",
    tiles = {"default_ice.png^[colorize:#FF0000:50"},
    groups = {cracky = 3, slippery = 5},
    light_source = 5,
    damage_per_second = 2,
    sounds = default.node_sound_glass_defaults(),
})

-- Grimace the Evil Snowman
minetest.register_entity("nullifier_adventure:grimace", {
    hp_max = 8000,
    physical = true,
    collisionbox = {-2, 0, -2, 2, 6, 2},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 4, y = 5},
    textures = {"default_snow.png^[colorize:#AA0000:50"},
    makes_footstep_sound = true,
    walk_velocity = 4,
    run_velocity = 8,
    damage = 50,
    armor = 20,
    glow = 10,
    
    -- Grimace properties
    snowball_timer = 0,
    freeze_timer = 0,
    summon_timer = 0,
    alliance_formed = false,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 20})
        self.object:set_nametag_attributes({
            text = "GRIMACE - The Frozen Terror",
            color = "#FF0000"
        })
        
        -- Announce arrival
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("GRIMACE THE EVIL SNOWMAN HAS AWAKENED!")
        minetest.chat_send_all("The temperature drops to absolute zero...")
        minetest.chat_send_all("===============================================")
        
        -- Freeze nearby water
        local pos = self.object:get_pos()
        for x = -20, 20 do
            for y = -10, 10 do
                for z = -20, 20 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local node = minetest.get_node(p)
                    if node.name == "default:water_source" then
                        minetest.set_node(p, {name = "default:ice"})
                    end
                end
            end
        end
    end,
    
    on_step = function(self, dtime)
        self.snowball_timer = self.snowball_timer + dtime
        self.freeze_timer = self.freeze_timer + dtime
        self.summon_timer = self.summon_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Throw transforming snowballs
        if self.snowball_timer > 1 then
            self.snowball_timer = 0
            
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                if vector.distance(pos, player_pos) < 50 then
                    -- Launch evil snowball
                    local dir = vector.direction(pos, player_pos)
                    local snowball_pos = vector.add(pos, vector.multiply(dir, 2))
                    snowball_pos.y = snowball_pos.y + 3
                    
                    local snowball = minetest.add_entity(snowball_pos, "nullifier_adventure:evil_snowball")
                    if snowball then
                        snowball:set_velocity(vector.multiply(dir, 30))
                        local ent = snowball:get_luaentity()
                        if ent then
                            ent.thrower = self.object
                        end
                    end
                end
            end
        end
        
        -- Freeze aura
        if self.freeze_timer > 2 then
            self.freeze_timer = 0
            
            -- Create ice spikes
            for i = 1, 10 do
                local spike_pos = {
                    x = pos.x + math.random(-15, 15),
                    y = pos.y - 1,
                    z = pos.z + math.random(-15, 15)
                }
                
                -- Ice spike rising
                for y = 0, math.random(3, 8) do
                    local p = {x = spike_pos.x, y = spike_pos.y + y, z = spike_pos.z}
                    if minetest.get_node(p).name == "air" then
                        minetest.set_node(p, {name = "default:ice"})
                    end
                end
            end
            
            -- Freeze nearby mobs
            local objs = minetest.get_objects_inside_radius(pos, 20)
            for _, obj in ipairs(objs) do
                local ent = obj:get_luaentity()
                if ent and ent.name ~= "nullifier_adventure:grimace" and 
                   not string.find(ent.name, "snowman") then
                    -- Transform into snowman
                    local mob_pos = obj:get_pos()
                    obj:remove()
                    minetest.add_entity(mob_pos, "nullifier_adventure:evil_snowman_minion")
                end
            end
        end
        
        -- Form alliance with Nullifier and All and All
        if self.summon_timer > 30 and not self.alliance_formed then
            self.alliance_formed = true
            self:form_evil_alliance()
        end
        
        -- Basic movement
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
    
    form_evil_alliance = function(self)
        local pos = self.object:get_pos()
        
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("THE EVIL ALLIANCE IS FORMING!")
        minetest.chat_send_all("Grimace, Nullifier, and All and All unite!")
        minetest.chat_send_all("They begin construction of THE ULTIMATE WEAPON!")
        minetest.chat_send_all("===============================================")
        
        -- Summon allies if not present
        local nullifier_pos = vector.add(pos, {x = 20, y = 0, z = 0})
        local all_pos = vector.add(pos, {x = -20, y = 0, z = 0})
        
        minetest.add_entity(nullifier_pos, "nullifier_adventure:nullifier_enhanced")
        minetest.add_entity(all_pos, "nullifier_adventure:all_and_all")
        
        -- Start building the weapon
        minetest.after(5, function()
            nullifier_adventure.build_ultimate_weapon(pos)
        end)
    end,
})

-- Evil Snowball that transforms entities
minetest.register_entity("nullifier_adventure:evil_snowball", {
    physical = true,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"default_snowball.png^[colorize:#FF0000:100"},
    glow = 5,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Ice trail
        minetest.add_particle({
            pos = pos,
            velocity = {x = 0, y = -1, z = 0},
            acceleration = {x = 0, y = -1, z = 0},
            expirationtime = 0.5,
            size = 2,
            texture = "default_snow.png",
        })
        
        -- Check for collision
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            self.object:remove()
            return
        end
        
        -- Hit detection
        local objs = minetest.get_objects_inside_radius(pos, 1)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                -- Transform player temporarily
                local name = obj:get_player_name()
                minetest.chat_send_player(name, "You're turning into a snowman!")
                
                -- Freeze player
                obj:set_physics_override({
                    speed = 0.1,
                    jump = 0.1,
                })
                
                -- White overlay effect
                obj:set_properties({
                    visual = "mesh",
                    textures = {"character.png^[colorize:#FFFFFF:200"},
                })
                
                -- Revert after 10 seconds
                minetest.after(10, function()
                    if obj then
                        obj:set_physics_override({
                            speed = 1.0,
                            jump = 1.0,
                        })
                        obj:set_properties({
                            textures = {"character.png"},
                        })
                        minetest.chat_send_player(name, "You've thawed out!")
                    end
                end)
                
                self.object:remove()
                return
            elseif obj ~= self.object then
                local ent = obj:get_luaentity()
                if ent and ent.name ~= "nullifier_adventure:evil_snowball" then
                    -- Transform into snowman
                    local mob_pos = obj:get_pos()
                    obj:remove()
                    minetest.add_entity(mob_pos, "nullifier_adventure:evil_snowman_minion")
                    self.object:remove()
                    return
                end
            end
        end
    end,
})

-- Evil Snowman Minion
minetest.register_entity("nullifier_adventure:evil_snowman_minion", {
    hp_max = 50,
    physical = true,
    collisionbox = {-0.5, 0, -0.5, 0.5, 1.8, 0.5},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"default_snow.png"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 10,
    armor = 80,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.snowball_timer = 0
    end,
    
    on_step = function(self, dtime)
        self.snowball_timer = self.snowball_timer + dtime
        
        -- Throw snowballs
        if self.snowball_timer > 2 then
            self.snowball_timer = 0
            
            local pos = self.object:get_pos()
            local objs = minetest.get_objects_inside_radius(pos, 20)
            
            for _, obj in ipairs(objs) do
                if obj:is_player() then
                    local player_pos = obj:get_pos()
                    local dir = vector.direction(pos, player_pos)
                    
                    local snowball = minetest.add_entity(pos, "nullifier_adventure:evil_snowball")
                    if snowball then
                        snowball:set_velocity(vector.multiply(dir, 20))
                    end
                    break
                end
            end
        end
    end,
})

-- THE ULTIMATE WEAPON
function nullifier_adventure.build_ultimate_weapon(pos)
    -- Create weapon platform
    for x = -10, 10 do
        for z = -10, 10 do
            minetest.set_node({x = pos.x + x, y = pos.y - 1, z = pos.z + z}, 
                {name = "nullifier_adventure:frozen_obsidian"})
        end
    end
    
    -- Build the weapon structure
    minetest.after(2, function()
        -- Central core
        for y = 0, 20 do
            minetest.set_node({x = pos.x, y = pos.y + y, z = pos.z}, 
                {name = "default:mese"})
        end
        
        -- Tentacle rays
        local tentacle_positions = {}
        for i = 1, 8 do
            local angle = (i - 1) * math.pi / 4
            local x = math.floor(math.cos(angle) * 8 + 0.5)
            local z = math.floor(math.sin(angle) * 8 + 0.5)
            
            for y = 0, 15 do
                minetest.set_node({x = pos.x + x, y = pos.y + y, z = pos.z + z}, 
                    {name = "nullifier_adventure:void_crystal"})
            end
            
            table.insert(tentacle_positions, {x = pos.x + x, y = pos.y + 15, z = pos.z + z})
        end
        
        -- Giant center ray emitter
        minetest.set_node({x = pos.x, y = pos.y + 21, z = pos.z}, 
            {name = "nullifier_adventure:dimension_destroyer"})
        
        minetest.chat_send_all("THE DIMENSION DESTROYER IS COMPLETE!")
        minetest.chat_send_all("Reality itself trembles before its power!")
        
        -- Activate the weapon
        minetest.after(5, function()
            nullifier_adventure.activate_dimension_destroyer(pos, tentacle_positions)
        end)
    end)
end

-- Dimension Destroyer block
minetest.register_node("nullifier_adventure:dimension_destroyer", {
    description = "Dimension Destroyer Core",
    tiles = {"default_mese_block.png^[colorize:#FF0000:200"},
    light_source = 14,
    groups = {cracky = 1, level = 3},
    damage_per_second = 20,
    
    on_construct = function(pos)
        minetest.get_node_timer(pos):start(1)
    end,
    
    on_timer = function(pos, elapsed)
        -- Ominous effects
        minetest.add_particlespawner({
            amount = 100,
            time = 1,
            minpos = pos,
            maxpos = vector.add(pos, {x = 0, y = 10, z = 0}),
            minvel = {x = -5, y = 0, z = -5},
            maxvel = {x = 5, y = 5, z = 5},
            texture = "default_mese_crystal.png^[colorize:#FF0000:200",
            glow = 14,
        })
        return true
    end,
})

-- Activate the weapon
function nullifier_adventure.activate_dimension_destroyer(pos, tentacles)
    minetest.chat_send_all("THE DIMENSION DESTROYER ACTIVATES!")
    minetest.chat_send_all("TARGETING ALL DIMENSIONS FOR ANNIHILATION!")
    
    -- Charge sequence
    for i = 1, 10 do
        minetest.after(i, function()
            -- Tentacle rays
            for _, tpos in ipairs(tentacles) do
                minetest.add_particlespawner({
                    amount = 50,
                    time = 0.5,
                    minpos = tpos,
                    maxpos = {x = tpos.x, y = tpos.y + 50, z = tpos.z},
                    texture = "default_mese_crystal.png^[colorize:#FF00FF:200",
                    glow = 14,
                })
            end
            
            -- Center ray charging
            local center = {x = pos.x, y = pos.y + 21, z = pos.z}
            minetest.add_particlespawner({
                amount = 200,
                time = 0.5,
                minpos = center,
                maxpos = {x = center.x, y = center.y + 100, z = center.z},
                minvel = {x = -10, y = 0, z = -10},
                maxvel = {x = 10, y = 20, z = 10},
                texture = "default_mese_crystal.png^[colorize:#FFFFFF:255",
                glow = 14,
            })
            
            if i == 10 then
                minetest.chat_send_all("MAXIMUM POWER ACHIEVED!")
            else
                minetest.chat_send_all("Charging... " .. (i * 10) .. "%")
            end
        end)
    end
    
    -- The weapon falls apart!
    minetest.after(12, function()
        minetest.chat_send_all("WARNING: CRITICAL OVERLOAD DETECTED!")
        minetest.chat_send_all("THE WEAPON IS BECOMING UNSTABLE!")
        
        -- Explosion and collapse
        minetest.after(2, function()
            tnt.boom(pos, {radius = 30, damage_radius = 60})
            
            minetest.chat_send_all("THE DIMENSION DESTROYER EXPLODES!")
            minetest.chat_send_all("ITS PIECES FALL INTO THE ??? UNKNOWN!")
            
            -- Create portal to ??? Unknown
            nullifier_adventure.create_unknown_portal(pos)
            
            -- Remove weapon structure
            for x = -10, 10 do
                for y = -1, 25 do
                    for z = -10, 10 do
                        local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        if math.random(1, 3) == 1 then
                            minetest.set_node(p, {name = "air"})
                        end
                    end
                end
            end
        end)
    end)
end

-- Grimace's Lair generation
minetest.register_on_generated(function(minp, maxp, seed)
    -- Generate lair at specific coordinates
    if minp.x <= -500 and maxp.x >= -400 and
       minp.z <= -500 and maxp.z >= -400 and
       minp.y <= 50 and maxp.y >= 100 then
        
        -- Create lair
        local lair_pos = {x = -450, y = 75, z = -450}
        
        -- Lair structure
        for x = -30, 30 do
            for y = -10, 30 do
                for z = -30, 30 do
                    local p = {x = lair_pos.x + x, y = lair_pos.y + y, z = lair_pos.z + z}
                    
                    -- Outer walls
                    if math.abs(x) == 30 or math.abs(z) == 30 or y == -10 or y == 30 then
                        minetest.set_node(p, {name = "nullifier_adventure:frozen_obsidian"})
                    -- Interior
                    elseif y < 0 then
                        minetest.set_node(p, {name = "nullifier_adventure:evil_ice"})
                    else
                        minetest.set_node(p, {name = "air"})
                    end
                end
            end
        end
        
        -- Spawn Grimace
        minetest.after(1, function()
            minetest.add_entity(lair_pos, "nullifier_adventure:grimace")
        end)
        
        -- Ice decorations
        for i = 1, 50 do
            local deco_pos = {
                x = lair_pos.x + math.random(-25, 25),
                y = lair_pos.y + math.random(0, 25),
                z = lair_pos.z + math.random(-25, 25)
            }
            
            if minetest.get_node(deco_pos).name == "air" then
                minetest.set_node(deco_pos, {name = "default:ice"})
            end
        end
    end
end)

-- Auto-spawn Grimace
minetest.after(60, function()
    local pos = {x = -450, y = 100, z = -450}
    minetest.add_entity(pos, "nullifier_adventure:grimace")
    minetest.chat_send_all("An evil presence stirs in the frozen north...")
    minetest.chat_send_all("GRIMACE'S LAIR: Located at (-450, 75, -450)")
end)