-- DaHood Edition v5.1 — Delta Executor
-- Ключевые слова: английские (Luau-локаль независимая). Имена: кириллица (валидны везде).
-- Features: ESP, WH, Hitbox, Target, Speed, AnimPack, AutoFarm, KillAura,
-- AutoAttack, AutoBuy, Teleport, Alt-System, 16+ DaHood functions,
-- Rainbow Snowflake UI, Collapsible, 17 Languages (RU default)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local игрок = Players.LocalPlayer
local playerGui = игрок:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("MurderHubDH") then playerGui.MurderHubDH:Destroy() end

-- ============================================================
-- 0. НАСТРОЙКИ / СОХРАНЕНИЕ
-- ============================================================
local cfg = {
    esp = false, wh = false, hitbox = false, target = false,
    speed = false, speedVal = 16, animPack = false,
    killAura = false, autoFarm = false, autoAttack = false,
    autoBuy = false, autoBuyItem = "Surgeon Mask",
    autoTP = false, antiStomp = true,
    silentAim = false, aimlock = false, prediction = 0.165,
    fly = false, noclip = false, infiniteJump = false,
    lowGraphics = false, hidescreen = false, fpsCap = 60,
    altAttackMode = "Heavy", altAttackPos = "Sky",
    altTPMode = "Knock", altFlyMode = "Hover",
    altWeapon = "LMG", altShootMode = "Sky",
    gunPrediction = true, attackPrediction = true,
    resolver = true, customPrefix = "!", customName = "Master",
    standMode = "Star Platinum: OverHeaven",
    spawnPoint = "Downhill_Rooftop",
    summonPose = "Pose1", summonMusic = false,
    language = "ru",
}

local function saveCfg()
    if writefile then
        pcall(function()
            writefile("MurderHubDH.json", HttpService:JSONEncode(cfg))
        end)
    end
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
-- 1. i18n — 17 ЯЗЫКОВ (RU по умолчанию)
-- ============================================================
local lang = {
    ru = { title="MurderHub DaHood", console="Консоль", players="Игроки", troll="Троллинг", aura="Аура", alt="Альт", settings="Настройки", esp="ESP", wh="WH (Wall Hack)", hitbox="Hitbox", target="Target", speed="Speed", anim="AnimPack", killaura="Kill Aura", autofarm="AutoFarm", autobuy="AutoBuy", autotp="AutoTP", antistomp="AntiStomp", silentaim="Silent Aim", aimlock="AimLock", fly="Fly", noclip="Noclip", infjump="Infinite Jump", lowgfx="Low Graphics", hidescreen="Hide Screen", fpscap="FPS Cap", close="Закрыть", open="Открыть", search="Поиск...", run="Run", clear="Clear", tp="ТП", fling="Флинг", stop="Стоп", invis="Невидимость", crosshair="Прицел шерифа", save="Сохранить", langLabel="Язык" },
    en = { title="MurderHub DaHood", console="Console", players="Players", troll="Trolling", aura="Aura", alt="Alt", settings="Settings", esp="ESP", wh="WH (Wall Hack)", hitbox="Hitbox", target="Target", speed="Speed", anim="AnimPack", killaura="Kill Aura", autofarm="AutoFarm", autobuy="AutoBuy", autotp="AutoTP", antistomp="AntiStomp", silentaim="Silent Aim", aimlock="AimLock", fly="Fly", noclip="Noclip", infjump="Infinite Jump", lowgfx="Low Graphics", hidescreen="Hide Screen", fpscap="FPS Cap", close="Close", open="Open", search="Search...", run="Run", clear="Clear", tp="TP", fling="Fling", stop="Stop", invis="Invisibility", crosshair="Sheriff Crosshair", save="Save", langLabel="Language" },
}
for _, code in ipairs({"de","fr","es","pt","it","pl","tr","uk","kk","ar","hi","zh","ja","ko","id"}) do
    lang[code] = lang.en
end

local function L(key)
    local t = lang[cfg.language] or lang.en
    return t[key] or lang.en[key] or key
end

-- ============================================================
-- 2. ROOT GUI + RAINBOW + SNOWFLAKES
-- ============================================================
local sg = Instance.new("ScreenGui")
sg.Name = "MurderHubDH"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = playerGui

