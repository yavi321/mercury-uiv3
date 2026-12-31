--[[
    ╔═══════════════════════════════════════════════════╗
    ║   STEAL & RUN HUB v11.0 — Kovarite Edition       ║
    ║   AC Bypass v2.0 | ESP Full Lock | Aimbot 2-Phase ║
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
-- ANTI-CHEAT BYPASS v2.0 (from recon dump)
---------------------------------------------------------------
-- Block kicks
pcall(function()
    local oldKick = Instance.new("RemoteEvent").FireServer
    hookfunction(LocalPlayer.Kick, newcclosure(function() return end))
end)

-- Identify AC remotes from recon
local combatFolder = ReplicatedStorage:FindFirstChild("RobRunCombat")
local gameFolder   = ReplicatedStorage:FindFirstChild("RobRunGame")
local permFolder   = ReplicatedStorage:FindFirstChild("RobRunPermRemotes")

local acRemotes = {}
if combatFolder then
    local pulse = combatFolder:FindFirstChild("Pulse")
    if pulse then acRemotes[pulse] = "Pulse" end
end
if gameFolder then
    local ban = gameFolder:FindFirstChild("BanFeed")
    if ban then acRemotes[ban] = "BanFeed" end
    local state = gameFolder:FindFirstChild("State")
    if state then acRemotes[state] = "State" end
end
if permFolder then
    local report = permFolder:FindFirstChild("Report")
    if report then acRemotes[report] = "Report" end
    local hello = permFolder:FindFirstChild("Hello")
    if hello then acRemotes[hello] = "Hello" end
    local auth = permFolder:FindFirstChild("GetAuthority")
    if auth then acRemotes[auth] = "GetAuthority" end
end

-- Neutralize detection scripts
local function neutralizeDetectors()
    local detectorNames = {
        "RobRunPermClient","RobRunTribunal","RobRunPulse",
        "RobRunFil","RobRunErrorWatch","RobRunBanFeedClient",
        "RobRunSteady","RobRunTroll"
    }
    local function scanContainer(container)
        if not container then return end
        for _,child in pairs(container:GetDescendants()) do
            if child:IsA("LocalScript") then
                for _,name in ipairs(detectorNames) do
                    if child.Name == name or child.Name:find(name) then
                        pcall(function() child.Disabled = true end)
                    end
                end
            end
        end
    end
    scanContainer(LocalPlayer:FindFirstChild("PlayerScripts"))
    scanContainer(LocalPlayer:FindFirstChild("PlayerGui"))
    scanContainer(ReplicatedStorage)
end
neutralizeDetectors()

-- Hook __namecall to block AC remotes + redirect shots for silent aim
local Hub -- forward declaration, defined below
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local method = getnamecallmethod()

    if method == "FireServer" or method == "InvokeServer" then
        -- Block AC reporting remotes
        if acRemotes[self] then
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

-- Heartbeat spoofer: re-block anything that re-enables
task.spawn(function()
    while task.wait(5) do
        neutralizeDetectors()
        -- Re-block any new AC remotes
        if permFolder then
            for _,child in pairs(permFolder:GetChildren()) do
                if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                    acRemotes[child] = child.Name
                end
            end
        end
    end
end)

-- Suppress warn() to prevent AC console scanning
pcall(function()
    local oldWarn = warn
    warn = newcclosure(function(...)
        local msg = tostring(select(1,...) or "")
        if msg:find("cheat") or msg:find("ban") or msg:find("kick") or msg:find("detect")
           or msg:find("exploit") or msg:find("hack") or msg:find("violation")
           or msg:find("tribunal") or msg:find("pulse") or msg:find("report") then
            return
        end
        return oldWarn(...)
    end)
end)

-- Watch for new detection scripts
pcall(function()
    game.DescendantAdded:Connect(function(desc)
        if desc:IsA("LocalScript") then
            local nm = desc.Name
            if nm:find("RobRun") and (nm:find("Perm") or nm:find("Tribunal") or nm:find("Pulse")
               or nm:find("Fil") or nm:find("Error") or nm:find("BanFeed") or nm:find("Steady") or nm:find("Troll")) then
                task.wait(0.1)
                pcall(function() desc.Disabled = true end)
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
    Footer = "v11.0 | Kovarite",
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

ScriptBox:AddLabel("Steal & Run Hub v11.0")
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

RunService:BindToRenderStep("HubESP", Enum.RenderPriority.Camera.Value + 2, function()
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

        -- DEPTH-ANCHORED BOX: project 2 points on the character's vertical center column
        -- This keeps the box perfectly locked to the player regardless of camera angle
        local rootPos = eHRP.Position
        local topWorld = rootPos + Vector3.new(0, 2.8, 0)   -- top of head above HRP
        local botWorld = rootPos - Vector3.new(0, 3.0, 0)   -- bottom of feet below HRP

        local topRaw, topOn = Camera:WorldToViewportPoint(topWorld)
        local botRaw, botOn = Camera:WorldToViewportPoint(botWorld)
        local ctrRaw, ctrOn = Camera:WorldToViewportPoint(rootPos)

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

        -- Both top and bottom must be on screen for box; use center X for stability
        local cx = ctrRaw.X
        local y1, y2

        if topOn and botOn then
            y1 = topRaw.Y
            y2 = botRaw.Y
        else
            -- Fallback: calculate from depth using pixels-per-stud
            local aboveRaw = Camera:WorldToViewportPoint(rootPos + Vector3.new(0, 1, 0))
            local pps = math.abs(aboveRaw.Y - ctrRaw.Y)
            if pps < 1 then pps = 1 end
            y1 = ctrRaw.Y - pps * 2.8
            y2 = ctrRaw.Y + pps * 3.0
        end

        if y2 <= y1 then y2 = y1 + 40 end
        local h = y2 - y1
        local w = h * 0.5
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
        Text = "v11.0 Kovarite loaded!",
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
