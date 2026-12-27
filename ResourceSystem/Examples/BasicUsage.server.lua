--[[
    Exemplo de utilização.
    Coloque este Script em ServerScriptService, fora da pasta ResourceSystem.
]]

local ServerScriptService = game:GetService("ServerScriptService")

local ResourceManager = require(
    ServerScriptService.ResourceSystem.Core.ResourceManager
)

local playerId = "ExamplePlayer"

local mana = ResourceManager:Create(playerId .. "_Mana", {
    MaxValue = 100,
    InitialValue = 100,

    Regeneration = {
        Enabled = true,
        Amount = 5,
        Interval = 1,
    },
})

local stamina = ResourceManager:Create(playerId .. "_Stamina", {
    MaxValue = 150,
    InitialValue = 150,
})

mana.Changed:Connect(function(newValue, oldValue, delta, reason)
    print("Mana:", oldValue, "->", newValue, "Motivo:", reason)
end)

mana.Emptied:Connect(function()
    print("Mana esgotada!")
end)

mana.Filled:Connect(function()
    print("Mana cheia!")
end)

mana.Consumed:Connect(function(amount, newValue)
    print("Mana consumida:", amount, "Restante:", newValue)
end)

local success, consumed = mana:Consume(25)
print("Consumo realizado?", success, "Quantidade:", consumed)

mana:Add(10)
stamina:Consume(40)

print("Mana:", mana:GetValue(), "/", mana:GetMaxValue())
print("Mana (%):", mana:GetPercentage())
print("Stamina:", stamina:GetValue(), "/", stamina:GetMaxValue())

-- Quando a entidade sair do jogo ou não precisar mais do recurso:
-- ResourceManager:Remove(playerId .. "_Mana")
-- ResourceManager:Remove(playerId .. "_Stamina")
