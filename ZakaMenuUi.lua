--[[
    ZAKA PURE UI v6.2 - ANTI-HIDE / ANTI-DESTROY / ANTI-TAMPER MENU + FULL FEATURES
]]

local function SafeRun(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, err = pcall(fn, ...)
    if not ok then
        warn("[Zaka v6.2 SafeRun]: " .. tostring(err))
    end
    return ok
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5))

local function RandId(len)
    len = len or 14
    local pool = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local out = table.create(len)
    for i = 1, len do
        out[i] = string.sub(pool, math.random(1, #pool), math.random(1, #pool))
    end
    return table.concat(out)
end

local SESSION_KEY = "_ZKV62_" .. RandId(10)

--==============================================================================--
--                            CẤU HÌNH HỆ THỐNG (SETTINGS)                       --
--==============================================================================--
local Settings = {
    Aimbot = false,
    AimbotFOV = 160,
    AimbotSmooth = 0.64,
    AimbotHeadOffset = 0.10,
    AimbotAutoSwitch = true,
    GunMobAimbot = false,
    GunMobFOV = 230,
    SilentAim = false,
    AutoClicker = false,
    ClickDelay = 0.04,
    TargetStrafe = false,
    StrafeDistance = 12,
    StrafeSpeed = 8,
    KillAura = false,
    KillAuraRadius = 20,
    ClosestEnemyRadar = false,
    RadarRange = 140,

    HitboxHead = false,
    HeadSize = 15,
    HitboxTorso = false,
    TorsoSize = Vector3.new(4, 6, 4),
    HitboxWeapon = false,
    WeaponSize = 5,
    HitboxTransparent = 0.5,
    HitboxLimb = false,
    LimbSize = 4,

    ESP = false,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
    ESPMaxDist = 3500,
    Chams = false,
    ChamsColor = Color3.fromRGB(0, 215, 255),
    CustomCrosshair = false,
    CrosshairSize = 12,
    DashTrailEffect = true,
    SmartAuraPulse = true,
    Fullbright = false,
    FOVChanger = false,
    FOVValue = 90,
    SmartCrowdFPS = false,
    CrowdThreshold = 14,
    ReactiveGlassColor = true,
    RainbowGlass = false,
    GlassBreathing = true,

    Speed = false,
    SpeedValue = 36,
    AutoSprint = false,
    Fly = false,
    FlySpeed = 66,
    FlySmooth = 28,
    WallPullTP = false,
    WallPullDepth = 5.5,
    AntiApproachFling = false,
    ApproachRadius = 11,
    ApproachFlingPower = 180,
    Noclip = false,
    InfiniteJump = false,
    SpinBot = false,
    SpinSpeed = 45,
    SpiderClimb = false,
    SpiderSpeed = 34,
    WaterWalk = false,
    AirPlatform = false,
    Bhop = false,
    HighJump = false,
    JumpPower = 100,

    SoulMode = false,
    SoulSpeed = 72,
    SoulSensitivity = 0.32,
    SoulReturnToSoul = true,
    SoulVFXEnabled = true,
    BringPlayer = false,
    BringPlayerDist = 5,
    TouchTP = false,

    DashButtonEnabled = false,
    DashDistance = 24,
    DashCooldown = 0.35,
    DashSafeVoid = true,
    DashLockView = true,
    DodgeButtonEnabled = false,
    DodgeDistance = 14,
    SoulButtonEnabled = false,
    FlyButtonEnabled = false,
    SpeedButtonEnabled = false,
    NoclipButtonEnabled = false,
    AimbotButtonEnabled = false,
    EspButtonEnabled = false,
    UndergroundHideButtonEnabled = false,

    BringNPC = false,
    BringNPCDist = 5,
    BringMod = false,
    BringModDist = 6,
    GravityMod = false,
    GravityValue = 196.2,
    AutoCollectItems = false,
    InstantInteract = false,
    ClockTimeValue = 14,

    DoorsFullbright = false,
    DoorsUndergroundHide = false,
    DoorsUndergroundDepth = 16,
    DoorsDangerRadius = 58,
    DoorsGunAimbot = false,

    ChatSpammer = false,
    SpamMessage = "A rá a rá - Zaka v6.2",
    SpamDelay = 2,
    Invisible = false,
    FlingMe = false,
    FlingSpinPower = 1100,
    FlingAura = false,
    FlingAuraRadius = 14,
    FakeLag = false,
    HeadlessMode = false,

    SmartLowHpAlert = true,
    LowHpThreshold = 25,
    SmartProximityAlert = true,

    -- Anti Menu Settings
    AntiMenuHide = true,
    AntiMenuDestroy = true,
    AntiMenuLockTopOrder = true,
}

--==============================================================================--
--          HỆ THỐNG MOUNT ĐA TẦNG + ANTI-HIDE / ANTI-DESTROY CHO MENU        --
--==============================================================================--
local T_LIQUID_OPEN  = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_LIQUID_CLOSE = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSION      = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING       = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_PILL         = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function GetCandidateParents()
    local list = {}
    SafeRun(function()
        if type(gethui) == "function" then
            local g = gethui()
            if typeof(g) == "Instance" then table.insert(list, g) end
        end
    end)
    if PlayerGui and typeof(PlayerGui) == "Instance" then
        table.insert(list, PlayerGui)
    end
    SafeRun(function()
        if typeof(CoreGui) == "Instance" then
            table.insert(list, CoreGui)
        end
    end)
    return list
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandId(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 2147483647
ScreenGui.Enabled = true
ScreenGui:SetAttribute("_ZK_V62_UI_", true)
ScreenGui:SetAttribute("_ZK_SID_", SESSION_KEY)

local function CleanupOldMenus()
    for _, root in ipairs(GetCandidateParents()) do
        SafeRun(function()
            for _, child in ipairs(root:GetChildren()) do
                if child:IsA("ScreenGui") and child ~= ScreenGui then
                    if child:GetAttribute("_ZK_V6_UI_") or child:GetAttribute("_ZK_V61_UI_") or child:GetAttribute("_ZK_V62_UI_") or child:GetAttribute("_ZK_STEALTH_UI_") or child.Name == "ZakaPureUI" then
                        pcall(function() child:Destroy() end)
                    end
                end
            end
        end)
    end
end
CleanupOldMenus()

local function MountScreenGuiNow()
    if not ScreenGui or not ScreenGui.Parent and ScreenGui == nil then return false end
    for _, parentTarget in ipairs(GetCandidateParents()) do
        local ok = pcall(function()
            ScreenGui.Parent = parentTarget
        end)
        if ok and ScreenGui.Parent == parentTarget then
            ScreenGui.Enabled = true
            if Settings.AntiMenuLockTopOrder then
                ScreenGui.DisplayOrder = 2147483647
            end
            return true
        end
    end
    return false
end

MountScreenGuiNow()

local GlassAccents = {}

local function DecorateTransparentGlass(target, radiusPx, strokePx, bgAlpha)
    target.Name = RandId(12)
    target.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
    local baseAlpha = bgAlpha or 0.42
    target.BackgroundTransparency = baseAlpha
    target.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandId(10)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = target

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandId(10)
    stroke.Thickness = strokePx or 1.35
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.20
    stroke.Parent = target

    local grad = Instance.new("UIGradient")
    grad.Name = RandId(10)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(115, 225, 255)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(195, 150, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    grad.Rotation = 35
    grad.Parent = stroke

    table.insert(GlassAccents, grad)

    local sheen = Instance.new("Frame")
    sheen.Name = RandId(10)
    sheen.Size = UDim2.new(0.26, 0, 2.2, 0)
    sheen.Position = UDim2.new(-0.45, 0, -0.6, 0)
    sheen.Rotation = 24
    sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sheen.BackgroundTransparency = 0.88
    sheen.BorderSizePixel = 0
    sheen.ZIndex = (target.ZIndex or 2) + 1
    sheen.Parent = target

    local sheenGrad = Instance.new("UIGradient")
    sheenGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 1)
    })
    sheenGrad.Parent = sheen

    task.spawn(function()
        local pos = -0.45
        local hue = 0
        local breathPhase = math.random() * math.pi * 2
        while target and target.Parent and ScreenGui and ScreenGui.Parent do
            SafeRun(function()
                if Settings.RainbowGlass then
                    hue = (hue + 0.008) % 1
                    local rc = Color3.fromHSV(hue, 0.72, 1)
                    grad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(0.5, rc),
                        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
                    })
                end
                if Settings.GlassBreathing then
                    breathPhase = breathPhase + 0.045
                    target.BackgroundTransparency = math.clamp(baseAlpha + math.sin(breathPhase) * 0.035, 0.18, 0.78)
                end
                grad.Rotation = (grad.Rotation + 1.5) % 360
                pos = pos + 0.014
                if pos > 1.4 then pos = -0.45 end
                sheen.Position = UDim2.new(pos, 0, -0.6, 0)
            end)
            task.wait(0.035)
        end
    end)

    return corner, stroke
end

--==============================================================================--
--                  KHUNG DYNAMIC ISLAND NHỎ GỌN + KÉO THẢ TOÀN MENU          --
--==============================================================================--
local ISLAND_W, ISLAND_H = 148, 36
local ALERT_W, ALERT_H = 276, 44
local EXPAND_W, EXPAND_H = 454, 382
local TOP_OFFSET = 14

local isExpanded = true
local isMorphing = false
local activeSurface = "MAIN"
local manualUnloadRequested = false

local IslandShell = Instance.new("Frame")
IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
IslandShell.AnchorPoint = Vector2.new(0.5, 0)
IslandShell.Active = true
IslandShell.Visible = true
IslandShell.ClipsDescendants = true
IslandShell.ZIndex = 20
IslandShell.Parent = ScreenGui

local ShellScale = Instance.new("UIScale")
ShellScale.Scale = 1
ShellScale.Parent = IslandShell

local ShellCorner, ShellStroke = DecorateTransparentGlass(IslandShell, 28, 1.5, 0.36)

local shellDragActive = false
local shellDragMoved = false
local shellDragStartPos = nil
local shellDragStartOffset = nil

local function BeginShellDrag(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        shellDragActive = true
        shellDragMoved = false
        shellDragStartPos = inp.Position
        shellDragStartOffset = Vector2.new(IslandShell.Position.X.Offset, IslandShell.Position.Y.Offset)
    end
end

UserInputService.InputChanged:Connect(function(inp)
    if shellDragActive and shellDragStartPos and shellDragStartOffset then
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - shellDragStartPos
            if delta.Magnitude > 6 then
                shellDragMoved = true
            end
            if shellDragMoved then
                local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                local halfW = IslandShell.AbsoluteSize.X * 0.5
                local minX = -vp.X * 0.5 + halfW + 6
                local maxX = vp.X * 0.5 - halfW - 6
                local nx = math.clamp(shellDragStartOffset.X + delta.X, minX, math.max(minX, maxX))
                local ny = math.clamp(shellDragStartOffset.Y + delta.Y, 6, math.max(6, vp.Y - IslandShell.AbsoluteSize.Y - 6))
                IslandShell.Position = UDim2.new(0.5, nx, 0, ny)
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        shellDragActive = false
        shellDragStartPos = nil
        shellDragStartOffset = nil
    end
end)

local WaveLayer = Instance.new("TextButton")
WaveLayer.Name = RandId(10)
WaveLayer.Size = UDim2.new(1, 0, 1, 0)
WaveLayer.BackgroundTransparency = 1
WaveLayer.Text = ""
WaveLayer.AutoButtonColor = false
WaveLayer.Active = true
WaveLayer.Visible = false
WaveLayer.ZIndex = 26
WaveLayer.Parent = IslandShell

local TensionRing = Instance.new("Frame")
TensionRing.Name = RandId(10)
TensionRing.Size = UDim2.new(0, 20, 0, 20)
TensionRing.Position = UDim2.new(0.5, 0, 0.5, 0)
TensionRing.AnchorPoint = Vector2.new(0.5, 0.5)
TensionRing.BackgroundTransparency = 1
TensionRing.ZIndex = 27
TensionRing.Parent = WaveLayer
Instance.new("UICorner", TensionRing).CornerRadius = UDim.new(1, 0)

local TensionStroke = Instance.new("UIStroke")
TensionStroke.Color = Color3.fromRGB(130, 225, 255)
TensionStroke.Thickness = 1.5
TensionStroke.Transparency = 0.2
TensionStroke.Parent = TensionRing

local bars = {}
local BAR_COUNT = 7
local BAR_GAP = 6.2
local spanPx = (BAR_COUNT - 1) * BAR_GAP + 3
for idx = 1, BAR_COUNT do
    local b = Instance.new("Frame")
    b.Name = RandId(8)
    b.Size = UDim2.new(0, 3, 0, 6)
    b.Position = UDim2.new(0.5, -spanPx / 2 + (idx - 1) * BAR_GAP + 1.5, 0.5, 0)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.BackgroundColor3 = Color3.fromRGB(140, 225, 255)
    b.BorderSizePixel = 0
    b.ZIndex = 28
    b.Parent = WaveLayer
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    table.insert(bars, b)
end

local AlertLayer = Instance.new("TextButton")
AlertLayer.Name = RandId(10)
AlertLayer.Size = UDim2.new(1, -18, 1, -8)
AlertLayer.Position = UDim2.new(0.5, 0, 0.5, 0)
AlertLayer.AnchorPoint = Vector2.new(0.5, 0.5)
AlertLayer.BackgroundTransparency = 1
AlertLayer.Text = ""
AlertLayer.AutoButtonColor = false
AlertLayer.Active = true
AlertLayer.Visible = false
AlertLayer.ZIndex = 29
AlertLayer.Parent = IslandShell

local StatusDot = Instance.new("Frame")
StatusDot.Name = RandId(8)
StatusDot.Size = UDim2.new(0, 9, 0, 9)
StatusDot.Position = UDim2.new(0, 6, 0.5, 0)
StatusDot.AnchorPoint = Vector2.new(0, 0.5)
StatusDot.BackgroundColor3 = Color3.fromRGB(115, 225, 255)
StatusDot.BorderSizePixel = 0
StatusDot.ZIndex = 30
StatusDot.Parent = AlertLayer
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local AlertCaption = Instance.new("TextLabel")
AlertCaption.Name = RandId(10)
AlertCaption.Size = UDim2.new(1, -22, 0.58, 0)
AlertCaption.Position = UDim2.new(0, 20, 0, 1)
AlertCaption.BackgroundTransparency = 1
AlertCaption.Text = ""
AlertCaption.Font = Enum.Font.GothamBold
AlertCaption.TextSize = 10.5
AlertCaption.TextColor3 = Color3.fromRGB(248, 252, 255)
AlertCaption.TextXAlignment = Enum.TextXAlignment.Left
AlertCaption.TextTruncate = Enum.TextTruncate.AtEnd
AlertCaption.ZIndex = 30
AlertCaption.Parent = AlertLayer

local ProgressBg = Instance.new("Frame")
ProgressBg.Name = RandId(10)
ProgressBg.Size = UDim2.new(1, -24, 0, 4)
ProgressBg.Position = UDim2.new(0, 20, 1, -7)
ProgressBg.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
ProgressBg.BackgroundTransparency = 0.35
ProgressBg.BorderSizePixel = 0
ProgressBg.Visible = false
ProgressBg.ZIndex = 30
ProgressBg.Parent = AlertLayer
Instance.new("UICorner", ProgressBg).CornerRadius = UDim.new(1, 0)

local ProgressFill = Instance.new("Frame")
ProgressFill.Name = RandId(10)
ProgressFill.Size = UDim2.new(1, 0, 1, 0)
ProgressFill.BackgroundColor3 = Color3.fromRGB(85, 235, 155)
ProgressFill.BorderSizePixel = 0
ProgressFill.ZIndex = 31
ProgressFill.Parent = ProgressBg
Instance.new("UICorner", ProgressFill).CornerRadius = UDim.new(1, 0)

local currentBannerType = nil
local bannerExpireAt = 0
local respawnEndClock = 0
local respawnTotalSec = 5
local lastDeathClock = nil
local measuredRespawnSec = nil
local lowHpWarned = false

local function SetReactiveTint(col)
    if not Settings.ReactiveGlassColor or Settings.RainbowGlass then return end
    for _, g in ipairs(GlassAccents) do
        pcall(function()
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.45, col),
                ColorSequenceKeypoint.new(0.8, Color3.fromRGB(195, 150, 255)),
                ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
            })
        end)
    end
end

