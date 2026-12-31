--[[
    ╔═══════════════════════════════════════════════════╗
    ║   STEAL & RUN HUB v12.0 — Kovarite Edition        ║
    ║   AC Bypass v3.0 | ESP Full Lock | Aimbot 2-Phase ║
    ║   Kovarite UI — External Library                  ║
    ╚═══════════════════════════════════════════════════╝
]]

---------------------------------------------------------------
-- SERVICES & CORE
---------------------------------------------------------------
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local Lighting       = game:GetService("Lighting")
local StarterGui     = game:GetService("StarterGui")
local CoreGui        = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace      = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera
local Mouse       = LocalPlayer:GetMouse()

---------------------------------------------------------------
-- LOADER SCREEN (1-100%)
---------------------------------------------------------------
local loaderGui = Instance.new("ScreenGui")
loaderGui.Name = "HubLoader_"..tostring(math.random(100000,999999))
loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
loaderGui.ResetOnSpawn = false
pcall(function() loaderGui.Parent = CoreGui end)
if not loaderGui.Parent then loaderGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Full screen dark overlay
local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1,0,1,0)
overlay.BackgroundColor3 = Color3.fromRGB(10,10,15)
overlay.BorderSizePixel = 0
overlay.Parent = loaderGui

-- Title text
local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1,0,0,40)
titleLbl.Position = UDim2.new(0,0,0.38,0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "STEAL & RUN"
titleLbl.TextColor3 = Color3.fromRGB(180,130,255)
titleLbl.TextSize = 36
titleLbl.Font = Enum.Font.GothamBold
titleLbl.Parent = overlay

-- Subtitle
local subLbl = Instance.new("TextLabel")
subLbl.Size = UDim2.new(1,0,0,20)
subLbl.Position = UDim2.new(0,0,0.38,42)
subLbl.BackgroundTransparency = 1
subLbl.Text = "HUB v12.0 — Loading..."
subLbl.TextColor3 = Color3.fromRGB(140,140,160)
subLbl.TextSize = 14
subLbl.Font = Enum.Font.Gotham
subLbl.Parent = overlay

-- Progress bar background
local barBG = Instance.new("Frame")
barBG.Size = UDim2.new(0.4,0,0,6)
barBG.Position = UDim2.new(0.3,0,0.52,0)
barBG.BackgroundColor3 = Color3.fromRGB(30,30,40)
barBG.BorderSizePixel = 0
barBG.Parent = overlay
local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0,3)
barCorner.Parent = barBG

-- Progress bar fill
local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0,0,1,0)
barFill.BackgroundColor3 = Color3.fromRGB(140,90,255)
barFill.BorderSizePixel = 0
barFill.Parent = barBG
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0,3)
fillCorner.Parent = barFill

-- Glow effect on fill bar
local barGlow = Instance.new("UIGradient")
barGlow.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100,60,220)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(180,130,255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100,60,220)),
})
barGlow.Parent = barFill

-- Percentage text
local pctLbl = Instance.new("TextLabel")
pctLbl.Size = UDim2.new(1,0,0,20)
pctLbl.Position = UDim2.new(0,0,0.52,12)
pctLbl.BackgroundTransparency = 1
pctLbl.Text = "0%"
pctLbl.TextColor3 = Color3.fromRGB(180,130,255)
pctLbl.TextSize = 14
pctLbl.Font = Enum.Font.GothamBold
pctLbl.Parent = overlay

-- Status text (what's loading)
local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1,0,0,16)
statusLbl.Position = UDim2.new(0,0,0.52,32)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = ""
statusLbl.TextColor3 = Color3.fromRGB(100,100,120)
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.Gotham
statusLbl.Parent = overlay

local loaderStages = {
    {pct=5,  msg="Initializing core services..."},
    {pct=12, msg="Scanning game environment..."},
    {pct=20, msg="Loading AC bypass v3.0..."},
    {pct=28, msg="Hooking __namecall..."},
    {pct=35, msg="Neutralizing detectors..."},
    {pct=42, msg="Blocking remote signals..."},
    {pct=50, msg="Loading Kovarite UI library..."},
    {pct=58, msg="Building combat modules..."},
    {pct=65, msg="Building ESP systems..."},
    {pct=72, msg="Building loot scanner..."},
    {pct=78, msg="Initializing aimbot engine..."},
    {pct=84, msg="Setting up render pipeline..."},
    {pct=90, msg="Loading theme manager..."},
    {pct=95, msg="Finalizing configuration..."},
    {pct=100, msg="Ready!"},
}

local currentStage = 1
for pct = 1, 100 do
    if currentStage <= #loaderStages and pct >= loaderStages[currentStage].pct then
        statusLbl.Text = loaderStages[currentStage].msg
        currentStage = currentStage + 1
    end
    pctLbl.Text = tostring(pct).."%"
    barFill.Size = UDim2.new(pct/100, 0, 1, 0)
    RunService.RenderStepped:Wait()
end

-- Brief pause at 100% so they see "Ready!"
task.wait(0.4)