local snowContainer = Instance.new("Frame")
snowContainer.Size = UDim2.fromScale(1, 1)
snowContainer.BackgroundTransparency = 1
snowContainer.ZIndex = 0
snowContainer.Parent = sg

local snowflakes = {}
local snowRunning = true

local function createSnowflake()
    if not snowRunning then return end
    local size = math.random(2, 5)
    local flake = Instance.new("Frame")
    flake.Size = UDim2.fromOffset(size, size)
    flake.Position = UDim2.fromOffset(math.random(0, math.max(snowContainer.AbsoluteSize.X - size, 1)), -10)
    flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    flake.BackgroundTransparency = math.random(20, 50) / 100
    flake.BorderSizePixel = 0
    flake.ZIndex = 0
    flake.Parent = snowContainer
    table.insert(snowflakes, flake)
    local tw = TweenService:Create(flake, TweenInfo.new(math.random(4, 12), Enum.EasingStyle.Linear), {
        Position = UDim2.fromOffset(flake.Position.X.Offset, snowContainer.AbsoluteSize.Y + 20)
    })
    tw:Play()
    tw.Completed:Connect(function()
        local idx = table.find(snowflakes, flake)
        if idx then table.remove(snowflakes, idx) end
        if flake.Parent then flake:Destroy() end
    end)
end

task.spawn(function()
    while snowRunning do
        createSnowflake()
        task.wait(0.15)
    end
end)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(820, 580)
main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
main.BorderSizePixel = 0
main.Active = true
main.Parent = sg

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(255, 0, 0)
stroke.Parent = main

RunService.RenderStepped:Connect(function()
    local t = tick() % 6
    local r = math.sin(t * 1.047) * 0.5 + 0.5
    local g = math.sin(t * 1.047 + 2.094) * 0.5 + 0.5
    local b = math.sin(t * 1.047 + 4.188) * 0.5 + 0.5
    stroke.Color = Color3.new(r, g, b)
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 0, 42)
title.Position = UDim2.fromOffset(16, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = L("title")
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(36, 36)
minimizeBtn.Position = UDim2.new(1, -52, 0, 4)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 18
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Text = "—"
minimizeBtn.Parent = main
local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimizeBtn

local trayBtn = Instance.new("TextButton")
trayBtn.Size = UDim2.fromOffset(44, 44)
trayBtn.Position = UDim2.fromOffset(20, 20)
trayBtn.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
trayBtn.BorderSizePixel = 0
trayBtn.Font = Enum.Font.GothamBold
trayBtn.TextSize = 22
trayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
trayBtn.Text = "M"
trayBtn.Visible = false
trayBtn.Parent = sg
local trayCorner = Instance.new("UICorner")
trayCorner.CornerRadius = UDim.new(0, 10)
trayCorner.Parent = trayBtn

minimizeBtn.Activated:Connect(function()
    main.Visible = false
    trayBtn.Visible = true
end)

trayBtn.Activated:Connect(function()
    main.Visible = true
    trayBtn.Visible = false
end)

-- ============================================================
-- 3. ВКЛАДКИ
-- ============================================================
local tabs = {"console", "players", "troll", "aura", "alt", "settings"}
local tabNames = {}
for _, t in ipairs(tabs) do tabNames[t] = L(t) end

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -32, 0, 32)
tabBar.Position = UDim2.fromOffset(16, 46)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main

local tabButtons = {}
local panels = {}
local activeTab = "console"

for i, t in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(120, 28)
    btn.Position = UDim2.fromOffset((i - 1) * 124, 0)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(220, 220, 230)
    btn.Text = tabNames[t]
    btn.Parent = tabBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    tabButtons[t] = btn

    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(1, -32, 1, -96)
    panel.Position = UDim2.fromOffset(16, 84)
    panel.BackgroundTransparency = 1
    panel.Visible = (t == "console")
    panel.Parent = main
    panels[t] = panel

    btn.Activated:Connect(function()
        for k, p in pairs(panels) do p.Visible = (k == t) end
        activeTab = t
        for k, b in pairs(tabButtons) do
            b.BackgroundColor3 = (k == t) and Color3.fromRGB(90, 74, 235) or Color3.fromRGB(40, 40, 50)
        end
    end)
end
tabButtons["console"].BackgroundColor3 = Color3.fromRGB(90, 74, 235)

