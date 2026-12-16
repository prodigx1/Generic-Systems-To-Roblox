Attributes

Biblioteca modular de gerenciamento de atributos para Roblox Studio

Versão: 1.0.0
Linguagem: Luau
Arquitetura: ModuleScript / OOP

1. Introdução

Attributes é uma biblioteca responsável pelo gerenciamento de atributos e subatributos de personagens.

Seu objetivo é fornecer uma estrutura reutilizável para armazenar, consultar e modificar estatísticas, sem depender das mecânicas específicas do jogo.

A biblioteca não deve conhecer sistemas de:

Progressão e experiência.
Recompensas.
Combate.
Equipamentos.
Habilidades.
Movimentação.
Magia.

Essas responsabilidades pertencem a outros módulos.

2. Filosofia da biblioteca

A biblioteca segue o princípio de separação de responsabilidades.

Sua responsabilidade é:

Registrar atributos.
Registrar subatributos.
Controlar limites mínimos e máximos.
Modificar pontos.
Consultar informações.
Disponibilizar os dados para outros sistemas.

Ela não deve decidir o que acontece quando um atributo aumenta.

Por exemplo, adicionar pontos em Velocidade não deve alterar diretamente o Humanoid.WalkSpeed.

Essa conversão pertence a outro módulo.

3. Estrutura de dados

Cada instância possui uma tabela independente de atributos.

Exemplo conceitual:

lua
{
    Forca = {
        points = 15,
        min_points = 0,
        max_points = 100,
        subattributes = {}
    },

    Velocidade = {
        points = 20,
        min_points = 0,
        max_points = 100,
        subattributes = {}
    },

    Magia = {
        points = 30,
        min_points = 0,
        max_points = 200,

        subattributes = {
            Poder = {
                points = 15
            },

            Controle = {
                points = 10
            },

            Energia = {
                points = 20
            },

            Conjuracao = {
                points = 5
            }
        }
    }
}

4. Instalação

Crie um ModuleScript chamado Attributes.

lua
local Attributes = require(
    game.ReplicatedStorage.Modules.Attributes
)

local playerAttributes = Attributes.new()


Cada chamada de new() cria uma instância independente.

5. API Reference
Attributes.new()

Cria uma nova instância.

lua
local attributes = Attributes.new()

attributes:add_attribute(name, max_points, min_points, callback)

Registra um novo atributo.

Parâmetro	Tipo	Obrigatório
name	string	Sim
max_points	number	Não
min_points	number	Não
callback	function	Não

O callback é opcional e serve para notificações quando os pontos mudam. Não é necessário utilizá-lo para integrar outros sistemas.

lua
attributes:add_attribute("Velocidade", 100, 0)
attributes:add_attribute("Forca", 100, 0)
attributes:add_attribute("Magia", 200, 0)

attributes:add_subattribute(parent, name, max_points, min_points, callback)

Registra uma subestatística em um atributo existente.

lua
attributes:add_subattribute("Magia", "Poder", 100, 0)
attributes:add_subattribute("Magia", "Controle", 100, 0)
attributes:add_subattribute("Magia", "Energia", 100, 0)

attributes:add_points(name, amount, subattribute)

Adiciona pontos a um atributo ou subatributo.

lua
attributes:add_points("Velocidade", 5)

attributes:add_points("Magia", 10, "Poder")


Retorna:

Pontuação atualizada.
Diferença efetivamente aplicada.
attributes:remove_points(name, amount, subattribute)

Remove pontos respeitando o limite mínimo.

lua
attributes:remove_points("Velocidade", 5)

attributes:remove_points("Magia", 3, "Poder")

attributes:set_points(name, amount, subattribute)

Define diretamente a quantidade de pontos.

lua
attributes:set_points("Velocidade", 30)

attributes:set_points("Magia", 50, "Poder")

attributes:get_attribute(name)

Retorna os dados de um atributo.

lua
local magic = attributes:get_attribute("Magia")

print(magic.points)
print(magic.max_points)

attributes:get_subattribute(parent, name)

Retorna os dados de uma subestatística.

lua
local power = attributes:get_subattribute(
    "Magia",
    "Poder"
)

print(power.points)

attributes:get_all()

Retorna a tabela com todos os atributos registrados.

lua
local all = attributes:get_all()

for name, data in pairs(all) do
    print(name, data.points)
end


Recomendação: consulte os dados retornados sem modificá-los diretamente. Utilize os métodos da biblioteca para preservar as validações.

6. Integração com outros sistemas

