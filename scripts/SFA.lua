--[[
    Clipper Hub - Snipe For Animals (SFA)
    UI Library: WindUI (Footagesus/WindUI)
]]

local PLACE_ID = 134649509355224
local HUB_NAME = "Clipper Hub"
local CONFIG_FOLDER = "ClipperHub-SFA"
local CONFIG_FILE = CONFIG_FOLDER .. "/config.json"

local LOGO_ASSET = "rbxassetid://102269948329032"
local BG_ASSET = "rbxassetid://113079763043476"
local DISCORD_INVITE = "https://discord.gg/qvbU2m8Bvk"
local DISCORD_CODE = "qvbU2m8Bvk"
local YOUTUBE_URL = "https://youtube.com"

-- Executor environment helpers
local genv = (type(getgenv) == "function" and getgenv()) or _G
if type(genv.CLIPPER_SFA_STOP) == "function" then
    pcall(genv.CLIPPER_SFA_STOP)
end

local req = (type(request) == "function" and request)
    or (type(http_request) == "function" and http_request)
    or (type(syn) == "table" and syn.request)
    or (type(http) == "table" and http.request)

local copyFn = (type(setclipboard) == "function" and setclipboard)
    or (type(toclipboard) == "function" and toclipboard)
    or (type(set_clipboard) == "function" and set_clipboard)

local getConnsFn = (type(getconnections) == "function" and getconnections)
    or (type(get_signal_cons) == "function" and get_signal_cons)

local fireSigFn = (type(firesignal) == "function" and firesignal)

local function copyToClipboard(text)
    if copyFn then
        return pcall(copyFn, tostring(text))
    end
    return false
end

local function ensureFolder()
    if type(isfolder) == "function" and type(makefolder) == "function" then
        if not isfolder(CONFIG_FOLDER) then
            pcall(makefolder, CONFIG_FOLDER)
        end
    end
end

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = pcall(game.GetService, game, "VirtualInputManager") and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
if not Remotes then
    warn("[ClipperHub SFA] ReplicatedStorage.Remotes not found — wrong game?")
    return
end

-- Client & Shared modules (optional, pcall-guarded)
local Modules = {}
pcall(function()
    local shared = ReplicatedStorage:FindFirstChild("Shared")
    if shared then
        for _, name in ipairs({ "Eggs", "Herd", "AnimalIndex" }) do
            local mod = shared:FindFirstChild(name)
            if mod and mod:IsA("ModuleScript") then
                local ok, res = pcall(require, mod)
                if ok then
                    Modules[name] = res
                end
            end
        end
    end
    local client = LocalPlayer:WaitForChild("PlayerScripts", 10)
    client = client and client:FindFirstChild("Client")
    if client then
        for _, name in ipairs({ "Eggs", "ShotCutscene", "Scope", "AnimalIndex" }) do
            if not Modules[name] then
                local mod = client:FindFirstChild(name)
                if mod and mod:IsA("ModuleScript") then
                    local ok, res = pcall(require, mod)
                    if ok then
                        Modules[name] = res
                    end
                end
            end
        end
    end
end)

-- Config & Runtime State
local DEFAULT_CONFIG = {
    AutoCycle = false,
    CycleTrain = 60,
    CycleSnipes = 5,
    AutoSnipe = false,
    SilentSnipe = true,
    AutoTrain = false,
    AutoTapBoost = true,
    AutoEquipBest = true,
    AutoSellAll = false,
    AutoSellIncome = false,
    SellIncome = 1000,
    SellIncomeEvery = 60,
    SellAllEvery = 60,
    AutoBuyGun = false,
    AutoUpTarget = false,
    AutoUpFarm = false,
    AutoIndex = false,
    AutoQuest = false,
    AutoReroll = false,
    AutoCollectIndex = false,
    HideOtherPets = false,
    AutoOffline = false,
    AutoFreeChest = false,
    AntiAFK = true,
    AutoRejoin = false,
    BoostFPS = false,
    AutoSaveConfig = true,
    MenuKey = "RightControl",
    TaskOrder = {
        "Snipe",
        "Index",
        "Cycle",
        "UpgradeTarget",
        "UpgradeFarm",
        "BuyGun",
    },
}

local function cloneDefaultConfig()
    local copy = {}
    for k, v in pairs(DEFAULT_CONFIG) do
        if type(v) == "table" then
            copy[k] = table.clone(v)
        else
            copy[k] = v
        end
    end
    return copy
end

local Config = cloneDefaultConfig()

local State = {
    Running = true,
    Status = "Idle",
    Shots = 0,
    Kills = 0,
    LastKill = os.clock(),
    Selling = false,
    CycleCount = 0,
    CyclePhase = "snipe",
    CycleUntil = 0,
    TapMethod = 1,
    Connections = {},
}

local function loadConfig()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(CONFIG_FILE) then
        local ok, raw = pcall(readfile, CONFIG_FILE)
        if ok and type(raw) == "string" and #raw > 0 then
            local ok2, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok2 and type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if Config[k] ~= nil and type(Config[k]) == type(v) then
                        Config[k] = v
                    end
                end
            end
        end
    end
end

local function saveConfig(force)
    if not force and not Config.AutoSaveConfig then return end
    if type(writefile) ~= "function" then return end
    ensureFolder()
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, Config)
    if ok then
        pcall(writefile, CONFIG_FILE, encoded)
    end
end

local function applyBoostFPS(enabled)
    pcall(function()
        if enabled then
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            Lighting.Brightness = 1
            if settings and settings().Rendering then
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                    obj.Enabled = false
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                end
            end
        else
            Lighting.GlobalShadows = true
            if settings and settings().Rendering then
                settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
            end
        end
    end)
end

loadConfig()

-- Upgrade & Gun Cost Tables (verified from game data)
local TARGET_COSTS = {
    1, 1500, 5000, 15000, 60000, 250000, 1000000, 4000000,
    15000000, 60000000, 250000000, 1000000000, 4000000000, 15000000000,
    60000000000, 250000000000, 1000000000000, 3000000000000, 10000000000000, 50000000000000,
    2e14, 1e15, 4e15, 1.5e16, 5e16, 2e17, 7.5e17, 2.5e18, 7.5e18, 2.5e19, 1e20, 4e20
}

local FARM_COSTS = {
    [2] = 20000,
    [3] = 40000000,
    [4] = 50000000000,
    [5] = 30000000000000,
    [6] = 1e16,
}

