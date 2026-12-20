-- DOG-JUMP | Versao visual aprimorada (script unico)
-- Instale como Script em ServerScriptService. Controles mobile padrao do Roblox.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local C = {
    speed = 23, jump = 58, rexSpeed = 8, catch = 8,
    coinReward = 1, superCost = 10, shieldCost = 15, bandanaCost = 8
}
local old = Workspace:FindFirstChild("DOG_JUMP_WORLD")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "DOG_JUMP_WORLD"
world.Parent = Workspace

local function make(name, size, cf, color, material, parent)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame = name, size, cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Parent = parent or world
    return p
end
local function block(name, size, pos, color, material)
    return make(name, size, CFrame.new(pos), color, material)
end
local palette = {
    Color3.fromRGB(48,58,83), Color3.fromRGB(65,74,104),
    Color3.fromRGB(71,83,112), Color3.fromRGB(54,68,92)
}
local neonBlue = Color3.fromRGB(55,210,255)
local gold = Color3.fromRGB(255,194,45)

-- Cidade ao fundo: volumes, janelas e letreiros para dar profundidade.
for i = -2, 10 do
    local x = i * 43
    local h = 34 + ((i * 17) % 4) * 12
    local b = block("Predio da cidade", Vector3.new(32,h,34), Vector3.new(x,h/2-5,48), palette[(i+3)%4+1], Enum.Material.Concrete)
    for y = 1, math.floor(h/9) do
        for side = -1, 1, 2 do
            for col = -1, 1 do
                local z = 48 + side * 17.1
                block("Janela iluminada", Vector3.new(4,3,0.18), Vector3.new(x+col*8,y*8-3,z),
                    (i+y+col)%3 == 0 and Color3.fromRGB(255,194,75) or Color3.fromRGB(65,145,190), Enum.Material.Neon)
            end
        end
    end
end

