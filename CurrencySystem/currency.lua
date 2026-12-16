
local Currency = {}
Currency.__index = Currency

--[[
    CONSTRUTOR
]]

function Currency.new()
    local self = setmetatable({}, Currency)

    self.currencies = {}

    return self
end

--[[
    VALIDAÇÃO
]]

local function is_valid_number(value)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
end

local function create_snapshot(currency)
    return {
        name = currency.name,
        balance = currency.balance,
        min_balance = currency.min_balance,
        max_balance = currency.max_balance
    }
end

--[[
    REGISTRAR MOEDA
]]

function Currency:register_currency(name, config)
    assert(type(name) == "string" and name ~= "", "Nome inválido")
    assert(not self.currencies[name], "Moeda já registrada")

    config = config or {}

    local min_balance = config.min_balance
    if min_balance == nil then
        min_balance = 0
    end

    local max_balance = config.max_balance
    if max_balance == nil then
        max_balance = math.huge
    end

    local starting_balance = config.starting_balance
    if starting_balance == nil then
        starting_balance = min_balance
    end

    assert(is_valid_number(min_balance), "Saldo mínimo inválido")
    assert(is_valid_number(max_balance), "Saldo máximo inválido")
    assert(is_valid_number(starting_balance), "Saldo inicial inválido")

    assert(min_balance <= max_balance, "Limites inválidos")

    assert(
        starting_balance >= min_balance
        and starting_balance <= max_balance,
        "Saldo inicial fora dos limites"
    )

    self.currencies[name] = {
        name = name,
        balance = starting_balance,
        min_balance = min_balance,
        max_balance = max_balance
    }

    return true
end

--[[
    OBTER MOEDA
]]

local function find_currency(self, name)
    assert(type(name) == "string", "Nome inválido")

    local currency = self.currencies[name]

    assert(currency, "Moeda não registrada: " .. name)

    return currency
end

--[[
    ADICIONAR SALDO
]]

function Currency:add(name, amount)
    local currency = find_currency(self, name)

    assert(is_valid_number(amount) and amount > 0, "Quantidade inválida")

    local previous = currency.balance

    currency.balance = math.clamp(
        previous + amount,
        currency.min_balance,
        currency.max_balance
    )

    local difference = currency.balance - previous

    return difference > 0, currency.balance, difference
end

--[[
    REMOVER SALDO
]]

function Currency:remove(name, amount)
    local currency = find_currency(self, name)

    assert(is_valid_number(amount) and amount > 0, "Quantidade inválida")

    if currency.balance < amount then
        return false, currency.balance, 0
    end

    currency.balance -= amount

    return true, currency.balance, -amount
end

--[[
    DEFINIR SALDO
]]

function Currency:set(name, amount)
    local currency = find_currency(self, name)

    assert(is_valid_number(amount), "Quantidade inválida")

    local previous = currency.balance

    currency.balance = math.clamp(
        amount,
        currency.min_balance,
        currency.max_balance
    )

    return currency.balance, currency.balance - previous
end

--[[
    CONSULTAR SALDO
]]

function Currency:get(name)
    local currency = find_currency(self, name)

    return currency.balance
end

--[[
    VERIFICAR SALDO
]]

function Currency:has(name, amount)
    local currency = find_currency(self, name)

    assert(is_valid_number(amount) and amount >= 0, "Quantidade inválida")

    return currency.balance >= amount
end

--[[
    TRANSFERIR ENTRE INSTÂNCIAS
]]

function Currency:transfer(target, name, amount)
    assert(
        getmetatable(target) == Currency,
        "Destino inválido"
    )

    assert(target ~= self, "Não é possível transferir para si mesmo")

    assert(is_valid_number(amount) and amount > 0, "Quantidade inválida")

    local source = find_currency(self, name)
    local destination = find_currency(target, name)

    if source.balance < amount then
        return false, "Saldo insuficiente"
    end

    if destination.balance + amount > destination.max_balance then
        return false, "Saldo máximo do destino excedido"
    end

    source.balance -= amount
    destination.balance += amount

    return true
end

--[[
    CONSULTAR TODAS AS MOEDAS
]]

function Currency:get_all()
    local result = {}

    for name, currency in pairs(self.currencies) do
        result[name] = create_snapshot(currency)
    end

    return result
end

return Currency
