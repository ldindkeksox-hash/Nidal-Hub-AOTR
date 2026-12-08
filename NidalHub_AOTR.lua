-- NIDAL HUB // ATTACK ON TITAN REVOLUTION
-- Nidal Hub AOTR with an initial Shiganshina Skirmish Auto Hover Farm module.
-- UI dependency: https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua

print("[Nidal Hub AOTR] Starting...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    warn("[Nidal Hub AOTR] LocalPlayer is not available.")
    return
end

if _G.NIDAL_HUB_AOTR_LOADED then
    warn("[Nidal Hub AOTR] The UI is already loaded.")
    return
end
_G.NIDAL_HUB_AOTR_LOADED = true

local AOTR_UNIVERSE_ID = 4658598196
if game.GameId ~= AOTR_UNIVERSE_ID then
    warn("[Nidal Hub AOTR] The UI can open anywhere, but Auto Hover Farm only runs inside the AOTR universe.")
end

local WindUI
local loadOk, loadResult = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua"))()
end)
if not loadOk or type(loadResult) ~= "table" or type(loadResult.CreateWindow) ~= "function" then
    _G.NIDAL_HUB_AOTR_LOADED = nil
    warn("[Nidal Hub AOTR] Could not load the WindUI dependency: " .. tostring(loadResult))
    return
end
WindUI = loadResult

WindUI:AddTheme({
    Name = "Nidal",
    Dark = true,
    Glass = Color3.fromRGB(10, 13, 28),
    Accent = Color3.fromRGB(151, 105, 255),
    Accent2 = Color3.fromRGB(30, 211, 235),
    Outline = Color3.fromRGB(103, 119, 164),
    Text = Color3.fromRGB(241, 245, 255),
    Placeholder = Color3.fromRGB(139, 151, 181),
})
WindUI:SetTheme("Nidal")

local Window = WindUI:CreateWindow({
    Title = "Nidal Hub",
    Author = "NIDAL",
    Folder = "NidalHub_AOTR",
    Size = UDim2.fromOffset(760, 560),
    MinSize = Vector2.new(620, 460),
    MaxSize = Vector2.new(1100, 820),
    SideBarWidth = 184,
    Radius = 22,
    Theme = "Nidal",
    Font = "BuilderSans",
    HideSearchBar = false,
    ShowTabTitle = true,
    Resizable = true,
    Transparent = true,
    Topbar = { ButtonsType = "Mac" },
    Icon = "shield",
    IconThemed = true,
    OpenButton = { Enabled = false },
    ToggleKey = Enum.KeyCode.G,
})
WindUI:SetTransparency(0.76)

-- -----------------------------------------------------------------------------
-- Settings and local persistence
-- -----------------------------------------------------------------------------

local ACCOUNT_TAG = tostring(LocalPlayer.UserId)
local CONFIG_FOLDER = "NidalHub_AOTR"
local PROFILE_FOLDER = CONFIG_FOLDER .. "/profiles_" .. ACCOUNT_TAG
local CONFIG_FILE = CONFIG_FOLDER .. "/config_" .. ACCOUNT_TAG .. ".json"
local PROFILE_INDEX_FILE = PROFILE_FOLDER .. "/profiles_index.json"
local PROFILE_PREFERENCES_FILE = CONFIG_FOLDER .. "/profiles_autoload_" .. ACCOUNT_TAG .. ".json"

local Settings = {
    AutoSaveConfig = true,
    AutoLoadConfig = true,
    MainMenuTheme = "Nidal",
    GlassTransparency = 76,
    MiniDashboardTheme = "Match Main Theme",
    MiniDashboardTransparency = 48,
    AutoLoadNamedProfile = false,
    LastNamedProfile = "",

    -- These are saved UI preferences only in this first build.
    AutoStartMission = false,
    AutoRetryMission = false,
    AutoSkipCutscene = false,
    AutoFreeChest = false,
    AutoPremiumChest = false,
    MissionName = "",
    MissionStartDelay = 4,
    MissionDifficulty = "Highest Cleared",

    AutoFarm = false,
    SafeFarm = true,
    MultiHit = false,
    MultiHitCount = 1,
    HitDelay = 0.70,
    PauseBetweenKills = 0.25,
    PrioritizeBosses = true,
    AutoReload = true,
    AutoGrabEscape = true,
    FarmHoverHeight = 140,
    FarmStrikeSpeed = 400,
    FarmHitInterval = 0.70,
    FarmRestHealth = 30,
    FarmBladeHold = 0.12,
    FarmStartGap = 55,
    FarmKeepSegments = 1,
    MissionMap = "Shiganshina",

    AutoBladesRefill = true,
    AutoSpearsRefill = false,
    AutoSpearFire = false,
    KillFromAbove = false,
    NapeExtend = false,
    TitanRipper = false,
    SpearSpeed = 1,

    TitanESP = false,
    NapeESP = false,
    ESPShowName = true,
    ESPShowDistance = true,
    ESPShowHealth = true,
    ESPShowLayers = true,
    ESPColor = "Purple",

    MovementMode = "Default",
    MovementSpeed = 1,
    MovementHeight = 1,

    AutoRaid = false,
    AutoRetryRaid = false,
    RaidStartDelay = 3,

    AntiAFK = false,
    AutoHideUI = false,
    RemoveDamageText = false,

    ShowSessionRuntime = true,
    ShowPlayerInfo = true,
    ShowPlaceInfo = true,
}

local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, nested in pairs(value) do
        copy[key] = DeepCopy(nested)
    end
    return copy
end

local function EnsureFolder(path)
    if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
        return false
    end
    local ok, exists = pcall(isfolder, path)
    if ok and exists then
        return true
    end
    local made = pcall(makefolder, path)
    if not made then
        local checkOk, nowExists = pcall(isfolder, path)
        return checkOk and nowExists == true
    end
    return true
end

local function EnsureStorage()
    EnsureFolder(CONFIG_FOLDER)
    EnsureFolder(PROFILE_FOLDER)
end

local function SaveConfig(force)
    if type(writefile) ~= "function" then
        return false
    end
    if not force and not Settings.AutoSaveConfig then
        return false
    end
    EnsureStorage()
    local ok, encoded = pcall(function()
        local snapshot = DeepCopy(Settings)
        snapshot.AutoLoadNamedProfile = nil
        snapshot.LastNamedProfile = nil
        return HttpService:JSONEncode(snapshot)
    end)
    if not ok then
        warn("[Nidal Hub AOTR] Could not encode config: " .. tostring(encoded))
        return false
    end
    local writeOk, writeErr = pcall(writefile, CONFIG_FILE, encoded)
    if not writeOk then
        warn("[Nidal Hub AOTR] Could not save config: " .. tostring(writeErr))
        return false
    end
    return true
end

local function LoadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return false
    end
    local checkOk, exists = pcall(isfile, CONFIG_FILE)
    if not checkOk or not exists then
        return false
    end
    local readOk, raw = pcall(readfile, CONFIG_FILE)
    if not readOk or type(raw) ~= "string" or raw == "" then
        return false
    end
    local decodeOk, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not decodeOk or type(decoded) ~= "table" then
        warn("[Nidal Hub AOTR] Saved config is not valid JSON.")
        return false
    end
    for key, value in pairs(decoded) do
        if Settings[key] ~= nil and type(value) == type(Settings[key]) then
            Settings[key] = value
        end
    end
    return true
end

local function SaveProfilePreferences()
    if type(writefile) ~= "function" then
        return false
    end
    EnsureStorage()
    local payload = {
        AutoLoadNamedProfile = Settings.AutoLoadNamedProfile == true,
        LastNamedProfile = tostring(Settings.LastNamedProfile or ""),
    }
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(payload)
    end)
    if not ok then
        return false
    end
    return pcall(writefile, PROFILE_PREFERENCES_FILE, encoded)
end

local function LoadProfilePreferences()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return false
    end
    local checkOk, exists = pcall(isfile, PROFILE_PREFERENCES_FILE)
    if not checkOk or not exists then
        return false
    end
    local readOk, raw = pcall(readfile, PROFILE_PREFERENCES_FILE)
    if not readOk or type(raw) ~= "string" then
        return false
    end
    local decodeOk, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not decodeOk or type(decoded) ~= "table" then
        return false
    end
    if type(decoded.AutoLoadNamedProfile) == "boolean" then
        Settings.AutoLoadNamedProfile = decoded.AutoLoadNamedProfile
    end
    if type(decoded.LastNamedProfile) == "string" then
        Settings.LastNamedProfile = decoded.LastNamedProfile
    end
    return true
end

if Settings.AutoLoadConfig then
    LoadConfig()
end
LoadProfilePreferences()

-- Apply preferences loaded from disk before creating the external toggle and tabs.
if type(Settings.MainMenuTheme) == "string" and WindUI.Themes and WindUI.Themes[Settings.MainMenuTheme] then
    WindUI:SetTheme(Settings.MainMenuTheme)
end
WindUI:SetTransparency(math.clamp((tonumber(Settings.GlassTransparency) or 76) / 100, 0.45, 0.90))

-- -----------------------------------------------------------------------------
-- Persistent top-center menu toggle
-- -----------------------------------------------------------------------------

do
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local oldGui = playerGui:FindFirstChild("NidalHubAOTRPersistentToggle")
    if oldGui then
        oldGui:Destroy()
    end

    local toggleGui = Instance.new("ScreenGui")
    toggleGui.Name = "NidalHubAOTRPersistentToggle"
    toggleGui.ResetOnSpawn = false
    toggleGui.IgnoreGuiInset = true
    toggleGui.DisplayOrder = 10006
    toggleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    toggleGui.Parent = playerGui

    local toggleButton = Instance.new("TextButton")
    toggleButton.Name = "NidalHubAOTRToggleButton"
    toggleButton.AnchorPoint = Vector2.new(0.5, 0)
    toggleButton.Position = UDim2.new(0.5, 0, 0, 9)
    toggleButton.Size = UDim2.fromOffset(154, 40)
    toggleButton.BackgroundColor3 = WindUI.Theme.Glass
    toggleButton.BackgroundTransparency = 0.22
    toggleButton.BorderSizePixel = 0
    toggleButton.AutoButtonColor = false
    toggleButton.Text = "☆  Nidal Hub"
    toggleButton.TextColor3 = WindUI.Theme.Text
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.TextSize = 14
    toggleButton.ZIndex = 20
    toggleButton.Parent = toggleGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 13)
    corner.Parent = toggleButton

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.8
    stroke.Transparency = 0.08
    stroke.Color = WindUI.Theme.Accent
    stroke.Parent = toggleButton

    local strokeGradient = Instance.new("UIGradient")
    strokeGradient.Color = ColorSequence.new(WindUI.Theme.Accent, WindUI.Theme.Accent2)
    strokeGradient.Parent = stroke

    local backgroundGradient = Instance.new("UIGradient")
    backgroundGradient.Color = ColorSequence.new(
        WindUI.Theme.Glass:Lerp(WindUI.Theme.Accent, 0.26),
        WindUI.Theme.Glass:Lerp(WindUI.Theme.Accent2, 0.22)
    )
    backgroundGradient.Parent = toggleButton

    local buttonScale = Instance.new("UIScale")
    buttonScale.Scale = 1
    buttonScale.Parent = toggleButton

    local function ApplyToggleTheme()
        local theme = WindUI.Theme
        if not theme then
            return
        end
        local glass = theme.Glass or Color3.fromRGB(10, 13, 28)
        local accent = theme.Accent or Color3.fromRGB(151, 105, 255)
        local accent2 = theme.Accent2 or accent
        toggleButton.BackgroundColor3 = glass
        toggleButton.TextColor3 = theme.Text or Color3.fromRGB(241, 245, 255)
        stroke.Color = accent
        strokeGradient.Color = ColorSequence.new(accent, accent2)
        backgroundGradient.Color = ColorSequence.new(
            glass:Lerp(accent, 0.26),
            glass:Lerp(accent2, 0.22)
        )
    end

    local function AnimateScale(scale)
        TweenService:Create(
            buttonScale,
            TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Scale = scale }
        ):Play()
    end

    toggleButton.MouseEnter:Connect(function()
        AnimateScale(1.045)
        TweenService:Create(stroke, TweenInfo.new(0.16), { Transparency = 0 }):Play()
        TweenService:Create(toggleButton, TweenInfo.new(0.16), { BackgroundTransparency = 0.14 }):Play()
    end)
    toggleButton.MouseLeave:Connect(function()
        AnimateScale(1)
        TweenService:Create(stroke, TweenInfo.new(0.16), { Transparency = 0.08 }):Play()
        TweenService:Create(toggleButton, TweenInfo.new(0.16), { BackgroundTransparency = 0.22 }):Play()
    end)
    toggleButton.Activated:Connect(function()
        AnimateScale(0.96)
        task.delay(0.08, function()
            if buttonScale.Parent then
                AnimateScale(1)
            end
        end)
        Window:Toggle()
    end)

    WindUI:OnThemeChange(ApplyToggleTheme)
    ApplyToggleTheme()
    Window:OnDestroy(function()
        if toggleGui and toggleGui.Parent then
            toggleGui:Destroy()
        end
    end)