local GUN_COSTS = {
    { 2, 30 }, { 3, 2000 }, { 4, 25000 }, { 5, 300000 }, { 6, 1500000 },
    { 7, 20000000 }, { 8, 300000000 }, { 9, 3000000000 }, { 10, 40000000000 },
    { 11, 500000000000 }, { 12, 6000000000000 }, { 13, 75000000000000 },
    { 14, 7.5e14 }, { 15, 6e15 }, { 16, 4e16 }, { 17, 3e17 },
    { 18, 1.5e18 }, { 19, 6e18 }, { 20, 2e19 }, { 24, 3e20 }
}

local function getNextUnownedGun()
    local ownedRaw = tostring(LocalPlayer:GetAttribute("OwnedGuns") or "")
    local owned = {}
    for idStr in string.gmatch(ownedRaw, "%d+") do
        local id = tonumber(idStr)
        if id then owned[id] = true end
    end
    for _, entry in ipairs(GUN_COSTS) do
        if not owned[entry[1]] then
            return entry[1], entry[2]
        end
    end
    return nil, nil
end

-- Remote helpers
local function fireRemote(name, ...)
    local r = Remotes:FindFirstChild(name)
    if not r or not r:IsA("RemoteEvent") then
        return false
    end
    local ok = pcall(r.FireServer, r, ...)
    return ok
end

-- Discover any backend tap/boost remotes dynamically
local TapRemotes = {}
local function refreshTapRemotes()
    TapRemotes = {}
    for _, child in ipairs(Remotes:GetChildren()) do
        if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
            local lower = string.lower(child.Name)
            if string.find(lower, "tap", 1, true) or string.find(lower, "boost", 1, true) then
                table.insert(TapRemotes, child)
            end
        end
    end
end
refreshTapRemotes()

-- Character helpers
local function getCharacter()
    return LocalPlayer.Character
end

local function getHRP()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

-- Pet / Bag helpers
local function getPetsList()
    local pets = {}
    pcall(function()
        fireRemote("EggAction", "Sync")
    end)
    if Modules.Eggs and type(Modules.Eggs.GetPets) == "function" then
        local ok, res = pcall(Modules.Eggs.GetPets)
        if ok and type(res) == "table" then
            return res
        end
    end
    local attr = LocalPlayer:GetAttribute("Pets")
    if type(attr) == "string" and #attr > 0 then
        local ok, res = pcall(HttpService.JSONDecode, HttpService, attr)
        if ok and type(res) == "table" then
            return res
        end
    end
    return pets
end

local function sellPetsFiltered(maxIncome)
    if State.Selling then return 0 end
    State.Selling = true
    local sold = 0
    pcall(function()
        local pets = getPetsList()
        local toSell = {}
        for _, pet in ipairs(pets) do
            if type(pet) == "table" and pet.Id and not pet.Equipped and not pet.NoSell then
                local income = tonumber(pet.Cash or pet.Income or 0) or 0
                if not maxIncome or income <= maxIncome then
                    table.insert(toSell, pet.Id)
                end
            end
        end
        if #toSell > 0 then
            if LocalPlayer:GetAttribute("HeldPet") then
                fireRemote("EggAction", "Hold", nil)
                task.wait(0.15)
            end
            for _, id in ipairs(toSell) do
                if fireRemote("EggAction", "Sell", id) then
                    sold = sold + 1
                end
                task.wait(0.05)
            end
        end
    end)
    State.Selling = false
    return sold
end

-- Animal Index helpers (Auto Complete Index)
local function getUnlockedAnimalsMap()
    local attrName = (Modules.AnimalIndex and Modules.AnimalIndex.Attribute) or "UnlockedAnimals"
    local unlockedRaw = tostring(LocalPlayer:GetAttribute(attrName) or "")
    local unlocked = {}
    for name in string.gmatch(unlockedRaw, "[^,]+") do
        local trimmed = name:match("^%s*(.-)%s*$")
        if trimmed and #trimmed > 0 then
            unlocked[string.lower(trimmed)] = true
        end
    end
    return unlocked
end

local function getMissingIndexAnimals()
    local missing = {}
    local unlocked = getUnlockedAnimalsMap()

    if Modules.AnimalIndex and type(Modules.AnimalIndex.stages) == "function" then
        local ok, stages = pcall(Modules.AnimalIndex.stages)
        if ok and type(stages) == "table" then
            for _, stage in ipairs(stages) do
                if type(stage) == "table" then
                    local list = stage.animals or stage.Animals or stage
                    if type(list) == "table" then
                        for _, entry in ipairs(list) do
                            local animalName = type(entry) == "table" and (entry.name or entry.Name or entry.Id) or entry
                            if type(animalName) == "string" and #animalName > 0 then
                                if not unlocked[string.lower(animalName)] then
                                    missing[string.lower(animalName)] = true
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return missing, unlocked
end

-- Scope / Snipe helpers
local function cancelCutscene()
    if Config.SilentSnipe and Modules.ShotCutscene and type(Modules.ShotCutscene.cancel) == "function" then
        pcall(Modules.ShotCutscene.cancel)
    end
end

local function equipBestGun()
    local char = getCharacter()
    if char then
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") and child:GetAttribute("GunId") then
                return child
            end
        end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        local bestTool, bestId = nil, -1
        for _, child in ipairs(bp:GetChildren()) do
            if child:IsA("Tool") then
                local gid = tonumber(child:GetAttribute("GunId")) or 0
                if gid > bestId then
                    bestId = gid
                    bestTool = child
                end
            end
        end
        if bestTool then
            local hum = getHumanoid()
            if hum then
                pcall(hum.EquipTool, hum, bestTool)
            end
            return bestTool
        end
    end
    return nil
end

local function getAnimalNameFromObj(obj)
    local a = obj:GetAttribute("Animal") or obj:GetAttribute("Name") or obj:GetAttribute("Kind") or obj.Name
    return a and string.lower(tostring(a)) or ""
end

