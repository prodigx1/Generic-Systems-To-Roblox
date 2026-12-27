-- Ponto de entrada opcional da biblioteca.
-- Também é possível exigir Core.ResourceManager diretamente.

local core = script:WaitForChild("Core")

return {
    Config = require(core:WaitForChild("ResourceConfig")),
    Controller = require(core:WaitForChild("ResourceController")),
    Manager = require(core:WaitForChild("ResourceManager")),
}