end

-- -----------------------------------------------------------------------------
-- Tabs and controls (some game-specific options remain previews)
-- -----------------------------------------------------------------------------

local Tabs = {
    Home = Window:Tab({ Title = "Home", Icon = "home" }),
    Missions = Window:Tab({ Title = "Missions", Icon = "map" }),
    Combat = Window:Tab({ Title = "Combat", Icon = "swords" }),
    Visuals = Window:Tab({ Title = "Visuals", Icon = "eye" }),
    Movement = Window:Tab({ Title = "Movement", Icon = "move" }),
    Raids = Window:Tab({ Title = "Raids", Icon = "shield" }),
    Loadout = Window:Tab({ Title = "Loadout", Icon = "layers" }),
    Guides = Window:Tab({ Title = "Build Guide", Icon = "book-open" }),
    Stats = Window:Tab({ Title = "Stats", Icon = "chart-no-axes-combined" }),
    Misc = Window:Tab({ Title = "Misc", Icon = "wrench" }),
    Settings = Window:Tab({ Title = "Settings", Icon = "settings" }),
}

local UI = {}
local ConfigLoading = false
local SelectedProfileName = nil
local ProfileDropdown
local ProfileNameInput

local function Notify(title, content, kind)
    WindUI:Notify({
        Title = title or "Nidal Hub",
        Content = content or "",
        Type = kind or "Info",
        Duration = 3,
    })
end

local function SaveAfterChange()
    if not ConfigLoading and Settings.AutoSaveConfig then
        SaveConfig(true)
    end
end

-- -----------------------------------------------------------------------------
-- AOTR Auto Hover Farm
-- Uses the AOTR client's own blade input path; no direct damage remote is sent.
-- It approaches the nape from an elevated angle and retreats high after each cut.
-- -----------------------------------------------------------------------------