local function findTargetAnimal()
    local herdView = workspace:FindFirstChild("HerdView")
    if not herdView then return nil end
    local hrp = getHRP()
    local cam = workspace.CurrentCamera
    local origin = (hrp and hrp.Position) or (cam and cam.CFrame.Position) or Vector3.zero

    local missing, unlocked
    local hasMissing = false
    if Config.AutoIndex then
        missing, unlocked = getMissingIndexAnimals()
        hasMissing = next(missing) ~= nil
    end

    local bestMissingId, bestMissingPos, bestMissingDist = nil, nil, math.huge
    local bestId, bestPos, bestDist = nil, nil, math.huge

    for _, obj in ipairs(herdView:GetChildren()) do
        local herdId = obj:GetAttribute("HerdId") or obj.Name
        local pos
        if obj:IsA("Model") then
            pos = obj:GetPivot().Position
        elseif obj:IsA("BasePart") then
            pos = obj.Position
        end
        if pos then
            local d = (pos - origin).Magnitude
            if Config.AutoIndex then
                local aname = getAnimalNameFromObj(obj)
                local isWanted = (hasMissing and missing[aname]) or (not hasMissing and unlocked and not unlocked[aname])
                if isWanted and d < bestMissingDist then
                    bestMissingDist = d
                    bestMissingId = herdId
                    bestMissingPos = pos
                end
            end
            if d < bestDist then
                bestDist = d
                bestId = herdId
                bestPos = pos
            end
        end
    end

    if bestMissingId then
        return bestMissingId, bestMissingPos, true
    end
    return bestId, bestPos, false
end

local function moveToScopeLine()
    local scopeZone = workspace:FindFirstChild("ScopeZone")
    local hrp = getHRP()
    if scopeZone and hrp then
        local targetPos = scopeZone:IsA("Model") and scopeZone:GetPivot().Position or scopeZone.Position
        if (hrp.Position - targetPos).Magnitude > 6 then
            hrp.CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
            task.wait(0.2)
        end
    end
end

local function doSingleSnipe()
    local id, pos, isIndexTarget = findTargetAnimal()
    if not id or not pos then
        State.Status = "Waiting for animal..."
        return false
    end

    equipBestGun()
    if not Config.SilentSnipe then
        moveToScopeLine()
    else
        cancelCutscene()
    end

    State.Status = (isIndexTarget and "Index snipe: " or "Sniping: ") .. tostring(id)
    fireRemote("ShotFx", pos)
    fireRemote("HerdShoot", id)
    State.Shots = State.Shots + 1
    State.Kills = State.Kills + 1
    State.LastKill = os.clock()

    if Config.AutoEquipBest then
        task.delay(0.35, function()
            if State.Running and Config.AutoEquipBest then
                fireRemote("EggAction", "EquipBest")
            end
        end)
    end
    return true
end

-- Backend + Multi-Method Tap x2
local function clickButtonAllMethods(btn)
    if not btn then return false end
    local clicked = false

    -- Method 1: getconnections on Activated & MouseButton1Click
    if getConnsFn then
        for _, sigName in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
            local ok, conns = pcall(getConnsFn, btn[sigName])
            if ok and type(conns) == "table" and #conns > 0 then
                for _, conn in ipairs(conns) do
                    if type(conn.Function) == "function" then
                        task.spawn(conn.Function)
                        clicked = true
                    elseif conn.Fire then
                        pcall(conn.Fire, conn)
                        clicked = true
                    end
                end
            end
        end
    end

    -- Method 2: firesignal fallback
    if fireSigFn then
        for _, sigName in ipairs({ "Activated", "MouseButton1Click" }) do
            local ok = pcall(fireSigFn, btn[sigName])
            if ok then clicked = true end
        end
    end

    -- Method 3: VirtualInputManager physical click on button center
    if VirtualInputManager and btn.Visible then
        pcall(function()
            local inset = GuiService:GetGuiInset()
            local absPos = btn.AbsolutePosition
            local absSize = btn.AbsoluteSize
            local x = absPos.X + (absSize.X / 2) + inset.X
            local y = absPos.Y + (absSize.Y / 2) + inset.Y
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
            clicked = true
        end)
    end

    return clicked
end

local lastTapFire = 0
local function doTapBoost()
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local afkGui = pg and pg:FindFirstChild("AfkStation")
    local isTraining = (LocalPlayer:GetAttribute("AfkTraining") == true) or (afkGui and afkGui.Enabled == true)
    if not isTraining then return end

    -- Rate-limit backend AfkBoost firing to avoid server throttle
    local now = os.clock()
    local boostUntil = tonumber(LocalPlayer:GetAttribute("AfkBoostUntil")) or 0
    local serverNow = workspace:GetServerTimeNow()
    if (boostUntil - serverNow < 2) or (now - lastTapFire >= 0.6) then
        lastTapFire = now
        fireRemote("AfkBoost")
    end

    -- Fallback: UI buttons in AfkStation (if Tap button is present)
    if afkGui then
        for _, desc in ipairs(afkGui:GetDescendants()) do
            if desc:IsA("GuiButton") and desc.Visible then
                local lname = string.lower(desc.Name)
                if string.find(lname, "tap", 1, true) or string.find(lname, "boost", 1, true) or lname == "button" then
                    clickButtonAllMethods(desc)
                end
            end
        end
    end
end

-- Training helpers
local function doTrainingStep()
    local hrp = getHRP()
    local stations = workspace:FindFirstChild("AfkStations")
    if hrp and stations then
        local myStation = stations:FindFirstChild(tostring(LocalPlayer.UserId))
            or stations:FindFirstChild(LocalPlayer.Name)
            or stations:GetChildren()[1]
        if myStation then
            local zone = myStation:FindFirstChild("Zone") or myStation
            local pos = zone:IsA("Model") and zone:GetPivot().Position or zone.Position
            if pos and (hrp.Position - pos).Magnitude > 6 then
                State.Status = "Moving to training target"
                hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
            end
        end
    end
    if Config.AutoTapBoost then
        doTapBoost()
    end
end

