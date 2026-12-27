--[[
    HealthConfig
    Valores padrão e limites globais do sistema.
]]

local Config = {
    DefaultMaxHealth = 100,
    DefaultHealth = 100,
    MinMaxHealth = 1,
    MaxHealthLimit = 100000,
}

return table.freeze(Config)
