--[[
    ResourceManager
    Registro central de recursos.

    O ID deve ser único no servidor. Exemplo:
    tostring(player.UserId) .. "_Mana"
]]

local ResourceController = require(script.Parent:WaitForChild("ResourceController"))
local Regeneration = require(script.Parent.Parent.Components:WaitForChild("Regeneration"))

local ResourceManager = {}
local resources = {}

function ResourceManager:Create(id, options)
    assert(id ~= nil, "É necessário informar um ID.")
    assert(resources[id] == nil, "Já existe um recurso com este ID.")

    options = options or {}

    local controller = ResourceController.new(id, options)
    resources[id] = controller

    local regenerationOptions = options.Regeneration
    if regenerationOptions then
        local success, err = pcall(function()
            Regeneration.Attach(controller, regenerationOptions)
        end)

        if not success then
            resources[id] = nil
            controller:Destroy()
            error(err, 2)
        end
    end

    return controller
end

function ResourceManager:Get(id)
    return resources[id]
end

function ResourceManager:Remove(id)
    local controller = resources[id]

    if not controller then
        return false
    end

    resources[id] = nil
    controller:Destroy()

    return true
end

function ResourceManager:GetAll()
    local copy = {}

    for id, controller in pairs(resources) do
        copy[id] = controller
    end

    return copy
end

function ResourceManager:DestroyAll()
    for id, controller in pairs(resources) do
        resources[id] = nil
        controller:Destroy()
    end
end

return ResourceManager