-- Hide Other Pets
local function applyHideOtherPets(hide)
    pcall(function()
        LocalPlayer:SetAttribute("ShowOtherPets", not hide)
    end)
    fireRemote("SetPetVisibility", not hide)
    pcall(function()
        local petsView = workspace:FindFirstChild("PetsView")
        if petsView then
            for _, model in ipairs(petsView:GetChildren()) do
                if model:IsA("Model") then
                    local owner = model:GetAttribute("Owner") or model:GetAttribute("UserId")
                    if owner and tostring(owner) ~= tostring(LocalPlayer.UserId) then
                        for _, p in ipairs(model:GetDescendants()) do
                            if p:IsA("BasePart") then
                                p.LocalTransparencyModifier = hide and 1 or 0
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- Load WindUI
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

WindUI:AddTheme({
    Name = "ClipperDark",
    Accent = "#141418",
    Background = "#060608",
    Outline = "#141418",
    Text = "#f4f4f5",
    Placeholder = "#71717a",
    Button = "#1c1c22",
    Icon = "#a1a1aa",
})

local Window = WindUI:CreateWindow({
    Title = HUB_NAME .. " — Snipe For Animals",
    Icon = LOGO_ASSET,
    Author = HUB_NAME,
    Folder = CONFIG_FOLDER,
    Size = UDim2.fromOffset(600, 470),
    MinSize = Vector2.new(540, 360),
    MaxSize = Vector2.new(860, 600),
    Transparent = false,
    Theme = "ClipperDark",
    Resizable = true,
    SideBarWidth = 195,
    Background = BG_ASSET,
    BackgroundImageTransparency = 0.32,
    HideSearchBar = false,
    ScrollBarEnabled = true,
})

if Enum.KeyCode[Config.MenuKey] then
    pcall(function()
        Window:SetToggleKey(Enum.KeyCode[Config.MenuKey])
    end)
end

-- ============================================================
-- 1. COMMUNITY TAB (Topmost & Default)
-- ============================================================
local CommunityTab = Window:Tab({
    Title = "Community",
    Icon = "users",
})

local DiscordSection = CommunityTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Discord & YouTube",
    Desc = "Join Clipper Hub community for updates, scripts, and support.",
})

local CommunityInfo = DiscordSection:Paragraph({
    Title = "Clipper Hub Official Links",
    Desc = "Discord: " .. DISCORD_INVITE .. "\nYouTube: " .. YOUTUBE_URL,
    Image = LOGO_ASSET,
})

task.spawn(function()
    if req then
        local ok, res = pcall(req, {
            Url = "https://discord.com/api/v10/invites/" .. DISCORD_CODE .. "?with_counts=true",
            Method = "GET",
        })
        if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
            local ok2, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
            if ok2 and type(data) == "table" then
                local members = data.approximate_member_count or "?"
                local online = data.approximate_presence_count or "?"
                pcall(function()
                    CommunityInfo:SetDesc(string.format(
                        "Discord: %s\nMembers: %s | Online: %s\nYouTube: %s",
                        DISCORD_INVITE, tostring(members), tostring(online), YOUTUBE_URL
                    ))
                end)
            end
        end
    end
end)

DiscordSection:Button({
    Title = "Copy Discord Invite",
    Desc = DISCORD_INVITE,
    Icon = "message-circle",
    Callback = function()
        local ok = copyToClipboard(DISCORD_INVITE)
        WindUI:Notify({
            Title = HUB_NAME,
            Content = ok and "Copied Discord invite link!" or ("Discord: " .. DISCORD_INVITE),
            Duration = 3,
            Icon = "check",
        })
    end,
})

DiscordSection:Button({
    Title = "Copy YouTube Link",
    Desc = YOUTUBE_URL,
    Icon = "youtube",
    Callback = function()
        local ok = copyToClipboard(YOUTUBE_URL)
        WindUI:Notify({
            Title = HUB_NAME,
            Content = ok and "Copied YouTube link!" or ("YouTube: " .. YOUTUBE_URL),
            Duration = 3,
            Icon = "check",
        })
    end,
})

-- ============================================================
-- 2. HOME TAB (Dynamic Task Order UI matching reference)
-- ============================================================
local HomeTab = Window:Tab({
    Title = "Home",
    Icon = "house",
})

local TaskOrderSection = HomeTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Task Order",
})

local DEFAULT_TASK_ORDER = {
    "Snipe",
    "Index",
    "Cycle",
    "UpgradeTarget",
    "UpgradeFarm",
    "BuyGun",
}

-- Ensure Config.TaskOrder only contains valid movable keys
do
    local validSet = {}
    for _, k in ipairs(DEFAULT_TASK_ORDER) do validSet[k] = true end
    local cleaned = {}
    local seen = {}
    if type(Config.TaskOrder) == "table" then
        for _, k in ipairs(Config.TaskOrder) do
            if validSet[k] and not seen[k] then
                seen[k] = true
                table.insert(cleaned, k)
            end
        end
    end
    for _, k in ipairs(DEFAULT_TASK_ORDER) do
        if not seen[k] then
            table.insert(cleaned, k)
        end
    end
    Config.TaskOrder = cleaned
end

local TASK_META = {
    Snipe = { title = "Auto Snipe", desc = "Targets & shoots animals in HerdView" },
    Index = { title = "Auto Complete Index", desc = "Prioritizes missing Animal Index targets" },
    Cycle = { title = "Training + Snipe Cycle", desc = "Alternates sniping and training" },
    UpgradeTarget = { title = "Upgrade Target (Dummy)", desc = "Upgrades AFK dummy when Money is enough" },
    UpgradeFarm = { title = "Upgrade Farm", desc = "Upgrades farm slots when Money is enough" },
    BuyGun = { title = "Auto Buy Gun", desc = "Buys & equips next gun when affordable" },
}

local function isMovableTaskEnabled(key)
    if key == "Snipe" then return Config.AutoSnipe
    elseif key == "Index" then return Config.AutoIndex
    elseif key == "Cycle" then return Config.AutoCycle
    elseif key == "UpgradeTarget" then return Config.AutoUpTarget
    elseif key == "UpgradeFarm" then return Config.AutoUpFarm
    elseif key == "BuyGun" then return Config.AutoBuyGun
    end
    return false
end

local function getActiveMovableTasks()
    local active = {}
    for _, key in ipairs(Config.TaskOrder) do
        if isMovableTaskEnabled(key) then
            table.insert(active, key)
        end
    end
    return active
end

-- Resolve the WindUI section's Roblox container for custom Task Order rows
local taskCardContainer = nil
do
    local probe = TaskOrderSection:Paragraph({ Title = "Loading...", Desc = "" })
    local probeMain = probe and probe.UIElements and probe.UIElements.Main
    if probeMain and probeMain.Parent then
        local parentContainer = probeMain.Parent
        local card = Instance.new("Frame")
        card.Name = "ClipperTaskOrderCard"
        card.Size = UDim2.new(1, 0, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
        card.BackgroundTransparency = 0.14
        card.BorderSizePixel = 0
        card.LayoutOrder = probeMain.LayoutOrder
        card.Parent = parentContainer

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(24, 24, 30)
        stroke.Thickness = 1
        stroke.Parent = card

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 12)
        pad.PaddingBottom = UDim.new(0, 12)
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.Parent = card

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 8)
        layout.Parent = card

        taskCardContainer = card
        pcall(function() probe:Destroy() end)
        if probeMain and probeMain.Parent then
            probeMain:Destroy()
        end
    end