local function ShowSmartBanner(kind, text, holdSec, ratio, dotCol)
    if isExpanded then return end
    local prio = {respawn = 4, kill = 3, hp = 2, alert = 1}
    if currentBannerType == "respawn" and kind ~= "respawn" and os.clock() < respawnEndClock then
        return
    end
    if (prio[kind] or 1) < (prio[currentBannerType] or 0) and os.clock() < bannerExpireAt then
        return
    end

    currentBannerType = kind
    bannerExpireAt = os.clock() + (holdSec or 2.2)
    AlertCaption.Text = tostring(text or "")
    local c = dotCol or Color3.fromRGB(115, 225, 255)
    StatusDot.BackgroundColor3 = c
    SetReactiveTint(c)

    TweenService:Create(StatusDot, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 11, 0, 11)
    }):Play()
    task.delay(0.24, function()
        if StatusDot and StatusDot.Parent then
            TweenService:Create(StatusDot, TweenInfo.new(0.2), {Size = UDim2.new(0, 9, 0, 9)}):Play()
        end
    end)

    if (kind == "hp" or kind == "respawn") and type(ratio) == "number" then
        local r = math.clamp(ratio, 0, 1)
        ProgressBg.Visible = true
        TweenService:Create(ProgressFill, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
            Size = UDim2.new(r, 0, 1, 0),
            BackgroundColor3 = kind == "respawn" and Color3.fromRGB(125, 195, 255)
                or (r < 0.35 and Color3.fromRGB(255, 85, 95) or (r < 0.65 and Color3.fromRGB(255, 195, 75) or Color3.fromRGB(85, 235, 155)))
        }):Play()
    else
        ProgressBg.Visible = false
    end

    WaveLayer.Visible = false
    AlertLayer.Visible = true
    TweenService:Create(IslandShell, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, ALERT_W, 0, ALERT_H)
    }):Play()
end

local function EstimateRespawnSeconds()
    if measuredRespawnSec and measuredRespawnSec >= 1 and measuredRespawnSec <= 60 then
        return measuredRespawnSec
    end
    local ok, rt = pcall(function() return Players.RespawnTime end)
    if ok and type(rt) == "number" and rt > 0 then
        return math.clamp(rt, 1.5, 45)
    end
    return 5
end

local function BeginDeathCountdown()
    lastDeathClock = os.clock()
    local total = EstimateRespawnSeconds()
    respawnTotalSec = total
    respawnEndClock = os.clock() + total
    ShowSmartBanner("respawn", string.format("Bị hạ • Hồi sinh sau %.1fs", total), total + 0.5, 1, Color3.fromRGB(255, 95, 110))
end

local SetSoulMode, SetFly, SetSpeed, SetNoclip
local SyncAllFloatingButtonStates
local BodyHost

-- Anti-Hide / Anti-Destroy / Anti-Tamper Loop
ScreenGui.AncestryChanged:Connect(function(_, parent)
    if manualUnloadRequested then return end
    if Settings.AntiMenuDestroy and not parent then
        task.defer(MountScreenGuiNow)
    end
end)

task.spawn(function()
    while not manualUnloadRequested do
        SafeRun(function()
            if Settings.AntiMenuDestroy and (not ScreenGui or not ScreenGui.Parent) then
                MountScreenGuiNow()
            end
            if Settings.AntiMenuHide and ScreenGui and ScreenGui.Parent then
                if not ScreenGui.Enabled then
                    ScreenGui.Enabled = true
                end
                if Settings.AntiMenuLockTopOrder and ScreenGui.DisplayOrder ~= 2147483647 then
                    ScreenGui.DisplayOrder = 2147483647
                end
                if IslandShell and IslandShell.Parent then
                    if not IslandShell.Visible then
                        IslandShell.Visible = true
                    end
                    if isExpanded and not isMorphing then
                        if BodyHost and not BodyHost.Visible then
                            BodyHost.Visible = true
                        end
                        if IslandShell.Size.X.Offset < 200 then
                            IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
                        end
                    end
                end
            end
        end)
        task.wait(0.35)
    end
end)

local function HookCharacterEvents(char)
    if not char then return end
    lowHpWarned = false
    if lastDeathClock then
        local diff = os.clock() - lastDeathClock
        if diff >= 1 and diff <= 45 then
            measuredRespawnSec = diff
        end
        lastDeathClock = nil
    end
    respawnEndClock = 0
    if currentBannerType == "respawn" then
        currentBannerType = nil
        bannerExpireAt = 0
    end

    if Settings.SoulMode then
        task.defer(function()
            if SetSoulMode then SetSoulMode(false) end
        end)
    end
    if Settings.Fly then
        task.defer(function()
            if SetFly then SetFly(true) end
        end)
    end

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    if not hum then return end

    local prevHp = hum.Health
    local diedOnce = false

    local function OnDead()
        if diedOnce then return end
        diedOnce = true
        BeginDeathCountdown()
    end

    hum.Died:Connect(OnDead)
    hum.HealthChanged:Connect(function(newHp)
        if newHp <= 0 then
            OnDead()
            return
        end
        if newHp < prevHp and hum.MaxHealth > 0 then
            local pct = math.clamp(math.floor((newHp / hum.MaxHealth) * 100 + 0.5), 0, 100)
            if Settings.SmartLowHpAlert and pct <= Settings.LowHpThreshold and not lowHpWarned then
                lowHpWarned = true
                ShowSmartBanner("hp", string.format("⚠ Máu nguy kịch: %d%% HP!", pct), 2.4, newHp / hum.MaxHealth, Color3.fromRGB(255, 75, 95))
            else
                ShowSmartBanner("hp", string.format("Mất máu • Còn %d%% HP", pct), 1.8, newHp / hum.MaxHealth, Color3.fromRGB(255, 105, 115))
            end
        end
        prevHp = newHp
    end)
end

if LocalPlayer and LocalPlayer.Character then task.spawn(HookCharacterEvents, LocalPlayer.Character) end
if LocalPlayer then
    LocalPlayer.CharacterAdded:Connect(function(c) task.spawn(HookCharacterEvents, c) end)
end

local trackedTargets = {}
local function RegisterKillWatch(model)
    if not model or model == (LocalPlayer and LocalPlayer.Character) or trackedTargets[model] then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    trackedTargets[model] = {hum = hum, lastHp = hum.Health, counted = false}

    hum.HealthChanged:Connect(function(hp)
        local rec = trackedTargets[model]
        if not rec or rec.counted then return end
        if rec.lastHp > 0 and hp <= 0 then
            local myRoot = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local tRoot = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
            local dist = (myRoot and tRoot) and (myRoot.Position - tRoot.Position).Magnitude or 999
            if dist <= 120 then
                rec.counted = true
                local labelName = Players:GetPlayerFromCharacter(model) and Players:GetPlayerFromCharacter(model).DisplayName or model.Name
                ShowSmartBanner("kill", "A rá a rá! Hạ gục " .. tostring(labelName), 2.6, nil, Color3.fromRGB(95, 240, 165))
            end
        end
        rec.lastHp = hp
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        if plr.Character then RegisterKillWatch(plr.Character) end
        plr.CharacterAdded:Connect(RegisterKillWatch)
    end
end
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(RegisterKillWatch)
end)

local wavePhase = 0
local ripplePhase = 0
RunService.Heartbeat:Connect(function(dt)
    if manualUnloadRequested or not IslandShell or not IslandShell.Parent or not ScreenGui or not ScreenGui.Parent then return end
    SafeRun(function()
        wavePhase = wavePhase + dt * 9.5
        ripplePhase = (ripplePhase + dt * 1.45) % 1

        if isExpanded then
            WaveLayer.Visible = false
            AlertLayer.Visible = false
            return
        end

        if currentBannerType == "respawn" and os.clock() < respawnEndClock then
            local rem = math.max(0, respawnEndClock - os.clock())
            AlertCaption.Text = string.format("Bị hạ • Hồi sinh sau %.1fs", rem)
            ProgressBg.Visible = true
            ProgressFill.Size = UDim2.new(math.clamp(rem / math.max(0.1, respawnTotalSec), 0, 1), 0, 1, 0)
            AlertLayer.Visible = true
            WaveLayer.Visible = false
            return
        end

        if AlertLayer.Visible and os.clock() >= bannerExpireAt then
            currentBannerType = nil
            AlertLayer.Visible = false
            WaveLayer.Visible = true
            SetReactiveTint(Color3.fromRGB(115, 225, 255))
            TweenService:Create(IslandShell, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
                Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H)
            }):Play()
        elseif not AlertLayer.Visible then
            WaveLayer.Visible = true
        end

        if WaveLayer.Visible then
            for i, bar in ipairs(bars) do
                local d = math.abs(i - (BAR_COUNT + 1) / 2)
                local env = 1 - d * 0.15
                local amp = math.abs(math.sin(wavePhase + i * 0.9)) * env
                bar.Size = UDim2.new(0, 3, 0, 4 + amp * 15)
                bar.BackgroundColor3 = Color3.fromRGB(math.floor(110 + amp * 125), math.floor(195 + amp * 55), 255)
            end
            local sc = 0.65 + ripplePhase * 1.45
            TensionRing.Size = UDim2.new(0, 18 * sc, 0, 18 * sc)
            TensionStroke.Transparency = 0.12 + ripplePhase * 0.88
        end
    end)
end)

--==============================================================================--
--       HIỆU ỨNG XUẤT HỒN / NHẬP HỒN + FLY 360° + SPEED + KÉO XUYÊN TƯỜNG     --
--==============================================================================--
local NoclipConn, SpeedConn, FlyConn, SoulConn, TouchTPConn, AutoClickConn, SpamConn, StrafeConn, WaterConn, SpiderConn, BringNPCConn, BringModConn, BringPlayerConn, RadarConn, WallPullConn, FlingNearConn, FlingAuraConn, AirPlatConn
local BodyGyro, BodyVelocity
local SoulBodyAnchor = nil
local SoulBodyCFrame = nil
local SoulYaw = 0
local SoulPitch = -0.15
local SoulPos = Vector3.zero
local SoulDragInput = nil
local SoulLastDragPos = nil
local lastSoulPulseClock = 0
local ESPObjects = {}
local ChamsObjects = {}
local OriginalAmbient = Lighting.Ambient
local OriginalOutdoorAmbient = Lighting.OutdoorAmbient
local OriginalBrightness = Lighting.Brightness
local OriginalFogEnd = Lighting.FogEnd
local OriginalGravity = Workspace.Gravity

local function SpawnSoulRingVFX(worldPos, color3, startRadius, endRadius, duration)
    if not Settings.SoulVFXEnabled then return end
    SafeRun(function()
        local ring = Instance.new("Part")
        ring.Name = RandId(10)
        ring.Shape = Enum.PartType.Ball
        ring.Material = Enum.Material.Neon
        ring.Color = color3 or Color3.fromRGB(125, 225, 255)
        ring.Transparency = 0.25
        ring.CanCollide = false
        ring.Anchored = true
        ring.Size = Vector3.new(startRadius or 1.2, startRadius or 1.2, startRadius or 1.2)
        ring.CFrame = CFrame.new(worldPos)
        ring.Parent = Workspace

        local tw = TweenService:Create(ring, TweenInfo.new(duration or 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = Vector3.new(endRadius or 12, endRadius or 12, endRadius or 12),
            Transparency = 1
        })
        tw:Play()
        tw.Completed:Connect(function()
            pcall(function() ring:Destroy() end)
        end)
    end)
end

UserInputService.InputBegan:Connect(function(inp, gp)
    if not Settings.SoulMode or gp then return end
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        SoulDragInput = inp
        SoulLastDragPos = inp.Position
    end
end)

UserInputService.InputChanged:Connect(function(inp)
    if not Settings.SoulMode or inp ~= SoulDragInput or not SoulLastDragPos then return end
    if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
        local dx = inp.Position.X - SoulLastDragPos.X
        local dy = inp.Position.Y - SoulLastDragPos.Y
        SoulLastDragPos = inp.Position
        SoulYaw = SoulYaw - dx * Settings.SoulSensitivity * 0.015
        SoulPitch = math.clamp(SoulPitch - dy * Settings.SoulSensitivity * 0.015, -1.52, 1.52)
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp == SoulDragInput then
        SoulDragInput = nil
        SoulLastDragPos = nil
    end
end)

local function ComputeSoulCFrame()
    return CFrame.new(SoulPos) * CFrame.fromOrientation(SoulPitch, SoulYaw, 0)
end

local function EnterSoulProjection()
    if Settings.SoulMode then return end
    Settings.SoulMode = true
    if SoulConn then SoulConn:Disconnect() SoulConn = nil end

    SafeRun(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = Workspace.CurrentCamera

        if root then
            SoulBodyCFrame = root.CFrame
            SpawnSoulRingVFX(root.Position, Color3.fromRGB(110, 225, 255), 1.5, 14, 0.5)
            if not SoulBodyAnchor or not SoulBodyAnchor.Parent then
                SoulBodyAnchor = Instance.new("Part")
                SoulBodyAnchor.Name = RandId(12)
                SoulBodyAnchor.Size = Vector3.new(3, 4, 2)
                SoulBodyAnchor.Material = Enum.Material.ForceField
                SoulBodyAnchor.Color = Color3.fromRGB(125, 225, 255)
                SoulBodyAnchor.Transparency = 0.65
                SoulBodyAnchor.CanCollide = false
                SoulBodyAnchor.Anchored = true
                SoulBodyAnchor.CFrame = root.CFrame
                SoulBodyAnchor.Parent = Workspace
            else
                SoulBodyAnchor.CFrame = root.CFrame
            end
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.Anchored = true
        end

        if hum then
            hum.WalkSpeed = 0
            hum.JumpPower = 0
        end

        if cam then
            cam.CameraType = Enum.CameraType.Scriptable
            local startCF = (root and (root.CFrame * CFrame.new(0, 3.5, 5))) or cam.CFrame
            SoulPos = startCF.Position
            local _, yRot, xRot = startCF:ToOrientation()
            SoulYaw = yRot
            SoulPitch = math.clamp(xRot, -1.52, 1.52)
            SpawnSoulRingVFX(SoulPos, Color3.fromRGB(190, 150, 255), 1.0, 9, 0.4)
            cam.CFrame = ComputeSoulCFrame()
        end

        SoulConn = RunService.RenderStepped:Connect(function(dt)
            SafeRun(function()
                local c = Workspace.CurrentCamera
                local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if r and SoulBodyCFrame then
                    r.CFrame = SoulBodyCFrame
                    r.AssemblyLinearVelocity = Vector3.zero
                end
                if not c then return end

                if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                    local delta = UserInputService:GetMouseDelta()
                    SoulYaw = SoulYaw - delta.X * Settings.SoulSensitivity * 0.015
                    SoulPitch = math.clamp(SoulPitch - delta.Y * Settings.SoulSensitivity * 0.015, -1.52, 1.52)
                end

                local viewCF = ComputeSoulCFrame()
                local moveDir = Vector3.zero

                if h and h.MoveDirection.Magnitude > 0.01 then
                    local md = h.MoveDirection
                    moveDir = moveDir + (viewCF.LookVector * (-md.Z)) + (viewCF.RightVector * md.X)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                    moveDir = moveDir + viewCF.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                    moveDir = moveDir - viewCF.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                    moveDir = moveDir + viewCF.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
                    moveDir = moveDir - viewCF.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                    moveDir = moveDir + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                    moveDir = moveDir - Vector3.new(0, 1, 0)
                end

                if moveDir.Magnitude > 0.005 then
                    SoulPos = SoulPos + (moveDir.Unit * Settings.SoulSpeed * math.min(dt, 0.05))
                    if os.clock() - lastSoulPulseClock >= 0.24 then
                        lastSoulPulseClock = os.clock()
                        SpawnSoulRingVFX(SoulPos, Color3.fromRGB(145, 225, 255), 0.8, 4.2, 0.35)
                    end
                end

                c.CFrame = c.CFrame:Lerp(ComputeSoulCFrame(), math.clamp(dt * 24, 0.3, 0.94))
            end)
        end)

        if SyncAllFloatingButtonStates then SyncAllFloatingButtonStates() end
        ShowSmartBanner("alert", "✦ Xuất hồn VFX • Kéo xoay 360°", 2.1, nil, Color3.fromRGB(165, 195, 255))
    end)
end

local function ReturnSoulToBody(toSoulSpot)
    if SoulConn then SoulConn:Disconnect() SoulConn = nil end
    Settings.SoulMode = false
    SoulDragInput = nil
    SoulLastDragPos = nil

    SafeRun(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = Workspace.CurrentCamera

        local arrivalPos
        if toSoulSpot and SoulPos and SoulPos.Magnitude > 0.1 then
            arrivalPos = SoulPos + Vector3.new(0, 2.5, 0)
            SpawnSoulRingVFX(SoulPos, Color3.fromRGB(95, 240, 165), 1.5, 13, 0.45)
        elseif SoulBodyCFrame then
            arrivalPos = SoulBodyCFrame.Position + Vector3.new(0, 1.5, 0)
            SpawnSoulRingVFX(arrivalPos, Color3.fromRGB(115, 225, 255), 1.5, 13, 0.45)
        end

        if root then
            root.Anchored = false
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if arrivalPos then
                root.CFrame = CFrame.new(arrivalPos)
            end
        end

        if hum then
            hum.PlatformStand = false
            hum.WalkSpeed = Settings.Speed and Settings.SpeedValue or 16
            hum.JumpPower = Settings.HighJump and Settings.JumpPower or 50
            if cam then
                cam.CameraType = Enum.CameraType.Custom
                cam.CameraSubject = hum
            end
        elseif cam then
            cam.CameraType = Enum.CameraType.Custom
        end

        if SoulBodyAnchor and SoulBodyAnchor.Parent then
            SoulBodyAnchor:Destroy()
            SoulBodyAnchor = nil
        end
        SoulBodyCFrame = nil

        if SyncAllFloatingButtonStates then SyncAllFloatingButtonStates() end
        ShowSmartBanner("alert", toSoulSpot and "✦ Nhập hồn tại điểm hồn thành công!" or "✦ Nhập hồn về xác thành công!", 2.1, nil, Color3.fromRGB(95, 240, 165))
    end)
