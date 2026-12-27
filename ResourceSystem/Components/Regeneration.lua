--[[
    Regeneration
    Componente opcional que recupera um recurso em intervalos definidos.

    Configuração:
    Regeneration = {
        Enabled = true,
        Amount = 5,
        Interval = 1,
    }
]]

local Regeneration = {}

function Regeneration.Attach(controller, options)
    options = options or {}

    if options.Enabled ~= true then
        return function() end
    end

    local amount = options.Amount or 1
    local interval = options.Interval or 1

    assert(typeof(amount) == "number" and amount > 0 and amount < math.huge,
        "Regeneration.Amount precisa ser positivo.")
    assert(typeof(interval) == "number" and interval > 0 and interval < math.huge,
        "Regeneration.Interval precisa ser positivo.")

    local stopped = false

    local function stop()
        stopped = true
    end

    controller:_registerCleanup(stop)

    task.spawn(function()
        while not stopped and not controller:IsDestroyed() do
            task.wait(interval)

            if stopped or controller:IsDestroyed() then
                break
            end

            if not controller:IsFull() then
                controller:Add(amount)
            end
        end
    end)

    return stop
end

return Regeneration
