-- DOG-JUMP | Versao simplificada e acessivel para celular
-- Um Script em ServerScriptService. Controles padrao Roblox.
local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local RunService=game:GetService("RunService")
local C={speed=16,jump=62,rexSpeed=5,catch=8,coinReward=1}
local previous=Workspace:FindFirstChild("DOG_JUMP_WORLD")
if previous then previous:Destroy() end
local world=Instance.new("Folder"); world.Name="DOG_JUMP_WORLD"; world.Parent=Workspace

local function part(name,size,pos,color,material,parent)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.Position=pos; p.Anchored=true
    p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent or world
    return p
end

-- Pista reta, larga e continua: sem vãos entre plataformas.
local length=520
part("Pista principal",Vector3.new(length,2,52),Vector3.new(length/2-20,0,0),Color3.fromRGB(65,72,88),Enum.Material.Asphalt)
for _,z in ipairs({-25,25}) do
    part("Borda lateral",Vector3.new(length,0.6,1),Vector3.new(length/2-20,1.2,z),Color3.fromRGB(40,205,230),Enum.Material.Neon)
end
-- Faixas de orientacao discretas.
for x=12,490,24 do
    part("Faixa da pista",Vector3.new(9,0.12,0.35),Vector3.new(x,1.08,0),Color3.fromRGB(185,195,210),Enum.Material.Neon)
end

-- Predios baixos e afastados, sem invadir a pista.
for i=0,10 do
    local x=i*48
    local h=24+(i%3)*8
    for _,z in ipairs({-48,48}) do
        part("Predio",Vector3.new(35,h,28),Vector3.new(x,h/2-5,z),Color3.fromRGB(48,58,78),Enum.Material.Concrete)
        for row=1,3 do
            for col=-1,1 do
                part("Janela",Vector3.new(4,3,0.2),Vector3.new(x+col*9,row*7-2,z+(z<0 and 14.15 or -14.15)),
                    Color3.fromRGB(70,170,205),Enum.Material.Neon)
            end
        end
    end
end

local spawn=Instance.new("SpawnLocation")
spawn.Name="DOG_JUMP_SPAWN"; spawn.Size=Vector3.new(8,1,8)
spawn.Position=Vector3.new(-8,2,0); spawn.Anchored=true
spawn.Neutral=true; spawn.Duration=0; spawn.Color=Color3.fromRGB(70,220,145)
spawn.Parent=world

-- Obstaculos poucos, baixos e alternados: sempre sobra passagem larga.
for i,x in ipairs({65,125,190,255,320,385,450}) do
    local z=(i%2==0) and 12 or -12
    part("Obstaculo baixo",Vector3.new(6,3,7),Vector3.new(x,2.5,z),Color3.fromRGB(255,125,75),Enum.Material.SmoothPlastic)
end

-- Moedas em linha simples, sem espalhar pela tela.
local function makeCoin(pos)
    local coin=part("Moeda",Vector3.new(0.4,2,2),pos,Color3.fromRGB(255,200,45),Enum.Material.Neon)
    coin.Shape=Enum.PartType.Cylinder
    coin.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.rad(90))
    coin.CanCollide=false
    local glow=Instance.new("PointLight"); glow.Color=coin.Color; glow.Range=7; glow.Brightness=0.8; glow.Parent=coin
    local used=false
    coin.Touched:Connect(function(hit)
        if used then return end
        local char=hit:FindFirstAncestorOfClass("Model")
        local plr=char and Players:GetPlayerFromCharacter(char)
        local stats=plr and plr:FindFirstChild("leaderstats")
        local coins=stats and stats:FindFirstChild("Moedas")
        if coins then used=true; coins.Value+=C.coinReward; coin:Destroy() end
    end)
end
for x=25,490,18 do makeCoin(Vector3.new(x,3.5,0)) end

-- Placa simples no comeco.
local sign=part("Instrucoes",Vector3.new(20,7,1),Vector3.new(2,7,-29),Color3.fromRGB(25,32,48))
local gui=Instance.new("SurfaceGui"); gui.Face=Enum.NormalId.Front; gui.Parent=sign
local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
label.Text="DOG-JUMP\nCorra em frente e pule os obstaculos!\nPegue as moedas. Fuja do T-Rex."
label.TextColor3=Color3.new(1,1,1); label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Parent=gui

