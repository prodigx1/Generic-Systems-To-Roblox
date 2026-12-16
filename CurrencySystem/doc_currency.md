
# Currency
**Biblioteca modular de gerenciamento de moedas para Roblox Studio**

Versão: 1.0.0  
Linguagem: Luau  
Arquitetura: ModuleScript / OOP

## 1. Introdução

`Currency` é uma biblioteca responsável por gerenciar diferentes tipos de moedas em um jogo.

Ela permite registrar moedas, controlar saldos, adicionar e remover valores, verificar quantias e realizar transferências entre instâncias.

A biblioteca não possui dependências de sistemas de loja, recompensas ou progressão.

## 2. Instalação

Crie um ModuleScript chamado `Currency` e importe:

```lua
local Currency = require(
    game.ReplicatedStorage.Modules.Currency
)

local playerCurrency = Currency.new()
```

## 3. Conceitos

Cada instância possui sua própria carteira.

É possível registrar diferentes moedas:

- Gold: Ouro.
- Silver: Prata.
- Crystals: Cristais.
- Gems: Gemas.
- Essence: Essência.

Cada moeda possui:

| Propriedade | Descrição |
|---|---|
| `name` | Nome da moeda |
| `balance` | Saldo atual |
| `min_balance` | Saldo mínimo |
| `max_balance` | Saldo máximo |

## 4. API Reference

### `Currency.new()`

Cria uma nova instância independente.

```lua
local currency = Currency.new()
```

### `currency:register_currency(name, config)`

Registra uma nova moeda.

**Parâmetros:**

| Parâmetro | Tipo | Obrigatório |
|---|---|---|
| `name` | string | Sim |
| `config` | table | Não |

Configurações disponíveis:

- `starting_balance`: saldo inicial.
- `min_balance`: saldo mínimo.
- `max_balance`: saldo máximo.

**Exemplo:**

```lua
currency:register_currency("Gold", {
    starting_balance = 100,
    min_balance = 0,
    max_balance = 1000000
})
```

### `currency:add(name, amount)`

Adiciona saldo a uma moeda.

**Parâmetros:**
- `name`: nome da moeda.
- `amount`: quantidade a adicionar.

**Retornos:**
- `boolean`: indica se houve alteração.
- `number`: saldo atual.
- `number`: quantidade efetivamente adicionada.

```lua
local success, balance, added = currency:add(
    "Gold",
    250
)
```

O saldo respeita o limite máximo.

### `currency:remove(name, amount)`

Remove saldo de uma moeda.

**Parâmetros:**
- `name`: nome da moeda.
- `amount`: quantidade a remover.

**Retornos:**
- `boolean`: indica se a operação foi realizada.
- `number`: saldo atual.
- `number`: quantidade removida.

```lua
local success, balance, removed = currency:remove(
    "Gold",
    50
)
```

Caso o jogador não possua saldo suficiente, a operação será recusada.

### `currency:set(name, amount)`

Define diretamente o saldo de uma moeda.

**Parâmetros:**
- `name`: nome da moeda.
- `amount`: novo saldo.

**Retornos:**
- `number`: saldo atualizado.
- `number`: diferença em relação ao saldo anterior.

```lua
currency:set("Gold", 500)
```

O valor será limitado entre o saldo mínimo e máximo.

### `currency:get(name)`

Retorna o saldo atual.

```lua
local gold = currency:get("Gold")

print(gold)
```

### `currency:has(name, amount)`

Verifica se o jogador possui determinada quantidade.

**Retorno:** `boolean`.

```lua
if currency:has("Gold", 100) then
    print("Saldo suficiente!")
end
```

### `currency:transfer(target, name, amount)`

Transfere uma moeda entre duas instâncias.

**Parâmetros:**
- `target`: instância que receberá a moeda.
- `name`: nome da moeda.
- `amount`: quantidade transferida.

