-- Background Music System
local S = minetest.get_translator("nullifier_adventure")

-- Music tracks storage
nullifier_adventure.music_handles = {}

-- Define music zones
local MUSIC_ZONES = {
    battle_arena = {
        pos = {x = 0, y = 100, z = 0},
        radius = 150,
        track = "nullifier_battle_theme",
        volume = 0.7,
        description = "Epic Battle Theme"
    },
    void_dimension = {
        y_min = -30000,
        y_max = -29000,
        track = "void_ambient",
        volume = 0.5,
        description = "Void Dimension Ambience"
    },
    calm_areas = {
        track = "peaceful_exploration",
        volume = 0.3,
        description = "Peaceful Exploration"
    }
}

-- Function to play music for a player
local function play_music(player, zone)
    local name = player:get_player_name()
    
    -- Stop existing music
    if nullifier_adventure.music_handles[name] then
        minetest.sound_stop(nullifier_adventure.music_handles[name])
    end
    
    -- Play new track
    nullifier_adventure.music_handles[name] = minetest.sound_play(zone.track, {
        to_player = name,
        gain = zone.volume,
        loop = true,
    })
end

-- Check player positions and update music
local music_timer = 0
minetest.register_globalstep(function(dtime)
    music_timer = music_timer + dtime
    
    -- Check every 2 seconds
    if music_timer > 2 then
        music_timer = 0
        
        local players = minetest.get_connected_players()
        for _, player in ipairs(players) do
            local pos = player:get_pos()
            local name = player:get_player_name()
            local current_zone = nil
            
            -- Check battle arena
            if vector.distance(pos, MUSIC_ZONES.battle_arena.pos) < MUSIC_ZONES.battle_arena.radius then
                current_zone = MUSIC_ZONES.battle_arena
            -- Check void dimension
            elseif pos.y >= MUSIC_ZONES.void_dimension.y_min and pos.y <= MUSIC_ZONES.void_dimension.y_max then
                current_zone = MUSIC_ZONES.void_dimension
            -- Default calm music
            else
                current_zone = MUSIC_ZONES.calm_areas
            end
            
            -- Update music if zone changed
            if not nullifier_adventure.current_music_zone or 
               nullifier_adventure.current_music_zone[name] ~= current_zone then
                
                nullifier_adventure.current_music_zone = nullifier_adventure.current_music_zone or {}
                nullifier_adventure.current_music_zone[name] = current_zone
                
                -- Note: In actual implementation, you would need real sound files
                -- For now, using placeholder sounds
                local sound_map = {
                    nullifier_battle_theme = "default_break_glass",
                    void_ambient = "default_cool_lava",
                    peaceful_exploration = "default_grass_footstep"
                }
                
                current_zone.track = sound_map[current_zone.track] or "default_grass_footstep"
                play_music(player, current_zone)
            end
        end
    end
end)

-- Stop music when player leaves
minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    if nullifier_adventure.music_handles[name] then
        minetest.sound_stop(nullifier_adventure.music_handles[name])
        nullifier_adventure.music_handles[name] = nil
    end
    if nullifier_adventure.current_music_zone then
        nullifier_adventure.current_music_zone[name] = nil
    end
end)

-- Create custom sound effects
local function create_battle_sounds()
    -- Periodic battle sounds
    local battle_sound_timer = 0
    
    minetest.register_globalstep(function(dtime)
        battle_sound_timer = battle_sound_timer + dtime
        
        if battle_sound_timer > 15 then
            battle_sound_timer = 0
            
            -- Play random battle sounds near the Nullifier
            local all_objects = minetest.get_objects_inside_radius({x = 0, y = 110, z = 0}, 100)
            for _, obj in ipairs(all_objects) do
                local ent = obj:get_luaentity()
                if ent and ent.name == "nullifier_adventure:nullifier_enhanced" then
                    local pos = obj:get_pos()
                    
                    -- Random dramatic sounds
                    local sounds = {
                        "default_dig_metal",
                        "default_break_glass",
                        "default_cool_lava"
                    }
                    
                    minetest.sound_play(sounds[math.random(1, #sounds)], {
                        pos = pos,
                        gain = 1.0,
                        max_hear_distance = 150,
                    })
                    
                    break
                end
            end
        end
    end)
end

create_battle_sounds()

-- Victory fanfare
function nullifier_adventure.play_victory_fanfare()
    local players = minetest.get_connected_players()
    for _, player in ipairs(players) do
        minetest.sound_play("default_place_node_metal", {
            to_player = player:get_player_name(),
            gain = 1.0,
        })
    end
end

-- Danger music intensifier
function nullifier_adventure.intensify_music(player)
    local name = player:get_player_name()
    
    -- Play danger stinger
    minetest.sound_play("default_dig_metal", {
        to_player = name,
        gain = 0.8,
    })
end