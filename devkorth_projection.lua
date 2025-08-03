-- Devkorth Projection - Temporary manifestation
minetest.register_entity("nullifier_adventure:devkorth_projection", {
    hp_max = 1,
    physical = false,
    collisionbox = {-0.5, 0, -0.5, 0.5, 2, 0.5},
    visual = "mesh",
    mesh = "character.b3d",
    visual_size = {x = 1.5, y = 1.5},
    textures = {"default_obsidian.png^[colorize:#FF00FF:100^default_mese_block.png^[colorize:#FFFFFF:50"},
    makes_footstep_sound = false,
    glow = 12,
    
    on_activate = function(self, staticdata)
        self.object:set_nametag_attributes({
            text = "DEVKORTH PROJECTION",
            color = "#FF00FF",
        })
        
        -- Self-destruct after 30 seconds
        minetest.after(30, function()
            if self.object:get_pos() then
                self.object:remove()
            end
        end)
    end,
    
    on_step = function(self, dtime)
        local pos = self.object:get_pos()
        
        -- Particle effects
        minetest.add_particlespawner({
            amount = 20,
            time = 0.1,
            minpos = vector.subtract(pos, 1),
            maxpos = vector.add(pos, 1),
            texture = "default_mese_crystal.png^[colorize:#FF00FF:200",
            glow = 12,
        })
        
        -- Float and rotate
        self.object:set_velocity({
            x = math.sin(minetest.get_gametime() * 2) * 3,
            y = math.cos(minetest.get_gametime() * 1.5) * 2,
            z = math.cos(minetest.get_gametime() * 2) * 3
        })
    end,
})