-- Massive Variety of Zombies and Skeletons
local S = minetest.get_translator("nullifier_adventure")

-- ZOMBIE VARIANTS

-- Basic Zombie
minetest.register_entity("nullifier_adventure:zombie_basic", {
    hp_max = 40,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.8, 0.4},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#00AA00:100"},
    makes_footstep_sound = true,
    walk_velocity = 1,
    run_velocity = 2,
    damage = 6,
    armor = 100,
    drops = {
        {name = "default:dirt", chance = 1, min = 1, max = 3},
        {name = "nullifier_adventure:rotten_flesh", chance = 1, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.object:set_nametag_attributes({
            text = "Zombie",
            color = "#00FF00"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
    end,
})

-- Fast Zombie
minetest.register_entity("nullifier_adventure:zombie_fast", {
    hp_max = 30,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.7, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#00FF00:100"},
    makes_footstep_sound = true,
    walk_velocity = 4,
    run_velocity = 8,
    damage = 4,
    armor = 120,
    drops = {
        {name = "nullifier_adventure:rotten_flesh", chance = 1, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 120})
        self.object:set_nametag_attributes({
            text = "Fast Zombie",
            color = "#00FF00"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
    end,
})

-- Tank Zombie
minetest.register_entity("nullifier_adventure:zombie_tank", {
    hp_max = 200,
    physical = true,
    collisionbox = {-0.6, 0, -0.6, 0.6, 2.5, 0.6},
    visual = "mesh",
    visual_size = {x = 1.5, y = 1.5},
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#004400:150"},
    makes_footstep_sound = true,
    walk_velocity = 0.5,
    run_velocity = 1,
    damage = 15,
    armor = 50,
    drops = {
        {name = "nullifier_adventure:rotten_flesh", chance = 1, min = 3, max = 5},
        {name = "default:steel_ingot", chance = 3, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 50})
        self.object:set_nametag_attributes({
            text = "Tank Zombie",
            color = "#004400"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
    end,
})

-- Fire Zombie
minetest.register_entity("nullifier_adventure:zombie_fire", {
    hp_max = 50,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.8, 0.4},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#FF4400:100"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 3,
    damage = 8,
    armor = 80,
    glow = 10,
    drops = {
        {name = "nullifier_adventure:rotten_flesh", chance = 1, min = 1, max = 2},
        {name = "default:coal_lump", chance = 2, min = 1, max = 3},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})
        self.object:set_nametag_attributes({
            text = "Fire Zombie",
            color = "#FF4400"
        })
        self.fire_timer = 0
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
        
        -- Leave fire trail
        self.fire_timer = self.fire_timer + dtime
        if self.fire_timer > 0.5 then
            self.fire_timer = 0
            local pos = self.object:get_pos()
            pos.y = pos.y - 0.5
            local node = minetest.get_node(pos)
            if node.name == "air" then
                minetest.set_node(pos, {name = "fire:basic_flame"})
            end
        end
    end,
})

-- Ice Zombie
minetest.register_entity("nullifier_adventure:zombie_ice", {
    hp_max = 60,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.8, 0.4},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#00FFFF:100"},
    makes_footstep_sound = true,
    walk_velocity = 1.5,
    run_velocity = 2.5,
    damage = 7,
    armor = 70,
    drops = {
        {name = "nullifier_adventure:rotten_flesh", chance = 1, min = 1, max = 2},
        {name = "default:ice", chance = 2, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 70})
        self.object:set_nametag_attributes({
            text = "Ice Zombie",
            color = "#00FFFF"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
        
        -- Freeze nearby water
        local pos = self.object:get_pos()
        for x = -1, 1 do
            for z = -1, 1 do
                local p = {x = pos.x + x, y = pos.y - 1, z = pos.z + z}
                local node = minetest.get_node(p)
                if node.name == "default:water_source" then
                    minetest.set_node(p, {name = "default:ice"})
                end
            end
        end
    end,
})

-- Poison Zombie
minetest.register_entity("nullifier_adventure:zombie_poison", {
    hp_max = 45,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.8, 0.4},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#00FF00:150^[colorize:#FF00FF:50"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 3,
    damage = 5,
    armor = 90,
    glow = 5,
    drops = {
        {name = "nullifier_adventure:rotten_flesh", chance = 1, min = 1, max = 2},
        {name = "nullifier_adventure:poison_gland", chance = 2, min = 1, max = 1},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 90})
        self.object:set_nametag_attributes({
            text = "Poison Zombie",
            color = "#00FF00"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
        
        -- Poison cloud
        local pos = self.object:get_pos()
        minetest.add_particlespawner({
            amount = 5,
            time = 0.1,
            minpos = vector.subtract(pos, 0.5),
            maxpos = vector.add(pos, 0.5),
            minvel = {x = -0.5, y = 0, z = -0.5},
            maxvel = {x = 0.5, y = 1, z = 0.5},
            texture = "default_item_smoke.png^[colorize:#00FF00:150",
        })
    end,
})

-- SKELETON VARIANTS

-- Basic Skeleton
minetest.register_entity("nullifier_adventure:skeleton_basic", {
    hp_max = 35,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.8, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#FFFFFF:200"},
    makes_footstep_sound = true,
    walk_velocity = 2,
    run_velocity = 4,
    damage = 5,
    armor = 100,
    drops = {
        {name = "default:bone", chance = 1, min = 1, max = 3},
        {name = "default:arrow", chance = 2, min = 1, max = 5},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.object:set_nametag_attributes({
            text = "Skeleton",
            color = "#FFFFFF"
        })
        self.shoot_timer = 0
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.archer_mob_ai(self, dtime)
    end,
})

-- Skeleton Warrior
minetest.register_entity("nullifier_adventure:skeleton_warrior", {
    hp_max = 60,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 1.9, 0.4},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#CCCCCC:200^default_steel_ingot.png"},
    makes_footstep_sound = true,
    walk_velocity = 3,
    run_velocity = 5,
    damage = 10,
    armor = 70,
    drops = {
        {name = "default:bone", chance = 1, min = 2, max = 4},
        {name = "default:sword_steel", chance = 5, min = 1, max = 1},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 70})
        self.object:set_nametag_attributes({
            text = "Skeleton Warrior",
            color = "#CCCCCC"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
    end,
})

-- Skeleton Mage
minetest.register_entity("nullifier_adventure:skeleton_mage", {
    hp_max = 40,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.8, 0.3},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#FFFFFF:200^[colorize:#0000FF:50"},
    makes_footstep_sound = false,
    walk_velocity = 1.5,
    run_velocity = 3,
    damage = 3,
    armor = 120,
    glow = 8,
    drops = {
        {name = "default:bone", chance = 1, min = 1, max = 2},
        {name = "default:mese_crystal_fragment", chance = 3, min = 1, max = 2},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 120})
        self.object:set_nametag_attributes({
            text = "Skeleton Mage",
            color = "#0088FF"
        })
        self.cast_timer = 0
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.mage_mob_ai(self, dtime)
    end,
})

-- Wither Skeleton
minetest.register_entity("nullifier_adventure:skeleton_wither", {
    hp_max = 80,
    physical = true,
    collisionbox = {-0.4, 0, -0.4, 0.4, 2.2, 0.4},
    visual = "mesh",
    visual_size = {x = 1.1, y = 1.2},
    mesh = "character.b3d",
    textures = {"character.png^[colorize:#222222:200"},
    makes_footstep_sound = true,
    walk_velocity = 2.5,
    run_velocity = 4,
    damage = 12,
    armor = 60,
    drops = {
        {name = "default:coal_lump", chance = 1, min = 1, max = 3},
        {name = "nullifier_adventure:wither_bone", chance = 2, min = 1, max = 1},
    },
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 60})
        self.object:set_nametag_attributes({
            text = "Wither Skeleton",
            color = "#222222"
        })
    end,
    
    on_step = function(self, dtime)
        nullifier_adventure.basic_mob_ai(self, dtime)
        
        -- Wither effect on hit
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 2)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                -- Apply wither effect
                local name = obj:get_player_name()
                minetest.chat_send_player(name, "You feel your life force draining!")
            end
        end
    end,
})

-- Shared AI functions
function nullifier_adventure.basic_mob_ai(self, dtime)
    local pos = self.object:get_pos()
    local objs = minetest.get_objects_inside_radius(pos, 20)
    
    for _, obj in ipairs(objs) do
        if obj:is_player() then
            local player_pos = obj:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if dist < 2 then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = self.damage}
                })
            end
            
            if dist < 20 then
                local dir = vector.direction(pos, player_pos)
                self.object:set_velocity({
                    x = dir.x * self.run_velocity,
                    y = self.object:get_velocity().y,
                    z = dir.z * self.run_velocity
                })
            end
        end
    end
