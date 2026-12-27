-- Ponto de entrada opcional para organizar a biblioteca.
-- No Roblox, normalmente você fará require diretamente de Core.HealthManager.

local Core = script:WaitForChild("Core")

return {
    Config = require(Core:WaitForChild("HealthConfig")),
    Controller = require(Core:WaitForChild("HealthController")),
    Manager = require(Core:WaitForChild("HealthManager")),
}
