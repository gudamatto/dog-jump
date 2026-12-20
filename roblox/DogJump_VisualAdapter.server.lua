-- DOG-JUMP | Adaptador visual seguro para o template Obby
-- Adicione como Script em ServerScriptService.
-- Apenas altera cor/material das Parts dentro de Workspace.ObbyStructure.
-- Nao move, redimensiona, remove ou altera colisao das pecas.
-- Nao altera Terrain, Spawn, Checkpoints, BouncePads, Conveyors ou TrapParts.

local Workspace = game:GetService("Workspace")

local structure = Workspace:FindFirstChild("ObbyStructure")
if not structure then
    warn("[DOG-JUMP] Workspace.ObbyStructure nao encontrado. Nenhuma alteracao feita.")
    return
end

local changed = 0

for _, item in ipairs(structure:GetDescendants()) do
    if item:IsA("BasePart") then
        -- Visual urbano neutro. Mantem as pecas especiais visualmente intactas.
        local n = string.lower(item.Name)
        local special = string.find(n, "checkpoint")
            or string.find(n, "bounce")
            or string.find(n, "trap")
            or string.find(n, "conveyor")
            or string.find(n, "spawn")

        if not special then
            item.Material = Enum.Material.Asphalt
            item.Color = Color3.fromRGB(76, 82, 94)
            changed += 1
        end
    end
end

print("[DOG-JUMP] Adaptacao visual aplicada em " .. changed .. " pecas.")
