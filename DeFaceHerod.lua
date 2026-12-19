-- DeFaceHerod: standalone test GUI for your own Roblox experience.
-- Add this file as a LocalScript under StarterPlayer > StarterPlayerScripts.
-- Test actions are intentionally restricted to Roblox Studio.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	warn("DeFaceHerod test GUI runs only in Roblox Studio.")
	return
end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("DeFaceHerodTestGui")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeFaceHerodTestGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(300, 250)
panel.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

local function addLabel(text, order)
	local label = Instance.new("TextLabel")
	label.LayoutOrder = order
	label.Size = UDim2.new(0.9, 0, 0, 38)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.Text = text
	label.TextColor3 = Color3.fromRGB(245, 245, 250)
	label.TextSize = 16
	label.Parent = panel
	return label
end

local function addButton(text, order, callback)
	local button = Instance.new("TextButton")
	button.LayoutOrder = order
	button.Size = UDim2.new(0.86, 0, 0, 34)
	button.BackgroundColor3 = Color3.fromRGB(75, 85, 125)
	button.AutoButtonColor = true
	button.Font = Enum.Font.Gotham
	button.Text = text
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 14
	button.Parent = panel

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	corner.Parent = button

	button.Activated:Connect(callback)
	return button
end

addLabel("DeFaceHerod — Studio тесты", 1)

addButton("Вылечить персонажа", 2, function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Health = humanoid.MaxHealth
	end
end)

addButton("Телепорт: тестовая точка", 3, function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CFrame.new(0, 8, 0)
	end
end)

addButton("Создать локальный тестовый блок", 4, function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local block = Instance.new("Part")
	block.Name = "DeFaceHerodTestBlock"
	block.Size = Vector3.new(4, 4, 4)
	block.Anchored = true
	block.Color = Color3.fromRGB(255, 170, 70)
	block.CFrame = root.CFrame * CFrame.new(0, 0, -8)
	block.Parent = workspace
end)

addButton("Сбросить персонажа", 5, function()
	player:LoadCharacter()
end)

addButton("Закрыть меню", 6, function()
	screenGui:Destroy()
end)