end

local rebuildTaskOrderUI

local function moveActiveTask(key, dir)
    local active = getActiveMovableTasks()
    local pos = table.find(active, key)
    if not pos then return end
    local targetPos = pos + dir
    if targetPos < 1 or targetPos > #active then return end
    local otherKey = active[targetPos]
    local i1 = table.find(Config.TaskOrder, key)
    local i2 = table.find(Config.TaskOrder, otherKey)
    if i1 and i2 then
        Config.TaskOrder[i1], Config.TaskOrder[i2] = Config.TaskOrder[i2], Config.TaskOrder[i1]
        saveConfig()
        rebuildTaskOrderUI()
    end
end

local function createTaskRow(orderNum, titleText, descText, isLocked, taskKey, canUp, canDown, layoutOrder)
    local row = Instance.new("Frame")
    row.Name = "TaskRow_" .. tostring(layoutOrder)
    row.Size = UDim2.new(1, 0, 0, 52)
    row.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    row.BackgroundTransparency = 0.12
    row.BorderSizePixel = 0
    row.LayoutOrder = layoutOrder
    row.Parent = taskCardContainer

    local rCorner = Instance.new("UICorner")
    rCorner.CornerRadius = UDim.new(0, 8)
    rCorner.Parent = row

    local rStroke = Instance.new("UIStroke")
    rStroke.Color = Color3.fromRGB(26, 26, 32)
    rStroke.Thickness = 1
    rStroke.Parent = row

    local badge = Instance.new("TextLabel")
    badge.Size = UDim2.fromOffset(26, 26)
    badge.Position = UDim2.new(0, 12, 0.5, -13)
    badge.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
    badge.BorderSizePixel = 0
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 12
    badge.TextColor3 = isLocked and Color3.fromRGB(160, 160, 175) or Color3.fromRGB(244, 244, 245)
    badge.Text = isLocked and "LOCK" or tostring(orderNum)
    badge.Parent = row

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 6)
    bCorner.Parent = badge

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -130, 0, 20)
    titleLbl.Position = UDim2.new(0, 48, 0, 7)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = Color3.fromRGB(244, 244, 245)
    titleLbl.TextStrokeTransparency = 0.5
    titleLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    titleLbl.Text = titleText
    titleLbl.Parent = row

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -130, 0, 16)
    descLbl.Position = UDim2.new(0, 48, 0, 28)
    descLbl.BackgroundTransparency = 1
    descLbl.Font = Enum.Font.Gotham
    descLbl.TextSize = 11
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.TextColor3 = Color3.fromRGB(180, 180, 190)
    descLbl.TextStrokeTransparency = 0.55
    descLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    descLbl.Text = descText
    descLbl.Parent = row

    if not isLocked and taskKey then
        local function makeArrowBtn(text, xOffset, enabled, dir)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.fromOffset(28, 28)
            btn.Position = UDim2.new(1, xOffset, 0.5, -14)
            btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
            btn.BorderSizePixel = 0
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 13
            btn.Text = text
            btn.AutoButtonColor = enabled
            btn.TextColor3 = enabled and Color3.fromRGB(244, 244, 245) or Color3.fromRGB(82, 82, 91)
            btn.Parent = row

            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 6)
            c.Parent = btn

            local s = Instance.new("UIStroke")
            s.Color = Color3.fromRGB(28, 28, 34)
            s.Thickness = 1
            s.Parent = btn

            if enabled then
                btn.MouseButton1Click:Connect(function()
                    moveActiveTask(taskKey, dir)
                end)
            end
        end

        makeArrowBtn("^", -70, canUp, -1)
        makeArrowBtn("v", -36, canDown, 1)
    end
end

local statusSubLabel = nil

rebuildTaskOrderUI = function()
    if not taskCardContainer then return end
    for _, child in ipairs(taskCardContainer:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") and not child:IsA("UICorner") and not child:IsA("UIStroke") then
            child:Destroy()
        end
    end
    statusSubLabel = nil

    -- Header row with Reset button
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 28)
    header.BackgroundTransparency = 1
    header.LayoutOrder = 1
    header.Parent = taskCardContainer

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(1, -90, 1, 0)
    hTitle.BackgroundTransparency = 1
    hTitle.Font = Enum.Font.GothamBold
    hTitle.TextSize = 15
    hTitle.TextXAlignment = Enum.TextXAlignment.Left
    hTitle.TextColor3 = Color3.fromRGB(244, 244, 245)
    hTitle.TextStrokeTransparency = 0.5
    hTitle.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    hTitle.Text = "Task Order"
    hTitle.Parent = header

    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.fromOffset(72, 26)
    resetBtn.Position = UDim2.new(1, -72, 0.5, -13)
    resetBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    resetBtn.BorderSizePixel = 0
    resetBtn.Font = Enum.Font.GothamMedium
    resetBtn.TextSize = 12
    resetBtn.TextColor3 = Color3.fromRGB(228, 228, 231)
    resetBtn.Text = "Reset"
    resetBtn.Parent = header

    local rCorner = Instance.new("UICorner")
    rCorner.CornerRadius = UDim.new(0, 6)
    rCorner.Parent = resetBtn

    local rStroke = Instance.new("UIStroke")
    rStroke.Color = Color3.fromRGB(28, 28, 34)
    rStroke.Thickness = 1
    rStroke.Parent = resetBtn

    resetBtn.MouseButton1Click:Connect(function()
        Config.TaskOrder = table.clone(DEFAULT_TASK_ORDER)
        saveConfig()
        rebuildTaskOrderUI()
    end)

    local sub = Instance.new("TextLabel")
    sub.Name = "Subtitle"
    sub.Size = UDim2.new(1, 0, 0, 0)
    sub.AutomaticSize = Enum.AutomaticSize.Y
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 12
    sub.TextWrapped = true
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.TextColor3 = Color3.fromRGB(185, 185, 195)
    sub.TextStrokeTransparency = 0.55
    sub.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    sub.Text = "Rows run in the order shown. Background tasks (Equip Best, Claims, Sell) run automatically. Auto Training stays last."
    sub.LayoutOrder = 2
    sub.Parent = taskCardContainer
    statusSubLabel = sub

    local active = getActiveMovableTasks()
    local orderIndex = 3

    for i, key in ipairs(active) do
        local meta = TASK_META[key]
        createTaskRow(
            i,
            meta and meta.title or key,
            meta and meta.desc or "",
            false,
            key,
            i > 1,
            i < #active,
            orderIndex
        )
        orderIndex = orderIndex + 1
    end

    if Config.AutoTrain then
        createTaskRow(
            nil,
            "Auto Training",
            "Idle activity, runs last",
            true,
            nil,
            false,
            false,
            orderIndex
        )
        orderIndex = orderIndex + 1
    end

    if #active == 0 and not Config.AutoTrain then
        local empty = Instance.new("TextLabel")
        empty.Name = "EmptyState"
        empty.Size = UDim2.new(1, 0, 0, 36)
        empty.BackgroundTransparency = 1
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.TextColor3 = Color3.fromRGB(113, 113, 122)
        empty.Text = "No active tasks. Enable features in Farming or Economy."
        empty.LayoutOrder = orderIndex
        empty.Parent = taskCardContainer
    end