end

SetSoulMode = function(state)
    if state then
        EnterSoulProjection()
    else
        ReturnSoulToBody(Settings.SoulReturnToSoul)
    end
end

--==============================================================================--
--       LƯỚT DASH & HỆ THỐNG NÚT NỔI TRÊN MÀN HÌNH CHO CÁC KỸ NĂNG         --
--==============================================================================--
local lastDashClock = 0

local function SpawnDashGhost(root)
    if not Settings.DashTrailEffect or not root or not root.Parent then return end
    SafeRun(function()
        local p = Instance.new("Part")
        p.Name = RandId(10)
        p.Size = Vector3.new(2.2, 3.2, 1.2)
        p.CFrame = root.CFrame
        p.Anchored = true
        p.CanCollide = false
        p.Material = Enum.Material.Neon
        p.Color = Color3.fromRGB(115, 225, 255)
        p.Transparency = 0.45
        p.Parent = Workspace
        task.spawn(function()
            local tw = TweenService:Create(p, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Transparency = 1,
                Size = p.Size * 1.15
            })
            tw:Play()
            tw.Completed:Connect(function()
                pcall(function() p:Destroy() end)
            end)
        end)
    end)
end

local function PerformDirectionalDash(distanceStuds, sideFactor)
    if Settings.SoulMode then
        ShowSmartBanner("alert", "Đang xuất hồn • Nhập hồn để lướt", 1.5, nil, Color3.fromRGB(255, 195, 80))
        return
    end
    local now = os.clock()
    if now - lastDashClock < Settings.DashCooldown then return end
    lastDashClock = now

    SafeRun(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = Workspace.CurrentCamera
        if not root or not hum or hum.Health <= 0 then return end

        local dir
        if sideFactor and math.abs(sideFactor) > 0.1 then
            local rightV = cam and Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z).Unit or root.CFrame.RightVector
            dir = rightV * sideFactor
        elseif hum.MoveDirection.Magnitude > 0.08 then
            dir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit
        elseif cam then
            local lv = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            dir = lv.Magnitude > 0.001 and lv.Unit or root.CFrame.LookVector
        else
            dir = root.CFrame.LookVector
        end

        local dist = math.clamp(tonumber(distanceStuds) or Settings.DashDistance, 4, 95)
        local targetPos = root.Position + (dir * dist)

        if Settings.DashSafeVoid then
            local rayParams = RaycastParams.new()
            rayParams.FilterDescendantsInstances = {char}
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            local downHit = Workspace:Raycast(targetPos + Vector3.new(0, 6, 0), Vector3.new(0, -45, 0), rayParams)
            if not downHit then
                ShowSmartBanner("alert", "🛡 Đã chặn lướt rơi vực!", 1.4, nil, Color3.fromRGB(255, 195, 75))
                return
            end
        end

        SpawnDashGhost(root)
        if Settings.DashLockView then
            root.CFrame = CFrame.lookAt(targetPos + Vector3.new(0, 0.8, 0), targetPos + Vector3.new(0, 0.8, 0) + dir)
        else
            root.CFrame = CFrame.new(targetPos + Vector3.new(0, 0.8, 0))
        end
        root.AssemblyLinearVelocity = dir * math.clamp(dist * 2.4, 24, 140)
        SpawnDashGhost(root)
    end)
end

local FloatingLayer = Instance.new("Frame")
FloatingLayer.Name = RandId(12)
FloatingLayer.Size = UDim2.new(1, 0, 1, 0)
FloatingLayer.BackgroundTransparency = 1
FloatingLayer.ZIndex = 12
FloatingLayer.Parent = ScreenGui

local function CreateDraggableFloatingButton(titleText, subTag, initPos, accentColor, onAction)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 0, 48)
    btn.Position = initPos
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Visible = false
    btn.ZIndex = 14
    btn.Parent = FloatingLayer

    local corner, stroke = DecorateTransparentGlass(btn, 20, 1.4, 0.42)
    stroke.Color = accentColor or Color3.fromRGB(115, 225, 255)
    local sc = Instance.new("UIScale")
    sc.Scale = 1
    sc.Parent = btn

    local topLbl = Instance.new("TextLabel")
    topLbl.Size = UDim2.new(1, -6, 0.56, 0)
    topLbl.Position = UDim2.new(0, 3, 0, 3)
    topLbl.BackgroundTransparency = 1
    topLbl.Text = titleText
    topLbl.Font = Enum.Font.GothamBlack
    topLbl.TextSize = 10.5
    topLbl.TextColor3 = Color3.new(1, 1, 1)
    topLbl.ZIndex = 15
    topLbl.Parent = btn

    local botLbl = Instance.new("TextLabel")
    botLbl.Size = UDim2.new(1, -6, 0.36, 0)
    botLbl.Position = UDim2.new(0, 3, 0.58, 0)
    botLbl.BackgroundTransparency = 1
    botLbl.Text = subTag
    botLbl.Font = Enum.Font.GothamMedium
    botLbl.TextSize = 8.5
    botLbl.TextColor3 = Color3.fromRGB(175, 215, 245)
    botLbl.ZIndex = 15
    botLbl.Parent = btn

    local dragging = false
    local moved = false
    local dragStart = nil
    local btnStart = nil

    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = inp.Position
            btnStart = btn.Position
            TweenService:Create(sc, T_TENSION, {Scale = 1.06}):Play()
            TweenService:Create(corner, T_TENSION, {CornerRadius = UDim.new(0, 24)}):Play()
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if dragging and dragStart and btnStart and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            if delta.Magnitude > 7 then
                moved = true
            end
            if moved then
                local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                local nx = math.clamp(btnStart.X.Offset + delta.X, 8, math.max(8, vp.X - btn.AbsoluteSize.X - 8))
                local ny = math.clamp(btnStart.Y.Offset + delta.Y, 8, math.max(8, vp.Y - btn.AbsoluteSize.Y - 8))
                btn.Position = UDim2.new(0, nx, 0, ny)
            end
        end
    end)

    btn.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            TweenService:Create(sc, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(corner, T_SPRING, {CornerRadius = UDim.new(0, 20)}):Play()
            if not moved and onAction then
                pcall(onAction, btn, topLbl, botLbl)
            end
        end
    end)

    return btn, topLbl, botLbl
end

local DashFloatBtn, _, DashFloatSub = CreateDraggableFloatingButton("⚡ LƯỚT", "24 studs", UDim2.new(0, 18, 0, 220), Color3.fromRGB(105, 225, 255), function()
    PerformDirectionalDash(Settings.DashDistance, 0)
end)
local DodgeFloatBtn = CreateDraggableFloatingButton("↪ NÉ", "Sang phải", UDim2.new(0, 18, 0, 274), Color3.fromRGB(190, 150, 255), function()
    PerformDirectionalDash(Settings.DodgeDistance, 1)
end)
local SoulFloatBtn, SoulFloatTitle, SoulFloatSub = CreateDraggableFloatingButton("👻 HỒN", "Xuất hồn", UDim2.new(0, 18, 0, 328), Color3.fromRGB(115, 240, 190), function()
    SetSoulMode(not Settings.SoulMode)
end)
local FlyFloatBtn, _, FlyFloatSub = CreateDraggableFloatingButton("🕊 FLY", "Tắt", UDim2.new(0, 106, 0, 220), Color3.fromRGB(120, 215, 255), function()
    SetFly(not Settings.Fly)
end)
local SpeedFloatBtn, _, SpeedFloatSub = CreateDraggableFloatingButton("🏃 SPEED", "Tắt", UDim2.new(0, 106, 0, 274), Color3.fromRGB(130, 245, 180), function()
    SetSpeed(not Settings.Speed)
end)
local NoclipFloatBtn, _, NoclipFloatSub = CreateDraggableFloatingButton("🧱 NOCLIP", "Tắt", UDim2.new(0, 106, 0, 328), Color3.fromRGB(245, 185, 110), function()
    SetNoclip(not Settings.Noclip)
end)
local AimbotFloatBtn, _, AimbotFloatSub = CreateDraggableFloatingButton("🎯 AIM", "Tắt", UDim2.new(0, 18, 0, 382), Color3.fromRGB(255, 125, 145), function()
    Settings.Aimbot = not Settings.Aimbot
    SyncAllFloatingButtonStates()
end)
local EspFloatBtn, _, EspFloatSub = CreateDraggableFloatingButton("✦ ESP", "Tắt", UDim2.new(0, 106, 0, 382), Color3.fromRGB(155, 185, 255), function()
    Settings.ESP = not Settings.ESP
    SyncAllFloatingButtonStates()
end)
local UndergroundFloatBtn, _, UndergroundFloatSub = CreateDraggableFloatingButton("🕳 ĐẤT SÂU", "Auto", UDim2.new(0, 194, 0, 220), Color3.fromRGB(255, 165, 95), function()
    Settings.DoorsUndergroundHide = not Settings.DoorsUndergroundHide
    SyncAllFloatingButtonStates()
end)

SyncAllFloatingButtonStates = function()
    DashFloatSub.Text = string.format("%d studs", Settings.DashDistance)
    SoulFloatTitle.Text = Settings.SoulMode and "✦ NHẬP" or "👻 HỒN"
    SoulFloatSub.Text = Settings.SoulMode and "Đang hồn" or "Xuất hồn"
    FlyFloatSub.Text = Settings.Fly and string.format("Bật (%d)", Settings.FlySpeed) or "Tắt"
    SpeedFloatSub.Text = Settings.Speed and string.format("Bật (%d)", Settings.SpeedValue) or "Tắt"
    NoclipFloatSub.Text = Settings.Noclip and "Bật" or "Tắt"
    AimbotFloatSub.Text = Settings.Aimbot and "Bật" or "Tắt"
    EspFloatSub.Text = Settings.ESP and "Bật" or "Tắt"
    UndergroundFloatSub.Text = Settings.DoorsUndergroundHide and "Bật" or "Tắt"
end

--==============================================================================--
--          FLY 360°, SPEED, KÉO XUYÊN TƯỜNG (ANTI CAO) & ĐÁ NGƯỜI VĂNG XA     --
--==============================================================================--
local function StopFlyRig()
    if FlyConn then FlyConn:Disconnect() FlyConn = nil end
    if BodyGyro then pcall(function() BodyGyro:Destroy() end) BodyGyro = nil end
    if BodyVelocity then pcall(function() BodyVelocity:Destroy() end) BodyVelocity = nil end
    SafeRun(function()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
end

local function StartFlySafe()
    StopFlyRig()
    local char = LocalPlayer.Character
    local cam = Workspace.CurrentCamera
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or not cam or hum.Health <= 0 then return end

    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    BodyGyro = Instance.new("BodyGyro")
    BodyGyro.Name = RandId(10)
    BodyGyro.P = 1.4e5
    BodyGyro.D = 1100
    BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
    BodyGyro.cframe = cam.CFrame
    BodyGyro.Parent = root

    BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.Name = RandId(10)
    BodyVelocity.velocity = Vector3.zero
    BodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
    BodyVelocity.P = 2200
    BodyVelocity.Parent = root

    FlyConn = RunService.RenderStepped:Connect(function(dt)
        if not Settings.Fly then
            StopFlyRig()
            return
        end
        local c = Workspace.CurrentCamera
        local ch = LocalPlayer.Character
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        if not r or not h or not r.Parent or h.Health <= 0 then
            StopFlyRig()
            return
        end
        if not BodyVelocity or not BodyVelocity.Parent or not BodyGyro or not BodyGyro.Parent then
            StartFlySafe()
            return
        end

        r.AssemblyAngularVelocity = Vector3.zero

        if c then
            local camCF = c.CFrame
            local look360 = camCF.LookVector
            local right360 = camCF.RightVector

            local md = h.MoveDirection
            local moveVec = Vector3.zero
            if md.Magnitude > 0.01 then
                moveVec = moveVec + (look360 * (-md.Z)) + (right360 * md.X)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                moveVec = moveVec + look360
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                moveVec = moveVec - look360
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                moveVec = moveVec + right360
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
                moveVec = moveVec - right360
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveVec = moveVec + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveVec = moveVec - Vector3.new(0, 1, 0)
            end

            local desiredVel = (moveVec.Magnitude > 0.005) and (moveVec.Unit * Settings.FlySpeed) or Vector3.zero
            local velAlpha = math.clamp(dt * Settings.FlySmooth, 0.35, 0.98)
            BodyVelocity.velocity = BodyVelocity.velocity:Lerp(desiredVel, velAlpha)

            local targetCF = (moveVec.Magnitude > 0.05)
                and CFrame.lookAt(r.Position, r.Position + moveVec)
                or CFrame.lookAt(r.Position, r.Position + look360)
            BodyGyro.cframe = BodyGyro.cframe:Lerp(targetCF, math.clamp(dt * 28, 0.35, 0.97))
        end
    end)
end

SetFly = function(state)
    Settings.Fly = state
    if state then
        StartFlySafe()
    else
        StopFlyRig()
    end
    SyncAllFloatingButtonStates()
end

SetSpeed = function(state)
    Settings.Speed = state
    if SpeedConn then SpeedConn:Disconnect() SpeedConn = nil end
    if state then
        SpeedConn = RunService.RenderStepped:Connect(function()
            if not Settings.Speed or Settings.SoulMode then return end
            SafeRun(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and not hum.Sit and not hum.PlatformStand then
                    if hum.WalkSpeed ~= Settings.SpeedValue then
                        hum.WalkSpeed = Settings.SpeedValue
                    end
                    if root and hum.MoveDirection.Magnitude > 0.08 then
                        local horizDir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
                        if horizDir.Magnitude > 0.001 then
                            local targetVel = horizDir.Unit * Settings.SpeedValue
                            local curVel = root.AssemblyLinearVelocity
                            root.AssemblyLinearVelocity = Vector3.new(
                                curVel.X + (targetVel.X - curVel.X) * 0.65,
                                curVel.Y,
                                curVel.Z + (targetVel.Z - curVel.Z) * 0.65
                            )
                        end
                    end
                end
            end)
        end)
    else
        SafeRun(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                hum.WalkSpeed = 16
            end
        end)
    end
    SyncAllFloatingButtonStates()
end

local lastWallPullClock = 0
local function SetWallPullTP(state)
    Settings.WallPullTP = state
    if WallPullConn then WallPullConn:Disconnect() WallPullConn = nil end
    if state then
        WallPullConn = RunService.Heartbeat:Connect(function()
            if not Settings.WallPullTP or Settings.SoulMode or Settings.Fly then return end
            if os.clock() - lastWallPullClock < 0.16 then return end
            SafeRun(function()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not root or not hum or hum.Health <= 0 then return end

                local dir = hum.MoveDirection.Magnitude > 0.1
                    and Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit
                    or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
                if dir.Magnitude < 0.01 then return end

                local params = RaycastParams.new()
                params.FilterDescendantsInstances = {char}
                params.FilterType = Enum.RaycastFilterType.Exclude

                local hitWall = Workspace:Raycast(root.Position, dir * 2.35, params)
                if hitWall then
                    local pullPos = hitWall.Position + (dir * Settings.WallPullDepth)
                    local clearCheck = Workspace:Raycast(pullPos + Vector3.new(0, 1.5, 0), Vector3.new(0, -6, 0), params)
                    if clearCheck then
                        lastWallPullClock = os.clock()
                        root.CFrame = CFrame.new(pullPos + Vector3.new(0, 1.2, 0), pullPos + Vector3.new(0, 1.2, 0) + dir)
                        root.AssemblyLinearVelocity = dir * 18
                    end
                end
            end)
        end)
    end
end

local function SetAntiApproachFling(state)
    Settings.AntiApproachFling = state
    if FlingNearConn then FlingNearConn:Disconnect() FlingNearConn = nil end
    if state then
        FlingNearConn = RunService.Heartbeat:Connect(function()
            if not Settings.AntiApproachFling or Settings.SoulMode then return end
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local oRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                        if oRoot then
                            local diff = oRoot.Position - myRoot.Position
                            local dist = diff.Magnitude
                            if dist > 0.1 and dist <= Settings.ApproachRadius then
                                local pushDir = diff.Unit + Vector3.new(0, 0.45, 0)
                                oRoot.AssemblyLinearVelocity = pushDir.Unit * Settings.ApproachFlingPower
                            end
                        end
                    end
                end
            end)
        end)
    end
end

local function SetFlingAura(state)
    Settings.FlingAura = state
    if FlingAuraConn then FlingAuraConn:Disconnect() FlingAuraConn = nil end
    if state then
        FlingAuraConn = RunService.Heartbeat:Connect(function()
            if not Settings.FlingAura or Settings.SoulMode then return end
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local oRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                        if oRoot and (oRoot.Position - myRoot.Position).Magnitude <= Settings.FlingAuraRadius then
                            oRoot.AssemblyAngularVelocity = Vector3.new(0, Settings.FlingSpinPower, 0)
                            oRoot.AssemblyLinearVelocity = Vector3.new(0, 120, 0)
                        end
                    end
                end
            end)
        end)
    end
end

