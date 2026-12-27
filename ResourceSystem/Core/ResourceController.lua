--[[
    ResourceController
    Controla UM recurso numérico: mana, stamina, oxigênio etc.

    Não conhece a interface, Humanoid, armas ou regras de combate.
]]

local Config = require(script.Parent:WaitForChild("ResourceConfig"))

local ResourceController = {}
ResourceController.__index = ResourceController

local function isFiniteNumber(value)
    return typeof(value) == "number"
        and value == value
        and value > -math.huge
        and value < math.huge
end

local function isPositiveFiniteNumber(value)
    return isFiniteNumber(value) and value > 0
end

local function createSignal()
    local bindable = Instance.new("BindableEvent")

    return {
        Event = bindable.Event,
        Fire = function(_, ...)
            bindable:Fire(...)
        end,
        Destroy = function()
            bindable:Destroy()
        end,
    }
end

function ResourceController.new(id, options)
    options = options or {}

    local maxValue = options.MaxValue
    if maxValue == nil then
        maxValue = Config.DefaultMaxValue
    end

    assert(isPositiveFiniteNumber(maxValue), "MaxValue precisa ser positivo.")
    assert(maxValue >= Config.MinMaxValue and maxValue <= Config.MaxValueLimit,
        "MaxValue está fora dos limites permitidos.")

    local initialValue = options.InitialValue
    if initialValue == nil then
        initialValue = Config.DefaultInitialValue
    end

    assert(isFiniteNumber(initialValue), "InitialValue precisa ser um número finito.")

    local self = setmetatable({}, ResourceController)

    self.Id = id
    self._maxValue = maxValue
    self._value = math.clamp(initialValue, 0, maxValue)
    self._destroyed = false
    self._cleanupTasks = {}

    self._changed = createSignal()
    self._added = createSignal()
    self._consumed = createSignal()
    self._emptied = createSignal()
    self._filled = createSignal()
    self._maxValueChanged = createSignal()

    self.Changed = self._changed.Event
    self.Added = self._added.Event
    self.Consumed = self._consumed.Event
    self.Emptied = self._emptied.Event
    self.Filled = self._filled.Event
    self.MaxValueChanged = self._maxValueChanged.Event

    return self
end

function ResourceController:_assertUsable()
    assert(not self._destroyed, "Este ResourceController já foi destruído.")
end

function ResourceController:_registerCleanup(callback)
    self:_assertUsable()
    table.insert(self._cleanupTasks, callback)
end

function ResourceController:_setValue(newValue, reason)
    self:_assertUsable()

    local oldValue = self._value
    newValue = math.clamp(newValue, 0, self._maxValue)

    if newValue == oldValue then
        return 0
    end

    self._value = newValue
    local delta = newValue - oldValue

    self._changed:Fire(newValue, oldValue, delta, reason)

    if oldValue > 0 and newValue <= 0 then
        self._emptied:Fire()
    end

    if oldValue < self._maxValue and newValue >= self._maxValue then
        self._filled:Fire()
    end

    return math.abs(delta)
end

function ResourceController:GetValue()
    self:_assertUsable()
    return self._value
end

function ResourceController:GetMaxValue()
    self:_assertUsable()
    return self._maxValue
end

function ResourceController:GetPercentage()
    self:_assertUsable()
    return (self._value / self._maxValue) * 100
end

function ResourceController:IsEmpty()
    self:_assertUsable()
    return self._value <= 0
end

function ResourceController:IsFull()
    self:_assertUsable()
    return self._value >= self._maxValue
end

function ResourceController:IsDestroyed()
    return self._destroyed
end

function ResourceController:SetValue(value)
    self:_assertUsable()

    if not isFiniteNumber(value) then
        return false, 0
    end

    local changed = self:_setValue(value, "SetValue")
    return true, changed
end

function ResourceController:Add(amount)
    self:_assertUsable()

    if not isPositiveFiniteNumber(amount) then
        return false, 0
    end

    local oldValue = self._value
    local changed = self:_setValue(oldValue + amount, "Add")

    if changed > 0 then
        self._added:Fire(changed, self._value, oldValue)
    end

    return true, changed
end

function ResourceController:Consume(amount)
    self:_assertUsable()

    if not isPositiveFiniteNumber(amount) then
        return false, 0
    end

    -- Consumo atômico: não consome parcialmente se não houver saldo suficiente.
    if self._value < amount then
        return false, 0
    end

    local oldValue = self._value
    local changed = self:_setValue(oldValue - amount, "Consume")

    if changed > 0 then
        self._consumed:Fire(changed, self._value, oldValue)
    end

    return true, changed
end

function ResourceController:SetMaxValue(value)
    self:_assertUsable()

    if not isPositiveFiniteNumber(value) then
        return false
    end

    local newMax = math.clamp(value, Config.MinMaxValue, Config.MaxValueLimit)
    local oldMax = self._maxValue

    if newMax == oldMax then
        return true
    end

    self._maxValue = newMax
    self._maxValueChanged:Fire(newMax, oldMax)

    if self._value > newMax then
        self:_setValue(newMax, "MaxValueChanged")
    elseif self._value == newMax then
        -- Não dispara Filled aqui: o recurso não acabou de chegar ao máximo.
    end

    return true
end

function ResourceController:Reset()
    self:_assertUsable()
    local changed = self:_setValue(self._maxValue, "Reset")
    return true, changed
end

function ResourceController:Destroy()
    if self._destroyed then
        return
    end

    self._destroyed = true

    for index = #self._cleanupTasks, 1, -1 do
        local cleanup = self._cleanupTasks[index]
        local success, err = pcall(cleanup)

        if not success then
            warn("[ResourceController] Falha ao encerrar componente:", err)
        end
    end

    table.clear(self._cleanupTasks)

    self._changed:Destroy()
    self._added:Destroy()
    self._consumed:Destroy()
    self._emptied:Destroy()
    self._filled:Destroy()
    self._maxValueChanged:Destroy()
end

return ResourceController
