-- Null Minions Implementation

local S = minetest.get_translator("nullifier_adventure")

-- Null Minion Entity
minetest.register_entity("nullifier_adventure:null_minion", {
    hp_max = 20,
    physical = true,
    collisionbox = {-0.3, 0, -0.3, 0.3, 1.5, 0.3},
    visual = "mesh",
    visual_size = {x = 0.8, y = 0.8},
    mesh = "character.b3d",
    textures = {"null_minion_texture.png"},
    makes_footstep_sound = true,
    view_range = 15,
    walk_velocity = 3,
    run_velocity = 5,
    damage = 3,
    drops = {},
    
    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.object:set_nametag_attributes({
            text = "Null",
            color = "#666666"
        })
        self.state = "walk"
        self.attack = nil
        self.timer = 0
        
        -- Make them slightly transparent
        self.object:set_properties({
            visual_size = {x = 0.8, y = 0.8},
            glow = 5,
        })
    end,
    
    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        
        -- Simple AI - attack nearby players
        local pos = self.object:get_pos()
        local all_objects = minetest.get_objects_inside_radius(pos, 15)
        
        for _, obj in ipairs(all_objects) do
            if obj:is_player() then
                local player_pos = obj:get_pos()
                local dist = vector.distance(pos, player_pos)
                
                if dist < 2 then
                    -- Attack
                    obj:punch(self.object, 1.0, {
                        full_punch_interval = 1.0,
                        damage_groups = {fleshy = self.damage}
                    })
                else
                    -- Move towards player
                    local dir = vector.direction(pos, player_pos)
                    self.object:set_velocity({
                        x = dir.x * self.run_velocity,
                        y = self.object:get_velocity().y,
                        z = dir.z * self.run_velocity
                    })
                end
                break
            end
        end
        
        -- Random movement if no target
        if self.timer > 3 then
            self.timer = 0
            self.object:set_velocity({
                x = math.random(-2, 2),
                y = self.object:get_velocity().y,
                z = math.random(-2, 2)
            })
        end
    end,
    
    on_punch = function(self, puncher)
        -- Nulls explode when killed, turning nearby entities into more Nulls
        local hp = self.object:get_hp()
        if hp <= 0 and puncher and puncher:is_player() then
            local pos = self.object:get_pos()
            
            -- Explosion effect
            minetest.add_particlespawner({
                amount = 50,
                time = 0.1,
                minpos = vector.subtract(pos, 1),
                maxpos = vector.add(pos, 1),
                minvel = {x = -5, y = -5, z = -5},
                maxvel = {x = 5, y = 5, z = 5},
                texture = "default_coal_block.png",
            })
        end
    end,
})

-- Convert killed entities to Nulls
minetest.register_on_dieplayer(function(player, reason)
    if reason.type == "punch" and reason.object then
        local attacker = reason.object:get_luaentity()
        if attacker and (attacker.name == "nullifier_adventure:nullifier" or 
                        attacker.name == "nullifier_adventure:null_minion") then
            -- Spawn a Null where the player died
            local pos = player:get_pos()
            minetest.after(1, function()
                minetest.add_entity(pos, "nullifier_adventure:null_minion")
                minetest.chat_send_all(player:get_player_name() .. " has been turned into a Null!")
            end)
        end
    end
end)