local airStepPart = nil
local function SetAirPlatform(state)
    Settings.AirPlatform = state
    if AirPlatConn then AirPlatConn:Disconnect() AirPlatConn = nil end
    if not state then
        if airStepPart then pcall(function() airStepPart:Destroy() end) airStepPart = nil end
        return
    end
    airStepPart = Instance.new("Part")
    airStepPart.Name = RandId(10)
    airStepPart.Size = Vector3.new(7, 0.8, 7)
    airStepPart.Anchored = true
    airStepPart.CanCollide = true
    airStepPart.Transparency = 0.72
    airStepPart.Material = Enum.Material.Neon
    airStepPart.Color = Color3.fromRGB(115, 225, 255)
    airStepPart.Parent = Workspace

    AirPlatConn = RunService.RenderStepped:Connect(function()
        if not Settings.AirPlatform or Settings.SoulMode then
            if airStepPart then airStepPart.CanCollide = false end
            return
        end
        SafeRun(function()
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root and airStepPart then
                airStepPart.CanCollide = true
                airStepPart.Position = Vector3.new(root.Position.X, root.Position.Y - 3.3, root.Position.Z)
            end
        end)
    end)
end

SetNoclip = function(state)
    Settings.Noclip = state
    if NoclipConn then NoclipConn:Disconnect() NoclipConn = nil end
    if state then
        NoclipConn = RunService.Stepped:Connect(function()
            SafeRun(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        end)
    end
    SyncAllFloatingButtonStates()
end

local function SetTouchTP(state)
    Settings.TouchTP = state
    if TouchTPConn then TouchTPConn:Disconnect() TouchTPConn = nil end
    if state then
        TouchTPConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if not gameProcessed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                SafeRun(function()
                    local m = LocalPlayer:GetMouse()
                    if Settings.TouchTP and m and m.Hit then
                        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if root then
                            SpawnSoulRingVFX(m.Hit.Position, Color3.fromRGB(115, 225, 255), 1, 8, 0.35)
                            root.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 3.5, 0))
                        end
                    end
                end)
            end
        end)
    end
end

local function SetWaterWalk(state)
    Settings.WaterWalk = state
    if WaterConn then WaterConn:Disconnect() WaterConn = nil end
    if state then
        WaterConn = RunService.RenderStepped:Connect(function()
            SafeRun(function()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local ray = Ray.new(root.Position, Vector3.new(0, -6, 0))
                    local _, pos, _, mat = Workspace:FindPartOnRay(ray, char)
                    if mat == Enum.Material.Water then
                        root.Velocity = Vector3.new(root.Velocity.X, 0, root.Velocity.Z)
                        root.CFrame = CFrame.new(root.Position.X, pos.Y + 3.2, root.Position.Z)
                    end
                end
            end)
        end)
    end
end

local function SetSpiderClimb(state)
    Settings.SpiderClimb = state
    if SpiderConn then SpiderConn:Disconnect() SpiderConn = nil end
    if state then
        SpiderConn = RunService.RenderStepped:Connect(function()
            SafeRun(function()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local ray = Ray.new(root.Position, root.CFrame.LookVector * 3)
                    local hit = Workspace:FindPartOnRay(ray, char)
                    if hit then
                        root.Velocity = Vector3.new(root.Velocity.X, Settings.SpiderSpeed, root.Velocity.Z)
                    end
                end
            end)
        end)
    end
end

local function SetAutoClicker(state)
    Settings.AutoClicker = state
    if AutoClickConn then AutoClickConn:Disconnect() AutoClickConn = nil end
    if state then
        AutoClickConn = RunService.RenderStepped:Connect(function()
            if Settings.AutoClicker then
                pcall(function()
                    VirtualUser:Button1Down(Vector2.new())
                    task.wait(Settings.ClickDelay)
                    VirtualUser:Button1Up(Vector2.new())
                end)
            end
        end)
    end
end

local function SetBringNPC(state)
    Settings.BringNPC = state
    if BringNPCConn then BringNPCConn:Disconnect() BringNPCConn = nil end
    if state then
        BringNPCConn = RunService.RenderStepped:Connect(function()
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                        local hum = obj:FindFirstChildOfClass("Humanoid")
                        local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
                        if hum and root and hum.Health > 0 then
                            root.CFrame = myRoot.CFrame * CFrame.new(0, 0, -Settings.BringNPCDist)
                            root.AssemblyLinearVelocity = Vector3.zero
                        end
                    end
                end
            end)
        end)
    end
end

local function SetBringMod(state)
    Settings.BringMod = state
    if BringModConn then BringModConn:Disconnect() BringModConn = nil end
    if state then
        BringModConn = RunService.RenderStepped:Connect(function()
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, desc in ipairs(Workspace:GetChildren()) do
                    if desc:IsA("BasePart") and not desc.Anchored then
                        local n = string.lower(desc.Name)
                        if string.find(n, "mod") or string.find(n, "pickup") or string.find(n, "drop") or string.find(n, "item") then
                            desc.CFrame = myRoot.CFrame * CFrame.new(math.random(-2, 2), 0.5, -Settings.BringModDist)
                            desc.AssemblyLinearVelocity = Vector3.zero
                        end
                    end
                end
            end)
        end)
    end
end

local function SetBringPlayer(state)
    Settings.BringPlayer = state
    if BringPlayerConn then BringPlayerConn:Disconnect() BringPlayerConn = nil end
    if state then
        BringPlayerConn = RunService.RenderStepped:Connect(function()
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                        if tRoot then
                            tRoot.CFrame = myRoot.CFrame * CFrame.new(0, 0, -Settings.BringPlayerDist)
                            tRoot.AssemblyLinearVelocity = Vector3.zero
                        end
                    end
                end
            end)
        end)
    end
end

local function SetChatSpammer(state)
    Settings.ChatSpammer = state
    if SpamConn then task.cancel(SpamConn) SpamConn = nil end
    if state then
        SpamConn = task.spawn(function()
            while Settings.ChatSpammer do
                pcall(function()
                    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                        local ch = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
                        if ch then ch:SendAsync(Settings.SpamMessage) end
                    else
                        ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(Settings.SpamMessage, "All")
                    end
                end)
                task.wait(Settings.SpamDelay)
            end
        end)
    end
end

local function SetTargetStrafe(state)
    Settings.TargetStrafe = state
    if StrafeConn then StrafeConn:Disconnect() StrafeConn = nil end
    if state then
        local angle = 0
        StrafeConn = RunService.RenderStepped:Connect(function()
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                local target, minDist = nil, 9999
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local dist = (plr.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            target = plr.Character.HumanoidRootPart
                        end
                    end
                end
                if target and minDist <= 55 then
                    angle = angle + math.rad(Settings.StrafeSpeed)
                    local offset = Vector3.new(math.cos(angle) * Settings.StrafeDistance, 0, math.sin(angle) * Settings.StrafeDistance)
                    myRoot.CFrame = CFrame.new(target.Position + offset, target.Position)
                end
            end)
        end)
    end
end

local function SetClosestEnemyRadar(state)
    Settings.ClosestEnemyRadar = state
    if RadarConn then RadarConn:Disconnect() RadarConn = nil end
    if state then
        local lastPing = 0
        RadarConn = RunService.Heartbeat:Connect(function()
            if not Settings.ClosestEnemyRadar or os.clock() - lastPing < 2.2 then return end
            SafeRun(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                local bestPlr, bestD = nil, Settings.RadarRange
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local h = plr.Character:FindFirstChildOfClass("Humanoid")
                        if not h or h.Health > 0 then
                            local d = (plr.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                            if d < bestD then
                                bestD = d
                                bestPlr = plr
                            end
                        end
                    end
                end
                if bestPlr then
                    lastPing = os.clock()
                    ShowSmartBanner("alert", string.format("Radar: %s cách %dm", bestPlr.DisplayName, math.floor(bestD)), 1.9, nil, Color3.fromRGB(255, 175, 85))
                end
            end)
        end)
    end
end

pcall(function()
    if LocalPlayer then
        LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJump and not Settings.SoulMode then
        SafeRun(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end
end)

local function ApplyLightingStates()
    SafeRun(function()
        if Settings.DoorsFullbright or Settings.Fullbright then
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            Lighting.Brightness = 2.6
            Lighting.GlobalShadows = false
            if Settings.DoorsFullbright then
                Lighting.FogEnd = 1e6
                for _, eff in ipairs(Lighting:GetChildren()) do
                    if eff:IsA("Atmosphere") or eff:IsA("ColorCorrectionEffect") or eff:IsA("BlurEffect") then
                        if eff:GetAttribute("_ZK_OLD_EN") == nil then
                            eff:SetAttribute("_ZK_OLD_EN", eff.Enabled)
                        end
                        eff.Enabled = false
                    end
                end
            end
        else
            Lighting.Ambient = OriginalAmbient
            Lighting.OutdoorAmbient = OriginalOutdoorAmbient
            Lighting.Brightness = OriginalBrightness
            if not Settings.SmartCrowdFPS then
                Lighting.GlobalShadows = true
            end
            for _, eff in ipairs(Lighting:GetChildren()) do
                local old = eff:GetAttribute("_ZK_OLD_EN")
                if old ~= nil then
                    eff.Enabled = old
                end
            end
        end
    end)
end

local lastAuraPulseClock = 0
RunService.RenderStepped:Connect(function()
    SafeRun(function()
        local char = LocalPlayer and LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and not Settings.SoulMode then
            if Settings.HighJump then
                hum.JumpPower = Settings.JumpPower
            end
            if Settings.AutoSprint and hum.MoveDirection.Magnitude > 0.08 and not Settings.Speed then
                hum.WalkSpeed = math.max(hum.WalkSpeed, 26)
            end
            if Settings.SmartAuraPulse and root and (Settings.Speed or Settings.Fly or Settings.KillAura) and os.clock() - lastAuraPulseClock >= 0.45 then
                lastAuraPulseClock = os.clock()
                SpawnSoulRingVFX(root.Position - Vector3.new(0, 1.5, 0), Color3.fromRGB(115, 225, 255), 0.8, 5.5, 0.32)
            end
        end

        if Settings.Bhop and hum and hum.Health > 0 and hum.FloorMaterial ~= Enum.Material.Air and not Settings.SoulMode then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end

        ApplyLightingStates()

        local cam = Workspace.CurrentCamera
        if Settings.FOVChanger and cam and not Settings.SoulMode then
            cam.FieldOfView = Settings.FOVValue
        end

        if Settings.GravityMod then
            Workspace.Gravity = Settings.GravityValue
        else
            Workspace.Gravity = OriginalGravity
        end

        if Settings.SmartCrowdFPS and #Players:GetPlayers() >= Settings.CrowdThreshold then
            Lighting.GlobalShadows = false
        end
    end)
end)

RunService.RenderStepped:Connect(function()
    SafeRun(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local char = plr.Character
                local head = char:FindFirstChild("Head")
                if head and Settings.HitboxHead then
                    head.Size = Vector3.new(Settings.HeadSize, Settings.HeadSize, Settings.HeadSize)
                    head.Transparency = Settings.HitboxTransparent
                    head.CanCollide = false
                end
                local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
                if torso and Settings.HitboxTorso then
                    torso.Size = Settings.TorsoSize
                    torso.Transparency = Settings.HitboxTransparent
                    torso.CanCollide = false
                end
                if Settings.HitboxLimb then
                    for _, partName in ipairs({"Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftLowerArm", "RightLowerArm", "LeftLowerLeg", "RightLowerLeg"}) do
                        local limb = char:FindFirstChild(partName)
                        if limb and limb:IsA("BasePart") then
                            limb.Size = Vector3.new(Settings.LimbSize, Settings.LimbSize, Settings.LimbSize)
                            limb.Transparency = Settings.HitboxTransparent
                            limb.CanCollide = false
                        end
                    end
                end
                if Settings.HitboxWeapon then
                    for _, tool in ipairs(char:GetChildren()) do
                        if tool:IsA("Tool") then
                            for _, part in ipairs(tool:GetDescendants()) do
                                if part:IsA("BasePart") then
                                    part.Size = Vector3.new(Settings.WeaponSize, Settings.WeaponSize, Settings.WeaponSize)
                                    part.Transparency = Settings.HitboxTransparent
                                    part.CanCollide = false
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end)

--==============================================================================--
--     AIMBOT CHUẨN TÂM + TĂNG ĐỘ MƯỢT + AIMBOT QUÁI KHI CẦM SÚNG / VŨ KHÍ     --
--==============================================================================--
local hasDrawing = pcall(function() return Drawing and Drawing.new end)
local FOVCircle, CrosshairVertical, CrosshairHorizontal
if hasDrawing then
    SafeRun(function()
        FOVCircle = Drawing.new("Circle")
        FOVCircle.Thickness = 1.6
        FOVCircle.NumSides = 72
        FOVCircle.Radius = Settings.AimbotFOV
        FOVCircle.Filled = false
        FOVCircle.Visible = false
        FOVCircle.Color = Color3.fromRGB(0, 220, 255)
        CrosshairVertical = Drawing.new("Line")
        CrosshairHorizontal = Drawing.new("Line")
    end)
end

local lockedAimPlayer = nil
local GetDoorsEntityAimPos

local function GetScreenCenter(cam)
    local vp = cam.ViewportSize
    return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

local function IsPlayerValidForAim(plr, cam, centerScreen)
    if not plr or plr == LocalPlayer or not plr.Parent then return false, nil end
    local char = plr.Character
    if not char or not char.Parent then return false, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false, nil end

    local head = char:FindFirstChild("Head")
    local aimWorldPos
    if head and head:IsA("BasePart") then
        aimWorldPos = head.Position + Vector3.new(0, Settings.AimbotHeadOffset, 0)
    else
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        if root and root:IsA("BasePart") then
            aimWorldPos = root.Position + Vector3.new(0, 1.85 + Settings.AimbotHeadOffset, 0)
        end
    end
    if not aimWorldPos then return false, nil end

    local screenPos, onScreen = cam:WorldToViewportPoint(aimWorldPos)
    if not onScreen or screenPos.Z <= 0 then return false, nil end

    local distToCenter = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
    if distToCenter > Settings.AimbotFOV then return false, nil end

    return true, aimWorldPos, distToCenter
end

local function GetBestHeadTarget()
    local cam = Workspace.CurrentCamera
    if not cam then
        lockedAimPlayer = nil
        return nil
    end
    local centerScreen = GetScreenCenter(cam)

    if lockedAimPlayer and Settings.AimbotAutoSwitch then
        local okCurrent, posCurrent = IsPlayerValidForAim(lockedAimPlayer, cam, centerScreen)
        if okCurrent and posCurrent then
            return posCurrent
        end
        lockedAimPlayer = nil
    end

    local bestPos = nil
    local bestPlr = nil
    local shortestDist = Settings.AimbotFOV

    for _, plr in ipairs(Players:GetPlayers()) do
        local ok, aimPos, distToCenter = IsPlayerValidForAim(plr, cam, centerScreen)
        if ok and aimPos and distToCenter <= shortestDist then
            shortestDist = distToCenter
            bestPos = aimPos
            bestPlr = plr
        end
    end

    lockedAimPlayer = bestPlr
    return bestPos
end

local function IsHoldingWeaponTool()
    local char = LocalPlayer and LocalPlayer.Character
    if not char then return false end
    return char:FindFirstChildOfClass("Tool") ~= nil
end

local function GetClosestMobWorldPos(maxFov)
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local centerScreen = GetScreenCenter(cam)
    local bestPos, shortest = nil, (maxFov or Settings.GunMobFOV)

    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj ~= (LocalPlayer and LocalPlayer.Character) and not Players:GetPlayerFromCharacter(obj) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local targetPart = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso") or obj:FindFirstChildWhichIsA("BasePart")
            if targetPart and targetPart:IsA("BasePart") and (not hum or hum.Health > 0) then
                local low = string.lower(obj.Name)
                if hum or string.find(low, "monster") or string.find(low, "entity") or string.find(low, "zombie") or string.find(low, "npc") then
                    local sp, onScreen = cam:WorldToViewportPoint(targetPart.Position)
                    if onScreen and sp.Z > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - centerScreen).Magnitude
                        if d <= shortest then
                            shortest = d
                            bestPos = targetPart.Position
                        end
                    end
                end
            end
        end
    end

    if not bestPos and GetDoorsEntityAimPos then
        bestPos = GetDoorsEntityAimPos(cam, centerScreen, shortest)
    end
    return bestPos
end

if hookmetamethod and newcclosure and checkcaller then
    SafeRun(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if not checkcaller() and Settings.SilentAim and LocalPlayer and self == LocalPlayer:GetMouse() and tostring(key) == "Hit" then
                local targetPos = GetBestHeadTarget()
                if targetPos then return CFrame.new(targetPos) end
            end
            return oldIndex(self, key)
        end))
    end)
end

