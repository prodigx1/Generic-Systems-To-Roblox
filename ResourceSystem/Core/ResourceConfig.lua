--[[
    ResourceConfig
    Configurações e limites padrão do framework.
]]

local Config = {
    DefaultMaxValue = 100,
    DefaultInitialValue = 100,

    MinMaxValue = 0.001,
    MaxValueLimit = 1_000_000,

    DefaultRegenerationAmount = 1,
    DefaultRegenerationInterval = 1,
}

return table.freeze(Config)
