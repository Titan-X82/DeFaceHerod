local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local config = require(ReplicatedStorage:WaitForChild("DeFaceHerod"):WaitForChild("Config"))
local remote = ReplicatedStorage:WaitForChild("DeFaceHerodConsole")

local screen = Instance.new("ScreenGui")
screen.Name = "DeFaceHerodConsole"
screen.ResetOnSpawn = false
screen.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(320, 260)
panel.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
panel.Parent = screen

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 42)
title.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
title.Text = "DeFaceHerod — тестовая консоль"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 16
title.Font = Enum.Font.GothamMedium
title.Parent = panel

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = panel
layout.SortOrder = Enum.SortOrder.LayoutOrder

title.LayoutOrder = 0

local function makeButton(text, action, argument)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0.82, 0, 0, 36)
	button.Text = text
	button.TextSize = 15
	button.Font = Enum.Font.Gotham
	button.TextColor3 = Color3.new(1, 1, 1)
	button.BackgroundColor3 = Color3.fromRGB(70, 62, 96)
	button.AutoButtonColor = true
	button.LayoutOrder = 1
	button.Parent = panel

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 7)
	buttonCorner.Parent = button

	button.Activated:Connect(function()
		remote:FireServer(action, argument)
	end)
end

makeButton("Телепорт: Spawn", "Teleport", "Spawn")
makeButton("Телепорт: Arena", "Teleport", "Arena")
makeButton("Вылечить персонажа", "Heal")
makeButton("Создать тестовый объект", "SpawnDummy")
makeButton("Сбросить персонажа", "Reset")