end

function nullifier_adventure.archer_mob_ai(self, dtime)
    self.shoot_timer = self.shoot_timer + dtime
    
    local pos = self.object:get_pos()
    local objs = minetest.get_objects_inside_radius(pos, 30)
    
    for _, obj in ipairs(objs) do
        if obj:is_player() then
            local player_pos = obj:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if self.shoot_timer > 2 and dist < 20 and dist > 5 then
                self.shoot_timer = 0
                
                local dir = vector.direction(pos, player_pos)
                local arrow_pos = vector.add(pos, vector.multiply(dir, 1))
                arrow_pos.y = arrow_pos.y + 1.5
                
                local arrow = minetest.add_entity(arrow_pos, "nullifier_adventure:skeleton_arrow")
                if arrow then
                    arrow:set_velocity(vector.multiply(dir, 20))
                end
            end
            
            -- Keep distance
            if dist < 10 then
                local dir = vector.direction(player_pos, pos)
                self.object:set_velocity({
                    x = dir.x * self.walk_velocity,
                    y = self.object:get_velocity().y,
                    z = dir.z * self.walk_velocity
                })
            end
        end
    end
end

function nullifier_adventure.mage_mob_ai(self, dtime)
    self.cast_timer = self.cast_timer + dtime
    
    local pos = self.object:get_pos()
    local objs = minetest.get_objects_inside_radius(pos, 25)
    
    for _, obj in ipairs(objs) do
        if obj:is_player() then
            local player_pos = obj:get_pos()
            local dist = vector.distance(pos, player_pos)
            
            if self.cast_timer > 3 and dist < 20 then
                self.cast_timer = 0
                
                -- Cast random spell
                local spell = math.random(1, 3)
                if spell == 1 then
                    -- Fireball
                    local dir = vector.direction(pos, player_pos)
                    local spell_pos = vector.add(pos, vector.multiply(dir, 1))
                    spell_pos.y = spell_pos.y + 1.5
                    
                    local fireball = minetest.add_entity(spell_pos, "nullifier_adventure:magic_fireball")
                    if fireball then
                        fireball:set_velocity(vector.multiply(dir, 15))
                    end
                elseif spell == 2 then
                    -- Lightning
                    minetest.add_particlespawner({
                        amount = 50,
                        time = 0.1,
                        minpos = player_pos,
                        maxpos = {x = player_pos.x, y = player_pos.y + 20, z = player_pos.z},
                        texture = "default_mese_crystal.png",
                        glow = 14,
                    })
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = 10}
                    })
                else
                    -- Heal self
                    self.object:set_hp(self.object:get_hp() + 10)
                    minetest.add_particlespawner({
                        amount = 20,
                        time = 0.5,
                        minpos = pos,
                        maxpos = vector.add(pos, {x = 0, y = 2, z = 0}),
                        texture = "heart.png",
                    })
                end
            end
        end
    end
