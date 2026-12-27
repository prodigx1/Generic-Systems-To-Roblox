--[[
    HealthController
    Controla o estado de vida de UMA entidade.

    Este módulo não conhece armas, habilidades ou Humanoid.
    Recebe apenas valores numéricos já validados pelo sistema que causou a alteração.
]]

local Config = require(script.Parent:WaitForChild("HealthConfig"))

local HealthController = {}
HealthController.__index = HealthController

local function isFinitePositiveNumber(value)
    return typeof(value) == "number"
        and value == value
        and value > 0
        and value < math.huge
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

function HealthController.new(options)
    options = options or {}

    local maxHealth = options.MaxHealth
    if maxHealth == nil then
        maxHealth = Config.DefaultMaxHealth
    end

    assert(isFinitePositiveNumber(maxHealth), "MaxHealth precisa ser um número positivo.")
    assert(maxHealth >= Config.MinMaxHealth and maxHealth <= Config.MaxHealthLimit,
        "MaxHealth está fora dos limites permitidos.")

    local initialHealth = options.Health
    if initialHealth == nil then
        initialHealth = Config.DefaultHealth
    end

    assert(typeof(initialHealth) == "number" and initialHealth == initialHealth,
        "Health precisa ser um número válido.")

    local self = setmetatable({}, HealthController)

    self._maxHealth = maxHealth
    self._health = math.clamp(initialHealth, 0, maxHealth)
    self._isDead = self._health <= 0
    self._destroyed = false

    self._healthChanged = createSignal()
    self._damaged = createSignal()
    self._healed = createSignal()
    self._died = createSignal()
    self._revived = createSignal()

    -- Exponha somente os sinais; os BindableEvents ficam privados.
    self.HealthChanged = self._healthChanged.Event
    self.Damaged = self._damaged.Event
    self.Healed = self._healed.Event
    self.Died = self._died.Event
    self.Revived = self._revived.Event

    return self
end

function HealthController:_assertUsable()
    assert(not self._destroyed, "Este HealthController já foi destruído.")
end

function HealthController:GetHealth()
    self:_assertUsable()
    return self._health
end

function HealthController:GetMaxHealth()
    self:_assertUsable()
    return self._maxHealth
end

function HealthController:GetPercentage()
    self:_assertUsable()
    return (self._health / self._maxHealth) * 100
end

function HealthController:IsDead()
    self:_assertUsable()
    return self._isDead
end

function HealthController:TakeDamage(amount)
    self:_assertUsable()

    if not isFinitePositiveNumber(amount) or self._isDead then
        return 0
    end

    local oldHealth = self._health
    local newHealth = math.max(0, oldHealth - amount)
    local appliedDamage = oldHealth - newHealth

    if appliedDamage <= 0 then
        return 0
    end

    self._health = newHealth
    self._healthChanged:Fire(newHealth, oldHealth)
    self._damaged:Fire(appliedDamage, newHealth, oldHealth)

    if newHealth <= 0 then
        self._isDead = true
        self._died:Fire()
    end

    return appliedDamage
end

function HealthController:Heal(amount)
    self:_assertUsable()

    if not isFinitePositiveNumber(amount) or self._isDead then
        return 0
    end

    local oldHealth = self._health
    local newHealth = math.min(self._maxHealth, oldHealth + amount)
    local appliedHealing = newHealth - oldHealth

    if appliedHealing <= 0 then
        return 0
    end

    self._health = newHealth
    self._healthChanged:Fire(newHealth, oldHealth)
    self._healed:Fire(appliedHealing, newHealth, oldHealth)

    return appliedHealing
end

function HealthController:SetHealth(amount)
    self:_assertUsable()

    if typeof(amount) ~= "number" or amount ~= amount or amount < 0 or amount == math.huge then
        return false
    end

    if self._isDead then
        return false
    end

    local oldHealth = self._health
    local newHealth = math.clamp(amount, 0, self._maxHealth)

    if newHealth == oldHealth then
        return true
    end

    self._health = newHealth
    self._healthChanged:Fire(newHealth, oldHealth)

    if newHealth <= 0 then
        self._isDead = true
        self._died:Fire()
    end

    return true
end

function HealthController:SetMaxHealth(amount)
    self:_assertUsable()

    if not isFinitePositiveNumber(amount) then
        return false
    end

    local newMax = math.clamp(amount, Config.MinMaxHealth, Config.MaxHealthLimit)
    local oldHealth = self._health
    local oldMax = self._maxHealth

    self._maxHealth = newMax
    self._health = math.min(self._health, newMax)

    if self._health ~= oldHealth then
        self._healthChanged:Fire(self._health, oldHealth)
    end

    return true, oldMax, newMax
end

function HealthController:Revive(health)
    self:_assertUsable()

    if health == nil then
        health = self._maxHealth
    end

    if typeof(health) ~= "number" or health ~= health or health <= 0 or health == math.huge then
        return false
    end

    local oldHealth = self._health
    self._health = math.clamp(health, 0, self._maxHealth)
    self._isDead = false

    if self._health ~= oldHealth then
        self._healthChanged:Fire(self._health, oldHealth)
    end

    self._revived:Fire(self._health)
    return true
end

function HealthController:Destroy()
    if self._destroyed then
        return
    end

    self._destroyed = true

    self._healthChanged:Destroy()
    self._damaged:Destroy()
    self._healed:Destroy()
    self._died:Destroy()
    self._revived:Destroy()
end

return HealthController
