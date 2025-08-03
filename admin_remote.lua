-- Admin Remote - Super Rare Ultimate Control Tool
local S = minetest.get_translator("nullifier_adventure")

-- Admin Remote Tool
minetest.register_tool("nullifier_adventure:admin_remote", {
    description = "Admin Remote - Ultimate Control (Super Rare)",
    inventory_image = "default_mese_block.png^default_obsidian.png^[colorize:#FFD700:150",
    range = 100,
    stack_max = 1,
    
    on_use = function(itemstack, user, pointed_thing)
        local name = user:get_player_name()
        
        -- Show admin control menu
        local formspec = "size[10,12]" ..
            "label[0,0;ADMIN REMOTE CONTROL]" ..
            "button[0,1;5,1;instant_heal;Instant Full Heal]" ..
            "button[5,1;5,1;god_mode;Toggle God Mode]" ..
            "button[0,2;5,1;fly_mode;Toggle Flight]" ..
            "button[5,2;5,1;teleport_spawn;Teleport to Spawn]" ..
            "button[0,3;5,1;clear_mobs;Clear All Mobs]" ..
            "button[5,3;5,1;spawn_boss;Spawn Random Boss]" ..
            "button[0,4;5,1;time_control;Control Time]" ..
            "button[5,4;5,1;weather_control;Control Weather]" ..
            "button[0,5;5,1;give_items;Give Rare Items]" ..
            "button[5,5;5,1;build_mode;Instant Build Mode]" ..
            "button[0,6;5,1;nuke_area;Nuke Area]" ..
            "button[5,6;5,1;freeze_all;Freeze All Enemies]" ..
            "button[0,7;5,1;summon_army;Summon Ally Army]" ..
            "button[5,7;5,1;dimension_jump;Jump Dimensions]" ..
            "button[0,8;5,1;max_stats;Max All Stats]" ..
            "button[5,8;5,1;world_edit;World Edit Mode]" ..
            "button[0,9;5,1;invisible;Toggle Invisibility]" ..
            "button[5,9;5,1;speed_boost;Super Speed]" ..
            "button[0,10;5,1;creative_mode;Toggle Creative]" ..
            "button[5,10;5,1;admin_announce;Server Announcement]" ..
            "button[2,11;6,1;close;Close Remote]"
            
        minetest.show_formspec(name, "nullifier_adventure:admin_remote", formspec)
        
        -- Glowing effect when used
        minetest.add_particlespawner({
            amount = 50,
            time = 1,
            minpos = user:get_pos(),
            maxpos = user:get_pos(),
            minvel = {x = -5, y = -5, z = -5},
            maxvel = {x = 5, y = 5, z = 5},
            texture = "default_mese_crystal.png^[colorize:#FFD700:200",
            glow = 14,
        })
        
        return itemstack
    end,
    
    on_place = function(itemstack, placer, pointed_thing)
        if pointed_thing.type == "node" then
            local pos = pointed_thing.above
            local name = placer:get_player_name()
            
            -- Right-click functionality - instant TNT
            tnt.boom(pos, {radius = 10, damage_radius = 20})
            minetest.chat_send_player(name, "Admin Remote: Tactical nuke deployed!")
        end
        return itemstack
    end,
    
    on_secondary_use = function(itemstack, user, pointed_thing)
        local name = user:get_player_name()
        
        -- Secondary use - spawn protection dome
        local pos = user:get_pos()
        
        for x = -10, 10 do
            for y = -5, 10 do
                for z = -10, 10 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local dist = vector.distance(pos, p)
                    
                    -- Create sphere
                    if dist > 9 and dist < 11 then
                        minetest.set_node(p, {name = "default:obsidian_glass"})
                    end
                end
            end
        end
        
        minetest.chat_send_player(name, "Admin Remote: Protection dome created!")
        return itemstack
    end,
})