local FarmController = (function()
    local Farm = {
        Active = false, Generation = 0, Status = "OFF", HitCount = 0,
        Grabbed = false, GrabStartedAt = 0, GrabLastSent = 0,
        LastSwingAt = -math.huge, LastRetryAt = -math.huge, LastMissionStartAt = -math.huge,
        AgentSequence = 0, AgentToken = nil, AgentMailbox = nil, AgentActor = nil, AgentCharacter = nil,
        RemoteEvent = nil, RemoteConnection = nil, CollisionOriginal = {},
        Cooldowns = setmetatable({}, { __mode = "k" }),
        ApproachTries = setmetatable({}, { __mode = "k" }),
    }

    local UNIVERSE_ID = 4658598196
    local APPROACH_SIDES = {
        function(back, right) return (back * 0.82 + Vector3.new(0, 0.57, 0)).Unit end,
        function(back, right) return (back * 0.30 + Vector3.new(0, 0.95, 0)).Unit end,
        function(back, right) return (back * 0.70 + right * 0.60 + Vector3.new(0, 0.40, 0)).Unit end,
        function(back, right) return (back * 0.70 - right * 0.60 + Vector3.new(0, 0.40, 0)).Unit end,
    }

    local AGENT_TEMPLATE = [==[
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local mailbox = player and player:FindFirstChildOfClass("PlayerScripts")
if not mailbox then return end

local environment = (type(getgenv) == "function" and getgenv()) or _G
local oldAgent = environment.__NIDAL_AOTR_AGENT
if oldAgent and type(oldAgent.Disconnect) == "function" then
    pcall(function() oldAgent:Disconnect() end)
end

local token = "__TOKEN__"
local holdTime = __HOLD__
local commandConnection
local stopConnection
local busy = false
local cachedHost

local function findHost()
    if cachedHost and type(rawget(cachedHost, "Modules")) == "table"
        and type(rawget(cachedHost, "Cache")) == "table"
        and cachedHost.Cache.Character == player.Character then
        return cachedHost
    end

    cachedHost = nil
    if type(getgc) ~= "function" then return nil end
    local ok, objects = pcall(getgc, true)
    if not ok or type(objects) ~= "table" then return nil end

    for _, candidate in ipairs(objects) do
        if type(candidate) == "table" then
            local modules = rawget(candidate, "Modules")
            local cache = rawget(candidate, "Cache")
            local loadout = rawget(candidate, "Loadout")
            if type(modules) == "table" and type(cache) == "table"
                and type(loadout) == "table" and cache.Character == player.Character then
                cachedHost = candidate
                return candidate
            end
        end
    end
    return nil
end

local function cleanup()
    if commandConnection then pcall(function() commandConnection:Disconnect() end) end
    if stopConnection then pcall(function() stopConnection:Disconnect() end) end
    commandConnection, stopConnection = nil, nil
    environment.__NIDAL_AOTR_AGENT = nil
end

commandConnection = mailbox:GetAttributeChangedSignal("NIDAL_AOTR_CMD"):Connect(function()
    local command = mailbox:GetAttribute("NIDAL_AOTR_CMD")
    if type(command) ~= "number" or busy then return end
    busy = true

    local function reply(state)
        pcall(function()
            mailbox:SetAttribute("NIDAL_AOTR_STATE", tostring(command) .. ":" .. tostring(state))
        end)
    end

    local ok, reason = pcall(function()
        local host = findHost()
        if not host then reply("nohost"); return end

        local modules = host.Modules
        local variables = host.Cache and host.Cache.Variables
        local character = host.Cache and host.Cache.Character
        local root = character and (character.PrimaryPart or character:FindFirstChild("HumanoidRootPart"))
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local slash = variables and variables.Slash

        if not (root and humanoid and slash and modules.ODMG
            and type(modules.ODMG.M1) == "function"
            and modules.Input and type(modules.Input.Slash) == "function") then
            reply("unsupported")
            return
        end

        if slash.Slashing == true and slash.Released == true then
            slash.Slashing, slash.Holding, slash.Released = false, false, false
            if modules.Effects and type(modules.Effects.Slash) == "function" then
                pcall(modules.Effects.Slash, host, false, true)
            end
        end

        local started = os.clock()
        while (slash.Slashing or slash.Cooldown or host.Invoked
            or variables.Reload or variables.Full_Reload) and os.clock() - started < 1.5 do
            task.wait()
        end

        slash.Combo = 0
        modules.ODMG.M1(host, false)
        if slash.Slashing ~= true then
            reply("busy")
            return
        end

        task.wait(holdTime)
        modules.Input.Slash(host, root, humanoid)
        reply("released")
    end)

    if not ok then reply("error:" .. tostring(reason)) end
    busy = false
end)

stopConnection = mailbox:GetAttributeChangedSignal("NIDAL_AOTR_STOP"):Connect(function()
    if mailbox:GetAttribute("NIDAL_AOTR_STOP") == token then cleanup() end
end)

local host = findHost()
mailbox:SetAttribute("NIDAL_AOTR_AGENT", host and token or "nohost")
environment.__NIDAL_AOTR_AGENT = { Disconnect = cleanup }
]==]

    local function setStatus(message)
        Farm.Status = tostring(message or "")
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local screen = playerGui and playerGui:FindFirstChild("NidalHubAOTRDashboard")
        local panel = screen and screen:FindFirstChild("Dashboard")
        local status = panel and panel:FindFirstChild("Status")
        if status then status.Text = "AUTO HOVER FARM: " .. string.upper(Farm.Status) end
    end

    local function getRemotes()
        local assets = ReplicatedStorage:FindFirstChild("Assets")
        local folder = assets and assets:FindFirstChild("Remotes")
        if not folder then return nil, nil end
        return folder:FindFirstChild("POST"), folder:FindFirstChild("GET")
    end

    local function invokeGet(moduleName, functionName, ...)
        local _, getRemote = getRemotes()
        if not getRemote or not getRemote:IsA("RemoteFunction") then
            return false, "AOTR GET remote not found"
        end
        local args = table.pack(...)
        local packed = table.pack(pcall(function()
            return getRemote:InvokeServer(moduleName, functionName, table.unpack(args, 1, args.n))
        end))
        if not packed[1] then return false, tostring(packed[2]) end
        return true, packed[2]
    end

    local function firePost(moduleName, functionName, ...)
        local postRemote = getRemotes()
        if not postRemote or not postRemote:IsA("RemoteEvent") then return false end
        local args = table.pack(...)
        return pcall(function()
            postRemote:FireServer(moduleName, functionName, table.unpack(args, 1, args.n))
        end)
    end

    local function ensureRemoteListener()
        local postRemote = getRemotes()
        if not postRemote or Farm.RemoteEvent == postRemote then return end
        if Farm.RemoteConnection then
            pcall(function() Farm.RemoteConnection:Disconnect() end)
            Farm.RemoteConnection = nil
        end
        Farm.RemoteEvent = postRemote
        Farm.RemoteConnection = postRemote.OnClientEvent:Connect(function(moduleName, functionName, what)
            if moduleName == "Titans" and functionName == "Grab_Event" then
                if what == "Start" then
                    Farm.Grabbed = true
                    Farm.GrabStartedAt = os.clock()
                    Farm.GrabLastSent = 0
                elseif what == nil then
                    Farm.Grabbed = false
                end
            elseif moduleName == "ODMG" and (functionName == "Escaping" or functionName == "Fling") then
                Farm.Grabbed = false
            elseif moduleName == "Zones" and functionName == "Damage_Check" and type(what) == "number" and what > 0 then
                Farm.HitCount += 1
            end
        end)
    end

    local function getCharacter()
        local character = LocalPlayer.Character
        if not character then return nil, nil, nil end
        local root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        return character, humanoid, root
    end

    local function getNape(titan)
        local hitboxes = titan and titan:FindFirstChild("Hitboxes")
        local hit = hitboxes and hitboxes:FindFirstChild("Hit")
        local nape = hit and hit:FindFirstChild("Nape")
        if nape and nape:IsA("BasePart") then return nape end
        return nil
    end

    local function isDead(titan)
        if not titan or not titan.Parent or titan:GetAttribute("Dead") == true then return true end
        local humanoid = titan:FindFirstChildOfClass("Humanoid")
        return humanoid ~= nil and humanoid.Health <= 0
    end

    local function getTitans()
        local folder = Workspace:FindFirstChild("Titans")
        local list = {}
        if not folder then return list end
        for _, titan in ipairs(folder:GetChildren()) do
            if not isDead(titan) and titan:FindFirstChild("HumanoidRootPart") and getNape(titan) then
                table.insert(list, titan)
            end
        end
        return list
    end

    local function pickTitan(origin)
        local best, bestDistance = nil, math.huge
        local now = os.clock()
        for titan, untilWhen in pairs(Farm.Cooldowns) do
            if untilWhen <= now or not titan.Parent then Farm.Cooldowns[titan] = nil end
        end
        for _, titan in ipairs(getTitans()) do
            if not Farm.Cooldowns[titan] then
                local root = titan:FindFirstChild("HumanoidRootPart")
                local distance = root and (root.Position - origin).Magnitude or math.huge
                if distance < bestDistance then best, bestDistance = titan, distance end
            end
        end
        if not best then
            for _, titan in ipairs(getTitans()) do
                local root = titan:FindFirstChild("HumanoidRootPart")
                local distance = root and (root.Position - origin).Magnitude or math.huge
                if distance < bestDistance then best, bestDistance = titan, distance end
            end
        end
        return best
    end

    local function setCharacterCollision(enabled)
        local character = LocalPlayer.Character
        if enabled then
            for part, original in pairs(Farm.CollisionOriginal) do
                if part and part.Parent then part.CanCollide = original end
            end
            table.clear(Farm.CollisionOriginal)
            return
        end
        if not Settings.SafeFarm then return end
        if not character then return end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide and Farm.CollisionOriginal[part] == nil then
                Farm.CollisionOriginal[part] = part.CanCollide
                part.CanCollide = false
            end
        end
    end

    local function placeCharacter(root, cframe, velocity)
        if not (root and root.Parent) then return end
        root.CFrame = cframe
        root.AssemblyLinearVelocity = velocity or Vector3.zero
    end

    local function perchPosition()
        local points = Workspace:FindFirstChild("Points")
        local main = points and points:FindFirstChild("Main")
        local _, _, root = getCharacter()
        local base = main and main:IsA("BasePart") and main.Position or (root and root.Position) or Vector3.zero
        return CFrame.new(base + Vector3.new(0, math.max(120, tonumber(Settings.FarmHoverHeight) or 140), 0))
    end

    local function holdAt(root, position, duration)
        local untilWhen = os.clock() + duration
        while Farm.Active and os.clock() < untilWhen do
            placeCharacter(root, position)
            RunService.Heartbeat:Wait()
            local _, _, currentRoot = getCharacter()
            if currentRoot then root = currentRoot end
        end
    end

    local function ensureActorAgent()
        local character = LocalPlayer.Character
        local mailbox = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
        if not (character and mailbox) then return false, "Character or PlayerScripts missing" end
        if type(getactors) ~= "function" or type(run_on_actor) ~= "function" then
            return false, "Executor needs getactors() and run_on_actor() for AOTR blade input"
        end
        if Farm.AgentCharacter == character and Farm.AgentMailbox == mailbox
            and mailbox:GetAttribute("NIDAL_AOTR_AGENT") == Farm.AgentToken then
            return true
        end

        -- A no-response retry or respawn must not leave an old Actor listener
        -- reading the same PlayerScripts command attribute.
        if Farm.AgentMailbox and Farm.AgentToken then
            pcall(function()
                Farm.AgentMailbox:SetAttribute("NIDAL_AOTR_STOP", Farm.AgentToken)
            end)
        end
        Farm.AgentToken, Farm.AgentMailbox, Farm.AgentActor, Farm.AgentCharacter = nil, nil, nil, nil

        local actorsOk, actors = pcall(getactors)
        if not actorsOk or type(actors) ~= "table" then return false, "Could not enumerate the character Actor" end
        local actor
        for _, candidate in ipairs(actors) do
            if typeof(candidate) == "Instance" and candidate:IsDescendantOf(character) then
                actor = candidate
                break
            end
        end
        if not actor then return false, "AOTR character Actor not found; wait until the mission loads" end

        Farm.AgentSequence += 1
        local token = "nidal-aotr-" .. tostring(LocalPlayer.UserId) .. "-" .. tostring(Farm.AgentSequence)
        Farm.AgentToken, Farm.AgentCharacter, Farm.AgentMailbox, Farm.AgentActor = token, character, mailbox, actor
        pcall(function()
            mailbox:SetAttribute("NIDAL_AOTR_AGENT", nil)
            mailbox:SetAttribute("NIDAL_AOTR_STOP", "")
        end)

        local code = AGENT_TEMPLATE:gsub("__TOKEN__", token)
            :gsub("__HOLD__", tostring(math.clamp(tonumber(Settings.FarmBladeHold) or 0.12, 0.05, 0.30)))
        local runOk, runError = pcall(run_on_actor, actor, code)
        if not runOk then
            Farm.AgentCharacter, Farm.AgentMailbox, Farm.AgentActor = nil, nil, nil
            return false, "run_on_actor failed: " .. tostring(runError)
        end

        local started = os.clock()
        while Farm.Active and os.clock() - started < 4 do
            local state = mailbox:GetAttribute("NIDAL_AOTR_AGENT")
            if state == token then return true end
            if state == "nohost" then return false, "AOTR client modules are not ready" end
            task.wait(0.05)
        end
        return false, "No response from the AOTR client Actor"
    end

    local function requestBladeSwing()
        local ready, reason = ensureActorAgent()
        if not ready then return false, reason end
        local mailbox = Farm.AgentMailbox
        Farm.AgentSequence += 1
        local sequence = Farm.AgentSequence
        mailbox:SetAttribute("NIDAL_AOTR_STATE", "")
        mailbox:SetAttribute("NIDAL_AOTR_CMD", sequence)

        local started = os.clock()
        while Farm.Active and os.clock() - started < 3 do
            local state = mailbox:GetAttribute("NIDAL_AOTR_STATE")
            if type(state) == "string" then
                local id, result = string.match(state, "^(%d+):(.+)$")
                if tonumber(id) == sequence then
                    if result == "released" then return true end
                    return false, result
                end
            end
            task.wait(0.03)
        end
        return false, "AOTR blade input timed out"
    end

    local function bladeInventory()
        local character = LocalPlayer.Character
        local rig = character and character:FindFirstChild("Rig_" .. character.Name)
        local hand = rig and rig:FindFirstChild("LeftHand")
        if not hand then return nil, nil end
        local segments, spareSets = 0, 0
        for index = 1, 7 do
            local blade = hand:FindFirstChild("Blade_" .. index)
            if blade and blade:GetAttribute("Broken") == nil then segments += 1 end
        end
        for index = 1, 3 do
            local spare = rig:FindFirstChild("Left_" .. index, true)
            if spare and spare:GetAttribute("Used") == nil then spareSets += 1 end
        end
        return segments, spareSets
    end

    local function reloadBlades()
        local segments = bladeInventory()
        if segments == nil then return false, "Blade rig not available" end
        if segments > 0 then invokeGet("Blades", "Drop") end
        local ok, response = invokeGet("Blades", "Reload")
        task.wait(0.45)
        local current = bladeInventory()
        if (current and current >= 6) or (ok and response == true) then
            setStatus("Reloaded blades")
            return true
        end
        return false, "Blade reload was not confirmed"
    end

    local function refillAtNearestTank()
        local _, _, root = getCharacter()
        if not root then return false, "Character root missing" end
        local nearestSafe, safeDistance
        local safest, safestClearance = nil, -math.huge
        local titans = getTitans()

        for _, item in ipairs(Workspace:GetDescendants()) do
            if item.Name == "Refill" and item:IsA("BasePart") then
                local distance = (item.Position - root.Position).Magnitude
                local titanClearance = math.huge
                for _, titan in ipairs(titans) do
                    local titanRoot = titan:FindFirstChild("HumanoidRootPart")
                    if titanRoot then
                        titanClearance = math.min(titanClearance, (titanRoot.Position - item.Position).Magnitude)
                    end
                end

                if titanClearance > safestClearance then
                    safest, safestClearance = item, titanClearance
                end
                if titanClearance >= 150 and (not safeDistance or distance < safeDistance) then
                    nearestSafe, safeDistance = item, distance
                end
            end
        end

        -- Prefer a station at least 150 studs from every living titan; if none exists,
        -- use the station with the greatest titan clearance rather than the nearest one.
        local nearest = nearestSafe or safest
        if not nearest then return false, "No refill station found" end

        local refillPosition = CFrame.new(nearest.Position + Vector3.new(0, 3, 0))
        holdAt(root, refillPosition, 0.35)
        firePost("Attacks", "Reload", nearest)
        setStatus("Refilling at station")
        local started = os.clock()
        while Farm.Active and os.clock() - started < 7 do
            if Farm.Grabbed then return false, "Grabbed during refill" end
            holdAt(root, refillPosition, 0.2)
            local segments, sets = bladeInventory()
            if segments and segments >= 6 and sets and sets >= 2 then return true end
        end
        return false, "Refill did not complete"
    end

    local function escapeGrab()
        if not Farm.Grabbed or not Settings.AutoGrabEscape then return false end
        local now = os.clock()
        if now - Farm.GrabStartedAt < 0.30 or now - Farm.GrabLastSent < 0.50 then return false end
        if now - Farm.GrabStartedAt > 8 then
            Farm.Grabbed = false
            return false
        end
        Farm.GrabLastSent = now
        firePost("Attacks", "Slash_Escape")
        setStatus("Escaping titan grab")
        return true
    end

    local function missionIsOver()
        if Workspace:GetAttribute("Rewarded") == true then return true end
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local interface = playerGui and playerGui:FindFirstChild("Interface")
        local rewards = interface and interface:FindFirstChild("Rewards")
        return rewards ~= nil and rewards.Visible == true
    end

    local function createMission()
        if os.clock() - Farm.LastMissionStartAt < 8 then return false end
        Farm.LastMissionStartAt = os.clock()
        local mapName = Settings.MissionMap == "Shiganshina" and "Shiganshina" or "Shiganshina"
        local difficultyList = { "Freedom", "Aberrant", "Severe", "Hard", "Normal", "Easy" }
        if Settings.MissionDifficulty ~= "Highest Cleared" then
            difficultyList = { tostring(Settings.MissionDifficulty) }
        end

        setStatus("Creating " .. mapName .. " Skirmish")
        local created = false
        for _, difficulty in ipairs(difficultyList) do
            if not Farm.Active then return false end
            local ok, result = invokeGet("S_Missions", "Create", {
                Name = mapName,
                Type = "Missions",
                Difficulty = difficulty,
                Objective = "Skirmish",
            })
            if ok and result ~= nil then
                created = true
                break
            end
            task.wait(0.25)
        end

        if not created then
            setStatus("Mission creation refused; start a Skirmish manually")
            return false
        end

        task.wait(math.clamp(tonumber(Settings.MissionStartDelay) or 4, 1, 15))
        local startedOk, result = invokeGet("S_Missions", "Start")
        if startedOk and result ~= nil then
            setStatus("Mission start requested")
            return true
        end
        setStatus("Mission created; press Start in lobby")
        return false
    end

    local function retryMission()
        if not Settings.AutoRetryMission or os.clock() - Farm.LastRetryAt < 12 then return false end
        Farm.LastRetryAt = os.clock()
        setStatus("Requesting mission retry")
        local ok, result = invokeGet("Functions", "Retry", "Add")
        if ok and result ~= nil then return true end
        setStatus("Retry was not confirmed")
        return false
    end

    local function retreatToSafeHeight(root, seconds)
        setStatus("Hovering above titan reach")
        holdAt(root, perchPosition(), seconds)
    end

    local function strike(titan)
        local _, humanoid, root = getCharacter()
        local nape = getNape(titan)
        local titanRoot = titan and titan:FindFirstChild("HumanoidRootPart")
        if not (root and humanoid and nape and titanRoot) then return false, "target disappeared" end

        local interval = math.clamp(tonumber(Settings.FarmHitInterval) or 0.70, 0.40, 1.50)
        local waitFor = Farm.LastSwingAt + interval - os.clock()
        if waitFor > 0 then
            retreatToSafeHeight(root, math.min(waitFor, 1.2))
            _, humanoid, root = getCharacter()
            if not root then return false, "character root missing" end
        end

        local attempt = Farm.ApproachTries[titan] or 1
        local side = APPROACH_SIDES[((attempt - 1) % #APPROACH_SIDES) + 1]
        local back = -titanRoot.CFrame.LookVector
        local way = side(back, titanRoot.CFrame.RightVector)
        local localWay = nape.CFrame:VectorToObjectSpace(way)
        local reach = math.abs(localWay.X) * nape.Size.X / 2
            + math.abs(localWay.Y) * nape.Size.Y / 2
            + math.abs(localWay.Z) * nape.Size.Z / 2
        local hitbox = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Hitbox")
        local front = 5
        if hitbox and hitbox:IsA("BasePart") then
            local offset = root.CFrame:ToObjectSpace(hitbox.CFrame).Position
            front = math.clamp(-offset.Z + hitbox.Size.Z / 2, 1, 14)
        end

        local gap = math.clamp(tonumber(Settings.FarmStartGap) or 55, 30, 80)
        local approach = CFrame.lookAt(nape.Position + way * (reach + front + gap), nape.Position)
        setCharacterCollision(false)
        placeCharacter(root, approach)

        local swingOk, swingReason = requestBladeSwing()
        if not swingOk then
            local _, _, currentRoot = getCharacter()
            if currentRoot and Farm.Active and not Farm.Grabbed then
                retreatToSafeHeight(currentRoot, 0.25)
            end
            Farm.Cooldowns[titan] = os.clock() + 1
            return false, swingReason
        end
        Farm.LastSwingAt = os.clock()

        local hitBefore = Farm.HitCount
        local speed = math.clamp(tonumber(Settings.FarmStrikeSpeed) or 400, 250, 600)
        local runWindow = math.min(gap / speed + 0.25, 0.55)
        local travelStarted = os.clock()

        while Farm.Active and os.clock() - travelStarted < runWindow do
            _, humanoid, root = getCharacter()
            nape = getNape(titan)
            if not (root and nape and nape.Parent) or Farm.Grabbed or isDead(titan) then break end
            local delta = nape.Position - root.Position
            if delta.Magnitude < 3 then break end
            local direction = delta.Unit
            placeCharacter(root, CFrame.lookAt(root.Position, root.Position + direction), direction * speed)
            RunService.Heartbeat:Wait()
        end

        _, humanoid, root = getCharacter()
        nape = getNape(titan)
        if root and nape and nape.Parent and not Farm.Grabbed then
            local height = math.clamp(tonumber(Settings.FarmHoverHeight) or 140, 80, 240)
            local safeUntil = os.clock() + 0.22
            while Farm.Active and os.clock() < safeUntil and nape.Parent and not Farm.Grabbed do
                placeCharacter(root, CFrame.new(nape.Position + Vector3.new(0, height, 0)))
                RunService.Heartbeat:Wait()
            end
        end

        if isDead(titan) then
            Farm.ApproachTries[titan] = nil
            Farm.Cooldowns[titan] = nil
            return true, "killed"
        end
        if Farm.Grabbed then return false, "grabbed" end
        if Farm.HitCount > hitBefore then
            Farm.ApproachTries[titan] = 1
            Farm.Cooldowns[titan] = nil
            return false, "hit landed; repeating nape"
        end

        Farm.ApproachTries[titan] = attempt + 1
        Farm.Cooldowns[titan] = os.clock() + 0.8
        return false, "missed; changing angle"
    end

    local function farmStep()
        if not Farm.Active then return 0.2 end
        if game.GameId ~= UNIVERSE_ID then
            setStatus("Wrong Roblox experience")
            return 2
        end

        local character, humanoid, root = getCharacter()
        if not (character and humanoid and root) then
            setStatus("Waiting for character")
            return 0.4
        end
        ensureRemoteListener()

        if missionIsOver() then
            setCharacterCollision(true)
            if Settings.AutoRetryMission then
                retryMission()
            else
                setStatus("Mission complete; enable Auto Retry or stop farm")
            end
            return 1
        end

        local titanFolder = Workspace:FindFirstChild("Titans")
        if not titanFolder then
            setCharacterCollision(true)
            local mapName = Workspace:GetAttribute("Map")
            if mapName == "Trade" then
                setStatus("Leave Trade Hub to start missions")
            elseif mapName ~= "Lobby" then
                setStatus("Waiting for the AOTR lobby")
            elseif Settings.AutoStartMission then
                createMission()
            else
                setStatus("Join a Shiganshina Skirmish or enable Auto Start Mission")
            end
            return 1
        end

        if humanoid.Health <= 0 then
            setStatus("Waiting for respawn")
            return 0.5
        end
        if Farm.Grabbed then
            escapeGrab()
            return 0.12
        end
        if Settings.SafeFarm then setCharacterCollision(false) end

        local restPercent = math.clamp(tonumber(Settings.FarmRestHealth) or 30, 5, 80) / 100
        if humanoid.Health < humanoid.MaxHealth * restPercent then
            retreatToSafeHeight(root, 0.8)
            return 0.15
        end

        local segments, spareSets = bladeInventory()
        if segments ~= nil and segments <= math.clamp(tonumber(Settings.FarmKeepSegments) or 1, 0, 3) then
            if Settings.AutoReload and spareSets and spareSets > 0 then
                setStatus("Reloading blades before the final segment")
                reloadBlades()
                return 0.4
            elseif Settings.AutoBladesRefill then
                refillAtNearestTank()
                return 0.4
            elseif segments <= 0 then
                retreatToSafeHeight(root, 1)
                setStatus("Out of blades; enable Auto Reload")
                return 0.5
            end
        end

        local target = pickTitan(root.Position)
        if not target then
            retreatToSafeHeight(root, 0.25)
            setStatus("No living titans; waiting")
            return 0.2
        end

        setStatus("Hunting nape: " .. tostring(target.Name))
        local killed, result = strike(target)
        if killed then
            setStatus("Titan eliminated; selecting next target")
            return math.max(0.05, tonumber(Settings.PauseBetweenKills) or 0.25)
        elseif result == "missed; changing angle" then
            setStatus("Missed nape; changing approach angle")
            return 0.1
        elseif result == "hit landed; repeating nape" then
            setStatus("Hit confirmed; finishing titan")
            return 0.1
        elseif result == "grabbed" then
            setStatus("Grabbed; attempting escape")
            return 0.1
        end
        setStatus("Retrying target: " .. tostring(result))
        return 0.25
    end

    local function stopAgent()
        if Farm.AgentMailbox and Farm.AgentToken then
            pcall(function()
                Farm.AgentMailbox:SetAttribute("NIDAL_AOTR_STOP", Farm.AgentToken)
            end)
        end
        Farm.AgentToken, Farm.AgentMailbox, Farm.AgentActor, Farm.AgentCharacter = nil, nil, nil, nil
    end

    local function stopInternal(reason)
        Farm.Active = false
        Farm.Generation += 1
        stopAgent()
        setCharacterCollision(true)
        setStatus(reason or "OFF")
    end

    function Farm.SetEnabled(enabled)
        enabled = enabled == true
        Settings.AutoFarm = enabled
        if not enabled then
            stopInternal("OFF")
            SaveAfterChange()
            return true
        end

        if Farm.Active then return true end
        if game.GameId ~= UNIVERSE_ID then
            Settings.AutoFarm = false
            if UI.AutoFarm then pcall(function() UI.AutoFarm:Set(false) end) end
            SaveAfterChange()
            setStatus("Wrong Roblox experience")
            Notify("Auto Hover Farm", "This farm only supports Attack on Titan Revolution.", "Error")
            return false
        end
        if type(getactors) ~= "function" or type(run_on_actor) ~= "function" then
            Settings.AutoFarm = false
            if UI.AutoFarm then pcall(function() UI.AutoFarm:Set(false) end) end
            SaveAfterChange()
            setStatus("Executor missing Actor support")
            Notify("Auto Hover Farm", "Your executor must support getactors() and run_on_actor() to use AOTR's blade input. The farm was not started.", "Error")
            return false
        end

        Farm.Active = true
        Farm.Generation += 1
        local generation = Farm.Generation
        setStatus("STARTING")
        SaveAfterChange()
        task.spawn(function()
            while Farm.Active and Farm.Generation == generation do
                local ok, delay = pcall(farmStep)
                if not ok then
                    setStatus("Paused after error: " .. tostring(delay))
                    delay = 1
                end
                task.wait(math.clamp(tonumber(delay) or 0.25, 0.05, 2))
            end
            if Farm.Generation == generation then stopInternal("OFF") end
        end)
        return true
    end

    function Farm.Stop(reason)
        stopInternal(reason or "OFF")
    end

    return Farm
end)()


local function AddPreviewNotice(tab, title)
    tab:Section({
        Title = title,
        Icon = "info",
    })
    tab:Button({
        Title = "Option Status",
        Desc = "Some controls on this tab are still previews. Connected actions are identified in their descriptions.",
        AutoSave = false,
        Callback = function()
            Notify("Option Status", "The Auto Hover Farm currently targets one titan at a time in Shiganshina Skirmish. Raids, Waves and true multi-hit are not connected.", "Info")
        end,
    })
end

local function AddToggle(tab, key, title, description, onChanged, connected)
    local widget = tab:Toggle({
        Title = title,
        Desc = description .. (connected and "" or " | UI placeholder in this build"),
        Value = Settings[key] == true,
        AutoSave = false,
        Callback = function(value)
            Settings[key] = value == true
            SaveAfterChange()
            if onChanged then
                local ok, err = pcall(onChanged, value == true)
                if not ok then Notify(title, "Option error: " .. tostring(err), "Error") end
            end
        end,
    })
    UI[key] = widget
    return widget
end

local function AddSlider(tab, key, title, description, minimum, maximum, step)
    local widget = tab:Slider({
        Title = title,
        Desc = description .. " | UI placeholder in this build",
        Value = {
            Min = minimum,
            Max = maximum,
            Default = tonumber(Settings[key]) or minimum,
        },
        Step = step or 1,
        AutoSave = false,
        Callback = function(value)
            Settings[key] = tonumber(value) or minimum
            SaveAfterChange()
        end,
    })
    UI[key] = widget
    return widget
end

local function AddDropdown(tab, key, title, description, values)
    local current = Settings[key]
    local found = false
    for _, value in ipairs(values) do
        if value == current then
            found = true
            break
        end
    end
    if not found then
        current = values[1]
        Settings[key] = current
    end

    local widget = tab:Dropdown({
        Title = title,
        Desc = description .. " | UI placeholder in this build",
        Values = values,
        Value = current,
        SearchBarEnabled = #values > 8,
        AutoSave = false,
        Callback = function(value)
            if type(value) == "string" then
                Settings[key] = value
                SaveAfterChange()
            end
        end,
    })
    UI[key] = widget
    return widget
end

local function AddInput(tab, key, title, description, placeholder)
    local widget = tab:Input({
        Title = title,
        Desc = description .. " | UI placeholder in this build",
        Placeholder = placeholder or "",
        Value = tostring(Settings[key] or ""),
        MaxLength = 64,
        AutoSave = false,
        Callback = function(value)
            Settings[key] = tostring(value or "")
            SaveAfterChange()
        end,
    })
    UI[key] = widget
    return widget
end

-- Home
AddPreviewNotice(Tabs.Home, "NIDAL HUB // ATTACK ON TITAN REVOLUTION")
Tabs.Home:Button({
    Title = "Open Settings",
    Desc = "Themes, dashboard, keybind and saved profiles",
    Callback = function()
        Window:SelectTab(Tabs.Settings.Index)
    end,
})
Tabs.Home:Button({
    Title = "Open Missions",
    Desc = "Auto-start, retry and the Shiganshina Auto Hover Farm are available here",
    Callback = function()
        Window:SelectTab(Tabs.Missions.Index)
    end,
})
Tabs.Home:Button({
    Title = "Open Raids",
    Desc = "Raid-related controls planned for the next integration stage",
    Callback = function()
        Window:SelectTab(Tabs.Raids.Index)
    end,
})

-- Missions
Tabs.Missions:Section({ Title = "MISSION AUTOMATION", Icon = "target" })
AddToggle(Tabs.Missions, "AutoStartMission", "Auto Start Shiganshina Skirmish", "Creates and starts a Shiganshina Skirmish when the lobby is detected", nil, true)
AddToggle(Tabs.Missions, "AutoRetryMission", "Auto Retry", "Requests the same mission again after the reward screen appears", nil, true)
AddToggle(Tabs.Missions, "AutoSkipCutscene", "Auto Skip Cutscene", "Skips mission cutscenes where supported")
AddToggle(Tabs.Missions, "AutoFreeChest", "Auto Free Chest", "Collects the free mission chest where available")
AddToggle(Tabs.Missions, "AutoPremiumChest", "Auto Premium Chest", "Claims premium rewards only when eligible")
AddInput(Tabs.Missions, "MissionName", "Mission Name", "Optional mission name filter", "Leave empty for any mission")
AddSlider(Tabs.Missions, "MissionStartDelay", "Start Delay", "Delay before the next Shiganshina Skirmish start request", 0, 15, 1)
AddDropdown(Tabs.Missions, "MissionDifficulty", "Difficulty Target", "Choose the difficulty to request", { "Highest Cleared", "Easy", "Normal", "Hard", "Severe", "Aberrant", "Freedom" })
UI["MissionMap"] = Tabs.Missions:Dropdown({
    Title = "Mission Map",
    Desc = "Shiganshina is the only map enabled in this first farm implementation",
    Values = { "Shiganshina" },
    Value = Settings.MissionMap,
    AutoSave = false,
    Callback = function(value)
        if value == "Shiganshina" then Settings.MissionMap = value; SaveAfterChange() end
    end,
})

Tabs.Missions:Section({ Title = "AUTO HOVER FARM", Icon = "plane" })
AddToggle(Tabs.Missions, "AutoFarm", "Auto Hover Farm", "Targets living titans, cuts the nape, then retreats high above the titan", function(enabled)
    FarmController.SetEnabled(enabled)
end, true)
AddToggle(Tabs.Missions, "SafeFarm", "Safe Farm Mode", "Temporarily disables character collision near walls and restores it when stopped", nil, true)
AddToggle(Tabs.Missions, "PrioritizeBosses", "Prioritize Boss Titans", "Preview only: boss objective prioritization is not connected yet")
Tabs.Missions:Slider({
    Title = "Hover Height",
    Desc = "Height above the nape after each strike",
    Value = { Min = 80, Max = 240, Default = Settings.FarmHoverHeight },
    Step = 5,
    AutoSave = false,
    Callback = function(value)
        Settings.FarmHoverHeight = math.clamp(tonumber(value) or 140, 80, 240)
        SaveAfterChange()
    end,
})
Tabs.Missions:Slider({
    Title = "Rest Below Health",
    Desc = "Retreat to a high safe spot when health falls below this percentage",
    Value = { Min = 5, Max = 80, Default = Settings.FarmRestHealth },
    Step = 5,
    AutoSave = false,
    Callback = function(value)
        Settings.FarmRestHealth = math.clamp(tonumber(value) or 30, 5, 80)
        SaveAfterChange()
    end,
})
Tabs.Missions:Slider({
    Title = "Pause Between Kills",
    Desc = "Pause after a titan is eliminated",
    Value = { Min = 0, Max = 2, Default = Settings.PauseBetweenKills },
    Step = 0.05,
    AutoSave = false,
    Callback = function(value)
        Settings.PauseBetweenKills = math.clamp(tonumber(value) or 0.25, 0, 2)
        SaveAfterChange()
    end,
})

-- Combat / ODM
AddPreviewNotice(Tabs.Combat, "ODM AND TITAN COMBAT")
AddToggle(Tabs.Combat, "KillFromAbove", "Kill From Above", "Combat option inspired by public AOTR hub layouts")
AddToggle(Tabs.Combat, "NapeExtend", "Nape Extend", "Nape interaction option")
AddToggle(Tabs.Combat, "TitanRipper", "Titan Ripper", "Titan combat option")
AddToggle(Tabs.Combat, "AutoSpearFire", "Auto Spear Fire", "Automatically fires equipped spears")
AddToggle(Tabs.Combat, "AutoBladesRefill", "Auto Blades Refill", "Refills at the nearest station when spare blade sets are exhausted", nil, true)
AddToggle(Tabs.Combat, "AutoSpearsRefill", "Auto Spears Refill", "Spear refill is not part of the blade farm route")
AddToggle(Tabs.Combat, "MultiHit", "Multi Hit (Preview)", "Not connected: Auto Hover Farm attacks one titan nape at a time")
AddSlider(Tabs.Combat, "MultiHitCount", "Targets Per Hit (Preview)", "Not connected: the farm currently selects one titan at a time", 1, 10, 1)
AddSlider(Tabs.Combat, "HitDelay", "Hit Delay", "Delay between hit cycles", 0.10, 1.00, 0.05)
AddToggle(Tabs.Combat, "AutoReload", "Auto Reload", "Reloads blades before the final segment is used", nil, true)
AddToggle(Tabs.Combat, "AutoGrabEscape", "Auto Grab Escape", "Attempts the game's grab escape action when a grab is detected", nil, true)
Tabs.Combat:Slider({
    Title = "Nape Strike Speed",
    Desc = "Velocity used for the short nape approach",
    Value = { Min = 250, Max = 600, Default = Settings.FarmStrikeSpeed },
    Step = 10,
    AutoSave = false,
    Callback = function(value)
        Settings.FarmStrikeSpeed = math.clamp(tonumber(value) or 400, 250, 600)
        SaveAfterChange()
    end,
})
Tabs.Combat:Slider({
    Title = "Hit Interval",
    Desc = "Minimum seconds between blade swing requests",
    Value = { Min = 0.40, Max = 1.50, Default = Settings.FarmHitInterval },
    Step = 0.05,
    AutoSave = false,
    Callback = function(value)
        Settings.FarmHitInterval = math.clamp(tonumber(value) or 0.70, 0.40, 1.50)
        SaveAfterChange()
    end,
})
AddSlider(Tabs.Combat, "SpearSpeed", "Spear Speed", "Spear speed setting", 1, 10, 1)

-- Visuals / ESP
AddPreviewNotice(Tabs.Visuals, "TITAN VISUALS")
AddToggle(Tabs.Visuals, "TitanESP", "Titan ESP", "Displays titan markers")
AddToggle(Tabs.Visuals, "NapeESP", "Nape ESP", "Highlights titan nape locations")
AddToggle(Tabs.Visuals, "ESPShowName", "Show Name", "Displays titan names")
AddToggle(Tabs.Visuals, "ESPShowDistance", "Show Distance", "Displays distance to titans")
AddToggle(Tabs.Visuals, "ESPShowHealth", "Show Health", "Displays titan health when available")
AddToggle(Tabs.Visuals, "ESPShowLayers", "Show Layers", "Displays additional ESP layers")
AddDropdown(Tabs.Visuals, "ESPColor", "ESP Color", "Choose a marker color", { "Purple", "Cyan", "Red", "Green", "Yellow", "White" })

-- Movement
AddPreviewNotice(Tabs.Movement, "MOVEMENT OPTIONS")
AddDropdown(Tabs.Movement, "MovementMode", "Move Mode", "Choose the movement preset", { "Default", "Teleport", "Float" })
AddSlider(Tabs.Movement, "MovementSpeed", "Move Speed", "Movement speed preset", 1, 500, 5)
AddSlider(Tabs.Movement, "MovementHeight", "Move Height", "Movement height preset", 1, 500, 5)

-- Raids
AddPreviewNotice(Tabs.Raids, "RAID AUTOMATION")
AddToggle(Tabs.Raids, "AutoRaid", "Auto Raid", "Starts raid runs where available")
AddToggle(Tabs.Raids, "AutoRetryRaid", "Auto Retry Raid", "Retries a raid after completion")
AddSlider(Tabs.Raids, "RaidStartDelay", "Raid Start Delay", "Delay before starting another raid", 0, 20, 1)

-- Loadout and progression: informational only; no game state is modified.
AddPreviewNotice(Tabs.Loadout, "LOADOUT AND PROGRESSION")
Tabs.Loadout:Button({
    Title = "Families / Perks / Artifacts / Memories",
    Desc = "Reference panel only; select and equip these through the game's own menus.",
    AutoSave = false,
    Callback = function()
        Notify("Loadout", "Use the in-game Equipment menu to manage Families, Perks, Artifacts and Memories.", "Info")
    end,
})
Tabs.Loadout:Button({
    Title = "Equipment / Skills / Prestige",
    Desc = "Reference panel only; no progression data is read or changed by this hub.",
    AutoSave = false,
    Callback = function()
        Notify("Progression", "Build advice is in the Build Guide tab. Apply all upgrades through the official game UI.", "Info")
    end,
})

-- Build advice based on publicly documented in-game perks and skill trees.
Tabs.Guides:Section({ Title = "ODM / Multi-Hit Build", Icon = "swords" })
Tabs.Guides:Button({
    Title = "Multi-Hit Perk Priority",
    Desc = "Kengo (Mythic) > Carnifex (Legendary) > Butcher (Epic). In-game perks only; no remote-hit automation.",
    AutoSave = false,
    Callback = function()
        Notify("ODM Multi-Hit", "Kengo: ODM/TS damage and durability plus extra limb hits. Carnifex: strongest dedicated multi-limb option. Butcher: useful earlier alternative.", "Info")
    end,
})
Tabs.Guides:Button({
    Title = "Critical Offense Path",
    Desc = "For consistent nape hits: the Critical route lists +15% Critical Chance and +30% Critical Damage.",
    AutoSave = false,
    Callback = function()
        Notify("Critical Build", "Pair the Critical Offense path with an ODM damage perk. Add Hand Grinder for grab escape and Blade Dance for mobility; choose Torrential Steel for sustained damage.", "Info")
    end,
})
Tabs.Guides:Button({
    Title = "Survival / Safer Runs",
    Desc = "If you die often, prioritize Defense and grab escape before more damage.",
    AutoSave = false,
    Callback = function()
        Notify("Survival Build", "The Endurance route lists +30% Damage Reduction. Hardy Counter helps against grabs; Hand Grinder is an earlier escape option.", "Info")
    end,
})

Tabs.Guides:Section({ Title = "Mission Progression", Icon = "map" })
Tabs.Guides:Button({
    Title = "Mission Map Priority",
    Desc = "Giant Forest is listed as the highest-value Aberrant reward map; Shiganshina is a steadier alternative.",
    AutoSave = false,
    Callback = function()
        Notify("Mission Route", "Choose Giant Forest only if you can reliably protect the objective and finish the difficulty. Use Shiganshina as a progression alternative; prioritize clean clears over a higher tier you often fail.", "Info")
    end,
})
Tabs.Guides:Button({
    Title = "Difficulty Recommendation",
    Desc = "Stay at the highest difficulty you can clear consistently; don't auto-climb after a failed run.",
    AutoSave = false,
    Callback = function()
        Notify("Difficulty", "A reliable clear loop is better than a higher tier with repeated deaths, lost streaks or failed objectives.", "Info")
    end,
})

Tabs.Guides:Section({ Title = "Account Safety", Icon = "shield-check" })
Tabs.Guides:Button({
    Title = "Auto Hover Farm status",
    Desc = "Initial farm support is limited to one titan at a time in Shiganshina Skirmish. Multi-hit, Raids and Waves are not implemented.",
    AutoSave = false,
    Callback = function()
        Notify("Account Safety", "This automation uses a modified client/executor workflow. Roblox warns that exploits and modified software can lead to temporary or permanent account action. No undetected or no-ban guarantee is possible.", "Warning")
    end,
})

-- Stats
AddPreviewNotice(Tabs.Stats, "SESSION DISPLAY")
AddToggle(Tabs.Stats, "ShowSessionRuntime", "Show Session Runtime", "Shows how long the hub has been open")
AddToggle(Tabs.Stats, "ShowPlayerInfo", "Show Player Info", "Shows local player information")
AddToggle(Tabs.Stats, "ShowPlaceInfo", "Show Place Info", "Shows the current Roblox place ID")
Tabs.Stats:Button({
    Title = "Refresh Session Display",
    AutoSave = false,
    Callback = function()
        Notify("Stats", "Session information is refreshed automatically on the mini dashboard.", "Info")
    end,
})

-- Misc
AddPreviewNotice(Tabs.Misc, "MISCELLANEOUS")
AddToggle(Tabs.Misc, "AntiAFK", "Anti AFK", "Anti-idle option")
AddToggle(Tabs.Misc, "AutoHideUI", "Auto Hide UI", "Hide the menu during selected activities")
AddToggle(Tabs.Misc, "RemoveDamageText", "Remove Damage Text", "Visual cleanup option")
Tabs.Misc:Button({
    Title = "Return to Lobby",
    Desc = "Teleport action will only be added after the official lobby flow is checked",
    AutoSave = false,
    Callback = function()
        Notify("Return to Lobby", "This action is not connected in the UI foundation.", "Info")
    end,
})
Tabs.Misc:Button({
    Title = "Check Shadow Ban",
    Desc = "No reliable shadow-ban check is connected in this build",
    AutoSave = false,
    Callback = function()
        Notify("Shadow Ban Check", "The UI does not query any private or server-only game state.", "Info")
    end,
})

-- -----------------------------------------------------------------------------
-- Mini dashboard: same compact Nidal styling, with safe local session details.
-- -----------------------------------------------------------------------------

local SESSION_STARTED_AT = os.clock()
local Dashboard = {}

local function FormatRuntime(seconds)
    seconds = math.max(0, math.floor(seconds))
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60
    return string.format("%02d:%02d:%02d", hours, minutes, secs)
end

local function CreateDashboard()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local oldDashboard = playerGui:FindFirstChild("NidalHubAOTRDashboard")
    if oldDashboard then
        oldDashboard:Destroy()
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NidalHubAOTRDashboard"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 10005
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "Dashboard"
    panel.AnchorPoint = Vector2.new(0, 0)
    panel.Position = UDim2.new(0.21, 0, 0, 114)
    panel.Size = UDim2.fromOffset(570, 326)
    panel.BackgroundColor3 = Color3.fromRGB(10, 13, 28)
    panel.BackgroundTransparency = 0.48
    panel.BorderSizePixel = 0
    panel.Parent = screenGui

    local scale = Instance.new("UIScale")
    scale.Scale = 0.70
    scale.Parent = panel

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.5
    stroke.Transparency = 0.12
    stroke.Color = Color3.fromRGB(151, 105, 255)
    stroke.Parent = panel

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new(
        Color3.fromRGB(17, 22, 45),
        Color3.fromRGB(9, 14, 30)
    )
    gradient.Rotation = 18
    gradient.Parent = panel

    local header = Instance.new("TextLabel")
    header.Name = "Header"
    header.BackgroundTransparency = 1
    header.Position = UDim2.fromOffset(18, 12)
    header.Size = UDim2.new(1, -36, 0, 30)
    header.Font = Enum.Font.GothamBold
    header.Text = "NIDAL HUB  /  ATTACK ON TITAN REVOLUTION"
    header.TextColor3 = Color3.fromRGB(241, 245, 255)
    header.TextSize = 15
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Parent = panel

    local subtitle = Instance.new("TextLabel")
    subtitle.Name = "Subtitle"
    subtitle.BackgroundTransparency = 1
    subtitle.Position = UDim2.fromOffset(18, 43)
    subtitle.Size = UDim2.new(1, -36, 0, 20)
    subtitle.Font = Enum.Font.Gotham
    subtitle.Text = "SESSION OVERVIEW  •  UI FOUNDATION"
    subtitle.TextColor3 = Color3.fromRGB(151, 165, 198)
    subtitle.TextSize = 10
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.Parent = panel

    local function MakeInfoCard(name, title, initialText, position)
        local card = Instance.new("Frame")
        card.Name = name
        card.Position = position
        card.Size = UDim2.fromOffset(258, 76)
        card.BackgroundColor3 = Color3.fromRGB(22, 29, 55)
        card.BackgroundTransparency = 0.18
        card.BorderSizePixel = 0
        card.Parent = panel

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 12)
        cardCorner.Parent = card

        local cardStroke = Instance.new("UIStroke")
        cardStroke.Thickness = 1
        cardStroke.Transparency = 0.65
        cardStroke.Color = Color3.fromRGB(103, 119, 164)
        cardStroke.Parent = card

        local cardTitle = Instance.new("TextLabel")
        cardTitle.BackgroundTransparency = 1
        cardTitle.Position = UDim2.fromOffset(12, 9)
        cardTitle.Size = UDim2.new(1, -24, 0, 17)
        cardTitle.Font = Enum.Font.GothamBold
        cardTitle.Text = title
        cardTitle.TextColor3 = Color3.fromRGB(151, 165, 198)
        cardTitle.TextSize = 10
        cardTitle.TextXAlignment = Enum.TextXAlignment.Left
        cardTitle.Parent = card

        local value = Instance.new("TextLabel")
        value.Name = "Value"
        value.BackgroundTransparency = 1
        value.Position = UDim2.fromOffset(12, 29)
        value.Size = UDim2.new(1, -24, 0, 34)
        value.Font = Enum.Font.GothamSemibold
        value.Text = initialText
        value.TextColor3 = Color3.fromRGB(241, 245, 255)
        value.TextSize = 15
        value.TextXAlignment = Enum.TextXAlignment.Left
        value.TextTruncate = Enum.TextTruncate.AtEnd
        value.Parent = card
        return value, card, cardStroke
    end

    local playerValue, playerCard, playerStroke = MakeInfoCard(
        "PlayerCard", "PLAYER", LocalPlayer.DisplayName .. "  @" .. LocalPlayer.Name,
        UDim2.fromOffset(18, 76)
    )
    local userIdValue, userIdCard, userIdStroke = MakeInfoCard(
        "UserIdCard", "USER ID", tostring(LocalPlayer.UserId),
        UDim2.fromOffset(294, 76)
    )
    local runtimeValue, runtimeCard, runtimeStroke = MakeInfoCard(
        "RuntimeCard", "SESSION RUNTIME", "00:00:00",
        UDim2.fromOffset(18, 164)
    )
    local placeValue, placeCard, placeStroke = MakeInfoCard(
        "PlaceCard", "CURRENT PLACE", tostring(game.PlaceId),
        UDim2.fromOffset(294, 164)
    )

    local status = Instance.new("TextLabel")
    status.Name = "Status"
    status.BackgroundTransparency = 1
    status.Position = UDim2.fromOffset(18, 253)
    status.Size = UDim2.new(1, -36, 0, 20)
    status.Font = Enum.Font.GothamBold
    status.Text = "AUTO HOVER FARM: OFF"
    status.TextColor3 = Color3.fromRGB(245, 190, 110)
    status.TextSize = 10
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = panel

    local function MakeButton(name, text, position, size, callback)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Position = position
        button.Size = size
        button.BackgroundColor3 = Color3.fromRGB(35, 44, 78)
        button.BackgroundTransparency = 0.10
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Font = Enum.Font.GothamBold
        button.Text = text
        button.TextColor3 = Color3.fromRGB(241, 245, 255)
        button.TextSize = 11
        button.Parent = panel

        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 9)
        buttonCorner.Parent = button

        local buttonStroke = Instance.new("UIStroke")
        buttonStroke.Thickness = 1
        buttonStroke.Transparency = 0.5
        buttonStroke.Color = Color3.fromRGB(151, 105, 255)
        buttonStroke.Parent = button

        button.Activated:Connect(callback)
        return button, buttonStroke
    end

    local openButton, openStroke = MakeButton(
        "OpenHub", "OPEN NIDAL HUB", UDim2.new(0, 18, 1, -49), UDim2.fromOffset(170, 34),
        function()
            Window:Toggle()
        end
    )
    local hideButton, hideStroke = MakeButton(
        "HideDashboard", "HIDE DASHBOARD", UDim2.new(1, -188, 1, -49), UDim2.fromOffset(170, 34),
        function()
            panel.Visible = false
        end
    )

    -- Drag the dashboard using its header area.
    local dragging = false
    local dragStart
    local startPosition
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragging and dragStart and startPosition then
                local delta = input.Position - dragStart
                panel.Position = UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )
            end
        end
    end)

    local function ApplyDashboardTheme()
        local theme = WindUI.Theme or {}
        local selectedTheme = Settings.MiniDashboardTheme
        if selectedTheme and selectedTheme ~= "Match Main Theme" and WindUI.Themes and WindUI.Themes[selectedTheme] then
            theme = WindUI.Themes[selectedTheme]
        end
        local glass = theme.Glass or Color3.fromRGB(10, 13, 28)
        local accent = theme.Accent or Color3.fromRGB(151, 105, 255)
        local accent2 = theme.Accent2 or accent
        local textColor = theme.Text or Color3.fromRGB(241, 245, 255)
        local transparency = math.clamp((tonumber(Settings.MiniDashboardTransparency) or 48) / 100, 0.20, 0.80)
        panel.BackgroundColor3 = glass
        panel.BackgroundTransparency = transparency
        stroke.Color = accent
        gradient.Color = ColorSequence.new(glass:Lerp(accent, 0.26), glass:Lerp(accent2, 0.18))
        header.TextColor3 = textColor
        playerValue.TextColor3 = textColor
        userIdValue.TextColor3 = textColor
        runtimeValue.TextColor3 = textColor
        placeValue.TextColor3 = textColor
        for _, cardStroke in ipairs({ playerStroke, userIdStroke, runtimeStroke, placeStroke }) do
            cardStroke.Color = accent
        end
        for _, buttonStroke in ipairs({ openStroke, hideStroke }) do
            buttonStroke.Color = accent
        end
        openButton.BackgroundColor3 = glass:Lerp(accent, 0.32)
        hideButton.BackgroundColor3 = glass:Lerp(accent2, 0.28)
    end

    Dashboard.ApplyTheme = ApplyDashboardTheme
    Dashboard.Panel = panel
    Dashboard.ScreenGui = screenGui
    Dashboard.Status = status

    task.spawn(function()
        while screenGui.Parent do
            if Settings.ShowPlayerInfo then
                playerValue.Text = LocalPlayer.DisplayName .. "  @" .. LocalPlayer.Name
                userIdValue.Text = tostring(LocalPlayer.UserId)
            else
                playerValue.Text = "Hidden"
                userIdValue.Text = "Hidden"
            end
            if Settings.ShowSessionRuntime then
                runtimeValue.Text = FormatRuntime(os.clock() - SESSION_STARTED_AT)
            else
                runtimeValue.Text = "Hidden"
            end
            if Settings.ShowPlaceInfo then
                placeValue.Text = tostring(game.PlaceId)
            else
                placeValue.Text = "Hidden"
            end
            task.wait(1)
        end
    end)

    ApplyDashboardTheme()
    return Dashboard