RunService.RenderStepped:Connect(function(dt)
    SafeRun(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local center = GetScreenCenter(cam)

        if FOVCircle then
            FOVCircle.Position = center
            FOVCircle.Radius = Settings.AimbotFOV
            FOVCircle.Visible = Settings.Aimbot or Settings.SilentAim
        end

        if CrosshairVertical and CrosshairHorizontal then
            if Settings.CustomCrosshair then
                local s = Settings.CrosshairSize
                CrosshairVertical.From = Vector2.new(center.X, center.Y - s)
                CrosshairVertical.To = Vector2.new(center.X, center.Y + s)
                CrosshairVertical.Color = Color3.fromRGB(0, 255, 200)
                CrosshairVertical.Thickness = 2
                CrosshairVertical.Visible = true
                CrosshairHorizontal.From = Vector2.new(center.X - s, center.Y)
                CrosshairHorizontal.To = Vector2.new(center.X + s, center.Y)
                CrosshairHorizontal.Color = Color3.fromRGB(0, 255, 200)
                CrosshairHorizontal.Thickness = 2
                CrosshairHorizontal.Visible = true
            else
                CrosshairVertical.Visible = false
                CrosshairHorizontal.Visible = false
            end
        end

        if Settings.Aimbot and not Settings.SoulMode then
            local targetPos = GetBestHeadTarget()
            if targetPos then
                local aimCF = CFrame.lookAt(cam.CFrame.Position, targetPos)
                if Settings.AimbotSmooth >= 0.995 then
                    cam.CFrame = aimCF
                else
                    local smoothFactor = 1 - math.exp(-Settings.AimbotSmooth * 26 * math.clamp(dt, 0.004, 0.05))
                    cam.CFrame = cam.CFrame:Lerp(aimCF, math.clamp(smoothFactor, 0.14, 0.96))
                end
            end
        else
            lockedAimPlayer = nil
        end

        if (Settings.GunMobAimbot or Settings.DoorsGunAimbot) and not Settings.SoulMode and IsHoldingWeaponTool() then
            local mobPos = GetClosestMobWorldPos(Settings.GunMobFOV)
            if mobPos then
                local aimCF = CFrame.lookAt(cam.CFrame.Position, mobPos)
                local mobSmooth = 1 - math.exp(-0.72 * 24 * math.clamp(dt, 0.004, 0.05))
                cam.CFrame = cam.CFrame:Lerp(aimCF, math.clamp(mobSmooth, 0.25, 0.95))
            end
        end

        if Settings.SpinBot and not Settings.SoulMode and LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Settings.SpinSpeed), 0)
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if Settings.Chams then
                    if not ChamsObjects[plr] then
                        local hl = Instance.new("Highlight")
                        hl.Name = RandId(10)
                        hl.FillColor = Settings.ChamsColor
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.FillTransparency = 0.35
                        hl.Parent = plr.Character
                        ChamsObjects[plr] = hl
                    end
                elseif ChamsObjects[plr] then
                    ChamsObjects[plr]:Destroy()
                    ChamsObjects[plr] = nil
                end
            end
        end

        if not hasDrawing then return end
        if not Settings.ESP then
            for _, drawings in pairs(ESPObjects) do
                for _, d in pairs(drawings) do d.Visible = false end
            end
            return
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr == LocalPlayer then continue end
            if not ESPObjects[plr] then
                ESPObjects[plr] = {
                    Box = Drawing.new("Square"),
                    Name = Drawing.new("Text"),
                    Health = Drawing.new("Text"),
                    Distance = Drawing.new("Text"),
                }
                ESPObjects[plr].Box.Filled = false
                for _, t in ipairs({ESPObjects[plr].Name, ESPObjects[plr].Health, ESPObjects[plr].Distance}) do
                    t.Size = 11
                    t.Center = true
                    t.Outline = true
                end
            end

            local drawings = ESPObjects[plr]
            local char = plr.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then
                for _, d in pairs(drawings) do d.Visible = false end
                continue
            end

            local root = char.HumanoidRootPart
            local hum = char.Humanoid
            local pos, onScreen = cam:WorldToViewportPoint(root.Position)
            local dist = (root.Position - cam.CFrame.Position).Magnitude

            if not onScreen or dist > Settings.ESPMaxDist then
                for _, d in pairs(drawings) do d.Visible = false end
                continue
            end

            local size = Vector2.new(math.clamp(2000 / pos.Z, 8, 300), math.clamp(3000 / pos.Z, 12, 450))
            drawings.Box.Size = size
            drawings.Box.Position = Vector2.new(pos.X - size.X / 2, pos.Y - size.Y / 2)
            drawings.Box.Color = Color3.fromRGB(0, 180, 255)
            drawings.Box.Visible = Settings.ESPBox

            drawings.Name.Text = plr.Name
            drawings.Name.Position = Vector2.new(pos.X, pos.Y - size.Y / 2 - 14)
            drawings.Name.Color = Color3.fromRGB(240, 245, 255)
            drawings.Name.Visible = Settings.ESPName

            drawings.Health.Text = math.floor(hum.Health) .. " HP"
            drawings.Health.Position = Vector2.new(pos.X, pos.Y + size.Y / 2 + 2)
            drawings.Health.Visible = Settings.ESPHealth

            drawings.Distance.Text = math.floor(dist) .. "m"
            drawings.Distance.Position = Vector2.new(pos.X, pos.Y + size.Y / 2 + 14)
            drawings.Distance.Visible = Settings.ESPDistance
        end
    end)
end)

--==============================================================================--
--       GIAO DIỆN CHÍNH 9 TAB + VUỐT TAB + KÉO CUỘN + KÉO THẢ KHUNG         --
--==============================================================================--
BodyHost = Instance.new("Frame")
BodyHost.Name = RandId(10)
BodyHost.Size = UDim2.new(1, 0, 1, 0)
BodyHost.BackgroundTransparency = 1
BodyHost.Visible = true
BodyHost.ZIndex = 21
BodyHost.Parent = IslandShell
BodyHost.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        BeginShellDrag(inp)
    end
end)

local function EnableHoldDragList(scrollFrame)
    local activeInput = nil
    local anchorPos = nil
    local anchorCanvasY = 0
    local holdingDrag = false

    scrollFrame.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            activeInput = inp
            anchorPos = inp.Position
            anchorCanvasY = scrollFrame.CanvasPosition.Y
            holdingDrag = false
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if activeInput and inp == activeInput and anchorPos then
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                local dy = inp.Position.Y - anchorPos.Y
                if math.abs(dy) > 5 then
                    holdingDrag = true
                end
                if holdingDrag then
                    local maxY = math.max(0, scrollFrame.AbsoluteCanvasSize.Y - scrollFrame.AbsoluteSize.Y)
                    local ny = math.clamp(anchorCanvasY - dy * 1.15, 0, maxY)
                    scrollFrame.CanvasPosition = Vector2.new(scrollFrame.CanvasPosition.X, ny)
                end
            end
        end
    end)

    local function EndHold(inp)
        if inp == activeInput then
            activeInput = nil
            anchorPos = nil
            holdingDrag = false
        end
    end
    scrollFrame.InputEnded:Connect(EndHold)
    UserInputService.InputEnded:Connect(EndHold)
end

local LeftMenuRail = Instance.new("ScrollingFrame")
LeftMenuRail.Name = RandId(10)
LeftMenuRail.Size = UDim2.new(0, 76, 1, -16)
LeftMenuRail.Position = UDim2.new(0, 8, 0, 8)
LeftMenuRail.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
LeftMenuRail.BackgroundTransparency = 0.54
LeftMenuRail.ScrollBarThickness = 2
LeftMenuRail.CanvasSize = UDim2.new(0, 0, 0, 0)
LeftMenuRail.AutomaticCanvasSize = Enum.AutomaticSize.Y
LeftMenuRail.ZIndex = 22
LeftMenuRail.Parent = BodyHost
Instance.new("UICorner", LeftMenuRail).CornerRadius = UDim.new(0, 18)
local railStroke = Instance.new("UIStroke")
railStroke.Color = Color3.fromRGB(145, 225, 255)
railStroke.Thickness = 1.2
railStroke.Transparency = 0.35
railStroke.Parent = LeftMenuRail
EnableHoldDragList(LeftMenuRail)

local LeftRailLayout = Instance.new("UIListLayout")
LeftRailLayout.Padding = UDim.new(0, 6)
LeftRailLayout.SortOrder = Enum.SortOrder.LayoutOrder
LeftRailLayout.Parent = LeftMenuRail

local ContentHost = Instance.new("Frame")
ContentHost.Name = RandId(10)
ContentHost.Size = UDim2.new(1, -94, 1, -16)
ContentHost.Position = UDim2.new(0, 88, 0, 8)
ContentHost.BackgroundTransparency = 1
ContentHost.ClipsDescendants = true
ContentHost.ZIndex = 22
ContentHost.Parent = BodyHost

local TopStrip = Instance.new("Frame")
TopStrip.Name = RandId(10)
TopStrip.Size = UDim2.new(1, 0, 0, 30)
TopStrip.Position = UDim2.new(0, 0, 0, 0)
TopStrip.BackgroundTransparency = 1
TopStrip.ZIndex = 23
TopStrip.Parent = ContentHost
TopStrip.InputBegan:Connect(BeginShellDrag)

local ModePill = Instance.new("Frame")
ModePill.Size = UDim2.new(1, -84, 1, 0)
ModePill.Position = UDim2.new(0, 0, 0, 0)
ModePill.ZIndex = 23
ModePill.Parent = TopStrip
DecorateTransparentGlass(ModePill, 99, 1.2, 0.46)

local ModeLabel = Instance.new("TextLabel")
ModeLabel.Size = UDim2.new(1, -10, 1, 0)
ModeLabel.Position = UDim2.new(0, 6, 0, 0)
ModeLabel.BackgroundTransparency = 1
ModeLabel.Text = "ZAKA v6.2 • ANTI MENU ON"
ModeLabel.Font = Enum.Font.GothamBlack
ModeLabel.TextSize = 9.5
ModeLabel.TextColor3 = Color3.fromRGB(245, 250, 255)
ModeLabel.TextTruncate = Enum.TextTruncate.AtEnd
ModeLabel.ZIndex = 24
ModeLabel.Parent = ModePill

local FishToggleBtn = Instance.new("TextButton")
FishToggleBtn.Name = RandId(10)
FishToggleBtn.Size = UDim2.new(0, 78, 1, 0)
FishToggleBtn.Position = UDim2.new(1, 0, 0, 0)
FishToggleBtn.AnchorPoint = Vector2.new(1, 0)
FishToggleBtn.Text = ""
FishToggleBtn.AutoButtonColor = false
FishToggleBtn.ZIndex = 24
FishToggleBtn.Parent = TopStrip
local fishCorner, fishStroke = DecorateTransparentGlass(FishToggleBtn, 99, 1.3, 0.44)
local fishScale = Instance.new("UIScale")
fishScale.Scale = 1
fishScale.Parent = FishToggleBtn

local FishTail = Instance.new("Frame")
FishTail.Size = UDim2.new(0, 9, 0, 11)
FishTail.Position = UDim2.new(0, 9, 0.5, 0)
FishTail.AnchorPoint = Vector2.new(0.5, 0.5)
FishTail.BackgroundColor3 = Color3.fromRGB(115, 225, 255)
FishTail.BorderSizePixel = 0
FishTail.ZIndex = 25
FishTail.Parent = FishToggleBtn
Instance.new("UICorner", FishTail).CornerRadius = UDim.new(0, 6)

local FishBody = Instance.new("Frame")
FishBody.Size = UDim2.new(0, 20, 0, 13)
FishBody.Position = UDim2.new(0, 20, 0.5, 0)
FishBody.AnchorPoint = Vector2.new(0.5, 0.5)
FishBody.BackgroundColor3 = Color3.fromRGB(165, 238, 255)
FishBody.BorderSizePixel = 0
FishBody.ZIndex = 26
FishBody.Parent = FishToggleBtn
Instance.new("UICorner", FishBody).CornerRadius = UDim.new(1, 0)

local FishActionText = Instance.new("TextLabel")
FishActionText.Size = UDim2.new(0, 40, 1, 0)
FishActionText.Position = UDim2.new(1, -5, 0, 0)
FishActionText.AnchorPoint = Vector2.new(1, 0)
FishActionText.BackgroundTransparency = 1
FishActionText.Text = "Đóng"
FishActionText.Font = Enum.Font.GothamBold
FishActionText.TextSize = 9.5
FishActionText.TextColor3 = Color3.fromRGB(240, 250, 255)
FishActionText.ZIndex = 26
FishActionText.Parent = FishToggleBtn

task.spawn(function()
    local t = 0
    while FishToggleBtn.Parent and ScreenGui.Parent do
        t = t + 0.24
        local wag = math.sin(t) * 24
        FishTail.Rotation = wag
        FishBody.Rotation = -wag * 0.35
        task.wait(0.03)
    end
end)

local MainPanel = Instance.new("Frame")
MainPanel.Name = RandId(10)
MainPanel.Size = UDim2.new(1, 0, 1, -34)
MainPanel.Position = UDim2.new(0, 0, 0, 34)
MainPanel.BackgroundTransparency = 1
MainPanel.Visible = true
MainPanel.ZIndex = 22
MainPanel.Parent = ContentHost

local SearchBoxShell = Instance.new("Frame")
SearchBoxShell.Size = UDim2.new(1, 0, 0, 26)
SearchBoxShell.Position = UDim2.new(0, 0, 0, 0)
SearchBoxShell.ZIndex = 23
SearchBoxShell.Parent = MainPanel
DecorateTransparentGlass(SearchBoxShell, 99, 1.15, 0.50)

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -14, 1, 0)
SearchInput.Position = UDim2.new(0, 8, 0, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.PlaceholderText = "🔍 Tìm chức năng Zaka v6.2..."
SearchInput.PlaceholderColor3 = Color3.fromRGB(155, 175, 205)
SearchInput.Text = ""
SearchInput.TextColor3 = Color3.fromRGB(245, 250, 255)
SearchInput.Font = Enum.Font.Gotham
SearchInput.TextSize = 10
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.ClearTextOnFocus = false
SearchInput.ZIndex = 24
SearchInput.Parent = SearchBoxShell

local TopTabsBar = Instance.new("ScrollingFrame")
TopTabsBar.Name = RandId(10)
TopTabsBar.Size = UDim2.new(1, 0, 0, 30)
TopTabsBar.Position = UDim2.new(0, 0, 0, 30)
TopTabsBar.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
TopTabsBar.BackgroundTransparency = 0.56
TopTabsBar.ScrollBarThickness = 0
TopTabsBar.CanvasSize = UDim2.new(0, 0, 0, 0)
TopTabsBar.AutomaticCanvasSize = Enum.AutomaticSize.X
TopTabsBar.ZIndex = 23
TopTabsBar.Parent = MainPanel
Instance.new("UICorner", TopTabsBar).CornerRadius = UDim.new(1, 0)
local topBarStroke = Instance.new("UIStroke")
topBarStroke.Color = Color3.fromRGB(130, 225, 255)
topBarStroke.Thickness = 1.1
topBarStroke.Transparency = 0.35
topBarStroke.Parent = TopTabsBar

local TopTabsLayout = Instance.new("UIListLayout")
TopTabsLayout.FillDirection = Enum.FillDirection.Horizontal
TopTabsLayout.Padding = UDim.new(0, 5)
TopTabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
TopTabsLayout.Parent = TopTabsBar

local PagesContainer = Instance.new("Frame")
PagesContainer.Name = RandId(10)
PagesContainer.Size = UDim2.new(1, 0, 1, -65)
PagesContainer.Position = UDim2.new(0, 0, 0, 64)
PagesContainer.BackgroundTransparency = 1
PagesContainer.ClipsDescendants = true
PagesContainer.ZIndex = 22
PagesContainer.Parent = MainPanel

local TabsMeta = {
    {Name = "Combat",   Icon = "⚔"},
    {Name = "Hitbox",   Icon = "🎯"},
    {Name = "Visual",   Icon = "✦"},
    {Name = "Move",     Icon = "🏃"},
    {Name = "Soul/TP",  Icon = "👻"},
    {Name = "World",    Icon = "◈"},
    {Name = "Troll",    Icon = "⚡"},
    {Name = "Macros",   Icon = "⚙"},
    {Name = "Setting",  Icon = "🛠"},
}

local TabBtns = {}
local TabPages = {}
local CardsList = {}
local CurrentTabIdx = 1
local holdingTabSelect = false
local activeTabPointer = nil

local function SelectTab(newIdx)
    if newIdx == CurrentTabIdx or not TabBtns[newIdx] then return end
    local prev = TabBtns[CurrentTabIdx]
    local curr = TabBtns[newIdx]

    TweenService:Create(prev.btn, TweenInfo.new(0.16, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, 68, 1, -4),
        BackgroundTransparency = 0.56,
        TextColor3 = Color3.fromRGB(180, 198, 224)
    }):Play()
    TweenService:Create(prev.stroke, TweenInfo.new(0.14), {Transparency = 0.35}):Play()

    TweenService:Create(curr.btn, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 78, 1, -2),
        BackgroundTransparency = 0.24,
        TextColor3 = Color3.new(1, 1, 1)
    }):Play()
    TweenService:Create(curr.stroke, TweenInfo.new(0.16), {Transparency = 0.04}):Play()

    TabPages[CurrentTabIdx].Visible = false
    local nextPage = TabPages[newIdx]
    nextPage.Visible = true
    nextPage.Position = UDim2.new(newIdx > CurrentTabIdx and 0.06 or -0.06, 0, 0, 0)
    TweenService:Create(nextPage, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()
    CurrentTabIdx = newIdx
    SearchInput.Text = ""
end

local function TrySelectTabAtScreenPos(screenPos)
    for idx, entry in ipairs(TabBtns) do
        local b = entry.btn
        local p = b.AbsolutePosition
        local s = b.AbsoluteSize
        if screenPos.X >= p.X - 4 and screenPos.X <= p.X + s.X + 4 and screenPos.Y >= p.Y - 8 and screenPos.Y <= p.Y + s.Y + 8 then
            SelectTab(idx)
            break
        end
    end
end

TopTabsBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        holdingTabSelect = true
        activeTabPointer = inp
        TrySelectTabAtScreenPos(inp.Position)
    end
end)