-- Fade out
local fadeTween = TweenService:Create(overlay, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
local titleFade = TweenService:Create(titleLbl, TweenInfo.new(0.4), {TextTransparency = 1})
local subFade = TweenService:Create(subLbl, TweenInfo.new(0.4), {TextTransparency = 1})
local pctFade = TweenService:Create(pctLbl, TweenInfo.new(0.4), {TextTransparency = 1})
local statusFade = TweenService:Create(statusLbl, TweenInfo.new(0.4), {TextTransparency = 1})
local barBGFade = TweenService:Create(barBG, TweenInfo.new(0.4), {BackgroundTransparency = 1})
local barFillFade = TweenService:Create(barFill, TweenInfo.new(0.4), {BackgroundTransparency = 1})
fadeTween:Play(); titleFade:Play(); subFade:Play(); pctFade:Play(); statusFade:Play(); barBGFade:Play(); barFillFade:Play()
fadeTween.Completed:Wait()
loaderGui:Destroy()

local function getHRP()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end
local function getHumanoid()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

-- Forward-declare aimbot target function (referenced by namecall hook)
local aimTargetFunc = nil

---------------------------------------------------------------
-- ANTI-CHEAT BYPASS v3.0 (recon Dec 31 2026 — new RobRunAntiCheat + Vigilant)
---------------------------------------------------------------
-- Block kicks
pcall(function()
    hookfunction(LocalPlayer.Kick, newcclosure(function() return end))
end)

-- Identify ALL AC-related folders from recon
local combatFolder  = ReplicatedStorage:FindFirstChild("RobRunCombat")
local gameFolder    = ReplicatedStorage:FindFirstChild("RobRunGame")
local permFolder    = ReplicatedStorage:FindFirstChild("RobRunPermRemotes")
local acFolder      = ReplicatedStorage:FindFirstChild("RobRunAntiCheat")     -- NEW
local vigilantFolder= ReplicatedStorage:FindFirstChild("RobRunVigilant")       -- NEW

-- Map all AC remotes to block (outbound reporting / detection)
local acRemotes = {}
-- Combat: Pulse (heartbeat check)
if combatFolder then
    local pulse = combatFolder:FindFirstChild("Pulse")
    if pulse then acRemotes[pulse] = "Pulse" end
end
-- Game: BanFeed (ban list relay)
if gameFolder then
    local ban = gameFolder:FindFirstChild("BanFeed")
    if ban then acRemotes[ban] = "BanFeed" end
end
-- PermRemotes: Report, Hello, GetAuthority, Notice
if permFolder then
    for _,child in pairs(permFolder:GetChildren()) do
        if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
            acRemotes[child] = child.Name
        end
    end
end
-- NEW: RobRunAntiCheat — block SetEnabled and Whitelist (outbound events)
-- BUT let Bypass RemoteFunction through: server challenge-response must respond correctly
if acFolder then
    local setEn = acFolder:FindFirstChild("SetEnabled")
    if setEn then acRemotes[setEn] = "AC_SetEnabled" end
    local wl = acFolder:FindFirstChild("Whitelist")
    if wl then acRemotes[wl] = "AC_Whitelist" end
end
-- NEW: RobRunVigilant.Threat — block threat reports to server
if vigilantFolder then
    local threat = vigilantFolder:FindFirstChild("Threat")
    if threat then acRemotes[threat] = "Vigilant_Threat" end
end
-- RobRunErrors — block error reports
local errRemote = ReplicatedStorage:FindFirstChild("RobRunErrors")
if errRemote then acRemotes[errRemote] = "Errors" end

-- Hook the AC Bypass RemoteFunction's OnClientInvoke to spoof challenge-response
-- The server calls this TO the client — we let the original handler respond if it exists
-- If no handler was set yet, we set a passthrough that returns true
if acFolder then
    local bypassRF = acFolder:FindFirstChild("Bypass")
    if bypassRF and bypassRF:IsA("RemoteFunction") then
        pcall(function()
            local origCB = bypassRF.OnClientInvoke
            bypassRF.OnClientInvoke = function(...)
                if origCB then
                    return origCB(...)
                end
                return true
            end
        end)
    end
end

-- Neutralize detection scripts (expanded for new scripts)
local function neutralizeDetectors()
    local detectorNames = {
        "RobRunPermClient",       -- permission / tribunal system
        "RobRunFil",              -- file integrity checker
        "RobRunErrorWatch",       -- error reporter
        "RobRunBanFeedClient",    -- ban feed display/reporter
        "RobRunTroll",            -- troll detection
        "RobRunVigilantClient",   -- NEW: threat detection system
        "RobRunLimites",          -- NEW: boundary/limit checker
        "RobRunContact",          -- NEW: contact/monitoring
        "RobRunSteady",           -- steadiness check (may not exist)
    }
    local function scanContainer(container)
        if not container then return end
        for _,child in pairs(container:GetDescendants()) do
            if child:IsA("LocalScript") then
                for _,name in ipairs(detectorNames) do
                    if child.Name == name then
                        pcall(function() child.Disabled = true end)
                    end
                end
            end
            -- Also disable Tribunal ModuleScript's parent if it loads
            if child:IsA("ModuleScript") and child.Name == "Tribunal" then
                local parent = child.Parent
                if parent and parent:IsA("LocalScript") then
                    pcall(function() parent.Disabled = true end)
                end
            end
        end
    end
    scanContainer(LocalPlayer:FindFirstChild("PlayerScripts"))
    scanContainer(LocalPlayer:FindFirstChild("PlayerGui"))
end
neutralizeDetectors()

-- Hook __namecall to block AC remotes + redirect shots for silent aim
local Hub -- forward declaration, defined below
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local method = getnamecallmethod()

    if method == "FireServer" or method == "InvokeServer" then
        -- Block ALL AC reporting remotes
        if acRemotes[self] then
            return
        end

        -- Block any remote inside the AntiCheat folder (catch new ones)
        if acFolder and self:IsDescendantOf(acFolder) then
            -- Exception: let Bypass RemoteFunction respond (InvokeServer won't reach here
            -- because Bypass is server-to-client, but just in case)
            if self.Name ~= "Bypass" then
                return
            end
        end

        -- Block any remote inside Vigilant folder
        if vigilantFolder and self:IsDescendantOf(vigilantFolder) then
            return
        end

        -- Silent aim redirect
        if Hub and Hub.SilentAim then
            if combatFolder and self == combatFolder:FindFirstChild("Shot") then
                local args = {...}
                if aimTargetFunc then
                    local tgt = aimTargetFunc()
                    if tgt and tgt.head then
                        args[1] = tgt.head.Position
                        return oldNamecall(self, unpack(args))
                    end
                end
            end
        end
    end

    return oldNamecall(self, ...)
end))

-- Heartbeat loop: re-disable detectors, catch new remotes
task.spawn(function()
    while task.wait(5) do
        neutralizeDetectors()
        -- Re-scan for new remotes in AC folders
        if permFolder then
            for _,child in pairs(permFolder:GetChildren()) do
                if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                    if not acRemotes[child] then acRemotes[child] = child.Name end
                end
            end
        end
        if acFolder then
            for _,child in pairs(acFolder:GetChildren()) do
                if (child:IsA("RemoteEvent") or child:IsA("RemoteFunction")) and child.Name ~= "Bypass" then
                    if not acRemotes[child] then acRemotes[child] = "AC_"..child.Name end
                end
            end
        end
        if vigilantFolder then
            for _,child in pairs(vigilantFolder:GetChildren()) do
                if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                    if not acRemotes[child] then acRemotes[child] = "Vigilant_"..child.Name end
                end
            end
        end
    end
end)

-- Suppress warn() and error console output to prevent AC console scanning
pcall(function()
    local oldWarn = warn
    warn = newcclosure(function(...)
        local msg = tostring(select(1,...) or "")
        local low = msg:lower()
        if low:find("cheat") or low:find("ban") or low:find("kick") or low:find("detect")
           or low:find("exploit") or low:find("hack") or low:find("violation")
           or low:find("tribunal") or low:find("pulse") or low:find("report")
           or low:find("vigilant") or low:find("threat") or low:find("bypass")
           or low:find("anticheat") or low:find("anti-cheat") or low:find("limites") then
            return
        end
        return oldWarn(...)
    end)
end)

-- Watch for new detection scripts (expanded patterns)
pcall(function()
    game.DescendantAdded:Connect(function(desc)
        if desc:IsA("LocalScript") then
            local nm = desc.Name
            if nm == "RobRunPermClient" or nm == "RobRunFil" or nm == "RobRunErrorWatch"
               or nm == "RobRunBanFeedClient" or nm == "RobRunTroll"
               or nm == "RobRunVigilantClient" or nm == "RobRunLimites"
               or nm == "RobRunContact" or nm == "RobRunSteady" then
                task.wait(0.1)
                pcall(function() desc.Disabled = true end)
            end
        end
        -- Catch new remotes added to AC folders
        if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
            if acFolder and desc:IsDescendantOf(acFolder) and desc.Name ~= "Bypass" then
                acRemotes[desc] = "AC_"..desc.Name
            end
            if vigilantFolder and desc:IsDescendantOf(vigilantFolder) then
                acRemotes[desc] = "Vigilant_"..desc.Name
            end
            if permFolder and desc:IsDescendantOf(permFolder) then
                acRemotes[desc] = desc.Name
            end
        end
    end)
end)