end

CreateDashboard()

-- -----------------------------------------------------------------------------
-- Named profile manager
-- -----------------------------------------------------------------------------

local function NormalizeProfileName(rawName)
    if type(rawName) ~= "string" then
        return nil
    end
    local name = rawName:gsub("^%s+", ""):gsub("%s+$", "")
    name = name:gsub("[^%w _%-]", "")
    name = name:gsub("%s+", " ")
    name = name:sub(1, 32):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" or string.lower(name) == "profiles_index" then
        return nil
    end
    return name
end

local function ProfilePath(name)
    return PROFILE_FOLDER .. "/" .. name .. ".json"
end

local function SaveProfileIndex(names)
    if type(writefile) ~= "function" then
        return false
    end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(names)
    end)
    if not ok then
        return false
    end
    return pcall(writefile, PROFILE_INDEX_FILE, encoded)
end

local function ListNamedProfiles()
    local names = {}
    local seen = {}
    EnsureStorage()

    local function add(name)
        name = NormalizeProfileName(name)
        if not name or seen[name] then
            return
        end
        local exists = false
        if type(isfile) == "function" then
            local ok, result = pcall(isfile, ProfilePath(name))
            exists = ok and result == true
        end
        if exists then
            seen[name] = true
            table.insert(names, name)
        end
    end

    if type(isfile) == "function" and type(readfile) == "function" then
        local checkOk, exists = pcall(isfile, PROFILE_INDEX_FILE)
        if checkOk and exists then
            local readOk, raw = pcall(readfile, PROFILE_INDEX_FILE)
            if readOk and type(raw) == "string" and raw ~= "" then
                local decodeOk, savedNames = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if decodeOk and type(savedNames) == "table" then
                    for _, name in ipairs(savedNames) do
                        add(name)
                    end
                end
            end
        end
    end

    if type(listfiles) == "function" then
        local listOk, files = pcall(listfiles, PROFILE_FOLDER)
        if listOk and type(files) == "table" then
            for _, path in ipairs(files) do
                local normalized = tostring(path):gsub("\\", "/")
                local name = normalized:match("([^/]+)%.json$")
                if name and string.lower(name) ~= "profiles_index" then
                    add(name)
                end
            end
        end
    end

    table.sort(names, function(a, b)
        return string.lower(a) < string.lower(b)
    end)
    return names
