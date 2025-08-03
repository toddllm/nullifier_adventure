-- Nullifier Adventure Mod
local modpath = minetest.get_modpath("nullifier_adventure")

-- Global namespace
nullifier_adventure = {}

-- Load emergency teleport first
dofile(modpath .. "/emergency_teleport.lua")
dofile(modpath .. "/teleport_fix.lua")
dofile(modpath .. "/instant_escape.lua")
dofile(modpath .. "/no_privilege_escape.lua")

-- Load components
dofile(modpath .. "/devkorth_npc.lua")
dofile(modpath .. "/nullifier_boss.lua")
dofile(modpath .. "/nullifier_boss_enhanced.lua")
dofile(modpath .. "/null_minions.lua")
dofile(modpath .. "/jetpack.lua")
dofile(modpath .. "/fly_privilege_manager.lua")
dofile(modpath .. "/teleportation_system.lua")
dofile(modpath .. "/lava_mechanics.lua")
dofile(modpath .. "/infinite_liquids.lua")
dofile(modpath .. "/cake_factory.lua")
dofile(modpath .. "/villager_ai_enhanced.lua")
dofile(modpath .. "/arciledeus.lua")
dofile(modpath .. "/arixous.lua")
dofile(modpath .. "/epic_battle.lua")
dofile(modpath .. "/auto_respawn.lua")
dofile(modpath .. "/void_dimension.lua")
dofile(modpath .. "/void_extras.lua")
dofile(modpath .. "/music_system.lua")
dofile(modpath .. "/welcome_system.lua")
dofile(modpath .. "/enhanced_mechanics.lua")
dofile(modpath .. "/explosive_mobs.lua")
dofile(modpath .. "/undead_variants.lua")
dofile(modpath .. "/dimensions_nether_end_underworld.lua")
dofile(modpath .. "/staffs_and_magic.lua")
dofile(modpath .. "/more_mobs.lua")
dofile(modpath .. "/all_and_all.lua")
dofile(modpath .. "/flying_fix.lua")
dofile(modpath .. "/grimace_evil_snowman.lua")
dofile(modpath .. "/unknown_dimension.lua")
dofile(modpath .. "/kitty_mountain.lua")
dofile(modpath .. "/flying_bosses.lua")
dofile(modpath .. "/ghostly_enemy.lua")
dofile(modpath .. "/game_fixes.lua")
dofile(modpath .. "/admin_remote.lua")
dofile(modpath .. "/evolved_creatures.lua")
dofile(modpath .. "/dev_entity.lua")
dofile(modpath .. "/devkorth_behaviors.lua")
dofile(modpath .. "/devkorth_projection.lua")
dofile(modpath .. "/devkorth_ai.lua")

-- Override death messages for Nullifier
local old_die = minetest.registered_entities["__builtin:item"].on_death

minetest.register_on_dieplayer(function(player, reason)
    if reason.type == "punch" and reason.object then
        local puncher = reason.object
        if puncher:get_luaentity() and puncher:get_luaentity().name == "nullifier_adventure:nullifier" then
            minetest.chat_send_all(player:get_player_name() .. " has been made Null by the Nullifier")
            return true
        end
    end
end)

-- Global variables for quest tracking
nullifier_adventure.quests = {}
nullifier_adventure.factory_locations = {}
nullifier_adventure.nullifier_spawned = false
nullifier_adventure.battle_initialized = false

-- Create battle arena function
function create_battle_arena(center_pos)
    local arena_size = 100
    local wall_height = 20
    
    -- Create floor
    for x = -arena_size, arena_size, 5 do
        for z = -arena_size, arena_size, 5 do
            local pos = {
                x = center_pos.x + x,
                y = center_pos.y - 5,
                z = center_pos.z + z
            }
            minetest.set_node(pos, {name = "default:obsidian"})
        end
    end
    
    -- Create walls
    for i = -arena_size, arena_size, 5 do
        for y = 0, wall_height do
            -- North wall
            minetest.set_node({
                x = center_pos.x + i,
                y = center_pos.y + y,
                z = center_pos.z - arena_size
            }, {name = "default:obsidian_glass"})
            
            -- South wall
            minetest.set_node({
                x = center_pos.x + i,
                y = center_pos.y + y,
                z = center_pos.z + arena_size
            }, {name = "default:obsidian_glass"})
            
            -- East wall
            minetest.set_node({
                x = center_pos.x + arena_size,
                y = center_pos.y + y,
                z = center_pos.z + i
            }, {name = "default:obsidian_glass"})
            
            -- West wall
            minetest.set_node({
                x = center_pos.x - arena_size,
                y = center_pos.y + y,
                z = center_pos.z + i
            }, {name = "default:obsidian_glass"})
        end
    end
    
    -- Add lighting
    for x = -arena_size, arena_size, 20 do
        for z = -arena_size, arena_size, 20 do
            minetest.set_node({
                x = center_pos.x + x,
                y = center_pos.y + wall_height - 1,
                z = center_pos.z + z
            }, {name = "default:meselamp"})
        end
    end
end

-- Auto-spawn system
local function initialize_nullifier_battle()
    if not nullifier_adventure.battle_initialized then
        nullifier_adventure.battle_initialized = true
        
        -- Wait a moment for world to load
        minetest.after(5, function()
            -- Spawn at world center
            local spawn_pos = {x = 0, y = 100, z = 0}
            
            -- Create battle arena
            create_battle_arena(spawn_pos)
            
            -- Spawn the Nullifier
            minetest.after(1, function()
                nullifier_adventure.spawn_nullifier_enhanced()
                minetest.chat_send_all("===============================================")
                minetest.chat_send_all("WARNING: THE NULLIFIER HAS AWAKENED!")
                minetest.chat_send_all("The world is under threat!")
                minetest.chat_send_all("===============================================")
            end)
            
            -- Spawn allies
            minetest.after(3, function()
                nullifier_adventure.spawn_arixous()
                nullifier_adventure.spawn_arciledeus()
                minetest.chat_send_all("Arixous and Arciledeus have arrived to help!")
                minetest.chat_send_all("Remember: Keep cake to appease Arciledeus!")
            end)
            
            -- Create void dimension portal
            minetest.after(2, function()
                nullifier_adventure.create_void_portal({x = 20, y = 100, z = 0})
                minetest.chat_send_all("A PORTAL TO THE VOID DIMENSION has opened!")
                minetest.chat_send_all("Enter at your own risk - extreme danger awaits!")
            end)
        end)
    end
end

-- Initialize on first player join  
minetest.register_on_joinplayer(function(player)
    -- Game fixes handles player spawning and items now
end)

-- Battle initialization is now handled by game_fixes.lua with delayed spawning

minetest.log("action", "[Nullifier Adventure] Mod loaded! Nullifier will spawn automatically!")