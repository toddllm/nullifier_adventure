-- Cake Factory and Villager System

local S = minetest.get_translator("nullifier_adventure")

-- Villager Entity
minetest.register_entity("nullifier_adventure:villager", {
    hp_max = 20,
    physical = true,
    collisionbox = {-0.35, 0, -0.35, 0.35, 1.8, 0.35},
    visual = "mesh",
    visual_size = {x = 1, y = 1},
    mesh = "character.b3d",
    textures = {"villager_texture.png"},
    makes_footstep_sound = true,
    
    -- Villager properties
    working = false,
    work_timer = 0,
    factory_pos = nil,
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.object:set_nametag_attributes({
            text = "Villager",
            color = "#8B4513"
        })
        self.state = "stand"
        self.timer = 0
    end,
    
    on_rightclick = function(self, clicker)
        if not clicker or not clicker:is_player() then
            return
        end
        
        local player_name = clicker:get_player_name()
        
        if self.working then
            minetest.chat_send_player(player_name, "Villager: I'm working at the cake factory!")
        else
            minetest.chat_send_player(player_name, "Villager: I need a cake factory to work at! (Place furnace and chest nearby)")
            
            -- Check for nearby factory
            local pos = self.object:get_pos()
            local factory_found = false
            
            for x = -10, 10 do
                for y = -3, 3 do
                    for z = -10, 10 do
                        local check_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                        local node = minetest.get_node(check_pos)
                        
                        if node.name == "default:furnace" or node.name == "default:furnace_active" then
                            -- Check for chest nearby
                            local chest_found = minetest.find_node_near(check_pos, 3, {"default:chest"})
                            if chest_found then
                                self.working = true
                                self.factory_pos = check_pos
                                minetest.chat_send_player(player_name, "Villager: Great! I'll start working at this cake factory!")
                                factory_found = true
                                break
                            end
                        end
                    end
                    if factory_found then break end
                end
                if factory_found then break end
            end
        end
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        if self.working and self.factory_pos then
            self.work_timer = self.work_timer + dtime
            
            -- Move between furnace and chest
            if self.timer > 2 then
                self.timer = 0
                local pos = self.object:get_pos()
                local target = self.factory_pos
                
                -- Simple pathfinding
                local dir = vector.direction(pos, target)
                self.object:set_velocity({x = dir.x * 2, y = 0, z = dir.z * 2})
                
                -- Produce cake occasionally
                if self.work_timer > 30 then
                    self.work_timer = 0
                    local meta = minetest.get_meta(self.factory_pos)
                    local inv = meta:get_inventory()
                    if inv and inv:room_for_item("dst", "farming:bread") then
                        inv:add_item("dst", "farming:bread") -- Using bread as cake substitute
                        
                        -- Notify nearby players
                        local objects = minetest.get_objects_inside_radius(pos, 20)
                        for _, obj in ipairs(objects) do
                            if obj:is_player() then
                                local name = obj:get_player_name()
                                local quest = nullifier_adventure.quests[name]
                                if quest and quest.quest_started and not quest.factory_complete then
                                    quest.work_time = (quest.work_time or 0) + 1
                                    
                                    -- Complete quest after villagers work for a while
                                    if quest.work_time >= 5 then
                                        quest.factory_complete = true
                                        nullifier_adventure.quests[name] = quest
                                        minetest.chat_send_player(name, "Quest Complete! Return to Devkorth for your reward!")
                                    end
                                end
                            end
                        end
                    end
                end
            end
        else
            -- Wander around
            if self.timer > 3 then
                self.timer = 0
                self.object:set_velocity({
                    x = math.random(-1, 1),
                    y = 0,
                    z = math.random(-1, 1)
                })
            end
        end
    end,
    
    on_punch = function(self, puncher)
        if puncher and puncher:is_player() then
            minetest.chat_send_player(puncher:get_player_name(), "Villager: Ouch! Please don't hurt me!")
            
            -- Run away
            local pos = self.object:get_pos()
            local puncher_pos = puncher:get_pos()
            local dir = vector.direction(puncher_pos, pos)
            self.object:set_velocity({x = dir.x * 5, y = 2, z = dir.z * 5})
        end
    end,
})

-- Villager Spawn Egg
minetest.register_craftitem("nullifier_adventure:villager_spawn_egg", {
    description = "Villager Spawn Egg",
    inventory_image = "default_stone.png",
    on_use = function(itemstack, user, pointed_thing)
        if pointed_thing.type == "node" then
            local pos = pointed_thing.above
            pos.y = pos.y + 0.5
            minetest.add_entity(pos, "nullifier_adventure:villager")
            itemstack:take_item()
            return itemstack
        end
    end,
})

-- Cake (using farming bread as substitute if farming mod not available)
if not minetest.registered_items["farming:bread"] then
    minetest.register_craftitem("nullifier_adventure:cake", {
        description = "Cake",
        inventory_image = "default_sand.png",
    })
end