end

local function SyncUIToSettings()
    ConfigLoading = true
    for key, widget in pairs(UI) do
        local value = Settings[key]
        if widget and value ~= nil then
            local methodOrder = (type(value) == "string") and { "Select", "Set" } or { "Set", "Select" }
            for _, methodName in ipairs(methodOrder) do
                local method = widget[methodName]
                if type(method) == "function" then
                    local ok = pcall(method, widget, value)
                    if ok then
                        break
                    end
                end
            end
        end
    end

    if UI.MainMenuTheme then
        WindUI:SetTheme(Settings.MainMenuTheme or "Nidal")
    end
    if UI.GlassTransparency then
        WindUI:SetTransparency((tonumber(Settings.GlassTransparency) or 76) / 100)
    end
    if Dashboard.ApplyTheme then
        Dashboard.ApplyTheme()
    end
    ConfigLoading = false
end

local function ApplyManualSafetyPreset()
    local disableKeys = {
        "AutoFarm", "AutoStartMission", "AutoRetryMission", "AutoSkipCutscene",
        "AutoFreeChest", "AutoPremiumChest", "MultiHit",
        "AutoBladesRefill", "AutoSpearsRefill", "AutoSpearFire",
        "KillFromAbove", "NapeExtend", "TitanRipper",
        "TitanESP", "NapeESP", "AutoRaid", "AutoRetryRaid",
        "AntiAFK", "AutoHideUI", "RemoveDamageText",
    }
    for _, key in ipairs(disableKeys) do
        Settings[key] = false
    end

    Settings.MovementMode = "Default"
    Settings.MovementSpeed = 1
    Settings.MovementHeight = 1
    Settings.ESPShowName = false
    Settings.ESPShowDistance = false
    Settings.ESPShowHealth = false
    Settings.ESPShowLayers = false
    Settings.MultiHitCount = 1

    -- Stop any running farm first, restore the character's original collision,
    -- and then synchronize the visible toggles to the saved manual-play settings.
    FarmController.SetEnabled(false)
    SyncUIToSettings()
    SaveConfig(true)
    Notify("Manual Play Preset", "Auto Hover Farm, mission automation, ESP and movement alterations are now disabled.", "Success")
