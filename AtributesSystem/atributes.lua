
local Attributes = {}
Attributes.__index = Attributes

-- Cria uma nova instância
function Attributes.new()
    local self = setmetatable({}, Attributes)

    self.attributes = {}

    return self
end

-- Valida e limita os pontos
local function clamp(value, min, max)
    return math.clamp(value, min, max)
end

-- Cria um atributo
function Attributes:add_attribute(name, max_points, min_points, callback)
    assert(type(name) == "string", "Nome inválido")
    assert(not self.attributes[name], "Atributo já existente")

    min_points = min_points or 0
    max_points = max_points or 100

    assert(min_points <= max_points, "Limites inválidos")

    self.attributes[name] = {
        name = name,

        points = min_points,
        min_points = min_points,
        max_points = max_points,

        callback = callback,
        subattributes = {}
    }

    return self.attributes[name]
end

-- Cria uma subestatística
function Attributes:add_subattribute(parent, name, max_points, min_points, callback)
    local attribute = self.attributes[parent]

    assert(attribute, "Atributo principal inexistente")
    assert(not attribute.subattributes[name], "Subatributo já existente")

    min_points = min_points or 0
    max_points = max_points or 100

    assert(min_points <= max_points, "Limites inválidos")

    attribute.subattributes[name] = {
        name = name,

        points = min_points,
        min_points = min_points,
        max_points = max_points,

        callback = callback
    }

    return attribute.subattributes[name]
end

-- Função interna para modificar pontos
local function modify_points(attribute, amount)
    local previous = attribute.points

    attribute.points = clamp(
        previous + amount,
        attribute.min_points,
        attribute.max_points
    )

    local difference = attribute.points - previous

    if difference ~= 0 and attribute.callback then
        attribute.callback(
            attribute.points,
            previous,
            difference
        )
    end

    return attribute.points, difference
end

-- Adiciona pontos
function Attributes:add_points(name, amount, subattribute)
    local attribute = self.attributes[name]

    assert(attribute, "Atributo inexistente")
    assert(type(amount) == "number", "Quantidade inválida")

    if subattribute then
        attribute = attribute.subattributes[subattribute]
        assert(attribute, "Subatributo inexistente")
    end

    return modify_points(attribute, amount)
end

-- Remove pontos
function Attributes:remove_points(name, amount, subattribute)
    assert(type(amount) == "number", "Quantidade inválida")

    return self:add_points(name, -math.abs(amount), subattribute)
end

-- Define pontos diretamente
function Attributes:set_points(name, amount, subattribute)
    local attribute = self.attributes[name]

    assert(attribute, "Atributo inexistente")

    if subattribute then
        attribute = attribute.subattributes[subattribute]
        assert(attribute, "Subatributo inexistente")
    end

    assert(type(amount) == "number", "Quantidade inválida")

    return modify_points(attribute, amount - attribute.points)
end

-- Consulta um atributo
function Attributes:get_attribute(name)
    return self.attributes[name]
end

-- Consulta uma subestatística
function Attributes:get_subattribute(parent, name)
    local attribute = self.attributes[parent]

    if not attribute then
        return nil
    end

    return attribute.subattributes[name]
end

-- Retorna todos os atributos
function Attributes:get_all()
    return self.attributes
end

return Attributes
