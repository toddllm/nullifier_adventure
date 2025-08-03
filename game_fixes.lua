-- Game Fixes and Balancing
local S = minetest.get_translator("nullifier_adventure")

-- Remove automatic item giving on join
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    local pmeta = player:get_meta()
    
    -- Only give basic starting items to brand new players
    if pmeta:get_int("nullifier_adventure_joined") == 0 then
        pmeta:set_int("nullifier_adventure_joined", 1)
        
        local inv = player:get_inventory()
        -- Very basic survival items only
        inv:add_item("main", "default:pick_wood")
        inv:add_item("main", "default:torch 10")
        inv:add_item("main", "farming:bread 3")
        
        minetest.chat_send_player(name, "Welcome! You start with only basic tools.")
        minetest.chat_send_player(name, "Explore, mine, and craft to find better equipment!")
    end
end)

-- Fix: Remove auto-giving of fire staff
minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    local inv = player:get_inventory()
    
    -- Don't auto-give powerful items
    minetest.after(0.1, function()
        -- This overrides the auto-give from staffs_and_magic.lua
        local pmeta = player:get_meta()
        if pmeta:get_int("fire_staff_given") == 1 then
            -- Already processed, don't remove
        else
            -- First join after fix - remove if they have it
            if inv:contains_item("main", "nullifier_adventure:fire_staff") then
                inv:remove_item("main", "nullifier_adventure:fire_staff")
                minetest.chat_send_player(name, "Fire Staff removed - find it in the world!")
            end
        end
    end)
end)

-- Fix teleportation on join - only teleport new players
minetest.register_on_joinplayer(function(player)
    local pmeta = player:get_meta()
    
    -- Cancel the auto-teleport from init.lua for existing players
    if pmeta:get_int("nullifier_adventure_joined") > 1 then
        -- Player has joined before, don't force teleport
        minetest.after(1.1, function()
            if player then
                -- Let them stay where they logged out
                local last_pos = pmeta:get_string("last_logout_pos")
                if last_pos ~= "" then
                    local pos = minetest.string_to_pos(last_pos)
                    if pos then
                        player:set_pos(pos)
                    end
                end
            end
        end)
    end
end)

-- Save logout position
minetest.register_on_leaveplayer(function(player)
    local pmeta = player:get_meta()
    pmeta:set_string("last_logout_pos", minetest.pos_to_string(player:get_pos()))
end)

-- Fix: Place staffs in dungeon chests instead of giving to all players
minetest.register_lbm({
    label = "Place magic staffs in dungeons",
    name = "nullifier_adventure:place_staffs",
    nodenames = {"default:chest"},
    run_at_every_load = false,
    action = function(pos, node)
        -- Only in dungeons/underground
        if pos.y > -20 then return end
        
        local meta = minetest.get_meta(pos)
        local inv = meta:get_inventory()
        
        if inv then
            -- Random chance for different staffs
            local rand = math.random(1, 100)
            
            if rand <= 5 then
                -- 5% chance for fire staff
                inv:add_item("main", "nullifier_adventure:fire_staff")
            elseif rand <= 10 then
                -- 5% chance for ice staff
                inv:add_item("main", "nullifier_adventure:ice_staff")
            elseif rand <= 15 then
                -- 5% chance for lightning staff
                inv:add_item("main", "nullifier_adventure:lightning_staff")
            elseif rand <= 18 then
                -- 3% chance for void staff
                inv:add_item("main", "nullifier_adventure:void_staff")
            elseif rand <= 20 then
                -- 2% chance for nature staff
                inv:add_item("main", "nullifier_adventure:nature_staff")
            end
            
            -- Add other loot
            if math.random(1, 3) == 1 then
                inv:add_item("main", "default:diamond " .. math.random(1, 3))
            end
            if math.random(1, 4) == 1 then
                inv:add_item("main", "default:mese_crystal " .. math.random(2, 5))
            end
        end
    end,
})

-- Fix: Disable immediate Nullifier spawning for new players
nullifier_adventure.delayed_boss_spawn = function()
    -- Check if any player is ready (has decent equipment)
    local players = minetest.get_connected_players()
    local ready_players = 0
    
    for _, player in ipairs(players) do
        local inv = player:get_inventory()
        -- Check if player has at least iron tools
        if inv:contains_item("main", "default:sword_steel") or
           inv:contains_item("main", "default:sword_diamond") or
           inv:contains_item("main", "3d_armor:chestplate_steel") then
            ready_players = ready_players + 1
        end
    end
    
    -- Only spawn bosses if at least one player is equipped
    if ready_players > 0 then
        if not nullifier_adventure.bosses_spawned then
            nullifier_adventure.bosses_spawned = true
            
            minetest.chat_send_all("===============================================")
            minetest.chat_send_all("The world trembles... Evil forces are awakening!")
            minetest.chat_send_all("===============================================")
            
            -- Spawn bosses at various locations
            minetest.after(5, function()
                -- Nullifier
                nullifier_adventure.spawn_nullifier_enhanced()
                
                -- Other bosses spawn later
                minetest.after(60, function()
                    -- Grimace
                    minetest.add_entity({x = -450, y = 100, z = -450}, "nullifier_adventure:grimace")
                end)
                
                minetest.after(120, function()
                    -- All and All
                    nullifier_adventure.spawn_all_and_all()
                end)
            end)
        end
    else
        -- Check again in 5 minutes
        minetest.after(300, nullifier_adventure.delayed_boss_spawn)
    end
end

-- Start checking after 5 minutes
minetest.after(300, nullifier_adventure.delayed_boss_spawn)

