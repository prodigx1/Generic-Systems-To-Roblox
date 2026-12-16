
local progression = {}
progression.__index = progression

--[[
    CONFIGURAÇÕES
]]

progression.min_level = 0
progression.max_level = 50

progression.base_xp = 100
progression.xp_multiplier = 0.25

--[[
    CONSTRUTOR
]]

function progression.new(config)
    config = config or {}

    local self = setmetatable({}, progression)

    self.min_level = config.min_level or progression.min_level
    self.max_level = config.max_level or progression.max_level

    self.base_xp = config.base_xp or progression.base_xp
    self.xp_multiplier = config.xp_multiplier or progression.xp_multiplier

    self.level = self.min_level
    self.xp = 0

    return self
end

--[[
    XP NECESSÁRIA PARA O PRÓXIMO LEVEL
]]

function progression:get_required_xp()
    if self.level >= self.max_level then
        return 0
    end

    return math.floor(
        self.base_xp * (1 + self.xp_multiplier) ^ (self.level - self.min_level)
    )
end

--[[
    ADICIONAR EXPERIÊNCIA
]]

function progression:add_xp(amount)
    if amount <= 0 or self.level >= self.max_level then
        return false
    end

    self.xp += amount

    local levels_gained = 0

    while self.level < self.max_level do
        local required_xp = self:get_required_xp()

        if self.xp < required_xp then
            break
        end

        self.xp -= required_xp
        self.level += 1
        levels_gained += 1
    end

    if self.level >= self.max_level then
        self.xp = 0
    end

    return true, levels_gained
end

--[[
    DEFINIR LEVEL
]]

function progression:set_level(level)
    self.level = math.clamp(level, self.min_level, self.max_level)
    self.xp = 0
end

--[[
    OBTER INFORMAÇÕES
]]

function progression:get_level()
    return self.level
end

function progression:get_xp()
    return self.xp
end

function progression:get_progress()
    local required = self:get_required_xp()

    if required == 0 then
        return 1
    end

    return math.clamp(self.xp / required, 0, 1)
end

function progression:get_data()
    return {
        level = self.level,
        xp = self.xp,
        required_xp = self:get_required_xp(),
        progress = self:get_progress()
    }
end

return progression