-- T-Rex compacto e mais lento, sempre atras do jogador.
local rex=Instance.new("Model"); rex.Name="T_REX_PERSEGUIDOR"; rex.Parent=world
local rexParts={}
local origin=Vector3.new(-35,5,0)
local function rexPart(name,size,offset,color,shape)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Shape=shape or Enum.PartType.Block
    p.Anchored=true; p.CanCollide=false; p.Color=color or Color3.fromRGB(55,145,75)
    p.Material=Enum.Material.SmoothPlastic; p.Parent=rex
    table.insert(rexParts,{p=p,offset=CFrame.new(offset)})
end
rexPart("Corpo",Vector3.new(6,5,10),Vector3.new(0,0,1))
rexPart("Cabeca",Vector3.new(5,4,5),Vector3.new(0,2,-7))
rexPart("Focinho",Vector3.new(5,2,3),Vector3.new(0,0,-10),Color3.fromRGB(75,170,85))
rexPart("Cauda",Vector3.new(3,2,7),Vector3.new(0,0,9))
rexPart("Perna",Vector3.new(2,3,3),Vector3.new(-1.5,-4,3))
rexPart("Perna",Vector3.new(2,3,3),Vector3.new(1.5,-4,3))
for _,side in ipairs({-1,1}) do
    rexPart("Olho",Vector3.new(0.7,0.7,0.7),Vector3.new(side*1.5,3,-8),Color3.fromRGB(255,225,65),Enum.PartType.Ball)
end
local rexPos=origin
local function moveRex(pos)
    local cf=CFrame.lookAt(pos,pos+Vector3.new(1,0,0))
    for _,v in ipairs(rexParts) do if v.p.Parent then v.p.CFrame=cf*v.offset end end
end
moveRex(rexPos)
local catchTimes={}
RunService.Heartbeat:Connect(function(dt)
    local target,plr,best=nil,nil,math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        local ch=p.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
        local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health>0 then
            local d=(root.Position-rexPos).Magnitude
            if d<best then best=d; target=root; plr=p end
        end
    end
    if target then
        local goal=Vector3.new(math.max(-35,target.Position.X-13),5,0)
        local delta=goal-rexPos
        if delta.Magnitude>0.1 then
            rexPos+=delta.Unit*math.min(delta.Magnitude,C.rexSpeed*dt)
            moveRex(rexPos)
        end
        if best<C.catch and os.clock()-(catchTimes[plr] or 0)>3 then
            catchTimes[plr]=os.clock()
            if plr:GetAttribute("DJ_Shield") then plr:SetAttribute("DJ_Shield",false)
            else
                local hum=plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.Health=0 end
            end
        end
    end
end)

local function shop(name,pos,color,cost,callback)
    local stand=part(name,Vector3.new(4,4,4),pos,color,Enum.Material.Neon)
    local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Comprar ("..cost.." moedas)"
    prompt.ObjectText=name; prompt.HoldDuration=0.2; prompt.MaxActivationDistance=10
    prompt.RequiresLineOfSight=false; prompt.Parent=stand
    prompt.Triggered:Connect(function(p)
        local stats=p:FindFirstChild("leaderstats"); local coins=stats and stats:FindFirstChild("Moedas")
        if coins and coins.Value>=cost then coins.Value-=cost; callback(p) end
    end)
end
shop("Super pulo",Vector3.new(10,4,-17),Color3.fromRGB(65,175,255),10,function(p)
    p:SetAttribute("DJ_Super",true)
    local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid"); if h then h.JumpPower=82 end
end)
shop("Escudo",Vector3.new(18,4,-17),Color3.fromRGB(70,220,145),15,function(p) p:SetAttribute("DJ_Shield",true) end)
shop("Bandana",Vector3.new(26,4,-17),Color3.fromRGB(245,90,125),8,function(p) p:SetAttribute("DJ_Bandana",true) end)

local function setupPlayer(p)
    if p:FindFirstChild("leaderstats") then return end
    local stats=Instance.new("Folder"); stats.Name="leaderstats"; stats.Parent=p
    local coins=Instance.new("IntValue"); coins.Name="Moedas"; coins.Value=0; coins.Parent=stats
    p:SetAttribute("DJ_Shield",false); p:SetAttribute("DJ_Super",false); p:SetAttribute("DJ_Bandana",false)
    p.CameraMode=Enum.CameraMode.Classic
    p.CameraMinZoomDistance=10; p.CameraMaxZoomDistance=18
    p.CharacterAdded:Connect(function(char)
        local h=char:WaitForChild("Humanoid",10)
        if h then h.WalkSpeed=C.speed; h.UseJumpPower=true; h.JumpPower=p:GetAttribute("DJ_Super") and 82 or C.jump end
    end)
end
Players.PlayerAdded:Connect(setupPlayer)
for _,p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
print("DOG-JUMP facil carregado.")
