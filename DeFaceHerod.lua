-- DaHood Edition v5.2 — Delta Executor
-- Compact draggable UI, corner toggle, ESP toggle in Aura
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local игрок = Players.LocalPlayer
local playerGui = игрок:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("MurderHubDH") then playerGui.MurderHubDH:Destroy() end

-- ============================================================
-- КОНФИГ
-- ============================================================
local cfg = {
    esp = false, hitbox = false, speed = false, speedVal = 16,
    killAura = false, autoFarm = false, autoAttack = false,
    autoBuy = false, autoBuyItem = "Surgeon Mask",
    autoTP = false, antiStomp = true, silentAim = false, aimlock = false,
    fly = false, noclip = false, infiniteJump = false,
    lowGraphics = false, hidescreen = false, language = "ru",
    altAttackMode = "Heavy", altAttackPos = "Sky",
    altTPMode = "Knock", altFlyMode = "Hover", altWeapon = "LMG", altShootMode = "Sky",
    attackPrediction = true, gunPrediction = true, resolver = true,
    customPrefix = "!", customName = "Master", standMode = "Star Platinum: OverHeaven",
    spawnPoint = "Downhill_Rooftop", summonPose = "Pose1", summonMusic = false,
    prediction = 0.165,
}

local function saveCfg()
    if writefile then pcall(function() writefile("MurderHubDH.json", HttpService:JSONEncode(cfg)) end) end
end

local function loadCfg()
    if isfile and isfile("MurderHubDH.json") then
        pcall(function()
            local data = HttpService:JSONDecode(readfile("MurderHubDH.json"))
            for k, v in pairs(data) do if cfg[k] ~= nil then cfg[k] = v end end
        end)
    end
end
loadCfg()

-- ============================================================
-- i18n
-- ============================================================
local lang = {
    ru = { title="MurderHub", console="Консоль", players="Игроки", troll="Троллинг", aura="Аура", settings="Настройки", esp="ESP", killaura="Kill Aura", autofarm="AutoFarm", autobuy="AutoBuy", autotp="AutoTP", antistomp="AntiStomp", silentaim="Silent Aim", aimlock="AimLock", fly="Fly", noclip="Noclip", infjump="Infinite Jump", hitbox="Hitbox", speed="Speed", search="Поиск...", run="Run", clear="Clear", stop="Стоп", invis="Невидимость", crosshair="Прицел", save="Сохранить" },
    en = { title="MurderHub", console="Console", players="Players", troll="Trolling", aura="Aura", settings="Settings", esp="ESP", killaura="Kill Aura", autofarm="AutoFarm", autobuy="AutoBuy", autotp="AutoTP", antistomp="AntiStomp", silentaim="Silent Aim", aimlock="AimLock", fly="Fly", noclip="Noclip", infjump="Infinite Jump", hitbox="Hitbox", speed="Speed", search="Search...", run="Run", clear="Clear", stop="Stop", invis="Invisibility", crosshair="Crosshair", save="Save" },
}
for _, code in ipairs({"de","fr","es","pt","it","pl","tr","uk","kk","ar","hi","zh","ja","ko","id"}) do lang[code] = lang.en end
local function L(key) local t = lang[cfg.language] or lang.en; return t[key] or lang.en[key] or key end

-- ============================================================
-- GUI
-- ============================================================
local sg = Instance.new("ScreenGui")
sg.Name = "MurderHubDH"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(380, 300)
main.Position = UDim2.fromOffset(20, 20)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = sg

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1.5
stroke.Color = Color3.fromRGB(255, 0, 0)
stroke.Parent = main