-- Fix: Make portals require activation instead of auto-spawning
nullifier_adventure.activate_portal = function(pos, portal_type)
    local player_near = false
    local objs = minetest.get_objects_inside_radius(pos, 10)
    
    for _, obj in ipairs(objs) do
        if obj:is_player() then
            player_near = true
            break
        end
    end
    
    if player_near then
        if portal_type == "nether" then
            nullifier_adventure.create_nether_portal(pos)
        elseif portal_type == "end" then
            nullifier_adventure.create_end_portal(pos)
        elseif portal_type == "void" then
            nullifier_adventure.create_void_portal(pos)
        end
    end
end

-- Portal Activation Stones (found in world)
minetest.register_node("nullifier_adventure:portal_stone_nether", {
    description = "Nether Portal Stone",
    tiles = {"default_obsidian.png^default_lava.png"},
    groups = {cracky = 1, level = 3},
    light_source = 10,
    
    on_rightclick = function(pos, node, clicker)
        local name = clicker:get_player_name()
        minetest.chat_send_player(name, "Activating Nether Portal...")
        
        nullifier_adventure.create_nether_portal({x = pos.x, y = pos.y + 1, z = pos.z})
        minetest.set_node(pos, {name = "default:obsidian"})
    end,
})

minetest.register_node("nullifier_adventure:portal_stone_end", {
    description = "End Portal Stone",
    tiles = {"default_obsidian.png^default_mese_crystal.png"},
    groups = {cracky = 1, level = 3},
    light_source = 10,
    
    on_rightclick = function(pos, node, clicker)
        local name = clicker:get_player_name()
        minetest.chat_send_player(name, "Activating End Portal...")
        
        nullifier_adventure.create_end_portal({x = pos.x, y = pos.y + 1, z = pos.z})
        minetest.set_node(pos, {name = "default:obsidian"})
    end,
})

-- Fix: Reduce particle spam for performance
local particle_reduction_factor = 0.3 -- Reduce particles to 30%

local old_add_particlespawner = minetest.add_particlespawner
minetest.add_particlespawner = function(def)
    if def.amount then
        def.amount = math.ceil(def.amount * particle_reduction_factor)
    end
    return old_add_particlespawner(def)
end

-- Fix: Limit mob spawning to prevent lag
local active_mobs = {}

local old_add_entity = minetest.add_entity
minetest.add_entity = function(pos, name, staticdata)
    -- Count active mobs
    if string.find(name, "nullifier_adventure:") then
        local mob_type = name:match("nullifier_adventure:(.+)")
        
        if not active_mobs[mob_type] then
            active_mobs[mob_type] = 0
        end
        
        -- Limit regular mobs
        local mob_limits = {
            zombie = 20,
            skeleton = 20,
            spider = 15,
            creeper = 10,
            bombo = 10,
            octoroc = 10,
            sheekie = 10,
            mini_buzzer = 30,
            evil_snowman_minion = 20,
        }
        
        local limit = mob_limits[mob_type] or 50
        
        if active_mobs[mob_type] >= limit then
            return nil -- Don't spawn
        end
        
        active_mobs[mob_type] = active_mobs[mob_type] + 1
        
        -- Track entity removal
        local obj = old_add_entity(pos, name, staticdata)
        if obj then
            local ent = obj:get_luaentity()
            if ent then
                local old_on_death = ent.on_death
                ent.on_death = function(self, killer)
                    active_mobs[mob_type] = math.max(0, active_mobs[mob_type] - 1)
                    if old_on_death then
                        old_on_death(self, killer)
                    end
                end
                
                local old_on_remove = ent.on_remove
                ent.on_remove = function(self)
                    active_mobs[mob_type] = math.max(0, active_mobs[mob_type] - 1)
                    if old_on_remove then
                        old_on_remove(self)
                    end
                end
            end
        end
        return obj
    end
    
    return old_add_entity(pos, name, staticdata)
end

-- Clean up mob count periodically
minetest.register_globalstep(function(dtime)
    -- Reset counts every 5 minutes to handle any discrepancies
    if math.random(1, 3000) == 1 then
        active_mobs = {}
    end
end)

-- Add crafting recipes for finding items
minetest.register_craft({
    output = "nullifier_adventure:ghost_scanner",
    recipe = {
        {"default:mese_crystal", "default:diamond", "default:mese_crystal"},
        {"default:diamond", "default:obsidian", "default:diamond"},
        {"default:steel_ingot", "default:steel_ingot", "default:steel_ingot"}
    }
})

-- But make the recipe book rare to find
minetest.register_craftitem("nullifier_adventure:ancient_recipe_book", {
    description = "Ancient Recipe Book - Contains lost crafting knowledge",
    inventory_image = "default_book.png^[colorize:#9966FF:100",
    
    on_use = function(itemstack, user, pointed_thing)
        local name = user:get_player_name()
        local formspec = "size[8,8]" ..
            "label[0,0;Ancient Recipe Book]" ..
            "label[0,1;Ghost Scanner Recipe:]" ..
            "label[1,2;Mese - Diamond - Mese]" ..
            "label[1,3;Diamond - Obsidian - Diamond]" ..
            "label[1,4;Steel - Steel - Steel]" ..
            "button_exit[3,7;2,1;close;Close]"
        
        minetest.show_formspec(name, "nullifier_adventure:recipe_book", formspec)
        return itemstack
    end,
})

-- Place recipe books rarely
minetest.register_decoration({
    deco_type = "simple",
    place_on = {"default:stone"},
    sidelen = 16,
    noise_params = {
        offset = 0,
        scale = 0.0001,
        spread = {x = 100, y = 100, z = 100},
        seed = 3462,
        octaves = 3,
        persist = 0.7
    },
    y_min = -31000,
    y_max = -100,
    decoration = "nullifier_adventure:ancient_recipe_book",
})