**Retornos:**
- `boolean`: sucesso da transferência.
- `string`: mensagem de erro em caso de falha.

```lua
local success, message = playerA:transfer(
    playerB,
    "Gold",
    250
)
```

A transferência exige:
- Instâncias válidas.
- Moeda registrada em ambas as carteiras.
- Saldo suficiente na origem.
- Espaço disponível no destino.

### `currency:get_all()`

Retorna uma cópia dos dados de todas as moedas.

```lua
local currencies = currency:get_all()

for name, data in pairs(currencies) do
    print(name, data.balance)
end
```

Os dados retornados não alteram diretamente os saldos internos.

## 5. Exemplo completo

```lua
local Currency = require(
    game.ReplicatedStorage.Modules.Currency
)

local playerCurrency = Currency.new()

-- Registrar moedas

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

-- Adicionar moedas

playerCurrency:add("Gold", 250)
playerCurrency:add("Crystals", 2)

-- Remover moedas

playerCurrency:remove("Gold", 50)

-- Consultar saldos

print("Gold:", playerCurrency:get("Gold"))
print("Crystals:", playerCurrency:get("Crystals"))
print("Essence:", playerCurrency:get("Essence"))

-- Consultar todas as moedas

local data = playerCurrency:get_all()

for name, currency in pairs(data) do
    print(name, currency.balance)
end
```

## 6. Integração com outros sistemas

A biblioteca foi projetada para trabalhar com outros módulos.

Exemplos de integração:

### Rewards

Responsável por conceder moedas através de missões, conquistas e recompensas.

```lua
local function complete_mission(currency)
    currency:add("Gold", 250)
    currency:add("Crystals", 2)
end
```

### Shop

Responsável por realizar compras.

```lua
local function buy_item(currency)
    local price = 500

    if not currency:has("Gold", price) then
        return false, "Ouro insuficiente"
    end

    currency:remove("Gold", price)

    return true, "Compra realizada!"
end
```

### Trading

Responsável por transferir moedas entre jogadores.

```lua
local success, message = playerA:transfer(
    playerB,
    "Gold",
    100
)
```

## 7. Segurança e persistência

A biblioteca não salva dados automaticamente.

Para utilização em jogos reais:

- Execute operações de saldo no servidor.
- Utilize `DataStoreService` para persistência.
- Nunca permita que o cliente determine livremente seu próprio saldo.
- Valide compras e transferências no servidor.
- Salve os saldos quando necessário.

A biblioteca gerencia os dados em memória. A persistência deve ser responsabilidade de outro módulo.

## 8. Arquitetura recomendada

```text
Modules
│
├── Progression
│   └── init.lua
│
├── Attributes
│   └── init.lua
│
├── Currency
│   └── init.lua
│
├── Rewards
│   └── init.lua
│
├── Shop
│   └── init.lua
│
└── DataManager
    └── init.lua
```

Cada módulo possui uma responsabilidade independente.

| Sistema | Responsabilidade |
|---|---|
| Progression | Níveis e experiência |
| Attributes | Atributos e subatributos |
| Currency | Moedas e saldos |
| Rewards | Recompensas |
| Shop | Compras e vendas |
| DataManager | Persistência dos dados |

---

## 9. Princípio arquitetural

A biblioteca `Currency` deve responder:

**"Quanto o jogador possui de determinada moeda?"**

O sistema `Rewards` deve responder:

**"Quanto o jogador deve receber?"**

O sistema `Shop` deve responder:

**"Quanto custa determinado item e como realizar a compra?"**

O sistema `DataManager` deve responder:

**"Como os dados financeiros do jogador são salvos e carregados?"**

Essa separação permite reutilizar a biblioteca em diferentes projetos sem precisar modificar sua implementação central.

---

**Currency — API Reference**

Versão: 1.0.0  
Plataforma: Roblox Studio  
Linguagem: Luau  
Arquitetura: Modular / Object-oriented programming