end

local function refreshTaskDisplay()
    -- Live status update on subtitle without recreating buttons
    if statusSubLabel and statusSubLabel.Parent then
        statusSubLabel.Text = string.format(
            "Rows run in the order shown. Auto Training stays last.\nStatus: %s | Shots: %d | Kills: %d",
            State.Status, State.Shots, State.Kills
        )
    end
end

rebuildTaskOrderUI()

-- ============================================================
-- 2. FARMING TAB
-- ============================================================
local FarmingTab = Window:Tab({
    Title = "Farming",
    Icon = "crosshair",
})

local SnipeSection = FarmingTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Sniping",
})

SnipeSection:Toggle({
    Title = "Auto Snipe",
    Desc = "Automatically targets and shoots animals in HerdView.",
    Value = Config.AutoSnipe,
    Callback = function(v)
        Config.AutoSnipe = v
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

SnipeSection:Toggle({
    Title = "Silent Snipe",
    Desc = "Hidden shots, skips scope intro and shot cutscene.",
    Value = Config.SilentSnipe,
    Callback = function(v)
        Config.SilentSnipe = v
        saveConfig()
    end,
})

local TrainSection = FarmingTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Training & Cycle",
})

TrainSection:Toggle({
    Title = "Auto Training",
    Desc = "Trains at your AFK target station.",
    Value = Config.AutoTrain,
    Callback = function(v)
        Config.AutoTrain = v
        if not v then
            fireRemote("AfkLeave")
        end
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

TrainSection:Toggle({
    Title = "Auto Tap x2",
    Desc = "Fires tap remotes and clicks the x2 boost button.",
    Value = Config.AutoTapBoost,
    Callback = function(v)
        Config.AutoTapBoost = v
        saveConfig()
    end,
})

TrainSection:Toggle({
    Title = "Training + Snipe Cycle",
    Desc = "Alternates between training and sniping.",
    Value = Config.AutoCycle,
    Callback = function(v)
        Config.AutoCycle = v
        State.CycleCount = 0
        State.CyclePhase = "snipe"
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

TrainSection:Slider({
    Title = "Snipes per Cycle",
    Step = 1,
    Value = { Min = 1, Max = 50, Default = Config.CycleSnipes },
    Callback = function(v)
        Config.CycleSnipes = v
        saveConfig()
    end,
})

TrainSection:Slider({
    Title = "Training Time (s)",
    Step = 5,
    Value = { Min = 10, Max = 300, Default = Config.CycleTrain },
    Callback = function(v)
        Config.CycleTrain = v
        saveConfig()
    end,
})

local AnimalSection = FarmingTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Animals, Index & Quests",
})

AnimalSection:Toggle({
    Title = "Auto Complete Index",
    Desc = "Prioritizes missing Animal Index targets when sniping.",
    Value = Config.AutoIndex,
    Callback = function(v)
        Config.AutoIndex = v
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

AnimalSection:Toggle({
    Title = "Collect Index",
    Desc = "Automatically claims completed Animal Index rewards.",
    Value = Config.AutoCollectIndex,
    Callback = function(v)
        Config.AutoCollectIndex = v
        saveConfig()
    end,
})

AnimalSection:Toggle({
    Title = "Auto Equip Best",
    Desc = "Automatically equips your best animals when caught or toggled.",
    Value = Config.AutoEquipBest,
    Callback = function(v)
        Config.AutoEquipBest = v
        if v then
            fireRemote("EggAction", "EquipBest")
        end
        saveConfig()
    end,
})

AnimalSection:Toggle({
    Title = "Auto Daily Quest",
    Desc = "Automatically claims completed Bounty / Daily Quests.",
    Value = Config.AutoQuest,
    Callback = function(v)
        Config.AutoQuest = v
        saveConfig()
    end,
})

AnimalSection:Toggle({
    Title = "Auto Free Reroll",
    Desc = "Automatically rerolls daily quests when free.",
    Value = Config.AutoReroll,
    Callback = function(v)
        Config.AutoReroll = v
        saveConfig()
    end,
})

-- ============================================================
-- 3. ECONOMY & UPGRADES TAB
-- ============================================================
local EconomyTab = Window:Tab({
    Title = "Economy",
    Icon = "coins",
})

local SellSection = EconomyTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Selling",
})

SellSection:Toggle({
    Title = "Sell All",
    Desc = "Automatically sells unequipped animals on interval.",
    Value = Config.AutoSellAll,
    Callback = function(v)
        Config.AutoSellAll = v
        saveConfig()
    end,
})

SellSection:Slider({
    Title = "Sell All Interval (s)",
    Step = 5,
    Value = { Min = 10, Max = 300, Default = Config.SellAllEvery },
    Callback = function(v)
        Config.SellAllEvery = v
        saveConfig()
    end,
})

SellSection:Toggle({
    Title = "Sell with Income /s",
    Desc = "Sells unequipped animals below the income limit.",
    Value = Config.AutoSellIncome,
    Callback = function(v)
        Config.AutoSellIncome = v
        saveConfig()
    end,
})

SellSection:Slider({
    Title = "Income Limit ($/s)",
    Step = 50,
    Value = { Min = 50, Max = 50000, Default = Config.SellIncome },
    Callback = function(v)
        Config.SellIncome = v
        saveConfig()
    end,
})

SellSection:Slider({
    Title = "Sell Income Interval (s)",
    Step = 5,
    Value = { Min = 10, Max = 300, Default = Config.SellIncomeEvery },
    Callback = function(v)
        Config.SellIncomeEvery = v
        saveConfig()
    end,
})

local UpgradeSection = EconomyTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Upgrades & Claims",
})