end

local function SaveNamedProfile(rawName)
    local name = NormalizeProfileName(rawName)
    if not name then
        Notify("Named Profiles", "Enter a valid profile name first.", "Warning")
        return false
    end
    if type(writefile) ~= "function" then
        Notify("Named Profiles", "This executor does not expose writefile.", "Error")
        return false
    end
    EnsureStorage()
    local snapshot = DeepCopy(Settings)
    snapshot.AutoLoadNamedProfile = nil
    snapshot.LastNamedProfile = nil
    local encodeOk, encoded = pcall(function()
        return HttpService:JSONEncode(snapshot)
    end)
    if not encodeOk then
        Notify("Named Profiles", "Could not encode the selected profile.", "Error")
        return false
    end
    local writeOk, writeErr = pcall(writefile, ProfilePath(name), encoded)
    if not writeOk then
        Notify("Named Profiles", "Could not save profile: " .. tostring(writeErr), "Error")
        return false
    end
    local names = ListNamedProfiles()
    local present = false
    for _, existing in ipairs(names) do
        if existing == name then
            present = true
            break
        end
    end
    if not present then
        table.insert(names, name)
        table.sort(names, function(a, b)
            return string.lower(a) < string.lower(b)
        end)
    end
    SaveProfileIndex(names)
    Settings.LastNamedProfile = name
    SelectedProfileName = name
    SaveProfilePreferences()
    SaveConfig(true)
    Notify("Named Profiles", "Profile saved: " .. name, "Success")
    return true, name
