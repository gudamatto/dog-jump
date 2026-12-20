-- DOG-JUMP | Passarela continua sobre o Obby existente
-- Instale como Script em ServerScriptService e teste em uma copia do template.
-- O script NAO remove nem move pecas originais. Cria pontes entre plataformas
-- que estejam alinhadas no eixo horizontal dominante de Workspace.ObbyStructure.

local Workspace = game:GetService("Workspace")
local structure = Workspace:FindFirstChild("ObbyStructure")
if not structure then
    warn("[DOG-JUMP] ObbyStructure nao encontrado.")
    return
end

local parts = {}
for _, obj in ipairs(structure:GetDescendants()) do
    if obj:IsA("BasePart") and obj.Size.Y < 20 then
        table.insert(parts, obj)
    end
end
if #parts < 2 then
    warn("[DOG-JUMP] Poucas plataformas encontradas.")
    return
end

local minX,maxX,minZ,maxZ = math.huge,-math.huge,math.huge,-math.huge
for _,p in ipairs(parts) do
    minX=math.min(minX,p.Position.X); maxX=math.max(maxX,p.Position.X)
    minZ=math.min(minZ,p.Position.Z); maxZ=math.max(maxZ,p.Position.Z)
end
local axis = (maxX-minX >= maxZ-minZ) and "X" or "Z"

table.sort(parts,function(a,b)
    if axis=="X" then return a.Position.X < b.Position.X end
    return a.Position.Z < b.Position.Z
end)

local folder = Workspace:FindFirstChild("DOG_JUMP_BRIDGES")
if folder then folder:Destroy() end
folder=Instance.new("Folder"); folder.Name="DOG_JUMP_BRIDGES"; folder.Parent=Workspace

local added=0
for i=1,#parts-1 do
    local a,b=parts[i],parts[i+1]
    local delta=b.Position-a.Position
    local horizontal=Vector3.new(delta.X,0,delta.Z)
    local distance=horizontal.Magnitude
    -- Ignora pecas quase sobrepostas e saltos enormes que provavelmente sao
    -- plataformas de outro ramo/andar do obby.
    if distance > 9 and distance < 55 and math.abs(delta.Y) < 12 then
        local mid=(a.Position+b.Position)/2
        local direction=horizontal.Unit
        local length=distance+5
        local bridge=Instance.new("Part")
        bridge.Name="Passarela DOG-JUMP"
        bridge.Anchored=true
        bridge.Size=Vector3.new(18,1.2,length)
        bridge.Material=Enum.Material.Asphalt
        bridge.Color=Color3.fromRGB(65,72,86)
        bridge.TopSurface=Enum.SurfaceType.Smooth
        bridge.BottomSurface=Enum.SurfaceType.Smooth
        bridge.CFrame=CFrame.lookAt(Vector3.new(mid.X,mid.Y-((a.Size.Y+b.Size.Y)/4),mid.Z),
            Vector3.new(mid.X,mid.Y-((a.Size.Y+b.Size.Y)/4),mid.Z)+direction)
        bridge.Parent=folder
        added+=1
    end
end
print("[DOG-JUMP] " .. added .. " trechos de passarela criados. Pecas originais preservadas.")
