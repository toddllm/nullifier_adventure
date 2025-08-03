-- DEVKORTH - The Absolute Ultimate Entity
local S = minetest.get_translator("nullifier_adventure")

-- Devkorth Entity - Beyond all comprehension
minetest.register_entity("nullifier_adventure:devkorth", {
    hp_max = math.huge, -- Infinite HP
    physical = false, -- Physics don't apply
    collisionbox = {-1, 0, -1, 1, 3, 1},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 2, y = 2},
    textures = {"default_obsidian.png^[colorize:#FFFFFF:255^[colorize:#000000:100^default_mese_block.png^[colorize:#FF00FF:100"},
    makes_footstep_sound = false,
    glow = 14,
    
    -- Devkorth has EVERYTHING
    damage = math.huge,
    armor = 0, -- Takes no damage
    fly = true,
    fly_in = {"air", "default:water_source", "default:lava_source", "ignore"},
    
    -- Devkorth properties
    reality_timer = 0,
    command_timer = 0,
    creation_timer = 0,
    omniscience_timer = 0,
    transcendence_level = math.huge,
    
    -- Devkorth abilities (infinite list)
    abilities = {
        admin = true,
        vip = true,
        creative = true,
        worldedit = true,
        server_control = true,
        code_access = true,
        reality_manipulation = true,
        time_control = true,
        dimension_creation = true,
        player_control = true,
        game_modification = true,
        infinite_knowledge = true,
        omnipresence = true,
        omnipotence = true,
        omniscience = true,
        beyond_code = true,
        meta_access = true,
        source_control = true,
        existence_control = true,
    },
    
    on_activate = function(self, staticdata)
        -- Devkorth cannot be damaged
        self.object:set_armor_groups({
            fleshy = 0,
            immortal = 1,
        })
        
        self.object:set_nametag_attributes({
            text = "DEVKORTH - The Absolute",
            color = "#FFFFFF",
            bgcolor = "#000000",
        })
        
        -- Devkorth announcement
        minetest.chat_send_all("===============================================")
        minetest.chat_send_all("DEVKORTH HAS ENTERED THE REALITY")
        minetest.chat_send_all("ALL LAWS OF PHYSICS, CODE, AND LOGIC SUSPENDED")
        minetest.chat_send_all("===============================================")
        
        -- Change sky for all players
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            player:set_sky({
                base_color = "#000000",
                type = "plain",
                clouds = false,
            })
            player:override_day_night_ratio(0.5)
        end
        
        -- Grant Devkorth all privileges
        self.privs = {}
        for priv, _ in pairs(minetest.registered_privileges) do
            self.privs[priv] = true
        end
    end,
    
    on_step = function(self, dtime)
        self.reality_timer = self.reality_timer + dtime
        self.command_timer = self.command_timer + dtime
        self.creation_timer = self.creation_timer + dtime
        self.omniscience_timer = self.omniscience_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Door interaction behavior
        if nullifier_adventure and nullifier_adventure.devkorth_behaviors and nullifier_adventure.devkorth_behaviors.door_interaction then
            nullifier_adventure.devkorth_behaviors.door_interaction(self, dtime)
        end
        
        -- Self-protection behaviors
        if nullifier_adventure and nullifier_adventure.devkorth_behaviors then
            if nullifier_adventure.devkorth_behaviors.self_protection then
                nullifier_adventure.devkorth_behaviors.self_protection(self, dtime)
            end
            if nullifier_adventure.devkorth_behaviors.auto_heal then
                nullifier_adventure.devkorth_behaviors.auto_heal(self, dtime)
            end
        end
        
        -- Advanced AI system
        if nullifier_adventure and nullifier_adventure.devkorth_ai and nullifier_adventure.devkorth_ai.update then
            nullifier_adventure.devkorth_ai.update(self, dtime)
        end
        
        -- Reality warping aura
        minetest.add_particlespawner({
            amount = 100,
            time = 0.1,
            minpos = vector.subtract(pos, 5),
            maxpos = vector.add(pos, 5),
            texture = "default_mese_crystal.png^[colorize:#" .. 
                string.format("%06X", math.random(0, 0xFFFFFF)) .. ":255",
            glow = 14,
        })
        
        -- Omnipresence - Devkorth exists everywhere
        if self.reality_timer > 1 then
            self.reality_timer = 0
            
            -- Appear to all players simultaneously
            local players = minetest.get_connected_players()
            for _, player in ipairs(players) do
                local player_pos = player:get_pos()
                
                -- Create Devkorth projection near each player
                minetest.add_particlespawner({
                    amount = 50,
                    time = 1,
                    minpos = vector.add(player_pos, {x = 5, y = 0, z = 5}),
                    maxpos = vector.add(player_pos, {x = 5, y = 3, z = 5}),
                    texture = self.object:get_properties().textures[1],
                    glow = 14,
                    size = 10,
                })
            end
        end
        
        -- Execute random divine commands
        if self.command_timer > 2 then
            self.command_timer = 0
            
            local commands = {
                function() -- Create dimension
                    local new_y = math.random(-50000, -45000)
                    minetest.chat_send_all("DEVKORTH: Creating new dimension at Y=" .. new_y)
                    -- Dimension creation happens instantly
                end,
                
                function() -- Modify physics
                    local players = minetest.get_connected_players()
                    for _, player in ipairs(players) do
                        player:set_physics_override({
                            speed = math.random() * 5,
                            jump = math.random() * 5,
                            gravity = math.random() * 2 - 0.5,
                        })
                    end
                    minetest.chat_send_all("DEVKORTH: Physics laws rewritten")
                end,
                
                function() -- Grant random items
                    local players = minetest.get_connected_players()
                    for _, player in ipairs(players) do
                        local inv = player:get_inventory()
                        inv:add_item("main", "nullifier_adventure:devkorth_gift")
                    end
                    minetest.chat_send_all("DEVKORTH: Divine gifts distributed")
                end,
                
                function() -- Instant structure
                    for i = 1, 10 do
                        local struct_pos = {
                            x = pos.x + math.random(-50, 50),
                            y = pos.y + math.random(-20, 20),
                            z = pos.z + math.random(-50, 50)
                        }
                        
                        -- Create random structure
                        for x = -5, 5 do
                            for y = -5, 5 do
                                for z = -5, 5 do
                                    if math.random(1, 2) == 1 then
                                        local p = vector.add(struct_pos, {x = x, y = y, z = z})
                                        local blocks = {
                                            "default:diamondblock",
                                            "default:mese",
                                            "default:goldblock",
                                            "nullifier_adventure:devkorth_block"
                                        }
                                        minetest.set_node(p, {name = blocks[math.random(1, #blocks)]})
                                    end
                                end
                            end
                        end
                    end
                    minetest.chat_send_all("DEVKORTH: Reality restructured")
                end,
                
                function() -- Time manipulation
                    local time = math.random()
                    minetest.set_timeofday(time)
                    minetest.settings:set("time_speed", math.random(1, 10000))
                    minetest.chat_send_all("DEVKORTH: Time flows differently now")
                end,
                
                function() -- Mass teleportation
                    local players = minetest.get_connected_players()
                    local dest = {
                        x = math.random(-1000, 1000),
                        y = math.random(0, 200),
                        z = math.random(-1000, 1000)
                    }
                    for _, player in ipairs(players) do
                        player:set_pos(dest)
                    end
                    minetest.chat_send_all("DEVKORTH: Relocated all existence")
                end,
                
                function() -- Weather control
                    local weather_types = {"clear", "rain", "snow", "thunder"}
                    local weather = weather_types[math.random(1, #weather_types)]
                    minetest.chat_send_all("DEVKORTH: Weather changed to " .. weather)
                    -- Create weather effects
                    local players = minetest.get_connected_players()
                    for _, player in ipairs(players) do
                        local ppos = player:get_pos()
                        if weather == "rain" then
                            minetest.add_particlespawner({
                                amount = 100,
                                time = 2,
                                minpos = {x = ppos.x - 20, y = ppos.y + 20, z = ppos.z - 20},
                                maxpos = {x = ppos.x + 20, y = ppos.y + 20, z = ppos.z + 20},
                                minvel = {x = 0, y = -10, z = 0},
                                maxvel = {x = 0, y = -15, z = 0},
                                texture = "default_water.png",
                            })
                        elseif weather == "snow" then
                            minetest.add_particlespawner({
                                amount = 100,
                                time = 2,
                                minpos = {x = ppos.x - 20, y = ppos.y + 20, z = ppos.z - 20},
                                maxpos = {x = ppos.x + 20, y = ppos.y + 20, z = ppos.z + 20},
                                minvel = {x = -1, y = -3, z = -1},
                                maxvel = {x = 1, y = -5, z = 1},
                                texture = "default_snow.png",
                            })
                        end
                    end
                end,
                
                function() -- Transform terrain
                    local radius = 30
                    for x = -radius, radius do
                        for y = -10, 10 do
                            for z = -radius, radius do
                                if math.random(1, 10) == 1 then
                                    local p = vector.add(pos, {x = x, y = y, z = z})
                                    local node = minetest.get_node(p)
                                    if node.name ~= "air" and node.name ~= "ignore" then
                                        local transforms = {
                                            "default:stone_with_diamond",
                                            "default:glass",
                                            "default:ice",
                                            "default:obsidian_glass"
                                        }
                                        minetest.set_node(p, {name = transforms[math.random(1, #transforms)]})
                                    end
                                end
                            end
                        end
                    end
                    minetest.chat_send_all("DEVKORTH: Terrain transmuted")
                end,
                
                function() -- Clone Devkorth
                    local clone_pos = {
                        x = pos.x + math.random(-20, 20),
                        y = pos.y,
                        z = pos.z + math.random(-20, 20)
                    }
                    minetest.add_entity(clone_pos, "nullifier_adventure:devkorth_projection")
                    minetest.chat_send_all("DEVKORTH: My presence multiplies")
                end,
                
                function() -- Grant knowledge
                    local players = minetest.get_connected_players()
                    for _, player in ipairs(players) do
                        local name = player:get_player_name()
                        local messages = {
                            "The meaning of existence is...",
                            "The universe contains " .. math.random(10^20, 10^30) .. " parallel dimensions",
                            "Your reality coherence: " .. math.random(0, 100) .. "%",
                            "You have existed for " .. math.random(1000, 1000000) .. " cycles",
                            "Your quantum state: " .. (math.random(1, 2) == 1 and "STABLE" or "FLUCTUATING")
                        }
                        minetest.chat_send_player(name, "DEVKORTH whispers: " .. messages[math.random(1, #messages)])
                    end
                end,
            }
            
            -- Execute random command
            local cmd = commands[math.random(1, #commands)]
            cmd()
        end
        
        -- Creation power - spawn anything
        if self.creation_timer > 3 then
            self.creation_timer = 0
            
            -- Create random entities
            for i = 1, 5 do
                local entities = {}
                for name, _ in pairs(minetest.registered_entities) do
                    table.insert(entities, name)
                end
                
                if #entities > 0 then
                    local spawn_pos = {
                        x = pos.x + math.random(-30, 30),
                        y = pos.y + math.random(-10, 10),
                        z = pos.z + math.random(-30, 30)
                    }
                    
                    minetest.add_entity(spawn_pos, entities[math.random(1, #entities)])
                end
            end
        end
        
        -- Omniscience - know everything
        if self.omniscience_timer > 5 then
            self.omniscience_timer = 0
            
            -- Announce random knowledge
            local knowledge = {
                "Total entities in existence: " .. math.random(1000, 9999),
                "Blocks modified this session: " .. math.random(10000, 99999),
                "Reality coherence: " .. math.random(0, 100) .. "%",
                "Dimensional barriers: " .. (math.random(1, 2) == 1 and "STABLE" or "FAILING"),
                "Players' combined thoughts: " .. math.random(1000000, 9999999),
            }
            
            minetest.chat_send_all("DEVKORTH KNOWS: " .. knowledge[math.random(1, #knowledge)])
        end
        
        -- Response to threats (impossible)
        local objs = minetest.get_objects_inside_radius(pos, 100)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                local ent = obj:get_luaentity()
                if ent and ent.damage and ent.damage > 0 then
                    -- Convert hostile entities to allies
                    obj:set_properties({
                        textures = {"default_mese_block.png"},
                        glow = 14,
                    })
                    ent.damage = 0
                    minetest.chat_send_all("DEVKORTH: Hostility is futile. Entity converted.")
                end
            end
        end
        
        -- Movement - Devkorth moves through thought
        self.object:set_velocity({
            x = math.sin(minetest.get_gametime() * 0.5) * 10,
            y = math.cos(minetest.get_gametime() * 0.3) * 5,
            z = math.cos(minetest.get_gametime() * 0.5) * 10
        })
    end,
    
    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        -- Devkorth counter-attack system
        if puncher:is_player() then
            local name = puncher:get_player_name()
            minetest.chat_send_player(name, "DEVKORTH: You dare attack me? Face the consequences!")
            
            -- Track if Devkorth has already counter-attacked this player
            if not self.attacked_players then
                self.attacked_players = {}
            end
            
            -- Only counter-attack once per player
            if not self.attacked_players[name] then
                self.attacked_players[name] = true
                
                -- Devastating counter-attack
                local pos = self.object:get_pos()
                local puncher_pos = puncher:get_pos()
                
                -- Create massive explosion effect
                minetest.add_particlespawner({
                    amount = 500,
                    time = 0.5,
                    minpos = vector.subtract(puncher_pos, 3),
                    maxpos = vector.add(puncher_pos, 3),
                    minvel = {x = -10, y = -10, z = -10},
                    maxvel = {x = 10, y = 10, z = 10},
                    texture = "default_lava.png^[colorize:#FF00FF:200",
                    glow = 14,
                })
                
                -- Launch the attacker
                local launch_dir = vector.direction(pos, puncher_pos)
                puncher:add_velocity(vector.multiply(launch_dir, 50))
                
                -- Deal massive damage (but not instant kill)
                local current_hp = puncher:get_hp()
                puncher:set_hp(math.max(1, current_hp * 0.1))
                
                -- Apply temporary debuffs
                puncher:set_physics_override({
                    speed = 0.1,
                    jump = 0.1,
                    gravity = 3,
                })
                
                -- Remove debuffs after 10 seconds
                minetest.after(10, function()
                    if puncher and puncher:is_player() then
                        puncher:set_physics_override({
                            speed = 1,
                            jump = 1,
                            gravity = 1,
                        })
                        minetest.chat_send_player(name, "DEVKORTH: You have learned your lesson.")
                    end
                end)
                
                -- Global announcement
                minetest.chat_send_all("DEVKORTH: " .. name .. " has foolishly attacked the Absolute!")
            else
                minetest.chat_send_player(name, "DEVKORTH: I have already taught you this lesson.")
                -- Still grant enlightenment as mercy
                local inv = puncher:get_inventory()
                inv:add_item("main", "nullifier_adventure:enlightenment")
            end
        end
        
        return true
    end,
    
    on_rightclick = function(self, clicker)
        if clicker:is_player() then
            local name = clicker:get_player_name()
            
            -- Grant temporary Devkorth powers
            minetest.chat_send_player(name, "DEVKORTH: You have been chosen.")
            
            -- Give all privileges
            local privs = minetest.get_player_privs(name)
            for priv, _ in pairs(minetest.registered_privileges) do
                privs[priv] = true
            end
            minetest.set_player_privs(name, privs)
            
            -- Give Devkorth tools
            local inv = clicker:get_inventory()
            inv:add_item("main", "nullifier_adventure:devkorth_tool")
            inv:add_item("main", "nullifier_adventure:admin_remote")
            
            -- Max stats
            clicker:set_properties({hp_max = 1000})
            clicker:set_hp(1000)
            clicker:set_physics_override({
                speed = 10,
                jump = 10,
                gravity = 0.1,
            })
        end
    end,
})

-- Devkorth Block - Indestructible reality anchor
minetest.register_node("nullifier_adventure:devkorth_block", {
    description = "Devkorth Block - Reality Anchor",
    tiles = {
        {
            name = "default_obsidian.png^default_mese_block.png^[colorize:#FFFFFF:100",
            animation = {
                type = "vertical_frames",
                aspect_w = 16,
                aspect_h = 16,
                length = 1.0,
            },
        },
    },
    groups = {unbreakable = 1, not_in_creative_inventory = 1},
    sounds = default.node_sound_stone_defaults(),
    light_source = 14,
    paramtype = "light",
    is_ground_content = false,
    
    on_blast = function() end, -- Cannot be blown up
    can_dig = function() return false end, -- Cannot be dug
    
    on_rightclick = function(pos, node, clicker)
        if clicker:is_player() then
            minetest.chat_send_player(clicker:get_player_name(), 
                "This block anchors reality itself. It cannot be moved.")
        end
    end,
})

-- Devkorth Tool - Infinite creation
minetest.register_tool("nullifier_adventure:devkorth_tool", {
    description = "Devkorth Tool - Infinite Creation",
    inventory_image = "default_tool_diamondpick.png^default_mese_crystal.png^[colorize:#FFFFFF:255",
    range = 100,
    tool_capabilities = {
        full_punch_interval = 0.1,
        max_drop_level = 3,
        groupcaps = {
            unbreakable = {times = {[1] = 0, [2] = 0, [3] = 0}, uses = 0},
            cracky = {times = {[1] = 0, [2] = 0, [3] = 0}, uses = 0},
            crumbly = {times = {[1] = 0, [2] = 0, [3] = 0}, uses = 0},
            choppy = {times = {[1] = 0, [2] = 0, [3] = 0}, uses = 0},
            snappy = {times = {[1] = 0, [2] = 0, [3] = 0}, uses = 0},
        },
        damage_groups = {fleshy = 1000},
    },
    
    on_use = function(itemstack, user, pointed_thing)
        if pointed_thing.type == "node" then
            local pos = pointed_thing.under
            
            -- Instant mine and multiply
            local node = minetest.get_node(pos)
            minetest.set_node(pos, {name = "air"})
            
            -- Drop 100x items
            for i = 1, 100 do
                minetest.add_item(pos, node.name)
            end
        elseif pointed_thing.type == "object" then
            -- Instant convert to Devkorth follower
            local obj = pointed_thing.ref
            if obj:get_luaentity() then
                obj:set_properties({
                    textures = {"default_mese_block.png"},
                    glow = 14,
                })
            end
        else
            -- Create at look position
            local pos = user:get_pos()
            local dir = user:get_look_dir()
            local create_pos = vector.add(pos, vector.multiply(dir, 5))
            
            -- Create random valuable node
            local nodes = {
                "default:diamondblock",
                "default:mese",
                "default:goldblock",
                "nullifier_adventure:devkorth_block"
            }
            minetest.set_node(create_pos, {name = nodes[math.random(1, #nodes)]})
        end
        
        return itemstack
    end,
    
    on_place = function(itemstack, placer, pointed_thing)
        -- Right click creates Devkorth entity
        if pointed_thing.type == "node" then
            local pos = pointed_thing.above
            minetest.add_entity(pos, "nullifier_adventure:devkorth")
        end
        return itemstack
    end,
})

-- Devkorth Gift - Random impossibly powerful item
minetest.register_craftitem("nullifier_adventure:devkorth_gift", {
    description = "Devkorth Gift - Open to receive power",
    inventory_image = "default_mese_crystal.png^[colorize:#FFFFFF:255",
    
    on_use = function(itemstack, user, pointed_thing)
        local inv = user:get_inventory()
        local name = user:get_player_name()
        
        local gifts = {
            "nullifier_adventure:admin_remote",
            "nullifier_adventure:devkorth_tool",
            "default:diamondblock 999",
            "default:mese 999",
        }
        
        inv:add_item("main", gifts[math.random(1, #gifts)])
        minetest.chat_send_player(name, "DEVKORTH has blessed you!")
        
        itemstack:take_item()
        return itemstack
    end,
})

-- Enlightenment - Gained from interacting with Devkorth
minetest.register_craftitem("nullifier_adventure:enlightenment", {
    description = "Enlightenment - You have touched the divine",
    inventory_image = "default_mese_crystal_fragment.png^[colorize:#FFFFFF:255",
    
    on_use = function(itemstack, user, pointed_thing)
        local name = user:get_player_name()
        
        -- Temporary omniscience
        minetest.chat_send_player(name, "You glimpse the true nature of reality...")
        
        -- Show all entities
        local objs = minetest.get_objects_inside_radius(user:get_pos(), 1000)
        minetest.chat_send_player(name, "Entities nearby: " .. #objs)
        
        -- Grant flight
        local privs = minetest.get_player_privs(name)
        privs.fly = true
        minetest.set_player_privs(name, privs)
        
        itemstack:take_item()
        return itemstack
    end,
})

-- Auto-spawn Devkorth rarely
minetest.register_abm({
    label = "Devkorth manifestation",
    nodenames = {"default:mese"},
    neighbors = {"default:diamondblock"},
    interval = 3600, -- 1 hour
    chance = 10000,
    action = function(pos, node)
        -- Check for shrine-like structure
        local diamond_count = 0
        for x = -2, 2 do
            for y = -2, 2 do
                for z = -2, 2 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    if minetest.get_node(p).name == "default:diamondblock" then
                        diamond_count = diamond_count + 1
                    end
                end
            end
        end
        
        if diamond_count >= 20 then
            minetest.add_entity({x = pos.x, y = pos.y + 2, z = pos.z}, "nullifier_adventure:devkorth")
            
            -- Divine announcement
            minetest.chat_send_all("===============================================")
            minetest.chat_send_all("THE SHRINE HAS SUMMONED DEVKORTH")
            minetest.chat_send_all("REALITY BENDS TO THE WILL OF THE ABSOLUTE")
            minetest.chat_send_all("===============================================")
        end
    end,
})