end

-- Register projectiles
minetest.register_entity("nullifier_adventure:skeleton_arrow", {
    physical = true,
    collisionbox = {-0.1, -0.1, -0.1, 0.1, 0.1, 0.1},
    visual = "sprite",
    visual_size = {x = 0.5, y = 0.5},
    textures = {"default_tool_steelsword.png"},
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        local objs = minetest.get_objects_inside_radius(pos, 1)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 5}
                })
                self.object:remove()
                return
            end
        end
        
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            self.object:remove()
        end
    end,
})

minetest.register_entity("nullifier_adventure:magic_fireball", {
    physical = true,
    collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
    visual = "sprite",
    visual_size = {x = 1, y = 1},
    textures = {"default_furnace_fire_fg.png"},
    glow = 14,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Fire trail
        minetest.add_particle({
            pos = pos,
            velocity = {x = 0, y = 0, z = 0},
            acceleration = {x = 0, y = 1, z = 0},
            expirationtime = 0.5,
            size = 2,
            texture = "default_furnace_fire_fg.png",
            glow = 10,
        })
        
        local objs = minetest.get_objects_inside_radius(pos, 1)
        
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                obj:punch(self.object, 1.0, {
                    full_punch_interval = 1.0,
                    damage_groups = {fleshy = 8}
                })
                
                -- Explosion
                tnt.boom(pos, {radius = 2, damage_radius = 4})
                self.object:remove()
                return
            end
        end
        
        local node = minetest.get_node(pos)
        if node.name ~= "air" then
            tnt.boom(pos, {radius = 2, damage_radius = 4})
            self.object:remove()
        end
    end,
})

