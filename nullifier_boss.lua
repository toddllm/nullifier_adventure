-- Nullifier Boss Implementation

local S = minetest.get_translator("nullifier_adventure")

-- Nullifier Boss
minetest.register_entity("nullifier_adventure:nullifier", {
    hp_max = 1000,
    physical = true,
    collisionbox = {-2, 0, -2, 2, 6, 2},
    visual = "mesh",
    visual_size = {x = 4, y = 4},
    mesh = "character.b3d",
    textures = {"nullifier_texture.png"},
    makes_footstep_sound = true,
    view_range = 50,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 15,
    armor = 50,
    attack_type = "dogfight",
    drops = {
        {name = "nullifier_adventure:nullifier_core", chance = 1, min = 1, max = 1},
    },
    
    -- Custom properties
    wither_range = 30,
    null_spawn_timer = 0,
    destroy_timer = 0,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 50})
        self.object:set_nametag_attributes({
            text = "NULLIFIER - The World Ender",
            color = "#FF0000"
        })
        self.state = "walk"
        self.attack = nil
        self.v_start = false
        self.timer = 0
        
        -- Make it glow
        self.object:set_properties({
            glow = 14,
        })
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Spawn Null minions periodically
        self.null_spawn_timer = self.null_spawn_timer + dtime
        if self.null_spawn_timer > 10 then
            self.null_spawn_timer = 0
            local pos = self.object:get_pos()
            for i = 1, math.random(2, 4) do
                local spawn_pos = {
                    x = pos.x + math.random(-5, 5),
                    y = pos.y,
                    z = pos.z + math.random(-5, 5)
                }
                minetest.add_entity(spawn_pos, "nullifier_adventure:null_minion")
            end
        end
        
        -- Wither nearby blocks
        self.destroy_timer = self.destroy_timer + dtime
        if self.destroy_timer > 2 then
            self.destroy_timer = 0
            local pos = self.object:get_pos()
            local radius = 5
            
            for x = -radius, radius do
                for y = -2, 2 do
                    for z = -radius, radius do
                        local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        local node = minetest.get_node(p)
                        
                        -- Convert blocks to "null" versions
                        if node.name == "default:dirt_with_grass" then
                            minetest.set_node(p, {name = "default:dirt"})
                        elseif node.name == "default:leaves" or node.name == "default:grass_1" then
                            minetest.remove_node(p)
                        elseif node.name == "default:tree" then
                            minetest.set_node(p, {name = "default:dry_shrub"})
                        end
                    end
                end
            end
        end
        
        -- Attack nearby players
        local all_objects = minetest.get_objects_inside_radius(self.object:get_pos(), 30)
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local pos = self.object:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 10 then
                    -- Direct attack
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                    
                    -- Knockback
                    local dir = vector.direction(pos, player_pos)
                    obj:add_velocity(vector.multiply(dir, 10))
                end
                
                -- Move towards nearest player
                if not self.attack or dist < 30 then
                    self.attack = obj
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
    
    on_punch = function(self, puncher)
        if puncher and puncher:is_player() then
            -- Counterattack
            puncher:punch(self.object, 1.0, {
                full_punch_interval = 1.0,
                damage_groups = {fleshy = 5}
            })
            
            -- Spawn more minions when hurt
            local pos = self.object:get_pos()
            minetest.add_entity(pos, "nullifier_adventure:null_minion")
        end
    end,
    
    on_death = function(self, killer)
        local pos = self.object:get_pos()
        
        -- Epic death effect
        minetest.add_particlespawner({
            amount = 200,
            time = 0.1,
            minpos = vector.subtract(pos, 3),
            maxpos = vector.add(pos, 3),
            minvel = {x = -10, y = -10, z = -10},
            maxvel = {x = 10, y = 10, z = 10},
            minacc = {x = 0, y = 0, z = 0},
            maxacc = {x = 0, y = 0, z = 0},
            minexptime = 1,
            maxexptime = 3,
            minsize = 1,
            maxsize = 5,
            texture = "default_obsidian.png",
        })
        
        minetest.chat_send_all("THE NULLIFIER HAS BEEN DEFEATED! The world is saved!")
        nullifier_adventure.nullifier_spawned = false
    end,
})

-- Function to spawn Nullifier
function nullifier_adventure.spawn_nullifier()
    -- Find a random position far from spawn
    local spawn_pos = {x = 0, y = 20, z = 0}
    local pos = {
        x = spawn_pos.x + math.random(-200, 200),
        y = spawn_pos.y + 50,
        z = spawn_pos.z + math.random(-200, 200)
    }
    
    minetest.add_entity(pos, "nullifier_adventure:nullifier")
    nullifier_adventure.nullifier_spawned = true
    
    -- Warning message
    minetest.chat_send_all("THE NULLIFIER HAS SPAWNED! Coordinates: " .. minetest.pos_to_string(pos))
end

-- Nullifier Core (drop item)
minetest.register_craftitem("nullifier_adventure:nullifier_core", {
    description = "Nullifier Core - Proof of Victory",
    inventory_image = "default_obsidian.png",
    groups = {not_in_creative_inventory = 0},
})