-- Handle formspec submissions
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "nullifier_adventure:admin_remote" then
        return
    end
    
    local name = player:get_player_name()
    local pos = player:get_pos()
    
    -- Check if player has admin remote
    local inv = player:get_inventory()
    if not inv:contains_item("main", "nullifier_adventure:admin_remote") then
        minetest.chat_send_player(name, "You need the Admin Remote to use these commands!")
        return
    end
    
    if fields.instant_heal then
        player:set_hp(player:get_properties().hp_max)
        minetest.chat_send_player(name, "Admin Remote: Full health restored!")
        
    elseif fields.god_mode then
        local meta = player:get_meta()
        local god_mode = meta:get_int("god_mode") == 1
        
        if god_mode then
            player:set_armor_groups({fleshy = 100})
            meta:set_int("god_mode", 0)
            minetest.chat_send_player(name, "Admin Remote: God mode DISABLED")
        else
            player:set_armor_groups({fleshy = 0})
            meta:set_int("god_mode", 1)
            minetest.chat_send_player(name, "Admin Remote: God mode ENABLED")
        end
        
    elseif fields.fly_mode then
        local privs = minetest.get_player_privs(name)
        privs.fly = not privs.fly
        minetest.set_player_privs(name, privs)
        
        if privs.fly then
            minetest.chat_send_player(name, "Admin Remote: Flight ENABLED")
        else
            minetest.chat_send_player(name, "Admin Remote: Flight DISABLED")
        end
        
    elseif fields.teleport_spawn then
        player:set_pos({x = 0, y = 100, z = 0})
        minetest.chat_send_player(name, "Admin Remote: Teleported to spawn!")
        
    elseif fields.clear_mobs then
        local cleared = 0
        for _, obj in ipairs(minetest.get_objects_inside_radius(pos, 200)) do
            local ent = obj:get_luaentity()
            if ent and not obj:is_player() then
                obj:remove()
                cleared = cleared + 1
            end
        end
        minetest.chat_send_player(name, "Admin Remote: Cleared " .. cleared .. " mobs!")
        
    elseif fields.spawn_boss then
        local bosses = {
            "nullifier_adventure:nullifier_enhanced",
            "nullifier_adventure:all_and_all",
            "nullifier_adventure:grimace",
            "nullifier_adventure:light_flyer",
            "nullifier_adventure:hyper_buzzer",
            "nullifier_adventure:robot_hornet"
        }
        
        local boss_pos = {
            x = pos.x + math.random(-20, 20),
            y = pos.y + 5,
            z = pos.z + math.random(-20, 20)
        }
        
        local boss = bosses[math.random(1, #bosses)]
        minetest.add_entity(boss_pos, boss)
        minetest.chat_send_player(name, "Admin Remote: Boss spawned!")
        
    elseif fields.time_control then
        -- Show time control submenu
        local time_formspec = "size[6,4]" ..
            "label[0,0;Time Control]" ..
            "button[0,1;3,1;time_day;Set Day]" ..
            "button[3,1;3,1;time_night;Set Night]" ..
            "button[0,2;3,1;time_fast;Fast Time]" ..
            "button[3,2;3,1;time_normal;Normal Time]" ..
            "button[1.5,3;3,1;time_close;Close]"
            
        minetest.show_formspec(name, "nullifier_adventure:time_control", time_formspec)
        
    elseif fields.weather_control then
        -- Toggle storm effects
        minetest.chat_send_all("Admin Remote: WEATHER MANIPULATION DETECTED!")
        
        -- Lightning storm
        for i = 1, 20 do
            minetest.after(i * 0.5, function()
                local strike_pos = {
                    x = pos.x + math.random(-50, 50),
                    y = pos.y,
                    z = pos.z + math.random(-50, 50)
                }
                
                minetest.add_particlespawner({
                    amount = 100,
                    time = 0.2,
                    minpos = {x = strike_pos.x, y = strike_pos.y + 50, z = strike_pos.z},
                    maxpos = strike_pos,
                    texture = "default_mese_crystal.png",
                    glow = 14,
                })
            end)
        end
        
    elseif fields.give_items then
        local items = {
            "default:diamondblock 10",
            "default:mese 20",
            "nullifier_adventure:void_essence 50",
            "nullifier_adventure:fire_staff",
            "nullifier_adventure:void_staff",
            "default:sword_diamond",
            "3d_armor:chestplate_diamond",
            "3d_armor:helmet_diamond",
            "3d_armor:leggings_diamond",
            "3d_armor:boots_diamond"
        }
        
        for _, item in ipairs(items) do
            inv:add_item("main", item)
        end
        
        minetest.chat_send_player(name, "Admin Remote: Rare items granted!")
        
    elseif fields.build_mode then
        -- Instant build sphere
        local radius = 10
        local node_name = "default:diamondblock"
        
        for x = -radius, radius do
            for y = -radius, radius do
                for z = -radius, radius do
                    if x*x + y*y + z*z <= radius*radius then
                        local p = {x = pos.x + x, y = pos.y + y + 10, z = pos.z + z}
                        minetest.set_node(p, {name = node_name})
                    end
                end
            end
        end
        
        minetest.chat_send_player(name, "Admin Remote: Instant structure built!")
        
    elseif fields.nuke_area then
        -- Super explosion
        tnt.boom(pos, {radius = 30, damage_radius = 50})
        minetest.chat_send_player(name, "Admin Remote: AREA NUKED!")
        
    elseif fields.freeze_all then
        -- Freeze all enemies
        for _, obj in ipairs(minetest.get_objects_inside_radius(pos, 100)) do
            local ent = obj:get_luaentity()
            if ent and not obj:is_player() then
                obj:set_velocity({x = 0, y = 0, z = 0})
                obj:set_acceleration({x = 0, y = 0, z = 0})
                
                -- Turn to ice
                minetest.add_particlespawner({
                    amount = 30,
                    time = 5,
                    minpos = obj:get_pos(),
                    maxpos = obj:get_pos(),
                    texture = "default_ice.png",
                    attached = obj,
                })
            end
        end
        
        minetest.chat_send_player(name, "Admin Remote: All enemies frozen!")
        
    elseif fields.summon_army then
        -- Summon friendly mobs
        for i = 1, 10 do
            local ally_pos = {
                x = pos.x + math.random(-10, 10),
                y = pos.y + 1,
                z = pos.z + math.random(-10, 10)
            }
            
            local ally = minetest.add_entity(ally_pos, "nullifier_adventure:friendly_knight")
            if ally then
                local ent = ally:get_luaentity()
                if ent then
                    ent.owner = name
                end
            end
        end
        
        minetest.chat_send_player(name, "Admin Remote: Ally army summoned!")
        
    elseif fields.dimension_jump then
        -- Random dimension teleport
        local dimensions = {
            {x = 0, y = -5000, z = 0, name = "Nether"},
            {x = 0, y = -15000, z = 0, name = "End"},
            {x = 0, y = -25000, z = 0, name = "Underworld"},
            {x = 0, y = -35000, z = 0, name = "Void"},
            {x = 0, y = -40000, z = 0, name = "Unknown"}
        }
        
        local dim = dimensions[math.random(1, #dimensions)]
        player:set_pos(dim)
        minetest.chat_send_player(name, "Admin Remote: Warped to " .. dim.name .. "!")
        
    elseif fields.max_stats then
        -- Max out player stats
        player:set_physics_override({
            speed = 5.0,
            jump = 3.0,
            gravity = 0.5,
        })
        
        player:set_properties({
            hp_max = 1000,
        })
        player:set_hp(1000)
        
        minetest.chat_send_player(name, "Admin Remote: Stats MAXED!")
        
    elseif fields.world_edit then
        -- Give world edit wand
        inv:add_item("main", "worldedit:wand")
        
        local privs = minetest.get_player_privs(name)
        privs.worldedit = true
        minetest.set_player_privs(name, privs)
        
        minetest.chat_send_player(name, "Admin Remote: WorldEdit access granted!")
        
    elseif fields.invisible then
        local meta = player:get_meta()
        local invisible = meta:get_int("invisible") == 1
        
        if invisible then
            player:set_properties({
                visual_size = {x = 1, y = 1},
                visual = "mesh",
            })
            meta:set_int("invisible", 0)
            minetest.chat_send_player(name, "Admin Remote: Invisibility OFF")
        else
            player:set_properties({
                visual_size = {x = 0, y = 0},
            })
            meta:set_int("invisible", 1)
            minetest.chat_send_player(name, "Admin Remote: Invisibility ON")
        end
        
    elseif fields.speed_boost then
        player:set_physics_override({
            speed = 10.0,
        })
        
        minetest.chat_send_player(name, "Admin Remote: SUPER SPEED activated!")
        
        -- Auto-disable after 30 seconds
        minetest.after(30, function()
            if player then
                player:set_physics_override({
                    speed = 1.0,
                })
                minetest.chat_send_player(name, "Admin Remote: Speed returned to normal")
            end
        end)
        
    elseif fields.creative_mode then
        local privs = minetest.get_player_privs(name)
        privs.creative = not privs.creative
        minetest.set_player_privs(name, privs)
        
        if privs.creative then
            minetest.chat_send_player(name, "Admin Remote: Creative mode ON")
        else
            minetest.chat_send_player(name, "Admin Remote: Creative mode OFF")
        end
        
    elseif fields.admin_announce then
        -- Show announcement form
        local announce_formspec = "size[8,3]" ..
            "field[0.5,0.5;7,1;message;Server Message;ADMIN ANNOUNCEMENT]" ..
            "button[2,2;4,1;send;Send to All]"
            
        minetest.show_formspec(name, "nullifier_adventure:admin_announce", announce_formspec)
    end
end)

-- Handle time control submenu
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname == "nullifier_adventure:time_control" then
        local name = player:get_player_name()
        
        if fields.time_day then
            minetest.set_timeofday(0.5)
            minetest.chat_send_player(name, "Admin Remote: Time set to day")
        elseif fields.time_night then
            minetest.set_timeofday(0)
            minetest.chat_send_player(name, "Admin Remote: Time set to night")
        elseif fields.time_fast then
            minetest.settings:set("time_speed", 1000)
            minetest.chat_send_player(name, "Admin Remote: Time speed increased!")
        elseif fields.time_normal then
            minetest.settings:set("time_speed", 72)
            minetest.chat_send_player(name, "Admin Remote: Time speed normal")
        end
    elseif formname == "nullifier_adventure:admin_announce" then
        if fields.send and fields.message then
            minetest.chat_send_all("===============================================")
            minetest.chat_send_all("ADMIN ANNOUNCEMENT: " .. fields.message)
            minetest.chat_send_all("===============================================")
        end
    end
end)

-- Friendly Knight entity (summoned by admin remote)
minetest.register_entity("nullifier_adventure:friendly_knight", {
    hp_max = 200,
    physical = true,
    collisionbox = {-0.5, 0, -0.5, 0.5, 2, 0.5},
    visual = "mesh",
    mesh = "character.b3d",
    textures = {"default_steel_block.png"},
    makes_footstep_sound = true,
    walk_velocity = 4,
    run_velocity = 8,
    damage = 20,
    armor = 50,
    owner = nil,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 50})
        self.object:set_nametag_attributes({
            text = "Friendly Knight",
            color = "#00FF00"
        })
    end,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Attack hostile mobs
        local objs = minetest.get_objects_inside_radius(pos, 20)
        for _, obj in ipairs(objs) do
            local ent = obj:get_luaentity()
            if ent and string.find(ent.name, "nullifier_adventure:") and 
               not string.find(ent.name, "friendly") then
                -- Attack enemy
                local enemy_pos = obj:get_pos()
                local dir = vector.direction(pos, enemy_pos)
                
                self.object:set_velocity({
                    x = dir.x * self.run_velocity,
                    y = self.object:get_velocity().y,
                    z = dir.z * self.run_velocity
                })
                
                if vector.distance(pos, enemy_pos) < 2 then
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                end
                break
            end
        end
    end,
})