UpgradeSection:Toggle({
    Title = "Auto Buy Gun",
    Desc = "Buys and equips the next gun when affordable.",
    Value = Config.AutoBuyGun,
    Callback = function(v)
        Config.AutoBuyGun = v
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

UpgradeSection:Toggle({
    Title = "Auto Upgrade Target",
    Desc = "Automatically upgrades your AFK training target.",
    Value = Config.AutoUpTarget,
    Callback = function(v)
        Config.AutoUpTarget = v
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

UpgradeSection:Toggle({
    Title = "Auto Upgrade Farm",
    Desc = "Automatically upgrades farm for more animal slots.",
    Value = Config.AutoUpFarm,
    Callback = function(v)
        Config.AutoUpFarm = v
        saveConfig()
        rebuildTaskOrderUI()
    end,
})

UpgradeSection:Toggle({
    Title = "Auto Offline",
    Desc = "Automatically claims offline earnings.",
    Value = Config.AutoOffline,
    Callback = function(v)
        Config.AutoOffline = v
        saveConfig()
    end,
})

UpgradeSection:Toggle({
    Title = "Auto Free Chest",
    Desc = "Automatically claims the free chest.",
    Value = Config.AutoFreeChest,
    Callback = function(v)
        Config.AutoFreeChest = v
        saveConfig()
    end,
})

-- ============================================================
-- 4. SETTINGS TAB
-- ============================================================
local SettingsTab = Window:Tab({
    Title = "Settings",
    Icon = "settings",
})

local MiscSection = SettingsTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Interface & System",
})

MiscSection:Toggle({
    Title = "Hide Others Pets",
    Desc = "Hides other players' pets locally.",
    Value = Config.HideOtherPets,
    Callback = function(v)
        Config.HideOtherPets = v
        applyHideOtherPets(v)
        saveConfig()
    end,
})

MiscSection:Toggle({
    Title = "Anti AFK",
    Desc = "Prevents idle kick while farming.",
    Value = Config.AntiAFK,
    Callback = function(v)
        Config.AntiAFK = v
        saveConfig()
    end,
})

MiscSection:Toggle({
    Title = "Auto Rejoin",
    Desc = "Automatically rejoins the game if disconnected or kicked.",
    Value = Config.AutoRejoin,
    Callback = function(v)
        Config.AutoRejoin = v
        saveConfig()
    end,
})

MiscSection:Toggle({
    Title = "Boost FPS",
    Desc = "Reduces shadows, particles, and render quality for higher FPS.",
    Value = Config.BoostFPS,
    Callback = function(v)
        Config.BoostFPS = v
        applyBoostFPS(v)
        saveConfig()
    end,
})

MiscSection:Toggle({
    Title = "Auto Save Config",
    Desc = "Saves changes automatically to " .. CONFIG_FILE,
    Value = Config.AutoSaveConfig,
    Callback = function(v)
        Config.AutoSaveConfig = v
        if v then saveConfig(true) end
    end,
})

local ConfigSection = SettingsTab:Section({
    Box = true,
    Boxborder = true,
    Opened = true,
    Title = "Config Management",
})

ConfigSection:Button({
    Title = "Save Config",
    Desc = "Manually saves current settings to " .. CONFIG_FILE,
    Icon = "save",
    Callback = function()
        saveConfig(true)
        WindUI:Notify({
            Title = HUB_NAME,
            Content = "Config saved!",
            Duration = 3,
            Icon = "check",
        })
    end,
})

ConfigSection:Button({
    Title = "Load Config",
    Desc = "Reloads saved settings from " .. CONFIG_FILE,
    Icon = "folder-open",
    Callback = function()
        loadConfig()
        applyHideOtherPets(Config.HideOtherPets)
        applyBoostFPS(Config.BoostFPS)
        rebuildTaskOrderUI()
        WindUI:Notify({
            Title = HUB_NAME,
            Content = "Config loaded! Re-open or refresh toggles if needed.",
            Duration = 3,
            Icon = "check",
        })
    end,
})

ConfigSection:Button({
    Title = "Reset Default",
    Desc = "Resets all settings back to default values.",
    Icon = "rotate-ccw",
    Callback = function()
        Config = cloneDefaultConfig()
        saveConfig(true)
        applyHideOtherPets(Config.HideOtherPets)
        applyBoostFPS(Config.BoostFPS)
        fireRemote("AfkLeave")
        rebuildTaskOrderUI()
        WindUI:Notify({
            Title = HUB_NAME,
            Content = "All settings reset to default!",
            Duration = 3,
            Icon = "check",
        })
    end,
})

MiscSection:Keybind({
    Title = "Menu Toggle Key",
    Value = Config.MenuKey,
    Callback = function(key)
        local keyName = typeof(key) == "EnumItem" and key.Name or tostring(key)
        Config.MenuKey = keyName
        if Enum.KeyCode[keyName] then
            pcall(function()
                Window:SetToggleKey(Enum.KeyCode[keyName])
            end)
        end
        saveConfig()
    end,
})

MiscSection:Button({
    Title = "Unload " .. HUB_NAME,
    Desc = "Stops all loops and closes the UI.",
    Icon = "power",
    Callback = function()
        if type(genv.CLIPPER_SFA_STOP) == "function" then
            genv.CLIPPER_SFA_STOP()
        end
    end,
})

-- Select Community tab by default
CommunityTab:Select()

-- Ensure all WindUI text stays crisp over bright areas of the background photo
task.defer(function()
    pcall(function()
        local root = Window.UIElements and (Window.UIElements.Main or Window.UIElements.ScreenGui)
        if not root then return end
        local gui = root:FindFirstAncestorOfClass("ScreenGui") or root
        local function styleText(obj)
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                obj.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                obj.TextStrokeTransparency = 0.55
            end
        end
        for _, desc in ipairs(gui:GetDescendants()) do
            styleText(desc)
        end
        table.insert(State.Connections, gui.DescendantAdded:Connect(styleText))
    end)
end)

-- ============================================================
-- BACKGROUND LOOPS
-- ============================================================
-- Anti-AFK
table.insert(State.Connections, LocalPlayer.Idled:Connect(function()
    if State.Running and Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Auto Rejoin on disconnect/kick prompt
table.insert(State.Connections, GuiService.ErrorMessageChanged:Connect(function()
    if State.Running and Config.AutoRejoin then
        task.wait(1)
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
end))

pcall(function()
    local promptOverlay = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
    if promptOverlay then
        table.insert(State.Connections, promptOverlay.ChildAdded:Connect(function(child)
            if State.Running and Config.AutoRejoin and child.Name == "ErrorPrompt" then
                task.wait(1.5)
                pcall(function()
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                end)
            end
        end))
    end
end)

if Config.BoostFPS then
    applyBoostFPS(true)
end

-- Auto Equip Best on Pets attribute change (works for manual catches too)
table.insert(State.Connections, LocalPlayer:GetAttributeChangedSignal("Pets"):Connect(function()
    if State.Running and Config.AutoEquipBest then
        task.delay(0.25, function()
            if State.Running and Config.AutoEquipBest then
                fireRemote("EggAction", "EquipBest")
            end
        end)
    end
end))

-- Main Farm / Cycle Loop (respects TaskOrder priority; AutoTrain stays last)
task.spawn(function()
    while State.Running do
        local acted = false
        for _, taskKey in ipairs(Config.TaskOrder) do
            if taskKey == "Cycle" and Config.AutoCycle then
                acted = true
                if State.CyclePhase == "snipe" then
                    if doSingleSnipe() then
                        State.CycleCount = State.CycleCount + 1
                    end
                    if State.CycleCount >= Config.CycleSnipes then
                        State.CycleCount = 0
                        State.CyclePhase = "train"
                        State.CycleUntil = os.clock() + Config.CycleTrain
                    end
                    task.wait(0.6)
                else
                    doTrainingStep()
                    if os.clock() >= State.CycleUntil then
                        fireRemote("AfkLeave")
                        State.CyclePhase = "snipe"
                    end
                    task.wait(0.25)
                end
                break
            elseif (taskKey == "Snipe" and Config.AutoSnipe) or (taskKey == "Index" and Config.AutoIndex) then
                acted = true
                doSingleSnipe()
                task.wait(0.6)
                break
            end
        end

        if not acted then
            if Config.AutoTrain then
                doTrainingStep()
                task.wait(0.25)
            else
                if Config.AutoTapBoost then
                    doTapBoost()
                end
                State.Status = "Idle"
                task.wait(0.35)
            end
        end
    end
end)

-- Background Sell, Claims & Upgrade Loop (respects TaskOrder priority)
task.spawn(function()
    local lastSellAll = 0
    local lastSellIncome = 0
    local lastUpgrade = 0
    while State.Running do
        local now = os.clock()
        if Config.AutoSellAll and (now - lastSellAll >= Config.SellAllEvery) then
            lastSellAll = now
            sellPetsFiltered(nil)
        end
        if Config.AutoSellIncome and (now - lastSellIncome >= Config.SellIncomeEvery) then
            lastSellIncome = now
            sellPetsFiltered(Config.SellIncome)
        end

        if now - lastUpgrade >= 3 then
            lastUpgrade = now
            local money = tonumber(LocalPlayer:GetAttribute("Money")) or 0

            for _, taskKey in ipairs(Config.TaskOrder) do
                if taskKey == "UpgradeTarget" and Config.AutoUpTarget then
                    local lvl = tonumber(LocalPlayer:GetAttribute("AfkTargetLevel")) or 0
                    local cost = TARGET_COSTS[lvl + 1]
                    if cost and money >= cost then
                        fireRemote("AfkUpgrade")
                        money = money - cost
                    end
                elseif taskKey == "UpgradeFarm" and Config.AutoUpFarm then
                    local farmLvl = tonumber(LocalPlayer:GetAttribute("FarmLevel")) or 1
                    local farmCost = FARM_COSTS[math.max(farmLvl, 1) + 1]
                    if farmCost and money >= farmCost then
                        fireRemote("FarmUpgrade")
                        money = money - farmCost
                    end
                elseif taskKey == "BuyGun" and Config.AutoBuyGun then
                    local nextGun, gunCost = getNextUnownedGun()
                    if nextGun and gunCost and money >= gunCost then
                        fireRemote("GunShopBuy", nextGun)
                        fireRemote("GunShopEquip", nextGun)
                        money = money - gunCost
                    end
                end
            end

            if Config.AutoQuest or Config.AutoReroll then
                local rawQ = LocalPlayer:GetAttribute("DailyQuests")
                local okQ, qData = false, nil
                if type(rawQ) == "string" and #rawQ > 0 then
                    okQ, qData = pcall(HttpService.JSONDecode, HttpService, rawQ)
                end
                if okQ and type(qData) == "table" and type(qData.Slots) == "table" then
                    for slot, info in ipairs(qData.Slots) do
                        if type(info) == "table" then
                            local got = tonumber(info.Got) or 0
                            local goal = tonumber(info.Goal) or math.huge
                            if Config.AutoQuest and got >= goal and not info.Claimed then
                                fireRemote("Bounty", "Reward", slot)
                            end
                        end
                    end
                    if Config.AutoReroll and qData.FreeRoll then
                        fireRemote("Bounty", "Reroll", 1)
                    end
                elseif Config.AutoQuest then
                    for slot = 1, 3 do
                        fireRemote("Bounty", "Reward", slot)
                    end
                end
            end
            if Config.AutoCollectIndex and Modules.AnimalIndex and type(Modules.AnimalIndex.claimable) == "function" then
                local ok, list = pcall(Modules.AnimalIndex.claimable)
                if ok and type(list) == "table" then
                    for _, entry in ipairs(list) do
                        fireRemote("ClaimTrail", entry)
                    end
                end
            end
            if Config.AutoOffline then
                fireRemote("OfflineEarnings")
            end
            if Config.AutoFreeChest then
                fireRemote("FreeChestClaim")
            end
            if Config.HideOtherPets then
                applyHideOtherPets(true)
            end
        end
        task.wait(0.5)
        refreshTaskDisplay()
    end
end)

-- Stop / Unload cleanup
genv.CLIPPER_SFA_STOP = function()
    State.Running = false
    for _, conn in ipairs(State.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    State.Connections = {}
    pcall(function()
        Window:Destroy()
    end)
end

WindUI:Notify({
    Title = HUB_NAME .. " Loaded",
    Content = (game.PlaceId == PLACE_ID) and "Ready for Snipe For Animals!" or ("Loaded (PlaceId: " .. tostring(game.PlaceId) .. ")"),
    Duration = 4,
    Icon = LOGO_ASSET,
})
