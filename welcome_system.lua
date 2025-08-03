-- Welcome and Tutorial System
local S = minetest.get_translator("nullifier_adventure")

-- Welcome new players with full information
minetest.register_on_newplayer(function(player)
    local name = player:get_player_name()
    
    -- Epic welcome sequence
    minetest.after(1, function()
        minetest.chat_send_player(name, "===============================================")
        minetest.chat_send_player(name, "WELCOME TO THE NULLIFIER ADVENTURE!")
        minetest.chat_send_player(name, "===============================================")
    end)
    
    minetest.after(3, function()
        minetest.chat_send_player(name, "THE WORLD IS UNDER ATTACK!")
        minetest.chat_send_player(name, "The NULLIFIER threatens all existence!")
    end)
    
    minetest.after(5, function()
        minetest.chat_send_player(name, "YOUR OBJECTIVES:")
        minetest.chat_send_player(name, "1. Destroy 10 Command Blocks to make Nullifier vulnerable")
        minetest.chat_send_player(name, "2. Work with Arixous (shapeshifter) and Arciledeus (speed demon)")
        minetest.chat_send_player(name, "3. KEEP CAKE IN YOUR INVENTORY or Arciledeus will attack!")
    end)
    
    minetest.after(7, function()
        minetest.chat_send_player(name, "DANGEROUS VOID DIMENSION:")
        minetest.chat_send_player(name, "- Purple portal to the right of spawn")
        minetest.chat_send_player(name, "- Extreme danger but powerful rewards")
        minetest.chat_send_player(name, "- Void Titans and storms await!")
    end)
    
    minetest.after(9, function()
        minetest.chat_send_player(name, "TIPS:")
        minetest.chat_send_player(name, "- Music changes based on your location")
        minetest.chat_send_player(name, "- The Nullifier respawns if defeated")
        minetest.chat_send_player(name, "- Void corruption spreads - be careful!")
        minetest.chat_send_player(name, "Good luck, hero!")
    end)
    
    -- Give starter kit
    local inv = player:get_inventory()
    inv:add_item("main", "default:sword_diamond")
    inv:add_item("main", "default:pick_diamond")
    inv:add_item("main", "farming:bread 10") -- Cake for Arciledeus
    inv:add_item("main", "default:apple 20")
    inv:add_item("main", "default:torch 50")
    inv:add_item("main", "default:obsidian 20") -- Building blocks
end)

-- Periodic tips
local tip_timer = 0
local tips = {
    "Remember: Keep cake in your inventory to avoid Arciledeus attacks!",
    "The Void Dimension portal is to the right of spawn - enter if you dare!",
    "Destroy all 10 Command Blocks to make the Nullifier vulnerable!",
    "Arixous changes forms based on threat level - Equine heals, Draconic protects, Mechanical attacks!",
    "Void Titans drop Void Essence - valuable crafting material!",
    "Music changes based on your location - battle, void, or peaceful zones!",
    "The Nullifier summons Endermen - watch out for teleporting enemies!",
    "Void corruption spreads to nearby blocks - don't let it reach spawn!",
    "Work together - the Nullifier is too powerful for one player alone!",
    "Ghost dog brains from Arciledeus can infect players - stay alert!"
}

minetest.register_globalstep(function(dtime)
    tip_timer = tip_timer + dtime
    
    -- Show tip every 3 minutes
    if tip_timer > 180 then
        tip_timer = 0
        
        local tip = tips[math.random(1, #tips)]
        minetest.chat_send_all("[TIP] " .. tip)
    end
end)

-- HUD indicators
minetest.register_on_joinplayer(function(player)
    -- Add HUD elements
    player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.5, y = 0.95},
        text = "NULLIFIER BATTLE ACTIVE",
        number = 0xFF0000,
        alignment = {x = 0, y = 0},
        scale = {x = 100, y = 100},
    })
    
    -- Command blocks remaining indicator
    local remaining = 10 - (nullifier_adventure.command_blocks_destroyed or 0)
    player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.5, y = 0.92},
        text = "Command Blocks Remaining: " .. remaining,
        number = 0xFFFF00,
        alignment = {x = 0, y = 0},
        scale = {x = 100, y = 100},
    })
end)

-- Death messages
minetest.register_on_dieplayer(function(player, reason)
    local name = player:get_player_name()
    
    if reason.type == "punch" and reason.object then
        local puncher = reason.object
        local ent = puncher:get_luaentity()
        
        if ent then
            if ent.name == "nullifier_adventure:void_wraith" then
                minetest.chat_send_all(name .. " was consumed by the void!")
            elseif ent.name == "nullifier_adventure:void_titan" then
                minetest.chat_send_all(name .. " was crushed by a Void Titan!")
            elseif ent.name == "nullifier_adventure:nullifier_enderman" then
                minetest.chat_send_all(name .. " was teleported to death by an Enderman!")
            elseif ent.name == "nullifier_adventure:arciledeus" then
                minetest.chat_send_all(name .. " forgot to bring cake and paid the price!")
            end
        end
    elseif reason.type == "node_damage" then
        local pos = player:get_pos()
        local node = minetest.get_node(pos)
        
        if node.name == "nullifier_adventure:void_stone_corrupted" then
            minetest.chat_send_all(name .. " was corrupted by the void!")
        elseif node.name == "nullifier_adventure:null_block" then
            minetest.chat_send_all(name .. " was nullified!")
        end
    end
end)