---------------------------------------------------------------
-- STATE TABLE (all mod flags)
---------------------------------------------------------------
Hub = {
    -- Combat
    Aimbot        = false,
    AimbotSmooth  = 90,
    AimbotFOV     = 200,
    SilentAim     = false,
    SilentAimFOV  = 250,
    ShowFOV       = true,
    -- ESP
    BoxESP        = false,
    BoxESP_Corner = true,
    SkeletonESP   = false,
    NameESP       = false,
    HealthESP     = false,
    TracerESP     = false,
    Chams         = false,
    ESP_MaxDist   = 99999,
    -- Loot ESP
    LootESP       = false,
    LootESP_Tracer= false,
    LootESP_MaxDist= 400,
    -- Player Info ESP
    CrimCivESP    = false,
    GunESP        = false,
    MoneyESP      = false,
    -- Visuals
    Fullbright    = false,
    NoFog         = false,
    FOVChanger    = false,
    FOVValue      = 90,
    ThirdPerson   = false,
    TPDistance     = 12,
    -- Misc
    AutoRob       = false,
    AutoLoot      = false,
    AutoSell      = false,
    AntiAFK       = false,
    CarSpeed      = false,
    CarSpeedValue = 150,
}

---------------------------------------------------------------
-- KOVARITE UI LIBRARY (loaded externally)
---------------------------------------------------------------
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Peliy11/Kovarite-Ui-Lib/main/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "Steal & Run Hub",
    Footer = "v12.0 | Kovarite",
})

---------------------------------------------------------------
-- TAB: COMBAT
---------------------------------------------------------------
local CombatTab = Window:AddTab("Combat", "crosshair")

local AimbotBox = CombatTab:AddLeftGroupbox("Aimbot", "target")

AimbotBox:AddToggle("AimbotToggle", {
    Text = "Aimbot",
    Default = false,
    Tooltip = "Hold RMB to lock onto heads",
    Callback = function(v) Hub.Aimbot = v end,
})

AimbotBox:AddToggle("SilentAimToggle", {
    Text = "Silent Aim",
    Default = false,
    Tooltip = "Redirects shots server-side (risky)",
    Callback = function(v) Hub.SilentAim = v end,
})

AimbotBox:AddToggle("ShowFOVToggle", {
    Text = "Show FOV Circle",
    Default = true,
    Tooltip = "Display aimbot FOV on screen",
    Callback = function(v) Hub.ShowFOV = v end,
})

local AimbotSliders = CombatTab:AddRightGroupbox("Tuning", "sliders-horizontal")

AimbotSliders:AddSlider("SmoothSlider", {
    Text = "Smoothing",
    Default = 90,
    Min = 1,
    Max = 200,
    Rounding = 0,
    Tooltip = "Lower = snappier, higher = smoother",
    Callback = function(v) Hub.AimbotSmooth = v end,
})

AimbotSliders:AddSlider("AimbotFOVSlider", {
    Text = "Aimbot FOV",
    Default = 200,
    Min = 50,
    Max = 500,
    Rounding = 0,
    Callback = function(v) Hub.AimbotFOV = v end,
})

AimbotSliders:AddSlider("SilentFOVSlider", {
    Text = "Silent Aim FOV",
    Default = 250,
    Min = 50,
    Max = 500,
    Rounding = 0,
    Callback = function(v) Hub.SilentAimFOV = v end,
})

---------------------------------------------------------------
-- TAB: ESP
---------------------------------------------------------------
local ESPTab = Window:AddTab("ESP", "eye")

local PlayerESPBox = ESPTab:AddLeftGroupbox("Player ESP", "users")

PlayerESPBox:AddToggle("BoxESPToggle", {
    Text = "Box ESP",
    Default = false,
    Tooltip = "2D bounding box around players",
    Callback = function(v) Hub.BoxESP = v end,
})

PlayerESPBox:AddToggle("CornerToggle", {
    Text = "Cornered Box",
    Default = true,
    Tooltip = "Corner-only box style",
    Callback = function(v) Hub.BoxESP_Corner = v end,
})

PlayerESPBox:AddToggle("SkeletonToggle", {
    Text = "Skeleton ESP",
    Default = false,
    Tooltip = "R15 bone wireframe overlay",
    Callback = function(v) Hub.SkeletonESP = v end,
})

PlayerESPBox:AddToggle("NameESPToggle", {
    Text = "Name ESP",
    Default = false,
    Tooltip = "Display names + distance",
    Callback = function(v) Hub.NameESP = v end,
})

PlayerESPBox:AddToggle("HealthESPToggle", {
    Text = "Health ESP",
    Default = false,
    Tooltip = "Health bar on players",
    Callback = function(v) Hub.HealthESP = v end,
})

PlayerESPBox:AddToggle("TracerToggle", {
    Text = "Tracer ESP",
    Default = false,
    Tooltip = "Lines from screen bottom to players",
    Callback = function(v) Hub.TracerESP = v end,
})

PlayerESPBox:AddToggle("ChamsToggle", {
    Text = "Chams",
    Default = false,
    Tooltip = "Highlight players through walls",
    Callback = function(v) Hub.Chams = v end,
})

local IntelBox = ESPTab:AddRightGroupbox("Intel", "info")

IntelBox:AddToggle("CrimCivToggle", {
    Text = "Criminal / Civilian",
    Default = false,
    Tooltip = "Role tag under players (limited detection)",
    Callback = function(v) Hub.CrimCivESP = v end,
})

IntelBox:AddToggle("GunESPToggle", {
    Text = "Gun Display",
    Default = false,
    Tooltip = "Show equipped weapon under players",
    Callback = function(v) Hub.GunESP = v end,
})

IntelBox:AddSlider("ESPDistSlider", {
    Text = "Max Distance",
    Default = 99999,
    Min = 100,
    Max = 99999,
    Rounding = 0,
    Tooltip = "ESP render range (studs)",
    Callback = function(v) Hub.ESP_MaxDist = v end,
})

---------------------------------------------------------------
-- TAB: LOOT
---------------------------------------------------------------
local LootTab = Window:AddTab("Loot", "package")

local LootESPBox = LootTab:AddLeftGroupbox("Loot ESP", "diamond")

LootESPBox:AddToggle("LootESPToggle", {
    Text = "Loot ESP",
    Default = false,
    Tooltip = "Highlight loot items with rarity colors",
    Callback = function(v) Hub.LootESP = v end,
})

LootESPBox:AddToggle("LootTracerToggle", {
    Text = "Loot Tracers",
    Default = false,
    Tooltip = "Lines from screen bottom to loot",
    Callback = function(v) Hub.LootESP_Tracer = v end,
})

LootESPBox:AddSlider("LootDistSlider", {
    Text = "Loot Max Distance",
    Default = 400,
    Min = 50,
    Max = 1000,
    Rounding = 0,
    Tooltip = "Loot ESP render range",
    Callback = function(v) Hub.LootESP_MaxDist = v end,
})

local AutoBox = LootTab:AddRightGroupbox("Automation", "bot")

AutoBox:AddToggle("AutoLootToggle", {
    Text = "Auto Loot",
    Default = false,
    Tooltip = "Auto-collect nearby drops",
    Callback = function(v) Hub.AutoLoot = v end,
})

AutoBox:AddToggle("AutoRobToggle", {
    Text = "Auto Rob",
    Default = false,
    Tooltip = "Auto-interact with store prompts",
    Callback = function(v) Hub.AutoRob = v end,
})