-- Make admin remote EXTREMELY rare in chests
minetest.register_lbm({
    label = "Place admin remote in special chests",
    name = "nullifier_adventure:place_admin_remote",
    nodenames = {"default:chest"},
    run_at_every_load = false,
    action = function(pos, node)
        -- Only in extremely deep locations
        if pos.y > -500 then return end
        
        -- Super rare chance (0.1%)
        if math.random(1, 1000) == 1 then
            local meta = minetest.get_meta(pos)
            local inv = meta:get_inventory()
            
            if inv and not inv:contains_item("main", "nullifier_adventure:admin_remote") then
                inv:add_item("main", "nullifier_adventure:admin_remote")
                
                -- Make the chest glow golden
                minetest.add_particlespawner({
                    amount = 100,
                    time = 0,
                    minpos = vector.subtract(pos, 1),
                    maxpos = vector.add(pos, 1),
                    texture = "default_mese_crystal.png^[colorize:#FFD700:200",
                    glow = 14,
                })
                
                -- Special chest marker
                minetest.set_node({x = pos.x, y = pos.y + 1, z = pos.z}, 
                    {name = "default:meselamp"})
            end
        end
    end,
})

-- Admin Remote shrine (ultra rare structure)
minetest.register_decoration({
    deco_type = "schematic",
    place_on = {"default:stone"},
    sidelen = 80,
    noise_params = {
        offset = 0.00001,
        scale = 0.00001,
        spread = {x = 10000, y = 10000, z = 10000},
        seed = 42424,
        octaves = 1,
        persist = 0.0
    },
    y_min = -31000,
    y_max = -1000,
    schematic = {
        size = {x = 5, y = 5, z = 5},
        data = {
            -- Layer 1
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            
            {name = "default:goldblock"},
            {name = "default:diamondblock"},
            {name = "default:diamondblock"},
            {name = "default:diamondblock"},
            {name = "default:goldblock"},
            
            {name = "default:goldblock"},
            {name = "default:diamondblock"},
            {name = "default:mese"},
            {name = "default:diamondblock"},
            {name = "default:goldblock"},
            
            {name = "default:goldblock"},
            {name = "default:diamondblock"},
            {name = "default:diamondblock"},
            {name = "default:diamondblock"},
            {name = "default:goldblock"},
            
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            {name = "default:goldblock"},
            {name = "default:goldblock"},
        },
    },
    replacements = {},
    flags = "place_center_x, place_center_z",
    rotation = "random",
})