-- Pista elevada com telhados largos, bordas coloridas e detalhes.
for i = 0, 8 do
    local x = i * 48
    local roofColor = palette[(i%4)+1]
    block("Telhado", Vector3.new(44,2,38), Vector3.new(x,0,0), roofColor, Enum.Material.Slate)
    block("Borda neon", Vector3.new(44,0.35,0.45), Vector3.new(x,1.15,-18.7), neonBlue, Enum.Material.Neon)
    block("Borda neon", Vector3.new(44,0.35,0.45), Vector3.new(x,1.15,18.7), neonBlue, Enum.Material.Neon)
    block("Faixa central", Vector3.new(40,0.12,0.22), Vector3.new(x,1.12,0), Color3.fromRGB(145,155,180), Enum.Material.Neon)
    -- Caixa tecnica e ventiladores decorativos.
    for j = -1, 1, 2 do
        block("Duto do telhado", Vector3.new(5,2.5,4), Vector3.new(x+j*13,2.1,-11), Color3.fromRGB(105,120,145), Enum.Material.Metal)
        local fan = block("Ventilador", Vector3.new(3.5,0.2,3.5), Vector3.new(x+j*13,3.5,-11), Color3.fromRGB(30,35,48), Enum.Material.Metal)
    end
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "DOG_JUMP_SPAWN"
spawn.Size = Vector3.new(8,1,8)
spawn.Position = Vector3.new(-14,2,0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(70,220,145)
spawn.Material = Enum.Material.Neon
spawn.Parent = world

-- Obstaculos de parkour com cores de leitura clara.
for i = 1, 8 do
    local x = i*48 - 18
    block("Obstaculo - caixa", Vector3.new(5,4,5), Vector3.new(x,3, i%2==0 and 8 or -8),
        Color3.fromRGB(255,105,75), Enum.Material.Neon)
    block("Plataforma de salto", Vector3.new(8,1,8), Vector3.new(x+10,2.5, i%2==0 and -7 or 7),
        Color3.fromRGB(80,190,255), Enum.Material.SmoothPlastic)
end

-- Moedas douradas com brilho.
local function coinAt(pos)
    local coin = make("Moeda", Vector3.new(0.45,2.2,2.2),
        CFrame.new(pos)*CFrame.Angles(0,0,math.rad(90)), gold, Enum.Material.Neon)
    coin.Shape = Enum.PartType.Cylinder
    coin.CanCollide = false
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range = gold, 1.2, 9
    light.Parent = coin
    local busy = false
    coin.Touched:Connect(function(hit)
        if busy then return end
        local char = hit:FindFirstAncestorOfClass("Model")
        local plr = char and Players:GetPlayerFromCharacter(char)
        local stats = plr and plr:FindFirstChild("leaderstats")
        local value = stats and stats:FindFirstChild("Moedas")
        if value then
            busy = true
            value.Value += C.coinReward
            coin:Destroy()
        end
    end)
end
for i = 0, 8 do
    for j = 1, 5 do
        coinAt(Vector3.new(i*48-15+j*5,3.4,(j%2==0) and 8 or -7))
    end
end

-- Placa de entrada.
local sign = block("Placa DOG-JUMP", Vector3.new(20,9,1), Vector3.new(-8,8,-21), Color3.fromRGB(19,25,43), Enum.Material.SmoothPlastic)
local surface = Instance.new("SurfaceGui")
surface.Face = Enum.NormalId.Front
surface.Parent = sign
local title = Instance.new("TextLabel")
title.Size = UDim2.fromScale(1,1)
title.BackgroundTransparency = 1
title.Text = "DOG-JUMP\nCORRA • PULE • SOBREVIVA\nColete moedas e fuja do T-REX!"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextStrokeTransparency = 0.55
title.TextScaled = true
title.Font = Enum.Font.GothamBlack
title.Parent = surface

-- Totens de loja com base, brilho e prompt acessivel no celular.
local function shop(label, pos, color, cost, callback)
    block("Base da loja", Vector3.new(7,1,7), pos-Vector3.new(0,2.5,0), Color3.fromRGB(25,30,48), Enum.Material.Metal)
    local pedestal = block("Totem "..label, Vector3.new(4,5,4), pos, color, Enum.Material.Neon)
    local light = Instance.new("PointLight")
    light.Color, light.Range, light.Brightness = color, 13, 1.5
    light.Parent = pedestal
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Comprar • "..cost.." moedas"
    prompt.ObjectText = label
    prompt.HoldDuration = 0.25
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = pedestal
    prompt.Triggered:Connect(function(plr)
        local stats = plr:FindFirstChild("leaderstats")
        local coins = stats and stats:FindFirstChild("Moedas")
        if coins and coins.Value >= cost then
            coins.Value -= cost
            callback(plr)
        end
    end)
end
shop("SUPER PULO",Vector3.new(5,4,-12),Color3.fromRGB(65,190,255),C.superCost,function(p)
    p:SetAttribute("DJ_Super",true)
    local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if h then h.JumpPower=86 end
end)
shop("ESCUDO",Vector3.new(15,4,-12),Color3.fromRGB(70,235,155),C.shieldCost,function(p)
    p:SetAttribute("DJ_Shield",true)
end)
shop("BANDANA",Vector3.new(25,4,-12),Color3.fromRGB(255,85,125),C.bandanaCost,function(p)
    p:SetAttribute("DJ_Bandana",true)
end)

-- T-Rex estilizado: corpo, focinho, maxilar, olhos, dentes e patas.
local rex = Instance.new("Model")
rex.Name = "T_REX_PERSEGUIDOR"
rex.Parent = world
local rexParts = {}
local rexOrigin = Vector3.new(-36,7,0)
local function rexPart(name,size,offset,color,shape)
    local p=Instance.new("Part")
    p.Name=name
    p.Size=size
    p.Shape=shape or Enum.PartType.Block
    p.Anchored=true
    p.CanCollide=false
    p.Color=color or Color3.fromRGB(47,155,78)
    p.Material=Enum.Material.SmoothPlastic
    p.CFrame=CFrame.new(rexOrigin+offset)
    p.Parent=rex
    table.insert(rexParts,{part=p,offset=CFrame.new(offset)})
    return p
end
rexPart("Corpo",Vector3.new(8,7,13),Vector3.new(0,0,1))
rexPart("Peito",Vector3.new(6,6,5),Vector3.new(0,1,-5),Color3.fromRGB(100,190,105))
rexPart("Cabeca",Vector3.new(7,6,6),Vector3.new(0,3,-9))
rexPart("Focinho",Vector3.new(6,3,4),Vector3.new(0,1,-13),Color3.fromRGB(65,175,90))
rexPart("Maxilar",Vector3.new(5,1.3,4),Vector3.new(0,-1,-13),Color3.fromRGB(35,105,60))
rexPart("Cauda",Vector3.new(4,3,10),Vector3.new(0,1,12))
rexPart("Perna esquerda",Vector3.new(3,5,4),Vector3.new(-2,-5,3))
rexPart("Perna direita",Vector3.new(3,5,4),Vector3.new(2,-5,3))
rexPart("Braco esquerdo",Vector3.new(2,3,2),Vector3.new(-4,0,-5))
rexPart("Braco direito",Vector3.new(2,3,2),Vector3.new(4,0,-5))
for _,x in ipairs({-2,2}) do
    rexPart("Olho",Vector3.new(1,1,0.5),Vector3.new(x,5,-11),Color3.fromRGB(255,225,65),Enum.PartType.Ball)
end
for x=-2,2,2 do
    rexPart("Dente",Vector3.new(0.7,1.2,0.7),Vector3.new(x,0,-15),Color3.fromRGB(255,250,220))
end
local rexPos=rexOrigin
local lastCatch={}
local function placeRex(pos)
    local cf=CFrame.lookAt(pos,pos+Vector3.new(1,0,0))
    for _,entry in ipairs(rexParts) do
        if entry.part.Parent then entry.part.CFrame=cf*entry.offset end
    end
end
RunService.Heartbeat:Connect(function(dt)
    local target, targetPlayer, best=nil,nil,math.huge
    for _,plr in ipairs(Players:GetPlayers()) do
        local char=plr.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health>0 then
            local d=(root.Position-rexPos).Magnitude
            if d<best then best,target,targetPlayer=d,root,plr end
        end
    end
    if target then
        local goal=Vector3.new(target.Position.X,7,target.Position.Z)
        local delta=goal-rexPos
        if delta.Magnitude>0.1 then
            rexPos+=delta.Unit*math.min(delta.Magnitude,C.rexSpeed*dt)
            placeRex(rexPos)
        end
        if best<C.catch and os.clock()-(lastCatch[targetPlayer] or 0)>2 then
            lastCatch[targetPlayer]=os.clock()
            if targetPlayer:GetAttribute("DJ_Shield") then
                targetPlayer:SetAttribute("DJ_Shield",false)
            else
                local h=targetPlayer.Character and targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                if h then h.Health=0 end
            end
        end
    end
end)

local function addDogLook(character,player)
    local head=character:FindFirstChild("Head")
    if not head then return end
    if player:GetAttribute("DJ_Bandana") then
        local band=Instance.new("Part")
        band.Name="DOG_JUMP_BANDANA"
        band.Shape=Enum.PartType.Cylinder
        band.Size=Vector3.new(0.22,1.5,1.5)
        band.Color=Color3.fromRGB(235,45,80)
        band.CanCollide=false
        band.Massless=true
        band.CFrame=head.CFrame*CFrame.new(0,0.25,0)
        band.Parent=character
        local w=Instance.new("WeldConstraint")
        w.Part0=head; w.Part1=band; w.Parent=band
    end
    -- Orelhas e focinho decorativos, soldados a cabeca.
    for _,side in ipairs({-1,1}) do
        local ear=Instance.new("Part")
        ear.Name="Orelha de cachorro"
        ear.Size=Vector3.new(0.35,0.85,0.45)
        ear.Color=Color3.fromRGB(115,72,48)
        ear.CanCollide=false
        ear.Massless=true
        ear.CFrame=head.CFrame*CFrame.new(side*0.48,0.48,0)*CFrame.Angles(0,0,side*math.rad(18))
        ear.Parent=character
        local weld=Instance.new("WeldConstraint")
        weld.Part0=head; weld.Part1=ear; weld.Parent=ear
    end
end

local function setupPlayer(plr)
    if plr:FindFirstChild("leaderstats") then return end
    local stats=Instance.new("Folder")
    stats.Name="leaderstats"; stats.Parent=plr
    local coins=Instance.new("IntValue")
    coins.Name="Moedas"; coins.Value=0; coins.Parent=stats
    plr:SetAttribute("DJ_Shield",false)
    plr:SetAttribute("DJ_Super",false)
    plr:SetAttribute("DJ_Bandana",false)
    plr.CharacterAdded:Connect(function(char)
        local hum=char:WaitForChild("Humanoid",10)
        if hum then
            hum.WalkSpeed=C.speed
            hum.UseJumpPower=true
            hum.JumpPower=plr:GetAttribute("DJ_Super") and 86 or C.jump
        end
        task.wait(0.4)
        addDogLook(char,plr)
    end)
end
Players.PlayerAdded:Connect(setupPlayer)
for _,p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
print("DOG-JUMP visual aprimorado carregado.")