AutoBox:AddToggle("AutoSellToggle", {
    Text = "Auto Sell",
    Default = false,
    Tooltip = "Auto-sell collected items",
    Callback = function(v) Hub.AutoSell = v end,
})

---------------------------------------------------------------
-- TAB: VISUALS
---------------------------------------------------------------
local VisualsTab = Window:AddTab("Visuals", "palette")

local RenderBox = VisualsTab:AddLeftGroupbox("Rendering", "monitor")

RenderBox:AddToggle("FullbrightToggle", {
    Text = "Fullbright",
    Default = false,
    Tooltip = "Remove all darkness",
    Callback = function(v) Hub.Fullbright = v end,
})

RenderBox:AddToggle("NoFogToggle", {
    Text = "No Fog",
    Default = false,
    Tooltip = "Remove distance fog",
    Callback = function(v) Hub.NoFog = v end,
})

RenderBox:AddToggle("FOVToggle", {
    Text = "FOV Changer",
    Default = false,
    Tooltip = "Custom field of view",
    Callback = function(v) Hub.FOVChanger = v end,
})

RenderBox:AddSlider("FOVSlider", {
    Text = "FOV Value",
    Default = 90,
    Min = 70,
    Max = 120,
    Rounding = 0,
    Callback = function(v) Hub.FOVValue = v end,
})

local CamBox = VisualsTab:AddRightGroupbox("Camera", "camera")

CamBox:AddToggle("ThirdPersonToggle", {
    Text = "Third Person",
    Default = false,
    Tooltip = "Force third-person camera",
    Callback = function(v)
        Hub.ThirdPerson = v
        if not v then
            LocalPlayer.CameraMaxZoomDistance = 128
            LocalPlayer.CameraMinZoomDistance = 0.5
        end
    end,
})

CamBox:AddSlider("TPDistSlider", {
    Text = "TP Distance",
    Default = 12,
    Min = 5,
    Max = 30,
    Rounding = 0,
    Callback = function(v) Hub.TPDistance = v end,
})

---------------------------------------------------------------
-- TAB: SETTINGS
---------------------------------------------------------------
local SettingsTab = Window:AddTab("Settings", "settings")

local MiscBox = SettingsTab:AddLeftGroupbox("Utility", "wrench")

MiscBox:AddToggle("AntiAFKToggle", {
    Text = "Anti-AFK",
    Default = false,
    Tooltip = "Prevent idle kick",
    Callback = function(v) Hub.AntiAFK = v end,
})

MiscBox:AddToggle("CarSpeedToggle", {
    Text = "Car Speed Boost",
    Default = false,
    Tooltip = "Increase vehicle speed",
    Callback = function(v) Hub.CarSpeed = v end,
})

MiscBox:AddSlider("CarSpeedSlider", {
    Text = "Car Speed",
    Default = 150,
    Min = 50,
    Max = 300,
    Rounding = 0,
    Callback = function(v) Hub.CarSpeedValue = v end,
})

local ScriptBox = SettingsTab:AddRightGroupbox("Script", "code")

ScriptBox:AddButton({
    Text = "Unload Script",
    Tooltip = "Remove all mods and clean up",
    Func = function()
        if _G.HubUnload then _G.HubUnload() end
    end,
})

ScriptBox:AddLabel("Steal & Run Hub v12.0")
ScriptBox:AddLabel("Kovarite UI Edition")

-- Menu toggle keybind
Library.ToggleKeybind = ScriptBox:AddKeyPicker("MenuToggle", {
    Default = "RightShift",
    SyncToggleState = false,
    Text = "Toggle Menu",
    NoUI = false,
})

---------------------------------------------------------------
-- THEME MANAGER (optional — Kovarite built-in themes)
---------------------------------------------------------------
pcall(function()
    local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/Peliy11/Kovarite-Ui-Lib/main/Addons/ThemeManager.lua"))()
    ThemeManager:SetLibrary(Library)
    ThemeManager:SetFolder("StealAndRunHub")
    ThemeManager:ApplyToTab(SettingsTab)
end)

---------------------------------------------------------------
-- ESP COLORS (used by Drawing API)
---------------------------------------------------------------
local C = {
    Accent  = Color3.fromRGB(96, 130, 182),
    White   = Color3.fromRGB(221, 221, 221),
    Green   = Color3.fromRGB(50, 200, 100),
    Red     = Color3.fromRGB(200, 50, 60),
}

---------------------------------------------------------------
-- AIMBOT (two-phase: smooth acquire -> hard lock)
---------------------------------------------------------------
local aimbotTarget = nil
local aimbotHolding = false

UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 and Hub.Aimbot then
        aimbotHolding = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aimbotHolding = false; aimbotTarget = nil
    end
end)

local function findAimTarget()
    local hrp = getHRP(); if not hrp then return nil end
    local best, bestD = nil, math.huge
    local ctr = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local head = p.Character:FindFirstChild("Head")
            if head then
                local sp, on = Camera:WorldToViewportPoint(head.Position)
                if on then
                    local d2 = (Vector2.new(sp.X, sp.Y) - ctr).Magnitude
                    local fov = Hub.SilentAim and Hub.SilentAimFOV or Hub.AimbotFOV
                    if d2 < fov and d2 < bestD then
                        bestD = d2; best = {player=p, char=p.Character, head=head}
                    end
                end
            end
        end
    end
    return best
end
-- Set the forward-declared reference for namecall hook
aimTargetFunc = findAimTarget

-- FOV circle
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness=1; fovCircle.Filled=false; fovCircle.Transparency=0.6; fovCircle.Visible=false

RunService:BindToRenderStep("HubAimbot", Enum.RenderPriority.Camera.Value + 1, function()
    if Hub.ShowFOV then
        fovCircle.Visible=true; fovCircle.Color=Hub.Aimbot and C.Accent or C.Red
        fovCircle.Position=Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        fovCircle.Radius=Hub.Aimbot and Hub.AimbotFOV or Hub.SilentAimFOV
    else fovCircle.Visible=false end

    if not aimbotHolding or not Hub.Aimbot then aimbotTarget=nil; return end

    -- Don't move camera while seated (in a car) — vehicle camera fights it
    local myChar = LocalPlayer.Character
    if myChar then
        local myHum = myChar:FindFirstChildOfClass("Humanoid")
        if myHum and myHum.SeatPart then return end
    end

    if not aimbotTarget or not aimbotTarget.char or not aimbotTarget.char.Parent then
        aimbotTarget = findAimTarget()
    end
    if not aimbotTarget then return end

    local head = aimbotTarget.head
    if not head or not head.Parent then aimbotTarget=nil; return end

    local goalCF = CFrame.new(Camera.CFrame.Position, head.Position)
    local angleDiff = math.acos(math.clamp(Camera.CFrame.LookVector:Dot(goalCF.LookVector), -1, 1))
    local threshold = math.rad(Hub.AimbotSmooth * 0.5)

    if angleDiff > threshold then
        -- Distance-based alpha: snap faster when close to prevent oscillation
        local aDist = (Camera.CFrame.Position - head.Position).Magnitude
        local baseAlpha = math.clamp(1 - (Hub.AimbotSmooth/100)*0.965, 0.035, 1)
        local alpha = baseAlpha
        if aDist < 20 then
            alpha = math.clamp(baseAlpha * (20 / math.max(aDist, 3)), baseAlpha, 0.8)
        end
        Camera.CFrame = Camera.CFrame:Lerp(goalCF, alpha)
    else
        Camera.CFrame = goalCF
    end
end)