end

local function LoadNamedProfile(rawName)
    local name = NormalizeProfileName(rawName)
    if not name then
        Notify("Named Profiles", "Select a saved profile first.", "Warning")
        return false
    end
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        Notify("Named Profiles", "This executor cannot read profile files.", "Error")
        return false
    end
    local checkOk, exists = pcall(isfile, ProfilePath(name))
    if not checkOk or not exists then
        Notify("Named Profiles", "Profile not found: " .. name, "Warning")
        return false
    end
    local readOk, raw = pcall(readfile, ProfilePath(name))
    if not readOk or type(raw) ~= "string" then
        Notify("Named Profiles", "Could not read the selected profile.", "Error")
        return false
    end
    local decodeOk, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not decodeOk or type(decoded) ~= "table" then
        Notify("Named Profiles", "The selected profile is not valid JSON.", "Error")
        return false
    end
    ConfigLoading = true
    for key, value in pairs(decoded) do
        if Settings[key] ~= nil and type(value) == type(Settings[key]) then
            Settings[key] = value
        end
    end
    Settings.LastNamedProfile = name
    SelectedProfileName = name
    SyncUIToSettings()
    SaveProfilePreferences()
    SaveConfig(true)
    if ProfileNameInput then
        ProfileNameInput:Set(name)
    end
    if ProfileDropdown then
        ProfileDropdown:Select(name)
    end
    ConfigLoading = false
    Notify("Named Profiles", "Profile loaded: " .. name, "Success")
    return true
end

-- Recommended mission-farming preset. Connected controls start the initial Auto Hover Farm;
-- remaining mission and visual placeholders are not falsely presented as active.
local function ApplyRecommendedFarmPreset()
    local recommended = {
        -- Mission loop
        AutoStartMission = true,
        AutoRetryMission = true,
        -- These controls are still UI previews; never enable them in a preset.
        AutoSkipCutscene = false,
        AutoFreeChest = false,
        AutoPremiumChest = false,
        MissionStartDelay = 4,
        MissionDifficulty = "Highest Cleared",
        MissionMap = "Shiganshina",

        -- Targeting and combat configuration
        AutoFarm = true,
        SafeFarm = true,
        FarmHoverHeight = 140,
        FarmStrikeSpeed = 400,
        FarmHitInterval = 0.70,
        FarmRestHealth = 30,
        FarmBladeHold = 0.12,
        FarmStartGap = 55,
        FarmKeepSegments = 1,
        -- Boss prioritization and true multi-hit are not connected in this build.
        PrioritizeBosses = false,
        MultiHit = false,
        MultiHitCount = 1,
        HitDelay = 0.70,
        PauseBetweenKills = 0.25,
        AutoReload = true,
        AutoGrabEscape = true,
        AutoBladesRefill = true,
        AutoSpearsRefill = false,
        AutoSpearFire = false,

        -- Useful visual assistance
        -- ESP controls are previews only; keep them off until implemented.
        TitanESP = false,
        NapeESP = false,
        ESPShowName = false,
        ESPShowDistance = false,
        ESPShowHealth = false,
        ESPShowLayers = false,
        ESPColor = "Purple",

        -- Keep higher-risk movement and raid automation separate
        MovementMode = "Default",
        MovementSpeed = 1,
        MovementHeight = 1,
        KillFromAbove = false,
        NapeExtend = false,
        TitanRipper = false,
        AutoRaid = false,
        AutoRetryRaid = false,
    }
    for key, value in pairs(recommended) do
        Settings[key] = value
    end
    SyncUIToSettings()
    SaveConfig(true)
    FarmController.SetEnabled(Settings.AutoFarm)
    Notify("Recommended Preset", "Connected mission and one-titan farm settings applied. ESP, cutscene/chest automation and true multi-hit remain off because they are not implemented.", "Success")
