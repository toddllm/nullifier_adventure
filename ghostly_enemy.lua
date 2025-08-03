-- Ghostly Enemy and Scanner System
local S = minetest.get_translator("nullifier_adventure")

-- Ghost Scanner Tool (rare underground find)
minetest.register_tool("nullifier_adventure:ghost_scanner", {
    description = "Ghost Scanner - Reveals Ghostly entities",
    inventory_image = "default_tool_diamondpick.png^[colorize:#9966FF:150^default_mese_crystal.png",
    range = 20,
    
    on_use = function(itemstack, user, pointed_thing)
        local pos = user:get_pos()
        local name = user:get_player_name()
        
        -- Scan for Ghostly entities
        local found_ghostly = false
        local ghostly_count = 0
        
        for x = -50, 50, 5 do
            for y = -20, 20, 5 do
                for z = -50, 50, 5 do
                    local scan_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local objs = minetest.get_objects_inside_radius(scan_pos, 5)
                    
                    for _, obj in ipairs(objs) do
                        local ent = obj:get_luaentity()
                        if ent and ent.name == "nullifier_adventure:ghostly" then
                            found_ghostly = true
                            ghostly_count = ghostly_count + 1
                            
                            -- Make Ghostly visible temporarily
                            obj:set_properties({
                                visual_size = {x = 2, y = 2},
                                glow = 10,
                            })
                            
                            -- Create marker particles
                            minetest.add_particlespawner({
                                amount = 50,
                                time = 5,
                                minpos = vector.subtract(obj:get_pos(), 1),
                                maxpos = vector.add(obj:get_pos(), 1),
                                texture = "default_mese_crystal.png^[colorize:#9966FF:200",
                                glow = 14,
                            })
                            
                            -- Revert after 5 seconds
                            minetest.after(5, function()
                                if obj and obj:get_luaentity() then
                                    obj:set_properties({
                                        visual_size = {x = 1.5, y = 1.5},
                                        glow = 3,
                                    })
                                end
                            end)
                        end
                    end
                end
            end
        end
        
        if found_ghostly then
            minetest.chat_send_player(name, "Scanner detected " .. ghostly_count .. " Ghostly entities nearby!")
            minetest.chat_send_player(name, "They have been revealed for 5 seconds!")
        else
            minetest.chat_send_player(name, "No Ghostly entities detected in range.")
        end
        
        -- Scanning pulse effect
        minetest.add_particlespawner({
            amount = 100,
            time = 1,
            minpos = pos,
            maxpos = pos,
            minvel = {x = -10, y = -10, z = -10},
            maxvel = {x = 10, y = 10, z = 10},
            texture = "default_mese_crystal.png^[colorize:#9966FF:100",
            glow = 10,
        })
        
        -- Tool wear
        itemstack:add_wear(65535 / 50) -- 50 uses
        return itemstack
    end,
})