UserInputService.InputChanged:Connect(function(inp)
    if holdingTabSelect and inp == activeTabPointer then
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            TrySelectTabAtScreenPos(inp.Position)
        end
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp == activeTabPointer then
        holdingTabSelect = false
        activeTabPointer = nil
    end
end)

local swipeStartPos = nil
local swipePointer = nil
PagesContainer.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        swipeStartPos = inp.Position
        swipePointer = inp
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if swipePointer and inp == swipePointer and swipeStartPos then
        local dx = inp.Position.X - swipeStartPos.X
        local dy = math.abs(inp.Position.Y - swipeStartPos.Y)
        if math.abs(dx) > 55 and dy < 45 then
            if dx < 0 and CurrentTabIdx < #TabsMeta then
                SelectTab(CurrentTabIdx + 1)
            elseif dx > 0 and CurrentTabIdx > 1 then
                SelectTab(CurrentTabIdx - 1)
            end
        end
        swipeStartPos = nil
        swipePointer = nil
    end
end)

local function MakeLiquidCard(parent, titleText, defaultState, callback, buildSubInputs)
    local baseH = 38
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -4, 0, baseH)
    card.ClipsDescendants = true
    card.ZIndex = 23
    card.Parent = parent

    local cCorner, cStroke = DecorateTransparentGlass(card, 18, 1.15, 0.52)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = card

    local hitArea = Instance.new("TextButton")
    hitArea.Size = UDim2.new(1, -52, 0, baseH)
    hitArea.BackgroundTransparency = 1
    hitArea.Text = ""
    hitArea.ZIndex = 24
    hitArea.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -14, 1, 0)
    lbl.Position = UDim2.new(0, 9, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = titleText .. (buildSubInputs and "  ⚙▾" or "")
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextColor3 = Color3.fromRGB(242, 248, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 25
    lbl.Parent = hitArea

    local enabled = defaultState or false
    local swBg = Instance.new("TextButton")
    swBg.Size = UDim2.new(0, 38, 0, 20)
    swBg.Position = UDim2.new(1, -9, 0, 9)
    swBg.AnchorPoint = Vector2.new(1, 0)
    swBg.BackgroundColor3 = enabled and Color3.fromRGB(0, 185, 255) or Color3.fromRGB(36, 44, 62)
    swBg.BackgroundTransparency = 0.25
    swBg.Text = ""
    swBg.ZIndex = 25
    swBg.Parent = card
    Instance.new("UICorner", swBg).CornerRadius = UDim.new(1, 0)

    local swDot = Instance.new("Frame")
    swDot.Size = UDim2.new(0, 14, 0, 14)
    swDot.Position = enabled and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    swDot.BackgroundColor3 = Color3.new(1, 1, 1)
    swDot.ZIndex = 26
    swDot.Parent = swBg
    Instance.new("UICorner", swDot).CornerRadius = UDim.new(1, 0)

    hitArea.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(cScale, T_TENSION, {Scale = 1.03}):Play()
            TweenService:Create(cCorner, T_TENSION, {CornerRadius = UDim.new(0, 22)}):Play()
            TweenService:Create(cStroke, T_TENSION, {Transparency = 0.05}):Play()
        end
    end)

    hitArea.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(cScale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(cCorner, T_SPRING, {CornerRadius = UDim.new(0, 18)}):Play()
            TweenService:Create(cStroke, T_SPRING, {Transparency = 0.22}):Play()
        end
    end)

    swBg.MouseButton1Click:Connect(function()
        enabled = not enabled
        TweenService:Create(swBg, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
            BackgroundColor3 = enabled and Color3.fromRGB(0, 185, 255) or Color3.fromRGB(36, 44, 62)
        }):Play()
        TweenService:Create(swDot, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = enabled and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        }):Play()
        if callback then SafeRun(callback, enabled) end
    end)

    local subHolder = Instance.new("Frame")
    subHolder.Size = UDim2.new(1, -18, 0, 0)
    subHolder.Position = UDim2.new(0, 9, 0, 40)
    subHolder.BackgroundTransparency = 1
    subHolder.Visible = false
    subHolder.ZIndex = 24
    subHolder.Parent = card

    local subLayout = Instance.new("UIListLayout")
    subLayout.Padding = UDim.new(0, 4)
    subLayout.Parent = subHolder

    local expandedCard = false
    local fullH = baseH
    if buildSubInputs then
        fullH = baseH + buildSubInputs(subHolder) + 10
    end

    hitArea.MouseButton1Click:Connect(function()
        if not buildSubInputs then return end
        expandedCard = not expandedCard
        subHolder.Visible = true
        TweenService:Create(card, TweenInfo.new(0.30, Enum.EasingStyle.Quint), {
            Size = UDim2.new(1, -4, 0, expandedCard and fullH or baseH)
        }):Play()
    end)

    table.insert(CardsList, {Frame = card, Key = titleText:lower(), Page = parent})
    return card
end

local function MakeSubBox(subParent, hintText, initVal, onCommit)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 15)
    lbl.BackgroundTransparency = 1
    lbl.Text = hintText
    lbl.TextColor3 = Color3.fromRGB(185, 200, 225)
    lbl.TextSize = 9.5
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.Gotham
    lbl.ZIndex = 25
    lbl.Parent = subParent

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 23)
    box.BackgroundColor3 = Color3.fromRGB(12, 17, 28)
    box.BackgroundTransparency = 0.25
    box.Text = tostring(initVal)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.TextSize = 10.5
    box.Font = Enum.Font.GothamBold
    box.ZIndex = 25
    box.Parent = subParent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

    box.FocusLost:Connect(function()
        SafeRun(onCommit, box.Text)
    end)
    return 42
end

