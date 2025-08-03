-- Devkorth NPC Implementation

local S = minetest.get_translator("nullifier_adventure")

-- Devkorth NPC entity
minetest.register_entity("nullifier_adventure:devkorth_npc", {
    hp_max = 100,
    physical = true,
    collisionbox = {-0.35, 0, -0.35, 0.35, 1.8, 0.35},
    visual = "mesh",
    visual_size = {x = 1, y = 1},
    mesh = "character.b3d",
    textures = {"character.png"},
    makes_footstep_sound = true,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({immortal = 1})
        self.object:set_nametag_attributes({
            text = "Devkorth",
            color = "#00FF00"
        })
    end,
    
    on_rightclick = function(self, clicker)
        if not clicker or not clicker:is_player() then
            return
        end
        
        local player_name = clicker:get_player_name()
        local quest_data = nullifier_adventure.quests[player_name] or {}
        
        -- Check quest progress
        if quest_data.jetpack_received then
            minetest.chat_send_player(player_name, "<Devkorth> You already have the jetpack! Now go defeat the Nullifier!")
        elseif quest_data.factory_complete then
            -- Give jetpack
            local inv = clicker:get_inventory()
            if inv:room_for_item("main", "nullifier_adventure:jetpack") then
                inv:add_item("main", "nullifier_adventure:jetpack")
                quest_data.jetpack_received = true
                nullifier_adventure.quests[player_name] = quest_data
                minetest.chat_send_player(player_name, "<Devkorth> Excellent work! Here's your jetpack. Use it wisely to defeat the Nullifier!")
                
                -- Spawn Nullifier when first player gets jetpack
                if not nullifier_adventure.nullifier_spawned then
                    nullifier_adventure.spawn_nullifier()
                    minetest.chat_send_all("WARNING: The Nullifier has awakened! Prepare for battle!")
                end
            else
                minetest.chat_send_player(player_name, "<Devkorth> Your inventory is full! Make room for the jetpack.")
            end
        elseif quest_data.quest_started then
            minetest.chat_send_player(player_name, "<Devkorth> Have you built the cake factory and protected the villagers yet?")
            minetest.chat_send_player(player_name, "<Devkorth> Remember: Build a cake factory, get villagers to work there, and protect them!")
        else
            -- Start quest
            quest_data.quest_started = true
            nullifier_adventure.quests[player_name] = quest_data
            
            minetest.chat_send_player(player_name, "<Devkorth> Hello! I need your help building a cake factory!")
            minetest.chat_send_player(player_name, "<Devkorth> Build a factory with furnaces and chests, get villagers to work there,")
            minetest.chat_send_player(player_name, "<Devkorth> and protect them from dangers. Complete this and I'll give you a special jetpack!")
            
            -- Give starter items
            local inv = clicker:get_inventory()
            inv:add_item("main", "default:chest 5")
            inv:add_item("main", "default:furnace 5")
            inv:add_item("main", "nullifier_adventure:villager_spawn_egg 3")
            
            minetest.chat_send_player(player_name, "<Devkorth> Here are some items to get started!")
        end
    end,
    
    on_punch = function(self, puncher)
        if puncher and puncher:is_player() then
            minetest.chat_send_player(puncher:get_player_name(), "<Devkorth> Hey! Don't punch me! Talk to me instead (right-click)!")
        end
    end,
})

-- Spawn Devkorth NPC command
minetest.register_chatcommand("spawn_devkorth", {
    params = "",
    description = "Spawn Devkorth NPC at your location",
    privs = {server = true},
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if player then
            local pos = player:get_pos()
            pos.y = pos.y + 1
            minetest.add_entity(pos, "nullifier_adventure:devkorth_npc")
            return true, "Devkorth NPC spawned!"
        end
        return false, "Unable to spawn Devkorth NPC"
    end,
})