RunService.RenderStepped:Connect(function()
    local t = tick() % 6
    stroke.Color = Color3.new(
        math.sin(t * 1.047) * 0.5 + 0.5,
        math.sin(t * 1.047 + 2.094) * 0.5 + 0.5,
        math.sin(t * 1.047 + 4.188) * 0.5 + 0.5
    )
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 28)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = L("title")
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local trayBtn = Instance.new("TextButton")
trayBtn.Size = UDim2.fromOffset(22, 22)
trayBtn.Position = UDim2.fromOffset(6, 4)
trayBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
trayBtn.BorderSizePixel = 0
trayBtn.Font = Enum.Font.GothamBold
trayBtn.TextSize = 14
trayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
trayBtn.Text = "M"
trayBtn.Visible = false
trayBtn.Parent = main
local trayCorner = Instance.new("UICorner")
trayCorner.CornerRadius = UDim.new(0, 5)
trayCorner.Parent = trayBtn

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(22, 22)
minimizeBtn.Position = UDim2.new(1, -28, 0, 4)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Text = "—"
minimizeBtn.Parent = main
local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = minimizeBtn

local body = Instance.new("Frame")
body.Name = "Body"
body.Size = UDim2.new(1, 0, 1, -28)
body.Position = UDim2.fromOffset(0, 28)
body.BackgroundTransparency = 1
body.Parent = main

local function setCollapsed(collapsed)
    body.Visible = not collapsed
    title.Visible = not collapsed
    minimizeBtn.Visible = not collapsed
    trayBtn.Visible = collapsed
    main.Size = collapsed and UDim2.fromOffset(34, 34) or UDim2.fromOffset(380, 300)
end

minimizeBtn.Activated:Connect(function() setCollapsed(true) end)
trayBtn.Activated:Connect(function() setCollapsed(false) end)

-- ============================================================
-- ВКЛАДКИ (3 строки по 5)
-- ============================================================
local tabs = {"console","players","troll","aura","settings"}
local tabButtons = {}
local panels = {}

for i, t in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(68, 22)
    btn.Position = UDim2.fromOffset(6 + (i - 1) * 72, 4)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.TextColor3 = Color3.fromRGB(220, 220, 230)
    btn.Text = L(t)
    btn.Parent = body
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = btn
    tabButtons[t] = btn

    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(1, -12, 1, -32)
    panel.Position = UDim2.fromOffset(6, 30)
    panel.BackgroundTransparency = 1
    panel.Visible = (t == "console")
    panel.Parent = body
    panels[t] = panel

    btn.Activated:Connect(function()
        for k, p in pairs(panels) do p.Visible = (k == t) end
        for k, b in pairs(tabButtons) do
            b.BackgroundColor3 = (k == t) and Color3.fromRGB(90, 74, 235) or Color3.fromRGB(40, 40, 50)
        end
    end)
end
tabButtons["console"].BackgroundColor3 = Color3.fromRGB(90, 74, 235)

-- ============================================================
-- КОНСОЛЬ
-- ============================================================
local consolePanel = panels["console"]

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -56, 0, 22)
searchBox.Position = UDim2.fromOffset(0, 0)
searchBox.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 11
searchBox.TextColor3 = Color3.fromRGB(220, 220, 225)
searchBox.PlaceholderText = L("search")
searchBox.Text = ""
searchBox.Parent = consolePanel
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 4)
sc.Parent = searchBox

local langToggle = Instance.new("TextButton")
langToggle.Size = UDim2.fromOffset(46, 22)
langToggle.Position = UDim2.new(1, -46, 0, 0)
langToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
langToggle.BorderSizePixel = 0
langToggle.Font = Enum.Font.GothamBold
langToggle.TextSize = 10
langToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
langToggle.Text = cfg.language:upper()
langToggle.Parent = consolePanel
local lc = Instance.new("UICorner")
lc.CornerRadius = UDim.new(0, 4)
lc.Parent = langToggle

