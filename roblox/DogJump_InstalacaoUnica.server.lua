-- DOG-JUMP | Instalacao simplificada
-- Cole este arquivo como um Script dentro de ServerScriptService.
-- Controles: movimento e pulo padrao do Roblox (inclui celular).
-- Loja: aproxime-se dos totens e toque no ProximityPrompt.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local CONFIG = {
    CoinReward = 1,
    SuperJumpCost = 10,
    ShieldCost = 15,
    BandanaCost = 8,
    WalkSpeed = 22,
    JumpPower = 58,
    RexSpeed = 10,
    RexCatchDistance = 7,
}

-- Limpa uma execucao anterior deste mapa.
local old = Workspace:FindFirstChild("DOG_JUMP_WORLD")
if old then old:Destroy() end

local world = Instance.new("Folder")
world.Name = "DOG_JUMP_WORLD"
world.Parent = Workspace

local function part(name, size, position, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = world
    return p
end

-- Cenário: sequência de telhados com pequenos vãos.
local roofColor = Color3.fromRGB(65, 70, 82)
local start = part("Telhado inicial", Vector3.new(46, 2, 34), Vector3.new(0, 0, 0), roofColor, Enum.Material.Slate)
for i = 1, 7 do
    local x = i * 48
    part("Telhado " .. i, Vector3.new(42, 2, 34), Vector3.new(x, 0, 0), roofColor, Enum.Material.Slate)
end

-- Prédios e decoração ao redor.
for i = 0, 7 do
    local x = i * 48
    part("Predio", Vector3.new(38, 24 + (i % 3) * 8, 30), Vector3.new(x, -14, 0),
        Color3.fromRGB(45 + (i % 2) * 12, 51, 68), Enum.Material.Concrete)
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "DOG_JUMP_SPAWN"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(-14, 2, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(70, 200, 120)
spawn.Parent = world

-- Moedas distribuídas pelos telhados.
local function makeCoin(position)
    local coin = Instance.new("Part")
    coin.Name = "Moeda"
    coin.Shape = Enum.PartType.Cylinder
    coin.Size = Vector3.new(0.35, 2.2, 2.2)
    coin.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
    coin.Anchored = true
    coin.CanCollide = false
    coin.Material = Enum.Material.Neon
    coin.Color = Color3.fromRGB(255, 205, 45)
    coin.Parent = world
    local taken = false
    coin.Touched:Connect(function(hit)
        if taken then return end
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player then return end
        local stats = player:FindFirstChild("leaderstats")
        local coins = stats and stats:FindFirstChild("Moedas")
        if coins then
            taken = true
            coins.Value += CONFIG.CoinReward
            coin:Destroy()
        end
    end)
end

for i = 0, 7 do
    for j = 1, 4 do
        makeCoin(Vector3.new(i * 48 - 12 + j * 7, 3, (j % 2 == 0) and 7 or -7))
    end
end

-- Totens de loja: funcionam com teclado, controle e toque no celular.
local function makeShop(name, position, color, cost, action, description)
    local stand = part(name, Vector3.new(5, 5, 5), position, color, Enum.Material.Neon)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Comprar (" .. cost .. " moedas)"
    prompt.ObjectText = description
    prompt.HoldDuration = 0.25
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = stand
    prompt.Triggered:Connect(function(player)
        local stats = player:FindFirstChild("leaderstats")
        local coins = stats and stats:FindFirstChild("Moedas")
        if not coins or coins.Value < cost then return end
        coins.Value -= cost
        action(player)
    end)
end

makeShop("Loja - Super pulo", Vector3.new(8, 4, -12), Color3.fromRGB(70, 180, 255),
    CONFIG.SuperJumpCost, function(player)
        player:SetAttribute("DogJumpSuperJump", true)
        if player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.JumpPower = 85 end
        end
    end, "SUPER PULO")

makeShop("Loja - Escudo", Vector3.new(16, 4, -12), Color3.fromRGB(80, 230, 150),
    CONFIG.ShieldCost, function(player)
        player:SetAttribute("DogJumpShield", true)
    end, "ESCUDO")

makeShop("Loja - Bandana", Vector3.new(24, 4, -12), Color3.fromRGB(255, 110, 140),
    CONFIG.BandanaCost, function(player)
        player:SetAttribute("DogJumpBandana", true)
        if player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head and not head:FindFirstChild("DOG_JUMP_BANDANA") then
                local band = Instance.new("Part")
                band.Name = "DOG_JUMP_BANDANA"
                band.Size = Vector3.new(1.25, 0.22, 1.25)
                band.Shape = Enum.PartType.Cylinder
                band.Color = Color3.fromRGB(235, 45, 75)
                band.Material = Enum.Material.Fabric
                band.CanCollide = false
                band.Massless = true
                band.CFrame = head.CFrame * CFrame.new(0, 0.38, 0)
                band.Parent = player.Character
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = head
                weld.Part1 = band
                weld.Parent = band
            end
        end
    end, "BANDANA")

-- T-Rex simples que persegue o jogador mais próximo.
local rex = Instance.new("Model")
rex.Name = "T_REX_PERSEGUIDOR"
rex.Parent = world

local body = Instance.new("Part")
body.Name = "Corpo"
body.Size = Vector3.new(8, 7, 14)
body.Position = Vector3.new(-34, 7, 0)
body.Anchored = true
body.Color = Color3.fromRGB(40, 145, 65)
body.Material = Enum.Material.SmoothPlastic
body.Parent = rex
rex.PrimaryPart = body

local head = Instance.new("Part")
head.Name = "Cabeca"
head.Size = Vector3.new(7, 6, 6)
head.Position = body.Position + Vector3.new(0, 3, -9)
head.Anchored = true
head.Color = body.Color
head.Parent = rex

local tail = Instance.new("Part")
tail.Name = "Cauda"
tail.Size = Vector3.new(4, 3, 10)
tail.Position = body.Position + Vector3.new(0, 1, 11)
tail.Anchored = true
tail.Color = body.Color
tail.Parent = rex

local function addRexPart(name, size, offset, color)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = body.Position + offset
    p.Anchored = true
    p.Color = color or body.Color
    p.Parent = rex
    return p
end
addRexPart("Perna esquerda", Vector3.new(3, 5, 4), Vector3.new(-2, -5, 3))
addRexPart("Perna direita", Vector3.new(3, 5, 4), Vector3.new(2, -5, 3))
addRexPart("Olho", Vector3.new(1, 1, 1), Vector3.new(-2, 5, -11), Color3.fromRGB(255, 220, 40))
addRexPart("Olho", Vector3.new(1, 1, 1), Vector3.new(2, 5, -11), Color3.fromRGB(255, 220, 40))

local rexParts = rex:GetChildren()
local offsets = {}
for _, p in ipairs(rexParts) do
    if p:IsA("BasePart") then
        offsets[p] = body.CFrame:ToObjectSpace(p.CFrame)
    end
end

local function moveRex(position)
    local newCFrame = CFrame.lookAt(position, position + Vector3.new(1, 0, 0))
    for p, offset in pairs(offsets) do
        if p.Parent then p.CFrame = newCFrame * offset end
    end
end

local rexPosition = body.Position
local lastCatch = {}
RunService.Heartbeat:Connect(function(dt)
    local targetRoot, targetPlayer, best = nil, nil, math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then
            local distance = (root.Position - rexPosition).Magnitude
            if distance < best then
                best, targetRoot, targetPlayer = distance, root, player
            end
        end
    end
    if targetRoot then
        local flatTarget = Vector3.new(targetRoot.Position.X, 7, targetRoot.Position.Z)
        local delta = flatTarget - rexPosition
        if delta.Magnitude > 0.1 then
            rexPosition += delta.Unit * math.min(delta.Magnitude, CONFIG.RexSpeed * dt)
            moveRex(rexPosition)
        end
        if best < CONFIG.RexCatchDistance and targetPlayer and os.clock() - (lastCatch[targetPlayer] or 0) > 2 then
            lastCatch[targetPlayer] = os.clock()
            if targetPlayer:GetAttribute("DogJumpShield") then
                targetPlayer:SetAttribute("DogJumpShield", false)
            else
                local hum = targetPlayer.Character and targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.Health = 0 end
            end
        end
    end
end)

local function setupPlayer(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local coins = Instance.new("IntValue")
    coins.Name = "Moedas"
    coins.Value = 0
    coins.Parent = stats

    player:SetAttribute("DogJumpShield", false)
    player:SetAttribute("DogJumpSuperJump", false)
    player:SetAttribute("DogJumpBandana", false)

    player.CharacterAdded:Connect(function(character)
        local hum = character:WaitForChild("Humanoid", 10)
        if hum then
            hum.WalkSpeed = CONFIG.WalkSpeed
            hum.UseJumpPower = true
            hum.JumpPower = player:GetAttribute("DogJumpSuperJump") and 85 or CONFIG.JumpPower
        end
        task.wait(0.5)
        if player:GetAttribute("DogJumpBandana") then
            local h = character:FindFirstChild("Head")
            if h and not character:FindFirstChild("DOG_JUMP_BANDANA") then
                local band = Instance.new("Part")
                band.Name = "DOG_JUMP_BANDANA"
                band.Shape = Enum.PartType.Cylinder
                band.Size = Vector3.new(1.25, 0.22, 1.25)
                band.Color = Color3.fromRGB(235, 45, 75)
                band.CanCollide = false
                band.Massless = true
                band.CFrame = h.CFrame * CFrame.new(0, 0.38, 0)
                band.Parent = character
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = h
                weld.Part1 = band
                weld.Parent = band
            end
        end
    end)
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
    if not player:FindFirstChild("leaderstats") then setupPlayer(player) end
end

-- Placa de instrucoes visivel no inicio.
local sign = part("Instrucoes", Vector3.new(18, 8, 1), Vector3.new(-8, 8, -17), Color3.fromRGB(25, 30, 42))
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Front
gui.Parent = sign
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "DOG-JUMP\nCorra pelos telhados!\nPegue moedas e fuja do T-Rex.\nUse o botao de pulo do Roblox.\nAproxime-se dos totens para comprar itens."
label.TextColor3 = Color3.new(1, 1, 1)
label.TextScaled = true
label.Font = Enum.Font.GothamBold
label.Parent = gui

print("DOG-JUMP carregado! Script unico ativo.")
