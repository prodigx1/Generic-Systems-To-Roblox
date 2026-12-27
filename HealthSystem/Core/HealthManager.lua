--[[
    HealthManager
    Registro central de HealthControllers.

    Use um ID estável por entidade (por exemplo, Player.UserId ou um ID de NPC).
]]

local HealthController = require(script.Parent:WaitForChild("HealthController"))

local HealthManager = {}
local controllers = {}

function HealthManager:Create(id, options)
    assert(id ~= nil, "É necessário informar um ID.")
    assert(controllers[id] == nil, "Já existe um controlador para este ID.")

    local controller = HealthController.new(options)
    controllers[id] = controller

    return controller
end

function HealthManager:Get(id)
    return controllers[id]
end

function HealthManager:Remove(id)
    local controller = controllers[id]

    if not controller then
        return false
    end

    controllers[id] = nil
    controller:Destroy()

    return true
end

function HealthManager:GetAll()
    -- Retorna uma cópia para impedir alterações externas no registro interno.
    local copy = {}

    for id, controller in pairs(controllers) do
        copy[id] = controller
    end

    return copy
end

function HealthManager:DestroyAll()
    for id, controller in pairs(controllers) do
        controllers[id] = nil
        controller:Destroy()
    end
end

return HealthManager