-- Spawn admin remote on shrine
minetest.register_abm({
    label = "Admin remote shrine spawn",
    nodenames = {"default:mese"},
    neighbors = {"default:diamondblock", "default:goldblock"},
    interval = 10,
    chance = 1,
    action = function(pos, node)
        -- Check if this is a shrine
        local gold_count = 0
        local diamond_count = 0
        
        for x = -3, 3 do
            for y = -3, 3 do
                for z = -3, 3 do
                    local p = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    local n = minetest.get_node(p)
                    if n.name == "default:goldblock" then
                        gold_count = gold_count + 1
                    elseif n.name == "default:diamondblock" then
                        diamond_count = diamond_count + 1
                    end
                end
            end
        end
        
        -- If this looks like a shrine
        if gold_count >= 10 and diamond_count >= 5 then
            local above = {x = pos.x, y = pos.y + 1, z = pos.z}
            if minetest.get_node(above).name == "air" then
                -- Place admin remote
                minetest.set_node(above, {name = "air"})
                local obj = minetest.add_item(above, "nullifier_adventure:admin_remote")
                if obj then
                    -- Make it float and glow
                    obj:set_acceleration({x = 0, y = 0, z = 0})
                    obj:set_velocity({x = 0, y = 0, z = 0})
                    
                    -- Golden particles
                    minetest.add_particlespawner({
                        amount = 50,
                        time = 0,
                        minpos = above,
                        maxpos = above,
                        texture = "default_mese_crystal.png^[colorize:#FFD700:255",
                        glow = 14,
                    })
                end
            end
        end
    end,
})