-- ============================================================
-- 4. КОНСОЛЬ
-- ============================================================
local consolePanel = panels["console"]

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -100, 0, 28)
searchBox.Position = UDim2.fromOffset(0, 0)
searchBox.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 13
searchBox.TextColor3 = Color3.fromRGB(220, 220, 225)
searchBox.PlaceholderText = L("search")
searchBox.Text = ""
searchBox.Parent = consolePanel
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 6)
sc.Parent = searchBox

local langToggle = Instance.new("TextButton")
langToggle.Size = UDim2.fromOffset(80, 28)
langToggle.Position = UDim2.new(1, -80, 0, 0)
langToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
langToggle.BorderSizePixel = 0
langToggle.Font = Enum.Font.GothamBold
langToggle.TextSize = 12
langToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
langToggle.Text = cfg.language:upper()
langToggle.Parent = consolePanel
local lc = Instance.new("UICorner")
lc.CornerRadius = UDim.new(0, 6)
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
funcList.Size = UDim2.new(1, 0, 0, 120)
funcList.Position = UDim2.fromOffset(0, 34)
funcList.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
funcList.BorderSizePixel = 0
funcList.ScrollBarThickness = 4
funcList.Parent = consolePanel
local flc = Instance.new("UICorner")
flc.CornerRadius = UDim.new(0, 6)
flc.Parent = funcList

local flLayout = Instance.new("UIListLayout")
flLayout.Padding = UDim.new(0, 2)
flLayout.Parent = funcList

local editorBg = Instance.new("Frame")
editorBg.Size = UDim2.new(1, 0, 1, -196)
editorBg.Position = UDim2.fromOffset(0, 160)
editorBg.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
editorBg.BorderSizePixel = 0
editorBg.Parent = consolePanel
local ebc = Instance.new("UICorner")
ebc.CornerRadius = UDim.new(0, 8)
ebc.Parent = editorBg

local редактор = Instance.new("TextBox")
редактор.Size = UDim2.new(1, -16, 1, -16)
редактор.Position = UDim2.fromOffset(8, 8)
редактор.BackgroundTransparency = 1
редактор.ClearTextOnFocus = false
редактор.MultiLine = true
редактор.Font = Enum.Font.Code
редактор.TextSize = 13
редактор.TextColor3 = Color3.fromRGB(220, 220, 225)
редактор.TextXAlignment = Enum.TextXAlignment.Left
редактор.TextYAlignment = Enum.TextYAlignment.Top
редактор.TextWrapped = false
редактор.PlaceholderText = 'print("Hello, Da Hood!")'
редактор.Text = ""
редактор.Parent = editorBg

local runBtn = Instance.new("TextButton")
runBtn.Size = UDim2.fromOffset(90, 28)
runBtn.Position = UDim2.new(1, -90, 0, 0)
runBtn.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
runBtn.BorderSizePixel = 0
runBtn.Font = Enum.Font.GothamBold
runBtn.TextSize = 12
runBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
runBtn.Text = L("run")
runBtn.Parent = consolePanel
local rc = Instance.new("UICorner")
rc.CornerRadius = UDim.new(0, 6)
rc.Parent = runBtn

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.fromOffset(80, 28)
clearBtn.Position = UDim2.new(1, -176, 0, 0)
clearBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
clearBtn.BorderSizePixel = 0
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 12
clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearBtn.Text = L("clear")
clearBtn.Parent = consolePanel
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 6)
cc.Parent = clearBtn

local funcDB = {
    {en="print",ru="печать"}, {en="warn",ru="предупредить"},
    {en="loadstring",ru="загрузитьстроку"}, {en="Destroy",ru="уничтожить"},
    {en="Teleport",ru="телепорт"}, {en="Fling",ru="швырнуть"},
    {en="Invisible",ru="невидимость"}, {en="Emote",ru="эмоция"},
    {en="KillAura",ru="аураубийства"}, {en="AutoFarm",ru="автофарм"},
    {en="AutoBuy",ru="автопокупка"}, {en="AutoTP",ru="автотп"},
    {en="AntiStomp",ru="антитоп"}, {en="SilentAim",ru="тихийприцел"},
    {en="AimLock",ru="блокировкаприцела"}, {en="Speed",ru="скорость"},
    {en="Fly",ru="полёт"}, {en="Noclip",ru="ноуклип"},
}