Uma das principais características da biblioteca é não possuir dependências de outros sistemas.

Ela pode ser utilizada por qualquer módulo que precise consultar ou modificar atributos.

Exemplo de arquitetura:

text
Modules
│
├── Progression
│   └── init.lua
│
├── Attributes
│   └── init.lua
│
├── Rewards
│   └── init.lua
│
└── CharacterStats
    └── init.lua

Progression

Responsável por:

Experiência.
Nível atual.
Requisitos de experiência.
Subida de nível.
Attributes

Responsável por:

Atributos principais.
Subatributos.
Pontos disponíveis em cada atributo.
Limites e validações.
Rewards

Responsável por:

Recompensas de nível.
Pontos de atributo.
Recompensas de missões.
Recompensas de conquistas.
CharacterStats

Responsável por:

Velocidade real do personagem.
Dano físico.
Defesa.
Poder mágico.
Energia máxima.
Outras estatísticas derivadas.
7. Exemplo prático de integração

Imagine um RPG em que o jogador recebe pontos de atributo ao subir de nível.

O sistema de recompensas não precisa conhecer como os atributos são armazenados. Ele apenas utiliza a API pública de Attributes.

lua
-- Rewards.lua

local Rewards = {}

function Rewards.on_level_up(attributes, levels_gained)
    local points_per_level = 3

    local total_points = levels_gained * points_per_level

    return total_points
end

return Rewards


O sistema de recompensas retorna a quantidade de pontos que o jogador recebeu.

Outro sistema pode registrar esses pontos como disponíveis para distribuição.

Quando o jogador distribuir seus pontos:

lua
attributes:add_points("Velocidade", 2)
attributes:add_points("Forca", 1)


A biblioteca apenas registra as alterações.

8. Exemplo de cálculo de estatísticas reais

O módulo CharacterStats transforma os atributos em características utilizáveis pelo personagem.

lua
-- CharacterStats.lua

local CharacterStats = {}

function CharacterStats.calculate(attributes)

    local strength = attributes:get_attribute("Forca")
    local speed = attributes:get_attribute("Velocidade")

    local magic = attributes:get_attribute("Magia")

    local magic_power = attributes:get_subattribute(
        "Magia",
        "Poder"
    )

    local magic_energy = attributes:get_subattribute(
        "Magia",
        "Energia"
    )

    return {
        WalkSpeed = 16 + speed.points * 0.5,

        PhysicalDamage = 10 + strength.points * 2,

        MagicDamage = 5 + magic_power.points * 3,

        MaxMana = 100 + magic_energy.points * 5
    }
end

return CharacterStats


O cálculo é independente da biblioteca de atributos.

Se amanhã você mudar a fórmula de dano mágico, não precisará modificar Attributes.

9. Callback: quando utilizar?

A biblioteca oferece callbacks opcionais.

Eles podem ser úteis quando outro código precisa ser notificado imediatamente sobre uma alteração.

Entretanto, não recomendo colocar todas as regras do RPG dentro desses callbacks.

Por exemplo, evite:

lua
attributes:add_attribute(
    "Velocidade",
    100,
    0,
    function(points)
        character.Humanoid.WalkSpeed = points * 0.5
    end
)


Isso mistura armazenamento de atributos com lógica de personagem.

Prefira deixar o atributo independente e permitir que CharacterStats consulte seus valores.

10. Segurança e persistência

A biblioteca não salva dados automaticamente.

Para jogos Roblox, recomenda-se:

Executar alterações de atributos no servidor.
Utilizar DataStoreService para persistência.
Não permitir que o cliente conceda pontos livremente.
Validar as distribuições de pontos no servidor.
Recalcular estatísticas derivadas após alterações relevantes.

Os dados podem ser serializados para salvamento utilizando as tabelas retornadas pela API, com uma estrutura de persistência própria.

11. Princípio arquitetural

A biblioteca Attributes deve responder:

"Quantos pontos o jogador possui em determinado atributo?"

A biblioteca Progression deve responder:

"Qual é o nível e a experiência atual do jogador?"

O sistema Rewards deve responder:

"O que o jogador recebe ao cumprir determinada condição?"

O sistema CharacterStats deve responder:

"Como os atributos influenciam as características reais do personagem?"

Cada sistema possui uma responsabilidade específica.

Essa separação permite reutilizar os módulos em diferentes projetos, sem precisar reescrever suas funcionalidades centrais.

Attributes — API Reference

Versão: 1.0.0
Plataforma: Roblox Studio
Linguagem: Luau
Arquitetura: Modular / Object-oriented programming