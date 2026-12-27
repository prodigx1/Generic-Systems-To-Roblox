--[[
    Exemplo de uso.
    Coloque este Script no ServerScriptService, fora da pasta HealthSystem.
]]

local ServerScriptService = game:GetService("ServerScriptService")

local HealthManager = require(
    ServerScriptService.HealthSystem.Core.HealthManager
)

local goblinHealth = HealthManager:Create("Goblin_01", {
    MaxHealth = 120,
    Health = 120,
})

goblinHealth.HealthChanged:Connect(function(newHealth, oldHealth)
    print("Vida alterada:", oldHealth, "->", newHealth)
end)

goblinHealth.Damaged:Connect(function(amount, newHealth)
    print("Goblin recebeu", amount, "de dano. Vida:", newHealth)
end)

goblinHealth.Died:Connect(function()
    print("Goblin morreu.")
end)

goblinHealth:TakeDamage(35)
goblinHealth:Heal(10)

print("Vida atual:", goblinHealth:GetHealth())
print("Porcentagem:", goblinHealth:GetPercentage())

-- Quando a entidade deixar de existir:
-- HealthManager:Remove("Goblin_01")
