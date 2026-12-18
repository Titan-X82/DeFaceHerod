local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local config = require(ReplicatedStorage:WaitForChild("DeFaceHerod"):WaitForChild("Config"))

local remote = ReplicatedStorage:FindFirstChild("DeFaceHerodConsole")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "DeFaceHerodConsole"
	remote.Parent = ReplicatedStorage
end

local function isAuthorized(player)
	if not RunService:IsStudio() and not config.AdminUserIds[player.UserId] then
		return false
	end

	return config.AdminUserIds[player.UserId] or RunService:IsStudio()
end

local function getHumanoid(player)
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChildOfClass("Humanoid")
end

remote.OnServerEvent:Connect(function(player, action, argument)
	if not isAuthorized(player) then
		warn(config.DebugPrefix, "Неавторизованная попытка команды:", player.Name)
		return
	end

	if action == "Teleport" and typeof(argument) == "string" then
		local location = config.TestLocations[argument]
		local character = player.Character
		if location and character then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				root.CFrame = location
			end
		end
	elseif action == "Heal" then
		local humanoid = getHumanoid(player)
		if humanoid then
			humanoid.Health = humanoid.MaxHealth
		end
	elseif action == "Reset" then
		player:LoadCharacter()
	elseif action == "SpawnDummy" then
		local humanoid = getHumanoid(player)
		if humanoid then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				local dummy = Instance.new("Part")
				dummy.Name = "TestDummy"
				dummy.Size = Vector3.new(4, 4, 4)
				dummy.Anchored = true
				dummy.Color = Color3.fromRGB(255, 180, 60)
				dummy.Position = root.Position + root.CFrame.LookVector * 8
				dummy.Parent = workspace
			end
		end
	end
end)