for idx, meta in ipairs(TabsMeta) do
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(0, 68, 1, -4)
    tBtn.Text = meta.Icon .. " " .. meta.Name
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 9.5
    tBtn.TextColor3 = Color3.fromRGB(180, 198, 224)
    tBtn.AutoButtonColor = false
    tBtn.ZIndex = 23
    tBtn.Parent = TopTabsBar
    local _, tStr = DecorateTransparentGlass(tBtn, 99, 1.15, 0.56)

    tBtn.MouseButton1Click:Connect(function()
        SelectTab(idx)
    end)

    local pg = Instance.new("ScrollingFrame")
    pg.Name = RandId(10)
    pg.Size = UDim2.new(1, 0, 1, 0)
    pg.BackgroundTransparency = 1
    pg.ScrollBarThickness = 2
    pg.ScrollBarImageColor3 = Color3.fromRGB(130, 220, 255)
    pg.Visible = (idx == 1)
    pg.CanvasSize = UDim2.new(0, 0, 0, 0)
    pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pg.ZIndex = 22
    pg.Parent = PagesContainer
    EnableHoldDragList(pg)

    local pgLayout = Instance.new("UIListLayout")
    pgLayout.Padding = UDim.new(0, 6)
    pgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pgLayout.Parent = pg

    if idx == 1 then
        MakeLiquidCard(pg, "Aimbot Tâm Chuẩn + Mượt Cao", false, function(v)
            Settings.Aimbot = v
            if not v then lockedAimPlayer = nil end
            SyncAllFloatingButtonStates()
        end, function(sub)
            return MakeSubBox(sub, "FOV (20-500), Độ mượt (0.15-1.0):", Settings.AimbotFOV .. ", " .. Settings.AimbotSmooth, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then
                    Settings.AimbotFOV = math.clamp(tonumber(sp[1]), 20, 500)
                    if FOVCircle then FOVCircle.Radius = Settings.AimbotFOV end
                end
                if tonumber(sp[2]) then Settings.AimbotSmooth = math.clamp(tonumber(sp[2]), 0.15, 1.0) end
            end)
        end)
        MakeLiquidCard(pg, "Aimbot Quái Khi Cầm Súng / Vũ Khí", false, function(v) Settings.GunMobAimbot = v end, function(sub)
            return MakeSubBox(sub, "Bán kính khóa quái khi cầm súng (40-500):", Settings.GunMobFOV, function(txt)
                local n = tonumber(txt)
                if n then Settings.GunMobFOV = math.clamp(n, 40, 500) end
            end)
        end)
        MakeLiquidCard(pg, "Tự Động Chuyển Mục Tiêu Kế Tiếp", true, function(v)
            Settings.AimbotAutoSwitch = v
            lockedAimPlayer = nil
        end, function(sub)
            return MakeSubBox(sub, "Bù cao/thấp vùng Đầu (-1 đến 1.5):", Settings.AimbotHeadOffset, function(txt)
                local n = tonumber(txt)
                if n then Settings.AimbotHeadOffset = math.clamp(n, -1, 1.5) end
            end)
        end)
        MakeLiquidCard(pg, "Nút Nổi Aimbot Trên Màn Hình", false, function(v)
            Settings.AimbotButtonEnabled = v
            AimbotFloatBtn.Visible = v
        end)
        MakeLiquidCard(pg, "Silent Aim Engine", false, function(v) Settings.SilentAim = v end)
        MakeLiquidCard(pg, "Auto Clicker / Fast Attack", false, function(v) SetAutoClicker(v) end, function(sub)
            return MakeSubBox(sub, "Độ trễ Click (0.01 - 1s):", Settings.ClickDelay, function(txt)
                local n = tonumber(txt)
                if n then Settings.ClickDelay = math.clamp(n, 0.01, 1) end
            end)
        end)
        MakeLiquidCard(pg, "Target Strafe (Xoay vòng địch)", false, function(v) SetTargetStrafe(v) end, function(sub)
            return MakeSubBox(sub, "Khoảng cách (4-30), Tốc độ (1-25):", Settings.StrafeDistance .. ", " .. Settings.StrafeSpeed, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.StrafeDistance = math.clamp(tonumber(sp[1]), 4, 30) end
                if tonumber(sp[2]) then Settings.StrafeSpeed = math.clamp(tonumber(sp[2]), 1, 25) end
            end)
        end)
        MakeLiquidCard(pg, "Radar Kẻ Địch Gần Nhất", false, function(v) SetClosestEnemyRadar(v) end)
        MakeLiquidCard(pg, "Nút Nổi Lướt Né Sang Ngang", false, function(v)
            Settings.DodgeButtonEnabled = v
            DodgeFloatBtn.Visible = v
        end)
        MakeLiquidCard(pg, "KillAura (Chém tự động xung quanh)", false, function(v) Settings.KillAura = v end, function(sub)
            return MakeSubBox(sub, "Bán kính KillAura (5 - 60 studs):", Settings.KillAuraRadius, function(txt)
                local n = tonumber(txt)
                if n then Settings.KillAuraRadius = math.clamp(n, 5, 60) end
            end)
        end)

    elseif idx == 2 then
        MakeLiquidCard(pg, "Mở rộng Hitbox Đầu (Head)", false, function(v) Settings.HitboxHead = v end, function(sub)
            return MakeSubBox(sub, "Kích thước đầu (2 - 50):", Settings.HeadSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.HeadSize = math.clamp(n, 2, 50) end
            end)
        end)
        MakeLiquidCard(pg, "Mở rộng Hitbox Thân (Torso)", false, function(v) Settings.HitboxTorso = v end, function(sub)
            return MakeSubBox(sub, "Kích thước Thân (X, Y, Z):", "4, 6, 4", function(txt)
                local s = string.split(txt, ",")
                if #s >= 3 then Settings.TorsoSize = Vector3.new(tonumber(s[1]) or 4, tonumber(s[2]) or 6, tonumber(s[3]) or 4) end
            end)
        end)
        MakeLiquidCard(pg, "Mở rộng Hitbox Vũ Khí / Súng / Melee", false, function(v) Settings.HitboxWeapon = v end, function(sub)
            return MakeSubBox(sub, "Kích thước Tool/Súng (1 - 30):", Settings.WeaponSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.WeaponSize = math.clamp(n, 1, 30) end
            end)
        end)
        MakeLiquidCard(pg, "Mở rộng Hitbox Tay Chân (Limb)", false, function(v) Settings.HitboxLimb = v end, function(sub)
            return MakeSubBox(sub, "Kích thước Tay Chân (1 - 25):", Settings.LimbSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.LimbSize = math.clamp(n, 1, 25) end
            end)
        end)
        MakeLiquidCard(pg, "Độ trong suốt Hitbox", false, function(v) Settings.HitboxTransparent = v and 0.5 or 0 end, function(sub)
            return MakeSubBox(sub, "Trong suốt (0 - 0.95):", Settings.HitboxTransparent, function(txt)
                local n = tonumber(txt)
                if n then Settings.HitboxTransparent = math.clamp(n, 0, 0.95) end
            end)
        end)
        MakeLiquidCard(pg, "Reset Mọi Hitbox Về Mặc Định", false, function(v)
            if v then Settings.HitboxHead = false; Settings.HitboxTorso = false; Settings.HitboxWeapon = false; Settings.HitboxLimb = false end
        end)

    elseif idx == 3 then
        MakeLiquidCard(pg, "ESP Box (Khung người chơi)", false, function(v) Settings.ESP = v; SyncAllFloatingButtonStates() end, function(sub)
            return MakeSubBox(sub, "Khoảng cách tối đa ESP (mét):", Settings.ESPMaxDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.ESPMaxDist = n end
            end)
        end)
        MakeLiquidCard(pg, "Nút Nổi ESP Trên Màn Hình", false, function(v)
            Settings.EspButtonEnabled = v
            EspFloatBtn.Visible = v
        end)
        MakeLiquidCard(pg, "Chams Wallhack Fill Color", false, function(v) Settings.Chams = v end, function(sub)
            return MakeSubBox(sub, "Màu RGB (R, G, B, ví dụ 0, 235, 190):", "0, 215, 255", function(txt)
                local s = string.split(txt, ",")
                if #s >= 3 then
                    Settings.ChamsColor = Color3.fromRGB(math.clamp(tonumber(s[1]) or 0, 0, 255), math.clamp(tonumber(s[2]) or 215, 0, 255), math.clamp(tonumber(s[3]) or 255, 0, 255))
                end
            end)
        end)
        MakeLiquidCard(pg, "Custom Crosshair (Tâm ngắm)", false, function(v) Settings.CustomCrosshair = v end, function(sub)
            return MakeSubBox(sub, "Kích thước tâm ngắm (4 - 40):", Settings.CrosshairSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.CrosshairSize = math.clamp(n, 4, 40) end
            end)
        end)
        MakeLiquidCard(pg, "Hiệu Ứng Sóng Năng Lượng Thông Minh", true, function(v) Settings.SmartAuraPulse = v end)
        MakeLiquidCard(pg, "Hiệu Ứng Kính Thở Nhịp Điệu", true, function(v) Settings.GlassBreathing = v end)
        MakeLiquidCard(pg, "Fullbright & Xóa Sương Mù", false, function(v)
            Settings.Fullbright = v
            pcall(function() Lighting.FogEnd = v and 1e6 or OriginalFogEnd end)
            ApplyLightingStates()
        end)
        MakeLiquidCard(pg, "FOV Changer (Đổi góc nhìn)", false, function(v) Settings.FOVChanger = v end, function(sub)
            return MakeSubBox(sub, "Góc nhìn FOV (50 - 120):", Settings.FOVValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.FOVValue = math.clamp(n, 50, 120) end
            end)
        end)
        MakeLiquidCard(pg, "Viền Kính Cầu Vồng Liquid", false, function(v) Settings.RainbowGlass = v end)
        MakeLiquidCard(pg, "Tự Tối Ưu FPS Khi Đông Người", false, function(v) Settings.SmartCrowdFPS = v end)
        MakeLiquidCard(pg, "Viền Kính Đổi Màu Theo Thông Báo", true, function(v) Settings.ReactiveGlassColor = v end)

    elseif idx == 4 then
        MakeLiquidCard(pg, "Tăng Tốc Chạy (Speed Mượt & Ổn Định)", false, function(v) SetSpeed(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ chạy (16 - 500):", Settings.SpeedValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.SpeedValue = math.clamp(n, 16, 500) SyncAllFloatingButtonStates() end
            end)
        end)
        MakeLiquidCard(pg, "Auto Sprint Khi Di Chuyển", false, function(v) Settings.AutoSprint = v end)
        MakeLiquidCard(pg, "Xuyên Tường Kéo Qua Tường (Anti Cao)", false, function(v) SetWallPullTP(v) end, function(sub)
            return MakeSubBox(sub, "Độ sâu kéo qua tường (2 - 18 studs):", Settings.WallPullDepth, function(txt)
                local n = tonumber(txt)
                if n then Settings.WallPullDepth = math.clamp(n, 2, 18) end
            end)
        end)
        MakeLiquidCard(pg, "Đá Người Khác Văng Xa Khi Tới Gần", false, function(v) SetAntiApproachFling(v) end, function(sub)
            return MakeSubBox(sub, "Bán kính (3-35), Lực đá văng (40-600):", Settings.ApproachRadius .. ", " .. Settings.ApproachFlingPower, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.ApproachRadius = math.clamp(tonumber(sp[1]), 3, 35) end
                if tonumber(sp[2]) then Settings.ApproachFlingPower = math.clamp(tonumber(sp[2]), 40, 600) end
            end)
        end)
        MakeLiquidCard(pg, "Fly 360° Cảm Ứng Ổn Định", false, function(v) SetFly(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ bay (5-260), Phản hồi (10-40):", Settings.FlySpeed .. ", " .. Settings.FlySmooth, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.FlySpeed = math.clamp(tonumber(sp[1]), 5, 260) end
                if tonumber(sp[2]) then Settings.FlySmooth = math.clamp(tonumber(sp[2]), 10, 40) end
                SyncAllFloatingButtonStates()
            end)
        end)
        MakeLiquidCard(pg, "Sàn Đứng Trên Không (Air Platform)", false, function(v) SetAirPlatform(v) end)
        MakeLiquidCard(pg, "Noclip (Đi xuyên tường thường)", false, function(v) SetNoclip(v) end)
        MakeLiquidCard(pg, "High Jump & Infinite Jump", false, function(v) Settings.HighJump = v; Settings.InfiniteJump = v end, function(sub)
            return MakeSubBox(sub, "Độ cao nhảy (50 - 500):", Settings.JumpPower, function(txt)
                local n = tonumber(txt)
                if n then Settings.JumpPower = math.clamp(n, 50, 500) end
            end)
        end)
        MakeLiquidCard(pg, "Spider Climb / Water Walk / Bhop", false, function(v)
            SetSpiderClimb(v); SetWaterWalk(v); Settings.Bhop = v
        end)
        MakeLiquidCard(pg, "Nút Nổi Fly / Speed / Hồn / Lướt", false, function(v)
            FlyFloatBtn.Visible = v; SpeedFloatBtn.Visible = v; SoulFloatBtn.Visible = v; DashFloatBtn.Visible = v
        end)

    elseif idx == 5 then
        MakeLiquidCard(pg, "Xuất Hồn / Nhập Hồn Có Hiệu Ứng VFX", false, function(v) SetSoulMode(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ bay hồn (10-250), Nhạy xoay (0.1-1):", Settings.SoulSpeed .. ", " .. Settings.SoulSensitivity, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.SoulSpeed = math.clamp(tonumber(sp[1]), 10, 250) end
                if tonumber(sp[2]) then Settings.SoulSensitivity = math.clamp(tonumber(sp[2]), 0.1, 1) end
            end)
        end)
        MakeLiquidCard(pg, "Hiệu Ứng Sóng & Bóng Hồn VFX", true, function(v) Settings.SoulVFXEnabled = v end)
        MakeLiquidCard(pg, "Nhập Hồn Tại Vị Trí Hồn Đang Đứng", false, function(v)
            if v then ReturnSoulToBody(true) end
        end)
        MakeLiquidCard(pg, "Nhập Hồn Về Lại Xác Cũ", false, function(v)
            if v then ReturnSoulToBody(false) end
        end)
        MakeLiquidCard(pg, "Bring Người Chơi Lại Trước Mặt", false, function(v) SetBringPlayer(v) end, function(sub)
            return MakeSubBox(sub, "Khoảng cách đứng trước mặt (2 - 25):", Settings.BringPlayerDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.BringPlayerDist = math.clamp(n, 2, 25) end
            end)
        end)
        MakeLiquidCard(pg, "Touch TP (Chạm đâu Tele đó)", false, function(v) SetTouchTP(v) end)

    elseif idx == 6 then
        MakeLiquidCard(pg, "Bring Quái / NPC Lại Gần", false, function(v) SetBringNPC(v) end, function(sub)
            return MakeSubBox(sub, "Khoảng cách đứng trước mặt (1 - 25):", Settings.BringNPCDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.BringNPCDist = math.clamp(n, 1, 25) end
            end)
        end)
        MakeLiquidCard(pg, "Bring Mod / Vật Phẩm Rơi Lại Gần", false, function(v) SetBringMod(v) end, function(sub)
            return MakeSubBox(sub, "Khoảng cách gom Mod/Item (1 - 25):", Settings.BringModDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.BringModDist = math.clamp(n, 1, 25) end
            end)
        end)
        MakeLiquidCard(pg, "Gravity Modifier (Chỉnh trọng lực)", false, function(v) Settings.GravityMod = v end, function(sub)
            return MakeSubBox(sub, "Trọng lực (0 - 500):", Settings.GravityValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.GravityValue = math.clamp(n, 0, 500) end
            end)
        end)
        MakeLiquidCard(pg, "Chỉnh Giờ Bản Đồ (0 - 24h)", false, function(v)
            if v then pcall(function() Lighting.ClockTime = Settings.ClockTimeValue end) end
        end, function(sub)
            return MakeSubBox(sub, "Giờ trong game (0 - 24):", Settings.ClockTimeValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.ClockTimeValue = math.clamp(n, 0, 24) pcall(function() Lighting.ClockTime = Settings.ClockTimeValue end) end
            end)
        end)
        MakeLiquidCard(pg, "Instant Interact & Auto Collect", false, function(v)
            Settings.InstantInteract = v; Settings.AutoCollectItems = v
            if v then
                pcall(function()
                    for _, pr in ipairs(Workspace:GetChildren()) do
                        if pr:IsA("ProximityPrompt") then pr.HoldDuration = 0 pcall(function() fireproximityprompt(pr) end) end
                    end
                end)
            end
        end)
        MakeLiquidCard(pg, "Server Rejoin Nhanh", false, function(v)
            if v then pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end
        end)

    elseif idx == 7 then
        MakeLiquidCard(pg, "Spam Chat Tự Động", false, function(v) SetChatSpammer(v) end, function(sub)
            return MakeSubBox(sub, "Nội dung | Giãn cách giây (0.5 - 15):", Settings.SpamMessage .. " | " .. Settings.SpamDelay, function(txt)
                local sp = string.split(txt, "|")
                if sp[1] and sp[1] ~= "" then Settings.SpamMessage = string.match(sp[1], "^%s*(.-)%s*$") end
                if sp[2] and tonumber(sp[2]) then Settings.SpamDelay = math.clamp(tonumber(sp[2]), 0.5, 15) end
            end)
        end)
        MakeLiquidCard(pg, "Fling Aura Quanh Nhân Vật", false, function(v) SetFlingAura(v) end, function(sub)
            return MakeSubBox(sub, "Bán kính (4-35), Lực (200-3000):", Settings.FlingAuraRadius .. ", " .. Settings.FlingSpinPower, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.FlingAuraRadius = math.clamp(tonumber(sp[1]), 4, 35) end
                if tonumber(sp[2]) then Settings.FlingSpinPower = math.clamp(tonumber(sp[2]), 200, 3000) end
            end)
        end)
        MakeLiquidCard(pg, "Invisible (Tàng hình nhân vật)", false, function(v)
            Settings.Invisible = v
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") or p:IsA("Decal") then p.Transparency = v and 1 or 0 end
                    end
                end
            end)
        end)
        MakeLiquidCard(pg, "Fling Player Xung Quanh", false, function(v)
            Settings.FlingMe = v
            pcall(function()
                local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if root then root.AssemblyAngularVelocity = v and Vector3.new(0, Settings.FlingSpinPower, 0) or Vector3.zero end
            end)
        end, function(sub)
            return MakeSubBox(sub, "Lực xoay Fling (100 - 3000):", Settings.FlingSpinPower, function(txt)
                local n = tonumber(txt)
                if n then Settings.FlingSpinPower = math.clamp(n, 100, 3000) end
            end)
        end)
        MakeLiquidCard(pg, "Headless Nhân Vật", false, function(v)
            Settings.HeadlessMode = v
            pcall(function()
                local head = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
                if head then head.Transparency = v and 1 or 0 end
            end)
        end)
        MakeLiquidCard(pg, "Reset Mọi Hiệu Ứng Troll", false, function(v)
            if v then
                Settings.ChatSpammer = false; Settings.Invisible = false; Settings.FlingMe = false; Settings.FakeLag = false; Settings.AntiApproachFling = false
                SetFlingAura(false)
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if root then root.Anchored = false; root.AssemblyAngularVelocity = Vector3.zero end
                end)
            end
        end)

    elseif idx == 8 then
        MakeLiquidCard(pg, "Lướt Nhanh 1 Lần (Quick Dash)", false, function(v)
            if v then PerformDirectionalDash(Settings.DashDistance, 0) end
        end, function(sub)
            return MakeSubBox(sub, "Khoảng cách lướt (6 - 90 studs):", Settings.DashDistance, function(txt)
                local n = tonumber(txt)
                if n then Settings.DashDistance = math.clamp(n, 6, 90); SyncAllFloatingButtonStates() end
            end)
        end)
        MakeLiquidCard(pg, "Combo Tốc Độ + Auto Sprint + AirStep", false, function(v)
            SetSpeed(v); Settings.AutoSprint = v; SetAirPlatform(v)
        end)
        MakeLiquidCard(pg, "Combo Combat (Aimbot + Crosshair)", false, function(v)
            Settings.Aimbot = v; Settings.CustomCrosshair = v; SyncAllFloatingButtonStates()
        end)
        MakeLiquidCard(pg, "Cảnh Báo Máu Thấp Thông Minh", true, function(v) Settings.SmartLowHpAlert = v end)

    elseif idx == 9 then
        MakeLiquidCard(pg, "Anti-Hide / Chống Ép Ẩn Menu", true, function(v)
            Settings.AntiMenuHide = v
            if v then
                MountScreenGuiNow()
                IslandShell.Visible = true
                BodyHost.Visible = isExpanded
            end
        end)
        MakeLiquidCard(pg, "Anti-Destroy / Tự Gắn Lại Menu", true, function(v)
            Settings.AntiMenuDestroy = v
            if v then MountScreenGuiNow() end
        end)
        MakeLiquidCard(pg, "Anti-Overlap / Khóa DisplayOrder Cao", true, function(v)
            Settings.AntiMenuLockTopOrder = v
            if v and ScreenGui then ScreenGui.DisplayOrder = 2147483647 end
        end)
        MakeLiquidCard(pg, "Ép Gắn Lại Menu Ngay Lập Tức", false, function(v)
            if v then
                MountScreenGuiNow()
                CleanupOldMenus()
                isExpanded = true
                WaveLayer.Visible = false
                AlertLayer.Visible = false
                BodyHost.Visible = true
                IslandShell.Visible = true
                IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
                IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
            end
        end)
        MakeLiquidCard(pg, "Đổi kích thước Menu (Nhỏ/Vừa)", false, nil, function(sub)
            return MakeSubBox(sub, "W, H (mặc định gọn: 454, 382):", "454, 382", function(txt)
                local s = string.split(txt, ",")
                if #s >= 2 and isExpanded then
                    EXPAND_W = math.clamp(tonumber(s[1]) or 454, 360, 720)
                    EXPAND_H = math.clamp(tonumber(s[2]) or 382, 300, 620)
                    TweenService:Create(IslandShell, T_SPRING, {
                        Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
                    }):Play()
                end
            end)
        end)
        MakeLiquidCard(pg, "Test thông báo 'A rá a rá' khi hạ gục", false, function(v)
            if v then ShowSmartBanner("kill", "A rá a rá! Hạ gục mục tiêu", 2.4, nil, Color3.fromRGB(95, 240, 165)) end
        end)
        MakeLiquidCard(pg, "Test đếm ngược hồi sinh", false, function(v)
            if v then BeginDeathCountdown() end
        end)
        MakeLiquidCard(pg, "Xoá Giao Diện Sạch (Safe Unload)", false, function(v)
            if v then
                manualUnloadRequested = true
                SetSoulMode(false); SetFly(false); SetSpeed(false); SetWallPullTP(false); SetAntiApproachFling(false); SetAirPlatform(false); SetFlingAura(false)
                pcall(function() ScreenGui:Destroy() end)
            end
        end)
    end

    table.insert(TabBtns, {btn = tBtn, stroke = tStr})
    table.insert(TabPages, pg)
end

TabBtns[1].btn.Size = UDim2.new(0, 78, 1, -2)
TabBtns[1].btn.BackgroundTransparency = 0.24
TabBtns[1].btn.TextColor3 = Color3.new(1, 1, 1)
TabBtns[1].stroke.Transparency = 0.04

SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(SearchInput.Text)
    for _, entry in ipairs(CardsList) do
        if entry.Page.Visible then
            entry.Frame.Visible = (q == "" or string.find(entry.Key, q, 1, true) ~= nil)
        end
    end
end)

--==============================================================================--
--       MODULE DOORS NÂNG CAO: FULLBRIGHT + CHUI ĐẤT SÂU + QUÉT RỘNG + AIM     --
--==============================================================================--
local DoorsPanel = Instance.new("ScrollingFrame")
DoorsPanel.Name = RandId(10)
DoorsPanel.Size = UDim2.new(1, 0, 1, -34)
DoorsPanel.Position = UDim2.new(0, 0, 0, 34)
DoorsPanel.BackgroundTransparency = 1
DoorsPanel.ScrollBarThickness = 2
DoorsPanel.ScrollBarImageColor3 = Color3.fromRGB(130, 220, 255)
DoorsPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
DoorsPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
DoorsPanel.Visible = false
DoorsPanel.ZIndex = 22
DoorsPanel.Parent = ContentHost
EnableHoldDragList(DoorsPanel)

local DoorsListLayout = Instance.new("UIListLayout")
DoorsListLayout.Padding = UDim.new(0, 6)
DoorsListLayout.SortOrder = Enum.SortOrder.LayoutOrder
DoorsListLayout.Parent = DoorsPanel

local espFolder = Instance.new("Folder")
espFolder.Name = RandId(12)
espFolder.Parent = ScreenGui

local doorEspOn, itemEspOn, entityEspOn, entityAlertOn = false, false, false, false
local alertedMobKeys = {}
local activeDoorsMobPositions = {}

local function ClearEspByCat(cat)
    for _, ch in ipairs(espFolder:GetChildren()) do
        if ch:GetAttribute("Cat") == cat then
            pcall(function() ch:Destroy() end)
        end
    end
end

