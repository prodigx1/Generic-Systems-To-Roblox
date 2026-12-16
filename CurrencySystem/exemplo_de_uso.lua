local Currency = require(
    game.ReplicatedStorage.Modules.Currency
)

local playerCurrency = Currency.new()

-- REGISTRANDO MOEDAS

playerCurrency:register_currency("Gold", {
    starting_balance = 100,
    max_balance = 1000000
})

playerCurrency:register_currency("Crystals", {
    starting_balance = 5,
    max_balance = 500
})

playerCurrency:register_currency("Essence", {
    starting_balance = 0,
    max_balance = 10000
})

-- RECOMPENSAS

playerCurrency:add("Gold", 250)
playerCurrency:add("Crystals", 2)

-- CONSULTANDO SALDO

print("Ouro:", playerCurrency:get("Gold"))
print("Cristais:", playerCurrency:get("Crystals"))

-- REMOVENDO MOEDAS

playerCurrency:remove("Gold", 50)

-- VERIFICANDO SE PODE COMPRAR

if playerCurrency:has("Gold", 200) then
    playerCurrency:remove("Gold", 200)
    print("Compra realizada!")
end