langToggle.Activated:Connect(function()
    local order = {"ru","en","de","fr","es","pt","it","pl","tr","uk","kk","ar","hi","zh","ja","ko","id"}
    local idx = table.find(order, cfg.language) or 1
    cfg.language = order[(idx % #order) + 1]
    langToggle.Text = cfg.language:upper()
    title.Text = L("title")
    saveCfg()
end)

local funcList = Instance.new("ScrollingFrame")
funcList.Size = UDim2.new(1, 0, 0, 70)
funcList.Position = UDim2.fromOffset(0, 26)
funcList.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
funcList.BorderSizePixel = 0
funcList.ScrollBarThickness = 3
funcList.Parent = consolePanel
local flc = Instance.new("UICorner")
flc.CornerRadius = UDim.new(0, 4)
flc.Parent = funcList

local flLayout = Instance.new("UIListLayout")
flLayout.Padding = UDim.new(0, 1)
flLayout.Parent = funcList

local editorBg = Instance.new("Frame")
editorBg.Size = UDim2.new(1, 0, 1, -100)
editorBg.Position = UDim2.fromOffset(0, 100)
editorBg.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
editorBg.BorderSizePixel = 0
editorBg.Parent = consolePanel
local ebc = Instance.new("UICorner")
ebc.CornerRadius = UDim.new(0, 4)
ebc.Parent = editorBg

local редактор = Instance.new("TextBox")
редактор.Size = UDim2.new(1, -8, 1, -8)
редактор.Position = UDim2.fromOffset(4, 4)
редактор.BackgroundTransparency = 1
редактор.ClearTextOnFocus = false
редактор.MultiLine = true
редактор.Font = Enum.Font.Code
редактор.TextSize = 11
редактор.TextColor3 = Color3.fromRGB(220, 220, 225)
редактор.TextXAlignment = Enum.TextXAlignment.Left
редактор.TextYAlignment = Enum.TextYAlignment.Top
редактор.TextWrapped = false
редактор.PlaceholderText = 'print("Da Hood")'
редактор.Text = ""
редактор.Parent = editorBg

local runBtn = Instance.new("TextButton")
runBtn.Size = UDim2.fromOffset(44, 22)
runBtn.Position = UDim2.new(1, -44, 0, 0)
runBtn.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
runBtn.BorderSizePixel = 0
runBtn.Font = Enum.Font.GothamBold
runBtn.TextSize = 10
runBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
runBtn.Text = L("run")
runBtn.Parent = consolePanel
local rc = Instance.new("UICorner")
rc.CornerRadius = UDim.new(0, 4)
rc.Parent = runBtn

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.fromOffset(44, 22)
clearBtn.Position = UDim2.new(1, -90, 0, 0)
clearBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
clearBtn.BorderSizePixel = 0
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 10
clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearBtn.Text = L("clear")
clearBtn.Parent = consolePanel
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 4)
cc.Parent = clearBtn

local funcDB = {
    {en="print",ru="печать"}, {en="warn",ru="предупредить"},
    {en="Teleport",ru="телепорт"}, {en="KillAura",ru="аура"},
    {en="AutoFarm",ru="автофарм"}, {en="AutoBuy",ru="автопокупка"},
}
local function renderFuncs(filter)
    for _, c in ipairs(funcList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    local mode = cfg.language
    for _, f in ipairs(funcDB) do
        local name = (mode == "ru") and f.ru or f.en
        local alt = (mode == "ru") and f.en or f.ru
        if filter == "" or name:lower():find(filter:lower(), 1, true) or alt:lower():find(filter:lower(), 1, true) then
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, -4, 0, 18)
            b.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
            b.BorderSizePixel = 0
            b.Font = Enum.Font.Code
            b.TextSize = 10
            b.TextColor3 = Color3.fromRGB(210, 210, 220)
            b.Text = name
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Parent = funcList
            b.Activated:Connect(function() редактор.Text = редактор.Text .. "\n" .. name .. "()" end)
        end
    end
    funcList.CanvasSize = UDim2.new(0, 0, 0, flLayout.AbsoluteContentSize.Y + 2)
end
renderFuncs("")
searchBox.FocusLost:Connect(function(enter) if enter then renderFuncs(searchBox.Text) end end)
clearBtn.Activated:Connect(function() редактор.Text = "" end)
runBtn.Activated:Connect(function()
    local src = редактор.Text
    if src == "" then return end
    local ok, err = pcall(function()
        local chunk = loadstring(src)
        if chunk then chunk() end
    end)
    if not ok then warn(err) end
end)

-- ============================================================
-- СПИСКИ ИГРОКОВ
-- ============================================================
local function makePlayerList(parent, pos, size, interval, onClick)
    local box = Instance.new("Frame")
    box.Size = size
    box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    box.BorderSizePixel = 0
    box.Parent = parent
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 4)
    bc.Parent = box

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -4, 1, -4)
    scroll.Position = UDim2.fromOffset(2, 2)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.Parent = box

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 1)
    layout.Parent = scroll

    local function refresh()
        for _, c in ipairs(scroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= игрок then
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, -2, 0, 18)
                b.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
                b.BorderSizePixel = 0
                b.Font = Enum.Font.Gotham
                b.TextSize = 10
                b.TextColor3 = Color3.fromRGB(220, 220, 225)
                b.Text = target.Name
                b.TextXAlignment = Enum.TextXAlignment.Left
                b.Parent = scroll
                b.Activated:Connect(function() onClick(target) end)
            end
        end
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 2)
    end

    refresh()
    task.spawn(function()
        while box.Parent do
            task.wait(interval)
            if not box.Parent then break end
            refresh()
        end
    end)
    return box
