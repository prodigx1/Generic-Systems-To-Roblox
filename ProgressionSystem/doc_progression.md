
# Progression
Biblioteca de progressão de níveis para Roblox Studio.

## 1. Instalação

Crie um ModuleScript chamado `Progression` e importe:

```lua
local Progression = require(game.ReplicatedStorage.Progression)
```

## 2. Configurações padrão

| Propriedade | Padrão | Descrição |
|---|---:|---|
| min_level | 0 | Nível mínimo |
| max_level | 50 | Nível máximo |
| base_xp | 100 | XP inicial necessária |
| xp_multiplier | 0.25 | Multiplicador de crescimento |

## 3. Criando uma instância

```lua
local progression = Progression.new({
    min_level = 0,
    max_level = 50,
    base_xp = 100,
    xp_multiplier = 0.25
})
```

Todas as configurações são opcionais.

## 4. Métodos

### `Progression.new(config)`

Cria uma nova instância independente.

### `progression:add_xp(amount)`

Adiciona experiência ao jogador.

Retorna:
- `boolean`: se a operação foi aceita.
- `number`: quantidade de níveis conquistados.

```lua
local success, levels = progression:add_xp(250)
```

### `progression:get_required_xp()`

Retorna a XP necessária para o próximo nível.

```lua
local required = progression:get_required_xp()
```

### `progression:get_level()`

Retorna o nível atual.

```lua
local level = progression:get_level()
```

### `progression:get_xp()`

Retorna a XP atual.

```lua
local xp = progression:get_xp()
```

### `progression:get_progress()`

Retorna o progresso entre 0 e 1.

```lua
local progress = progression:get_progress()
```

Ideal para barras de experiência.

### `progression:set_level(level)`

Define manualmente o nível e zera a XP atual.

```lua
progression:set_level(10)
```

### `progression:get_data()`

Retorna todas as informações da progressão.

```lua
local data = progression:get_data()

print(data.level)
print(data.xp)
print(data.required_xp)
print(data.progress)
```

## 5. Exemplo completo

```lua
local Progression = require(game.ReplicatedStorage.Progression)

local playerProgression = Progression.new()

local success, levels = playerProgression:add_xp(350)

local data = playerProgression:get_data()

print("Level:", data.level)
print("XP:", data.xp)
print("XP necessária:", data.required_xp)
print("Progresso:", data.progress)

if levels > 0 then
    print("Níveis conquistados:", levels)
end
```

## 6. Múltiplas instâncias

Cada instância possui seus próprios dados.

```lua
local playerA = Progression.new()

local playerB = Progression.new({
    max_level = 100,
    base_xp = 200,
    xp_multiplier = 0.35
})

playerA:add_xp(500)
playerB:add_xp(1000)
```

## 7. Observações

- A biblioteca não salva dados automaticamente.
- A XP excedente é transferida entre níveis.
- O nível máximo impede novos ganhos de XP.
- Cada instância é independente.
- Recomenda-se executar alterações de XP no servidor.
- Utilize DataStoreService para persistência.

---

**Progression API Reference**

- Versão: 1.0.0
- Linguagem: Luau
- Plataforma: Roblox Studio
- Arquitetura: ModuleScript / OOP