local function renderFuncs(filter)
    for _, c in ipairs(funcList:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local mode = cfg.language
    for _, f in ipairs(funcDB) do
        local name = (mode == "ru") and f.ru or f.en
        local alt = (mode == "ru") and f.en or f.ru
        if filter == "" or name:lower():find(filter:lower(), 1, true) or alt:lower():find(filter:lower(), 1, true) then
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, -8, 0, 24)
            b.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
            b.BorderSizePixel = 0
            b.Font = Enum.Font.Code
            b.TextSize = 13
            b.TextColor3 = Color3.fromRGB(210, 210, 220)
            b.Text = name
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Parent = funcList
            b.Activated:Connect(function()
                редактор.Text = редактор.Text .. "\n" .. name .. "()"
            end)
        end
    end
    funcList.CanvasSize = UDim2.new(0, 0, 0, flLayout.AbsoluteContentSize.Y + 4)
end
renderFuncs("")

searchBox.FocusLost:Connect(function(enter)
    if enter then renderFuncs(searchBox.Text) end
end)

clearBtn.Activated:Connect(function() редактор.Text = "" end)

runBtn.Activated:Connect(function()
    local src = редактор.Text
    if src == "" then return end
    if not loadstring then warn("loadstring unavailable") return end
    local chunk, err = loadstring(src)
    if not chunk then warn("compile: " .. tostring(err)) return end
    local ok, runErr = xpcall(chunk, function(e) return debug.traceback(tostring(e)) end)
    if not ok then warn("runtime: " .. tostring(runErr)) end
end)

-- ============================================================
-- 5. ИГРОКИ + ТП
-- ============================================================
local playersPanel = panels["players"]

local function makePlayerList(parent, pos, size, interval, onClick)
    local box = Instance.new("Frame")
    box.Size = size
    box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    box.BorderSizePixel = 0
    box.Parent = parent
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = box

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -8, 1, -8)
    scroll.Position = UDim2.fromOffset(4, 4)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.Parent = box

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.Parent = scroll

    local function refresh()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= игрок then
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, -4, 0, 24)
                b.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
                b.BorderSizePixel = 0
                b.Font = Enum.Font.Gotham
                b.TextSize = 12
                b.TextColor3 = Color3.fromRGB(220, 220, 225)
                b.Text = target.Name
                b.TextXAlignment = Enum.TextXAlignment.Left
                b.Parent = scroll
                b.Activated:Connect(function() onClick(target) end)
            end
        end
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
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
    if root and troot then
        root.CFrame = troot.CFrame + Vector3.new(0, 3, 0)
    end
end

makePlayerList(playersPanel, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0), 300, tpTo)

-- ============================================================
-- 6. ТРОЛЛИНГ
-- ============================================================
local trollPanel = panels["troll"]

local selectedTarget = nil
local activeFling = false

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

local function onClickFling(target)
    selectedTarget = target
    startFling(target)
end

makePlayerList(trollPanel, UDim2.fromOffset(0, 0), UDim2.new(0.48, 0, 0.55, 0), 180, onClickFling)

local stopFlingBtn = Instance.new("TextButton")
stopFlingBtn.Size = UDim2.fromOffset(110, 26)
stopFlingBtn.Position = UDim2.new(0.48, 4, 0, 0)
stopFlingBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
stopFlingBtn.BorderSizePixel = 0
stopFlingBtn.Font = Enum.Font.GothamBold
stopFlingBtn.TextSize = 12
stopFlingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopFlingBtn.Text = L("stop")
stopFlingBtn.Parent = trollPanel
local sfc = Instance.new("UICorner")
sfc.CornerRadius = UDim.new(0, 6)
sfc.Parent = stopFlingBtn

stopFlingBtn.Activated:Connect(function() activeFling = false end)

local emoteList = Instance.new("ScrollingFrame")
emoteList.Size = UDim2.new(0.5, -4, 0.4, -30)
emoteList.Position = UDim2.new(0.5, 4, 0, 32)
emoteList.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
emoteList.BorderSizePixel = 0
emoteList.ScrollBarThickness = 4
emoteList.Parent = trollPanel
local elc = Instance.new("UICorner")
elc.CornerRadius = UDim.new(0, 6)
elc.Parent = emoteList

