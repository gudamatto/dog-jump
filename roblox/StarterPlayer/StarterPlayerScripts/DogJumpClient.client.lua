-- DOG-JUMP Roblox | Interface, câmera em terceira pessoa e controles
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("DogJumpRemotes")
local buyItem = remotes:WaitForChild("BuyItem")
local noticeEvent = remotes:WaitForChild("Notice")

player.CameraMode = Enum.CameraMode.Classic
player.CameraMinZoomDistance = 8
player.CameraMaxZoomDistance = 18

local gui = Instance.new("ScreenGui")
gui.Name = "DOG-JUMP HUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(object, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = object
end

local function label(parent, text, size, position, fontSize)
	local l = Instance.new("TextLabel")
	l.Size = size
	l.Position = position
	l.BackgroundColor3 = Color3.fromRGB(48, 119, 68)
	l.BackgroundTransparency = 0.08
	l.Text = text
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = false
	l.TextSize = fontSize
	l.Font = Enum.Font.GothamBold
	l.Parent = parent
	corner(l, 12)
	return l
end

local title = label(gui, "🐶 DOG-JUMP", UDim2.fromOffset(210, 48), UDim2.fromOffset(16, 14), 22)
local coinLabel = label(gui, "🪙 0", UDim2.fromOffset(130, 42), UDim2.fromOffset(16, 70), 20)
local hint = label(gui, "Pule os obstáculos e fuja do T-Rex!", UDim2.fromOffset(310, 36), UDim2.new(0.5, -155, 14, 0), 15)

local shopButton = Instance.new("TextButton")
shopButton.Size = UDim2.fromOffset(120, 44)
shopButton.Position = UDim2.new(1, -136, 14, 0)
shopButton.BackgroundColor3 = Color3.fromRGB(255, 195, 55)
shopButton.Text = "🛒 LOJA"
shopButton.TextColor3 = Color3.fromRGB(55, 43, 20)
shopButton.TextSize = 18
shopButton.Font = Enum.Font.GothamBlack
shopButton.Parent = gui
corner(shopButton, 12)

local shop = Instance.new("Frame")
shop.Name = "Shop"
shop.Size = UDim2.fromOffset(320, 250)
shop.Position = UDim2.new(0.5, -160, 0.5, -125)
shop.BackgroundColor3 = Color3.fromRGB(238, 255, 218)
shop.Visible = false
shop.Parent = gui
corner(shop, 18)

local shopTitle = label(shop, "🛒 LOJA DOG-JUMP", UDim2.new(1, -20, 0, 42), UDim2.fromOffset(10, 10), 19)
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -45, 0, 12)
close.BackgroundColor3 = Color3.fromRGB(225, 90, 75)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBlack
close.TextSize = 18
close.Parent = shop
corner(close, 10)

local status = label(shop, "Escolha uma melhoria", UDim2.new(1, -20, 0, 30), UDim2.fromOffset(10, 55), 13)
status.TextColor3 = Color3.fromRGB(48, 90, 55)
status.BackgroundColor3 = Color3.fromRGB(211, 239, 185)

local function purchaseButton(text, item, y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -24, 0, 42)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = Color3.fromRGB(255, 198, 62)
	b.Text = text
	b.TextColor3 = Color3.fromRGB(55, 43, 20)
	b.TextSize = 16
	b.Font = Enum.Font.GothamBold
	b.Parent = shop
	corner(b, 10)
	b.Activated:Connect(function()
		local ok, message = buyItem:InvokeServer(item)
		status.Text = message or (ok and "Comprado!" or "Não foi possível comprar.")
	end)
end

purchaseButton("🎀 Bandana — 5 moedas", "Bandana", 94)
purchaseButton("🚀 Superpulo — 8 moedas", "SuperJump", 142)
purchaseButton("🛡️ Escudo — 10 moedas", "Shield", 190)

shopButton.Activated:Connect(function() shop.Visible = not shop.Visible end)
close.Activated:Connect(function() shop.Visible = false end)

local function jumpAction(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then humanoid.Jump = true end
	end
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("DOGJUMP_Jump", jumpAction, true, Enum.KeyCode.Space, Enum.KeyCode.W, Enum.KeyCode.Up)
ContextActionService:SetTitle("DOGJUMP_Jump", "PULAR")
ContextActionService:SetPosition("DOGJUMP_Jump", UDim2.new(1, -115, 1, -155))

local stats = player:WaitForChild("leaderstats")
local coins = stats:WaitForChild("Moedas")
local function updateCoins() coinLabel.Text = "🪙 " .. tostring(coins.Value) end
coins:GetPropertyChangedSignal("Value"):Connect(updateCoins)
updateCoins()

noticeEvent.OnClientEvent:Connect(function(message)
	status.Text = message
	hint.Text = message
	task.delay(3, function()
		hint.Text = "Pule os obstáculos e fuja do T-Rex!"
	end)
end)

player.CharacterAdded:Connect(function(character)
	task.wait(0.5)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 25
		humanoid.UseJumpPower = true
	end
end)