local function TagEspObject(target, anchor, txt, col, cat)
    if not target or not anchor or not anchor.Parent then return end
    if target:FindFirstChild("_ZK_LIQ_ESP_") then return end

    local hl = Instance.new("Highlight")
    hl.Name = "_ZK_LIQ_ESP_"
    hl.FillColor = col
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.55
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = target
    hl:SetAttribute("Cat", cat)
    hl.Parent = espFolder

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 114, 0, 20)
    bb.StudsOffset = Vector3.new(0, 2.2, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = anchor
    bb:SetAttribute("Cat", cat)
    bb.Parent = espFolder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
    lbl.BackgroundTransparency = 0.32
    lbl.Text = txt
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9.5
    lbl.TextColor3 = col
    lbl.Parent = bb
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(1, 0)
end

local DOOR_MOBS_MAP = {
    RushMoving = "Rush",
    AmbushMoving = "Ambush",
    Eyes = "Eyes",
    Dupe = "Dupe",
    FigureRig = "Figure",
    Halt = "Halt",
    A60 = "A-60",
    A120 = "A-120",
    Snare = "Snare",
    Giggle = "Giggle",
    Grumble = "Grumble",
    Gloombat = "Gloombat"
}

local function IdentifyDoorsEntity(inst)
    if not inst or not inst.Parent then return nil end
    if DOOR_MOBS_MAP[inst.Name] then
        return DOOR_MOBS_MAP[inst.Name]
    end
    local low = string.lower(inst.Name)
    if string.find(low, "seek") or string.find(low, "screech") then
        return nil
    end
    for k, label in pairs(DOOR_MOBS_MAP) do
        if string.find(low, string.lower(k), 1, true) then
            return label
        end
    end
    if string.find(low, "rush") then return "Rush" end
    if string.find(low, "ambush") then return "Ambush" end
    if string.find(low, "eyes") then return "Eyes" end
    if string.find(low, "figure") then return "Figure" end
    if string.find(low, "dupe") then return "Dupe" end
    if string.find(low, "halt") then return "Halt" end
    if string.find(low, "giggle") then return "Giggle" end
    if string.find(low, "grumble") then return "Grumble" end
    return nil
end

GetDoorsEntityAimPos = function(cam, centerScreen, maxFov)
    local bestPos, bestD = nil, (maxFov or 240)
    for _, pos in ipairs(activeDoorsMobPositions) do
        local sp, onScreen = cam:WorldToViewportPoint(pos)
        if onScreen and sp.Z > 0 then
            local d = (Vector2.new(sp.X, sp.Y) - centerScreen).Magnitude
            if d <= bestD then
                bestD = d
                bestPos = pos
            end
        end
    end
    return bestPos
end

local USABLE_DOOR_ITEMS = {
    Key = true, KeyObtain = true, Lockpick = true, Lighter = true,
    Flashlight = true, Vitamins = true, Battery = true, Crucifix = true,
    SkeletonKey = true, Bandage = true, Shakelight = true, LaserPointer = true,
    StarJug = true, StarVial = true, Candle = true, Glowstick = true,
    AlarmClock = true, Scanner = true, BulkheadKey = true, LibraryHintPaper = true
}

local function IsUsableItem(obj)
    if not obj or not obj.Parent then return false end
    if USABLE_DOOR_ITEMS[obj.Name] or obj:IsA("Tool") then return true end
    local low = string.lower(obj.Name)
    if string.find(low, "shelf") or string.find(low, "book") or string.find(low, "drawer")
        or string.find(low, "cabinet") or string.find(low, "table") or string.find(low, "chair")
        or string.find(low, "decor") or string.find(low, "curtain") or string.find(low, "wardrobe") then
        return false
    end
    if obj:FindFirstChildWhichIsA("ProximityPrompt", true) or obj:FindFirstChildWhichIsA("ClickDetector", true) then
        if string.find(low, "key") or string.find(low, "light") or string.find(low, "battery")
            or string.find(low, "vitamin") or string.find(low, "lockpick") or string.find(low, "crucifix")
            or string.find(low, "candle") or string.find(low, "band") or string.find(low, "clock") then
            return true
        end
    end
    return false
end

local isUndergroundHidden = false
local savedSurfaceCFrame = nil

local function IsPlayerInsideCloset()
    local char = LocalPlayer and LocalPlayer.Character
    if not char then return false end
    if char:GetAttribute("Hiding") == true or char:GetAttribute("InCloset") == true then
        return true
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local rooms = Workspace:FindFirstChild("CurrentRooms")
    if rooms then
        for _, desc in ipairs(rooms:GetDescendants()) do
            if desc:IsA("Model") then
                local n = string.lower(desc.Name)
                if string.find(n, "wardrobe") or string.find(n, "closet") or string.find(n, "bed") then
                    local pp = desc.PrimaryPart or desc:FindFirstChildWhichIsA("BasePart")
                    if pp and (pp.Position - root.Position).Magnitude <= 4.5 then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function SetUndergroundHideState(shouldHide)
    SafeRun(function()
        local char = LocalPlayer and LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then return end

        if shouldHide then
            if not isUndergroundHidden then
                savedSurfaceCFrame = root.CFrame
                isUndergroundHidden = true
                SpawnSoulRingVFX(root.Position, Color3.fromRGB(255, 165, 85), 1, 9, 0.35)
                ShowSmartBanner("alert", "🕳 Chưa kịp chui tủ • Xuống sâu dưới đất!", 2.2, nil, Color3.fromRGB(255, 165, 85))
            end
            local baseX = savedSurfaceCFrame and savedSurfaceCFrame.X or root.Position.X
            local baseZ = savedSurfaceCFrame and savedSurfaceCFrame.Z or root.Position.Z
            local baseY = savedSurfaceCFrame and savedSurfaceCFrame.Y or root.Position.Y
            root.CFrame = CFrame.new(baseX, baseY - Settings.DoorsUndergroundDepth, baseZ)
            root.AssemblyLinearVelocity = Vector3.zero
            root.Anchored = true
        elseif isUndergroundHidden then
            root.Anchored = false
            root.AssemblyLinearVelocity = Vector3.zero
            if savedSurfaceCFrame then
                root.CFrame = savedSurfaceCFrame + Vector3.new(0, 1.5, 0)
            else
                root.CFrame = root.CFrame + Vector3.new(0, Settings.DoorsUndergroundDepth + 1.5, 0)
            end
            SpawnSoulRingVFX(root.Position, Color3.fromRGB(95, 240, 165), 1, 9, 0.35)
            isUndergroundHidden = false
            savedSurfaceCFrame = nil
            ShowSmartBanner("alert", "✦ Quái đã qua • Tự ngoi lên mặt đất!", 2.0, nil, Color3.fromRGB(95, 240, 165))
        end
    end)
end

task.spawn(function()
    while not manualUnloadRequested do
        SafeRun(function()
            local rooms = Workspace:FindFirstChild("CurrentRooms")
            local root = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            activeDoorsMobPositions = {}

            if doorEspOn and rooms then
                ClearEspByCat("door")
                local highest, targetRoom = -1, nil
                for _, r in ipairs(rooms:GetChildren()) do
                    local n = tonumber(r.Name)
                    if n and n > highest then highest = n; targetRoom = r end
                end
                if targetRoom and targetRoom:FindFirstChild("Door") then
                    local dm = targetRoom.Door
                    local part = (dm:IsA("Model") and dm.PrimaryPart) or dm:FindFirstChildWhichIsA("BasePart", true)
                    if part then
                        local dStr = root and string.format("Cửa #%d (%dm)", highest + 1, math.floor((part.Position - root.Position).Magnitude / 3.5)) or string.format("Cửa #%d", highest + 1)
                        TagEspObject(dm, part, dStr, Color3.fromRGB(95, 235, 165), "door")
                    end
                end
            else
                ClearEspByCat("door")
            end

            if itemEspOn then
                ClearEspByCat("item")
                local searchRoots = {Workspace}
                if rooms then table.insert(searchRoots, 1, rooms) end
                for _, sr in ipairs(searchRoots) do
                    for _, desc in ipairs(sr:GetDescendants()) do
                        if IsUsableItem(desc) then
                            local part = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                TagEspObject(desc, part, desc.Name, Color3.fromRGB(255, 215, 90), "item")
                            end
                        end
                    end
                end
            else
                ClearEspByCat("item")
            end

            if entityEspOn then ClearEspByCat("entity") end
            local closestDangerDist = math.huge
            local closestDangerPos = nil

            local function ScanContainerForMobs(container)
                if not container then return end
                for _, ch in ipairs(container:GetChildren()) do
                    local mLabel = IdentifyDoorsEntity(ch)
                    if mLabel then
                        local part = ch:IsA("BasePart") and ch or ch:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            table.insert(activeDoorsMobPositions, part.Position)
                            local mobKey = tostring(ch) .. "_" .. mLabel
                            if entityAlertOn and not alertedMobKeys[mobKey] then
                                alertedMobKeys[mobKey] = true
                                ShowSmartBanner("alert", "⚠ Quái " .. mLabel .. " xuất hiện / lao tới!", 3.4, nil, Color3.fromRGB(255, 85, 95))
                            end
                            if entityEspOn then
                                TagEspObject(ch, part, "Quái: " .. mLabel, Color3.fromRGB(255, 95, 110), "entity")
                            end
                            if root then
                                local d = (part.Position - root.Position).Magnitude
                                if d < closestDangerDist then
                                    closestDangerDist = d
                                    closestDangerPos = part.Position
                                end
                            end
                        end
                    end
                end
            end

            ScanContainerForMobs(Workspace)
            ScanContainerForMobs(rooms)

            if Settings.DoorsUndergroundHide then
                local inCloset = IsPlayerInsideCloset()
                if closestDangerPos and closestDangerDist <= Settings.DoorsDangerRadius and not inCloset then
                    SetUndergroundHideState(true)
                else
                    SetUndergroundHideState(false)
                end
            elseif isUndergroundHidden then
                SetUndergroundHideState(false)
            end
        end)
        task.wait(0.24)
    end
end)

MakeLiquidCard(DoorsPanel, "DOORS Fullbright (Sáng Rõ Phòng Tối)", false, function(v)
    Settings.DoorsFullbright = v
    ApplyLightingStates()
    ShowSmartBanner("alert", v and "☀ Đã bật Fullbright DOORS" or "Đã tắt Fullbright DOORS", 1.8, nil, Color3.fromRGB(255, 225, 110))
end)
MakeLiquidCard(DoorsPanel, "Tự Chui Xuống Đất Sâu (Chưa Kịp Chui Tủ)", false, function(v)
    Settings.DoorsUndergroundHide = v
    SyncAllFloatingButtonStates()
end, function(sub)
    return MakeSubBox(sub, "Độ sâu dưới đất (6-40), Tầm báo quái (20-140):", Settings.DoorsUndergroundDepth .. ", " .. Settings.DoorsDangerRadius, function(txt)
        local sp = string.split(txt, ",")
        if tonumber(sp[1]) then Settings.DoorsUndergroundDepth = math.clamp(tonumber(sp[1]), 6, 40) end
        if tonumber(sp[2]) then Settings.DoorsDangerRadius = math.clamp(tonumber(sp[2]), 20, 140) end
    end)
end)
MakeLiquidCard(DoorsPanel, "Nút Nổi Bật/Tắt Xuống Đất Sâu", false, function(v)
    Settings.UndergroundHideButtonEnabled = v
    UndergroundFloatBtn.Visible = v
end)
MakeLiquidCard(DoorsPanel, "Aimbot Quái DOORS Khi Cầm Súng", false, function(v) Settings.DoorsGunAimbot = v end)
MakeLiquidCard(DoorsPanel, "ESP Cửa đúng", false, function(v) doorEspOn = v end)
MakeLiquidCard(DoorsPanel, "ESP Item dùng được (Rộng)", false, function(v) itemEspOn = v end)
MakeLiquidCard(DoorsPanel, "ESP Quái (Rộng - Bỏ Seek/Screech)", false, function(v) entityEspOn = v end)
MakeLiquidCard(DoorsPanel, "Thông báo quái spawn / lao tới", false, function(v)
    entityAlertOn = v
    alertedMobKeys = {}
    if v then ShowSmartBanner("alert", "Đã bật cảnh báo quái DOORS", 1.8, nil, Color3.fromRGB(255, 195, 80)) end
end)

--==============================================================================--
--       HỘP XÁC NHẬN CHUYỂN MENU TRÊN HÀNG DỌC TRÁI (KHÔNG MỞ CHỒNG MENU)    --
--==============================================================================--
local ConfirmBox = Instance.new("Frame")
ConfirmBox.Name = RandId(10)
ConfirmBox.Size = UDim2.new(1, -16, 0, 118)
ConfirmBox.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Visible = false
ConfirmBox.ZIndex = 28
ConfirmBox.Parent = ContentHost
DecorateTransparentGlass(ConfirmBox, 22, 1.4, 0.26)

local ConfirmScale = Instance.new("UIScale")
ConfirmScale.Scale = 0.88
ConfirmScale.Parent = ConfirmBox

local ConfirmPrompt = Instance.new("TextLabel")
ConfirmPrompt.Size = UDim2.new(1, -20, 0, 48)
ConfirmPrompt.Position = UDim2.new(0, 10, 0, 10)
ConfirmPrompt.BackgroundTransparency = 1
ConfirmPrompt.Text = "Xác nhận chuyển sang menu?"
ConfirmPrompt.Font = Enum.Font.GothamBold
ConfirmPrompt.TextSize = 11
ConfirmPrompt.TextColor3 = Color3.new(1, 1, 1)
ConfirmPrompt.ZIndex = 29
ConfirmPrompt.Parent = ConfirmBox

local pendingMode = nil

local function CloseConfirm()
    local tw = TweenService:Create(ConfirmScale, T_TENSION, {Scale = 0.88})
    tw:Play()
    tw.Completed:Connect(function()
        ConfirmBox.Visible = false
    end)
end

local function MorphMode(targetMode)
    if isMorphing or activeSurface == targetMode then return end
    isMorphing = true
    activeSurface = targetMode
    MainPanel.Visible = false
    DoorsPanel.Visible = false

    task.delay(0.14, function()
        if activeSurface == targetMode and IslandShell.Parent then
            if targetMode == "MAIN" then
                ModeLabel.Text = "ZAKA v6.2 • ANTI MENU ON"
                MainPanel.Visible = true
            elseif targetMode == "DOORS" then
                ModeLabel.Text = "DOORS v6.2 • ANTI MENU ON"
                DoorsPanel.Visible = true
            end
        end
        isMorphing = false
    end)
end

local function MakeConfirmAction(label, rightSide, fillCol, onTap)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.42, 0, 0, 30)
    b.Position = UDim2.new(rightSide and 0.94 or 0.06, 0, 1, -12)
    b.AnchorPoint = Vector2.new(rightSide and 1 or 0, 1)
    b.Text = label
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10.5
    b.TextColor3 = Color3.new(1, 1, 1)
    b.AutoButtonColor = false
    b.ZIndex = 29
    b.Parent = ConfirmBox
    DecorateTransparentGlass(b, 99, 1.15, 0.36)
    b.BackgroundColor3 = fillCol
    b.MouseButton1Click:Connect(onTap)
end

MakeConfirmAction("Xác nhận", true, Color3.fromRGB(50, 175, 120), function()
    local nextM = pendingMode
    pendingMode = nil
    CloseConfirm()
    task.delay(0.1, function()
        if nextM then MorphMode(nextM) end
    end)
end)

MakeConfirmAction("Hủy", false, Color3.fromRGB(165, 55, 65), function()
    pendingMode = nil
    CloseConfirm()
end)

local function AddLeftRailBtn(shortTitle, modeKey, displayTitle)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 36)
    b.Text = shortTitle
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(245, 250, 255)
    b.AutoButtonColor = false
    b.ZIndex = 23
    b.Parent = LeftMenuRail
    local rCorner, rStroke = DecorateTransparentGlass(b, 18, 1.2, 0.50)
    local rScale = Instance.new("UIScale")
    rScale.Scale = 1
    rScale.Parent = b

    b.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(rScale, T_TENSION, {Scale = 1.05}):Play()
            TweenService:Create(rCorner, T_TENSION, {CornerRadius = UDim.new(0, 22)}):Play()
            TweenService:Create(rStroke, T_TENSION, {Transparency = 0.05}):Play()
        end
    end)

    b.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(rScale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(rCorner, T_SPRING, {CornerRadius = UDim.new(0, 18)}):Play()
            TweenService:Create(rStroke, T_SPRING, {Transparency = 0.22}):Play()
        end
    end)

    b.MouseButton1Click:Connect(function()
        if modeKey == "MAIN" then
            pendingMode = nil
            ConfirmBox.Visible = false
            MorphMode("MAIN")
        else
            if activeSurface == modeKey then
                MorphMode("MAIN")
                return
            end
            pendingMode = modeKey
            ConfirmPrompt.Text = "Xác nhận mở " .. displayTitle .. "?"
            ConfirmBox.Visible = true
            ConfirmScale.Scale = 0.86
            TweenService:Create(ConfirmScale, T_SPRING, {Scale = 1}):Play()
        end
    end)
end

AddLeftRailBtn("Zaka v6.2", "MAIN", "Menu Chính Zaka v6.2")
AddLeftRailBtn("DOORS", "DOORS", "Menu DOORS v6.2")

--==============================================================================--
--                  THU GỌN / MỞ RỘNG BẰNG HIỆU ỨNG CON CÁ                    --
--==============================================================================--
local function CollapseToWave()
    if isMorphing or not isExpanded then return end
    isMorphing = true
    isExpanded = false
    ConfirmBox.Visible = false
    BodyHost.Visible = false

    TweenService:Create(FishBody, T_PILL, {Size = UDim2.new(0, 14, 0, 11), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    TweenService:Create(ShellCorner, T_LIQUID_CLOSE, {CornerRadius = UDim.new(1, 0)}):Play()
    local tw = TweenService:Create(IslandShell, T_LIQUID_CLOSE, {
        Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H),
        BackgroundTransparency = 0.34
    })
    tw:Play()
    tw.Completed:Connect(function()
        if not isExpanded then
            WaveLayer.Visible = true
        end
        isMorphing = false
    end)
end

local function ExpandFromWave()
    if isMorphing or isExpanded then return end
    isMorphing = true
    isExpanded = true
    WaveLayer.Visible = false
    AlertLayer.Visible = false

    TweenService:Create(FishBody, T_SPRING, {Size = UDim2.new(0, 20, 0, 13), Position = UDim2.new(0, 20, 0.5, 0)}):Play()
    TweenService:Create(ShellCorner, T_LIQUID_OPEN, {CornerRadius = UDim.new(0, 28)}):Play()
    local tw = TweenService:Create(IslandShell, T_LIQUID_OPEN, {
        Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H),
        BackgroundTransparency = 0.36
    })
    tw:Play()
    task.delay(0.14, function()
        if isExpanded and IslandShell.Parent then
            BodyHost.Visible = true
        end
    end)
    tw.Completed:Connect(function()
        if isExpanded then
            BodyHost.Visible = true
        end
        isMorphing = false
    end)
end

FishToggleBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(fishScale, T_TENSION, {Scale = 1.08}):Play()
        TweenService:Create(fishCorner, T_TENSION, {CornerRadius = UDim.new(0, 14)}):Play()
        TweenService:Create(fishStroke, T_TENSION, {Transparency = 0.05}):Play()
    end
end)

FishToggleBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(fishScale, T_SPRING, {Scale = 1}):Play()
        TweenService:Create(fishCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
        TweenService:Create(fishStroke, T_SPRING, {Transparency = 0.22}):Play()
    end
end)

FishToggleBtn.MouseButton1Click:Connect(CollapseToWave)
WaveLayer.MouseButton1Click:Connect(function()
    if not shellDragMoved then
        ExpandFromWave()
    end
end)
AlertLayer.MouseButton1Click:Connect(function()
    if not shellDragMoved then
        ExpandFromWave()
    end
end)

-- Hiển thị menu ngay lập tức và kích hoạt Anti Menu
MountScreenGuiNow()
isExpanded = true
WaveLayer.Visible = false
AlertLayer.Visible = false
BodyHost.Visible = true
IslandShell.Visible = true
IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
ShellScale.Scale = 0.92
TweenService:Create(ShellScale, T_SPRING, {Scale = 1}):Play()