---------------------------------------------------------------
-- ESP (Drawing API)
---------------------------------------------------------------
local ESPCache = {}
local R15Bones = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}

local function newDraw(t, p) local d=Drawing.new(t); for k,v in pairs(p or {}) do d[k]=v end; return d end
local function killDrawings(t) for _,d in pairs(t) do pcall(function() d:Remove() end) end end

local function mkESP()
    return {
        d = {
            bTL=newDraw("Line",{Thickness=1,Color=C.Accent}),bTR=newDraw("Line",{Thickness=1,Color=C.Accent}),
            bBL=newDraw("Line",{Thickness=1,Color=C.Accent}),bBR=newDraw("Line",{Thickness=1,Color=C.Accent}),
            bT=newDraw("Line",{Thickness=1,Color=C.Accent}),bB=newDraw("Line",{Thickness=1,Color=C.Accent}),
            bL=newDraw("Line",{Thickness=1,Color=C.Accent}),bR=newDraw("Line",{Thickness=1,Color=C.Accent}),
            nm=newDraw("Text",{Size=13,Center=true,Outline=true,Color=C.White,Font=2}),
            hp=newDraw("Line",{Thickness=2,Color=C.Green}),hpBG=newDraw("Line",{Thickness=2,Color=C.Red}),
            tr=newDraw("Line",{Thickness=1,Color=C.Accent}),
            gun=newDraw("Text",{Size=11,Center=true,Outline=true,Color=Color3.fromRGB(255,180,60),Font=2}),
            money=newDraw("Text",{Size=11,Center=true,Outline=true,Color=Color3.fromRGB(80,255,80),Font=2}),
            role=newDraw("Text",{Size=11,Center=true,Outline=true,Color=C.White,Font=2}),
        },
        bones={},
    }
end

local function clearAllESP()
    for _, e in pairs(ESPCache) do
        killDrawings(e.d); for _,b in pairs(e.bones) do pcall(function() b:Remove() end) end
    end
    table.clear(ESPCache)
end

local function w2s(pos)
    local v, on = Camera:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), on, v.Z
end

-- Helper: detect if player is criminal
local function isCriminal(plr)
    local ls = plr:FindFirstChild("leaderstats")
    if ls then
        local wanted = ls:FindFirstChild("Wanted") or ls:FindFirstChild("wanted")
        if wanted and wanted.Value and (wanted.Value == true or (type(wanted.Value)=="number" and wanted.Value > 0)) then return true end
    end
    if plr.Team then
        local tn = plr.Team.Name:lower()
        if tn:find("crim") or tn:find("robber") or tn:find("wanted") or tn:find("prisoner") then return true end
        if tn:find("civil") or tn:find("citizen") or tn:find("innocent") then return false end
    end
    local pd = plr:FindFirstChild("PlayerData") or plr:FindFirstChild("Data") or plr:FindFirstChild("Stats")
    if pd then
        for _,v in pairs(pd:GetChildren()) do
            local nm = v.Name:lower()
            if (nm:find("wanted") or nm:find("crim") or nm:find("bounty")) then
                if v:IsA("BoolValue") and v.Value then return true end
                if v:IsA("NumberValue") and v.Value > 0 then return true end
                if v:IsA("StringValue") and (v.Value:lower():find("crim") or v.Value:lower():find("wanted")) then return true end
            end
        end
    end
    return false
end

-- Helper: get equipped tool/gun name
local function getEquippedGun(ch)
    if not ch then return nil end
    for _,tool in pairs(ch:GetChildren()) do
        if tool:IsA("Tool") then return tool.Name end
    end
    return nil
end

-- Rarity colors for loot ESP
local rarityColors = {
    common    = Color3.fromRGB(180, 180, 180),
    uncommon  = Color3.fromRGB(80, 220, 80),
    rare      = Color3.fromRGB(60, 130, 255),
    epic      = Color3.fromRGB(180, 60, 255),
    legendary = Color3.fromRGB(255, 170, 30),
    event     = Color3.fromRGB(0, 220, 220),
}

local itemRarityMap = {
    legendary = {rarity="legendary", price="$$$$$"},
    jewelry   = {rarity="epic",      price="$$$$"},
    statue    = {rarity="epic",      price="$$$$"},
    electronics = {rarity="rare",    price="$$$"},
    equipcase   = {rarity="rare",    price="$$$"},
    carparts    = {rarity="rare",    price="$$$"},
    drill       = {rarity="rare",    price="$$$"},
    cashbag   = {rarity="uncommon",  price="$$"},
    suitcase  = {rarity="uncommon",  price="$$"},
    safe      = {rarity="uncommon",  price="$$"},
    reagents  = {rarity="uncommon",  price="$$"},
    chili     = {rarity="common",    price="$"},
    collection= {rarity="common",    price="$"},
    newyear   = {rarity="event",     price="$$$$"},
}

local function getRarityColor(item)
    local iname = item.Name:lower():gsub("_",""):gsub(" ","")
    if iname:find("legendary") then return rarityColors.legendary, "LEGENDARY" end
    if iname:find("epic") then return rarityColors.epic, "EPIC" end
    if iname:find("rare") then return rarityColors.rare, "RARE" end
    for keyword, info in pairs(itemRarityMap) do
        if iname:find(keyword) then
            return rarityColors[info.rarity] or rarityColors.common, info.rarity:upper()
        end
    end
    local rv = item:FindFirstChild("Rarity") or item:FindFirstChild("rarity") or item:FindFirstChild("Tier")
    if rv and rv:IsA("StringValue") then
        local rl = rv.Value:lower()
        for name, col in pairs(rarityColors) do
            if rl:find(name) then return col, name:upper() end
        end
    end
    return rarityColors.common, "COMMON"
end

local function getItemPrice(item)
    local pv = item:FindFirstChild("Price") or item:FindFirstChild("price") or item:FindFirstChild("Value") or item:FindFirstChild("value")
    if pv then
        if pv:IsA("NumberValue") or pv:IsA("IntValue") then return "$"..tostring(math.floor(pv.Value)) end
        if pv:IsA("StringValue") and #pv.Value > 0 then return "$"..pv.Value end
    end
    local iname = item.Name:lower():gsub("_",""):gsub(" ","")
    for keyword, info in pairs(itemRarityMap) do
        if iname:find(keyword) then return info.price end
    end
    return nil
end