end

Tabs.Settings:Section({ Title = "Farming Presets", Icon = "zap" })
Tabs.Settings:Button({
    Title = "Apply Recommended Mission Farm",
    Desc = "Enables only connected Shiganshina mission and Auto Hover Farm controls; preview-only ESP, cutscene and multi-hit options stay off",
    AutoSave = false,
    Callback = ApplyRecommendedFarmPreset,
})

-- -----------------------------------------------------------------------------
-- Settings: themes, dashboard, keybinds, and profiles
-- -----------------------------------------------------------------------------

Tabs.Settings:Section({ Title = "Appearance", Icon = "palette" })

local themeOptions = {}
for _, themeName in ipairs(WindUI.ThemeOrder or {}) do
    table.insert(themeOptions, themeName)
end
if not table.find(themeOptions, "Nidal") then
    table.insert(themeOptions, 1, "Nidal")
end

UI.MainMenuTheme = Tabs.Settings:Dropdown({
    Title = "Color Theme",
    Desc = "Choose the main Nidal Hub color preset",
    Values = themeOptions,
    Value = Settings.MainMenuTheme,
    SearchBarEnabled = true,
    AutoSave = false,
    Callback = function(themeName)
        if type(themeName) == "string" and WindUI.Themes and WindUI.Themes[themeName] then
            Settings.MainMenuTheme = themeName
            WindUI:SetTheme(themeName)
            if Dashboard.ApplyTheme then
                Dashboard.ApplyTheme()
            end
            SaveAfterChange()
        end
    end,
})

UI.GlassTransparency = Tabs.Settings:Slider({
    Title = "Glass Transparency",
    Desc = "Adjust the main menu background transparency",
    Value = { Min = 45, Max = 90, Default = Settings.GlassTransparency },
    Step = 1,
    AutoSave = false,
    Callback = function(value)
        Settings.GlassTransparency = math.clamp(math.floor(tonumber(value) or 76), 45, 90)
        WindUI:SetTransparency(Settings.GlassTransparency / 100)
        SaveAfterChange()
    end,
})

Tabs.Settings:Section({ Title = "Mini Dashboard", Icon = "layout-dashboard" })
local dashboardThemeOptions = { "Match Main Theme" }
for _, themeName in ipairs(themeOptions) do
    table.insert(dashboardThemeOptions, themeName)
end

UI.MiniDashboardTheme = Tabs.Settings:Dropdown({
    Title = "Mini Dashboard Theme",
    Desc = "Match the main theme or select a separate preset",
    Values = dashboardThemeOptions,
    Value = Settings.MiniDashboardTheme,
    SearchBarEnabled = true,
    AutoSave = false,
    Callback = function(value)
        if type(value) == "string" then
            Settings.MiniDashboardTheme = value
            if Dashboard.ApplyTheme then
                Dashboard.ApplyTheme()
            end
            SaveAfterChange()
        end
    end,
})

UI.MiniDashboardTransparency = Tabs.Settings:Slider({
    Title = "Dashboard Transparency",
    Desc = "Higher values make the dashboard more see-through",
    Value = { Min = 20, Max = 80, Default = Settings.MiniDashboardTransparency },
    Step = 1,
    AutoSave = false,
    Callback = function(value)
        Settings.MiniDashboardTransparency = math.clamp(math.floor(tonumber(value) or 48), 20, 80)
        if Dashboard.ApplyTheme then
            Dashboard.ApplyTheme()
        end
        SaveAfterChange()
    end,
})

Tabs.Settings:Button({
    Title = "Show Mini Dashboard",
    AutoSave = false,
    Callback = function()
        if Dashboard.Panel then
            Dashboard.Panel.Visible = true
        end
    end,
})

Tabs.Settings:Section({ Title = "Safety & Performance", Icon = "shield-check" })
Tabs.Settings:Button({
    Title = "Apply Manual / Account-Safe Defaults",
    Desc = "Stops Auto Hover Farm and mission automation, disables ESP and movement changes, then saves the local settings.",
    AutoSave = false,
    Callback = function()
        ApplyManualSafetyPreset()
    end,
})

Tabs.Settings:Section({ Title = "Configuration", Icon = "save" })

UI.AutoSaveConfig = Tabs.Settings:Toggle({
    Title = "Auto Save Config",
    Desc = "Save setting changes automatically",
    Value = Settings.AutoSaveConfig,
    AutoSave = false,
    Callback = function(value)
        Settings.AutoSaveConfig = value == true
        SaveConfig(true)
    end,
})

UI.AutoLoadConfig = Tabs.Settings:Toggle({
    Title = "Auto Load Config",
    Desc = "Load your last general configuration on startup",
    Value = Settings.AutoLoadConfig,
    AutoSave = false,
    Callback = function(value)
        Settings.AutoLoadConfig = value == true
        SaveConfig(true)
    end,
})

Tabs.Settings:Button({
    Title = "Save Config Now",
    AutoSave = false,
    Callback = function()
        if SaveConfig(true) then
            Notify("Configuration", "Current settings saved.", "Success")
        else
            Notify("Configuration", "Could not save. Check executor file permissions.", "Error")
        end
    end,
})

Tabs.Settings:Section({ Title = "Named Profiles", Icon = "folder" })
ProfileNameInput = Tabs.Settings:Input({
    Title = "Profile Name",
    Desc = "Name the current AOTR menu profile",
    Placeholder = "e.g. Raids / Missions / Visuals",
    Value = "",
    MaxLength = 32,
    AutoSave = false,
})

ProfileDropdown = Tabs.Settings:Dropdown({
    Title = "Saved Profiles",
    Desc = "Choose which profile to load",
    Values = ListNamedProfiles(),
    Value = Settings.LastNamedProfile ~= "" and Settings.LastNamedProfile or nil,
    AllowNone = true,
    AutoSave = false,
    Callback = function(value)
        SelectedProfileName = type(value) == "string" and value or nil
        Settings.LastNamedProfile = SelectedProfileName or ""
        if not ConfigLoading then
            SaveProfilePreferences()
        end
    end,
})

UI.AutoLoadNamedProfile = Tabs.Settings:Toggle({
    Title = "Auto Load Selected Profile",
    Desc = "Load the last selected named profile when the UI starts",
    Value = Settings.AutoLoadNamedProfile,
    AutoSave = false,
    Callback = function(value)
        Settings.AutoLoadNamedProfile = value == true
        if not ConfigLoading then
            SaveProfilePreferences()
        end
    end,
})

local function RefreshProfileDropdown(preferredName)
    local names = ListNamedProfiles()
    if preferredName then
        local found = false
        for _, name in ipairs(names) do
            if name == preferredName then
                found = true
                break
            end
        end
        if not found then
            table.insert(names, preferredName)
            table.sort(names, function(a, b)
                return string.lower(a) < string.lower(b)
            end)
        end
    end
    ProfileDropdown:Refresh(names)
    if preferredName then
        ProfileDropdown:Select(preferredName)
    end
    return #names
end

Tabs.Settings:Button({
    Title = "Save Named Profile",
    Desc = "Save all current menu settings under the name above",
    AutoSave = false,
    Callback = function()
        local ok, name = SaveNamedProfile(ProfileNameInput.Value)
        if ok and name then
            ProfileNameInput:Set(name)
            RefreshProfileDropdown(name)
        end
    end,
})

Tabs.Settings:Button({
    Title = "Load Selected Profile",
    Desc = "Apply the selected named profile",
    AutoSave = false,
    Callback = function()
        LoadNamedProfile(SelectedProfileName)
    end,
})

Tabs.Settings:Button({
    Title = "Refresh Profile List",
    AutoSave = false,
    Callback = function()
        local count = RefreshProfileDropdown(Settings.LastNamedProfile ~= "" and Settings.LastNamedProfile or nil)
        Notify("Named Profiles", "Found " .. tostring(count) .. " profile(s).", "Info")
    end,
})

Tabs.Settings:Section({ Title = "Menu Controls", Icon = "keyboard" })
Tabs.Settings:Keybind({
    Title = "Toggle Menu Key",
    Desc = "Default key is G",
    Value = "G",
    ChangedCallback = function(keyName)
        local keyCode = Enum.KeyCode[keyName]
        if keyCode then
            Window:SetToggleKey(keyCode)
        end
    end,
})

Tabs.Settings:Button({
    Title = "Reset Main Theme",
    AutoSave = false,
    Callback = function()
        Settings.MainMenuTheme = "Nidal"
        Settings.MiniDashboardTheme = "Match Main Theme"
        Settings.GlassTransparency = 76
        Settings.MiniDashboardTransparency = 48
        SyncUIToSettings()
        SaveConfig(true)
        Notify("Appearance", "Nidal theme restored.", "Success")
    end,
})

-- Keep config/profile preferences independent. Loading a named profile never overwrites
-- the account-level Auto Load Selected Profile switch or its selected profile name.
Window:SelectTab(Tabs.Home.Index)

-- Give the UI and profile dropdown a moment to finish mounting before auto-loading.
task.spawn(function()
    task.wait(0.45)
    RefreshProfileDropdown(Settings.LastNamedProfile ~= "" and Settings.LastNamedProfile or nil)
    if not Settings.AutoLoadNamedProfile then
        return
    end

    local lastName = NormalizeProfileName(Settings.LastNamedProfile)
    if not lastName then
        Notify("Named Profiles", "Auto-load is enabled, but no saved profile is selected.", "Warning")
        return
    end

    local loaded = LoadNamedProfile(lastName)
    if not loaded then
        Notify("Named Profiles", "Could not auto-load profile: " .. lastName, "Warning")
    end
end)

task.spawn(function()
    task.wait(1.25)
    if Settings.AutoFarm then
        FarmController.SetEnabled(true)
    end
end)

WindUI:OnThemeChange(function()
    if Dashboard.ApplyTheme then
        Dashboard.ApplyTheme()
    end
end)

if Window.OnDestroy then
    Window:OnDestroy(function()
        FarmController.Stop("STOPPED")
        if Dashboard.ScreenGui and Dashboard.ScreenGui.Parent then
            Dashboard.ScreenGui:Destroy()
        end
        _G.NIDAL_HUB_AOTR_LOADED = nil
    end)
end

print("[Nidal Hub AOTR] Loaded. Auto Hover Farm is limited to Shiganshina Skirmish and has not been runtime-tested.")