end

local function tpTo(target)
    local char = игрок.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local troot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if root and troot then root.CFrame = troot.CFrame + Vector3.new(0, 3, 0) end
end

makePlayerList(panels["players"], UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0), 300, tpTo)

-- ============================================================
-- ТРОЛЛИНГ
-- ============================================================
local trollPanel = panels["troll"]
local selectedTarget, activeFling

local function startFling(target)
    activeFling = true
    task.spawn(function()
        while activeFling and target and target.Parent and target.Character do
            local root = target.Character:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = root.CFrame * CFrame.Angles(math.random()*6, math.random()*6, math.random()*6)
                root.Velocity = Vector3.new(math.random(-300,300), math.random(-50,300), math.random(-300,300))
            end
            task.wait(0.1)
        end
        activeFling = false
    end)
end

makePlayerList(trollPanel, UDim2.fromOffset(0, 0), UDim2.new(0.5, 0, 0.7, 0), 180, function(target)
    selectedTarget = target
    startFling(target)
end)

local stopFlingBtn = Instance.new("TextButton")
stopFlingBtn.Size = UDim2.fromOffset(70, 20)
stopFlingBtn.Position = UDim2.new(0.52, 2, 0, 0)
stopFlingBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
stopFlingBtn.BorderSizePixel = 0
stopFlingBtn.Font = Enum.Font.GothamBold
stopFlingBtn.TextSize = 10
stopFlingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopFlingBtn.Text = L("stop")
stopFlingBtn.Parent = trollPanel
local sfc = Instance.new("UICorner")
sfc.CornerRadius = UDim.new(0, 4)
sfc.Parent = stopFlingBtn
stopFlingBtn.Activated:Connect(function() activeFling = false end)

local invisBtn = Instance.new("TextButton")
invisBtn.Size = UDim2.fromOffset(110, 22)
invisBtn.Position = UDim2.new(0.52, 2, 1, -22)
invisBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
invisBtn.BorderSizePixel = 0
invisBtn.Font = Enum.Font.GothamBold
invisBtn.TextSize = 10
invisBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
invisBtn.Text = L("invis") .. ": OFF"
invisBtn.Parent = trollPanel
local ic = Instance.new("UICorner")
ic.CornerRadius = UDim.new(0, 4)
ic.Parent = invisBtn

local invisState = false
local function setInvis(on)
    invisState = on
    local char = игрок.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") then p.Transparency = on and 1 or 0 end
        end
    end
    invisBtn.Text = L("invis") .. ": " .. (on and "ON" or "OFF")
end
invisBtn.Activated:Connect(function() setInvis(not invisState) end)

-- ============================================================
-- АУРА + ESP
-- ============================================================
local auraPanel = panels["aura"]