-- Ghostly Enemy
minetest.register_entity("nullifier_adventure:ghostly", {
    hp_max = 500,
    physical = false, -- Can phase through blocks
    collisionbox = {-0.8, 0, -0.8, 0.8, 2, 0.8},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 1.5, y = 1.5},
    textures = {"default_cloud.png^[colorize:#9966FF:100^[opacity:150"},
    makes_footstep_sound = false,
    walk_velocity = 3,
    run_velocity = 6,
    damage = 30,
    armor = 50,
    glow = 3,
    
    -- Ghostly properties
    ghost_timer = 0,
    phase_timer = 0,
    victims = {},
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 50})
        self.object:set_nametag_attributes({
            text = "???",
            color = "#9966FF"
        })
        
        -- Semi-transparent
        self.object:set_properties({
            visual_size = {x = 1.5, y = 1.5},
            is_visible = true,
            pointable = false, -- Can't be clicked directly
        })
    end,
    
    on_step = function(self, dtime)
        self.ghost_timer = self.ghost_timer + dtime
        self.phase_timer = self.phase_timer + dtime
        
        local pos = self.object:get_pos()
        
        -- Ethereal particles
        if self.ghost_timer > 0.5 then
            self.ghost_timer = 0
            
            minetest.add_particle({
                pos = pos,
                velocity = {x = 0, y = 1, z = 0},
                acceleration = {x = 0, y = 0, z = 0},
                expirationtime = 2,
                size = 2,
                texture = "default_item_smoke.png^[colorize:#9966FF:150",
                glow = 5,
            })
        end
        
        -- Phase in and out of visibility
        if self.phase_timer > 3 then
            self.phase_timer = 0
            
            local current_glow = self.object:get_properties().glow or 3
            if current_glow > 5 then
                self.object:set_properties({glow = 3})
            else
                self.object:set_properties({glow = 8})
            end
        end
        
        -- Find nearby entities to ghostify
        local objs = minetest.get_objects_inside_radius(pos, 3)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                if obj:is_player() then
                    -- Turn player ghostly
                    local name = obj:get_player_name()
                    if not self.victims[name] then
                        self.victims[name] = true
                        self:ghostify_player(obj)
                    end
                else
                    -- Turn mobs ghostly
                    local ent = obj:get_luaentity()
                    if ent and not ent.is_ghostly then
                        self:ghostify_mob(obj, ent)
                    end
                end
            end
        end
        
        -- Movement toward players
        local players = minetest.get_connected_players()
        local nearest_player = nil
        local min_dist = 100
        
        for _, player in ipairs(players) do
            local player_pos = player:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            -- Only pursue if player has scanner or is already ghostly
            local inv = player:get_inventory()
            if inv:contains_item("main", "nullifier_adventure:ghost_scanner") or 
               self.victims[player:get_player_name()] then
                if dist < min_dist then
                    min_dist = dist
                    nearest_player = player
                end
            end
        end
        
        if nearest_player then
            local target_pos = nearest_player:get_pos()
            local dir = vector.direction(pos, target_pos)
            
            -- Float through everything
            self.object:set_velocity({
                x = dir.x * self.walk_velocity,
                y = dir.y * self.walk_velocity,
                z = dir.z * self.walk_velocity
            })
        else
            -- Wander aimlessly
            if math.random(1, 50) == 1 then
                self.object:set_velocity({
                    x = math.random(-3, 3),
                    y = math.random(-1, 1),
                    z = math.random(-3, 3)
                })
            end
        end
    end,
    
    ghostify_player = function(self, player)
        local name = player:get_player_name()
        
        minetest.chat_send_player(name, "You have been touched by the Ghostly!")
        minetest.chat_send_player(name, "You are becoming ethereal...")
        
        -- Ghost effects
        player:set_properties({
            visual = "mesh",
            textures = {"character.png^[colorize:#9966FF:100"},
        })
        
        -- Phase through blocks
        player:set_physics_override({
            speed = 1.5,
            jump = 2.0,
            gravity = 0.5,
            sneak = false,
            sneak_glitch = true, -- Allow phasing
            new_move = false,
        })
        
        -- Ghost abilities
        minetest.chat_send_player(name, "You can now phase through walls and float!")
        
        -- Ethereal particles
        local function ghost_particles()
            if player and player:get_pos() then
                minetest.add_particle({
                    pos = player:get_pos(),
                    velocity = {x = 0, y = 1, z = 0},
                    acceleration = {x = 0, y = 0, z = 0},
                    expirationtime = 1,
                    size = 3,
                    texture = "default_item_smoke.png^[colorize:#9966FF:100",
                    glow = 5,
                    attached = player,
                })
                minetest.after(0.5, ghost_particles)
            end
        end
        ghost_particles()
        
        -- Duration: 60 seconds
        minetest.after(60, function()
            if player then
                player:set_properties({
                    textures = {"character.png"},
                })
                player:set_physics_override({
                    speed = 1.0,
                    jump = 1.0,
                    gravity = 1.0,
                    sneak = true,
                    sneak_glitch = false,
                    new_move = true,
                })
                minetest.chat_send_player(name, "You have returned to normal.")
                self.victims[name] = nil
            end
        end)
    end,
    
    ghostify_mob = function(self, obj, ent)
        ent.is_ghostly = true
        
        -- Make mob ghostly
        obj:set_properties({
            textures = {(ent.textures and ent.textures[1] or "default_cloud.png") .. 
                       "^[colorize:#9966FF:150"},
            physical = false,
            glow = 8,
        })
        
        -- Ghost particles for mob
        minetest.add_particlespawner({
            amount = 30,
            time = 60,
            minpos = vector.subtract(obj:get_pos(), 1),
            maxpos = vector.add(obj:get_pos(), 1),
            attached = obj,
            texture = "default_item_smoke.png^[colorize:#9966FF:100",
            glow = 5,
        })
    end,
})

