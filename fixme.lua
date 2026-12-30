local LIMITE = 4913 --Altere se quiser mudar o limite, custa gpu, overflow!...
local ANTIGO = "iluminint:lampada_mese"
local NOVO = "air"
local RANGEMAX = 8 --Altere se quiser mudar o limite, custa gpu, overflow!...

minetest.register_chatcommand("fixme", {
    description = "Remove lanterns of mese around of the player. " .. "\nDefault max value in range is 8, but it can be changed.",
    params = "Radius limit (2 to 8...)",

    func = function(name, param)

        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Player not found"
        end

        local raio = tonumber(param)

if not raio then
raio = 4 
end
        if not raio or raio < 2 or raio > RANGEMAX or
           raio ~= math.floor(raio) then
            return false, "Enter an integer between 2 to 8..."
        end

        local origem = vector.round(player:get_pos())

        local volume = (raio * 2 + 1) ^ 3

        if volume > LIMITE then
            return false, "Very large region selected"
        end

        local substituidos = 0

        for x = -raio, raio do
            for y = -raio, raio do
                for z = -raio, raio do

                    local pos = {
                        x = origem.x + x,
                        y = origem.y + y,
                        z = origem.z + z
                    }

                    local node = minetest.get_node_or_nil(pos)

                    if node and node.name == ANTIGO and
                       not minetest.is_protected(pos, name) then

                        minetest.set_node(pos, {name = NOVO})
                        substituidos = substituidos + 1

                    end
                end
            end
        end

        return true, "Removed lanterns: " .. substituidos
    end
})
