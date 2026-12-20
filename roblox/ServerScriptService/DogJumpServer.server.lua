-- DOG-JUMP Roblox | Mundo, moedas, loja, salvamento e perseguidor
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("DogJumpConfig"))
local store = DataStoreService:GetDataStore(Config.DataStoreName)

local remotes = ReplicatedStorage:FindFirstChild("DogJumpRemotes") or Instance.new("Folder")
remotes.Name = "DogJumpRemotes"
remotes.Parent = ReplicatedStorage

local shopFunction = remotes:FindFirstChild("BuyItem") or Instance.new("RemoteFunction")
shopFunction.Name = "BuyItem"
shopFunction.Parent = remotes

local noticeEvent = remotes:FindFirstChild("Notice") or Instance.new("RemoteEvent")
noticeEvent.Name = "Notice"
noticeEvent.Parent = remotes

local world = workspace:FindFirstChild("DOG-JUMP World") or Instance.new("Folder")
world.Name = "DOG-JUMP World"
world.Parent = workspace

local function part(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function makeWorld()
	if world:GetAttribute("Built") then return end
	world:SetAttribute("Built", true)

	part(world, "Base", Vector3.new(2100, 4, 90), CFrame.new(900, -4, 0), Color3.fromRGB(91, 174, 83), Enum.Material.Grass)
	for i = 0, 19 do
		local x = i * Config.RoofLength
		local roof = part(world, "Rooftop_" .. i, Vector3.new(Config.RoofLength - 3, 3, Config.RoofWidth),
			CFrame.new(x, Config.RoofHeight, 0), Color3.fromRGB(198, 83, 65), Enum.Material.Brick)
		roof:SetAttribute("SafeRoof", true)

		-- Obstáculos variados em cima dos telhados
		if i > 0 and i % 2 == 0 then
			local z = (i % 4 == 0) and -7 or 7
			local obstacle = part(world, "Chimney", Vector3.new(7, 6, 7),
				CFrame.new(x + 25, Config.RoofHeight + 4.5, z), Color3.fromRGB(125, 75, 58), Enum.Material.Brick)
			obstacle.CanCollide = true
		elseif i > 0 and i % 3 == 0 then
			part(world, "WaterTank", Vector3.new(8, 5, 8),
				CFrame.new(x + 32, Config.RoofHeight + 3.5, -6), Color3.fromRGB(70, 150, 190), Enum.Material.Metal)
		end

		-- Moedas em pequenos grupos
		for j = 1, 3 do
			local coin = part(world, "Coin", Vector3.new(3, 3, 0.7),
				CFrame.new(x + 12 + j * 9, Config.RoofHeight + 5, 0) * CFrame.Angles(0, 0, math.rad(90)),
				Color3.fromRGB(255, 205, 48), Enum.Material.Neon)
			coin.Shape = Enum.PartType.Cylinder
			coin.CanCollide = false
			coin:SetAttribute("Coin", true)
			local light = Instance.new("PointLight")
			light.Color = coin.Color
			light.Range = 8
			light.Brightness = 0.8
			light.Parent = coin
			coin.Touched:Connect(function(hit)
				local character = hit:FindFirstAncestorOfClass("Model")
				local player = character and Players:GetPlayerFromCharacter(character)
				if player and coin:GetAttribute("Available") ~= false then
					coin:SetAttribute("Available", false)
					local stats = player:FindFirstChild("leaderstats")
					local value = stats and stats:FindFirstChild("Moedas")
					if value then value.Value += Config.CoinReward end
					coin.Transparency = 1
					light.Enabled = false
					task.delay(8, function()
						if coin.Parent then
							coin.Transparency = 0
							light.Enabled = true
							coin:SetAttribute("Available", true)
						end
					end)
				end
			end)
		end
	end

	-- Linha de partida e sinalização
	part(world, "StartMarker", Vector3.new(3, 22, 36), CFrame.new(-8, 11, 0), Color3.fromRGB(255, 220, 75), Enum.Material.Neon)
	local sign = part(world, "DOG-JUMP Sign", Vector3.new(28, 12, 1), CFrame.new(-20, 34, -23), Color3.fromRGB(58, 135, 75))
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "DOG-JUMP"
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = gui
end

local function createTrex()
	local model = world:FindFirstChild("T-Rex")
	if model then return model end
	model = Instance.new("Model")
	model.Name = "T-Rex"
	model.Parent = world
	local body = part(model, "Body", Vector3.new(16, 12, 8), CFrame.new(-100, 29, 0), Color3.fromRGB(66, 135, 66))
	local head = part(model, "Head", Vector3.new(9, 8, 8), CFrame.new(-88, 34, 0), Color3.fromRGB(77, 155, 72))
	part(model, "Jaw", Vector3.new(8, 2, 7), CFrame.new(-86, 29, 0), Color3.fromRGB(230, 225, 185))
	part(model, "Tail", Vector3.new(15, 3, 4), CFrame.new(-115, 27, 0), Color3.fromRGB(55, 115, 57))
	part(model, "LegLeft", Vector3.new(4, 10, 4), CFrame.new(-104, 20, -3), Color3.fromRGB(55, 115, 57))
	part(model, "LegRight", Vector3.new(4, 10, 4), CFrame.new(-96, 20, 3), Color3.fromRGB(55, 115, 57))
	local eye = part(model, "Eye", Vector3.new(1.2, 1.2, 1.2), CFrame.new(-84, 36, -3.8), Color3.fromRGB(255, 220, 55), Enum.Material.Neon)
	eye.Shape = Enum.PartType.Ball
	model.PrimaryPart = body
	return model
end

makeWorld()
local trex = createTrex()
local playerData = {}

local function applyCosmetics(player, character)
	local data = playerData[player]
	if not data then return end
	local head = character:FindFirstChild("Head")
	if data.bandana and head and not character:FindFirstChild("DOG-JUMP Bandana") then
		local band = Instance.new("Part")
		band.Name = "DOG-JUMP Bandana"
		band.Size = Vector3.new(2.2, 0.35, 1.5)
		band.Color = Color3.fromRGB(255, 70, 95)
		band.Material = Enum.Material.SmoothPlastic
		band.CanCollide = false
		band.Massless = true
		band.CFrame = head.CFrame * CFrame.new(0, -0.15, 0)
		band.Parent = character
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = head
		weld.Part1 = band
		weld.Parent = band
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = data.superJump and Config.SuperJumpPower or Config.NormalJumpPower
	end
end

local function save(player)
	local data = playerData[player]
	if not data then return end
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Moedas")
	if coins then data.coins = coins.Value end
	pcall(function() store:SetAsync("p_" .. player.UserId, data) end)
end

Players.PlayerAdded:Connect(function(player)
	local data = {coins = Config.StartCoins, bandana = false, superJump = false, shield = 0}
	local ok, saved = pcall(function() return store:GetAsync("p_" .. player.UserId) end)
	if ok and type(saved) == "table" then
		data.coins = tonumber(saved.coins) or data.coins
		data.bandana = saved.bandana == true
		data.superJump = saved.superJump == true
		data.shield = math.clamp(tonumber(saved.shield) or 0, 0, 1)
	end
	playerData[player] = data

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local coins = Instance.new("IntValue")
	coins.Name = "Moedas"
	coins.Value = data.coins
	coins.Parent = stats

	player.CharacterAdded:Connect(function(character)
		task.wait(0.4)
		applyCosmetics(player, character)
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then root.CFrame = CFrame.new(0, Config.RoofHeight + 7, 0) end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	save(player)
	playerData[player] = nil
end)

shopFunction.OnServerInvoke = function(player, item)
	local data = playerData[player]
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Moedas")
	if not data or not coins then return false, "Dados indisponíveis." end

	local prices = {Bandana = Config.BandanaPrice, SuperJump = Config.SuperJumpPrice, Shield = Config.ShieldPrice}
	local price = prices[item]
	if not price then return false, "Item inválido." end
	if item == "Bandana" and data.bandana then return false, "Você já tem a bandana." end
	if item == "SuperJump" and data.superJump then return false, "Você já tem o superpulo." end
	if item == "Shield" and data.shield > 0 then return false, "Seu escudo já está disponível." end
	if coins.Value < price then return false, "Moedas insuficientes." end

	coins.Value -= price
	if item == "Bandana" then data.bandana = true end
	if item == "SuperJump" then
		data.superJump = true
		if player.Character then applyCosmetics(player, player.Character) end
	end
	if item == "Shield" then data.shield = 1 end
	save(player)
	noticeEvent:FireClient(player, "Compra realizada: " .. item .. "!")
	return true, "Compra realizada!"
end

-- O T-Rex acompanha o jogador mais próximo por trás, sem controlar o personagem.
RunService.Heartbeat:Connect(function(dt)
	local targetRoot
	local bestDistance = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 then
			local distance = (root.Position - trex.PrimaryPart.Position).Magnitude
			if distance < bestDistance then bestDistance = distance; targetRoot = root end
		end
	end
	if targetRoot then
		local current = trex:GetPivot()
		local target = Vector3.new(targetRoot.Position.X - 10, targetRoot.Position.Y + 2, targetRoot.Position.Z)
		local nextPos = current.Position:Lerp(target, math.clamp(dt * 0.35, 0, 1))
		trex:PivotTo(CFrame.lookAt(nextPos, nextPos + Vector3.new(1, 0, 0)))
		if bestDistance < Config.TrexCatchDistance + 55 then
			local player = Players:GetPlayerFromCharacter(targetRoot.Parent)
			local data = player and playerData[player]
			if data and data.shield > 0 then
				data.shield = 0
				trex:PivotTo(CFrame.new(targetRoot.Position.X - 85, targetRoot.Position.Y + 2, targetRoot.Position.Z))
				noticeEvent:FireClient(player, "🛡️ Escudo bloqueou o T-Rex!")
			elseif bestDistance < Config.TrexCatchDistance then
				local humanoid = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
				if humanoid then humanoid.Health = 0 end
			end
		end
	end
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do save(player) end
end)
