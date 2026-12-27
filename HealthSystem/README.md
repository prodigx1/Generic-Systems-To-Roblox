# HealthSystem (Roblox / Luau)

Biblioteca modular de vida para Roblox. O núcleo não depende de `Humanoid`, então pode
ser usado para jogadores, NPCs, monstros e entidades personalizadas.

## Estrutura

```text
HealthSystem/
├── init.lua
├── README.md
├── Core/
│   ├── HealthConfig.lua
│   ├── HealthController.lua
│   └── HealthManager.lua
└── Examples/
    └── BasicUsage.server.lua
```

## Instalação

1. No Roblox Studio, crie uma pasta chamada `HealthSystem` em `ServerScriptService`.
2. Recrie nela a estrutura de pastas acima.
3. Crie cada arquivo `.lua` como um `ModuleScript`, exceto `BasicUsage.server.lua`,
   que deve ser um `Script`.
4. Cole o conteúdo correspondente em cada objeto.

> Roblox não importa pastas `.lua` diretamente. Os arquivos deste pacote são a fonte;
> transforme cada módulo em um `ModuleScript` no Studio.

## Uso rápido

```lua
local HealthManager = require(
    game.ServerScriptService.HealthSystem.Core.HealthManager
)

local health = HealthManager:Create("Goblin_01", {
    MaxHealth = 120,
    Health = 120,
})

health.Damaged:Connect(function(amount, newHealth)
    print("Dano recebido:", amount, "Vida restante:", newHealth)
end)

health:TakeDamage(25)
health:Heal(10)

print(health:GetHealth())
print(health:GetPercentage())
```

## API do HealthController

| Método / evento | Descrição |
|---|---|
| `GetHealth()` | Retorna a vida atual. |
| `GetMaxHealth()` | Retorna a vida máxima. |
| `GetPercentage()` | Retorna a vida em porcentagem (0–100). |
| `IsDead()` | Informa se a entidade está morta. |
| `TakeDamage(amount)` | Aplica dano e retorna quanto foi realmente aplicado. |
| `Heal(amount)` | Recupera vida e retorna quanto foi realmente restaurado. |
| `SetHealth(amount)` | Define a vida atual sem reviver uma entidade morta. |
| `SetMaxHealth(amount)` | Altera a vida máxima e limita a vida atual ao novo máximo. |
| `Revive(optionalHealth)` | Revive a entidade com a vida informada ou vida máxima. |
| `Destroy()` | Desconecta e destrói os eventos internos. |

### Eventos

Os eventos são sinais `RBXScriptSignal`:

- `HealthChanged(newHealth, oldHealth)`
- `Damaged(appliedDamage, newHealth, oldHealth)`
- `Healed(appliedHealing, newHealth, oldHealth)`
- `Died()`
- `Revived(newHealth)`

Conecte-se a eles com `:Connect(function(...) ... end)`.

## Separação de responsabilidades

- **HealthSystem:** mantém a vida e aplica a quantidade final recebida.
- **CombatSystem:** calcula dano de ataques, críticos, defesa, armadura e resistências.
- **Sistemas de ambiente/efeitos:** podem solicitar dano por queda, fogo ou veneno.

O `HealthController:TakeDamage(finalDamage)` recebe o dano já calculado. Assim, a biblioteca
de vida não precisa conhecer armas, magias ou regras de combate.

## Segurança e multiplayer

Mantenha a criação e alteração da vida no servidor. O cliente pode solicitar uma ação por
`RemoteEvent`, mas o servidor deve validar a ação e calcular o dano. Não aceite do cliente
um valor de dano como autoridade.

## Observações

Esta é uma base inicial, não um sistema completo de combate. Ainda será necessário integrar
a vida à interface, ao personagem Roblox, à persistência e às regras específicas do jogo.