-- Ghostly Block (what nodes turn into when ghostified)
minetest.register_node("nullifier_adventure:ghostly_residue", {
    description = "Ghostly Residue",
    drawtype = "glasslike",
    tiles = {"default_glass.png^[colorize:#9966FF:100"},
    paramtype = "light",
    sunlight_propagates = true,
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = true,
    is_ground_content = false,
    groups = {not_in_creative_inventory = 1},
    light_source = 3,
    
    on_construct = function(pos)
        minetest.get_node_timer(pos):start(30)
    end,
    
    on_timer = function(pos, elapsed)
        minetest.set_node(pos, {name = "air"})
        return false
    end,
})

-- Place ghost scanners rarely in underground chests
minetest.register_lbm({
    label = "Place ghost scanners in dungeons",
    name = "nullifier_adventure:place_ghost_scanners",
    nodenames = {"default:chest"},
    run_at_every_load = false,
    action = function(pos, node)
        -- Only in deep underground
        if pos.y > -100 then return end
        
        -- Rare chance
        if math.random(1, 20) == 1 then
            local meta = minetest.get_meta(pos)
            local inv = meta:get_inventory()
            
            if inv and not inv:contains_item("main", "nullifier_adventure:ghost_scanner") then
                inv:add_item("main", "nullifier_adventure:ghost_scanner")
                
                -- Add glow to special chests
                minetest.set_node(pos, {name = "default:chest"})
                minetest.add_particlespawner({
                    amount = 10,
                    time = 0,
                    minpos = vector.subtract(pos, 0.5),
                    maxpos = vector.add(pos, 0.5),
                    texture = "default_mese_crystal.png^[colorize:#9966FF:150",
                    glow = 10,
                })
            end
        end
    end,
})

-- Spawn Ghostly entities underground
minetest.register_abm({
    label = "Spawn Ghostly entities",
    nodenames = {"default:stone", "default:cobble"},
    neighbors = {"air"},
    interval = 300,
    chance = 5000,
    min_y = -31000,
    max_y = -50,
    action = function(pos, node)
        local above = {x = pos.x, y = pos.y + 1, z = pos.z}
        local above2 = {x = pos.x, y = pos.y + 2, z = pos.z}
        
        if minetest.get_node(above).name == "air" and 
           minetest.get_node(above2).name == "air" then
            
            -- Check if players are nearby with scanner
            local players_nearby = minetest.get_objects_inside_radius(pos, 50)
            for _, obj in ipairs(players_nearby) do
                if obj:is_player() then
                    local inv = obj:get_inventory()
                    if inv:contains_item("main", "nullifier_adventure:ghost_scanner") then
                        minetest.add_entity(above, "nullifier_adventure:ghostly")
                        
                        -- Spooky announcement
                        local name = obj:get_player_name()
                        minetest.chat_send_player(name, "Your scanner detects ethereal activity...")
                        break
                    end
                end
            end
        end
    end,
})