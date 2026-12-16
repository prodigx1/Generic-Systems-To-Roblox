
--[[
    DataManager
    Version: 1.0.0

    Responsabilidade:
    - Carregar dados completos de um jogador.
    - Salvar dados completos de um jogador.
    - Não manipular dados individuais.
    - Não depender de sistemas externos.

    Local: ServerScriptService
]]

local DataStoreService = game:GetService("DataStoreService")

local DataManager = {}

-- CONFIGURAÇÃO
local CONFIG = {
    StoreName = "PlayerData_v1",
    KeyPrefix = "Player_"
}

local Store = DataStoreService:GetDataStore(CONFIG.StoreName)

-- Gera a chave do jogador.
local function GetKey(player)
    return CONFIG.KeyPrefix .. player.UserId
end

-- CARREGAR
function DataManager.Load(player)
    local success, result = pcall(function()
        return Store:GetAsync(GetKey(player))
    end)

    if not success then
        warn("[DataManager] Falha ao carregar:", player.Name, result)
        return nil
    end

    if result == nil then
        return {}
    end

    return result
end

-- SALVAR
function DataManager.Save(player, data)
    assert(typeof(data) == "table", "Data precisa ser uma tabela")

    local success, result = pcall(function()
        return Store:UpdateAsync(GetKey(player), function()
            return data
        end)
    end)

    if not success then
        warn("[DataManager] Falha ao salvar:", player.Name, result)
        return false
    end

    return true
end

return DataManager
