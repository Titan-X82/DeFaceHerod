local Config = {}

-- ID пользователей, которым разрешён доступ к тестовой консоли.
-- Во время Studio-тестирования доступ дополнительно проверяется через RunService:IsStudio().
Config.AdminUserIds = {
	[1] = true,
}

Config.TestLocations = {
	Spawn = CFrame.new(0, 5, 0),
	Arena = CFrame.new(100, 5, 0),
}

Config.DebugPrefix = "[DeFaceHerod]"

return Config