RunService:BindToRenderStep("HubESP", Enum.RenderPriority.Character.Value + 1, function()
    local hrp = getHRP()
    local vpS = Camera.ViewportSize

    for _, plr in pairs(Players:GetPlayers()) do
        repeat
        if plr == LocalPlayer then break end
        local e = ESPCache[plr]
        if not e then e = mkESP(); ESPCache[plr] = e end
        local ch = plr.Character
        local d = e.d

        local show = ch and ch:FindFirstChild("HumanoidRootPart") and hrp
        if not show then
            for _,dr in pairs(d) do dr.Visible=false end
            for _,b in pairs(e.bones) do b.Visible=false end
            break
        end

        local eHRP = ch.HumanoidRootPart
        local dist = (hrp.Position - eHRP.Position).Magnitude
        if dist > Hub.ESP_MaxDist then
            for _,dr in pairs(d) do dr.Visible=false end
            for _,b in pairs(e.bones) do b.Visible=false end
            break
        end

        -- MULTI-PART BOUNDING BOX: project actual body parts for accurate box
        -- Runs after Character priority so part positions match visual rendering
        local headP = ch:FindFirstChild("Head")
        local lFoot = ch:FindFirstChild("LeftFoot") or ch:FindFirstChild("LeftLowerLeg")
        local rFoot = ch:FindFirstChild("RightFoot") or ch:FindFirstChild("RightLowerLeg")
        local lHand = ch:FindFirstChild("LeftHand") or ch:FindFirstChild("LeftLowerArm")
        local rHand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("RightLowerArm")

        local ctrRaw, ctrOn = Camera:WorldToViewportPoint(eHRP.Position)
        local pos = Vector2.new(ctrRaw.X, ctrRaw.Y)

        -- If player is behind camera, hide box/skeleton but keep name+tracer via clamped position
        if not ctrOn then
            for _,k in ipairs({"bTL","bTR","bBL","bBR","bT","bB","bL","bR"}) do d[k].Visible=false end
            d.hp.Visible=false;d.hpBG.Visible=false;d.role.Visible=false;d.gun.Visible=false;d.money.Visible=false
            for _,b in pairs(e.bones) do b.Visible=false end
            local ex = math.clamp(pos.X, 20, vpS.X - 20)
            local ey = math.clamp(pos.Y, 20, vpS.Y - 20)
            if Hub.NameESP then
                d.nm.Position=Vector2.new(ex, ey)
                d.nm.Text=plr.DisplayName.." ["..math.floor(dist).."m]"
                d.nm.Visible=true
            else d.nm.Visible=false end
            if Hub.TracerESP then
                d.tr.From=Vector2.new(vpS.X/2,vpS.Y);d.tr.To=Vector2.new(ex,ey);d.tr.Visible=true
            else d.tr.Visible=false end
            break
        end

        -- Project key body parts to find true screen bounding box
        local minX, maxX, minY, maxY = ctrRaw.X, ctrRaw.X, ctrRaw.Y, ctrRaw.Y
        local partsList = {headP, lFoot, rFoot, lHand, rHand, eHRP}
        for _, part in ipairs(partsList) do
            if part then
                local sv, sOn = Camera:WorldToViewportPoint(part.Position)
                if sOn then
                    if sv.X < minX then minX = sv.X end
                    if sv.X > maxX then maxX = sv.X end
                    if sv.Y < minY then minY = sv.Y end
                    if sv.Y > maxY then maxY = sv.Y end
                end
            end
        end

        -- Add head-top offset (head part center is mid-skull, need top of head)
        if headP then
            local headTop = Camera:WorldToViewportPoint(headP.Position + Vector3.new(0, 0.6, 0))
            if minY > headTop.Y then minY = headTop.Y end
        end
        -- Add foot-bottom offset
        if lFoot then
            local footBot = Camera:WorldToViewportPoint(lFoot.Position - Vector3.new(0, 0.3, 0))
            if maxY < footBot.Y then maxY = footBot.Y end
        end

        local cx = (minX + maxX) / 2
        local y1 = minY - 4   -- small padding above head
        local y2 = maxY + 2   -- small padding below feet

        if y2 <= y1 then y2 = y1 + 40 end
        local h = y2 - y1
        local partW = maxX - minX
        local w = math.max(partW + 10, h * 0.4)  -- at least as wide as parts spread + padding
        if w > h * 0.7 then w = h * 0.7 end       -- cap width ratio
        local x1 = cx - w / 2
        local x2 = cx + w / 2
        local cLen = math.max(w * 0.25, 4)

        -- BOX
        if Hub.BoxESP then
            if Hub.BoxESP_Corner then
                d.bTL.From=Vector2.new(x1,y1);d.bTL.To=Vector2.new(x1+cLen,y1);d.bTL.Visible=true
                d.bTR.From=Vector2.new(x2,y1);d.bTR.To=Vector2.new(x2-cLen,y1);d.bTR.Visible=true
                d.bBL.From=Vector2.new(x1,y2);d.bBL.To=Vector2.new(x1+cLen,y2);d.bBL.Visible=true
                d.bBR.From=Vector2.new(x2,y2);d.bBR.To=Vector2.new(x2-cLen,y2);d.bBR.Visible=true
                d.bT.From=Vector2.new(x1,y1);d.bT.To=Vector2.new(x1,y1+cLen);d.bT.Visible=true
                d.bB.From=Vector2.new(x2,y1);d.bB.To=Vector2.new(x2,y1+cLen);d.bB.Visible=true
                d.bL.From=Vector2.new(x1,y2);d.bL.To=Vector2.new(x1,y2-cLen);d.bL.Visible=true
                d.bR.From=Vector2.new(x2,y2);d.bR.To=Vector2.new(x2,y2-cLen);d.bR.Visible=true
            else
                d.bTL.From=Vector2.new(x1,y1);d.bTL.To=Vector2.new(x2,y1);d.bTL.Visible=true
                d.bBL.From=Vector2.new(x1,y2);d.bBL.To=Vector2.new(x2,y2);d.bBL.Visible=true
                d.bT.From=Vector2.new(x1,y1);d.bT.To=Vector2.new(x1,y2);d.bT.Visible=true
                d.bB.From=Vector2.new(x2,y1);d.bB.To=Vector2.new(x2,y2);d.bB.Visible=true
                d.bTR.Visible=false;d.bBR.Visible=false;d.bL.Visible=false;d.bR.Visible=false
            end
        else
            for _,k in ipairs({"bTL","bTR","bBL","bBR","bT","bB","bL","bR"}) do d[k].Visible=false end
        end

        -- NAME
        if Hub.NameESP then
            d.nm.Position=Vector2.new(cx, y1-16)
            d.nm.Text=plr.DisplayName.." ["..math.floor(dist).."m]"
            d.nm.Visible=true
        else d.nm.Visible=false end

        -- HEALTH
        local hum2 = ch:FindFirstChildOfClass("Humanoid")
        if Hub.HealthESP and hum2 then
            local hp2 = math.clamp(hum2.Health/hum2.MaxHealth, 0, 1)
            d.hpBG.From=Vector2.new(x1-4,y2);d.hpBG.To=Vector2.new(x1-4,y1);d.hpBG.Visible=true
            d.hp.From=Vector2.new(x1-4,y2);d.hp.To=Vector2.new(x1-4, y2-(y2-y1)*hp2)
            d.hp.Color=Color3.fromRGB(255*(1-hp2),255*hp2,0);d.hp.Visible=true
        else d.hp.Visible=false;d.hpBG.Visible=false end

        -- TRACER
        if Hub.TracerESP then
            d.tr.From=Vector2.new(vpS.X/2,vpS.Y);d.tr.To=Vector2.new(cx,y2);d.tr.Visible=true
        else d.tr.Visible=false end

        -- CRIMINAL / CIVILIAN
        if Hub.CrimCivESP then
            local crim = isCriminal(plr)
            local roleCol = crim and C.Red or C.Green
            local roleText = crim and "CRIMINAL" or "CIVILIAN"
            d.role.Text = roleText
            d.role.Color = roleCol
            d.role.Position = Vector2.new(cx, y2 + 2)
            d.role.Visible = true
            for _,k in ipairs({"bTL","bTR","bBL","bBR","bT","bB","bL","bR"}) do
                d[k].Color = roleCol
            end
        else
            d.role.Visible = false
        end

        -- GUN ESP
        local gunOffset = Hub.CrimCivESP and 16 or 2
        if Hub.GunESP then
            local gun = getEquippedGun(ch)
            if gun then
                d.gun.Text = "["..gun.."]"
                d.gun.Color = Color3.fromRGB(255,180,60)
                d.gun.Position = Vector2.new(cx, y2 + gunOffset)
                d.gun.Visible = true
            else
                d.gun.Text = "[Unarmed]"
                d.gun.Color = Color3.fromRGB(150,150,150)
                d.gun.Position = Vector2.new(cx, y2 + gunOffset)
                d.gun.Visible = true
            end
        else d.gun.Visible = false end

        -- MONEY ESP (disabled — game stores money server-side only)
        d.money.Visible = false

        -- SKELETON (depth-anchored with relaxed validation)
        if Hub.SkeletonESP then
            -- Skip skeleton for seated characters (car passengers have warped part positions)
            local tgtHum = ch:FindFirstChildOfClass("Humanoid")
            local tgtSeated = tgtHum and tgtHum.SeatPart
            if tgtSeated then
                for i = 1, #R15Bones do
                    if e.bones[i] then e.bones[i].Visible = false end
                end
            else
            local hrpPos = eHRP.Position
            for i, bone in ipairs(R15Bones) do
                if not e.bones[i] then e.bones[i]=newDraw("Line",{Thickness=1,Color=C.White}) end
                local bp1,bp2 = ch:FindFirstChild(bone[1]), ch:FindFirstChild(bone[2])
                if bp1 and bp2 then
                    local pp1, pp2 = bp1.Position, bp2.Position
                    -- Validate: both parts must be near the character (not at origin or glitched)
                    local d1 = (pp1 - hrpPos).Magnitude
                    local d2ok = (pp2 - hrpPos).Magnitude
                    -- R15 limbs extend up to ~5 studs from HRP; bone pairs up to ~3 studs apart
                    local valid = d1 < 12 and d2ok < 12
                    if valid then valid = (pp1 - pp2).Magnitude < 6 end
                    if valid then
                        local s1,o1 = w2s(pp1)
                        local s2,o2 = w2s(pp2)
                        if o1 and o2 then
                            -- Bone points must stay within the ESP box region (with margin)
                            local margin = h * 0.4
                            local inBox = s1.X > (x1 - margin) and s1.X < (x2 + margin)
                                and s1.Y > (y1 - margin) and s1.Y < (y2 + margin)
                                and s2.X > (x1 - margin) and s2.X < (x2 + margin)
                                and s2.Y > (y1 - margin) and s2.Y < (y2 + margin)
                            if inBox then
                                e.bones[i].From=s1;e.bones[i].To=s2;e.bones[i].Visible=true
                            else e.bones[i].Visible=false end
                        else e.bones[i].Visible=false end
                    else e.bones[i].Visible=false end
                else
                    if e.bones[i] then e.bones[i].Visible=false end
                end
            end
            end -- close else (not seated)
        else
            for _,b in pairs(e.bones) do b.Visible=false end
        end
        until true
    end

    -- Cleanup disconnected
    for plr, e in pairs(ESPCache) do
        if not plr.Parent then
            killDrawings(e.d); for _,b in pairs(e.bones) do pcall(function() b:Remove() end) end
            ESPCache[plr]=nil
        end
    end
end)