-- Register items
minetest.register_craftitem("nullifier_adventure:rotten_flesh", {
    description = "Rotten Flesh",
    inventory_image = "default_dirt.png^[colorize:#00AA00:100",
    on_use = minetest.item_eat(-2),
})

minetest.register_craftitem("nullifier_adventure:poison_gland", {
    description = "Poison Gland",
    inventory_image = "default_clay_lump.png^[colorize:#00FF00:150",
})

minetest.register_craftitem("nullifier_adventure:wither_bone", {
    description = "Wither Bone",
    inventory_image = "default_clay_brick.png^[colorize:#222222:200",
})

minetest.register_node("nullifier_adventure:bone", {
    description = "Bone Block",
    tiles = {"default_sandstone.png^[colorize:#FFFFFF:200"},
    groups = {cracky = 3},
    sounds = default.node_sound_stone_defaults(),
})

-- Spawning
local undead_mobs = {
    -- Zombies
    {name = "nullifier_adventure:zombie_basic", chance = 5000, min_height = -100, max_height = 100},
    {name = "nullifier_adventure:zombie_fast", chance = 8000, min_height = -50, max_height = 50},
    {name = "nullifier_adventure:zombie_tank", chance = 15000, min_height = -200, max_height = 0},
    {name = "nullifier_adventure:zombie_fire", chance = 10000, min_height = -500, max_height = -100},
    {name = "nullifier_adventure:zombie_ice", chance = 10000, min_height = 50, max_height = 200},
    {name = "nullifier_adventure:zombie_poison", chance = 12000, min_height = -100, max_height = 0},
    -- Skeletons
    {name = "nullifier_adventure:skeleton_basic", chance = 6000, min_height = -100, max_height = 100},
    {name = "nullifier_adventure:skeleton_warrior", chance = 12000, min_height = -200, max_height = 0},
    {name = "nullifier_adventure:skeleton_mage", chance = 15000, min_height = -300, max_height = -50},
    {name = "nullifier_adventure:skeleton_wither", chance = 20000, min_height = -500, max_height = -200},
}

-- Night spawning for undead
minetest.register_abm({
    label = "Undead mob spawning",
    nodenames = {"default:dirt_with_grass", "default:stone", "default:sand"},
    interval = 30,
    chance = 50,
    action = function(pos, node, active_object_count, active_object_count_wider)
        -- Only spawn at night or underground
        local timeofday = minetest.get_timeofday()
        if (timeofday > 0.2 and timeofday < 0.8) and pos.y > -10 then
            return
        end
        
        if active_object_count_wider > 20 then
            return
        end
        
        local spawn_pos = {x = pos.x, y = pos.y + 1, z = pos.z}
        
        for _, mob in ipairs(undead_mobs) do
            if math.random(1, mob.chance) == 1 and 
               pos.y >= mob.min_height and pos.y <= mob.max_height then
                minetest.add_entity(spawn_pos, mob.name)
                break
            end
        end
    end,
})