local espHighlights = {}
local function setupESP(enable)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= игрок then
            local existing = p.Character and p.Character:FindFirstChild("MurderHubESP")
            if enable then
                if p.Character and not existing then
                    local hl = Instance.new("Highlight")
                    hl.Name = "MurderHubESP"
                    hl.FillColor = Color3.fromRGB(255, 0, 0)
                    hl.FillTransparency = 0.5
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.Adornee = p.Character
                    hl.Parent = p.Character
                    espHighlights[p] = hl
                end
            else
                if existing then existing:Destroy() end
                if espHighlights[p] then espHighlights[p]:Destroy(); espHighlights[p] = nil end
            end
        end
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(char)
        if cfg.esp then
            task.wait(0.5)
            setupESP(true)
        end
    end)
end)

local function makeToggle(parent, label, key, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(150, 22)
    b.Position = UDim2.fromOffset(0, y)
    b.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = label .. ": " .. (cfg[key] and "ON" or "OFF")
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = b
    b.Activated:Connect(function()
        cfg[key] = not cfg[key]
        b.Text = label .. ": " .. (cfg[key] and "ON" or "OFF")
        if callback then callback(cfg[key]) end
        saveCfg()
    end)
    return b
end

makeToggle(auraPanel, "ESP", "esp", 0, setupESP)
makeToggle(auraPanel, L("killaura"), "killAura", 26)
makeToggle(auraPanel, L("autofarm"), "autoFarm", 52)
makeToggle(auraPanel, L("autobuy"), "autoBuy", 78)
makeToggle(auraPanel, L("autotp"), "autoTP", 104)
makeToggle(auraPanel, L("antistomp"), "antiStomp", 130)
makeToggle(auraPanel, L("silentaim"), "silentAim", 156)
makeToggle(auraPanel, L("aimlock"), "aimlock", 182)
makeToggle(auraPanel, L("fly"), "fly", 208)
makeToggle(auraPanel, L("noclip"), "noclip", 234)
makeToggle(auraPanel, L("infjump"), "infiniteJump", 260)

if cfg.esp then setupESP(true) end

-- ============================================================
-- НАСТРОЙКИ + ПРИЦЕЛ
-- ============================================================
local settingsPanel = panels["settings"]

local crosshair = Instance.new("ImageLabel")
crosshair.Name = "SheriffCrosshair"
crosshair.Size = UDim2.fromOffset(128, 128)
crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Position = UDim2.fromScale(0.5, 0.5)
crosshair.BackgroundTransparency = 1
crosshair.Image = "rbxassetid://124717456300998"
crosshair.Visible = false
crosshair.Parent = sg

RunService.RenderStepped:Connect(function()
    local cam = Workspace.CurrentCamera
    if cam then
        local mouse = UserInputService:GetMouseLocation()
        local vp = cam.ViewportSize
        crosshair.Position = UDim2.fromScale(mouse.X / vp.X, mouse.Y / vp.Y)
    end
end)

local crosshairBtn = Instance.new("TextButton")
crosshairBtn.Size = UDim2.fromOffset(150, 22)
crosshairBtn.Position = UDim2.fromOffset(0, 0)
crosshairBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
crosshairBtn.BorderSizePixel = 0
crosshairBtn.Font = Enum.Font.GothamBold
crosshairBtn.TextSize = 10
crosshairBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
crosshairBtn.Text = L("crosshair") .. ": OFF"
crosshairBtn.Parent = settingsPanel
local chc = Instance.new("UICorner")
chc.CornerRadius = UDim.new(0, 4)
chc.Parent = crosshairBtn
local crosshairState = false
crosshairBtn.Activated:Connect(function()
    crosshairState = not crosshairState
    crosshair.Visible = crosshairState
    crosshairBtn.Text = L("crosshair") .. ": " .. (crosshairState and "ON" or "OFF")
end)

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.fromOffset(150, 22)
saveBtn.Position = UDim2.fromOffset(0, 26)
saveBtn.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
saveBtn.BorderSizePixel = 0
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 10
saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveBtn.Text = L("save")
saveBtn.Parent = settingsPanel
local sbc = Instance.new("UICorner")
sbc.CornerRadius = UDim.new(0, 4)
sbc.Parent = saveBtn
saveBtn.Activated:Connect(function() saveCfg() end)

print("MurderHub v5.2 loaded")