LocalPlayer.CharacterRemoving:Connect(clearAllESP)

---------------------------------------------------------------
-- CHAMS
---------------------------------------------------------------
local chamsFolder = Instance.new("Folder"); chamsFolder.Name="CF"..tostring(math.random(100000,999999))
pcall(function() if syn and syn.protect_gui then syn.protect_gui(chamsFolder) end end)
chamsFolder.Parent = CoreGui
local chamsCache = {}

task.spawn(function()
    while task.wait(1) do
        repeat
        if not Hub.Chams then
            for p,hl in pairs(chamsCache) do hl:Destroy(); chamsCache[p]=nil end; break
        end
        local ap = {}
        for _, plr in pairs(Players:GetPlayers()) do
            if plr~=LocalPlayer and plr.Character then
                ap[plr]=true
                if not chamsCache[plr] then
                    local hl=Instance.new("Highlight")
                    hl.FillColor=C.Accent;hl.OutlineColor=C.White
                    hl.FillTransparency=0.65;hl.OutlineTransparency=0.3
                    hl.Adornee=plr.Character;hl.Parent=chamsFolder;chamsCache[plr]=hl
                else chamsCache[plr].Adornee=plr.Character end
            end
        end
        for p,hl in pairs(chamsCache) do if not ap[p] then hl:Destroy();chamsCache[p]=nil end end
        until true
    end
end)

---------------------------------------------------------------
-- LOOT ESP (Drawing API)
---------------------------------------------------------------
local LootESPCache = {}

local function mkLootDraw()
    return {
        name  = newDraw("Text",{Size=13,Center=true,Outline=true,Color=C.White,Font=2}),
        rarity= newDraw("Text",{Size=10,Center=true,Outline=true,Color=C.White,Font=2}),
        price = newDraw("Text",{Size=10,Center=true,Outline=true,Color=Color3.fromRGB(80,255,80),Font=2}),
        icon  = newDraw("Circle",{Thickness=0,Filled=true,Radius=4,Color=C.White,Transparency=0.8}),
        tracer= newDraw("Line",{Thickness=1,Color=Color3.fromRGB(255,220,100)}),
    }
end

local function clearLootESP()
    for _, ld in pairs(LootESPCache) do
        pcall(function() ld.name:Remove() end)
        pcall(function() ld.rarity:Remove() end)
        pcall(function() ld.price:Remove() end)
        pcall(function() ld.icon:Remove() end)
        pcall(function() ld.tracer:Remove() end)
    end
    table.clear(LootESPCache)
end

