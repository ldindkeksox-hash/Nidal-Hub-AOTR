-- NIDAL HUB // ATTACK ON TITAN REVOLUTION
-- First UI foundation build (gameplay modules are intentionally not connected yet).
-- UI dependency: https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua

print("[Nidal Hub AOTR] Starting UI foundation...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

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

local SUPPORTED_GAME_PLACE_ID = 13379208636
if game.PlaceId ~= SUPPORTED_GAME_PLACE_ID then
    warn("[Nidal Hub AOTR] The current PlaceId differs from the game's main listing. The UI can still open, but no game module is connected in this build.")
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
    MultiHitCount = 3,
    HitDelay = 0.45,
    PauseBetweenKills = 0.50,
    PrioritizeBosses = true,
    AutoReload = true,
    AutoGrabEscape = false,

    AutoBladesRefill = false,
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
-- Tabs and placeholder UI controls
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

local function AddPreviewNotice(tab, title)
    tab:Section({
        Title = title,
        Icon = "info",
    })
    tab:Button({
        Title = "UI foundation build",
        Desc = "The AOTR gameplay module is not connected in this first build. These controls are layout placeholders only.",
        AutoSave = false,
        Callback = function()
            Notify("AOTR module", "This control is part of the menu layout. Its in-game action has not been implemented yet.", "Info")
        end,
    })
end

local function AddToggle(tab, key, title, description)
    local widget = tab:Toggle({
        Title = title,
        Desc = description .. " | UI placeholder in this build",
        Value = Settings[key] == true,
        AutoSave = false,
        Callback = function(value)
            Settings[key] = value == true
            SaveAfterChange()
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
    Desc = "Mission-related controls planned for the next integration stage",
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
AddPreviewNotice(Tabs.Missions, "MISSION AUTOMATION")
AddToggle(Tabs.Missions, "AutoStartMission", "Auto Start Mission", "Starts a selected mission automatically")
AddToggle(Tabs.Missions, "AutoRetryMission", "Auto Retry", "Retries a mission after it ends")
AddToggle(Tabs.Missions, "AutoSkipCutscene", "Auto Skip Cutscene", "Skips mission cutscenes where supported")
AddToggle(Tabs.Missions, "AutoFreeChest", "Auto Free Chest", "Collects the free mission chest where available")
AddToggle(Tabs.Missions, "AutoPremiumChest", "Auto Premium Chest", "Claims premium rewards only when eligible")
AddInput(Tabs.Missions, "MissionName", "Mission Name", "Optional mission name filter", "Leave empty for any mission")
AddSlider(Tabs.Missions, "MissionStartDelay", "Start Delay", "Delay before starting the next mission", 0, 15, 1)
AddDropdown(Tabs.Missions, "MissionDifficulty", "Difficulty Target", "Recommended progression target; no difficulty automation is connected yet", { "Highest Cleared", "Normal", "Hard", "Severe", "Aberrant", "Freedom" })
AddToggle(Tabs.Missions, "AutoFarm", "Auto Farm", "Farm mission objectives; configuration only in this build")
AddToggle(Tabs.Missions, "SafeFarm", "Safe Farm Mode", "Prefer conservative movement and a pause between kills")
AddToggle(Tabs.Missions, "PrioritizeBosses", "Prioritize Boss Titans", "Handle boss objectives before regular titans")
AddSlider(Tabs.Missions, "PauseBetweenKills", "Pause Between Kills", "Small pause to reduce rushed target switching", 0, 2, 0.05)

-- Combat / ODM
AddPreviewNotice(Tabs.Combat, "ODM AND TITAN COMBAT")
AddToggle(Tabs.Combat, "KillFromAbove", "Kill From Above", "Combat option inspired by public AOTR hub layouts")
AddToggle(Tabs.Combat, "NapeExtend", "Nape Extend", "Nape interaction option")
AddToggle(Tabs.Combat, "TitanRipper", "Titan Ripper", "Titan combat option")
AddToggle(Tabs.Combat, "AutoSpearFire", "Auto Spear Fire", "Automatically fires equipped spears")
AddToggle(Tabs.Combat, "AutoBladesRefill", "Auto Blades Refill", "Refills blades when they run low")
AddToggle(Tabs.Combat, "AutoSpearsRefill", "Auto Spears Refill", "Refills spears when they run low")
AddToggle(Tabs.Combat, "MultiHit", "Multi Hit", "Multi-target hit option; configuration only in this build")
AddSlider(Tabs.Combat, "MultiHitCount", "Targets Per Hit", "Conservative starting value; public scripts advertise higher counts but do not verify reliability", 1, 10, 1)
AddSlider(Tabs.Combat, "HitDelay", "Hit Delay", "Delay between hit cycles", 0.10, 1.00, 0.05)
AddToggle(Tabs.Combat, "AutoReload", "Auto Reload", "Reload blades when required")
AddToggle(Tabs.Combat, "AutoGrabEscape", "Auto Grab Escape", "Attempt to escape titan grabs")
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
    Title = "AutoFarm / Auto-Mission / Remote Multi-Hit",
    Desc = "No exploit automation or anti-cheat bypass is included. 'Undetected' claims from script uploaders are not guarantees.",
    AutoSave = false,
    Callback = function()
        Notify("Account Safety", "Keep external automation and remote manipulation disabled. Roblox prohibits exploits and modified clients can lead to account restrictions or bans.", "Warning")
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
    status.Text = "GAMEPLAY MODULES: NOT CONNECTED YET"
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
        "AutoStartMission", "AutoRetryMission", "AutoSkipCutscene",
        "AutoFreeChest", "AutoPremiumChest",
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

    SyncUIToSettings()
    SaveConfig(true)
    Notify("Manual Play Preset", "External automation, ESP and movement alterations are disabled. The hub remains a local UI/configuration helper.", "Success")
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

-- Recommended mission-farming preset. It only updates saved UI values in this build;
-- no AOTR gameplay automation is connected yet.
local function ApplyRecommendedFarmPreset()
    local recommended = {
        -- Mission loop
        AutoStartMission = true,
        AutoRetryMission = true,
        AutoSkipCutscene = true,
        AutoFreeChest = true,
        AutoPremiumChest = false,
        MissionStartDelay = 4,
        MissionDifficulty = "Highest Cleared",

        -- Targeting and combat configuration
        AutoFarm = true,
        SafeFarm = true,
        PrioritizeBosses = true,
        MultiHit = true,
        MultiHitCount = 3,
        HitDelay = 0.45,
        PauseBetweenKills = 0.50,
        AutoReload = true,
        AutoGrabEscape = true,
        AutoBladesRefill = true,
        AutoSpearsRefill = true,
        AutoSpearFire = false,

        -- Useful visual assistance
        TitanESP = true,
        NapeESP = true,
        ESPShowName = true,
        ESPShowDistance = true,
        ESPShowHealth = true,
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
    Notify("Recommended Preset", "Mission farming profile applied. Gameplay modules are still placeholders in this build.", "Success")
end

Tabs.Settings:Section({ Title = "Farming Presets", Icon = "zap" })
Tabs.Settings:Button({
    Title = "Apply Recommended Mission Farm",
    Desc = "Auto mission loop, free chest, boss priority, safe multi-hit x3, auto reload/refill, grab escape and Titan ESP",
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
    Desc = "Turns off external automation, ESP and movement alterations, then saves the local settings.",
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

WindUI:OnThemeChange(function()
    if Dashboard.ApplyTheme then
        Dashboard.ApplyTheme()
    end
end)

if Window.OnDestroy then
    Window:OnDestroy(function()
        if Dashboard.ScreenGui and Dashboard.ScreenGui.Parent then
            Dashboard.ScreenGui:Destroy()
        end
        _G.NIDAL_HUB_AOTR_LOADED = nil
    end)
end

print("[Nidal Hub AOTR] UI foundation loaded. Gameplay options are placeholders in this build.")