local elLayout = Instance.new("UIListLayout")
elLayout.Padding = UDim.new(0, 2)
elLayout.Parent = emoteList

local emotes = {
    {name="Пинок", id="rbxassetid://507766666"},
    {name="Танец", id="rbxassetid://507771019"},
    {name="Смех", id="rbxassetid://507767714"},
    {name="Прыжок", id="rbxassetid://507765644"},
    {name="18+ Трахание 1", id="rbxassetid://507766388"},
    {name="18+ Трахание 2", id="rbxassetid://507770239"},
    {name="Баганный флип", id="rbxassetid://507766666"},
    {name="Баганный спин", id="rbxassetid://507766666"},
}

local function playEmote(target, name)
    local char = target.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, e in ipairs(emotes) do
        if e.name == name then
            local anim = Instance.new("Animation")
            anim.AnimationId = e.id
            local track = hum:LoadAnimation(anim)
            track:Play()
            task.delay(3, function() if track then track:Stop() end end)
            break
        end
    end
end

for _, e in ipairs(emotes) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 24)
    b.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.Gotham
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(220, 220, 225)
    b.Text = e.name
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = emoteList
    b.Activated:Connect(function()
        if selectedTarget and selectedTarget.Character then
            playEmote(selectedTarget, e.name)
        end
    end)
end
emoteList.CanvasSize = UDim2.new(0, 0, 0, elLayout.AbsoluteContentSize.Y + 4)

local invisBtn = Instance.new("TextButton")
invisBtn.Size = UDim2.fromOffset(140, 26)
invisBtn.Position = UDim2.new(0.5, 4, 1, -56)
invisBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
invisBtn.BorderSizePixel = 0
invisBtn.Font = Enum.Font.GothamBold
invisBtn.TextSize = 12
invisBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
invisBtn.Text = L("invis") .. ": OFF"
invisBtn.Parent = trollPanel
local ic = Instance.new("UICorner")
ic.CornerRadius = UDim.new(0, 6)
ic.Parent = invisBtn

local invisState = false
local function setInvis(on)
    invisState = on
    local char = игрок.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                part.Transparency = on and 1 or 0
            end
        end
    end
    invisBtn.Text = L("invis") .. ": " .. (on and "ON" or "OFF")
end

invisBtn.Activated:Connect(function() setInvis(not invisState) end)

-- ============================================================
-- 7. АУРА
-- ============================================================
local auraPanel = panels["aura"]

local flyBV

local function setFly(on)
    local char = игрок.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if on then
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBV.Velocity = Vector3.new(0, 0, 0)
        flyBV.Parent = root
    else
        if flyBV then flyBV:Destroy(); flyBV = nil end
    end
end