RunService:BindToRenderStep("HubLootESP", Enum.RenderPriority.Camera.Value - 1, function()
    local hrp = getHRP()
    local vpS = Camera.ViewportSize

    if not Hub.LootESP or not hrp then
        for _, ld in pairs(LootESPCache) do
            ld.name.Visible=false;ld.rarity.Visible=false;ld.price.Visible=false
            ld.icon.Visible=false;ld.tracer.Visible=false
        end
        return
    end

    local lootFolder = Workspace:FindFirstChild("RobRunWorldLoot")
    local cargoFolder = Workspace:FindFirstChild("RobRunCargo")

    local allLoot = {}
    local function collectLoot(folder)
        if not folder then return end
        for _,item in pairs(folder:GetChildren()) do
            if item:IsA("BasePart") or item:IsA("Model") then
                table.insert(allLoot, item)
            elseif item:IsA("Folder") then
                collectLoot(item)
            end
        end
    end
    collectLoot(lootFolder)
    collectLoot(cargoFolder)

    local seen = {}
    for _,item in ipairs(allLoot) do
        repeat
        local root = item:IsA("Model") and (item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")) or item
        if not root then break end

        local dist = (hrp.Position - root.Position).Magnitude
        if dist > Hub.LootESP_MaxDist then
            if LootESPCache[item] then
                local ld = LootESPCache[item]
                ld.name.Visible=false;ld.rarity.Visible=false;ld.price.Visible=false
                ld.icon.Visible=false;ld.tracer.Visible=false
            end
            break
        end

        local sp, onScr = w2s(root.Position)
        if not onScr then
            if LootESPCache[item] then
                local ld = LootESPCache[item]
                ld.name.Visible=false;ld.rarity.Visible=false;ld.price.Visible=false
                ld.icon.Visible=false;ld.tracer.Visible=false
            end
            break
        end

        seen[item] = true
        local ld = LootESPCache[item]
        if not ld then ld = mkLootDraw(); LootESPCache[item] = ld end

        local col, rarName = getRarityColor(item)

        local displayName = item.Name:gsub("_", " ")
        ld.name.Text = displayName.." ["..math.floor(dist).."m]"
        ld.name.Color = col
        ld.name.Position = Vector2.new(sp.X, sp.Y - 10)
        ld.name.Visible = true

        ld.rarity.Text = rarName:upper()
        ld.rarity.Color = col
        ld.rarity.Position = Vector2.new(sp.X, sp.Y + 4)
        ld.rarity.Visible = true

        local pr = getItemPrice(item)
        if pr then
            ld.price.Text = pr
            ld.price.Position = Vector2.new(sp.X, sp.Y + 16)
            ld.price.Visible = true
        else ld.price.Visible = false end

        ld.icon.Position = Vector2.new(sp.X, sp.Y)
        ld.icon.Color = col
        ld.icon.Visible = true

        if Hub.LootESP_Tracer then
            ld.tracer.From = Vector2.new(vpS.X/2, vpS.Y)
            ld.tracer.To = sp
            ld.tracer.Color = col
            ld.tracer.Visible = true
        else ld.tracer.Visible = false end
        until true
    end

    for item, ld in pairs(LootESPCache) do
        if not seen[item] or not item.Parent then
            pcall(function() ld.name:Remove() end)
            pcall(function() ld.rarity:Remove() end)
            pcall(function() ld.price:Remove() end)
            pcall(function() ld.icon:Remove() end)
            pcall(function() ld.tracer:Remove() end)
            LootESPCache[item] = nil
        end
    end
end)

---------------------------------------------------------------
-- VISUALS (Fullbright, Fog, FOV, Third Person)
---------------------------------------------------------------
local origLighting = {}
task.spawn(function()
    task.wait(0.5)
    origLighting.Ambient=Lighting.Ambient; origLighting.Brightness=Lighting.Brightness
    origLighting.FogEnd=Lighting.FogEnd; origLighting.GlobalShadows=Lighting.GlobalShadows
end)

task.spawn(function()
    while task.wait(0.2) do
        if Hub.Fullbright then Lighting.Ambient=Color3.new(1,1,1);Lighting.Brightness=2;Lighting.GlobalShadows=false end
        if Hub.NoFog then Lighting.FogEnd=1e6 end
        if Hub.FOVChanger then Camera.FieldOfView=Hub.FOVValue end
        if Hub.ThirdPerson then
            LocalPlayer.CameraMaxZoomDistance=Hub.TPDistance
            LocalPlayer.CameraMinZoomDistance=Hub.TPDistance
        end
    end
end)

---------------------------------------------------------------
-- MISC
---------------------------------------------------------------
local VirtualUser = game:GetService("VirtualUser")
LocalPlayer.Idled:Connect(function()
    if Hub.AntiAFK then VirtualUser:CaptureController();VirtualUser:ClickButton2(Vector2.new()) end
end)

task.spawn(function()
    while task.wait(0.5) do
        if Hub.CarSpeed then
            local hum=getHumanoid()
            if hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
                hum.SeatPart.MaxSpeed=Hub.CarSpeedValue;hum.SeatPart.Torque=Hub.CarSpeedValue*2
            end
        end
    end
end)

---------------------------------------------------------------
-- AUTO-LOOT
---------------------------------------------------------------
task.spawn(function()
    while task.wait(0.5) do
        repeat
        if Hub.AutoLoot then
            local hrp = getHRP(); if not hrp then break end
            local drops = Workspace:FindFirstChild("RobRunDrops") or Workspace:FindFirstChild("Drops")
            if drops then
                for _,item in pairs(drops:GetChildren()) do
                    if item:IsA("BasePart") and (hrp.Position-item.Position).Magnitude < 400 then
                        for _,desc in pairs(item:GetDescendants()) do
                            if desc:IsA("ProximityPrompt") then
                                pcall(function() fireproximityprompt(desc) end)
                            end
                        end
                    end
                end
            end
        end
        until true
    end
end)

---------------------------------------------------------------
-- AUTO-ROB
---------------------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        repeat
        if Hub.AutoRob then
            local hrp = getHRP(); if not hrp then break end
            local stores = Workspace:FindFirstChild("RobRunStores") or Workspace:FindFirstChild("Stores")
            if stores then
                for _,s in pairs(stores:GetDescendants()) do
                    if s:IsA("ProximityPrompt") and s.Parent and s.Parent:IsA("BasePart") then
                        if (hrp.Position-s.Parent.Position).Magnitude < 15 then
                            pcall(function() fireproximityprompt(s) end)
                        end
                    end
                end
            end
        end
        until true
    end
end)

---------------------------------------------------------------
-- NOTIFICATION
---------------------------------------------------------------
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Steal & Run Hub",
        Text = "v12.0 Kovarite loaded!",
        Duration = 4,
    })
end)

---------------------------------------------------------------
-- UNLOAD
---------------------------------------------------------------
local unloadKey = "_hub_"..tostring(math.random(100000,999999))
_G[unloadKey] = true
_G.HubUnload = function()
    pcall(function() clearAllESP() end)
    pcall(function() clearLootESP() end)
    pcall(function() RunService:UnbindFromRenderStep("HubLootESP") end)
    pcall(function() for p,hl in pairs(chamsCache) do hl:Destroy() end; table.clear(chamsCache) end)
    pcall(function() chamsFolder:Destroy() end)
    pcall(function() fovCircle:Remove() end)
    pcall(function() RunService:UnbindFromRenderStep("HubAimbot") end)
    pcall(function() RunService:UnbindFromRenderStep("HubESP") end)
    pcall(function() Camera.FieldOfView=70;Camera.CameraType=Enum.CameraType.Custom end)
    pcall(function() LocalPlayer.CameraMaxZoomDistance=128;LocalPlayer.CameraMinZoomDistance=0.5 end)
    pcall(function()
        if origLighting.Ambient then Lighting.Ambient=origLighting.Ambient end
        if origLighting.Brightness then Lighting.Brightness=origLighting.Brightness end
        if origLighting.FogEnd then Lighting.FogEnd=origLighting.FogEnd end
        if origLighting.GlobalShadows~=nil then Lighting.GlobalShadows=origLighting.GlobalShadows end
    end)
    pcall(function() Library:Unload() end)
    _G.HubUnload = nil
    pcall(function() StarterGui:SetCore("SendNotification",{Title="Hub",Text="Unloaded.",Duration=3}) end)
end
