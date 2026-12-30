-- CONFIGURACAO
local HABILITADO = true
local INTERVALO = 120
local ALTURA = 4
local LAMPADA = "iluminint:lampada_mese"

-- ESTADO
local ativo = false
local jogador_ativo = nil
local lampada_pos = nil
local ciclo_id = 0

-- REGISTRAR LAMPADA DE MESE
minetest.register_node(LAMPADA, {
    description = "Lampada de Mese",
    drawtype = "normal",
    tiles = {"default_mese_block.png"},
    paramtype = "light",
    sunlight_propagates = true,
    light_source = 14,
    walkable = false,
    pointable = false,
    diggable = false,
    buildable_to = true,
    groups = {
        not_in_creative_inventory = 1
    },
    drop = "",
})

-- REMOVER LAMPADA
local function remover_lampada()
    if not lampada_pos then return end
    minetest.load_area(lampada_pos)
    if minetest.get_node(lampada_pos).name == LAMPADA then
        minetest.remove_node(lampada_pos)
    end
    lampada_pos = nil
end

-- EXECUTAR CICLO
local function executar_ciclo(id)
    if not ativo or id ~= ciclo_id then return end

    local player = minetest.get_player_by_name(jogador_ativo)
    if player then
        local pos = player:get_pos()
        local destino = vector.round(
            {x = pos.x, y = pos.y + ALTURA, z = pos.z})
        local node = minetest.get_node_or_nil(destino)

        if node and node.name == "air"
        and not minetest.is_protected(destino, jogador_ativo) then
            lampada_pos = destino
            minetest.set_node(destino, {name = LAMPADA})
        end
    end

    minetest.after(INTERVALO, function()
        if id ~= ciclo_id then return end
        remover_lampada()
        if ativo then executar_ciclo(id) end
    end)
end

-- ATIVAR
minetest.register_chatcommand("ilumi", {
    description = "Turn on lantern system",
    params = "",
    func = function(name)
        if not HABILITADO then
            return false, "System disabled"
        end

        if ativo then
            return false, "System is already active"
        end

        ativo = true
        jogador_ativo = name
        ciclo_id = ciclo_id + 1
        executar_ciclo(ciclo_id)

        return true, "Lantern enabled"
    end
})

-- DESATIVAR
minetest.register_chatcommand("notilumi", {
    description = "Turn off lantern system",
    params = "",
    func = function()
        ativo = false
        ciclo_id = ciclo_id + 1
        remover_lampada()
        return true, "Lantern disabled"
    end
})
--
dofile(minetest.get_modpath("iluminint") .. "/fixme.lua")
--
--Teste excluir lanterna ou desligar servidor, experimental...

--[[
local function desligar()
    ativo = false
    ciclo_id = ciclo_id + 1
    remover_lampada()
end

minetest.register_on_leaveplayer(function(player)
    if player:get_player_name() == jogador_ativo then
        desligar()
    end
end)

minetest.register_on_shutdown(desligar)
]]
