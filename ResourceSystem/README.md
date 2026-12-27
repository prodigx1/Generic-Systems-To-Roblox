# ResourceSystem — Framework genérico de barras (Roblox / Luau)

Framework reutilizável para criar recursos como mana, stamina, oxigênio, energia,
escudo e outros valores que tenham quantidade atual e máxima.

O núcleo não depende de `Humanoid` nem de interface gráfica.

## Estrutura

```text
ResourceSystem/
├── init.lua
├── README.md
├── Core/
│   ├── ResourceConfig.lua
│   ├── ResourceController.lua
│   └── ResourceManager.lua
├── Components/
│   └── Regeneration.lua
└── Examples/
    └── BasicUsage.server.lua
```

## Instalação no Roblox Studio

1. Abra o Roblox Studio.
2. Em `ServerScriptService`, crie uma pasta chamada `ResourceSystem`.
3. Recrie as pastas `Core`, `Components` e `Examples`.
4. Crie os arquivos `.lua` como `ModuleScript`, exceto `BasicUsage.server.lua`,
   que deve ser um `Script`.
5. Copie o conteúdo de cada arquivo para o objeto correspondente.
6. Para testar, coloque `BasicUsage.server.lua` como Script em `ServerScriptService`
   (fora da pasta `ResourceSystem`).

> O ZIP contém os fontes Luau. O Roblox Studio não importa automaticamente uma pasta
> de arquivos `.lua` como instâncias; é necessário criar os ModuleScripts no Explorer.

## Exemplo rápido

```lua
local ResourceManager = require(
    game.ServerScriptService.ResourceSystem.Core.ResourceManager
)

local mana = ResourceManager:Create("Player_123_Mana", {
    MaxValue = 100,
    InitialValue = 100,

    Regeneration = {
        Enabled = true,
        Amount = 4,
        Interval = 1,
    },
})

mana:Consume(25)
mana:Add(10)

print(mana:GetValue())       -- 85
print(mana:GetPercentage()) -- 85
```

## API do ResourceManager

- `Create(id, options)`: cria um recurso e retorna seu controlador.
- `Get(id)`: retorna um controlador existente ou `nil`.
- `Remove(id)`: remove e destrói um recurso.
- `GetAll()`: retorna uma cópia da tabela de controladores.
- `DestroyAll()`: destrói todos os recursos registrados.

Use IDs únicos. Para vários jogadores, inclua o `UserId` no ID, por exemplo
`player.UserId .. "_Mana"`.

## API do ResourceController

| Método | Descrição |
|---|---|
| `GetValue()` | Retorna o valor atual. |
| `GetMaxValue()` | Retorna o limite máximo. |
| `GetPercentage()` | Retorna a porcentagem entre 0 e 100. |
| `SetValue(value)` | Define o valor, limitado entre 0 e o máximo. |
| `Add(amount)` | Adiciona valor, sem ultrapassar o máximo. |
| `Consume(amount)` | Consome valor; falha se não houver saldo suficiente. |
| `SetMaxValue(value)` | Altera o máximo e limita o valor atual, se necessário. |
| `Reset()` | Restaura o valor para o máximo. |
| `IsEmpty()` | Informa se o valor está em zero. |
| `IsFull()` | Informa se o valor está no máximo. |
| `IsDestroyed()` | Informa se o controlador foi destruído. |
| `Destroy()` | Encerra componentes e destrói os eventos. |

`Add`, `Consume` e `SetValue` retornam `success, amountChanged`.
`Consume` não permite saldo negativo. Se não houver valor suficiente, não consome nada.

## Eventos

Todos são `RBXScriptSignal` e podem ser conectados com `:Connect()`:

- `Changed(newValue, oldValue, delta, reason)`
- `Added(actualAmount, newValue, oldValue)`
- `Consumed(actualAmount, newValue, oldValue)`
- `Emptied()`: dispara ao passar de um valor positivo para zero.
- `Filled()`: dispara ao chegar ao máximo vindo de um valor menor.
- `MaxValueChanged(newMax, oldMax)`

Exemplo:

```lua
mana.Changed:Connect(function(newValue, oldValue, delta, reason)
    print("Mana:", oldValue, "->", newValue, reason)
end)

mana.Emptied:Connect(function()
    print("Mana esgotada!")
end)
```

## Regeneração

A regeneração é opcional e configurada por recurso:

```lua
Regeneration = {
    Enabled = true,
    Amount = 5,   -- quantidade recuperada por ciclo
    Interval = 1, -- segundos entre ciclos
}
```

A regeneração roda no servidor. O componente é encerrado quando o controlador é destruído.

## Criar tipos diferentes

```lua
local mana = ResourceManager:Create("Player_123_Mana", {
    MaxValue = 100,
    InitialValue = 100,
    Regeneration = { Enabled = true, Amount = 5, Interval = 1 },
})

local stamina = ResourceManager:Create("Player_123_Stamina", {
    MaxValue = 150,
    InitialValue = 150,
})

local oxygen = ResourceManager:Create("Player_123_Oxygen", {
    MaxValue = 60,
    InitialValue = 60,
})
```

Não é necessário criar um módulo novo para cada tipo de barra. A identidade e o
comportamento vêm das opções passadas na criação.

## Arquitetura recomendada

- `ResourceSystem`: estado, limites, consumo, recuperação e eventos.
- `CombatSystem`: calcula dano e regras de combate.
- `ResourceUI`: apresenta as barras e animações na interface.
- `AbilitySystem`: verifica e consome mana/stamina ao executar habilidades.

O cliente deve apresentar a interface. A criação e alteração autoritativa dos recursos
devem acontecer no servidor. Se o cliente solicitar uma habilidade, o servidor valida
a solicitação e consome o recurso.

## Limitações desta versão

Esta é uma base funcional para recursos numéricos. Ela não inclui sincronização com
cliente, persistência em DataStore, interface gráfica, atributos de combate ou integração
automática com personagens. Esses recursos devem ser adicionados em módulos separados.