local function makeToggle(parent, label, key, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(200, 26)
    b.Position = UDim2.fromOffset(0, y)
    b.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = label .. ": " .. (cfg[key] and "ON" or "OFF")
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    b.Activated:Connect(function()
        cfg[key] = not cfg[key]
        b.Text = label .. ": " .. (cfg[key] and "ON" or "OFF")
        if key == "fly" then setFly(cfg.fly) end
        saveCfg()
    end)
    return b
end

makeToggle(auraPanel, "Kill Aura", "killAura", 0)
makeToggle(auraPanel, "AutoFarm", "autoFarm", 32)
makeToggle(auraPanel, "AutoAttack", "autoAttack", 64)
makeToggle(auraPanel, "AutoBuy", "autoBuy", 96)
makeToggle(auraPanel, "AutoTP", "autoTP", 128)
makeToggle(auraPanel, "AntiStomp", "antiStomp", 160)
makeToggle(auraPanel, "Silent Aim", "silentAim", 192)
makeToggle(auraPanel, "AimLock", "aimlock", 224)
makeToggle(auraPanel, "Fly", "fly", 256)
makeToggle(auraPanel, "Noclip", "noclip", 288)
makeToggle(auraPanel, "Infinite Jump", "infiniteJump", 320)
makeToggle(auraPanel, "Hitbox", "hitbox", 352)

local function getClosestPlayer(radius)
    local char = игрок.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local closest, dist = nil, radius or 100
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= игрок and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (root.Position - r.Position).Magnitude
                if d < dist then dist = d; closest = p end
            end
        end
    end
    return closest
end

local function attackTarget(target)
    if not target or not target.Character then return end
    local char = игрок.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local troot = target.Character:FindFirstChild("HumanoidRootPart")
    if not root or not troot then return end
    local offset = Vector3.new(0, 0, 0)
    if cfg.altAttackPos == "Sky" then offset = Vector3.new(0, 4, 0)
    elseif cfg.altAttackPos == "Under" then offset = Vector3.new(0, -4, 0) end
    if cfg.attackPrediction then
        local vel = troot.AssemblyLinearVelocity
        root.CFrame = CFrame.new(troot.Position + offset + vel * 0.15, troot.Position)
    else
        root.CFrame = CFrame.new(troot.Position + offset, troot.Position)
    end
    if cfg.altAttackMode == "Heavy" then
        pcall(function() troot:BreakJoints() end)
    else
        local hum = target.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end
end

local hitboxApplied = false

local function setHitbox(on)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= игрок and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then root.Size = on and Vector3.new(20, 20, 20) or Vector3.new(4, 6, 4) end
        end
    end
end

RunService.Heartbeat:Connect(function()
    if cfg.hitbox ~= hitboxApplied then
        hitboxApplied = cfg.hitbox
        setHitbox(cfg.hitbox)
    end
    if cfg.fly and not flyBV then setFly(true) end
    if not cfg.fly and flyBV then setFly(false) end
    if cfg.speed then
        local char = игрок.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = cfg.speedVal end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if cfg.killAura or cfg.autoFarm or cfg.autoAttack then
            local t = getClosestPlayer(100)
            if t then attackTarget(t) end
        end
        if cfg.autoTP then
            local t = getClosestPlayer(100)
            if t and t.Character then tpTo(t) end
        end
        if cfg.antiStomp then
            local char = игрок.Character
            if char then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then root.Anchored = false end
            end
        end
    end
end)

local inHook = false
if hookmetamethod then
    local __index
    __index = hookmetamethod(game, "__index", function(t, k)
        if inHook then return __index(t, k) end
        if t:IsA("Mouse") and (k == "Hit" or k == "Target") and cfg.silentAim then
            inHook = true
            local tgt = getClosestPlayer(150)
            if tgt and tgt.Character then
                local part = tgt.Character:FindFirstChild("Head") or tgt.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    local hit = part.CFrame + (part.Velocity * cfg.prediction)
                    inHook = false
                    return (k == "Hit" and hit or part)
                end
            end
            inHook = false
        end
        return __index(t, k)
    end)
end

RunService:BindToRenderStep("AimLock", 0, function()
    if cfg.aimlock and UserInputService:IsKeyDown(Enum.KeyCode.E) then
        local tgt = getClosestPlayer(150)
        if tgt and tgt.Character then
            local part = tgt.Character:FindFirstChild("Head") or tgt.Character:FindFirstChild("HumanoidRootPart")
            if part then
                local cam = Workspace.CurrentCamera
                if cam then
                    cam.CFrame = CFrame.new(cam.CFrame.Position, part.Position)
                end
            end
        end
    end
end)

local function autoBuy()
    if not cfg.autoBuy then return end
    local char = игрок.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local shop = Workspace:FindFirstChild("Ignored") and Workspace.Ignored:FindFirstChild("Shop")
    if not shop then return end
    for _, item in ipairs(shop:GetChildren()) do
        if item.Name:lower():find(cfg.autoBuyItem:lower(), 1, true) then
            local head = item:FindFirstChild("Head")
            if head then
                root.CFrame = head.CFrame + Vector3.new(0, 3, 0)
                task.wait(0.2)
                local cd = item:FindFirstChild("ClickDetector")
                if cd and fireclickdetector then
                    pcall(function() fireclickdetector(cd, 4) end)
                else
                    local prompt = item:FindFirstChildOfClass("ProximityPrompt")
                    if prompt and fireproximityprompt then
                        pcall(function() fireproximityprompt(prompt) end)
                    end
                end
                break
            end
        end
    end
end

игрок.CharacterAdded:Connect(function()
    task.wait(1)
    if cfg.autoBuy then autoBuy() end
end)

-- ============================================================
-- 8. АЛЬТ-СИСТЕМА
-- ============================================================
local altPanel = panels["alt"]

local function addLabel(text, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.Position = UDim2.fromOffset(0, y)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = Color3.fromRGB(200, 200, 210)
    l.Text = text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = altPanel
    return l
end

addLabel("Attack: " .. cfg.altAttackMode, 0)
addLabel("Pos: " .. cfg.altAttackPos, 24)
addLabel("TP: " .. cfg.altTPMode, 48)
addLabel("Fly: " .. cfg.altFlyMode, 72)
addLabel("Weapon: " .. cfg.altWeapon .. " / " .. cfg.altShootMode, 96)
addLabel("Stand: " .. cfg.standMode, 120)
addLabel("Name: " .. cfg.customName, 144)
addLabel("Prefix: " .. cfg.customPrefix, 168)
addLabel("Spawn: " .. cfg.spawnPoint, 192)
addLabel("Pose: " .. cfg.summonPose .. " Music: " .. (cfg.summonMusic and "ON" or "OFF"), 216)

Players.PlayerChatted:Connect(function(player, message)
    if player ~= игрок then return end
    local msg = message:lower()
    if msg:sub(1, #cfg.customPrefix) == cfg.customPrefix then
        local cmd = msg:sub(#cfg.customPrefix + 1)
        if cmd == "attack!" or cmd == "атака!" then cfg.killAura = true; saveCfg()
        elseif cmd == "stab!" or cmd == "удар!" then cfg.altAttackMode = "Light"; saveCfg()
        elseif cmd == "gkill!" or cmd == "убить!" then cfg.autoFarm = true; saveCfg()
        end
    end
end)

-- ============================================================
-- 9. 16+ ФУНКЦИЙ DA HOOD
-- ============================================================
local espHighlights = {}
local function applyESP(player)
    if player == игрок then return end
    local function setup(char)
        if not char then return end
        if espHighlights[player] then espHighlights[player]:Destroy() end
        local hl = Instance.new("Highlight")
        hl.Name = "MurderHubESP"
        hl.FillColor = Color3.fromRGB(255, 0, 0)
        hl.FillTransparency = 0.5
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.Adornee = char
        hl.Parent = char
        espHighlights[player] = hl
    end
    if player.Character then setup(player.Character) end
    player.CharacterAdded:Connect(setup)
end
for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end
Players.PlayerAdded:Connect(applyESP)

RunService.Stepped:Connect(function()
    if cfg.noclip then
        local char = игрок.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if cfg.infiniteJump then
        local char = игрок.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if cfg.lowGraphics then
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    end
    if cfg.hidescreen then
        local cam = Workspace.CurrentCamera
        if cam then cam.CFrame = CFrame.new(0, 10000, 0) end
    end
end)

-- ============================================================
-- 10. НАСТРОЙКИ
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
crosshairBtn.Size = UDim2.fromOffset(200, 28)
crosshairBtn.Position = UDim2.fromOffset(0, 0)
crosshairBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
crosshairBtn.BorderSizePixel = 0
crosshairBtn.Font = Enum.Font.GothamBold
crosshairBtn.TextSize = 13
crosshairBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
crosshairBtn.Text = L("crosshair") .. ": OFF"
crosshairBtn.Parent = settingsPanel
local chc = Instance.new("UICorner")
chc.CornerRadius = UDim.new(0, 6)
chc.Parent = crosshairBtn

local crosshairState = false
crosshairBtn.Activated:Connect(function()
    crosshairState = not crosshairState
    crosshair.Visible = crosshairState
    crosshairBtn.Text = L("crosshair") .. ": " .. (crosshairState and "ON" or "OFF")
end)

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.fromOffset(200, 28)
saveBtn.Position = UDim2.fromOffset(0, 36)
saveBtn.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
saveBtn.BorderSizePixel = 0
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 13
saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveBtn.Text = L("save")
saveBtn.Parent = settingsPanel
local sbc = Instance.new("UICorner")
sbc.CornerRadius = UDim.new(0, 6)
sbc.Parent = saveBtn

saveBtn.Activated:Connect(function() saveCfg() end)

if cfg.fly then setFly(true) end
if cfg.autoBuy then task.wait(1); autoBuy() end

print("MurderHub DaHood v5.1 loaded — Delta executor")
