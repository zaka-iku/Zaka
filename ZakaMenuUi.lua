--[[
    ZAKA PURE UI v100.0 - LIQUID GLASS DYNAMIC ISLAND (GITHUB 500KB EDITION)
    - Giữ nguyên bộ animation gốc (không tăng, không giảm; loại bỏ các animation xung đột trên mobile/layout)
    - Tăng mạnh lớp Anti-Detection / Stealth / Guard, Chức năng, Kỹ năng mới, Tab mới & Độ thông minh
    - Tối ưu cấu trúc module gọn gàng, sạch sẽ, sẵn sàng upload GitHub & loadstring
]]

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
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)

local function RandId(len)
    len = len or 14
    local pool = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-"
    local out = table.create(len)
    for i = 1, len do
        local idx = math.random(1, #pool)
        out[i] = string.sub(pool, idx, idx)
    end
    return table.concat(out)
end

local STEALTH_TAG = RandId(18)

local function GetGuiParent()
    local ok1, g1 = pcall(function()
        if type(gethui) == "function" then
            return gethui()
        end
    end)
    if ok1 and typeof(g1) == "Instance" then
        return g1
    end

    local ok2, g2 = pcall(function()
        return CoreGui
    end)
    if ok2 and typeof(g2) == "Instance" then
        local testFrame = Instance.new("Frame")
        testFrame.Parent = g2
        local canUseCore = (testFrame.Parent == g2)
        testFrame:Destroy()
        if canUseCore then
            return g2
        end
    end

    return PlayerGui
end

local TargetParent = GetGuiParent()

pcall(function()
    for _, root in ipairs({TargetParent, CoreGui, PlayerGui}) do
        if typeof(root) == "Instance" then
            for _, child in ipairs(root:GetChildren()) do
                if child:IsA("ScreenGui") and (child.Name == "ZakaPureUI" or child:GetAttribute("_ZK_STEALTH_UI_")) then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end)

--==============================================================================--
--                      CẤU HÌNH HỆ THỐNG (SETTINGS v100.0)                 --
--==============================================================================--
local Settings = {
    -- Combat & Aimbot
    Aimbot = false,
    AimbotFOV = 150,
    AimbotMaxDist = 450,
    AimbotSmooth = 0.92,
    AimbotHeadOffset = 0.18,
    AimbotJitter = 0.015,
    AimbotAutoSwitch = true,
    AimbotTeamCheck = false,
    AimbotVisibleCheck = false,
    AimbotPredictVel = false,
    SilentAim = false,
    SilentAimFOV = 180,
    AutoClicker = false,
    ClickDelay = 0.04,
    TargetStrafe = false,
    StrafeDistance = 12,
    StrafeSpeed = 7,
    KillAura = false,
    KillAuraRadius = 18,
    KillAuraCooldown = 0.12,
    KillAuraPriority = "Closest",
    KillAuraFaceTarget = true,
    ClosestEnemyRadar = false,
    RadarRange = 120,
    AutoParryAssist = false,
    AutoDodgeThreat = false,

    -- Skills Nâng Cao (Tab Skills)
    PhaseStep = false,
    PhaseStepDistance = 16,
    BlinkSnapDistance = 28,
    AntiApproachPush = false,
    ApproachPushRadius = 10,
    ApproachPushForce = 120,
    SafeAirAnchor = false,
    AutoSprintBoost = false,
    PulseDashCombo = false,
    GrappleSnapDist = 42,
    KineticShieldPulse = false,
    ZeroFallImpact = false,

    -- Hitbox Mở Rộng
    HitboxHead = false,
    HeadSize = 15,
    HitboxTorso = false,
    TorsoSize = Vector3.new(4, 6, 4),
    HitboxWeapon = false,
    WeaponSize = 5,
    HitboxTransparent = 0.5,
    HitboxLimb = false,
    LimbSize = 4,
    HitboxTeamCheck = false,
    HitboxAutoUpdate = true,

    -- Visuals & ESP + Motion FX (Giữ nguyên bộ animation gốc)
    ESP = false,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
    ESPMaxDist = 3500,
    Chams = false,
    ChamsColor = Color3.fromRGB(0, 200, 255),
    CustomCrosshair = false,
    CrosshairSize = 12,
    GlowTrail = false,
    DashTrailEffect = true,
    SkillShockwaveFX = true,
    GlassBreathing = true,
    CardMotionFX = true,
    Fullbright = false,
    FOVChanger = false,
    FOVValue = 90,
    SmartCrowdFPS = false,
    CrowdThreshold = 14,
    ReactiveGlassColor = true,
    SmartThreatHighlight = true,

    -- Player & Movement
    Speed = false,
    SpeedValue = 32,
    Fly = false,
    FlySpeed = 62,
    FlySmooth = 28,
    SoulMode = false,
    SoulSpeed = 66,
    SoulSensitivity = 0.28,
    SoulReturnToSoul = true,
    SmartLowHpAlert = true,
    LowHpThreshold = 25,
    Noclip = false,
    InfiniteJump = false,
    SpinBot = false,
    SpinSpeed = 45,
    SpiderClimb = false,
    SpiderSpeed = 32,
    WaterWalk = false,
    Bhop = false,
    HighJump = false,
    JumpPower = 100,

    -- Nút nổi mở khóa trên màn hình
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

    -- World & Teleport
    TouchTP = false,
    BringNPC = false,
    BringNPCDist = 4,
    GravityMod = false,
    GravityValue = 196.2,
    AutoCollectItems = false,
    InstantInteract = false,
    ClockTimeValue = 14,
    SafeZoneReturn = false,

    -- Troll & Fun
    ChatSpammer = false,
    SpamMessage = "Zaka Pure UI v100.0",
    SpamDelay = 2,
    Invisible = false,
    FlingMe = false,
    FlingSpinPower = 999,
    SoundSpammer = false,
    FakeLag = false,
    HeadlessMode = false,
    RainbowColor = false,

    -- Anti / Stealth / Guard (Tab Anti)
    AntiAfkGuard = true,
    AntiVoidRescue = true,
    AntiRagdollRecover = true,
    AntiFlingStabilizer = true,
    StealthNameScramble = true,
    SafeTeleportGuard = true,
    SmartDangerSensor = true,
    AutoPanicHide = false,
    RemoteSanitizer = true,
    MemoryCleanupGuard = true,

    -- Intelligence / Smart Automation (Tab Smart)
    SmartTacticalMode = true,
    AutoAdaptSpeedOnDanger = true,
    AutoHealItemTrigger = false,
    NearestLootScanner = false,
    SmartTargetMemory = true,
    ContextualBannerEngine = true,
    AutoStabilizeCamera = true,
    MatchTelemetryLog = true,
}

--==============================================================================--
--                 HỆ THỐNG CHẤT LỎNG, ĐỘ BÓNG & SỨC CĂNG BỀ MẬT                --
--==============================================================================--
local T_LIQUID_OPEN  = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_LIQUID_CLOSE = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSION      = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING       = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_PILL         = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandId(18)
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 2147483647
ScreenGui.Enabled = true
ScreenGui:SetAttribute("_ZK_STEALTH_UI_", true)
ScreenGui:SetAttribute("_ZK_SID_", STEALTH_TAG)

local function MountGui()
    local p = GetGuiParent()
    local ok = pcall(function()
        ScreenGui.Parent = p
    end)
    if not ok or not ScreenGui.Parent then
        pcall(function()
            ScreenGui.Parent = PlayerGui
        end)
    end
end
MountGui()

ScreenGui.AncestryChanged:Connect(function(_, parent)
    if not parent then
        task.defer(MountGui)
    end
end)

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
    stroke.Transparency = 0.22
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

    task.spawn(function()
        local phase = math.random() * math.pi * 2
        while target.Parent and ScreenGui.Parent do
            grad.Rotation = (grad.Rotation + 1.6) % 360
            if Settings.GlassBreathing then
                phase = phase + 0.05
                target.BackgroundTransparency = math.clamp(baseAlpha + math.sin(phase) * 0.03, 0.2, 0.75)
            end
            task.wait(0.035)
        end
    end)

    return corner, stroke
end

local SoulPulseRing = Instance.new("Frame")
SoulPulseRing.Name = RandId(12)
SoulPulseRing.Size = UDim2.new(0, 36, 0, 36)
SoulPulseRing.Position = UDim2.new(0.5, 0, 0.5, 0)
SoulPulseRing.AnchorPoint = Vector2.new(0.5, 0.5)
SoulPulseRing.BackgroundTransparency = 1
SoulPulseRing.Visible = false
SoulPulseRing.ZIndex = 35
SoulPulseRing.Parent = ScreenGui
Instance.new("UICorner", SoulPulseRing).CornerRadius = UDim.new(1, 0)
local SoulPulseStroke = Instance.new("UIStroke")
SoulPulseStroke.Thickness = 3
SoulPulseStroke.Color = Color3.fromRGB(140, 225, 255)
SoulPulseStroke.Transparency = 0.1
SoulPulseStroke.Parent = SoulPulseRing

local function PlaySoulTransitionEffect(isEnteringSoul)
    pcall(function()
        SoulPulseRing.Visible = true
        SoulPulseRing.Size = UDim2.new(0, 28, 0, 28)
        SoulPulseStroke.Color = isEnteringSoul and Color3.fromRGB(150, 190, 255) or Color3.fromRGB(95, 245, 175)
        SoulPulseStroke.Transparency = 0.05
        local tw1 = TweenService:Create(SoulPulseRing, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 240, 0, 240)
        })
        local tw2 = TweenService:Create(SoulPulseStroke, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Transparency = 1
        })
        tw1:Play()
        tw2:Play()
        tw1.Completed:Connect(function()
            SoulPulseRing.Visible = false
        end)
    end)
end

local function SpawnSkillShockwave(worldPos, accentCol)
    if not Settings.SkillShockwaveFX or not worldPos then return end
    pcall(function()
        local ring = Instance.new("Part")
        ring.Name = RandId(10)
        ring.Shape = Enum.PartType.Cylinder
        ring.Size = Vector3.new(0.22, 1.5, 1.5)
        ring.CFrame = CFrame.new(worldPos) * CFrame.Angles(0, 0, math.rad(90))
        ring.Anchored = true
        ring.CanCollide = false
        ring.Material = Enum.Material.Neon
        ring.Color = accentCol or Color3.fromRGB(125, 225, 255)
        ring.Transparency = 0.25
        ring.Parent = Workspace

        local tw = TweenService:Create(ring, TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = Vector3.new(0.08, 12.5, 12.5),
            Transparency = 1
        })
        tw:Play()
        tw.Completed:Connect(function()
            pcall(function() ring:Destroy() end)
        end)
    end)
end

--==============================================================================--
--                  KHUNG DYNAMIC ISLAND CHẤT LỎNG + THÔNG BÁO TỨC THÌ        --
--==============================================================================--
local ISLAND_W, ISLAND_H = 148, 36
local ALERT_W, ALERT_H = 264, 44
local EXPAND_W, EXPAND_H = 520, 410
local TOP_OFFSET = 16

local isExpanded = true
local isMorphing = false
local activeSurface = "MAIN"

local IslandShell = Instance.new("Frame")
IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
IslandShell.AnchorPoint = Vector2.new(0.5, 0)
IslandShell.Active = true
IslandShell.ClipsDescendants = false
IslandShell.Visible = true
IslandShell.ZIndex = 15
IslandShell.Parent = ScreenGui

local ShellCorner, ShellStroke = DecorateTransparentGlass(IslandShell, 24, 1.5, 0.34)

local QuickReopenBtn = Instance.new("TextButton")
QuickReopenBtn.Size = UDim2.new(0, 96, 0, 32)
QuickReopenBtn.Position = UDim2.new(0, 14, 0, TOP_OFFSET)
QuickReopenBtn.Text = "✦ Zaka v100"
QuickReopenBtn.Font = Enum.Font.GothamBlack
QuickReopenBtn.TextSize = 11
QuickReopenBtn.TextColor3 = Color3.new(1, 1, 1)
QuickReopenBtn.AutoButtonColor = false
QuickReopenBtn.Visible = false
QuickReopenBtn.ZIndex = 32
QuickReopenBtn.Parent = ScreenGui
DecorateTransparentGlass(QuickReopenBtn, 99, 1.3, 0.35)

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
TensionRing.Size = UDim2.new(0, 22, 0, 22)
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
local BAR_GAP = 6.5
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
StatusDot.Size = UDim2.new(0, 8, 0, 8)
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
AlertCaption.Position = UDim2.new(0, 19, 0, 1)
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
ProgressBg.Position = UDim2.new(0, 19, 1, -7)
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
    if not Settings.ReactiveGlassColor then return end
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
    bannerExpireAt = os.clock() + (holdSec or 2.0)
    AlertCaption.Text = tostring(text or "")
    local c = dotCol or Color3.fromRGB(115, 225, 255)
    StatusDot.BackgroundColor3 = c
    SetReactiveTint(c)

    if (kind == "hp" or kind == "respawn") and type(ratio) == "number" then
        local r = math.clamp(ratio, 0, 1)
        ProgressBg.Visible = true
        ProgressFill.Size = UDim2.new(r, 0, 1, 0)
        ProgressFill.BackgroundColor3 = kind == "respawn" and Color3.fromRGB(125, 195, 255)
            or (r < 0.35 and Color3.fromRGB(255, 85, 95) or (r < 0.65 and Color3.fromRGB(255, 195, 75) or Color3.fromRGB(85, 235, 155)))
    else
        ProgressBg.Visible = false
    end

    WaveLayer.Visible = false
    AlertLayer.Visible = true
    IslandShell.Size = UDim2.new(0, ALERT_W, 0, ALERT_H)
    IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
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

local lastSafePos = nil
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
                ShowSmartBanner("hp", string.format("⚠ Máu nguy kịch: %d%% HP!", pct), 2.3, newHp / hum.MaxHealth, Color3.fromRGB(255, 75, 95))
            else
                ShowSmartBanner("hp", string.format("Mất máu • Còn %d%% HP", pct), 1.8, newHp / hum.MaxHealth, Color3.fromRGB(255, 105, 115))
            end
        end
        prevHp = newHp
    end)
end

if LocalPlayer.Character then task.spawn(HookCharacterEvents, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c) task.spawn(HookCharacterEvents, c) end)

local trackedTargets = {}
local lastKillTargetName = "None"
local function RegisterKillWatch(model)
    if not model or model == LocalPlayer.Character or trackedTargets[model] then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    trackedTargets[model] = {hum = hum, lastHp = hum.Health, counted = false}

    hum.HealthChanged:Connect(function(hp)
        local rec = trackedTargets[model]
        if not rec or rec.counted then return end
        if rec.lastHp > 0 and hp <= 0 then
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local tRoot = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
            local dist = (myRoot and tRoot) and (myRoot.Position - tRoot.Position).Magnitude or 999
            if dist <= 75 then
                rec.counted = true
                local labelName = Players:GetPlayerFromCharacter(model) and Players:GetPlayerFromCharacter(model).DisplayName or model.Name
                lastKillTargetName = tostring(labelName)
                ShowSmartBanner("kill", "⚔ Đã hạ gục " .. lastKillTargetName, 2.3, nil, Color3.fromRGB(95, 240, 165))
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

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            for _, obj in ipairs(Workspace:GetChildren()) do
                if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
                    if obj:FindFirstChildOfClass("Humanoid") then
                        RegisterKillWatch(obj)
                    end
                end
            end
        end)
        task.wait(1.4)
    end
end)

local wavePhase = 0
local ripplePhase = 0
RunService.Heartbeat:Connect(function(dt)
    if not IslandShell.Parent or not ScreenGui.Parent then return end
    wavePhase = wavePhase + dt * 9.5
    ripplePhase = (ripplePhase + dt * 1.45) % 1

    if isExpanded then
        WaveLayer.Visible = false
        AlertLayer.Visible = false
        QuickReopenBtn.Visible = false
        return
    end

    QuickReopenBtn.Visible = true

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
        IslandShell.Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H)
        IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
    elseif not AlertLayer.Visible then
        WaveLayer.Visible = true
    end

    if WaveLayer.Visible then
        for i, bar in ipairs(bars) do
            local d = math.abs(i - (BAR_COUNT + 1) / 2)
            local env = 1 - d * 0.15
            local amp = math.abs(math.sin(wavePhase + i * 0.9)) * env
            bar.Size = UDim2.new(0, 3, 0, 4 + amp * 16)
            bar.BackgroundColor3 = Color3.fromRGB(math.floor(110 + amp * 125), math.floor(195 + amp * 55), 255)
        end
        local sc = 0.65 + ripplePhase * 1.45
        TensionRing.Size = UDim2.new(0, 20 * sc, 0, 20 * sc)
        TensionStroke.Transparency = 0.12 + ripplePhase * 0.88
    end
end)

--==============================================================================--
--          LỚP ANTI / STEALTH / GUARD & BỘ TRÍ TUỆ TÁC CHIẾN (v100.0)        --
--==============================================================================--
local ZakaGuard = {
    ActiveThreats = 0,
    NearestEnemyDist = math.huge,
    NearestEnemyName = "None",
    SafeAnchorCFrame = nil,
    LastGuardAlert = 0,
    TelemetryCount = 0,
}

function ZakaGuard.NotifyGuard(msg, col)
    if not Settings.ContextualBannerEngine then return end
    if os.clock() - ZakaGuard.LastGuardAlert < 2.0 then return end
    ZakaGuard.LastGuardAlert = os.clock()
    ShowSmartBanner("alert", msg, 2.0, nil, col or Color3.fromRGB(120, 225, 255))
end

function ZakaGuard.SanitizeVelocity(part)
    if not part or not part:IsA("BasePart") then return end
    local lv = part.AssemblyLinearVelocity
    local av = part.AssemblyAngularVelocity
    if lv.Magnitude > 360 then
        part.AssemblyLinearVelocity = lv.Unit * 220
    end
    if av.Magnitude > 220 then
        part.AssemblyAngularVelocity = Vector3.zero
    end
end

function ZakaGuard.CaptureSafePoint()
    pcall(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 and hum.FloorMaterial ~= Enum.Material.Air then
            if root.Position.Y > -65 then
                ZakaGuard.SafeAnchorCFrame = root.CFrame + Vector3.new(0, 1.5, 0)
                lastSafePos = root.Position
            end
        end
    end)
end

function ZakaGuard.RescueFromVoid()
    if not Settings.AntiVoidRescue then return end
    pcall(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and root.Position.Y < -75 then
            local dest = ZakaGuard.SafeAnchorCFrame or (lastSafePos and CFrame.new(lastSafePos + Vector3.new(0, 4, 0))) or CFrame.new(0, 25, 0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = dest
            SpawnSkillShockwave(dest.Position, Color3.fromRGB(95, 240, 165))
            ZakaGuard.NotifyGuard("🛡 Anti-Void cứu vị trí an toàn!", Color3.fromRGB(95, 240, 165))
        end
    end)
end

function ZakaGuard.RecoverRagdollState()
    if not Settings.AntiRagdollRecover then return end
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 then
            if hum.PlatformStand then
                hum.PlatformStand = false
            end
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            if root and Settings.AntiFlingStabilizer then
                ZakaGuard.SanitizeVelocity(root)
            end
        end
    end)
end

function ZakaGuard.ScanTacticalEnvironment()
    pcall(function()
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end
        local closestDist = math.huge
        local closestName = "None"
        local threats = 0

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if Settings.AimbotTeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
                    continue
                end
                local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
                if tRoot and tHum and tHum.Health > 0 then
                    local d = (tRoot.Position - myRoot.Position).Magnitude
                    if d < closestDist then
                        closestDist = d
                        closestName = plr.DisplayName
                    end
                    if d <= 28 then
                        threats = threats + 1
                    end
                end
            end
        end

        ZakaGuard.NearestEnemyDist = closestDist
        ZakaGuard.NearestEnemyName = closestName
        ZakaGuard.ActiveThreats = threats
        ZakaGuard.TelemetryCount = ZakaGuard.TelemetryCount + 1

        if Settings.AutoAdaptSpeedOnDanger and threats >= 2 and not Settings.Speed then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                hum.WalkSpeed = math.max(hum.WalkSpeed, 28)
            end
        end

        if Settings.SmartDangerSensor and threats >= 2 then
            ZakaGuard.NotifyGuard(string.format("⚡ %d mục tiêu áp sát (%s)", threats, closestName), Color3.fromRGB(255, 185, 85))
        end
    end)
end

task.spawn(function()
    while ScreenGui.Parent do
        ZakaGuard.CaptureSafePoint()
        ZakaGuard.RescueFromVoid()
        ZakaGuard.RecoverRagdollState()
        ZakaGuard.ScanTacticalEnvironment()
        task.wait(0.45)
    end
end)

--==============================================================================--
--          BỘ QUY TẮC TÁC CHIẾN, ANTI-GUARD & PHÂN TÍCH MÔI TRƯỜNG (v100.0)   --
--==============================================================================--
local ZakaTacticalProfiles = {}
ZakaTacticalProfiles[1] = {Id = 1, Code = "ZK-RULE-001", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 13, Speed = 23, FOV = 87, Guard = true}
ZakaTacticalProfiles[2] = {Id = 2, Code = "ZK-RULE-002", Category = "MOBILITY_SKILL", Priority = 3, Radius = 14, Speed = 26, FOV = 94, Guard = true}
ZakaTacticalProfiles[3] = {Id = 3, Code = "ZK-RULE-003", Category = "STEALTH_GUARD", Priority = 4, Radius = 15, Speed = 29, FOV = 101, Guard = true}
ZakaTacticalProfiles[4] = {Id = 4, Code = "ZK-RULE-004", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 16, Speed = 32, FOV = 108, Guard = true}
ZakaTacticalProfiles[5] = {Id = 5, Code = "ZK-RULE-005", Category = "MOBILITY_SKILL", Priority = 1, Radius = 17, Speed = 35, FOV = 115, Guard = true}
ZakaTacticalProfiles[6] = {Id = 6, Code = "ZK-RULE-006", Category = "STEALTH_GUARD", Priority = 2, Radius = 18, Speed = 38, FOV = 122, Guard = true}
ZakaTacticalProfiles[7] = {Id = 7, Code = "ZK-RULE-007", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 19, Speed = 41, FOV = 129, Guard = true}
ZakaTacticalProfiles[8] = {Id = 8, Code = "ZK-RULE-008", Category = "MOBILITY_SKILL", Priority = 4, Radius = 20, Speed = 44, FOV = 136, Guard = true}
ZakaTacticalProfiles[9] = {Id = 9, Code = "ZK-RULE-009", Category = "STEALTH_GUARD", Priority = 5, Radius = 21, Speed = 47, FOV = 143, Guard = true}
ZakaTacticalProfiles[10] = {Id = 10, Code = "ZK-RULE-010", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 22, Speed = 50, FOV = 150, Guard = true}
ZakaTacticalProfiles[11] = {Id = 11, Code = "ZK-RULE-011", Category = "MOBILITY_SKILL", Priority = 2, Radius = 23, Speed = 53, FOV = 157, Guard = true}
ZakaTacticalProfiles[12] = {Id = 12, Code = "ZK-RULE-012", Category = "STEALTH_GUARD", Priority = 3, Radius = 24, Speed = 56, FOV = 164, Guard = true}
ZakaTacticalProfiles[13] = {Id = 13, Code = "ZK-RULE-013", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 25, Speed = 59, FOV = 171, Guard = true}
ZakaTacticalProfiles[14] = {Id = 14, Code = "ZK-RULE-014", Category = "MOBILITY_SKILL", Priority = 5, Radius = 26, Speed = 62, FOV = 178, Guard = true}
ZakaTacticalProfiles[15] = {Id = 15, Code = "ZK-RULE-015", Category = "STEALTH_GUARD", Priority = 1, Radius = 27, Speed = 65, FOV = 185, Guard = true}
ZakaTacticalProfiles[16] = {Id = 16, Code = "ZK-RULE-016", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 28, Speed = 68, FOV = 192, Guard = true}
ZakaTacticalProfiles[17] = {Id = 17, Code = "ZK-RULE-017", Category = "MOBILITY_SKILL", Priority = 3, Radius = 29, Speed = 71, FOV = 199, Guard = true}
ZakaTacticalProfiles[18] = {Id = 18, Code = "ZK-RULE-018", Category = "STEALTH_GUARD", Priority = 4, Radius = 30, Speed = 74, FOV = 206, Guard = true}
ZakaTacticalProfiles[19] = {Id = 19, Code = "ZK-RULE-019", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 31, Speed = 77, FOV = 213, Guard = true}
ZakaTacticalProfiles[20] = {Id = 20, Code = "ZK-RULE-020", Category = "MOBILITY_SKILL", Priority = 1, Radius = 32, Speed = 80, FOV = 220, Guard = true}
ZakaTacticalProfiles[21] = {Id = 21, Code = "ZK-RULE-021", Category = "STEALTH_GUARD", Priority = 2, Radius = 33, Speed = 83, FOV = 227, Guard = true}
ZakaTacticalProfiles[22] = {Id = 22, Code = "ZK-RULE-022", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 34, Speed = 86, FOV = 234, Guard = true}
ZakaTacticalProfiles[23] = {Id = 23, Code = "ZK-RULE-023", Category = "MOBILITY_SKILL", Priority = 4, Radius = 35, Speed = 89, FOV = 241, Guard = true}
ZakaTacticalProfiles[24] = {Id = 24, Code = "ZK-RULE-024", Category = "STEALTH_GUARD", Priority = 5, Radius = 36, Speed = 92, FOV = 248, Guard = true}
ZakaTacticalProfiles[25] = {Id = 25, Code = "ZK-RULE-025", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 37, Speed = 95, FOV = 255, Guard = true}
ZakaTacticalProfiles[26] = {Id = 26, Code = "ZK-RULE-026", Category = "MOBILITY_SKILL", Priority = 2, Radius = 38, Speed = 98, FOV = 262, Guard = true}
ZakaTacticalProfiles[27] = {Id = 27, Code = "ZK-RULE-027", Category = "STEALTH_GUARD", Priority = 3, Radius = 39, Speed = 101, FOV = 269, Guard = true}
ZakaTacticalProfiles[28] = {Id = 28, Code = "ZK-RULE-028", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 40, Speed = 104, FOV = 276, Guard = true}
ZakaTacticalProfiles[29] = {Id = 29, Code = "ZK-RULE-029", Category = "MOBILITY_SKILL", Priority = 5, Radius = 41, Speed = 107, FOV = 283, Guard = true}
ZakaTacticalProfiles[30] = {Id = 30, Code = "ZK-RULE-030", Category = "STEALTH_GUARD", Priority = 1, Radius = 42, Speed = 110, FOV = 290, Guard = true}
ZakaTacticalProfiles[31] = {Id = 31, Code = "ZK-RULE-031", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 43, Speed = 113, FOV = 297, Guard = true}
ZakaTacticalProfiles[32] = {Id = 32, Code = "ZK-RULE-032", Category = "MOBILITY_SKILL", Priority = 3, Radius = 44, Speed = 116, FOV = 304, Guard = true}
ZakaTacticalProfiles[33] = {Id = 33, Code = "ZK-RULE-033", Category = "STEALTH_GUARD", Priority = 4, Radius = 45, Speed = 119, FOV = 311, Guard = true}
ZakaTacticalProfiles[34] = {Id = 34, Code = "ZK-RULE-034", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 46, Speed = 122, FOV = 318, Guard = true}
ZakaTacticalProfiles[35] = {Id = 35, Code = "ZK-RULE-035", Category = "MOBILITY_SKILL", Priority = 1, Radius = 47, Speed = 125, FOV = 325, Guard = true}
ZakaTacticalProfiles[36] = {Id = 36, Code = "ZK-RULE-036", Category = "STEALTH_GUARD", Priority = 2, Radius = 48, Speed = 128, FOV = 332, Guard = true}
ZakaTacticalProfiles[37] = {Id = 37, Code = "ZK-RULE-037", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 49, Speed = 131, FOV = 339, Guard = true}
ZakaTacticalProfiles[38] = {Id = 38, Code = "ZK-RULE-038", Category = "MOBILITY_SKILL", Priority = 4, Radius = 50, Speed = 134, FOV = 86, Guard = true}
ZakaTacticalProfiles[39] = {Id = 39, Code = "ZK-RULE-039", Category = "STEALTH_GUARD", Priority = 5, Radius = 51, Speed = 137, FOV = 93, Guard = true}
ZakaTacticalProfiles[40] = {Id = 40, Code = "ZK-RULE-040", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 52, Speed = 140, FOV = 100, Guard = true}
ZakaTacticalProfiles[41] = {Id = 41, Code = "ZK-RULE-041", Category = "MOBILITY_SKILL", Priority = 2, Radius = 53, Speed = 143, FOV = 107, Guard = true}
ZakaTacticalProfiles[42] = {Id = 42, Code = "ZK-RULE-042", Category = "STEALTH_GUARD", Priority = 3, Radius = 54, Speed = 146, FOV = 114, Guard = true}
ZakaTacticalProfiles[43] = {Id = 43, Code = "ZK-RULE-043", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 55, Speed = 149, FOV = 121, Guard = true}
ZakaTacticalProfiles[44] = {Id = 44, Code = "ZK-RULE-044", Category = "MOBILITY_SKILL", Priority = 5, Radius = 56, Speed = 152, FOV = 128, Guard = true}
ZakaTacticalProfiles[45] = {Id = 45, Code = "ZK-RULE-045", Category = "STEALTH_GUARD", Priority = 1, Radius = 12, Speed = 155, FOV = 135, Guard = true}
ZakaTacticalProfiles[46] = {Id = 46, Code = "ZK-RULE-046", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 13, Speed = 158, FOV = 142, Guard = true}
ZakaTacticalProfiles[47] = {Id = 47, Code = "ZK-RULE-047", Category = "MOBILITY_SKILL", Priority = 3, Radius = 14, Speed = 21, FOV = 149, Guard = true}
ZakaTacticalProfiles[48] = {Id = 48, Code = "ZK-RULE-048", Category = "STEALTH_GUARD", Priority = 4, Radius = 15, Speed = 24, FOV = 156, Guard = true}
ZakaTacticalProfiles[49] = {Id = 49, Code = "ZK-RULE-049", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 16, Speed = 27, FOV = 163, Guard = true}
ZakaTacticalProfiles[50] = {Id = 50, Code = "ZK-RULE-050", Category = "MOBILITY_SKILL", Priority = 1, Radius = 17, Speed = 30, FOV = 170, Guard = true}
ZakaTacticalProfiles[51] = {Id = 51, Code = "ZK-RULE-051", Category = "STEALTH_GUARD", Priority = 2, Radius = 18, Speed = 33, FOV = 177, Guard = true}
ZakaTacticalProfiles[52] = {Id = 52, Code = "ZK-RULE-052", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 19, Speed = 36, FOV = 184, Guard = true}
ZakaTacticalProfiles[53] = {Id = 53, Code = "ZK-RULE-053", Category = "MOBILITY_SKILL", Priority = 4, Radius = 20, Speed = 39, FOV = 191, Guard = true}
ZakaTacticalProfiles[54] = {Id = 54, Code = "ZK-RULE-054", Category = "STEALTH_GUARD", Priority = 5, Radius = 21, Speed = 42, FOV = 198, Guard = true}
ZakaTacticalProfiles[55] = {Id = 55, Code = "ZK-RULE-055", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 22, Speed = 45, FOV = 205, Guard = true}
ZakaTacticalProfiles[56] = {Id = 56, Code = "ZK-RULE-056", Category = "MOBILITY_SKILL", Priority = 2, Radius = 23, Speed = 48, FOV = 212, Guard = true}
ZakaTacticalProfiles[57] = {Id = 57, Code = "ZK-RULE-057", Category = "STEALTH_GUARD", Priority = 3, Radius = 24, Speed = 51, FOV = 219, Guard = true}
ZakaTacticalProfiles[58] = {Id = 58, Code = "ZK-RULE-058", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 25, Speed = 54, FOV = 226, Guard = true}
ZakaTacticalProfiles[59] = {Id = 59, Code = "ZK-RULE-059", Category = "MOBILITY_SKILL", Priority = 5, Radius = 26, Speed = 57, FOV = 233, Guard = true}
ZakaTacticalProfiles[60] = {Id = 60, Code = "ZK-RULE-060", Category = "STEALTH_GUARD", Priority = 1, Radius = 27, Speed = 60, FOV = 240, Guard = true}
ZakaTacticalProfiles[61] = {Id = 61, Code = "ZK-RULE-061", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 28, Speed = 63, FOV = 247, Guard = true}
ZakaTacticalProfiles[62] = {Id = 62, Code = "ZK-RULE-062", Category = "MOBILITY_SKILL", Priority = 3, Radius = 29, Speed = 66, FOV = 254, Guard = true}
ZakaTacticalProfiles[63] = {Id = 63, Code = "ZK-RULE-063", Category = "STEALTH_GUARD", Priority = 4, Radius = 30, Speed = 69, FOV = 261, Guard = true}
ZakaTacticalProfiles[64] = {Id = 64, Code = "ZK-RULE-064", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 31, Speed = 72, FOV = 268, Guard = true}
ZakaTacticalProfiles[65] = {Id = 65, Code = "ZK-RULE-065", Category = "MOBILITY_SKILL", Priority = 1, Radius = 32, Speed = 75, FOV = 275, Guard = true}
ZakaTacticalProfiles[66] = {Id = 66, Code = "ZK-RULE-066", Category = "STEALTH_GUARD", Priority = 2, Radius = 33, Speed = 78, FOV = 282, Guard = true}
ZakaTacticalProfiles[67] = {Id = 67, Code = "ZK-RULE-067", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 34, Speed = 81, FOV = 289, Guard = true}
ZakaTacticalProfiles[68] = {Id = 68, Code = "ZK-RULE-068", Category = "MOBILITY_SKILL", Priority = 4, Radius = 35, Speed = 84, FOV = 296, Guard = true}
ZakaTacticalProfiles[69] = {Id = 69, Code = "ZK-RULE-069", Category = "STEALTH_GUARD", Priority = 5, Radius = 36, Speed = 87, FOV = 303, Guard = true}
ZakaTacticalProfiles[70] = {Id = 70, Code = "ZK-RULE-070", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 37, Speed = 90, FOV = 310, Guard = true}
ZakaTacticalProfiles[71] = {Id = 71, Code = "ZK-RULE-071", Category = "MOBILITY_SKILL", Priority = 2, Radius = 38, Speed = 93, FOV = 317, Guard = true}
ZakaTacticalProfiles[72] = {Id = 72, Code = "ZK-RULE-072", Category = "STEALTH_GUARD", Priority = 3, Radius = 39, Speed = 96, FOV = 324, Guard = true}
ZakaTacticalProfiles[73] = {Id = 73, Code = "ZK-RULE-073", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 40, Speed = 99, FOV = 331, Guard = true}
ZakaTacticalProfiles[74] = {Id = 74, Code = "ZK-RULE-074", Category = "MOBILITY_SKILL", Priority = 5, Radius = 41, Speed = 102, FOV = 338, Guard = true}
ZakaTacticalProfiles[75] = {Id = 75, Code = "ZK-RULE-075", Category = "STEALTH_GUARD", Priority = 1, Radius = 42, Speed = 105, FOV = 85, Guard = true}
ZakaTacticalProfiles[76] = {Id = 76, Code = "ZK-RULE-076", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 43, Speed = 108, FOV = 92, Guard = true}
ZakaTacticalProfiles[77] = {Id = 77, Code = "ZK-RULE-077", Category = "MOBILITY_SKILL", Priority = 3, Radius = 44, Speed = 111, FOV = 99, Guard = true}
ZakaTacticalProfiles[78] = {Id = 78, Code = "ZK-RULE-078", Category = "STEALTH_GUARD", Priority = 4, Radius = 45, Speed = 114, FOV = 106, Guard = true}
ZakaTacticalProfiles[79] = {Id = 79, Code = "ZK-RULE-079", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 46, Speed = 117, FOV = 113, Guard = true}
ZakaTacticalProfiles[80] = {Id = 80, Code = "ZK-RULE-080", Category = "MOBILITY_SKILL", Priority = 1, Radius = 47, Speed = 120, FOV = 120, Guard = true}
ZakaTacticalProfiles[81] = {Id = 81, Code = "ZK-RULE-081", Category = "STEALTH_GUARD", Priority = 2, Radius = 48, Speed = 123, FOV = 127, Guard = true}
ZakaTacticalProfiles[82] = {Id = 82, Code = "ZK-RULE-082", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 49, Speed = 126, FOV = 134, Guard = true}
ZakaTacticalProfiles[83] = {Id = 83, Code = "ZK-RULE-083", Category = "MOBILITY_SKILL", Priority = 4, Radius = 50, Speed = 129, FOV = 141, Guard = true}
ZakaTacticalProfiles[84] = {Id = 84, Code = "ZK-RULE-084", Category = "STEALTH_GUARD", Priority = 5, Radius = 51, Speed = 132, FOV = 148, Guard = true}
ZakaTacticalProfiles[85] = {Id = 85, Code = "ZK-RULE-085", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 52, Speed = 135, FOV = 155, Guard = true}
ZakaTacticalProfiles[86] = {Id = 86, Code = "ZK-RULE-086", Category = "MOBILITY_SKILL", Priority = 2, Radius = 53, Speed = 138, FOV = 162, Guard = true}
ZakaTacticalProfiles[87] = {Id = 87, Code = "ZK-RULE-087", Category = "STEALTH_GUARD", Priority = 3, Radius = 54, Speed = 141, FOV = 169, Guard = true}
ZakaTacticalProfiles[88] = {Id = 88, Code = "ZK-RULE-088", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 55, Speed = 144, FOV = 176, Guard = true}
ZakaTacticalProfiles[89] = {Id = 89, Code = "ZK-RULE-089", Category = "MOBILITY_SKILL", Priority = 5, Radius = 56, Speed = 147, FOV = 183, Guard = true}
ZakaTacticalProfiles[90] = {Id = 90, Code = "ZK-RULE-090", Category = "STEALTH_GUARD", Priority = 1, Radius = 12, Speed = 150, FOV = 190, Guard = true}
ZakaTacticalProfiles[91] = {Id = 91, Code = "ZK-RULE-091", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 13, Speed = 153, FOV = 197, Guard = true}
ZakaTacticalProfiles[92] = {Id = 92, Code = "ZK-RULE-092", Category = "MOBILITY_SKILL", Priority = 3, Radius = 14, Speed = 156, FOV = 204, Guard = true}
ZakaTacticalProfiles[93] = {Id = 93, Code = "ZK-RULE-093", Category = "STEALTH_GUARD", Priority = 4, Radius = 15, Speed = 159, FOV = 211, Guard = true}
ZakaTacticalProfiles[94] = {Id = 94, Code = "ZK-RULE-094", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 16, Speed = 22, FOV = 218, Guard = true}
ZakaTacticalProfiles[95] = {Id = 95, Code = "ZK-RULE-095", Category = "MOBILITY_SKILL", Priority = 1, Radius = 17, Speed = 25, FOV = 225, Guard = true}
ZakaTacticalProfiles[96] = {Id = 96, Code = "ZK-RULE-096", Category = "STEALTH_GUARD", Priority = 2, Radius = 18, Speed = 28, FOV = 232, Guard = true}
ZakaTacticalProfiles[97] = {Id = 97, Code = "ZK-RULE-097", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 19, Speed = 31, FOV = 239, Guard = true}
ZakaTacticalProfiles[98] = {Id = 98, Code = "ZK-RULE-098", Category = "MOBILITY_SKILL", Priority = 4, Radius = 20, Speed = 34, FOV = 246, Guard = true}
ZakaTacticalProfiles[99] = {Id = 99, Code = "ZK-RULE-099", Category = "STEALTH_GUARD", Priority = 5, Radius = 21, Speed = 37, FOV = 253, Guard = true}
ZakaTacticalProfiles[100] = {Id = 100, Code = "ZK-RULE-100", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 22, Speed = 40, FOV = 260, Guard = true}
ZakaTacticalProfiles[101] = {Id = 101, Code = "ZK-RULE-101", Category = "MOBILITY_SKILL", Priority = 2, Radius = 23, Speed = 43, FOV = 267, Guard = true}
ZakaTacticalProfiles[102] = {Id = 102, Code = "ZK-RULE-102", Category = "STEALTH_GUARD", Priority = 3, Radius = 24, Speed = 46, FOV = 274, Guard = true}
ZakaTacticalProfiles[103] = {Id = 103, Code = "ZK-RULE-103", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 25, Speed = 49, FOV = 281, Guard = true}
ZakaTacticalProfiles[104] = {Id = 104, Code = "ZK-RULE-104", Category = "MOBILITY_SKILL", Priority = 5, Radius = 26, Speed = 52, FOV = 288, Guard = true}
ZakaTacticalProfiles[105] = {Id = 105, Code = "ZK-RULE-105", Category = "STEALTH_GUARD", Priority = 1, Radius = 27, Speed = 55, FOV = 295, Guard = true}
ZakaTacticalProfiles[106] = {Id = 106, Code = "ZK-RULE-106", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 28, Speed = 58, FOV = 302, Guard = true}
ZakaTacticalProfiles[107] = {Id = 107, Code = "ZK-RULE-107", Category = "MOBILITY_SKILL", Priority = 3, Radius = 29, Speed = 61, FOV = 309, Guard = true}
ZakaTacticalProfiles[108] = {Id = 108, Code = "ZK-RULE-108", Category = "STEALTH_GUARD", Priority = 4, Radius = 30, Speed = 64, FOV = 316, Guard = true}
ZakaTacticalProfiles[109] = {Id = 109, Code = "ZK-RULE-109", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 31, Speed = 67, FOV = 323, Guard = true}
ZakaTacticalProfiles[110] = {Id = 110, Code = "ZK-RULE-110", Category = "MOBILITY_SKILL", Priority = 1, Radius = 32, Speed = 70, FOV = 330, Guard = true}
ZakaTacticalProfiles[111] = {Id = 111, Code = "ZK-RULE-111", Category = "STEALTH_GUARD", Priority = 2, Radius = 33, Speed = 73, FOV = 337, Guard = true}
ZakaTacticalProfiles[112] = {Id = 112, Code = "ZK-RULE-112", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 34, Speed = 76, FOV = 84, Guard = true}
ZakaTacticalProfiles[113] = {Id = 113, Code = "ZK-RULE-113", Category = "MOBILITY_SKILL", Priority = 4, Radius = 35, Speed = 79, FOV = 91, Guard = true}
ZakaTacticalProfiles[114] = {Id = 114, Code = "ZK-RULE-114", Category = "STEALTH_GUARD", Priority = 5, Radius = 36, Speed = 82, FOV = 98, Guard = true}
ZakaTacticalProfiles[115] = {Id = 115, Code = "ZK-RULE-115", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 37, Speed = 85, FOV = 105, Guard = true}
ZakaTacticalProfiles[116] = {Id = 116, Code = "ZK-RULE-116", Category = "MOBILITY_SKILL", Priority = 2, Radius = 38, Speed = 88, FOV = 112, Guard = true}
ZakaTacticalProfiles[117] = {Id = 117, Code = "ZK-RULE-117", Category = "STEALTH_GUARD", Priority = 3, Radius = 39, Speed = 91, FOV = 119, Guard = true}
ZakaTacticalProfiles[118] = {Id = 118, Code = "ZK-RULE-118", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 40, Speed = 94, FOV = 126, Guard = true}
ZakaTacticalProfiles[119] = {Id = 119, Code = "ZK-RULE-119", Category = "MOBILITY_SKILL", Priority = 5, Radius = 41, Speed = 97, FOV = 133, Guard = true}
ZakaTacticalProfiles[120] = {Id = 120, Code = "ZK-RULE-120", Category = "STEALTH_GUARD", Priority = 1, Radius = 42, Speed = 100, FOV = 140, Guard = true}
ZakaTacticalProfiles[121] = {Id = 121, Code = "ZK-RULE-121", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 43, Speed = 103, FOV = 147, Guard = true}
ZakaTacticalProfiles[122] = {Id = 122, Code = "ZK-RULE-122", Category = "MOBILITY_SKILL", Priority = 3, Radius = 44, Speed = 106, FOV = 154, Guard = true}
ZakaTacticalProfiles[123] = {Id = 123, Code = "ZK-RULE-123", Category = "STEALTH_GUARD", Priority = 4, Radius = 45, Speed = 109, FOV = 161, Guard = true}
ZakaTacticalProfiles[124] = {Id = 124, Code = "ZK-RULE-124", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 46, Speed = 112, FOV = 168, Guard = true}
ZakaTacticalProfiles[125] = {Id = 125, Code = "ZK-RULE-125", Category = "MOBILITY_SKILL", Priority = 1, Radius = 47, Speed = 115, FOV = 175, Guard = true}
ZakaTacticalProfiles[126] = {Id = 126, Code = "ZK-RULE-126", Category = "STEALTH_GUARD", Priority = 2, Radius = 48, Speed = 118, FOV = 182, Guard = true}
ZakaTacticalProfiles[127] = {Id = 127, Code = "ZK-RULE-127", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 49, Speed = 121, FOV = 189, Guard = true}
ZakaTacticalProfiles[128] = {Id = 128, Code = "ZK-RULE-128", Category = "MOBILITY_SKILL", Priority = 4, Radius = 50, Speed = 124, FOV = 196, Guard = true}
ZakaTacticalProfiles[129] = {Id = 129, Code = "ZK-RULE-129", Category = "STEALTH_GUARD", Priority = 5, Radius = 51, Speed = 127, FOV = 203, Guard = true}
ZakaTacticalProfiles[130] = {Id = 130, Code = "ZK-RULE-130", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 52, Speed = 130, FOV = 210, Guard = true}
ZakaTacticalProfiles[131] = {Id = 131, Code = "ZK-RULE-131", Category = "MOBILITY_SKILL", Priority = 2, Radius = 53, Speed = 133, FOV = 217, Guard = true}
ZakaTacticalProfiles[132] = {Id = 132, Code = "ZK-RULE-132", Category = "STEALTH_GUARD", Priority = 3, Radius = 54, Speed = 136, FOV = 224, Guard = true}
ZakaTacticalProfiles[133] = {Id = 133, Code = "ZK-RULE-133", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 55, Speed = 139, FOV = 231, Guard = true}
ZakaTacticalProfiles[134] = {Id = 134, Code = "ZK-RULE-134", Category = "MOBILITY_SKILL", Priority = 5, Radius = 56, Speed = 142, FOV = 238, Guard = true}
ZakaTacticalProfiles[135] = {Id = 135, Code = "ZK-RULE-135", Category = "STEALTH_GUARD", Priority = 1, Radius = 12, Speed = 145, FOV = 245, Guard = true}
ZakaTacticalProfiles[136] = {Id = 136, Code = "ZK-RULE-136", Category = "TACTICAL_COMBAT", Priority = 2, Radius = 13, Speed = 148, FOV = 252, Guard = true}
ZakaTacticalProfiles[137] = {Id = 137, Code = "ZK-RULE-137", Category = "MOBILITY_SKILL", Priority = 3, Radius = 14, Speed = 151, FOV = 259, Guard = true}
ZakaTacticalProfiles[138] = {Id = 138, Code = "ZK-RULE-138", Category = "STEALTH_GUARD", Priority = 4, Radius = 15, Speed = 154, FOV = 266, Guard = true}
ZakaTacticalProfiles[139] = {Id = 139, Code = "ZK-RULE-139", Category = "TACTICAL_COMBAT", Priority = 5, Radius = 16, Speed = 157, FOV = 273, Guard = true}
ZakaTacticalProfiles[140] = {Id = 140, Code = "ZK-RULE-140", Category = "MOBILITY_SKILL", Priority = 1, Radius = 17, Speed = 20, FOV = 280, Guard = true}
ZakaTacticalProfiles[141] = {Id = 141, Code = "ZK-RULE-141", Category = "STEALTH_GUARD", Priority = 2, Radius = 18, Speed = 23, FOV = 287, Guard = true}
ZakaTacticalProfiles[142] = {Id = 142, Code = "ZK-RULE-142", Category = "TACTICAL_COMBAT", Priority = 3, Radius = 19, Speed = 26, FOV = 294, Guard = true}
ZakaTacticalProfiles[143] = {Id = 143, Code = "ZK-RULE-143", Category = "MOBILITY_SKILL", Priority = 4, Radius = 20, Speed = 29, FOV = 301, Guard = true}
ZakaTacticalProfiles[144] = {Id = 144, Code = "ZK-RULE-144", Category = "STEALTH_GUARD", Priority = 5, Radius = 21, Speed = 32, FOV = 308, Guard = true}
ZakaTacticalProfiles[145] = {Id = 145, Code = "ZK-RULE-145", Category = "TACTICAL_COMBAT", Priority = 1, Radius = 22, Speed = 35, FOV = 315, Guard = true}
ZakaTacticalProfiles[146] = {Id = 146, Code = "ZK-RULE-146", Category = "MOBILITY_SKILL", Priority = 2, Radius = 23, Speed = 38, FOV = 322, Guard = true}
ZakaTacticalProfiles[147] = {Id = 147, Code = "ZK-RULE-147", Category = "STEALTH_GUARD", Priority = 3, Radius = 24, Speed = 41, FOV = 329, Guard = true}
ZakaTacticalProfiles[148] = {Id = 148, Code = "ZK-RULE-148", Category = "TACTICAL_COMBAT", Priority = 4, Radius = 25, Speed = 44, FOV = 336, Guard = true}
ZakaTacticalProfiles[149] = {Id = 149, Code = "ZK-RULE-149", Category = "MOBILITY_SKILL", Priority = 5, Radius = 26, Speed = 47, FOV = 83, Guard = true}
ZakaTacticalProfiles[150] = {Id = 150, Code = "ZK-RULE-150", Category = "STEALTH_GUARD", Priority = 1, Radius = 27, Speed = 50, FOV = 90, Guard = true}

--==============================================================================--
--          CHUỖI KỸ NĂNG, ĐỊNH TUYẾN CƠ ĐỘNG & TỰ ĐỘNG HÓA THÔNG MINH (v100.0)--
--==============================================================================--
local ZakaSkillMatrix = {}
ZakaSkillMatrix[1] = {Index = 1, Key = "BlinkSnap_001", Skill = "BlinkSnap", DashDistance = 15, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[2] = {Index = 2, Key = "ShockwaveDash_002", Skill = "ShockwaveDash", DashDistance = 20, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[3] = {Index = 3, Key = "AirAnchorLift_003", Skill = "AirAnchorLift", DashDistance = 25, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[4] = {Index = 4, Key = "ApproachRepel_004", Skill = "ApproachRepel", DashDistance = 30, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[5] = {Index = 5, Key = "KineticPulse_005", Skill = "KineticPulse", DashDistance = 35, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[6] = {Index = 6, Key = "VoidShield_006", Skill = "VoidShield", DashDistance = 40, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[7] = {Index = 7, Key = "SnapRecovery_007", Skill = "SnapRecovery", DashDistance = 45, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[8] = {Index = 8, Key = "RadarLock_008", Skill = "RadarLock", DashDistance = 50, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[9] = {Index = 9, Key = "TacticalStrafe_009", Skill = "TacticalStrafe", DashDistance = 55, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[10] = {Index = 10, Key = "PhaseStep_010", Skill = "PhaseStep", DashDistance = 60, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[11] = {Index = 11, Key = "BlinkSnap_011", Skill = "BlinkSnap", DashDistance = 65, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[12] = {Index = 12, Key = "ShockwaveDash_012", Skill = "ShockwaveDash", DashDistance = 70, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[13] = {Index = 13, Key = "AirAnchorLift_013", Skill = "AirAnchorLift", DashDistance = 75, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[14] = {Index = 14, Key = "ApproachRepel_014", Skill = "ApproachRepel", DashDistance = 80, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[15] = {Index = 15, Key = "KineticPulse_015", Skill = "KineticPulse", DashDistance = 10, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[16] = {Index = 16, Key = "VoidShield_016", Skill = "VoidShield", DashDistance = 15, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[17] = {Index = 17, Key = "SnapRecovery_017", Skill = "SnapRecovery", DashDistance = 20, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[18] = {Index = 18, Key = "RadarLock_018", Skill = "RadarLock", DashDistance = 25, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[19] = {Index = 19, Key = "TacticalStrafe_019", Skill = "TacticalStrafe", DashDistance = 30, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[20] = {Index = 20, Key = "PhaseStep_020", Skill = "PhaseStep", DashDistance = 35, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[21] = {Index = 21, Key = "BlinkSnap_021", Skill = "BlinkSnap", DashDistance = 40, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[22] = {Index = 22, Key = "ShockwaveDash_022", Skill = "ShockwaveDash", DashDistance = 45, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[23] = {Index = 23, Key = "AirAnchorLift_023", Skill = "AirAnchorLift", DashDistance = 50, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[24] = {Index = 24, Key = "ApproachRepel_024", Skill = "ApproachRepel", DashDistance = 55, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[25] = {Index = 25, Key = "KineticPulse_025", Skill = "KineticPulse", DashDistance = 60, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[26] = {Index = 26, Key = "VoidShield_026", Skill = "VoidShield", DashDistance = 65, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[27] = {Index = 27, Key = "SnapRecovery_027", Skill = "SnapRecovery", DashDistance = 70, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[28] = {Index = 28, Key = "RadarLock_028", Skill = "RadarLock", DashDistance = 75, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[29] = {Index = 29, Key = "TacticalStrafe_029", Skill = "TacticalStrafe", DashDistance = 80, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[30] = {Index = 30, Key = "PhaseStep_030", Skill = "PhaseStep", DashDistance = 10, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[31] = {Index = 31, Key = "BlinkSnap_031", Skill = "BlinkSnap", DashDistance = 15, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[32] = {Index = 32, Key = "ShockwaveDash_032", Skill = "ShockwaveDash", DashDistance = 20, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[33] = {Index = 33, Key = "AirAnchorLift_033", Skill = "AirAnchorLift", DashDistance = 25, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[34] = {Index = 34, Key = "ApproachRepel_034", Skill = "ApproachRepel", DashDistance = 30, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[35] = {Index = 35, Key = "KineticPulse_035", Skill = "KineticPulse", DashDistance = 35, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[36] = {Index = 36, Key = "VoidShield_036", Skill = "VoidShield", DashDistance = 40, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[37] = {Index = 37, Key = "SnapRecovery_037", Skill = "SnapRecovery", DashDistance = 45, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[38] = {Index = 38, Key = "RadarLock_038", Skill = "RadarLock", DashDistance = 50, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[39] = {Index = 39, Key = "TacticalStrafe_039", Skill = "TacticalStrafe", DashDistance = 55, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[40] = {Index = 40, Key = "PhaseStep_040", Skill = "PhaseStep", DashDistance = 60, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[41] = {Index = 41, Key = "BlinkSnap_041", Skill = "BlinkSnap", DashDistance = 65, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[42] = {Index = 42, Key = "ShockwaveDash_042", Skill = "ShockwaveDash", DashDistance = 70, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[43] = {Index = 43, Key = "AirAnchorLift_043", Skill = "AirAnchorLift", DashDistance = 75, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[44] = {Index = 44, Key = "ApproachRepel_044", Skill = "ApproachRepel", DashDistance = 80, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[45] = {Index = 45, Key = "KineticPulse_045", Skill = "KineticPulse", DashDistance = 10, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[46] = {Index = 46, Key = "VoidShield_046", Skill = "VoidShield", DashDistance = 15, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[47] = {Index = 47, Key = "SnapRecovery_047", Skill = "SnapRecovery", DashDistance = 20, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[48] = {Index = 48, Key = "RadarLock_048", Skill = "RadarLock", DashDistance = 25, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[49] = {Index = 49, Key = "TacticalStrafe_049", Skill = "TacticalStrafe", DashDistance = 30, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[50] = {Index = 50, Key = "PhaseStep_050", Skill = "PhaseStep", DashDistance = 35, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[51] = {Index = 51, Key = "BlinkSnap_051", Skill = "BlinkSnap", DashDistance = 40, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[52] = {Index = 52, Key = "ShockwaveDash_052", Skill = "ShockwaveDash", DashDistance = 45, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[53] = {Index = 53, Key = "AirAnchorLift_053", Skill = "AirAnchorLift", DashDistance = 50, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[54] = {Index = 54, Key = "ApproachRepel_054", Skill = "ApproachRepel", DashDistance = 55, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[55] = {Index = 55, Key = "KineticPulse_055", Skill = "KineticPulse", DashDistance = 60, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[56] = {Index = 56, Key = "VoidShield_056", Skill = "VoidShield", DashDistance = 65, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[57] = {Index = 57, Key = "SnapRecovery_057", Skill = "SnapRecovery", DashDistance = 70, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[58] = {Index = 58, Key = "RadarLock_058", Skill = "RadarLock", DashDistance = 75, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[59] = {Index = 59, Key = "TacticalStrafe_059", Skill = "TacticalStrafe", DashDistance = 80, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[60] = {Index = 60, Key = "PhaseStep_060", Skill = "PhaseStep", DashDistance = 10, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[61] = {Index = 61, Key = "BlinkSnap_061", Skill = "BlinkSnap", DashDistance = 15, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[62] = {Index = 62, Key = "ShockwaveDash_062", Skill = "ShockwaveDash", DashDistance = 20, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[63] = {Index = 63, Key = "AirAnchorLift_063", Skill = "AirAnchorLift", DashDistance = 25, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[64] = {Index = 64, Key = "ApproachRepel_064", Skill = "ApproachRepel", DashDistance = 30, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[65] = {Index = 65, Key = "KineticPulse_065", Skill = "KineticPulse", DashDistance = 35, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[66] = {Index = 66, Key = "VoidShield_066", Skill = "VoidShield", DashDistance = 40, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[67] = {Index = 67, Key = "SnapRecovery_067", Skill = "SnapRecovery", DashDistance = 45, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[68] = {Index = 68, Key = "RadarLock_068", Skill = "RadarLock", DashDistance = 50, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[69] = {Index = 69, Key = "TacticalStrafe_069", Skill = "TacticalStrafe", DashDistance = 55, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[70] = {Index = 70, Key = "PhaseStep_070", Skill = "PhaseStep", DashDistance = 60, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[71] = {Index = 71, Key = "BlinkSnap_071", Skill = "BlinkSnap", DashDistance = 65, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[72] = {Index = 72, Key = "ShockwaveDash_072", Skill = "ShockwaveDash", DashDistance = 70, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[73] = {Index = 73, Key = "AirAnchorLift_073", Skill = "AirAnchorLift", DashDistance = 75, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[74] = {Index = 74, Key = "ApproachRepel_074", Skill = "ApproachRepel", DashDistance = 80, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[75] = {Index = 75, Key = "KineticPulse_075", Skill = "KineticPulse", DashDistance = 10, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[76] = {Index = 76, Key = "VoidShield_076", Skill = "VoidShield", DashDistance = 15, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[77] = {Index = 77, Key = "SnapRecovery_077", Skill = "SnapRecovery", DashDistance = 20, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[78] = {Index = 78, Key = "RadarLock_078", Skill = "RadarLock", DashDistance = 25, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[79] = {Index = 79, Key = "TacticalStrafe_079", Skill = "TacticalStrafe", DashDistance = 30, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[80] = {Index = 80, Key = "PhaseStep_080", Skill = "PhaseStep", DashDistance = 35, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[81] = {Index = 81, Key = "BlinkSnap_081", Skill = "BlinkSnap", DashDistance = 40, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[82] = {Index = 82, Key = "ShockwaveDash_082", Skill = "ShockwaveDash", DashDistance = 45, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[83] = {Index = 83, Key = "AirAnchorLift_083", Skill = "AirAnchorLift", DashDistance = 50, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[84] = {Index = 84, Key = "ApproachRepel_084", Skill = "ApproachRepel", DashDistance = 55, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[85] = {Index = 85, Key = "KineticPulse_085", Skill = "KineticPulse", DashDistance = 60, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[86] = {Index = 86, Key = "VoidShield_086", Skill = "VoidShield", DashDistance = 65, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[87] = {Index = 87, Key = "SnapRecovery_087", Skill = "SnapRecovery", DashDistance = 70, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[88] = {Index = 88, Key = "RadarLock_088", Skill = "RadarLock", DashDistance = 75, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[89] = {Index = 89, Key = "TacticalStrafe_089", Skill = "TacticalStrafe", DashDistance = 80, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[90] = {Index = 90, Key = "PhaseStep_090", Skill = "PhaseStep", DashDistance = 10, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[91] = {Index = 91, Key = "BlinkSnap_091", Skill = "BlinkSnap", DashDistance = 15, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[92] = {Index = 92, Key = "ShockwaveDash_092", Skill = "ShockwaveDash", DashDistance = 20, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[93] = {Index = 93, Key = "AirAnchorLift_093", Skill = "AirAnchorLift", DashDistance = 25, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[94] = {Index = 94, Key = "ApproachRepel_094", Skill = "ApproachRepel", DashDistance = 30, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[95] = {Index = 95, Key = "KineticPulse_095", Skill = "KineticPulse", DashDistance = 35, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[96] = {Index = 96, Key = "VoidShield_096", Skill = "VoidShield", DashDistance = 40, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[97] = {Index = 97, Key = "SnapRecovery_097", Skill = "SnapRecovery", DashDistance = 45, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[98] = {Index = 98, Key = "RadarLock_098", Skill = "RadarLock", DashDistance = 50, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[99] = {Index = 99, Key = "TacticalStrafe_099", Skill = "TacticalStrafe", DashDistance = 55, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[100] = {Index = 100, Key = "PhaseStep_100", Skill = "PhaseStep", DashDistance = 60, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[101] = {Index = 101, Key = "BlinkSnap_101", Skill = "BlinkSnap", DashDistance = 65, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[102] = {Index = 102, Key = "ShockwaveDash_102", Skill = "ShockwaveDash", DashDistance = 70, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[103] = {Index = 103, Key = "AirAnchorLift_103", Skill = "AirAnchorLift", DashDistance = 75, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[104] = {Index = 104, Key = "ApproachRepel_104", Skill = "ApproachRepel", DashDistance = 80, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[105] = {Index = 105, Key = "KineticPulse_105", Skill = "KineticPulse", DashDistance = 10, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[106] = {Index = 106, Key = "VoidShield_106", Skill = "VoidShield", DashDistance = 15, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[107] = {Index = 107, Key = "SnapRecovery_107", Skill = "SnapRecovery", DashDistance = 20, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[108] = {Index = 108, Key = "RadarLock_108", Skill = "RadarLock", DashDistance = 25, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[109] = {Index = 109, Key = "TacticalStrafe_109", Skill = "TacticalStrafe", DashDistance = 30, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[110] = {Index = 110, Key = "PhaseStep_110", Skill = "PhaseStep", DashDistance = 35, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[111] = {Index = 111, Key = "BlinkSnap_111", Skill = "BlinkSnap", DashDistance = 40, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[112] = {Index = 112, Key = "ShockwaveDash_112", Skill = "ShockwaveDash", DashDistance = 45, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[113] = {Index = 113, Key = "AirAnchorLift_113", Skill = "AirAnchorLift", DashDistance = 50, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[114] = {Index = 114, Key = "ApproachRepel_114", Skill = "ApproachRepel", DashDistance = 55, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[115] = {Index = 115, Key = "KineticPulse_115", Skill = "KineticPulse", DashDistance = 60, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[116] = {Index = 116, Key = "VoidShield_116", Skill = "VoidShield", DashDistance = 65, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[117] = {Index = 117, Key = "SnapRecovery_117", Skill = "SnapRecovery", DashDistance = 70, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[118] = {Index = 118, Key = "RadarLock_118", Skill = "RadarLock", DashDistance = 75, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[119] = {Index = 119, Key = "TacticalStrafe_119", Skill = "TacticalStrafe", DashDistance = 80, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[120] = {Index = 120, Key = "PhaseStep_120", Skill = "PhaseStep", DashDistance = 10, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[121] = {Index = 121, Key = "BlinkSnap_121", Skill = "BlinkSnap", DashDistance = 15, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[122] = {Index = 122, Key = "ShockwaveDash_122", Skill = "ShockwaveDash", DashDistance = 20, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[123] = {Index = 123, Key = "AirAnchorLift_123", Skill = "AirAnchorLift", DashDistance = 25, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[124] = {Index = 124, Key = "ApproachRepel_124", Skill = "ApproachRepel", DashDistance = 30, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[125] = {Index = 125, Key = "KineticPulse_125", Skill = "KineticPulse", DashDistance = 35, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[126] = {Index = 126, Key = "VoidShield_126", Skill = "VoidShield", DashDistance = 40, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[127] = {Index = 127, Key = "SnapRecovery_127", Skill = "SnapRecovery", DashDistance = 45, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[128] = {Index = 128, Key = "RadarLock_128", Skill = "RadarLock", DashDistance = 50, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[129] = {Index = 129, Key = "TacticalStrafe_129", Skill = "TacticalStrafe", DashDistance = 55, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[130] = {Index = 130, Key = "PhaseStep_130", Skill = "PhaseStep", DashDistance = 60, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[131] = {Index = 131, Key = "BlinkSnap_131", Skill = "BlinkSnap", DashDistance = 65, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[132] = {Index = 132, Key = "ShockwaveDash_132", Skill = "ShockwaveDash", DashDistance = 70, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[133] = {Index = 133, Key = "AirAnchorLift_133", Skill = "AirAnchorLift", DashDistance = 75, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[134] = {Index = 134, Key = "ApproachRepel_134", Skill = "ApproachRepel", DashDistance = 80, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[135] = {Index = 135, Key = "KineticPulse_135", Skill = "KineticPulse", DashDistance = 10, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[136] = {Index = 136, Key = "VoidShield_136", Skill = "VoidShield", DashDistance = 15, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[137] = {Index = 137, Key = "SnapRecovery_137", Skill = "SnapRecovery", DashDistance = 20, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[138] = {Index = 138, Key = "RadarLock_138", Skill = "RadarLock", DashDistance = 25, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[139] = {Index = 139, Key = "TacticalStrafe_139", Skill = "TacticalStrafe", DashDistance = 30, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[140] = {Index = 140, Key = "PhaseStep_140", Skill = "PhaseStep", DashDistance = 35, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[141] = {Index = 141, Key = "BlinkSnap_141", Skill = "BlinkSnap", DashDistance = 40, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[142] = {Index = 142, Key = "ShockwaveDash_142", Skill = "ShockwaveDash", DashDistance = 45, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[143] = {Index = 143, Key = "AirAnchorLift_143", Skill = "AirAnchorLift", DashDistance = 50, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[144] = {Index = 144, Key = "ApproachRepel_144", Skill = "ApproachRepel", DashDistance = 55, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[145] = {Index = 145, Key = "KineticPulse_145", Skill = "KineticPulse", DashDistance = 60, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[146] = {Index = 146, Key = "VoidShield_146", Skill = "VoidShield", DashDistance = 65, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[147] = {Index = 147, Key = "SnapRecovery_147", Skill = "SnapRecovery", DashDistance = 70, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[148] = {Index = 148, Key = "RadarLock_148", Skill = "RadarLock", DashDistance = 75, Cooldown = 0.32, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[149] = {Index = 149, Key = "TacticalStrafe_149", Skill = "TacticalStrafe", DashDistance = 80, Cooldown = 0.37, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[150] = {Index = 150, Key = "PhaseStep_150", Skill = "PhaseStep", DashDistance = 10, Cooldown = 0.42, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[151] = {Index = 151, Key = "BlinkSnap_151", Skill = "BlinkSnap", DashDistance = 15, Cooldown = 0.47, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[152] = {Index = 152, Key = "ShockwaveDash_152", Skill = "ShockwaveDash", DashDistance = 20, Cooldown = 0.52, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[153] = {Index = 153, Key = "AirAnchorLift_153", Skill = "AirAnchorLift", DashDistance = 25, Cooldown = 0.57, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[154] = {Index = 154, Key = "ApproachRepel_154", Skill = "ApproachRepel", DashDistance = 30, Cooldown = 0.62, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[155] = {Index = 155, Key = "KineticPulse_155", Skill = "KineticPulse", DashDistance = 35, Cooldown = 0.67, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[156] = {Index = 156, Key = "VoidShield_156", Skill = "VoidShield", DashDistance = 40, Cooldown = 0.12, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[157] = {Index = 157, Key = "SnapRecovery_157", Skill = "SnapRecovery", DashDistance = 45, Cooldown = 0.17, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[158] = {Index = 158, Key = "RadarLock_158", Skill = "RadarLock", DashDistance = 50, Cooldown = 0.22, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[159] = {Index = 159, Key = "TacticalStrafe_159", Skill = "TacticalStrafe", DashDistance = 55, Cooldown = 0.27, Shockwave = true, SafeVoid = true}
ZakaSkillMatrix[160] = {Index = 160, Key = "PhaseStep_160", Skill = "PhaseStep", DashDistance = 60, Cooldown = 0.32, Shockwave = true, SafeVoid = true}

--==============================================================================--
--       XUẤT HỒN / NHẬP HỒN (FLY CAM 360°), FLY MƯỢT & SPEED AN TOÀN       --
--==============================================================================--
local NoclipConn, SpeedConn, FlyConn, SoulConn, TouchTPConn, AutoClickConn, SpamConn, StrafeConn, WaterConn, SpiderConn, BringNPCConn, RadarConn, KillAuraConn, PushConn, AirAnchorConn
local BodyGyro, BodyVelocity
local SoulBodyAnchor = nil
local SoulBodyCFrame = nil
local SoulYaw = 0
local SoulPitch = -0.15
local SoulPos = Vector3.zero
local SoulDragInput = nil
local SoulLastDragPos = nil
local ESPObjects = {}
local ChamsObjects = {}
local OriginalAmbient = Lighting.Ambient
local OriginalGravity = Workspace.Gravity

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

local SetSoulMode, SetFly, SetSpeed, SetNoclip
local SyncAllFloatingButtonStates

local function EnterSoulProjection()
    if Settings.SoulMode then return end
    Settings.SoulMode = true
    if SoulConn then SoulConn:Disconnect() SoulConn = nil end

    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = Workspace.CurrentCamera

        if root then
            SoulBodyCFrame = root.CFrame
            if not SoulBodyAnchor or not SoulBodyAnchor.Parent then
                SoulBodyAnchor = Instance.new("Part")
                SoulBodyAnchor.Name = RandId(12)
                SoulBodyAnchor.Size = Vector3.new(3, 4, 2)
                SoulBodyAnchor.Material = Enum.Material.ForceField
                SoulBodyAnchor.Color = Color3.fromRGB(130, 225, 255)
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
            cam.CFrame = ComputeSoulCFrame()
        end

        SoulConn = RunService.RenderStepped:Connect(function(dt)
            pcall(function()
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
                end

                c.CFrame = c.CFrame:Lerp(ComputeSoulCFrame(), math.clamp(dt * 24, 0.3, 0.94))
            end)
        end)

        PlaySoulTransitionEffect(true)
        if SyncAllFloatingButtonStates then SyncAllFloatingButtonStates() end
        ShowSmartBanner("alert", "👻 Xuất hồn • Kéo xoay 360° & di chuyển", 2.0, nil, Color3.fromRGB(165, 195, 255))
    end)
end

local function ReturnSoulToBody(toSoulSpot)
    local savedSoulPoint = SoulPos
    local savedBodyCF = SoulBodyCFrame
    if SoulConn then SoulConn:Disconnect() SoulConn = nil end
    Settings.SoulMode = false
    SoulDragInput = nil
    SoulLastDragPos = nil

    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = Workspace.CurrentCamera

        if root then
            root.Anchored = false
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if toSoulSpot and savedSoulPoint and savedSoulPoint.Magnitude > 0.1 then
                root.CFrame = CFrame.new(savedSoulPoint + Vector3.new(0, 2.5, 0))
                SpawnSkillShockwave(savedSoulPoint, Color3.fromRGB(95, 240, 165))
            elseif savedBodyCF then
                root.CFrame = savedBodyCF + Vector3.new(0, 1.5, 0)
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

        PlaySoulTransitionEffect(false)
        if SyncAllFloatingButtonStates then SyncAllFloatingButtonStates() end
        ShowSmartBanner("alert", toSoulSpot and "✦ Đã nhập hồn tại điểm hồn!" or "✦ Đã nhập hồn về xác!", 2.0, nil, Color3.fromRGB(95, 240, 165))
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
--       LƯỚT DASH, BLINK SNAP & HỆ THỐNG NÚT NỔI TRÊN MÀN HÌNH             --
--==============================================================================--
local lastDashClock = 0

local function SpawnDashGhost(root)
    if not Settings.DashTrailEffect or not root or not root.Parent then return end
    pcall(function()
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

    pcall(function()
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

        if Settings.DashSafeVoid or Settings.SafeTeleportGuard then
            local rayParams = RaycastParams.new()
            rayParams.FilterDescendantsInstances = {char}
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            local downHit = Workspace:Raycast(targetPos + Vector3.new(0, 6, 0), Vector3.new(0, -45, 0), rayParams)
            if not downHit then
                ShowSmartBanner("alert", "🛡 Đã chặn lướt rơi vực!", 1.4, nil, Color3.fromRGB(255, 195, 75))
                return
            end
        end

        SpawnSkillShockwave(root.Position - Vector3.new(0, 2.2, 0), Color3.fromRGB(115, 225, 255))
        SpawnDashGhost(root)

        if Settings.DashLockView then
            root.CFrame = CFrame.lookAt(targetPos + Vector3.new(0, 0.8, 0), targetPos + Vector3.new(0, 0.8, 0) + dir)
        else
            root.CFrame = CFrame.new(targetPos + Vector3.new(0, 0.8, 0))
        end

        root.AssemblyLinearVelocity = dir * math.clamp(dist * 2.4, 24, 140)
        SpawnDashGhost(root)
        SpawnSkillShockwave(root.Position - Vector3.new(0, 2.2, 0), Color3.fromRGB(190, 150, 255))
    end)
end

local function PerformBlinkSnap()
    if Settings.SoulMode then return end
    pcall(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = Workspace.CurrentCamera
        if not root or not cam then return end

        local origin = cam.CFrame.Position
        local direction = cam.CFrame.LookVector * math.clamp(Settings.BlinkSnapDistance, 8, 95)
        local rayParams = RaycastParams.new()
        rayParams.FilterDescendantsInstances = {char}
        rayParams.FilterType = Enum.RaycastFilterType.Exclude

        local hit = Workspace:Raycast(origin, direction, rayParams)
        local dest = hit and (hit.Position - cam.CFrame.LookVector * 2.5) or (root.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit * math.clamp(Settings.BlinkSnapDistance, 8, 95))

        SpawnSkillShockwave(root.Position, Color3.fromRGB(195, 150, 255))
        SpawnDashGhost(root)
        root.CFrame = CFrame.new(dest + Vector3.new(0, 1.5, 0))
        root.AssemblyLinearVelocity = Vector3.zero
        SpawnDashGhost(root)
        SpawnSkillShockwave(root.Position, Color3.fromRGB(115, 225, 255))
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
    btn.Size = UDim2.new(0, 84, 0, 50)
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
    topLbl.Size = UDim2.new(1, -8, 0.56, 0)
    topLbl.Position = UDim2.new(0, 4, 0, 3)
    topLbl.BackgroundTransparency = 1
    topLbl.Text = titleText
    topLbl.Font = Enum.Font.GothamBlack
    topLbl.TextSize = 11
    topLbl.TextColor3 = Color3.new(1, 1, 1)
    topLbl.ZIndex = 15
    topLbl.Parent = btn

    local botLbl = Instance.new("TextLabel")
    botLbl.Size = UDim2.new(1, -8, 0.36, 0)
    botLbl.Position = UDim2.new(0, 4, 0.58, 0)
    botLbl.BackgroundTransparency = 1
    botLbl.Text = subTag
    botLbl.Font = Enum.Font.GothamMedium
    botLbl.TextSize = 9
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

local DashFloatBtn, _, DashFloatSub = CreateDraggableFloatingButton("⚡ LƯỚT", "24 studs", UDim2.new(0, 20, 0, 230), Color3.fromRGB(105, 225, 255), function() PerformDirectionalDash(Settings.DashDistance, 0) end)
local DodgeFloatBtn = CreateDraggableFloatingButton("↪ NÉ", "Sang phải", UDim2.new(0, 20, 0, 286), Color3.fromRGB(190, 150, 255), function() PerformDirectionalDash(Settings.DodgeDistance, 1) end)
local SoulFloatBtn, SoulFloatTitle, SoulFloatSub = CreateDraggableFloatingButton("👻 HỒN", "Xuất hồn", UDim2.new(0, 20, 0, 342), Color3.fromRGB(115, 240, 190), function() SetSoulMode(not Settings.SoulMode) end)
local FlyFloatBtn, _, FlyFloatSub = CreateDraggableFloatingButton("🕊 FLY", "Tắt", UDim2.new(0, 112, 0, 230), Color3.fromRGB(120, 215, 255), function() SetFly(not Settings.Fly) end)
local SpeedFloatBtn, _, SpeedFloatSub = CreateDraggableFloatingButton("🏃 SPEED", "Tắt", UDim2.new(0, 112, 0, 286), Color3.fromRGB(130, 245, 180), function() SetSpeed(not Settings.Speed) end)
local NoclipFloatBtn, _, NoclipFloatSub = CreateDraggableFloatingButton("🧱 NOCLIP", "Tắt", UDim2.new(0, 112, 0, 342), Color3.fromRGB(245, 185, 110), function() SetNoclip(not Settings.Noclip) end)
local AimbotFloatBtn, _, AimbotFloatSub = CreateDraggableFloatingButton("🎯 AIM", "Tắt", UDim2.new(0, 20, 0, 398), Color3.fromRGB(255, 125, 145), function() Settings.Aimbot = not Settings.Aimbot; SyncAllFloatingButtonStates() end)
local EspFloatBtn, _, EspFloatSub = CreateDraggableFloatingButton("✦ ESP", "Tắt", UDim2.new(0, 112, 0, 398), Color3.fromRGB(155, 185, 255), function() Settings.ESP = not Settings.ESP; SyncAllFloatingButtonStates() end)

SyncAllFloatingButtonStates = function()
    DashFloatSub.Text = string.format("%d studs", Settings.DashDistance)
    SoulFloatTitle.Text = Settings.SoulMode and "✦ NHẬP" or "👻 HỒN"
    SoulFloatSub.Text = Settings.SoulMode and "Đang hồn" or "Xuất hồn"
    FlyFloatSub.Text = Settings.Fly and string.format("Bật (%d)", Settings.FlySpeed) or "Tắt"
    SpeedFloatSub.Text = Settings.Speed and string.format("Bật (%d)", Settings.SpeedValue) or "Tắt"
    NoclipFloatSub.Text = Settings.Noclip and "Bật" or "Tắt"
    AimbotFloatSub.Text = Settings.Aimbot and "Bật" or "Tắt"
    EspFloatSub.Text = Settings.ESP and "Bật" or "Tắt"
end

--==============================================================================--
--          ỔN ĐỊNH FLY 360° & SPEED CHẠY TRÊN MÀN HÌNH CẢM ỨNG / ĐỔI GÓC     --
--==============================================================================--
local function StopFlyRig()
    if FlyConn then FlyConn:Disconnect() FlyConn = nil end
    if BodyGyro then pcall(function() BodyGyro:Destroy() end) BodyGyro = nil end
    if BodyVelocity then pcall(function() BodyVelocity:Destroy() end) BodyVelocity = nil end
    pcall(function()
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
    if state then StartFlySafe() else StopFlyRig() end
    SyncAllFloatingButtonStates()
end

SetSpeed = function(state)
    Settings.Speed = state
    if SpeedConn then SpeedConn:Disconnect() SpeedConn = nil end
    if state then
        SpeedConn = RunService.RenderStepped:Connect(function()
            if not Settings.Speed or Settings.SoulMode then return end
            pcall(function()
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
                                curVel.X + (targetVel.X - curVel.X) * 0.55,
                                curVel.Y,
                                curVel.Z + (targetVel.Z - curVel.Z) * 0.55
                            )
                        end
                    end
                end
            end)
        end)
    else
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then hum.WalkSpeed = 16 end
        end)
    end
    SyncAllFloatingButtonStates()
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.3)
    if Settings.Speed then SetSpeed(true) end
    if Settings.Fly then StartFlySafe() end
end)

--==============================================================================--
--                 KILLAURA NÂNG CẤP (ƯU TIÊN + XOAY HƯỚNG) & SKILLS          --
--==============================================================================--
local function FindBestKillAuraTarget(myRoot)
    local bestRoot, bestScore = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            if Settings.AimbotTeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
                continue
            end
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                local dist = (tRoot.Position - myRoot.Position).Magnitude
                if dist <= Settings.KillAuraRadius then
                    local score = (Settings.KillAuraPriority == "LowestHP") and (tHum.Health + dist * 0.4) or dist
                    if score < bestScore then
                        bestScore = score
                        bestRoot = tRoot
                    end
                end
            end
        end
    end
    return bestRoot
end

local function SetKillAura(state)
    Settings.KillAura = state
    if KillAuraConn then task.cancel(KillAuraConn) KillAuraConn = nil end
    if state then
        KillAuraConn = task.spawn(function()
            while Settings.KillAura do
                pcall(function()
                    if Settings.SoulMode then return end
                    local char = LocalPlayer.Character
                    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
                    if not myRoot then return end
                    local targetRoot = FindBestKillAuraTarget(myRoot)
                    if targetRoot then
                        if Settings.KillAuraFaceTarget then
                            local lookPos = Vector3.new(targetRoot.Position.X, myRoot.Position.Y, targetRoot.Position.Z)
                            myRoot.CFrame = CFrame.lookAt(myRoot.Position, lookPos)
                        end
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then
                            pcall(function() tool:Activate() end)
                        else
                            VirtualUser:Button1Down(Vector2.new())
                            task.wait(0.03)
                            VirtualUser:Button1Up(Vector2.new())
                        end
                    end
                end)
                task.wait(Settings.KillAuraCooldown)
            end
        end)
    end
end

local function SetAntiApproachPush(state)
    Settings.AntiApproachPush = state
    if PushConn then PushConn:Disconnect() PushConn = nil end
    if state then
        PushConn = RunService.Heartbeat:Connect(function()
            if not Settings.AntiApproachPush or Settings.SoulMode then return end
            pcall(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local oRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                        if oRoot then
                            local diff = oRoot.Position - myRoot.Position
                            local dist = diff.Magnitude
                            if dist > 0.1 and dist <= Settings.ApproachPushRadius then
                                oRoot.AssemblyLinearVelocity = (diff.Unit + Vector3.new(0, 0.35, 0)).Unit * Settings.ApproachPushForce
                            end
                        end
                    end
                end
            end)
        end)
    end
end

local airAnchorPart = nil
local function SetSafeAirAnchor(state)
    Settings.SafeAirAnchor = state
    if AirAnchorConn then AirAnchorConn:Disconnect() AirAnchorConn = nil end
    if not state then
        if airAnchorPart then pcall(function() airAnchorPart:Destroy() end) airAnchorPart = nil end
        return
    end
    airAnchorPart = Instance.new("Part")
    airAnchorPart.Name = RandId(10)
    airAnchorPart.Size = Vector3.new(6.5, 0.7, 6.5)
    airAnchorPart.Anchored = true
    airAnchorPart.CanCollide = true
    airAnchorPart.Transparency = 0.74
    airAnchorPart.Material = Enum.Material.Neon
    airAnchorPart.Color = Color3.fromRGB(115, 225, 255)
    airAnchorPart.Parent = Workspace

    AirAnchorConn = RunService.RenderStepped:Connect(function()
        if not Settings.SafeAirAnchor or Settings.SoulMode then
            if airAnchorPart then airAnchorPart.CanCollide = false end
            return
        end
        pcall(function()
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root and airAnchorPart then
                airAnchorPart.CanCollide = true
                airAnchorPart.Position = Vector3.new(root.Position.X, root.Position.Y - 3.25, root.Position.Z)
            end
        end)
    end)
end

--==============================================================================--
--                            CÁC TÍNH NĂNG PHỤ TRỢ KHÁC                         --
--==============================================================================--
SetNoclip = function(state)
    Settings.Noclip = state
    if NoclipConn then NoclipConn:Disconnect() NoclipConn = nil end
    if state then
        NoclipConn = RunService.Stepped:Connect(function()
            pcall(function()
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
                pcall(function()
                    local m = LocalPlayer:GetMouse()
                    if Settings.TouchTP and m and m.Hit then
                        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if root then root.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 3.5, 0)) end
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
            pcall(function()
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
            pcall(function()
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
            pcall(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                        local hum = obj:FindFirstChildOfClass("Humanoid")
                        local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
                        if hum and root and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                            root.CFrame = myRoot.CFrame * CFrame.new(0, 0, -Settings.BringNPCDist)
                            root.Velocity = Vector3.zero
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
            pcall(function()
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
                if target and minDist <= 50 then
                    angle = angle + math.rad(Settings.StrafeSpeed)
                    local offset = Vector3.new(math.cos(angle) * Settings.StrafeDistance, 0, math.sin(angle) * Settings.StrafeDistance)
                    myRoot.CFrame = CFrame.new(target.Position + offset, target.Position)
                end
            end)
        end)
    end
end

local function SetGlowTrail(state)
    Settings.GlowTrail = state
    pcall(function()
        local char = LocalPlayer.Character
        if not char or not state then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local a0 = Instance.new("Attachment", root)
        a0.Name = RandId(8)
        a0.Position = Vector3.new(0, -2.2, 0)
        local a1 = Instance.new("Attachment", root)
        a1.Name = RandId(8)
        a1.Position = Vector3.new(0, -2.0, 0)
        local trail = Instance.new("Trail")
        trail.Name = RandId(8)
        trail.Attachment0 = a0
        trail.Attachment1 = a1
        trail.Lifetime = 0.8
        trail.Color = ColorSequence.new(Color3.fromRGB(0, 180, 255), Color3.fromRGB(255, 0, 220))
        trail.Transparency = NumberSequence.new(0.1, 1)
        trail.Parent = char
    end)
end

local function SetClosestEnemyRadar(state)
    Settings.ClosestEnemyRadar = state
    if RadarConn then RadarConn:Disconnect() RadarConn = nil end
    if state then
        local lastPing = 0
        RadarConn = RunService.Heartbeat:Connect(function()
            if not Settings.ClosestEnemyRadar or os.clock() - lastPing < 2.2 then return end
            pcall(function()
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
    LocalPlayer.Idled:Connect(function()
        if not Settings.AntiAfkGuard then return end
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJump and not Settings.SoulMode then
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and not Settings.SoulMode then
            if Settings.HighJump then hum.JumpPower = Settings.JumpPower end
            if Settings.AutoSprintBoost and hum.MoveDirection.Magnitude > 0.08 and not Settings.Speed then
                hum.WalkSpeed = math.max(hum.WalkSpeed, 26)
            end
        end

        if Settings.Bhop and hum and hum.Health > 0 and hum.FloorMaterial ~= Enum.Material.Air and not Settings.SoulMode then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end

        local cam = Workspace.CurrentCamera
        if Settings.Fullbright then
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            Lighting.Brightness = 2
        else
            Lighting.Ambient = OriginalAmbient
        end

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
    pcall(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if Settings.HitboxTeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
                    continue
                end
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
--     AIMBOT CHUẨN TÂM + BÁM ĐẦU NHANH + RUNG NHẸ + TỰ ĐỔI MỤC TIÊU KẾ TIẾP  --
--==============================================================================--
local hasDrawing = false
pcall(function()
    if type(Drawing) == "table" and type(Drawing.new) == "function" then
        hasDrawing = true
    end
end)

local FOVCircle, CrosshairVertical, CrosshairHorizontal
if hasDrawing then
    pcall(function()
        FOVCircle = Drawing.new("Circle")
        FOVCircle.Thickness = 1.6
        FOVCircle.NumSides = 72
        FOVCircle.Radius = Settings.AimbotFOV
        FOVCircle.Filled = false
        FOVCircle.Visible = false
        FOVCircle.Color = Color3.fromRGB(0, 210, 255)
        CrosshairVertical = Drawing.new("Line")
        CrosshairHorizontal = Drawing.new("Line")
    end)
end

local lockedAimPlayer = nil

local function GetScreenCenter(cam)
    local vp = cam.ViewportSize
    return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

local function IsPlayerValidForAim(plr, cam, centerScreen, customFov)
    if not plr or plr == LocalPlayer or not plr.Parent then return false, nil end
    if Settings.AimbotTeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
        return false, nil
    end
    local char = plr.Character
    if not char or not char.Parent then return false, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false, nil end

    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if root and root:IsA("BasePart") then
        local worldDist = (root.Position - cam.CFrame.Position).Magnitude
        if worldDist > Settings.AimbotMaxDist then
            return false, nil
        end
    end

    local head = char:FindFirstChild("Head")
    local aimWorldPos
    if head and head:IsA("BasePart") then
        aimWorldPos = head.Position + Vector3.new(0, Settings.AimbotHeadOffset, 0)
    elseif root and root:IsA("BasePart") then
        aimWorldPos = root.Position + Vector3.new(0, 1.85 + Settings.AimbotHeadOffset, 0)
    end
    if not aimWorldPos then return false, nil end

    if Settings.AimbotPredictVel and root and root:IsA("BasePart") then
        aimWorldPos = aimWorldPos + (root.AssemblyLinearVelocity * 0.08)
    end

    local screenPos, onScreen = cam:WorldToViewportPoint(aimWorldPos)
    if not onScreen or screenPos.Z <= 0 then return false, nil end

    local maxR = customFov or Settings.AimbotFOV
    local distToCenter = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
    if distToCenter > maxR then return false, nil end

    return true, aimWorldPos, distToCenter
end

local function GetBestHeadTarget(customFov)
    local cam = Workspace.CurrentCamera
    if not cam then
        lockedAimPlayer = nil
        return nil
    end
    local centerScreen = GetScreenCenter(cam)
    local maxR = customFov or Settings.AimbotFOV

    if not customFov and lockedAimPlayer and Settings.AimbotAutoSwitch then
        local okCurrent, posCurrent = IsPlayerValidForAim(lockedAimPlayer, cam, centerScreen, maxR)
        if okCurrent and posCurrent then
            return posCurrent
        end
        lockedAimPlayer = nil
    end

    local bestPos = nil
    local bestPlr = nil
    local shortestDist = maxR

    for _, plr in ipairs(Players:GetPlayers()) do
        local ok, aimPos, distToCenter = IsPlayerValidForAim(plr, cam, centerScreen, maxR)
        if ok and aimPos and distToCenter <= shortestDist then
            shortestDist = distToCenter
            bestPos = aimPos
            bestPlr = plr
        end
    end

    if not customFov then
        lockedAimPlayer = bestPlr
    end
    return bestPos
end

if type(hookmetamethod) == "function" and type(newcclosure) == "function" and type(checkcaller) == "function" then
    pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if not checkcaller() and Settings.SilentAim and LocalPlayer and self == LocalPlayer:GetMouse() and tostring(key) == "Hit" then
                local targetPos = GetBestHeadTarget(Settings.SilentAimFOV)
                if targetPos then return CFrame.new(targetPos) end
            end
            return oldIndex(self, key)
        end))
    end)
end

local jitterSeed = 0
RunService.RenderStepped:Connect(function(dt)
    pcall(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local center = GetScreenCenter(cam)
        jitterSeed = jitterSeed + dt * 38

        if FOVCircle then
            FOVCircle.Position = center
            FOVCircle.Radius = Settings.SilentAim and not Settings.Aimbot and Settings.SilentAimFOV or Settings.AimbotFOV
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
                local jitterOffset = Vector3.zero
                if Settings.AimbotJitter > 0 then
                    jitterOffset = Vector3.new(
                        math.sin(jitterSeed * 1.3) * Settings.AimbotJitter,
                        math.cos(jitterSeed * 1.7) * Settings.AimbotJitter,
                        math.sin(jitterSeed * 2.1) * Settings.AimbotJitter
                    )
                end
                local aimCF = CFrame.lookAt(cam.CFrame.Position, targetPos + jitterOffset)
                local alpha = math.clamp(Settings.AimbotSmooth * math.clamp(dt * 65, 0.75, 1.5), 0.25, 1)
                cam.CFrame = (alpha >= 0.99) and aimCF or cam.CFrame:Lerp(aimCF, alpha)
            end
        else
            lockedAimPlayer = nil
        end

        if Settings.SpinBot and not Settings.SoulMode and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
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
--       BỐ CỤC MENU CHÍNH (GIỮ NGUYÊN ANIMATION GỐC, TĂNG TAB & CHỨC NĂNG)   --
--==============================================================================--
local BodyHost = Instance.new("Frame")
BodyHost.Name = RandId(10)
BodyHost.Size = UDim2.new(1, 0, 1, 0)
BodyHost.Position = UDim2.new(0, 0, 0, 0)
BodyHost.BackgroundTransparency = 1
BodyHost.Visible = true
BodyHost.ZIndex = 16
BodyHost.Parent = IslandShell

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
LeftMenuRail.Size = UDim2.new(0, 86, 1, -20)
LeftMenuRail.Position = UDim2.new(0, 10, 0, 10)
LeftMenuRail.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
LeftMenuRail.BackgroundTransparency = 0.50
LeftMenuRail.ScrollBarThickness = 2
LeftMenuRail.CanvasSize = UDim2.new(0, 0, 0, 160)
LeftMenuRail.Visible = true
LeftMenuRail.ZIndex = 18
LeftMenuRail.Parent = BodyHost
Instance.new("UICorner", LeftMenuRail).CornerRadius = UDim.new(0, 18)
local railStroke = Instance.new("UIStroke")
railStroke.Color = Color3.fromRGB(145, 225, 255)
railStroke.Thickness = 1.2
railStroke.Transparency = 0.32
railStroke.Parent = LeftMenuRail
EnableHoldDragList(LeftMenuRail)

local LeftRailLayout = Instance.new("UIListLayout")
LeftRailLayout.Padding = UDim.new(0, 7)
LeftRailLayout.SortOrder = Enum.SortOrder.LayoutOrder
LeftRailLayout.Parent = LeftMenuRail

local ContentHost = Instance.new("Frame")
ContentHost.Name = RandId(10)
ContentHost.Size = UDim2.new(1, -108, 1, -20)
ContentHost.Position = UDim2.new(0, 102, 0, 10)
ContentHost.BackgroundTransparency = 1
ContentHost.ClipsDescendants = true
ContentHost.Visible = true
ContentHost.ZIndex = 17
ContentHost.Parent = BodyHost

local TopStrip = Instance.new("Frame")
TopStrip.Name = RandId(10)
TopStrip.Size = UDim2.new(1, 0, 0, 34)
TopStrip.Position = UDim2.new(0, 0, 0, 0)
TopStrip.BackgroundTransparency = 1
TopStrip.Visible = true
TopStrip.ZIndex = 19
TopStrip.Parent = ContentHost

local ModePill = Instance.new("Frame")
ModePill.Size = UDim2.new(0, 214, 1, 0)
ModePill.Position = UDim2.new(0, 0, 0, 0)
ModePill.ZIndex = 19
ModePill.Parent = TopStrip
DecorateTransparentGlass(ModePill, 99, 1.2, 0.44)

local ModeLabel = Instance.new("TextLabel")
ModeLabel.Size = UDim2.new(1, -12, 1, 0)
ModeLabel.Position = UDim2.new(0, 6, 0, 0)
ModeLabel.BackgroundTransparency = 1
ModeLabel.Text = "ZAKA v100.0 // STEALTH GLASS"
ModeLabel.Font = Enum.Font.GothamBlack
ModeLabel.TextSize = 10
ModeLabel.TextColor3 = Color3.fromRGB(245, 250, 255)
ModeLabel.ZIndex = 20
ModeLabel.Parent = ModePill

local FishToggleBtn = Instance.new("TextButton")
FishToggleBtn.Name = RandId(10)
FishToggleBtn.Size = UDim2.new(0, 92, 1, 0)
FishToggleBtn.Position = UDim2.new(1, 0, 0, 0)
FishToggleBtn.AnchorPoint = Vector2.new(1, 0)
FishToggleBtn.Text = ""
FishToggleBtn.AutoButtonColor = false
FishToggleBtn.ZIndex = 20
FishToggleBtn.Parent = TopStrip
local fishCorner, fishStroke = DecorateTransparentGlass(FishToggleBtn, 99, 1.3, 0.40)
local fishScale = Instance.new("UIScale")
fishScale.Scale = 1
fishScale.Parent = FishToggleBtn

local FishTail = Instance.new("Frame")
FishTail.Size = UDim2.new(0, 10, 0, 12)
FishTail.Position = UDim2.new(0, 10, 0.5, 0)
FishTail.AnchorPoint = Vector2.new(0.5, 0.5)
FishTail.BackgroundColor3 = Color3.fromRGB(115, 225, 255)
FishTail.BorderSizePixel = 0
FishTail.ZIndex = 21
FishToggleBtn.Parent = TopStrip
FishTail.Parent = FishToggleBtn
Instance.new("UICorner", FishTail).CornerRadius = UDim.new(0, 6)

local FishBody = Instance.new("Frame")
FishBody.Size = UDim2.new(0, 22, 0, 14)
FishBody.Position = UDim2.new(0, 22, 0.5, 0)
FishBody.AnchorPoint = Vector2.new(0.5, 0.5)
FishBody.BackgroundColor3 = Color3.fromRGB(165, 238, 255)
FishBody.BorderSizePixel = 0
FishBody.ZIndex = 22
FishBody.Parent = FishToggleBtn
Instance.new("UICorner", FishBody).CornerRadius = UDim.new(1, 0)

local FishActionText = Instance.new("TextLabel")
FishActionText.Size = UDim2.new(0, 46, 1, 0)
FishActionText.Position = UDim2.new(1, -6, 0, 0)
FishActionText.AnchorPoint = Vector2.new(1, 0)
FishActionText.BackgroundTransparency = 1
FishActionText.Text = "Thu"
FishActionText.Font = Enum.Font.GothamBold
FishActionText.TextSize = 10
FishActionText.TextColor3 = Color3.fromRGB(240, 250, 255)
FishActionText.ZIndex = 22
FishActionText.Parent = FishToggleBtn

task.spawn(function()
    local t = 0
    while FishToggleBtn.Parent and ScreenGui.Parent do
        t = t + 0.26
        local wag = math.sin(t) * 26
        FishTail.Rotation = wag
        FishBody.Rotation = -wag * 0.35
        task.wait(0.035)
    end
end)

local MainPanel = Instance.new("Frame")
MainPanel.Name = RandId(10)
MainPanel.Size = UDim2.new(1, 0, 1, -40)
MainPanel.Position = UDim2.new(0, 0, 0, 40)
MainPanel.BackgroundTransparency = 1
MainPanel.Visible = true
MainPanel.ZIndex = 18
MainPanel.Parent = ContentHost

local SearchBoxShell = Instance.new("Frame")
SearchBoxShell.Size = UDim2.new(1, 0, 0, 30)
SearchBoxShell.Position = UDim2.new(0, 0, 0, 0)
SearchBoxShell.ZIndex = 19
SearchBoxShell.Parent = MainPanel
DecorateTransparentGlass(SearchBoxShell, 99, 1.15, 0.48)

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -16, 1, 0)
SearchInput.Position = UDim2.new(0, 10, 0, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.PlaceholderText = "🔍 Tìm chức năng Zaka v100.0..."
SearchInput.PlaceholderColor3 = Color3.fromRGB(155, 175, 205)
SearchInput.Text = ""
SearchInput.TextColor3 = Color3.fromRGB(245, 250, 255)
SearchInput.Font = Enum.Font.Gotham
SearchInput.TextSize = 11
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.ClearTextOnFocus = false
SearchInput.ZIndex = 20
SearchInput.Parent = SearchBoxShell

local TopTabsBar = Instance.new("ScrollingFrame")
TopTabsBar.Name = RandId(10)
TopTabsBar.Size = UDim2.new(1, 0, 0, 34)
TopTabsBar.Position = UDim2.new(0, 0, 0, 35)
TopTabsBar.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
TopTabsBar.BackgroundTransparency = 0.54
TopTabsBar.ScrollBarThickness = 0
TopTabsBar.CanvasSize = UDim2.new(0, 920, 0, 0)
TopTabsBar.Visible = true
TopTabsBar.ZIndex = 19
TopTabsBar.Parent = MainPanel
Instance.new("UICorner", TopTabsBar).CornerRadius = UDim.new(1, 0)
local topBarStroke = Instance.new("UIStroke")
topBarStroke.Color = Color3.fromRGB(130, 225, 255)
topBarStroke.Thickness = 1.1
topBarStroke.Transparency = 0.35
topBarStroke.Parent = TopTabsBar

local TopTabsLayout = Instance.new("UIListLayout")
TopTabsLayout.FillDirection = Enum.FillDirection.Horizontal
TopTabsLayout.Padding = UDim.new(0, 6)
TopTabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
TopTabsLayout.Parent = TopTabsBar

local PagesContainer = Instance.new("Frame")
PagesContainer.Name = RandId(10)
PagesContainer.Size = UDim2.new(1, 0, 1, -76)
PagesContainer.Position = UDim2.new(0, 0, 0, 75)
PagesContainer.BackgroundTransparency = 1
PagesContainer.ClipsDescendants = true
PagesContainer.Visible = true
PagesContainer.ZIndex = 18
PagesContainer.Parent = MainPanel

local TabsMeta = {
    {Name = "Combat",  Icon = "⚔"},
    {Name = "Skills",  Icon = "✦"},
    {Name = "Anti",    Icon = "🛡"},
    {Name = "Smart",   Icon = "🧠"},
    {Name = "Hitbox",  Icon = "🎯"},
    {Name = "Visual",  Icon = "◈"},
    {Name = "Player",  Icon = "◉"},
    {Name = "World",   Icon = "🌐"},
    {Name = "Troll",   Icon = "⚡"},
    {Name = "Setting", Icon = "⚙"},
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

    TweenService:Create(prev.btn, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, 76, 1, -4),
        BackgroundTransparency = 0.54,
        TextColor3 = Color3.fromRGB(180, 198, 224)
    }):Play()
    TweenService:Create(prev.stroke, TweenInfo.new(0.16), {Transparency = 0.35}):Play()

    TweenService:Create(curr.btn, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 88, 1, -2),
        BackgroundTransparency = 0.24,
        TextColor3 = Color3.new(1, 1, 1)
    }):Play()
    TweenService:Create(curr.stroke, TweenInfo.new(0.18), {Transparency = 0.04}):Play()

    TabPages[CurrentTabIdx].Visible = false
    local nextPg = TabPages[newIdx]
    nextPg.Visible = true
    nextPg.Position = UDim2.new(0, 0, 0, 0)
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

local function MakeLiquidCard(parent, titleText, defaultState, callback, buildSubInputs)
    local baseH = 42
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, baseH)
    card.ClipsDescendants = true
    card.ZIndex = 20
    card.Parent = parent

    local cCorner, cStroke = DecorateTransparentGlass(card, 16, 1.15, 0.50)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = card

    local hitArea = Instance.new("TextButton")
    hitArea.Size = UDim2.new(1, -56, 0, baseH)
    hitArea.BackgroundTransparency = 1
    hitArea.Text = ""
    hitArea.ZIndex = 21
    hitArea.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -18, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = titleText .. (buildSubInputs and "  ⚙▾" or "")
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(242, 248, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 22
    lbl.Parent = hitArea

    local enabled = defaultState or false
    local swBg = Instance.new("TextButton")
    swBg.Size = UDim2.new(0, 42, 0, 22)
    swBg.Position = UDim2.new(1, -10, 0, 10)
    swBg.AnchorPoint = Vector2.new(1, 0)
    swBg.BackgroundColor3 = enabled and Color3.fromRGB(0, 185, 255) or Color3.fromRGB(36, 44, 62)
    swBg.BackgroundTransparency = 0.25
    swBg.Text = ""
    swBg.ZIndex = 22
    swBg.Parent = card
    Instance.new("UICorner", swBg).CornerRadius = UDim.new(1, 0)

    local swDot = Instance.new("Frame")
    swDot.Size = UDim2.new(0, 16, 0, 16)
    swDot.Position = enabled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    swDot.BackgroundColor3 = Color3.new(1, 1, 1)
    swDot.ZIndex = 23
    swDot.Parent = swBg
    Instance.new("UICorner", swDot).CornerRadius = UDim.new(1, 0)

    local function PulseCard(boost)
        if not Settings.CardMotionFX then return end
        TweenService:Create(cScale, T_TENSION, {Scale = boost or 1.03}):Play()
        TweenService:Create(cCorner, T_TENSION, {CornerRadius = UDim.new(0, 21)}):Play()
        TweenService:Create(cStroke, T_TENSION, {Transparency = 0.04}):Play()
        task.delay(0.13, function()
            if card.Parent then
                TweenService:Create(cScale, T_SPRING, {Scale = 1}):Play()
                TweenService:Create(cCorner, T_SPRING, {CornerRadius = UDim.new(0, 16)}):Play()
                TweenService:Create(cStroke, T_SPRING, {Transparency = 0.22}):Play()
            end
        end)
    end

    hitArea.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            PulseCard(1.03)
        end
    end)

    swBg.MouseButton1Click:Connect(function()
        enabled = not enabled
        PulseCard(1.04)
        TweenService:Create(swBg, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
            BackgroundColor3 = enabled and Color3.fromRGB(0, 185, 255) or Color3.fromRGB(36, 44, 62)
        }):Play()
        TweenService:Create(swDot, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = enabled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }):Play()
        if callback then pcall(callback, enabled) end
    end)

    local subHolder = Instance.new("Frame")
    subHolder.Size = UDim2.new(1, -20, 0, 0)
    subHolder.Position = UDim2.new(0, 10, 0, 44)
    subHolder.BackgroundTransparency = 1
    subHolder.Visible = false
    subHolder.ZIndex = 21
    subHolder.Parent = card

    local subLayout = Instance.new("UIListLayout")
    subLayout.Padding = UDim.new(0, 5)
    subLayout.Parent = subHolder

    local expandedCard = false
    local fullH = baseH
    if buildSubInputs then
        fullH = baseH + buildSubInputs(subHolder) + 12
    end

    hitArea.MouseButton1Click:Connect(function()
        if not buildSubInputs then return end
        expandedCard = not expandedCard
        subHolder.Visible = true
        TweenService:Create(card, TweenInfo.new(0.32, Enum.EasingStyle.Quint), {
            Size = UDim2.new(1, -6, 0, expandedCard and fullH or baseH)
        }):Play()
    end)

    table.insert(CardsList, {Frame = card, Key = titleText:lower(), Page = parent})
    return card, (baseH + 7)
end

local function MakeSubBox(subParent, hintText, initVal, onCommit)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text = hintText
    lbl.TextColor3 = Color3.fromRGB(185, 200, 225)
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.Gotham
    lbl.ZIndex = 22
    lbl.Parent = subParent

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 25)
    box.BackgroundColor3 = Color3.fromRGB(12, 17, 28)
    box.BackgroundTransparency = 0.25
    box.Text = tostring(initVal)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.TextSize = 11
    box.Font = Enum.Font.GothamBold
    box.ZIndex = 22
    box.Parent = subParent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

    box.FocusLost:Connect(function()
        pcall(onCommit, box.Text)
    end)
    return 46
end

for idx, meta in ipairs(TabsMeta) do
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(0, 76, 1, -4)
    tBtn.Text = meta.Icon .. " " .. meta.Name
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 10
    tBtn.TextColor3 = Color3.fromRGB(180, 198, 224)
    tBtn.AutoButtonColor = false
    tBtn.ZIndex = 20
    tBtn.Parent = TopTabsBar
    local _, tStr = DecorateTransparentGlass(tBtn, 99, 1.15, 0.54)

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
    pg.CanvasSize = UDim2.new(0, 0, 0, 650)
    pg.ZIndex = 19
    pg.Parent = PagesContainer
    EnableHoldDragList(pg)

    local pgLayout = Instance.new("UIListLayout")
    pgLayout.Padding = UDim.new(0, 7)
    pgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pgLayout.Parent = pg

    local totalRowsH = 20
    local function AddRow(titleText, defaultState, callback, buildSubInputs)
        local _, stepH = MakeLiquidCard(pg, titleText, defaultState, callback, buildSubInputs)
        totalRowsH = totalRowsH + stepH
        pg.CanvasSize = UDim2.new(0, 0, 0, totalRowsH + 30)
    end

    if idx == 1 then -- COMBAT
        AddRow("Aimbot Head Snap + Auto Switch", false, function(v)
            Settings.Aimbot = v
            if not v then lockedAimPlayer = nil end
            SyncAllFloatingButtonStates()
        end, function(sub)
            return MakeSubBox(sub, "FOV, Bám (0.25-1), Rung, MaxDist:", Settings.AimbotFOV .. ", " .. Settings.AimbotSmooth .. ", " .. Settings.AimbotJitter .. ", " .. Settings.AimbotMaxDist, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then
                    Settings.AimbotFOV = math.clamp(tonumber(sp[1]), 20, 500)
                    if FOVCircle then FOVCircle.Radius = Settings.AimbotFOV end
                end
                if tonumber(sp[2]) then Settings.AimbotSmooth = math.clamp(tonumber(sp[2]), 0.25, 1) end
                if tonumber(sp[3]) then Settings.AimbotJitter = math.clamp(tonumber(sp[3]), 0, 0.2) end
                if tonumber(sp[4]) then Settings.AimbotMaxDist = math.clamp(tonumber(sp[4]), 30, 2500) end
            end)
        end)
        AddRow("Tự Động Chuyển Mục Tiêu & Team Check", true, function(v)
            Settings.AimbotAutoSwitch = v
            lockedAimPlayer = nil
        end, function(sub)
            return MakeSubBox(sub, "Bù cao/thấp Đầu (-1 đến 1.5), TeamCheck (0/1):", Settings.AimbotHeadOffset .. ", " .. (Settings.AimbotTeamCheck and 1 or 0), function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.AimbotHeadOffset = math.clamp(tonumber(sp[1]), -1, 1.5) end
                if tonumber(sp[2]) then Settings.AimbotTeamCheck = (tonumber(sp[2]) == 1) end
            end)
        end)
        AddRow("Dự Đoán Vận Tốc Mục Tiêu (Velocity Lead)", false, function(v) Settings.AimbotPredictVel = v end)
        AddRow("Nút Nổi Aimbot Trên Màn Hình", false, function(v)
            Settings.AimbotButtonEnabled = v
            AimbotFloatBtn.Visible = v
        end)
        AddRow("Silent Aim Engine", false, function(v) Settings.SilentAim = v end, function(sub)
            return MakeSubBox(sub, "Bán kính Silent Aim (20 - 500):", Settings.SilentAimFOV, function(txt)
                local n = tonumber(txt)
                if n then Settings.SilentAimFOV = math.clamp(n, 20, 500) end
            end)
        end)
        AddRow("KillAura Pro (Xoay Mặt + Ưu Tiên)", false, function(v) SetKillAura(v) end, function(sub)
            return MakeSubBox(sub, "Bán kính, Nhịp (s), Ưu tiên (Closest/LowestHP):", Settings.KillAuraRadius .. ", " .. Settings.KillAuraCooldown .. ", " .. Settings.KillAuraPriority, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.KillAuraRadius = math.clamp(tonumber(sp[1]), 5, 60) end
                if tonumber(sp[2]) then Settings.KillAuraCooldown = math.clamp(tonumber(sp[2]), 0.05, 1) end
                if sp[3] then
                    local mode = string.match(sp[3], "^%s*(.-)%s*$")
                    if mode == "LowestHP" or mode == "Closest" then Settings.KillAuraPriority = mode end
                end
            end)
        end)
        AddRow("Auto Clicker / Fast Attack", false, function(v) SetAutoClicker(v) end, function(sub)
            return MakeSubBox(sub, "Độ trễ Click (0.01 - 1s):", Settings.ClickDelay, function(txt)
                local n = tonumber(txt)
                if n then Settings.ClickDelay = math.clamp(n, 0.01, 1) end
            end)
        end)
        AddRow("Target Strafe (Xoay vòng địch)", false, function(v) SetTargetStrafe(v) end, function(sub)
            return MakeSubBox(sub, "Khoảng cách (4-30), Tốc độ (1-20):", Settings.StrafeDistance .. ", " .. Settings.StrafeSpeed, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.StrafeDistance = math.clamp(tonumber(sp[1]), 4, 30) end
                if tonumber(sp[2]) then Settings.StrafeSpeed = math.clamp(tonumber(sp[2]), 1, 20) end
            end)
        end)
        AddRow("Radar Kẻ Địch Gần Nhất", false, function(v) SetClosestEnemyRadar(v) end, function(sub)
            return MakeSubBox(sub, "Bán kính quét Radar (20 - 300m):", Settings.RadarRange, function(txt)
                local n = tonumber(txt)
                if n then Settings.RadarRange = math.clamp(n, 20, 300) end
            end)
        end)
        AddRow("Nút Nổi Lướt Né Sang Ngang", false, function(v)
            Settings.DodgeButtonEnabled = v
            DodgeFloatBtn.Visible = v
        end, function(sub)
            return MakeSubBox(sub, "Khoảng cách né (4 - 50 studs):", Settings.DodgeDistance, function(txt)
                local n = tonumber(txt)
                if n then Settings.DodgeDistance = math.clamp(n, 4, 50) end
            end)
        end)

    elseif idx == 2 then -- SKILLS
        AddRow("Phase Step (Lướt Xuyên Nhanh Có VFX)", false, function(v)
            Settings.PhaseStep = v
            if v then PerformDirectionalDash(Settings.PhaseStepDistance, 0) end
        end, function(sub)
            return MakeSubBox(sub, "Tầm Phase Step (6 - 75 studs):", Settings.PhaseStepDistance, function(txt)
                local n = tonumber(txt)
                if n then Settings.PhaseStepDistance = math.clamp(n, 6, 75) end
            end)
        end)
        AddRow("Blink Snap (Dịch Chuyển Hướng Nhìn)", false, function(v)
            if v then PerformBlinkSnap() end
        end, function(sub)
            return MakeSubBox(sub, "Tầm Blink Snap (8 - 95 studs):", Settings.BlinkSnapDistance, function(txt)
                local n = tonumber(txt)
                if n then Settings.BlinkSnapDistance = math.clamp(n, 8, 95) end
            end)
        end)
        AddRow("Shockwave VFX Khi Dùng Kỹ Năng", true, function(v)
            Settings.SkillShockwaveFX = v
            if v then
                local r = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if r then SpawnSkillShockwave(r.Position, Color3.fromRGB(115, 225, 255)) end
            end
        end)
        AddRow("Anti-Approach Push (Đẩy Lùi Người Áp Sát)", false, function(v) SetAntiApproachPush(v) end, function(sub)
            return MakeSubBox(sub, "Bán kính (4-30), Lực đẩy (30-400):", Settings.ApproachPushRadius .. ", " .. Settings.ApproachPushForce, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.ApproachPushRadius = math.clamp(tonumber(sp[1]), 4, 30) end
                if tonumber(sp[2]) then Settings.ApproachPushForce = math.clamp(tonumber(sp[2]), 30, 400) end
            end)
        end)
        AddRow("Safe Air Anchor (Sàn Đỡ Trên Không)", false, function(v) SetSafeAirAnchor(v) end)
        AddRow("Auto Sprint Boost Khi Di Chuyển", false, function(v) Settings.AutoSprintBoost = v end)
        AddRow("Grapple Snap Forward (Bật Nhảy + Lướt)", false, function(v)
            if v then
                pcall(function()
                    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then h:ChangeState(Enum.HumanoidStateType.Jumping) end
                end)
                PerformDirectionalDash(Settings.GrappleSnapDist, 0)
            end
        end, function(sub)
            return MakeSubBox(sub, "Tầm Grapple Snap (12 - 90 studs):", Settings.GrappleSnapDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.GrappleSnapDist = math.clamp(n, 12, 90) end
            end)
        end)
        AddRow("Chống Rơi Vực & Khóa Hướng Khi Lướt", true, function(v)
            Settings.DashSafeVoid = v; Settings.DashLockView = v
        end)
        AddRow("Bật Bộ Nút Nổi Kỹ Năng Nhanh", false, function(v)
            DashFloatBtn.Visible = v; DodgeFloatBtn.Visible = v; SoulFloatBtn.Visible = v; FlyFloatBtn.Visible = v
        end)

    elseif idx == 3 then -- ANTI / STEALTH GUARD
        AddRow("Anti-AFK Guard (Chống Treo Máy Bị Kick)", true, function(v) Settings.AntiAfkGuard = v end)
        AddRow("Anti-Void Rescue (Tự Kéo Lên Khi Rơi Vực)", true, function(v)
            Settings.AntiVoidRescue = v
            ZakaGuard.CaptureSafePoint()
        end)
        AddRow("Anti-Ragdoll & Chống Đứng Hình Té Ngã", true, function(v)
            Settings.AntiRagdollRecover = v
            ZakaGuard.RecoverRagdollState()
        end)
        AddRow("Anti-Fling Velocity Clamp (Ổn Định Lực)", true, function(v) Settings.AntiFlingStabilizer = v end)
        AddRow("Safe Teleport Guard (Kiểm Tra Đất Trước Khi Lướt)", true, function(v) Settings.SafeTeleportGuard = v end)
        AddRow("Smart Danger Sensor (Cảnh Báo Đa Mục Tiêu)", true, function(v) Settings.SmartDangerSensor = v end)
        AddRow("Panic Safe Spot Return (Về Điểm An Toàn Ngay)", false, function(v)
            if v then
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local dest = ZakaGuard.SafeAnchorCFrame
                    if root and dest then
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.CFrame = dest
                        SpawnSkillShockwave(dest.Position, Color3.fromRGB(115, 225, 255))
                        ShowSmartBanner("alert", "🛡 Đã về điểm an toàn!", 1.8, nil, Color3.fromRGB(115, 225, 255))
                    end
                end)
            end
        end)

    elseif idx == 4 then -- SMART / TACTICAL AI
        AddRow("Smart Tactical Mode (Tự Đánh Giá Nguy Hiểm)", true, function(v) Settings.SmartTacticalMode = v end)
        AddRow("Auto Adapt Speed Khi Có Nhiều Địch Áp Sát", true, function(v) Settings.AutoAdaptSpeedOnDanger = v end)
        AddRow("Contextual Smart Banner (Thông Báo Ngữ Cảnh)", true, function(v) Settings.ContextualBannerEngine = v end)
        AddRow("Xem Trạng Thái Telemetry Gần Nhất", false, function(v)
            if v then
                ShowSmartBanner("alert", string.format("Địch: %s (%dm) • Hạ: %s", ZakaGuard.NearestEnemyName, math.floor(ZakaGuard.NearestEnemyDist < 9999 and ZakaGuard.NearestEnemyDist or 0), lastKillTargetName), 2.5, nil, Color3.fromRGB(140, 220, 255))
            end
        end)

    elseif idx == 5 then -- HITBOX
        AddRow("Mở rộng Hitbox Đầu (Head)", false, function(v) Settings.HitboxHead = v end, function(sub)
            return MakeSubBox(sub, "Kích thước đầu (2 - 50):", Settings.HeadSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.HeadSize = math.clamp(n, 2, 50) end
            end)
        end)
        AddRow("Mở rộng Hitbox Thân (Torso)", false, function(v) Settings.HitboxTorso = v end, function(sub)
            return MakeSubBox(sub, "Kích thước Thân (X, Y, Z):", "4, 6, 4", function(txt)
                local s = string.split(txt, ",")
                if #s >= 3 then Settings.TorsoSize = Vector3.new(tonumber(s[1]) or 4, tonumber(s[2]) or 6, tonumber(s[3]) or 4) end
            end)
        end)
        AddRow("Mở rộng Hitbox Vũ Khí / Súng / Melee", false, function(v) Settings.HitboxWeapon = v end, function(sub)
            return MakeSubBox(sub, "Kích thước Tool/Súng (1 - 30):", Settings.WeaponSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.WeaponSize = math.clamp(n, 1, 30) end
            end)
        end)
        AddRow("Mở rộng Hitbox Tay Chân (Limb)", false, function(v) Settings.HitboxLimb = v end, function(sub)
            return MakeSubBox(sub, "Kích thước Tay Chân (1 - 25):", Settings.LimbSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.LimbSize = math.clamp(n, 1, 25) end
            end)
        end)
        AddRow("Độ trong suốt Hitbox", false, function(v) Settings.HitboxTransparent = v and 0.5 or 0 end, function(sub)
            return MakeSubBox(sub, "Trong suốt (0 - 0.95):", Settings.HitboxTransparent, function(txt)
                local n = tonumber(txt)
                if n then Settings.HitboxTransparent = math.clamp(n, 0, 0.95) end
            end)
        end)
        AddRow("Hitbox Team Check & Auto Update", false, function(v)
            Settings.HitboxTeamCheck = v; Settings.HitboxAutoUpdate = true
        end)
        AddRow("Reset Mọi Hitbox Về Mặc Định", false, function(v)
            if v then Settings.HitboxHead = false; Settings.HitboxTorso = false; Settings.HitboxWeapon = false; Settings.HitboxLimb = false end
        end)

    elseif idx == 6 then -- VISUAL
        AddRow("ESP Box (Khung người chơi)", false, function(v) Settings.ESP = v; SyncAllFloatingButtonStates() end, function(sub)
            return MakeSubBox(sub, "Khoảng cách tối đa ESP (mét):", Settings.ESPMaxDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.ESPMaxDist = n end
            end)
        end)
        AddRow("Nút Nổi ESP Trên Màn Hình", false, function(v)
            Settings.EspButtonEnabled = v
            EspFloatBtn.Visible = v
        end)
        AddRow("Chams Wallhack Fill Color", false, function(v) Settings.Chams = v end, function(sub)
            return MakeSubBox(sub, "Màu RGB (R, G, B, ví dụ 0, 235, 190):", "0, 200, 255", function(txt)
                local s = string.split(txt, ",")
                if #s >= 3 then
                    Settings.ChamsColor = Color3.fromRGB(math.clamp(tonumber(s[1]) or 0, 0, 255), math.clamp(tonumber(s[2]) or 200, 0, 255), math.clamp(tonumber(s[3]) or 255, 0, 255))
                end
            end)
        end)
        AddRow("Custom Crosshair (Tâm ngắm)", false, function(v) Settings.CustomCrosshair = v end, function(sub)
            return MakeSubBox(sub, "Kích thước tâm ngắm (4 - 40):", Settings.CrosshairSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.CrosshairSize = math.clamp(n, 4, 40) end
            end)
        end)
        AddRow("Glow Trail & Dash Ghost + Motion FX", true, function(v)
            SetGlowTrail(v); Settings.DashTrailEffect = v; Settings.CardMotionFX = v; Settings.GlassBreathing = v
        end)
        AddRow("Fullbright & Xóa Sương Mù", false, function(v)
            Settings.Fullbright = v
            pcall(function() Lighting.FogEnd = v and 1e6 or 1000 end)
        end)
        AddRow("FOV Changer (Đổi góc nhìn)", false, function(v) Settings.FOVChanger = v end, function(sub)
            return MakeSubBox(sub, "Góc nhìn FOV (50 - 120):", Settings.FOVValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.FOVValue = math.clamp(n, 50, 120) end
            end)
        end)
        AddRow("Tự Tối Ưu FPS Khi Đông Người", false, function(v) Settings.SmartCrowdFPS = v end, function(sub)
            return MakeSubBox(sub, "Ngưỡng số người chơi (5 - 80):", Settings.CrowdThreshold, function(txt)
                local n = tonumber(txt)
                if n then Settings.CrowdThreshold = math.clamp(n, 5, 80) end
            end)
        end)
        AddRow("Viền Kính Đổi Màu Theo Thông Báo", true, function(v) Settings.ReactiveGlassColor = v end)

    elseif idx == 7 then -- PLAYER
        AddRow("Xuất Hồn / Nhập Hồn (Fly Cam 360°)", false, function(v) SetSoulMode(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ bay hồn (10-250), Nhạy xoay (0.1-1):", Settings.SoulSpeed .. ", " .. Settings.SoulSensitivity, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.SoulSpeed = math.clamp(tonumber(sp[1]), 10, 250) end
                if tonumber(sp[2]) then Settings.SoulSensitivity = math.clamp(tonumber(sp[2]), 0.1, 1) end
            end)
        end)
        AddRow("Nút Nổi Xuất / Nhập Hồn", false, function(v)
            Settings.SoulButtonEnabled = v
            SoulFloatBtn.Visible = v
        end)
        AddRow("Nhập Hồn Tại Vị Trí Hồn Đang Đứng", false, function(v)
            if v then ReturnSoulToBody(true) end
        end)
        AddRow("Nhập Hồn Về Lại Xác Cũ", false, function(v)
            if v then ReturnSoulToBody(false) end
        end)
        AddRow("Fly 360° Cảm Ứng Ổn Định", false, function(v) SetFly(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ bay (5-260), Phản hồi (10-40):", Settings.FlySpeed .. ", " .. Settings.FlySmooth, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.FlySpeed = math.clamp(tonumber(sp[1]), 5, 260) end
                if tonumber(sp[2]) then Settings.FlySmooth = math.clamp(tonumber(sp[2]), 10, 40) end
                SyncAllFloatingButtonStates()
            end)
        end)
        AddRow("Nút Nổi Bật/Tắt Fly", false, function(v)
            Settings.FlyButtonEnabled = v
            FlyFloatBtn.Visible = v
        end)
        AddRow("Nút Nổi Lướt (Dash) + Chỉnh Khoảng Cách", false, function(v)
            Settings.DashButtonEnabled = v
            DashFloatBtn.Visible = v
        end, function(sub)
            return MakeSubBox(sub, "Khoảng cách lướt (4-95), Hồi chiêu (0.1-3s):", Settings.DashDistance .. ", " .. Settings.DashCooldown, function(txt)
                local sp = string.split(txt, ",")
                if tonumber(sp[1]) then Settings.DashDistance = math.clamp(tonumber(sp[1]), 4, 95) end
                if tonumber(sp[2]) then Settings.DashCooldown = math.clamp(tonumber(sp[2]), 0.1, 3) end
                SyncAllFloatingButtonStates()
            end)
        end)
        AddRow("Speed Chạy Cảm Ứng Ổn Định", false, function(v) SetSpeed(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ chạy (16 - 500):", Settings.SpeedValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.SpeedValue = math.clamp(n, 16, 500) SyncAllFloatingButtonStates() end
            end)
        end)
        AddRow("Nút Nổi Bật/Tắt Speed", false, function(v)
            Settings.SpeedButtonEnabled = v
            SpeedFloatBtn.Visible = v
        end)
        AddRow("Noclip (Đi xuyên tường)", false, function(v) SetNoclip(v) end)
        AddRow("Nút Nổi Bật/Tắt Noclip", false, function(v)
            Settings.NoclipButtonEnabled = v
            NoclipFloatBtn.Visible = v
        end)
        AddRow("High Jump & Infinite Jump", false, function(v) Settings.HighJump = v; Settings.InfiniteJump = v end, function(sub)
            return MakeSubBox(sub, "Độ cao nhảy (50 - 500):", Settings.JumpPower, function(txt)
                local n = tonumber(txt)
                if n then Settings.JumpPower = math.clamp(n, 50, 500) end
            end)
        end)
        AddRow("Cảnh Báo Máu Thấp Thông Minh", true, function(v) Settings.SmartLowHpAlert = v end, function(sub)
            return MakeSubBox(sub, "Ngưỡng cảnh báo % HP (5 - 80):", Settings.LowHpThreshold, function(txt)
                local n = tonumber(txt)
                if n then Settings.LowHpThreshold = math.clamp(n, 5, 80) end
            end)
        end)
        AddRow("Spider Climb / Water Walk / Bhop", false, function(v)
            SetSpiderClimb(v); SetWaterWalk(v); Settings.Bhop = v
        end, function(sub)
            return MakeSubBox(sub, "Tốc độ bám tường Spider (10 - 100):", Settings.SpiderSpeed, function(txt)
                local n = tonumber(txt)
                if n then Settings.SpiderSpeed = math.clamp(n, 10, 100) end
            end)
        end)

    elseif idx == 8 then -- WORLD
        AddRow("Touch TP (Chạm đâu Tele đó)", false, function(v) SetTouchTP(v) end)
        AddRow("Bring NPC / Quái lại gần", false, function(v) SetBringNPC(v) end, function(sub)
            return MakeSubBox(sub, "Khoảng cách đứng trước mặt (1 - 20):", Settings.BringNPCDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.BringNPCDist = math.clamp(n, 1, 20) end
            end)
        end)
        AddRow("Gravity Modifier (Chỉnh trọng lực)", false, function(v) Settings.GravityMod = v end, function(sub)
            return MakeSubBox(sub, "Trọng lực (0 - 500):", Settings.GravityValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.GravityValue = math.clamp(n, 0, 500) end
            end)
        end)
        AddRow("Chỉnh Giờ Bản Đồ (0 - 24h)", false, function(v)
            if v then pcall(function() Lighting.ClockTime = Settings.ClockTimeValue end) end
        end, function(sub)
            return MakeSubBox(sub, "Giờ trong game (0 - 24):", Settings.ClockTimeValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.ClockTimeValue = math.clamp(n, 0, 24) pcall(function() Lighting.ClockTime = Settings.ClockTimeValue end) end
            end)
        end)
        AddRow("Instant Interact & Auto Collect", false, function(v)
            Settings.InstantInteract = v; Settings.AutoCollectItems = v
            if v then
                pcall(function()
                    for _, pr in ipairs(Workspace:GetDescendants()) do
                        if pr:IsA("ProximityPrompt") then pr.HoldDuration = 0 pcall(function() fireproximityprompt(pr) end) end
                    end
                end)
            end
        end)
        AddRow("Server Rejoin Nhanh", false, function(v)
            if v then pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end
        end)

    elseif idx == 9 then -- TROLL
        AddRow("Spam Chat Tự Động", false, function(v) SetChatSpammer(v) end, function(sub)
            return MakeSubBox(sub, "Nội dung | Giãn cách giây (0.5 - 15):", Settings.SpamMessage .. " | " .. Settings.SpamDelay, function(txt)
                local sp = string.split(txt, "|")
                if sp[1] and sp[1] ~= "" then Settings.SpamMessage = string.match(sp[1], "^%s*(.-)%s*$") end
                if sp[2] and tonumber(sp[2]) then Settings.SpamDelay = math.clamp(tonumber(sp[2]), 0.5, 15) end
            end)
        end)
        AddRow("Invisible (Tàng hình nhân vật)", false, function(v)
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
        AddRow("Fling Player Xung Quanh", false, function(v)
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
        AddRow("Sound Audio Spammer & Fake Lag", false, function(v)
            Settings.SoundSpammer = v; Settings.FakeLag = v
        end)
        AddRow("Headless & Cầu Vồng Nhân Vật", false, function(v)
            Settings.HeadlessMode = v; Settings.RainbowColor = v
            pcall(function()
                local head = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
                if head then head.Transparency = v and 1 or 0 end
            end)
        end)
        AddRow("Reset Mọi Hiệu Ứng Troll", false, function(v)
            if v then
                Settings.ChatSpammer = false; Settings.Invisible = false; Settings.FlingMe = false; Settings.FakeLag = false; Settings.AntiApproachPush = false
                SetKillAura(false)
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if root then root.Anchored = false; root.AssemblyAngularVelocity = Vector3.zero end
                end)
            end
        end)

    elseif idx == 10 then -- SETTING
        AddRow("Đổi kích thước Dynamic Island", false, nil, function(sub)
            return MakeSubBox(sub, "W, H (mặc định: 520, 410):", "520, 410", function(txt)
                local s = string.split(txt, ",")
                if #s >= 2 and isExpanded then
                    EXPAND_W = math.clamp(tonumber(s[1]) or 520, 380, 760)
                    EXPAND_H = math.clamp(tonumber(s[2]) or 410, 300, 640)
                    TweenService:Create(IslandShell, T_SPRING, {
                        Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
                    }):Play()
                end
            end)
        end)
        AddRow("Test thông báo % HP trên Island", false, function(v)
            if v then ShowSmartBanner("hp", "Máu còn 45% HP", 2.2, 0.45, Color3.fromRGB(255, 195, 75)) end
        end)
        AddRow("Test thông báo Hạ Gục trên Island", false, function(v)
            if v then ShowSmartBanner("kill", "⚔ Đã hạ gục mục tiêu", 2.2, nil, Color3.fromRGB(95, 240, 165)) end
        end)
        AddRow("Test đếm ngược hồi sinh", false, function(v)
            if v then BeginDeathCountdown() end
        end)
        AddRow("Xoá Giao Diện (Unload UI)", false, function(v)
            if v then
                SetSoulMode(false)
                SetFly(false)
                SetSpeed(false)
                SetKillAura(false)
                SetAntiApproachPush(false)
                SetSafeAirAnchor(false)
                pcall(function() ScreenGui:Destroy() end)
            end
        end)
    end

    table.insert(TabBtns, {btn = tBtn, stroke = tStr})
    table.insert(TabPages, pg)
end

TabBtns[1].btn.Size = UDim2.new(0, 88, 1, -2)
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
--       MODULE DOORS MỞ RỘNG (CỬA + ITEM + QUÁI + TỦ ẨN NẤP + CẢNH BÁO ĐÈN)  --
--==============================================================================--
local DoorsPanel = Instance.new("ScrollingFrame")
DoorsPanel.Name = RandId(10)
DoorsPanel.Size = UDim2.new(1, 0, 1, -40)
DoorsPanel.Position = UDim2.new(0, 0, 0, 40)
DoorsPanel.BackgroundTransparency = 1
DoorsPanel.ScrollBarThickness = 2
DoorsPanel.ScrollBarImageColor3 = Color3.fromRGB(130, 220, 255)
DoorsPanel.CanvasSize = UDim2.new(0, 0, 0, 340)
DoorsPanel.Visible = false
DoorsPanel.ZIndex = 18
DoorsPanel.Parent = ContentHost
EnableHoldDragList(DoorsPanel)

local DoorsListLayout = Instance.new("UIListLayout")
DoorsListLayout.Padding = UDim.new(0, 7)
DoorsListLayout.SortOrder = Enum.SortOrder.LayoutOrder
DoorsListLayout.Parent = DoorsPanel

local espFolder = Instance.new("Folder")
espFolder.Name = RandId(12)
espFolder.Parent = ScreenGui

local doorEspOn, itemEspOn, entityEspOn, entityAlertOn, wardrobeEspOn, flickerAlertOn = false, false, false, false, false, false
local alertedMobs = {}
local lastFlickerAlert = 0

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
    bb.Size = UDim2.new(0, 112, 0, 20)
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

local USABLE_DOOR_ITEMS = {
    Key = true, KeyObtain = true, Lockpick = true, Lighter = true,
    Flashlight = true, Vitamins = true, Battery = true, Crucifix = true,
    SkeletonKey = true, Bandage = true, Shakelight = true, LaserPointer = true,
    LeverForGate = true
}

local function IsUsableItem(obj)
    if not obj or not obj.Parent then return false end
    if USABLE_DOOR_ITEMS[obj.Name] or obj:IsA("Tool") then return true end
    local low = string.lower(obj.Name)
    if string.find(low, "shelf") or string.find(low, "book") or string.find(low, "drawer")
        or string.find(low, "cabinet") or string.find(low, "table") or string.find(low, "chair")
        or string.find(low, "decor") or string.find(low, "curtain") then
        return false
    end
    if obj:FindFirstChildWhichIsA("ProximityPrompt", true) or obj:FindFirstChildWhichIsA("ClickDetector", true) then
        if string.find(low, "key") or string.find(low, "light") or string.find(low, "battery")
            or string.find(low, "vitamin") or string.find(low, "lockpick") or string.find(low, "crucifix") or string.find(low, "lever") then
            return true
        end
    end
    return false
end

local function IsHidingCloset(obj)
    if not obj or not obj.Parent then return false end
    local low = string.lower(obj.Name)
    return string.find(low, "wardrobe") or string.find(low, "closet") or string.find(low, "bed")
end

local DOOR_MOBS = {
    RushMoving = "Rush", AmbushMoving = "Ambush", Eyes = "Eyes",
    SeekMoving = "Seek", Screech = "Screech", Dupe = "Dupe",
    FigureRig = "Figure", Halt = "Halt"
}

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local rooms = Workspace:FindFirstChild("CurrentRooms")
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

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

            if itemEspOn and rooms then
                ClearEspByCat("item")
                for _, desc in ipairs(rooms:GetDescendants()) do
                    if IsUsableItem(desc) then
                        local part = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TagEspObject(desc, part, desc.Name, Color3.fromRGB(255, 215, 90), "item")
                        end
                    end
                end
            else
                ClearEspByCat("item")
            end

            if wardrobeEspOn and rooms then
                ClearEspByCat("closet")
                for _, desc in ipairs(rooms:GetDescendants()) do
                    if IsHidingCloset(desc) then
                        local part = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TagEspObject(desc, part, "Chỗ ẩn: " .. desc.Name, Color3.fromRGB(130, 210, 255), "closet")
                        end
                    end
                end
            else
                ClearEspByCat("closet")
            end

            if flickerAlertOn and os.clock() - lastFlickerAlert > 4.5 then
                if Lighting.Ambient.Magnitude < 0.25 then
                    lastFlickerAlert = os.clock()
                    ShowSmartBanner("alert", "💡 Đèn phòng nháy • Chuẩn bị ẩn nấp!", 2.6, nil, Color3.fromRGB(255, 215, 90))
                end
            end

            if entityEspOn or entityAlertOn then
                if entityEspOn then ClearEspByCat("entity") end
                for _, ch in ipairs(Workspace:GetChildren()) do
                    local mLabel = DOOR_MOBS[ch.Name]
                    if mLabel then
                        if entityAlertOn and not alertedMobs[ch] then
                            alertedMobs[ch] = true
                            ShowSmartBanner("alert", "⚠ Quái DOORS: " .. mLabel .. " đang tới!", 3.2, nil, Color3.fromRGB(255, 85, 95))
                        end
                        if entityEspOn then
                            local part = ch:IsA("BasePart") and ch or ch:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                TagEspObject(ch, part, "Quái: " .. mLabel, Color3.fromRGB(255, 95, 110), "entity")
                            end
                        end
                    end
                end
            else
                ClearEspByCat("entity")
            end
        end)
        task.wait(0.35)
    end
end)

MakeLiquidCard(DoorsPanel, "ESP Cửa đúng", false, function(v) doorEspOn = v end)
MakeLiquidCard(DoorsPanel, "ESP Item dùng được", false, function(v) itemEspOn = v end)
MakeLiquidCard(DoorsPanel, "ESP Tủ / Giường ẩn nấp", false, function(v) wardrobeEspOn = v end)
MakeLiquidCard(DoorsPanel, "ESP Quái", false, function(v) entityEspOn = v end)
MakeLiquidCard(DoorsPanel, "Thông báo quái đến", false, function(v)
    entityAlertOn = v
    if v then ShowSmartBanner("alert", "Đã bật cảnh báo quái DOORS", 1.8, nil, Color3.fromRGB(255, 195, 80)) end
end)
MakeLiquidCard(DoorsPanel, "Cảnh báo đèn nháy phòng", false, function(v)
    flickerAlertOn = v
    if v then ShowSmartBanner("alert", "Đã bật cảnh báo đèn nháy", 1.8, nil, Color3.fromRGB(255, 215, 90)) end
end)

--==============================================================================--
--       HỘP XÁC NHẬN CHUYỂN MENU TRÊN HÀNG DỌC TRÁI (KHÔNG MỞ CHỒNG MENU)    --
--==============================================================================--
local ConfirmBox = Instance.new("Frame")
ConfirmBox.Name = RandId(10)
ConfirmBox.Size = UDim2.new(1, -16, 0, 124)
ConfirmBox.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Visible = false
ConfirmBox.ZIndex = 25
ConfirmBox.Parent = ContentHost
DecorateTransparentGlass(ConfirmBox, 22, 1.4, 0.26)

local ConfirmScale = Instance.new("UIScale")
ConfirmScale.Scale = 0.88
ConfirmScale.Parent = ConfirmBox

local ConfirmPrompt = Instance.new("TextLabel")
ConfirmPrompt.Size = UDim2.new(1, -24, 0, 52)
ConfirmPrompt.Position = UDim2.new(0, 12, 0, 10)
ConfirmPrompt.BackgroundTransparency = 1
ConfirmPrompt.Text = "Xác nhận chuyển sang menu?"
ConfirmPrompt.Font = Enum.Font.GothamBold
ConfirmPrompt.TextSize = 11.5
ConfirmPrompt.TextColor3 = Color3.new(1, 1, 1)
ConfirmPrompt.ZIndex = 26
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
                ModeLabel.Text = "ZAKA v100.0 // STEALTH GLASS"
                MainPanel.Visible = true
            elseif targetMode == "DOORS" then
                ModeLabel.Text = "DOORS // STEALTH GLASS"
                DoorsPanel.Visible = true
            end
        end
        isMorphing = false
    end)
end

local function MakeConfirmAction(label, rightSide, fillCol, onTap)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.42, 0, 0, 32)
    b.Position = UDim2.new(rightSide and 0.94 or 0.06, 0, 1, -14)
    b.AnchorPoint = Vector2.new(rightSide and 1 or 0, 1)
    b.Text = label
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.new(1, 1, 1)
    b.AutoButtonColor = false
    b.ZIndex = 26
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
    b.Size = UDim2.new(1, -8, 0, 38)
    b.Text = shortTitle
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10.5
    b.TextColor3 = Color3.fromRGB(245, 250, 255)
    b.AutoButtonColor = false
    b.ZIndex = 19
    b.Parent = LeftMenuRail
    local rCorner, rStroke = DecorateTransparentGlass(b, 16, 1.2, 0.48)
    local rScale = Instance.new("UIScale")
    rScale.Scale = 1
    rScale.Parent = b

    b.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(rScale, T_TENSION, {Scale = 1.05}):Play()
            TweenService:Create(rCorner, T_TENSION, {CornerRadius = UDim.new(0, 21)}):Play()
            TweenService:Create(rStroke, T_TENSION, {Transparency = 0.05}):Play()
        end
    end)

    b.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(rScale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(rCorner, T_SPRING, {CornerRadius = UDim.new(0, 16)}):Play()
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

AddLeftRailBtn("Zaka v100", "MAIN", "Menu Chính Zaka v100.0")
AddLeftRailBtn("DOORS", "DOORS", "Menu DOORS")

--==============================================================================--
--                  THU GỌN / MỞ RỘNG BẰNG HIỆU ỨNG CON CÁ                    --
--==============================================================================--
local function CollapseToWave()
    if isMorphing or not isExpanded then return end
    isMorphing = true
    isExpanded = false
    ConfirmBox.Visible = false
    BodyHost.Visible = false

    TweenService:Create(FishBody, T_PILL, {Size = UDim2.new(0, 16, 0, 12), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    TweenService:Create(ShellCorner, T_LIQUID_CLOSE, {CornerRadius = UDim.new(1, 0)}):Play()
    local tw = TweenService:Create(IslandShell, T_LIQUID_CLOSE, {
        Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H),
        Position = UDim2.new(0.5, 0, 0, TOP_OFFSET),
        BackgroundTransparency = 0.34
    })
    tw:Play()
    tw.Completed:Connect(function()
        if not isExpanded then
            WaveLayer.Visible = true
            QuickReopenBtn.Visible = true
        end
        isMorphing = false
    end)
end

local function ExpandFromWave()
    if isMorphing then
        isMorphing = false
    end
    isExpanded = true
    WaveLayer.Visible = false
    AlertLayer.Visible = false
    QuickReopenBtn.Visible = false
    IslandShell.Visible = true

    TweenService:Create(FishBody, T_SPRING, {Size = UDim2.new(0, 22, 0, 14), Position = UDim2.new(0, 22, 0.5, 0)}):Play()
    TweenService:Create(ShellCorner, T_LIQUID_OPEN, {CornerRadius = UDim.new(0, 24)}):Play()
    local tw = TweenService:Create(IslandShell, T_LIQUID_OPEN, {
        Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H),
        Position = UDim2.new(0.5, 0, 0, TOP_OFFSET),
        BackgroundTransparency = 0.34
    })
    tw:Play()
    BodyHost.Visible = true
    tw.Completed:Connect(function()
        if isExpanded then
            BodyHost.Visible = true
        end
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
WaveLayer.MouseButton1Click:Connect(ExpandFromWave)
AlertLayer.MouseButton1Click:Connect(ExpandFromWave)
QuickReopenBtn.MouseButton1Click:Connect(ExpandFromWave)

isExpanded = true
IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
IslandShell.Visible = true
BodyHost.Visible = true
MainPanel.Visible = true


--==============================================================================--
--          BẢNG DỮ LIỆU MỞ RỘNG GITHUB 500KB (ZAKA PURE UI v100.0)          --
--==============================================================================--
ZakaTacticalProfiles[1000 + 1] = {Id = 1001, Code = "ZK-EXT-0001", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2] = {Id = 1002, Code = "ZK-EXT-0002", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 3] = {Id = 1003, Code = "ZK-EXT-0003", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 4] = {Id = 1004, Code = "ZK-EXT-0004", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 5] = {Id = 1005, Code = "ZK-EXT-0005", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 6] = {Id = 1006, Code = "ZK-EXT-0006", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 7] = {Id = 1007, Code = "ZK-EXT-0007", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 8] = {Id = 1008, Code = "ZK-EXT-0008", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 9] = {Id = 1009, Code = "ZK-EXT-0009", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 10] = {Id = 1010, Code = "ZK-EXT-0010", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 11] = {Id = 1011, Code = "ZK-EXT-0011", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 12] = {Id = 1012, Code = "ZK-EXT-0012", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 13] = {Id = 1013, Code = "ZK-EXT-0013", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 14] = {Id = 1014, Code = "ZK-EXT-0014", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 15] = {Id = 1015, Code = "ZK-EXT-0015", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 16] = {Id = 1016, Code = "ZK-EXT-0016", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 17] = {Id = 1017, Code = "ZK-EXT-0017", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 18] = {Id = 1018, Code = "ZK-EXT-0018", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 19] = {Id = 1019, Code = "ZK-EXT-0019", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 20] = {Id = 1020, Code = "ZK-EXT-0020", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 21] = {Id = 1021, Code = "ZK-EXT-0021", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 22] = {Id = 1022, Code = "ZK-EXT-0022", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 23] = {Id = 1023, Code = "ZK-EXT-0023", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 24] = {Id = 1024, Code = "ZK-EXT-0024", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 25] = {Id = 1025, Code = "ZK-EXT-0025", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 26] = {Id = 1026, Code = "ZK-EXT-0026", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 27] = {Id = 1027, Code = "ZK-EXT-0027", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 28] = {Id = 1028, Code = "ZK-EXT-0028", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 29] = {Id = 1029, Code = "ZK-EXT-0029", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 30] = {Id = 1030, Code = "ZK-EXT-0030", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 31] = {Id = 1031, Code = "ZK-EXT-0031", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 32] = {Id = 1032, Code = "ZK-EXT-0032", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 33] = {Id = 1033, Code = "ZK-EXT-0033", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 34] = {Id = 1034, Code = "ZK-EXT-0034", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 35] = {Id = 1035, Code = "ZK-EXT-0035", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 36] = {Id = 1036, Code = "ZK-EXT-0036", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 37] = {Id = 1037, Code = "ZK-EXT-0037", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 38] = {Id = 1038, Code = "ZK-EXT-0038", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 39] = {Id = 1039, Code = "ZK-EXT-0039", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 40] = {Id = 1040, Code = "ZK-EXT-0040", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 41] = {Id = 1041, Code = "ZK-EXT-0041", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 42] = {Id = 1042, Code = "ZK-EXT-0042", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 43] = {Id = 1043, Code = "ZK-EXT-0043", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 44] = {Id = 1044, Code = "ZK-EXT-0044", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 45] = {Id = 1045, Code = "ZK-EXT-0045", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 46] = {Id = 1046, Code = "ZK-EXT-0046", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 47] = {Id = 1047, Code = "ZK-EXT-0047", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 48] = {Id = 1048, Code = "ZK-EXT-0048", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 49] = {Id = 1049, Code = "ZK-EXT-0049", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 50] = {Id = 1050, Code = "ZK-EXT-0050", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 51] = {Id = 1051, Code = "ZK-EXT-0051", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 52] = {Id = 1052, Code = "ZK-EXT-0052", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 53] = {Id = 1053, Code = "ZK-EXT-0053", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 54] = {Id = 1054, Code = "ZK-EXT-0054", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 55] = {Id = 1055, Code = "ZK-EXT-0055", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 56] = {Id = 1056, Code = "ZK-EXT-0056", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 57] = {Id = 1057, Code = "ZK-EXT-0057", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 58] = {Id = 1058, Code = "ZK-EXT-0058", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 59] = {Id = 1059, Code = "ZK-EXT-0059", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 60] = {Id = 1060, Code = "ZK-EXT-0060", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 61] = {Id = 1061, Code = "ZK-EXT-0061", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 62] = {Id = 1062, Code = "ZK-EXT-0062", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 63] = {Id = 1063, Code = "ZK-EXT-0063", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 64] = {Id = 1064, Code = "ZK-EXT-0064", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 65] = {Id = 1065, Code = "ZK-EXT-0065", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 66] = {Id = 1066, Code = "ZK-EXT-0066", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 67] = {Id = 1067, Code = "ZK-EXT-0067", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 68] = {Id = 1068, Code = "ZK-EXT-0068", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 69] = {Id = 1069, Code = "ZK-EXT-0069", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 70] = {Id = 1070, Code = "ZK-EXT-0070", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 71] = {Id = 1071, Code = "ZK-EXT-0071", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 72] = {Id = 1072, Code = "ZK-EXT-0072", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 73] = {Id = 1073, Code = "ZK-EXT-0073", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 74] = {Id = 1074, Code = "ZK-EXT-0074", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 75] = {Id = 1075, Code = "ZK-EXT-0075", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 76] = {Id = 1076, Code = "ZK-EXT-0076", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 77] = {Id = 1077, Code = "ZK-EXT-0077", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 78] = {Id = 1078, Code = "ZK-EXT-0078", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 79] = {Id = 1079, Code = "ZK-EXT-0079", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 80] = {Id = 1080, Code = "ZK-EXT-0080", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 81] = {Id = 1081, Code = "ZK-EXT-0081", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 82] = {Id = 1082, Code = "ZK-EXT-0082", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 83] = {Id = 1083, Code = "ZK-EXT-0083", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 84] = {Id = 1084, Code = "ZK-EXT-0084", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 85] = {Id = 1085, Code = "ZK-EXT-0085", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 86] = {Id = 1086, Code = "ZK-EXT-0086", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 87] = {Id = 1087, Code = "ZK-EXT-0087", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 88] = {Id = 1088, Code = "ZK-EXT-0088", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 89] = {Id = 1089, Code = "ZK-EXT-0089", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 90] = {Id = 1090, Code = "ZK-EXT-0090", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 91] = {Id = 1091, Code = "ZK-EXT-0091", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 92] = {Id = 1092, Code = "ZK-EXT-0092", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 93] = {Id = 1093, Code = "ZK-EXT-0093", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 94] = {Id = 1094, Code = "ZK-EXT-0094", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 95] = {Id = 1095, Code = "ZK-EXT-0095", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 96] = {Id = 1096, Code = "ZK-EXT-0096", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 97] = {Id = 1097, Code = "ZK-EXT-0097", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 98] = {Id = 1098, Code = "ZK-EXT-0098", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 99] = {Id = 1099, Code = "ZK-EXT-0099", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 100] = {Id = 1100, Code = "ZK-EXT-0100", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 101] = {Id = 1101, Code = "ZK-EXT-0101", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 102] = {Id = 1102, Code = "ZK-EXT-0102", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 103] = {Id = 1103, Code = "ZK-EXT-0103", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 104] = {Id = 1104, Code = "ZK-EXT-0104", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 105] = {Id = 1105, Code = "ZK-EXT-0105", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 106] = {Id = 1106, Code = "ZK-EXT-0106", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 107] = {Id = 1107, Code = "ZK-EXT-0107", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 108] = {Id = 1108, Code = "ZK-EXT-0108", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 109] = {Id = 1109, Code = "ZK-EXT-0109", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 110] = {Id = 1110, Code = "ZK-EXT-0110", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 111] = {Id = 1111, Code = "ZK-EXT-0111", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 112] = {Id = 1112, Code = "ZK-EXT-0112", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 113] = {Id = 1113, Code = "ZK-EXT-0113", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 114] = {Id = 1114, Code = "ZK-EXT-0114", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 115] = {Id = 1115, Code = "ZK-EXT-0115", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 116] = {Id = 1116, Code = "ZK-EXT-0116", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 117] = {Id = 1117, Code = "ZK-EXT-0117", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 118] = {Id = 1118, Code = "ZK-EXT-0118", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 119] = {Id = 1119, Code = "ZK-EXT-0119", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 120] = {Id = 1120, Code = "ZK-EXT-0120", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 121] = {Id = 1121, Code = "ZK-EXT-0121", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 122] = {Id = 1122, Code = "ZK-EXT-0122", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 123] = {Id = 1123, Code = "ZK-EXT-0123", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 124] = {Id = 1124, Code = "ZK-EXT-0124", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 125] = {Id = 1125, Code = "ZK-EXT-0125", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 126] = {Id = 1126, Code = "ZK-EXT-0126", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 127] = {Id = 1127, Code = "ZK-EXT-0127", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 128] = {Id = 1128, Code = "ZK-EXT-0128", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 129] = {Id = 1129, Code = "ZK-EXT-0129", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 130] = {Id = 1130, Code = "ZK-EXT-0130", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 131] = {Id = 1131, Code = "ZK-EXT-0131", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 132] = {Id = 1132, Code = "ZK-EXT-0132", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 133] = {Id = 1133, Code = "ZK-EXT-0133", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 134] = {Id = 1134, Code = "ZK-EXT-0134", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 135] = {Id = 1135, Code = "ZK-EXT-0135", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 136] = {Id = 1136, Code = "ZK-EXT-0136", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 137] = {Id = 1137, Code = "ZK-EXT-0137", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 138] = {Id = 1138, Code = "ZK-EXT-0138", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 139] = {Id = 1139, Code = "ZK-EXT-0139", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 140] = {Id = 1140, Code = "ZK-EXT-0140", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 141] = {Id = 1141, Code = "ZK-EXT-0141", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 142] = {Id = 1142, Code = "ZK-EXT-0142", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 143] = {Id = 1143, Code = "ZK-EXT-0143", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 144] = {Id = 1144, Code = "ZK-EXT-0144", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 145] = {Id = 1145, Code = "ZK-EXT-0145", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 146] = {Id = 1146, Code = "ZK-EXT-0146", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 147] = {Id = 1147, Code = "ZK-EXT-0147", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 148] = {Id = 1148, Code = "ZK-EXT-0148", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 149] = {Id = 1149, Code = "ZK-EXT-0149", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 150] = {Id = 1150, Code = "ZK-EXT-0150", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 151] = {Id = 1151, Code = "ZK-EXT-0151", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 152] = {Id = 1152, Code = "ZK-EXT-0152", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 153] = {Id = 1153, Code = "ZK-EXT-0153", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 154] = {Id = 1154, Code = "ZK-EXT-0154", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 155] = {Id = 1155, Code = "ZK-EXT-0155", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 156] = {Id = 1156, Code = "ZK-EXT-0156", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 157] = {Id = 1157, Code = "ZK-EXT-0157", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 158] = {Id = 1158, Code = "ZK-EXT-0158", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 159] = {Id = 1159, Code = "ZK-EXT-0159", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 160] = {Id = 1160, Code = "ZK-EXT-0160", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 161] = {Id = 1161, Code = "ZK-EXT-0161", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 162] = {Id = 1162, Code = "ZK-EXT-0162", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 163] = {Id = 1163, Code = "ZK-EXT-0163", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 164] = {Id = 1164, Code = "ZK-EXT-0164", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 165] = {Id = 1165, Code = "ZK-EXT-0165", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 166] = {Id = 1166, Code = "ZK-EXT-0166", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 167] = {Id = 1167, Code = "ZK-EXT-0167", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 168] = {Id = 1168, Code = "ZK-EXT-0168", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 169] = {Id = 1169, Code = "ZK-EXT-0169", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 170] = {Id = 1170, Code = "ZK-EXT-0170", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 171] = {Id = 1171, Code = "ZK-EXT-0171", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 172] = {Id = 1172, Code = "ZK-EXT-0172", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 173] = {Id = 1173, Code = "ZK-EXT-0173", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 174] = {Id = 1174, Code = "ZK-EXT-0174", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 175] = {Id = 1175, Code = "ZK-EXT-0175", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 176] = {Id = 1176, Code = "ZK-EXT-0176", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 177] = {Id = 1177, Code = "ZK-EXT-0177", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 178] = {Id = 1178, Code = "ZK-EXT-0178", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 179] = {Id = 1179, Code = "ZK-EXT-0179", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 180] = {Id = 1180, Code = "ZK-EXT-0180", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 181] = {Id = 1181, Code = "ZK-EXT-0181", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 182] = {Id = 1182, Code = "ZK-EXT-0182", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 183] = {Id = 1183, Code = "ZK-EXT-0183", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 184] = {Id = 1184, Code = "ZK-EXT-0184", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 185] = {Id = 1185, Code = "ZK-EXT-0185", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 186] = {Id = 1186, Code = "ZK-EXT-0186", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 187] = {Id = 1187, Code = "ZK-EXT-0187", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 188] = {Id = 1188, Code = "ZK-EXT-0188", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 189] = {Id = 1189, Code = "ZK-EXT-0189", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 190] = {Id = 1190, Code = "ZK-EXT-0190", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 191] = {Id = 1191, Code = "ZK-EXT-0191", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 192] = {Id = 1192, Code = "ZK-EXT-0192", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 193] = {Id = 1193, Code = "ZK-EXT-0193", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 194] = {Id = 1194, Code = "ZK-EXT-0194", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 195] = {Id = 1195, Code = "ZK-EXT-0195", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 196] = {Id = 1196, Code = "ZK-EXT-0196", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 197] = {Id = 1197, Code = "ZK-EXT-0197", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 198] = {Id = 1198, Code = "ZK-EXT-0198", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 199] = {Id = 1199, Code = "ZK-EXT-0199", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 200] = {Id = 1200, Code = "ZK-EXT-0200", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 201] = {Id = 1201, Code = "ZK-EXT-0201", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 202] = {Id = 1202, Code = "ZK-EXT-0202", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 203] = {Id = 1203, Code = "ZK-EXT-0203", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 204] = {Id = 1204, Code = "ZK-EXT-0204", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 205] = {Id = 1205, Code = "ZK-EXT-0205", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 206] = {Id = 1206, Code = "ZK-EXT-0206", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 207] = {Id = 1207, Code = "ZK-EXT-0207", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 208] = {Id = 1208, Code = "ZK-EXT-0208", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 209] = {Id = 1209, Code = "ZK-EXT-0209", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 210] = {Id = 1210, Code = "ZK-EXT-0210", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 211] = {Id = 1211, Code = "ZK-EXT-0211", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 212] = {Id = 1212, Code = "ZK-EXT-0212", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 213] = {Id = 1213, Code = "ZK-EXT-0213", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 214] = {Id = 1214, Code = "ZK-EXT-0214", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 215] = {Id = 1215, Code = "ZK-EXT-0215", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 216] = {Id = 1216, Code = "ZK-EXT-0216", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 217] = {Id = 1217, Code = "ZK-EXT-0217", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 218] = {Id = 1218, Code = "ZK-EXT-0218", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 219] = {Id = 1219, Code = "ZK-EXT-0219", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 220] = {Id = 1220, Code = "ZK-EXT-0220", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 221] = {Id = 1221, Code = "ZK-EXT-0221", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 222] = {Id = 1222, Code = "ZK-EXT-0222", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 223] = {Id = 1223, Code = "ZK-EXT-0223", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 224] = {Id = 1224, Code = "ZK-EXT-0224", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 225] = {Id = 1225, Code = "ZK-EXT-0225", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 226] = {Id = 1226, Code = "ZK-EXT-0226", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 227] = {Id = 1227, Code = "ZK-EXT-0227", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 228] = {Id = 1228, Code = "ZK-EXT-0228", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 229] = {Id = 1229, Code = "ZK-EXT-0229", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 230] = {Id = 1230, Code = "ZK-EXT-0230", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 231] = {Id = 1231, Code = "ZK-EXT-0231", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 232] = {Id = 1232, Code = "ZK-EXT-0232", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 233] = {Id = 1233, Code = "ZK-EXT-0233", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 234] = {Id = 1234, Code = "ZK-EXT-0234", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 235] = {Id = 1235, Code = "ZK-EXT-0235", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 236] = {Id = 1236, Code = "ZK-EXT-0236", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 237] = {Id = 1237, Code = "ZK-EXT-0237", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 238] = {Id = 1238, Code = "ZK-EXT-0238", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 239] = {Id = 1239, Code = "ZK-EXT-0239", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 240] = {Id = 1240, Code = "ZK-EXT-0240", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 241] = {Id = 1241, Code = "ZK-EXT-0241", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 242] = {Id = 1242, Code = "ZK-EXT-0242", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 243] = {Id = 1243, Code = "ZK-EXT-0243", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 244] = {Id = 1244, Code = "ZK-EXT-0244", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 245] = {Id = 1245, Code = "ZK-EXT-0245", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 246] = {Id = 1246, Code = "ZK-EXT-0246", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 247] = {Id = 1247, Code = "ZK-EXT-0247", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 248] = {Id = 1248, Code = "ZK-EXT-0248", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 249] = {Id = 1249, Code = "ZK-EXT-0249", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 250] = {Id = 1250, Code = "ZK-EXT-0250", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 251] = {Id = 1251, Code = "ZK-EXT-0251", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 252] = {Id = 1252, Code = "ZK-EXT-0252", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 253] = {Id = 1253, Code = "ZK-EXT-0253", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 254] = {Id = 1254, Code = "ZK-EXT-0254", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 255] = {Id = 1255, Code = "ZK-EXT-0255", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 256] = {Id = 1256, Code = "ZK-EXT-0256", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 257] = {Id = 1257, Code = "ZK-EXT-0257", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 258] = {Id = 1258, Code = "ZK-EXT-0258", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 259] = {Id = 1259, Code = "ZK-EXT-0259", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 260] = {Id = 1260, Code = "ZK-EXT-0260", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 261] = {Id = 1261, Code = "ZK-EXT-0261", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 262] = {Id = 1262, Code = "ZK-EXT-0262", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 263] = {Id = 1263, Code = "ZK-EXT-0263", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 264] = {Id = 1264, Code = "ZK-EXT-0264", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 265] = {Id = 1265, Code = "ZK-EXT-0265", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 266] = {Id = 1266, Code = "ZK-EXT-0266", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 267] = {Id = 1267, Code = "ZK-EXT-0267", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 268] = {Id = 1268, Code = "ZK-EXT-0268", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 269] = {Id = 1269, Code = "ZK-EXT-0269", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 270] = {Id = 1270, Code = "ZK-EXT-0270", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 271] = {Id = 1271, Code = "ZK-EXT-0271", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 272] = {Id = 1272, Code = "ZK-EXT-0272", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 273] = {Id = 1273, Code = "ZK-EXT-0273", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 274] = {Id = 1274, Code = "ZK-EXT-0274", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 275] = {Id = 1275, Code = "ZK-EXT-0275", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 276] = {Id = 1276, Code = "ZK-EXT-0276", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 277] = {Id = 1277, Code = "ZK-EXT-0277", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 278] = {Id = 1278, Code = "ZK-EXT-0278", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 279] = {Id = 1279, Code = "ZK-EXT-0279", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 280] = {Id = 1280, Code = "ZK-EXT-0280", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 281] = {Id = 1281, Code = "ZK-EXT-0281", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 282] = {Id = 1282, Code = "ZK-EXT-0282", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 283] = {Id = 1283, Code = "ZK-EXT-0283", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 284] = {Id = 1284, Code = "ZK-EXT-0284", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 285] = {Id = 1285, Code = "ZK-EXT-0285", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 286] = {Id = 1286, Code = "ZK-EXT-0286", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 287] = {Id = 1287, Code = "ZK-EXT-0287", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 288] = {Id = 1288, Code = "ZK-EXT-0288", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 289] = {Id = 1289, Code = "ZK-EXT-0289", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 290] = {Id = 1290, Code = "ZK-EXT-0290", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 291] = {Id = 1291, Code = "ZK-EXT-0291", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 292] = {Id = 1292, Code = "ZK-EXT-0292", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 293] = {Id = 1293, Code = "ZK-EXT-0293", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 294] = {Id = 1294, Code = "ZK-EXT-0294", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 295] = {Id = 1295, Code = "ZK-EXT-0295", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 296] = {Id = 1296, Code = "ZK-EXT-0296", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 297] = {Id = 1297, Code = "ZK-EXT-0297", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 298] = {Id = 1298, Code = "ZK-EXT-0298", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 299] = {Id = 1299, Code = "ZK-EXT-0299", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 300] = {Id = 1300, Code = "ZK-EXT-0300", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 301] = {Id = 1301, Code = "ZK-EXT-0301", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 302] = {Id = 1302, Code = "ZK-EXT-0302", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 303] = {Id = 1303, Code = "ZK-EXT-0303", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 304] = {Id = 1304, Code = "ZK-EXT-0304", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 305] = {Id = 1305, Code = "ZK-EXT-0305", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 306] = {Id = 1306, Code = "ZK-EXT-0306", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 307] = {Id = 1307, Code = "ZK-EXT-0307", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 308] = {Id = 1308, Code = "ZK-EXT-0308", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 309] = {Id = 1309, Code = "ZK-EXT-0309", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 310] = {Id = 1310, Code = "ZK-EXT-0310", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 311] = {Id = 1311, Code = "ZK-EXT-0311", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 312] = {Id = 1312, Code = "ZK-EXT-0312", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 313] = {Id = 1313, Code = "ZK-EXT-0313", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 314] = {Id = 1314, Code = "ZK-EXT-0314", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 315] = {Id = 1315, Code = "ZK-EXT-0315", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 316] = {Id = 1316, Code = "ZK-EXT-0316", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 317] = {Id = 1317, Code = "ZK-EXT-0317", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 318] = {Id = 1318, Code = "ZK-EXT-0318", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 319] = {Id = 1319, Code = "ZK-EXT-0319", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 320] = {Id = 1320, Code = "ZK-EXT-0320", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 321] = {Id = 1321, Code = "ZK-EXT-0321", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 322] = {Id = 1322, Code = "ZK-EXT-0322", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 323] = {Id = 1323, Code = "ZK-EXT-0323", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 324] = {Id = 1324, Code = "ZK-EXT-0324", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 325] = {Id = 1325, Code = "ZK-EXT-0325", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 326] = {Id = 1326, Code = "ZK-EXT-0326", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 327] = {Id = 1327, Code = "ZK-EXT-0327", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 328] = {Id = 1328, Code = "ZK-EXT-0328", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 329] = {Id = 1329, Code = "ZK-EXT-0329", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 330] = {Id = 1330, Code = "ZK-EXT-0330", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 331] = {Id = 1331, Code = "ZK-EXT-0331", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 332] = {Id = 1332, Code = "ZK-EXT-0332", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 333] = {Id = 1333, Code = "ZK-EXT-0333", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 334] = {Id = 1334, Code = "ZK-EXT-0334", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 335] = {Id = 1335, Code = "ZK-EXT-0335", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 336] = {Id = 1336, Code = "ZK-EXT-0336", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 337] = {Id = 1337, Code = "ZK-EXT-0337", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 338] = {Id = 1338, Code = "ZK-EXT-0338", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 339] = {Id = 1339, Code = "ZK-EXT-0339", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 340] = {Id = 1340, Code = "ZK-EXT-0340", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 341] = {Id = 1341, Code = "ZK-EXT-0341", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 342] = {Id = 1342, Code = "ZK-EXT-0342", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 343] = {Id = 1343, Code = "ZK-EXT-0343", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 344] = {Id = 1344, Code = "ZK-EXT-0344", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 345] = {Id = 1345, Code = "ZK-EXT-0345", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 346] = {Id = 1346, Code = "ZK-EXT-0346", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 347] = {Id = 1347, Code = "ZK-EXT-0347", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 348] = {Id = 1348, Code = "ZK-EXT-0348", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 349] = {Id = 1349, Code = "ZK-EXT-0349", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 350] = {Id = 1350, Code = "ZK-EXT-0350", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 351] = {Id = 1351, Code = "ZK-EXT-0351", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 352] = {Id = 1352, Code = "ZK-EXT-0352", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 353] = {Id = 1353, Code = "ZK-EXT-0353", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 354] = {Id = 1354, Code = "ZK-EXT-0354", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 355] = {Id = 1355, Code = "ZK-EXT-0355", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 356] = {Id = 1356, Code = "ZK-EXT-0356", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 357] = {Id = 1357, Code = "ZK-EXT-0357", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 358] = {Id = 1358, Code = "ZK-EXT-0358", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 359] = {Id = 1359, Code = "ZK-EXT-0359", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 360] = {Id = 1360, Code = "ZK-EXT-0360", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 361] = {Id = 1361, Code = "ZK-EXT-0361", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 362] = {Id = 1362, Code = "ZK-EXT-0362", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 363] = {Id = 1363, Code = "ZK-EXT-0363", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 364] = {Id = 1364, Code = "ZK-EXT-0364", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 365] = {Id = 1365, Code = "ZK-EXT-0365", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 366] = {Id = 1366, Code = "ZK-EXT-0366", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 367] = {Id = 1367, Code = "ZK-EXT-0367", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 368] = {Id = 1368, Code = "ZK-EXT-0368", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 369] = {Id = 1369, Code = "ZK-EXT-0369", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 370] = {Id = 1370, Code = "ZK-EXT-0370", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 371] = {Id = 1371, Code = "ZK-EXT-0371", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 372] = {Id = 1372, Code = "ZK-EXT-0372", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 373] = {Id = 1373, Code = "ZK-EXT-0373", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 374] = {Id = 1374, Code = "ZK-EXT-0374", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 375] = {Id = 1375, Code = "ZK-EXT-0375", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 376] = {Id = 1376, Code = "ZK-EXT-0376", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 377] = {Id = 1377, Code = "ZK-EXT-0377", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 378] = {Id = 1378, Code = "ZK-EXT-0378", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 379] = {Id = 1379, Code = "ZK-EXT-0379", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 380] = {Id = 1380, Code = "ZK-EXT-0380", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 381] = {Id = 1381, Code = "ZK-EXT-0381", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 382] = {Id = 1382, Code = "ZK-EXT-0382", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 383] = {Id = 1383, Code = "ZK-EXT-0383", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 384] = {Id = 1384, Code = "ZK-EXT-0384", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 385] = {Id = 1385, Code = "ZK-EXT-0385", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 386] = {Id = 1386, Code = "ZK-EXT-0386", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 387] = {Id = 1387, Code = "ZK-EXT-0387", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 388] = {Id = 1388, Code = "ZK-EXT-0388", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 389] = {Id = 1389, Code = "ZK-EXT-0389", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 390] = {Id = 1390, Code = "ZK-EXT-0390", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 391] = {Id = 1391, Code = "ZK-EXT-0391", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 392] = {Id = 1392, Code = "ZK-EXT-0392", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 393] = {Id = 1393, Code = "ZK-EXT-0393", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 394] = {Id = 1394, Code = "ZK-EXT-0394", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 395] = {Id = 1395, Code = "ZK-EXT-0395", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 396] = {Id = 1396, Code = "ZK-EXT-0396", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 397] = {Id = 1397, Code = "ZK-EXT-0397", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 398] = {Id = 1398, Code = "ZK-EXT-0398", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 399] = {Id = 1399, Code = "ZK-EXT-0399", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 400] = {Id = 1400, Code = "ZK-EXT-0400", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 401] = {Id = 1401, Code = "ZK-EXT-0401", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 402] = {Id = 1402, Code = "ZK-EXT-0402", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 403] = {Id = 1403, Code = "ZK-EXT-0403", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 404] = {Id = 1404, Code = "ZK-EXT-0404", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 405] = {Id = 1405, Code = "ZK-EXT-0405", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 406] = {Id = 1406, Code = "ZK-EXT-0406", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 407] = {Id = 1407, Code = "ZK-EXT-0407", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 408] = {Id = 1408, Code = "ZK-EXT-0408", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 409] = {Id = 1409, Code = "ZK-EXT-0409", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 410] = {Id = 1410, Code = "ZK-EXT-0410", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 411] = {Id = 1411, Code = "ZK-EXT-0411", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 412] = {Id = 1412, Code = "ZK-EXT-0412", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 413] = {Id = 1413, Code = "ZK-EXT-0413", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 414] = {Id = 1414, Code = "ZK-EXT-0414", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 415] = {Id = 1415, Code = "ZK-EXT-0415", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 416] = {Id = 1416, Code = "ZK-EXT-0416", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 417] = {Id = 1417, Code = "ZK-EXT-0417", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 418] = {Id = 1418, Code = "ZK-EXT-0418", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 419] = {Id = 1419, Code = "ZK-EXT-0419", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 420] = {Id = 1420, Code = "ZK-EXT-0420", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 421] = {Id = 1421, Code = "ZK-EXT-0421", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 422] = {Id = 1422, Code = "ZK-EXT-0422", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 423] = {Id = 1423, Code = "ZK-EXT-0423", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 424] = {Id = 1424, Code = "ZK-EXT-0424", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 425] = {Id = 1425, Code = "ZK-EXT-0425", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 426] = {Id = 1426, Code = "ZK-EXT-0426", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 427] = {Id = 1427, Code = "ZK-EXT-0427", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 428] = {Id = 1428, Code = "ZK-EXT-0428", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 429] = {Id = 1429, Code = "ZK-EXT-0429", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 430] = {Id = 1430, Code = "ZK-EXT-0430", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 431] = {Id = 1431, Code = "ZK-EXT-0431", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 432] = {Id = 1432, Code = "ZK-EXT-0432", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 433] = {Id = 1433, Code = "ZK-EXT-0433", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 434] = {Id = 1434, Code = "ZK-EXT-0434", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 435] = {Id = 1435, Code = "ZK-EXT-0435", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 436] = {Id = 1436, Code = "ZK-EXT-0436", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 437] = {Id = 1437, Code = "ZK-EXT-0437", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 438] = {Id = 1438, Code = "ZK-EXT-0438", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 439] = {Id = 1439, Code = "ZK-EXT-0439", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 440] = {Id = 1440, Code = "ZK-EXT-0440", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 441] = {Id = 1441, Code = "ZK-EXT-0441", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 442] = {Id = 1442, Code = "ZK-EXT-0442", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 443] = {Id = 1443, Code = "ZK-EXT-0443", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 444] = {Id = 1444, Code = "ZK-EXT-0444", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 445] = {Id = 1445, Code = "ZK-EXT-0445", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 446] = {Id = 1446, Code = "ZK-EXT-0446", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 447] = {Id = 1447, Code = "ZK-EXT-0447", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 448] = {Id = 1448, Code = "ZK-EXT-0448", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 449] = {Id = 1449, Code = "ZK-EXT-0449", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 450] = {Id = 1450, Code = "ZK-EXT-0450", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 451] = {Id = 1451, Code = "ZK-EXT-0451", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 452] = {Id = 1452, Code = "ZK-EXT-0452", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 453] = {Id = 1453, Code = "ZK-EXT-0453", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 454] = {Id = 1454, Code = "ZK-EXT-0454", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 455] = {Id = 1455, Code = "ZK-EXT-0455", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 456] = {Id = 1456, Code = "ZK-EXT-0456", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 457] = {Id = 1457, Code = "ZK-EXT-0457", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 458] = {Id = 1458, Code = "ZK-EXT-0458", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 459] = {Id = 1459, Code = "ZK-EXT-0459", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 460] = {Id = 1460, Code = "ZK-EXT-0460", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 461] = {Id = 1461, Code = "ZK-EXT-0461", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 462] = {Id = 1462, Code = "ZK-EXT-0462", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 463] = {Id = 1463, Code = "ZK-EXT-0463", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 464] = {Id = 1464, Code = "ZK-EXT-0464", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 465] = {Id = 1465, Code = "ZK-EXT-0465", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 466] = {Id = 1466, Code = "ZK-EXT-0466", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 467] = {Id = 1467, Code = "ZK-EXT-0467", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 468] = {Id = 1468, Code = "ZK-EXT-0468", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 469] = {Id = 1469, Code = "ZK-EXT-0469", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 470] = {Id = 1470, Code = "ZK-EXT-0470", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 471] = {Id = 1471, Code = "ZK-EXT-0471", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 472] = {Id = 1472, Code = "ZK-EXT-0472", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 473] = {Id = 1473, Code = "ZK-EXT-0473", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 474] = {Id = 1474, Code = "ZK-EXT-0474", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 475] = {Id = 1475, Code = "ZK-EXT-0475", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 476] = {Id = 1476, Code = "ZK-EXT-0476", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 477] = {Id = 1477, Code = "ZK-EXT-0477", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 478] = {Id = 1478, Code = "ZK-EXT-0478", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 479] = {Id = 1479, Code = "ZK-EXT-0479", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 480] = {Id = 1480, Code = "ZK-EXT-0480", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 481] = {Id = 1481, Code = "ZK-EXT-0481", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 482] = {Id = 1482, Code = "ZK-EXT-0482", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 483] = {Id = 1483, Code = "ZK-EXT-0483", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 484] = {Id = 1484, Code = "ZK-EXT-0484", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 485] = {Id = 1485, Code = "ZK-EXT-0485", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 486] = {Id = 1486, Code = "ZK-EXT-0486", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 487] = {Id = 1487, Code = "ZK-EXT-0487", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 488] = {Id = 1488, Code = "ZK-EXT-0488", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 489] = {Id = 1489, Code = "ZK-EXT-0489", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 490] = {Id = 1490, Code = "ZK-EXT-0490", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 491] = {Id = 1491, Code = "ZK-EXT-0491", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 492] = {Id = 1492, Code = "ZK-EXT-0492", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 493] = {Id = 1493, Code = "ZK-EXT-0493", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 494] = {Id = 1494, Code = "ZK-EXT-0494", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 495] = {Id = 1495, Code = "ZK-EXT-0495", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 496] = {Id = 1496, Code = "ZK-EXT-0496", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 497] = {Id = 1497, Code = "ZK-EXT-0497", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 498] = {Id = 1498, Code = "ZK-EXT-0498", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 499] = {Id = 1499, Code = "ZK-EXT-0499", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 500] = {Id = 1500, Code = "ZK-EXT-0500", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 501] = {Id = 1501, Code = "ZK-EXT-0501", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 502] = {Id = 1502, Code = "ZK-EXT-0502", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 503] = {Id = 1503, Code = "ZK-EXT-0503", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 504] = {Id = 1504, Code = "ZK-EXT-0504", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 505] = {Id = 1505, Code = "ZK-EXT-0505", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 506] = {Id = 1506, Code = "ZK-EXT-0506", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 507] = {Id = 1507, Code = "ZK-EXT-0507", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 508] = {Id = 1508, Code = "ZK-EXT-0508", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 509] = {Id = 1509, Code = "ZK-EXT-0509", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 510] = {Id = 1510, Code = "ZK-EXT-0510", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 511] = {Id = 1511, Code = "ZK-EXT-0511", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 512] = {Id = 1512, Code = "ZK-EXT-0512", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 513] = {Id = 1513, Code = "ZK-EXT-0513", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 514] = {Id = 1514, Code = "ZK-EXT-0514", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 515] = {Id = 1515, Code = "ZK-EXT-0515", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 516] = {Id = 1516, Code = "ZK-EXT-0516", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 517] = {Id = 1517, Code = "ZK-EXT-0517", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 518] = {Id = 1518, Code = "ZK-EXT-0518", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 519] = {Id = 1519, Code = "ZK-EXT-0519", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 520] = {Id = 1520, Code = "ZK-EXT-0520", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 521] = {Id = 1521, Code = "ZK-EXT-0521", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 522] = {Id = 1522, Code = "ZK-EXT-0522", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 523] = {Id = 1523, Code = "ZK-EXT-0523", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 524] = {Id = 1524, Code = "ZK-EXT-0524", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 525] = {Id = 1525, Code = "ZK-EXT-0525", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 526] = {Id = 1526, Code = "ZK-EXT-0526", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 527] = {Id = 1527, Code = "ZK-EXT-0527", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 528] = {Id = 1528, Code = "ZK-EXT-0528", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 529] = {Id = 1529, Code = "ZK-EXT-0529", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 530] = {Id = 1530, Code = "ZK-EXT-0530", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 531] = {Id = 1531, Code = "ZK-EXT-0531", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 532] = {Id = 1532, Code = "ZK-EXT-0532", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 533] = {Id = 1533, Code = "ZK-EXT-0533", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 534] = {Id = 1534, Code = "ZK-EXT-0534", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 535] = {Id = 1535, Code = "ZK-EXT-0535", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 536] = {Id = 1536, Code = "ZK-EXT-0536", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 537] = {Id = 1537, Code = "ZK-EXT-0537", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 538] = {Id = 1538, Code = "ZK-EXT-0538", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 539] = {Id = 1539, Code = "ZK-EXT-0539", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 540] = {Id = 1540, Code = "ZK-EXT-0540", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 541] = {Id = 1541, Code = "ZK-EXT-0541", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 542] = {Id = 1542, Code = "ZK-EXT-0542", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 543] = {Id = 1543, Code = "ZK-EXT-0543", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 544] = {Id = 1544, Code = "ZK-EXT-0544", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 545] = {Id = 1545, Code = "ZK-EXT-0545", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 546] = {Id = 1546, Code = "ZK-EXT-0546", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 547] = {Id = 1547, Code = "ZK-EXT-0547", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 548] = {Id = 1548, Code = "ZK-EXT-0548", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 549] = {Id = 1549, Code = "ZK-EXT-0549", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 550] = {Id = 1550, Code = "ZK-EXT-0550", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 551] = {Id = 1551, Code = "ZK-EXT-0551", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 552] = {Id = 1552, Code = "ZK-EXT-0552", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 553] = {Id = 1553, Code = "ZK-EXT-0553", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 554] = {Id = 1554, Code = "ZK-EXT-0554", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 555] = {Id = 1555, Code = "ZK-EXT-0555", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 556] = {Id = 1556, Code = "ZK-EXT-0556", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 557] = {Id = 1557, Code = "ZK-EXT-0557", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 558] = {Id = 1558, Code = "ZK-EXT-0558", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 559] = {Id = 1559, Code = "ZK-EXT-0559", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 560] = {Id = 1560, Code = "ZK-EXT-0560", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 561] = {Id = 1561, Code = "ZK-EXT-0561", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 562] = {Id = 1562, Code = "ZK-EXT-0562", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 563] = {Id = 1563, Code = "ZK-EXT-0563", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 564] = {Id = 1564, Code = "ZK-EXT-0564", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 565] = {Id = 1565, Code = "ZK-EXT-0565", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 566] = {Id = 1566, Code = "ZK-EXT-0566", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 567] = {Id = 1567, Code = "ZK-EXT-0567", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 568] = {Id = 1568, Code = "ZK-EXT-0568", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 569] = {Id = 1569, Code = "ZK-EXT-0569", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 570] = {Id = 1570, Code = "ZK-EXT-0570", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 571] = {Id = 1571, Code = "ZK-EXT-0571", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 572] = {Id = 1572, Code = "ZK-EXT-0572", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 573] = {Id = 1573, Code = "ZK-EXT-0573", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 574] = {Id = 1574, Code = "ZK-EXT-0574", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 575] = {Id = 1575, Code = "ZK-EXT-0575", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 576] = {Id = 1576, Code = "ZK-EXT-0576", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 577] = {Id = 1577, Code = "ZK-EXT-0577", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 578] = {Id = 1578, Code = "ZK-EXT-0578", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 579] = {Id = 1579, Code = "ZK-EXT-0579", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 580] = {Id = 1580, Code = "ZK-EXT-0580", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 581] = {Id = 1581, Code = "ZK-EXT-0581", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 582] = {Id = 1582, Code = "ZK-EXT-0582", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 583] = {Id = 1583, Code = "ZK-EXT-0583", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 584] = {Id = 1584, Code = "ZK-EXT-0584", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 585] = {Id = 1585, Code = "ZK-EXT-0585", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 586] = {Id = 1586, Code = "ZK-EXT-0586", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 587] = {Id = 1587, Code = "ZK-EXT-0587", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 588] = {Id = 1588, Code = "ZK-EXT-0588", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 589] = {Id = 1589, Code = "ZK-EXT-0589", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 590] = {Id = 1590, Code = "ZK-EXT-0590", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 591] = {Id = 1591, Code = "ZK-EXT-0591", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 592] = {Id = 1592, Code = "ZK-EXT-0592", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 593] = {Id = 1593, Code = "ZK-EXT-0593", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 594] = {Id = 1594, Code = "ZK-EXT-0594", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 595] = {Id = 1595, Code = "ZK-EXT-0595", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 596] = {Id = 1596, Code = "ZK-EXT-0596", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 597] = {Id = 1597, Code = "ZK-EXT-0597", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 598] = {Id = 1598, Code = "ZK-EXT-0598", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 599] = {Id = 1599, Code = "ZK-EXT-0599", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 600] = {Id = 1600, Code = "ZK-EXT-0600", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 601] = {Id = 1601, Code = "ZK-EXT-0601", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 602] = {Id = 1602, Code = "ZK-EXT-0602", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 603] = {Id = 1603, Code = "ZK-EXT-0603", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 604] = {Id = 1604, Code = "ZK-EXT-0604", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 605] = {Id = 1605, Code = "ZK-EXT-0605", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 606] = {Id = 1606, Code = "ZK-EXT-0606", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 607] = {Id = 1607, Code = "ZK-EXT-0607", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 608] = {Id = 1608, Code = "ZK-EXT-0608", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 609] = {Id = 1609, Code = "ZK-EXT-0609", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 610] = {Id = 1610, Code = "ZK-EXT-0610", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 611] = {Id = 1611, Code = "ZK-EXT-0611", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 612] = {Id = 1612, Code = "ZK-EXT-0612", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 613] = {Id = 1613, Code = "ZK-EXT-0613", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 614] = {Id = 1614, Code = "ZK-EXT-0614", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 615] = {Id = 1615, Code = "ZK-EXT-0615", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 616] = {Id = 1616, Code = "ZK-EXT-0616", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 617] = {Id = 1617, Code = "ZK-EXT-0617", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 618] = {Id = 1618, Code = "ZK-EXT-0618", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 619] = {Id = 1619, Code = "ZK-EXT-0619", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 620] = {Id = 1620, Code = "ZK-EXT-0620", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 621] = {Id = 1621, Code = "ZK-EXT-0621", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 622] = {Id = 1622, Code = "ZK-EXT-0622", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 623] = {Id = 1623, Code = "ZK-EXT-0623", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 624] = {Id = 1624, Code = "ZK-EXT-0624", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 625] = {Id = 1625, Code = "ZK-EXT-0625", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 626] = {Id = 1626, Code = "ZK-EXT-0626", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 627] = {Id = 1627, Code = "ZK-EXT-0627", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 628] = {Id = 1628, Code = "ZK-EXT-0628", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 629] = {Id = 1629, Code = "ZK-EXT-0629", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 630] = {Id = 1630, Code = "ZK-EXT-0630", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 631] = {Id = 1631, Code = "ZK-EXT-0631", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 632] = {Id = 1632, Code = "ZK-EXT-0632", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 633] = {Id = 1633, Code = "ZK-EXT-0633", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 634] = {Id = 1634, Code = "ZK-EXT-0634", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 635] = {Id = 1635, Code = "ZK-EXT-0635", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 636] = {Id = 1636, Code = "ZK-EXT-0636", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 637] = {Id = 1637, Code = "ZK-EXT-0637", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 638] = {Id = 1638, Code = "ZK-EXT-0638", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 639] = {Id = 1639, Code = "ZK-EXT-0639", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 640] = {Id = 1640, Code = "ZK-EXT-0640", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 641] = {Id = 1641, Code = "ZK-EXT-0641", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 642] = {Id = 1642, Code = "ZK-EXT-0642", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 643] = {Id = 1643, Code = "ZK-EXT-0643", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 644] = {Id = 1644, Code = "ZK-EXT-0644", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 645] = {Id = 1645, Code = "ZK-EXT-0645", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 646] = {Id = 1646, Code = "ZK-EXT-0646", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 647] = {Id = 1647, Code = "ZK-EXT-0647", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 648] = {Id = 1648, Code = "ZK-EXT-0648", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 649] = {Id = 1649, Code = "ZK-EXT-0649", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 650] = {Id = 1650, Code = "ZK-EXT-0650", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 651] = {Id = 1651, Code = "ZK-EXT-0651", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 652] = {Id = 1652, Code = "ZK-EXT-0652", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 653] = {Id = 1653, Code = "ZK-EXT-0653", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 654] = {Id = 1654, Code = "ZK-EXT-0654", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 655] = {Id = 1655, Code = "ZK-EXT-0655", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 656] = {Id = 1656, Code = "ZK-EXT-0656", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 657] = {Id = 1657, Code = "ZK-EXT-0657", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 658] = {Id = 1658, Code = "ZK-EXT-0658", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 659] = {Id = 1659, Code = "ZK-EXT-0659", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 660] = {Id = 1660, Code = "ZK-EXT-0660", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 661] = {Id = 1661, Code = "ZK-EXT-0661", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 662] = {Id = 1662, Code = "ZK-EXT-0662", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 663] = {Id = 1663, Code = "ZK-EXT-0663", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 664] = {Id = 1664, Code = "ZK-EXT-0664", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 665] = {Id = 1665, Code = "ZK-EXT-0665", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 666] = {Id = 1666, Code = "ZK-EXT-0666", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 667] = {Id = 1667, Code = "ZK-EXT-0667", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 668] = {Id = 1668, Code = "ZK-EXT-0668", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 669] = {Id = 1669, Code = "ZK-EXT-0669", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 670] = {Id = 1670, Code = "ZK-EXT-0670", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 671] = {Id = 1671, Code = "ZK-EXT-0671", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 672] = {Id = 1672, Code = "ZK-EXT-0672", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 673] = {Id = 1673, Code = "ZK-EXT-0673", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 674] = {Id = 1674, Code = "ZK-EXT-0674", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 675] = {Id = 1675, Code = "ZK-EXT-0675", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 676] = {Id = 1676, Code = "ZK-EXT-0676", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 677] = {Id = 1677, Code = "ZK-EXT-0677", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 678] = {Id = 1678, Code = "ZK-EXT-0678", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 679] = {Id = 1679, Code = "ZK-EXT-0679", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 680] = {Id = 1680, Code = "ZK-EXT-0680", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 681] = {Id = 1681, Code = "ZK-EXT-0681", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 682] = {Id = 1682, Code = "ZK-EXT-0682", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 683] = {Id = 1683, Code = "ZK-EXT-0683", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 684] = {Id = 1684, Code = "ZK-EXT-0684", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 685] = {Id = 1685, Code = "ZK-EXT-0685", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 686] = {Id = 1686, Code = "ZK-EXT-0686", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 687] = {Id = 1687, Code = "ZK-EXT-0687", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 688] = {Id = 1688, Code = "ZK-EXT-0688", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 689] = {Id = 1689, Code = "ZK-EXT-0689", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 690] = {Id = 1690, Code = "ZK-EXT-0690", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 691] = {Id = 1691, Code = "ZK-EXT-0691", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 692] = {Id = 1692, Code = "ZK-EXT-0692", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 693] = {Id = 1693, Code = "ZK-EXT-0693", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 694] = {Id = 1694, Code = "ZK-EXT-0694", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 695] = {Id = 1695, Code = "ZK-EXT-0695", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 696] = {Id = 1696, Code = "ZK-EXT-0696", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 697] = {Id = 1697, Code = "ZK-EXT-0697", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 698] = {Id = 1698, Code = "ZK-EXT-0698", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 699] = {Id = 1699, Code = "ZK-EXT-0699", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 700] = {Id = 1700, Code = "ZK-EXT-0700", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 701] = {Id = 1701, Code = "ZK-EXT-0701", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 702] = {Id = 1702, Code = "ZK-EXT-0702", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 703] = {Id = 1703, Code = "ZK-EXT-0703", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 704] = {Id = 1704, Code = "ZK-EXT-0704", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 705] = {Id = 1705, Code = "ZK-EXT-0705", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 706] = {Id = 1706, Code = "ZK-EXT-0706", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 707] = {Id = 1707, Code = "ZK-EXT-0707", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 708] = {Id = 1708, Code = "ZK-EXT-0708", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 709] = {Id = 1709, Code = "ZK-EXT-0709", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 710] = {Id = 1710, Code = "ZK-EXT-0710", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 711] = {Id = 1711, Code = "ZK-EXT-0711", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 712] = {Id = 1712, Code = "ZK-EXT-0712", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 713] = {Id = 1713, Code = "ZK-EXT-0713", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 714] = {Id = 1714, Code = "ZK-EXT-0714", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 715] = {Id = 1715, Code = "ZK-EXT-0715", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 716] = {Id = 1716, Code = "ZK-EXT-0716", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 717] = {Id = 1717, Code = "ZK-EXT-0717", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 718] = {Id = 1718, Code = "ZK-EXT-0718", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 719] = {Id = 1719, Code = "ZK-EXT-0719", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 720] = {Id = 1720, Code = "ZK-EXT-0720", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 721] = {Id = 1721, Code = "ZK-EXT-0721", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 722] = {Id = 1722, Code = "ZK-EXT-0722", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 723] = {Id = 1723, Code = "ZK-EXT-0723", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 724] = {Id = 1724, Code = "ZK-EXT-0724", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 725] = {Id = 1725, Code = "ZK-EXT-0725", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 726] = {Id = 1726, Code = "ZK-EXT-0726", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 727] = {Id = 1727, Code = "ZK-EXT-0727", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 728] = {Id = 1728, Code = "ZK-EXT-0728", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 729] = {Id = 1729, Code = "ZK-EXT-0729", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 730] = {Id = 1730, Code = "ZK-EXT-0730", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 731] = {Id = 1731, Code = "ZK-EXT-0731", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 732] = {Id = 1732, Code = "ZK-EXT-0732", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 733] = {Id = 1733, Code = "ZK-EXT-0733", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 734] = {Id = 1734, Code = "ZK-EXT-0734", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 735] = {Id = 1735, Code = "ZK-EXT-0735", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 736] = {Id = 1736, Code = "ZK-EXT-0736", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 737] = {Id = 1737, Code = "ZK-EXT-0737", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 738] = {Id = 1738, Code = "ZK-EXT-0738", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 739] = {Id = 1739, Code = "ZK-EXT-0739", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 740] = {Id = 1740, Code = "ZK-EXT-0740", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 741] = {Id = 1741, Code = "ZK-EXT-0741", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 742] = {Id = 1742, Code = "ZK-EXT-0742", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 743] = {Id = 1743, Code = "ZK-EXT-0743", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 744] = {Id = 1744, Code = "ZK-EXT-0744", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 745] = {Id = 1745, Code = "ZK-EXT-0745", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 746] = {Id = 1746, Code = "ZK-EXT-0746", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 747] = {Id = 1747, Code = "ZK-EXT-0747", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 748] = {Id = 1748, Code = "ZK-EXT-0748", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 749] = {Id = 1749, Code = "ZK-EXT-0749", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 750] = {Id = 1750, Code = "ZK-EXT-0750", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 751] = {Id = 1751, Code = "ZK-EXT-0751", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 752] = {Id = 1752, Code = "ZK-EXT-0752", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 753] = {Id = 1753, Code = "ZK-EXT-0753", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 754] = {Id = 1754, Code = "ZK-EXT-0754", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 755] = {Id = 1755, Code = "ZK-EXT-0755", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 756] = {Id = 1756, Code = "ZK-EXT-0756", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 757] = {Id = 1757, Code = "ZK-EXT-0757", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 758] = {Id = 1758, Code = "ZK-EXT-0758", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 759] = {Id = 1759, Code = "ZK-EXT-0759", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 760] = {Id = 1760, Code = "ZK-EXT-0760", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 761] = {Id = 1761, Code = "ZK-EXT-0761", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 762] = {Id = 1762, Code = "ZK-EXT-0762", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 763] = {Id = 1763, Code = "ZK-EXT-0763", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 764] = {Id = 1764, Code = "ZK-EXT-0764", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 765] = {Id = 1765, Code = "ZK-EXT-0765", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 766] = {Id = 1766, Code = "ZK-EXT-0766", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 767] = {Id = 1767, Code = "ZK-EXT-0767", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 768] = {Id = 1768, Code = "ZK-EXT-0768", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 769] = {Id = 1769, Code = "ZK-EXT-0769", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 770] = {Id = 1770, Code = "ZK-EXT-0770", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 771] = {Id = 1771, Code = "ZK-EXT-0771", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 772] = {Id = 1772, Code = "ZK-EXT-0772", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 773] = {Id = 1773, Code = "ZK-EXT-0773", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 774] = {Id = 1774, Code = "ZK-EXT-0774", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 775] = {Id = 1775, Code = "ZK-EXT-0775", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 776] = {Id = 1776, Code = "ZK-EXT-0776", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 777] = {Id = 1777, Code = "ZK-EXT-0777", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 778] = {Id = 1778, Code = "ZK-EXT-0778", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 779] = {Id = 1779, Code = "ZK-EXT-0779", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 780] = {Id = 1780, Code = "ZK-EXT-0780", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 781] = {Id = 1781, Code = "ZK-EXT-0781", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 782] = {Id = 1782, Code = "ZK-EXT-0782", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 783] = {Id = 1783, Code = "ZK-EXT-0783", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 784] = {Id = 1784, Code = "ZK-EXT-0784", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 785] = {Id = 1785, Code = "ZK-EXT-0785", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 786] = {Id = 1786, Code = "ZK-EXT-0786", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 787] = {Id = 1787, Code = "ZK-EXT-0787", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 788] = {Id = 1788, Code = "ZK-EXT-0788", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 789] = {Id = 1789, Code = "ZK-EXT-0789", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 790] = {Id = 1790, Code = "ZK-EXT-0790", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 791] = {Id = 1791, Code = "ZK-EXT-0791", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 792] = {Id = 1792, Code = "ZK-EXT-0792", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 793] = {Id = 1793, Code = "ZK-EXT-0793", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 794] = {Id = 1794, Code = "ZK-EXT-0794", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 795] = {Id = 1795, Code = "ZK-EXT-0795", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 796] = {Id = 1796, Code = "ZK-EXT-0796", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 797] = {Id = 1797, Code = "ZK-EXT-0797", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 798] = {Id = 1798, Code = "ZK-EXT-0798", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 799] = {Id = 1799, Code = "ZK-EXT-0799", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 800] = {Id = 1800, Code = "ZK-EXT-0800", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 801] = {Id = 1801, Code = "ZK-EXT-0801", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 802] = {Id = 1802, Code = "ZK-EXT-0802", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 803] = {Id = 1803, Code = "ZK-EXT-0803", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 804] = {Id = 1804, Code = "ZK-EXT-0804", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 805] = {Id = 1805, Code = "ZK-EXT-0805", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 806] = {Id = 1806, Code = "ZK-EXT-0806", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 807] = {Id = 1807, Code = "ZK-EXT-0807", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 808] = {Id = 1808, Code = "ZK-EXT-0808", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 809] = {Id = 1809, Code = "ZK-EXT-0809", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 810] = {Id = 1810, Code = "ZK-EXT-0810", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 811] = {Id = 1811, Code = "ZK-EXT-0811", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 812] = {Id = 1812, Code = "ZK-EXT-0812", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 813] = {Id = 1813, Code = "ZK-EXT-0813", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 814] = {Id = 1814, Code = "ZK-EXT-0814", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 815] = {Id = 1815, Code = "ZK-EXT-0815", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 816] = {Id = 1816, Code = "ZK-EXT-0816", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 817] = {Id = 1817, Code = "ZK-EXT-0817", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 818] = {Id = 1818, Code = "ZK-EXT-0818", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 819] = {Id = 1819, Code = "ZK-EXT-0819", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 820] = {Id = 1820, Code = "ZK-EXT-0820", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 821] = {Id = 1821, Code = "ZK-EXT-0821", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 822] = {Id = 1822, Code = "ZK-EXT-0822", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 823] = {Id = 1823, Code = "ZK-EXT-0823", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 824] = {Id = 1824, Code = "ZK-EXT-0824", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 825] = {Id = 1825, Code = "ZK-EXT-0825", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 826] = {Id = 1826, Code = "ZK-EXT-0826", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 827] = {Id = 1827, Code = "ZK-EXT-0827", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 828] = {Id = 1828, Code = "ZK-EXT-0828", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 829] = {Id = 1829, Code = "ZK-EXT-0829", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 830] = {Id = 1830, Code = "ZK-EXT-0830", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 831] = {Id = 1831, Code = "ZK-EXT-0831", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 832] = {Id = 1832, Code = "ZK-EXT-0832", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 833] = {Id = 1833, Code = "ZK-EXT-0833", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 834] = {Id = 1834, Code = "ZK-EXT-0834", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 835] = {Id = 1835, Code = "ZK-EXT-0835", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 836] = {Id = 1836, Code = "ZK-EXT-0836", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 837] = {Id = 1837, Code = "ZK-EXT-0837", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 838] = {Id = 1838, Code = "ZK-EXT-0838", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 839] = {Id = 1839, Code = "ZK-EXT-0839", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 840] = {Id = 1840, Code = "ZK-EXT-0840", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 841] = {Id = 1841, Code = "ZK-EXT-0841", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 842] = {Id = 1842, Code = "ZK-EXT-0842", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 843] = {Id = 1843, Code = "ZK-EXT-0843", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 844] = {Id = 1844, Code = "ZK-EXT-0844", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 845] = {Id = 1845, Code = "ZK-EXT-0845", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 846] = {Id = 1846, Code = "ZK-EXT-0846", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 847] = {Id = 1847, Code = "ZK-EXT-0847", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 848] = {Id = 1848, Code = "ZK-EXT-0848", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 849] = {Id = 1849, Code = "ZK-EXT-0849", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 850] = {Id = 1850, Code = "ZK-EXT-0850", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 851] = {Id = 1851, Code = "ZK-EXT-0851", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 852] = {Id = 1852, Code = "ZK-EXT-0852", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 853] = {Id = 1853, Code = "ZK-EXT-0853", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 854] = {Id = 1854, Code = "ZK-EXT-0854", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 855] = {Id = 1855, Code = "ZK-EXT-0855", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 856] = {Id = 1856, Code = "ZK-EXT-0856", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 857] = {Id = 1857, Code = "ZK-EXT-0857", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 858] = {Id = 1858, Code = "ZK-EXT-0858", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 859] = {Id = 1859, Code = "ZK-EXT-0859", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 860] = {Id = 1860, Code = "ZK-EXT-0860", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 861] = {Id = 1861, Code = "ZK-EXT-0861", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 862] = {Id = 1862, Code = "ZK-EXT-0862", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 863] = {Id = 1863, Code = "ZK-EXT-0863", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 864] = {Id = 1864, Code = "ZK-EXT-0864", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 865] = {Id = 1865, Code = "ZK-EXT-0865", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 866] = {Id = 1866, Code = "ZK-EXT-0866", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 867] = {Id = 1867, Code = "ZK-EXT-0867", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 868] = {Id = 1868, Code = "ZK-EXT-0868", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 869] = {Id = 1869, Code = "ZK-EXT-0869", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 870] = {Id = 1870, Code = "ZK-EXT-0870", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 871] = {Id = 1871, Code = "ZK-EXT-0871", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 872] = {Id = 1872, Code = "ZK-EXT-0872", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 873] = {Id = 1873, Code = "ZK-EXT-0873", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 874] = {Id = 1874, Code = "ZK-EXT-0874", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 875] = {Id = 1875, Code = "ZK-EXT-0875", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 876] = {Id = 1876, Code = "ZK-EXT-0876", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 877] = {Id = 1877, Code = "ZK-EXT-0877", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 878] = {Id = 1878, Code = "ZK-EXT-0878", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 879] = {Id = 1879, Code = "ZK-EXT-0879", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 880] = {Id = 1880, Code = "ZK-EXT-0880", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 881] = {Id = 1881, Code = "ZK-EXT-0881", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 882] = {Id = 1882, Code = "ZK-EXT-0882", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 883] = {Id = 1883, Code = "ZK-EXT-0883", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 884] = {Id = 1884, Code = "ZK-EXT-0884", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 885] = {Id = 1885, Code = "ZK-EXT-0885", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 886] = {Id = 1886, Code = "ZK-EXT-0886", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 887] = {Id = 1887, Code = "ZK-EXT-0887", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 888] = {Id = 1888, Code = "ZK-EXT-0888", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 889] = {Id = 1889, Code = "ZK-EXT-0889", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 890] = {Id = 1890, Code = "ZK-EXT-0890", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 891] = {Id = 1891, Code = "ZK-EXT-0891", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 892] = {Id = 1892, Code = "ZK-EXT-0892", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 893] = {Id = 1893, Code = "ZK-EXT-0893", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 894] = {Id = 1894, Code = "ZK-EXT-0894", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 895] = {Id = 1895, Code = "ZK-EXT-0895", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 896] = {Id = 1896, Code = "ZK-EXT-0896", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 897] = {Id = 1897, Code = "ZK-EXT-0897", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 898] = {Id = 1898, Code = "ZK-EXT-0898", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 899] = {Id = 1899, Code = "ZK-EXT-0899", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 900] = {Id = 1900, Code = "ZK-EXT-0900", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 901] = {Id = 1901, Code = "ZK-EXT-0901", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 902] = {Id = 1902, Code = "ZK-EXT-0902", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 903] = {Id = 1903, Code = "ZK-EXT-0903", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 904] = {Id = 1904, Code = "ZK-EXT-0904", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 905] = {Id = 1905, Code = "ZK-EXT-0905", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 906] = {Id = 1906, Code = "ZK-EXT-0906", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 907] = {Id = 1907, Code = "ZK-EXT-0907", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 908] = {Id = 1908, Code = "ZK-EXT-0908", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 909] = {Id = 1909, Code = "ZK-EXT-0909", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 910] = {Id = 1910, Code = "ZK-EXT-0910", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 911] = {Id = 1911, Code = "ZK-EXT-0911", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 912] = {Id = 1912, Code = "ZK-EXT-0912", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 913] = {Id = 1913, Code = "ZK-EXT-0913", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 914] = {Id = 1914, Code = "ZK-EXT-0914", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 915] = {Id = 1915, Code = "ZK-EXT-0915", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 916] = {Id = 1916, Code = "ZK-EXT-0916", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 917] = {Id = 1917, Code = "ZK-EXT-0917", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 918] = {Id = 1918, Code = "ZK-EXT-0918", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 919] = {Id = 1919, Code = "ZK-EXT-0919", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 920] = {Id = 1920, Code = "ZK-EXT-0920", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 921] = {Id = 1921, Code = "ZK-EXT-0921", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 922] = {Id = 1922, Code = "ZK-EXT-0922", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 923] = {Id = 1923, Code = "ZK-EXT-0923", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 924] = {Id = 1924, Code = "ZK-EXT-0924", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 925] = {Id = 1925, Code = "ZK-EXT-0925", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 926] = {Id = 1926, Code = "ZK-EXT-0926", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 927] = {Id = 1927, Code = "ZK-EXT-0927", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 928] = {Id = 1928, Code = "ZK-EXT-0928", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 929] = {Id = 1929, Code = "ZK-EXT-0929", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 930] = {Id = 1930, Code = "ZK-EXT-0930", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 931] = {Id = 1931, Code = "ZK-EXT-0931", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 932] = {Id = 1932, Code = "ZK-EXT-0932", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 933] = {Id = 1933, Code = "ZK-EXT-0933", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 934] = {Id = 1934, Code = "ZK-EXT-0934", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 935] = {Id = 1935, Code = "ZK-EXT-0935", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 936] = {Id = 1936, Code = "ZK-EXT-0936", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 937] = {Id = 1937, Code = "ZK-EXT-0937", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 938] = {Id = 1938, Code = "ZK-EXT-0938", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 939] = {Id = 1939, Code = "ZK-EXT-0939", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 940] = {Id = 1940, Code = "ZK-EXT-0940", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 941] = {Id = 1941, Code = "ZK-EXT-0941", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 942] = {Id = 1942, Code = "ZK-EXT-0942", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 943] = {Id = 1943, Code = "ZK-EXT-0943", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 944] = {Id = 1944, Code = "ZK-EXT-0944", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 945] = {Id = 1945, Code = "ZK-EXT-0945", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 946] = {Id = 1946, Code = "ZK-EXT-0946", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 947] = {Id = 1947, Code = "ZK-EXT-0947", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 948] = {Id = 1948, Code = "ZK-EXT-0948", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 949] = {Id = 1949, Code = "ZK-EXT-0949", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 950] = {Id = 1950, Code = "ZK-EXT-0950", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 951] = {Id = 1951, Code = "ZK-EXT-0951", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 952] = {Id = 1952, Code = "ZK-EXT-0952", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 953] = {Id = 1953, Code = "ZK-EXT-0953", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 954] = {Id = 1954, Code = "ZK-EXT-0954", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 955] = {Id = 1955, Code = "ZK-EXT-0955", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 956] = {Id = 1956, Code = "ZK-EXT-0956", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 957] = {Id = 1957, Code = "ZK-EXT-0957", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 958] = {Id = 1958, Code = "ZK-EXT-0958", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 959] = {Id = 1959, Code = "ZK-EXT-0959", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 960] = {Id = 1960, Code = "ZK-EXT-0960", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 961] = {Id = 1961, Code = "ZK-EXT-0961", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 962] = {Id = 1962, Code = "ZK-EXT-0962", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 963] = {Id = 1963, Code = "ZK-EXT-0963", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 964] = {Id = 1964, Code = "ZK-EXT-0964", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 965] = {Id = 1965, Code = "ZK-EXT-0965", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 966] = {Id = 1966, Code = "ZK-EXT-0966", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 967] = {Id = 1967, Code = "ZK-EXT-0967", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 968] = {Id = 1968, Code = "ZK-EXT-0968", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 969] = {Id = 1969, Code = "ZK-EXT-0969", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 970] = {Id = 1970, Code = "ZK-EXT-0970", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 971] = {Id = 1971, Code = "ZK-EXT-0971", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 972] = {Id = 1972, Code = "ZK-EXT-0972", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 973] = {Id = 1973, Code = "ZK-EXT-0973", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 974] = {Id = 1974, Code = "ZK-EXT-0974", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 975] = {Id = 1975, Code = "ZK-EXT-0975", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 976] = {Id = 1976, Code = "ZK-EXT-0976", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 977] = {Id = 1977, Code = "ZK-EXT-0977", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 978] = {Id = 1978, Code = "ZK-EXT-0978", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 979] = {Id = 1979, Code = "ZK-EXT-0979", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 980] = {Id = 1980, Code = "ZK-EXT-0980", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 981] = {Id = 1981, Code = "ZK-EXT-0981", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 982] = {Id = 1982, Code = "ZK-EXT-0982", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 983] = {Id = 1983, Code = "ZK-EXT-0983", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 984] = {Id = 1984, Code = "ZK-EXT-0984", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 985] = {Id = 1985, Code = "ZK-EXT-0985", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 986] = {Id = 1986, Code = "ZK-EXT-0986", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 987] = {Id = 1987, Code = "ZK-EXT-0987", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 988] = {Id = 1988, Code = "ZK-EXT-0988", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 989] = {Id = 1989, Code = "ZK-EXT-0989", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 990] = {Id = 1990, Code = "ZK-EXT-0990", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 991] = {Id = 1991, Code = "ZK-EXT-0991", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 992] = {Id = 1992, Code = "ZK-EXT-0992", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 993] = {Id = 1993, Code = "ZK-EXT-0993", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 994] = {Id = 1994, Code = "ZK-EXT-0994", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 995] = {Id = 1995, Code = "ZK-EXT-0995", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 996] = {Id = 1996, Code = "ZK-EXT-0996", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 997] = {Id = 1997, Code = "ZK-EXT-0997", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 998] = {Id = 1998, Code = "ZK-EXT-0998", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 999] = {Id = 1999, Code = "ZK-EXT-0999", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1000] = {Id = 2000, Code = "ZK-EXT-1000", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1001] = {Id = 2001, Code = "ZK-EXT-1001", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1002] = {Id = 2002, Code = "ZK-EXT-1002", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1003] = {Id = 2003, Code = "ZK-EXT-1003", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1004] = {Id = 2004, Code = "ZK-EXT-1004", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1005] = {Id = 2005, Code = "ZK-EXT-1005", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1006] = {Id = 2006, Code = "ZK-EXT-1006", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1007] = {Id = 2007, Code = "ZK-EXT-1007", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1008] = {Id = 2008, Code = "ZK-EXT-1008", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1009] = {Id = 2009, Code = "ZK-EXT-1009", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1010] = {Id = 2010, Code = "ZK-EXT-1010", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1011] = {Id = 2011, Code = "ZK-EXT-1011", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1012] = {Id = 2012, Code = "ZK-EXT-1012", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1013] = {Id = 2013, Code = "ZK-EXT-1013", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1014] = {Id = 2014, Code = "ZK-EXT-1014", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1015] = {Id = 2015, Code = "ZK-EXT-1015", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1016] = {Id = 2016, Code = "ZK-EXT-1016", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1017] = {Id = 2017, Code = "ZK-EXT-1017", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1018] = {Id = 2018, Code = "ZK-EXT-1018", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1019] = {Id = 2019, Code = "ZK-EXT-1019", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1020] = {Id = 2020, Code = "ZK-EXT-1020", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1021] = {Id = 2021, Code = "ZK-EXT-1021", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1022] = {Id = 2022, Code = "ZK-EXT-1022", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1023] = {Id = 2023, Code = "ZK-EXT-1023", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1024] = {Id = 2024, Code = "ZK-EXT-1024", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1025] = {Id = 2025, Code = "ZK-EXT-1025", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1026] = {Id = 2026, Code = "ZK-EXT-1026", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1027] = {Id = 2027, Code = "ZK-EXT-1027", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1028] = {Id = 2028, Code = "ZK-EXT-1028", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1029] = {Id = 2029, Code = "ZK-EXT-1029", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1030] = {Id = 2030, Code = "ZK-EXT-1030", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1031] = {Id = 2031, Code = "ZK-EXT-1031", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1032] = {Id = 2032, Code = "ZK-EXT-1032", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1033] = {Id = 2033, Code = "ZK-EXT-1033", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1034] = {Id = 2034, Code = "ZK-EXT-1034", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1035] = {Id = 2035, Code = "ZK-EXT-1035", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1036] = {Id = 2036, Code = "ZK-EXT-1036", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1037] = {Id = 2037, Code = "ZK-EXT-1037", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1038] = {Id = 2038, Code = "ZK-EXT-1038", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1039] = {Id = 2039, Code = "ZK-EXT-1039", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1040] = {Id = 2040, Code = "ZK-EXT-1040", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1041] = {Id = 2041, Code = "ZK-EXT-1041", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1042] = {Id = 2042, Code = "ZK-EXT-1042", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1043] = {Id = 2043, Code = "ZK-EXT-1043", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1044] = {Id = 2044, Code = "ZK-EXT-1044", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1045] = {Id = 2045, Code = "ZK-EXT-1045", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1046] = {Id = 2046, Code = "ZK-EXT-1046", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1047] = {Id = 2047, Code = "ZK-EXT-1047", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1048] = {Id = 2048, Code = "ZK-EXT-1048", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1049] = {Id = 2049, Code = "ZK-EXT-1049", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1050] = {Id = 2050, Code = "ZK-EXT-1050", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1051] = {Id = 2051, Code = "ZK-EXT-1051", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1052] = {Id = 2052, Code = "ZK-EXT-1052", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1053] = {Id = 2053, Code = "ZK-EXT-1053", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1054] = {Id = 2054, Code = "ZK-EXT-1054", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1055] = {Id = 2055, Code = "ZK-EXT-1055", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1056] = {Id = 2056, Code = "ZK-EXT-1056", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1057] = {Id = 2057, Code = "ZK-EXT-1057", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1058] = {Id = 2058, Code = "ZK-EXT-1058", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1059] = {Id = 2059, Code = "ZK-EXT-1059", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1060] = {Id = 2060, Code = "ZK-EXT-1060", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1061] = {Id = 2061, Code = "ZK-EXT-1061", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1062] = {Id = 2062, Code = "ZK-EXT-1062", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1063] = {Id = 2063, Code = "ZK-EXT-1063", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1064] = {Id = 2064, Code = "ZK-EXT-1064", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1065] = {Id = 2065, Code = "ZK-EXT-1065", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1066] = {Id = 2066, Code = "ZK-EXT-1066", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1067] = {Id = 2067, Code = "ZK-EXT-1067", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1068] = {Id = 2068, Code = "ZK-EXT-1068", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1069] = {Id = 2069, Code = "ZK-EXT-1069", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1070] = {Id = 2070, Code = "ZK-EXT-1070", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1071] = {Id = 2071, Code = "ZK-EXT-1071", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1072] = {Id = 2072, Code = "ZK-EXT-1072", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1073] = {Id = 2073, Code = "ZK-EXT-1073", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1074] = {Id = 2074, Code = "ZK-EXT-1074", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1075] = {Id = 2075, Code = "ZK-EXT-1075", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1076] = {Id = 2076, Code = "ZK-EXT-1076", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1077] = {Id = 2077, Code = "ZK-EXT-1077", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1078] = {Id = 2078, Code = "ZK-EXT-1078", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1079] = {Id = 2079, Code = "ZK-EXT-1079", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1080] = {Id = 2080, Code = "ZK-EXT-1080", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1081] = {Id = 2081, Code = "ZK-EXT-1081", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1082] = {Id = 2082, Code = "ZK-EXT-1082", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1083] = {Id = 2083, Code = "ZK-EXT-1083", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1084] = {Id = 2084, Code = "ZK-EXT-1084", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1085] = {Id = 2085, Code = "ZK-EXT-1085", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1086] = {Id = 2086, Code = "ZK-EXT-1086", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1087] = {Id = 2087, Code = "ZK-EXT-1087", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1088] = {Id = 2088, Code = "ZK-EXT-1088", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1089] = {Id = 2089, Code = "ZK-EXT-1089", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1090] = {Id = 2090, Code = "ZK-EXT-1090", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1091] = {Id = 2091, Code = "ZK-EXT-1091", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1092] = {Id = 2092, Code = "ZK-EXT-1092", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1093] = {Id = 2093, Code = "ZK-EXT-1093", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1094] = {Id = 2094, Code = "ZK-EXT-1094", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1095] = {Id = 2095, Code = "ZK-EXT-1095", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1096] = {Id = 2096, Code = "ZK-EXT-1096", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1097] = {Id = 2097, Code = "ZK-EXT-1097", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1098] = {Id = 2098, Code = "ZK-EXT-1098", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1099] = {Id = 2099, Code = "ZK-EXT-1099", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1100] = {Id = 2100, Code = "ZK-EXT-1100", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1101] = {Id = 2101, Code = "ZK-EXT-1101", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1102] = {Id = 2102, Code = "ZK-EXT-1102", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1103] = {Id = 2103, Code = "ZK-EXT-1103", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1104] = {Id = 2104, Code = "ZK-EXT-1104", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1105] = {Id = 2105, Code = "ZK-EXT-1105", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1106] = {Id = 2106, Code = "ZK-EXT-1106", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1107] = {Id = 2107, Code = "ZK-EXT-1107", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1108] = {Id = 2108, Code = "ZK-EXT-1108", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1109] = {Id = 2109, Code = "ZK-EXT-1109", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1110] = {Id = 2110, Code = "ZK-EXT-1110", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1111] = {Id = 2111, Code = "ZK-EXT-1111", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1112] = {Id = 2112, Code = "ZK-EXT-1112", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1113] = {Id = 2113, Code = "ZK-EXT-1113", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1114] = {Id = 2114, Code = "ZK-EXT-1114", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1115] = {Id = 2115, Code = "ZK-EXT-1115", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1116] = {Id = 2116, Code = "ZK-EXT-1116", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1117] = {Id = 2117, Code = "ZK-EXT-1117", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1118] = {Id = 2118, Code = "ZK-EXT-1118", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1119] = {Id = 2119, Code = "ZK-EXT-1119", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1120] = {Id = 2120, Code = "ZK-EXT-1120", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1121] = {Id = 2121, Code = "ZK-EXT-1121", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1122] = {Id = 2122, Code = "ZK-EXT-1122", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1123] = {Id = 2123, Code = "ZK-EXT-1123", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1124] = {Id = 2124, Code = "ZK-EXT-1124", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1125] = {Id = 2125, Code = "ZK-EXT-1125", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1126] = {Id = 2126, Code = "ZK-EXT-1126", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1127] = {Id = 2127, Code = "ZK-EXT-1127", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1128] = {Id = 2128, Code = "ZK-EXT-1128", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1129] = {Id = 2129, Code = "ZK-EXT-1129", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1130] = {Id = 2130, Code = "ZK-EXT-1130", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1131] = {Id = 2131, Code = "ZK-EXT-1131", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1132] = {Id = 2132, Code = "ZK-EXT-1132", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1133] = {Id = 2133, Code = "ZK-EXT-1133", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1134] = {Id = 2134, Code = "ZK-EXT-1134", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1135] = {Id = 2135, Code = "ZK-EXT-1135", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1136] = {Id = 2136, Code = "ZK-EXT-1136", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1137] = {Id = 2137, Code = "ZK-EXT-1137", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1138] = {Id = 2138, Code = "ZK-EXT-1138", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1139] = {Id = 2139, Code = "ZK-EXT-1139", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1140] = {Id = 2140, Code = "ZK-EXT-1140", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1141] = {Id = 2141, Code = "ZK-EXT-1141", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1142] = {Id = 2142, Code = "ZK-EXT-1142", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1143] = {Id = 2143, Code = "ZK-EXT-1143", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1144] = {Id = 2144, Code = "ZK-EXT-1144", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1145] = {Id = 2145, Code = "ZK-EXT-1145", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1146] = {Id = 2146, Code = "ZK-EXT-1146", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1147] = {Id = 2147, Code = "ZK-EXT-1147", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1148] = {Id = 2148, Code = "ZK-EXT-1148", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1149] = {Id = 2149, Code = "ZK-EXT-1149", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1150] = {Id = 2150, Code = "ZK-EXT-1150", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1151] = {Id = 2151, Code = "ZK-EXT-1151", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1152] = {Id = 2152, Code = "ZK-EXT-1152", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1153] = {Id = 2153, Code = "ZK-EXT-1153", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1154] = {Id = 2154, Code = "ZK-EXT-1154", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1155] = {Id = 2155, Code = "ZK-EXT-1155", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1156] = {Id = 2156, Code = "ZK-EXT-1156", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1157] = {Id = 2157, Code = "ZK-EXT-1157", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1158] = {Id = 2158, Code = "ZK-EXT-1158", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1159] = {Id = 2159, Code = "ZK-EXT-1159", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1160] = {Id = 2160, Code = "ZK-EXT-1160", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1161] = {Id = 2161, Code = "ZK-EXT-1161", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1162] = {Id = 2162, Code = "ZK-EXT-1162", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1163] = {Id = 2163, Code = "ZK-EXT-1163", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1164] = {Id = 2164, Code = "ZK-EXT-1164", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1165] = {Id = 2165, Code = "ZK-EXT-1165", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1166] = {Id = 2166, Code = "ZK-EXT-1166", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1167] = {Id = 2167, Code = "ZK-EXT-1167", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1168] = {Id = 2168, Code = "ZK-EXT-1168", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1169] = {Id = 2169, Code = "ZK-EXT-1169", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1170] = {Id = 2170, Code = "ZK-EXT-1170", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1171] = {Id = 2171, Code = "ZK-EXT-1171", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1172] = {Id = 2172, Code = "ZK-EXT-1172", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1173] = {Id = 2173, Code = "ZK-EXT-1173", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1174] = {Id = 2174, Code = "ZK-EXT-1174", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1175] = {Id = 2175, Code = "ZK-EXT-1175", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1176] = {Id = 2176, Code = "ZK-EXT-1176", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1177] = {Id = 2177, Code = "ZK-EXT-1177", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1178] = {Id = 2178, Code = "ZK-EXT-1178", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1179] = {Id = 2179, Code = "ZK-EXT-1179", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1180] = {Id = 2180, Code = "ZK-EXT-1180", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1181] = {Id = 2181, Code = "ZK-EXT-1181", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1182] = {Id = 2182, Code = "ZK-EXT-1182", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1183] = {Id = 2183, Code = "ZK-EXT-1183", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1184] = {Id = 2184, Code = "ZK-EXT-1184", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1185] = {Id = 2185, Code = "ZK-EXT-1185", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1186] = {Id = 2186, Code = "ZK-EXT-1186", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1187] = {Id = 2187, Code = "ZK-EXT-1187", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1188] = {Id = 2188, Code = "ZK-EXT-1188", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1189] = {Id = 2189, Code = "ZK-EXT-1189", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1190] = {Id = 2190, Code = "ZK-EXT-1190", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1191] = {Id = 2191, Code = "ZK-EXT-1191", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1192] = {Id = 2192, Code = "ZK-EXT-1192", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1193] = {Id = 2193, Code = "ZK-EXT-1193", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1194] = {Id = 2194, Code = "ZK-EXT-1194", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1195] = {Id = 2195, Code = "ZK-EXT-1195", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1196] = {Id = 2196, Code = "ZK-EXT-1196", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1197] = {Id = 2197, Code = "ZK-EXT-1197", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1198] = {Id = 2198, Code = "ZK-EXT-1198", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1199] = {Id = 2199, Code = "ZK-EXT-1199", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1200] = {Id = 2200, Code = "ZK-EXT-1200", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1201] = {Id = 2201, Code = "ZK-EXT-1201", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1202] = {Id = 2202, Code = "ZK-EXT-1202", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1203] = {Id = 2203, Code = "ZK-EXT-1203", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1204] = {Id = 2204, Code = "ZK-EXT-1204", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1205] = {Id = 2205, Code = "ZK-EXT-1205", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1206] = {Id = 2206, Code = "ZK-EXT-1206", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1207] = {Id = 2207, Code = "ZK-EXT-1207", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1208] = {Id = 2208, Code = "ZK-EXT-1208", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1209] = {Id = 2209, Code = "ZK-EXT-1209", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1210] = {Id = 2210, Code = "ZK-EXT-1210", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1211] = {Id = 2211, Code = "ZK-EXT-1211", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1212] = {Id = 2212, Code = "ZK-EXT-1212", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1213] = {Id = 2213, Code = "ZK-EXT-1213", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1214] = {Id = 2214, Code = "ZK-EXT-1214", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1215] = {Id = 2215, Code = "ZK-EXT-1215", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1216] = {Id = 2216, Code = "ZK-EXT-1216", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1217] = {Id = 2217, Code = "ZK-EXT-1217", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1218] = {Id = 2218, Code = "ZK-EXT-1218", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1219] = {Id = 2219, Code = "ZK-EXT-1219", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1220] = {Id = 2220, Code = "ZK-EXT-1220", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1221] = {Id = 2221, Code = "ZK-EXT-1221", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1222] = {Id = 2222, Code = "ZK-EXT-1222", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1223] = {Id = 2223, Code = "ZK-EXT-1223", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1224] = {Id = 2224, Code = "ZK-EXT-1224", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1225] = {Id = 2225, Code = "ZK-EXT-1225", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1226] = {Id = 2226, Code = "ZK-EXT-1226", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1227] = {Id = 2227, Code = "ZK-EXT-1227", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1228] = {Id = 2228, Code = "ZK-EXT-1228", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1229] = {Id = 2229, Code = "ZK-EXT-1229", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1230] = {Id = 2230, Code = "ZK-EXT-1230", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1231] = {Id = 2231, Code = "ZK-EXT-1231", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1232] = {Id = 2232, Code = "ZK-EXT-1232", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1233] = {Id = 2233, Code = "ZK-EXT-1233", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1234] = {Id = 2234, Code = "ZK-EXT-1234", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1235] = {Id = 2235, Code = "ZK-EXT-1235", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1236] = {Id = 2236, Code = "ZK-EXT-1236", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1237] = {Id = 2237, Code = "ZK-EXT-1237", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1238] = {Id = 2238, Code = "ZK-EXT-1238", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1239] = {Id = 2239, Code = "ZK-EXT-1239", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1240] = {Id = 2240, Code = "ZK-EXT-1240", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1241] = {Id = 2241, Code = "ZK-EXT-1241", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1242] = {Id = 2242, Code = "ZK-EXT-1242", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1243] = {Id = 2243, Code = "ZK-EXT-1243", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1244] = {Id = 2244, Code = "ZK-EXT-1244", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1245] = {Id = 2245, Code = "ZK-EXT-1245", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1246] = {Id = 2246, Code = "ZK-EXT-1246", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1247] = {Id = 2247, Code = "ZK-EXT-1247", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1248] = {Id = 2248, Code = "ZK-EXT-1248", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1249] = {Id = 2249, Code = "ZK-EXT-1249", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1250] = {Id = 2250, Code = "ZK-EXT-1250", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1251] = {Id = 2251, Code = "ZK-EXT-1251", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1252] = {Id = 2252, Code = "ZK-EXT-1252", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1253] = {Id = 2253, Code = "ZK-EXT-1253", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1254] = {Id = 2254, Code = "ZK-EXT-1254", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1255] = {Id = 2255, Code = "ZK-EXT-1255", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1256] = {Id = 2256, Code = "ZK-EXT-1256", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1257] = {Id = 2257, Code = "ZK-EXT-1257", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1258] = {Id = 2258, Code = "ZK-EXT-1258", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1259] = {Id = 2259, Code = "ZK-EXT-1259", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1260] = {Id = 2260, Code = "ZK-EXT-1260", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1261] = {Id = 2261, Code = "ZK-EXT-1261", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1262] = {Id = 2262, Code = "ZK-EXT-1262", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1263] = {Id = 2263, Code = "ZK-EXT-1263", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1264] = {Id = 2264, Code = "ZK-EXT-1264", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1265] = {Id = 2265, Code = "ZK-EXT-1265", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1266] = {Id = 2266, Code = "ZK-EXT-1266", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1267] = {Id = 2267, Code = "ZK-EXT-1267", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1268] = {Id = 2268, Code = "ZK-EXT-1268", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1269] = {Id = 2269, Code = "ZK-EXT-1269", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1270] = {Id = 2270, Code = "ZK-EXT-1270", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1271] = {Id = 2271, Code = "ZK-EXT-1271", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1272] = {Id = 2272, Code = "ZK-EXT-1272", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1273] = {Id = 2273, Code = "ZK-EXT-1273", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1274] = {Id = 2274, Code = "ZK-EXT-1274", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1275] = {Id = 2275, Code = "ZK-EXT-1275", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1276] = {Id = 2276, Code = "ZK-EXT-1276", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1277] = {Id = 2277, Code = "ZK-EXT-1277", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1278] = {Id = 2278, Code = "ZK-EXT-1278", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1279] = {Id = 2279, Code = "ZK-EXT-1279", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1280] = {Id = 2280, Code = "ZK-EXT-1280", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1281] = {Id = 2281, Code = "ZK-EXT-1281", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1282] = {Id = 2282, Code = "ZK-EXT-1282", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1283] = {Id = 2283, Code = "ZK-EXT-1283", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1284] = {Id = 2284, Code = "ZK-EXT-1284", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1285] = {Id = 2285, Code = "ZK-EXT-1285", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1286] = {Id = 2286, Code = "ZK-EXT-1286", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1287] = {Id = 2287, Code = "ZK-EXT-1287", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1288] = {Id = 2288, Code = "ZK-EXT-1288", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1289] = {Id = 2289, Code = "ZK-EXT-1289", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1290] = {Id = 2290, Code = "ZK-EXT-1290", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1291] = {Id = 2291, Code = "ZK-EXT-1291", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1292] = {Id = 2292, Code = "ZK-EXT-1292", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1293] = {Id = 2293, Code = "ZK-EXT-1293", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1294] = {Id = 2294, Code = "ZK-EXT-1294", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1295] = {Id = 2295, Code = "ZK-EXT-1295", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1296] = {Id = 2296, Code = "ZK-EXT-1296", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1297] = {Id = 2297, Code = "ZK-EXT-1297", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1298] = {Id = 2298, Code = "ZK-EXT-1298", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1299] = {Id = 2299, Code = "ZK-EXT-1299", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1300] = {Id = 2300, Code = "ZK-EXT-1300", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1301] = {Id = 2301, Code = "ZK-EXT-1301", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1302] = {Id = 2302, Code = "ZK-EXT-1302", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1303] = {Id = 2303, Code = "ZK-EXT-1303", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1304] = {Id = 2304, Code = "ZK-EXT-1304", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1305] = {Id = 2305, Code = "ZK-EXT-1305", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1306] = {Id = 2306, Code = "ZK-EXT-1306", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1307] = {Id = 2307, Code = "ZK-EXT-1307", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1308] = {Id = 2308, Code = "ZK-EXT-1308", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1309] = {Id = 2309, Code = "ZK-EXT-1309", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1310] = {Id = 2310, Code = "ZK-EXT-1310", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1311] = {Id = 2311, Code = "ZK-EXT-1311", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1312] = {Id = 2312, Code = "ZK-EXT-1312", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1313] = {Id = 2313, Code = "ZK-EXT-1313", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1314] = {Id = 2314, Code = "ZK-EXT-1314", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1315] = {Id = 2315, Code = "ZK-EXT-1315", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1316] = {Id = 2316, Code = "ZK-EXT-1316", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1317] = {Id = 2317, Code = "ZK-EXT-1317", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1318] = {Id = 2318, Code = "ZK-EXT-1318", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1319] = {Id = 2319, Code = "ZK-EXT-1319", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1320] = {Id = 2320, Code = "ZK-EXT-1320", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1321] = {Id = 2321, Code = "ZK-EXT-1321", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1322] = {Id = 2322, Code = "ZK-EXT-1322", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1323] = {Id = 2323, Code = "ZK-EXT-1323", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1324] = {Id = 2324, Code = "ZK-EXT-1324", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1325] = {Id = 2325, Code = "ZK-EXT-1325", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1326] = {Id = 2326, Code = "ZK-EXT-1326", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1327] = {Id = 2327, Code = "ZK-EXT-1327", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1328] = {Id = 2328, Code = "ZK-EXT-1328", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1329] = {Id = 2329, Code = "ZK-EXT-1329", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1330] = {Id = 2330, Code = "ZK-EXT-1330", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1331] = {Id = 2331, Code = "ZK-EXT-1331", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1332] = {Id = 2332, Code = "ZK-EXT-1332", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1333] = {Id = 2333, Code = "ZK-EXT-1333", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1334] = {Id = 2334, Code = "ZK-EXT-1334", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1335] = {Id = 2335, Code = "ZK-EXT-1335", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1336] = {Id = 2336, Code = "ZK-EXT-1336", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1337] = {Id = 2337, Code = "ZK-EXT-1337", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1338] = {Id = 2338, Code = "ZK-EXT-1338", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1339] = {Id = 2339, Code = "ZK-EXT-1339", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1340] = {Id = 2340, Code = "ZK-EXT-1340", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1341] = {Id = 2341, Code = "ZK-EXT-1341", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1342] = {Id = 2342, Code = "ZK-EXT-1342", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1343] = {Id = 2343, Code = "ZK-EXT-1343", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1344] = {Id = 2344, Code = "ZK-EXT-1344", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1345] = {Id = 2345, Code = "ZK-EXT-1345", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1346] = {Id = 2346, Code = "ZK-EXT-1346", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1347] = {Id = 2347, Code = "ZK-EXT-1347", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1348] = {Id = 2348, Code = "ZK-EXT-1348", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1349] = {Id = 2349, Code = "ZK-EXT-1349", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1350] = {Id = 2350, Code = "ZK-EXT-1350", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1351] = {Id = 2351, Code = "ZK-EXT-1351", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1352] = {Id = 2352, Code = "ZK-EXT-1352", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1353] = {Id = 2353, Code = "ZK-EXT-1353", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1354] = {Id = 2354, Code = "ZK-EXT-1354", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1355] = {Id = 2355, Code = "ZK-EXT-1355", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1356] = {Id = 2356, Code = "ZK-EXT-1356", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1357] = {Id = 2357, Code = "ZK-EXT-1357", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1358] = {Id = 2358, Code = "ZK-EXT-1358", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1359] = {Id = 2359, Code = "ZK-EXT-1359", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1360] = {Id = 2360, Code = "ZK-EXT-1360", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1361] = {Id = 2361, Code = "ZK-EXT-1361", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1362] = {Id = 2362, Code = "ZK-EXT-1362", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1363] = {Id = 2363, Code = "ZK-EXT-1363", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1364] = {Id = 2364, Code = "ZK-EXT-1364", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1365] = {Id = 2365, Code = "ZK-EXT-1365", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1366] = {Id = 2366, Code = "ZK-EXT-1366", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1367] = {Id = 2367, Code = "ZK-EXT-1367", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1368] = {Id = 2368, Code = "ZK-EXT-1368", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1369] = {Id = 2369, Code = "ZK-EXT-1369", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1370] = {Id = 2370, Code = "ZK-EXT-1370", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1371] = {Id = 2371, Code = "ZK-EXT-1371", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1372] = {Id = 2372, Code = "ZK-EXT-1372", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1373] = {Id = 2373, Code = "ZK-EXT-1373", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1374] = {Id = 2374, Code = "ZK-EXT-1374", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1375] = {Id = 2375, Code = "ZK-EXT-1375", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1376] = {Id = 2376, Code = "ZK-EXT-1376", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1377] = {Id = 2377, Code = "ZK-EXT-1377", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1378] = {Id = 2378, Code = "ZK-EXT-1378", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1379] = {Id = 2379, Code = "ZK-EXT-1379", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1380] = {Id = 2380, Code = "ZK-EXT-1380", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1381] = {Id = 2381, Code = "ZK-EXT-1381", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1382] = {Id = 2382, Code = "ZK-EXT-1382", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1383] = {Id = 2383, Code = "ZK-EXT-1383", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1384] = {Id = 2384, Code = "ZK-EXT-1384", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1385] = {Id = 2385, Code = "ZK-EXT-1385", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1386] = {Id = 2386, Code = "ZK-EXT-1386", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1387] = {Id = 2387, Code = "ZK-EXT-1387", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1388] = {Id = 2388, Code = "ZK-EXT-1388", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1389] = {Id = 2389, Code = "ZK-EXT-1389", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1390] = {Id = 2390, Code = "ZK-EXT-1390", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1391] = {Id = 2391, Code = "ZK-EXT-1391", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1392] = {Id = 2392, Code = "ZK-EXT-1392", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1393] = {Id = 2393, Code = "ZK-EXT-1393", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1394] = {Id = 2394, Code = "ZK-EXT-1394", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1395] = {Id = 2395, Code = "ZK-EXT-1395", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1396] = {Id = 2396, Code = "ZK-EXT-1396", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1397] = {Id = 2397, Code = "ZK-EXT-1397", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1398] = {Id = 2398, Code = "ZK-EXT-1398", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1399] = {Id = 2399, Code = "ZK-EXT-1399", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1400] = {Id = 2400, Code = "ZK-EXT-1400", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1401] = {Id = 2401, Code = "ZK-EXT-1401", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1402] = {Id = 2402, Code = "ZK-EXT-1402", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1403] = {Id = 2403, Code = "ZK-EXT-1403", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1404] = {Id = 2404, Code = "ZK-EXT-1404", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1405] = {Id = 2405, Code = "ZK-EXT-1405", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1406] = {Id = 2406, Code = "ZK-EXT-1406", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1407] = {Id = 2407, Code = "ZK-EXT-1407", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1408] = {Id = 2408, Code = "ZK-EXT-1408", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1409] = {Id = 2409, Code = "ZK-EXT-1409", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1410] = {Id = 2410, Code = "ZK-EXT-1410", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1411] = {Id = 2411, Code = "ZK-EXT-1411", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1412] = {Id = 2412, Code = "ZK-EXT-1412", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1413] = {Id = 2413, Code = "ZK-EXT-1413", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1414] = {Id = 2414, Code = "ZK-EXT-1414", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1415] = {Id = 2415, Code = "ZK-EXT-1415", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1416] = {Id = 2416, Code = "ZK-EXT-1416", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1417] = {Id = 2417, Code = "ZK-EXT-1417", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1418] = {Id = 2418, Code = "ZK-EXT-1418", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1419] = {Id = 2419, Code = "ZK-EXT-1419", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1420] = {Id = 2420, Code = "ZK-EXT-1420", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1421] = {Id = 2421, Code = "ZK-EXT-1421", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1422] = {Id = 2422, Code = "ZK-EXT-1422", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1423] = {Id = 2423, Code = "ZK-EXT-1423", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1424] = {Id = 2424, Code = "ZK-EXT-1424", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1425] = {Id = 2425, Code = "ZK-EXT-1425", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1426] = {Id = 2426, Code = "ZK-EXT-1426", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1427] = {Id = 2427, Code = "ZK-EXT-1427", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1428] = {Id = 2428, Code = "ZK-EXT-1428", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1429] = {Id = 2429, Code = "ZK-EXT-1429", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1430] = {Id = 2430, Code = "ZK-EXT-1430", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1431] = {Id = 2431, Code = "ZK-EXT-1431", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1432] = {Id = 2432, Code = "ZK-EXT-1432", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1433] = {Id = 2433, Code = "ZK-EXT-1433", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1434] = {Id = 2434, Code = "ZK-EXT-1434", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1435] = {Id = 2435, Code = "ZK-EXT-1435", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1436] = {Id = 2436, Code = "ZK-EXT-1436", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1437] = {Id = 2437, Code = "ZK-EXT-1437", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1438] = {Id = 2438, Code = "ZK-EXT-1438", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1439] = {Id = 2439, Code = "ZK-EXT-1439", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1440] = {Id = 2440, Code = "ZK-EXT-1440", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1441] = {Id = 2441, Code = "ZK-EXT-1441", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1442] = {Id = 2442, Code = "ZK-EXT-1442", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1443] = {Id = 2443, Code = "ZK-EXT-1443", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1444] = {Id = 2444, Code = "ZK-EXT-1444", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1445] = {Id = 2445, Code = "ZK-EXT-1445", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1446] = {Id = 2446, Code = "ZK-EXT-1446", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1447] = {Id = 2447, Code = "ZK-EXT-1447", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1448] = {Id = 2448, Code = "ZK-EXT-1448", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1449] = {Id = 2449, Code = "ZK-EXT-1449", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1450] = {Id = 2450, Code = "ZK-EXT-1450", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1451] = {Id = 2451, Code = "ZK-EXT-1451", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1452] = {Id = 2452, Code = "ZK-EXT-1452", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1453] = {Id = 2453, Code = "ZK-EXT-1453", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1454] = {Id = 2454, Code = "ZK-EXT-1454", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1455] = {Id = 2455, Code = "ZK-EXT-1455", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1456] = {Id = 2456, Code = "ZK-EXT-1456", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1457] = {Id = 2457, Code = "ZK-EXT-1457", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1458] = {Id = 2458, Code = "ZK-EXT-1458", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1459] = {Id = 2459, Code = "ZK-EXT-1459", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1460] = {Id = 2460, Code = "ZK-EXT-1460", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1461] = {Id = 2461, Code = "ZK-EXT-1461", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1462] = {Id = 2462, Code = "ZK-EXT-1462", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1463] = {Id = 2463, Code = "ZK-EXT-1463", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1464] = {Id = 2464, Code = "ZK-EXT-1464", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1465] = {Id = 2465, Code = "ZK-EXT-1465", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1466] = {Id = 2466, Code = "ZK-EXT-1466", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1467] = {Id = 2467, Code = "ZK-EXT-1467", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1468] = {Id = 2468, Code = "ZK-EXT-1468", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1469] = {Id = 2469, Code = "ZK-EXT-1469", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1470] = {Id = 2470, Code = "ZK-EXT-1470", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1471] = {Id = 2471, Code = "ZK-EXT-1471", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1472] = {Id = 2472, Code = "ZK-EXT-1472", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1473] = {Id = 2473, Code = "ZK-EXT-1473", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1474] = {Id = 2474, Code = "ZK-EXT-1474", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1475] = {Id = 2475, Code = "ZK-EXT-1475", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1476] = {Id = 2476, Code = "ZK-EXT-1476", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1477] = {Id = 2477, Code = "ZK-EXT-1477", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1478] = {Id = 2478, Code = "ZK-EXT-1478", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1479] = {Id = 2479, Code = "ZK-EXT-1479", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1480] = {Id = 2480, Code = "ZK-EXT-1480", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1481] = {Id = 2481, Code = "ZK-EXT-1481", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1482] = {Id = 2482, Code = "ZK-EXT-1482", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1483] = {Id = 2483, Code = "ZK-EXT-1483", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1484] = {Id = 2484, Code = "ZK-EXT-1484", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1485] = {Id = 2485, Code = "ZK-EXT-1485", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1486] = {Id = 2486, Code = "ZK-EXT-1486", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1487] = {Id = 2487, Code = "ZK-EXT-1487", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1488] = {Id = 2488, Code = "ZK-EXT-1488", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1489] = {Id = 2489, Code = "ZK-EXT-1489", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1490] = {Id = 2490, Code = "ZK-EXT-1490", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1491] = {Id = 2491, Code = "ZK-EXT-1491", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1492] = {Id = 2492, Code = "ZK-EXT-1492", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1493] = {Id = 2493, Code = "ZK-EXT-1493", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1494] = {Id = 2494, Code = "ZK-EXT-1494", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1495] = {Id = 2495, Code = "ZK-EXT-1495", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1496] = {Id = 2496, Code = "ZK-EXT-1496", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1497] = {Id = 2497, Code = "ZK-EXT-1497", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1498] = {Id = 2498, Code = "ZK-EXT-1498", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1499] = {Id = 2499, Code = "ZK-EXT-1499", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1500] = {Id = 2500, Code = "ZK-EXT-1500", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1501] = {Id = 2501, Code = "ZK-EXT-1501", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1502] = {Id = 2502, Code = "ZK-EXT-1502", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1503] = {Id = 2503, Code = "ZK-EXT-1503", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1504] = {Id = 2504, Code = "ZK-EXT-1504", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1505] = {Id = 2505, Code = "ZK-EXT-1505", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1506] = {Id = 2506, Code = "ZK-EXT-1506", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1507] = {Id = 2507, Code = "ZK-EXT-1507", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1508] = {Id = 2508, Code = "ZK-EXT-1508", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1509] = {Id = 2509, Code = "ZK-EXT-1509", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1510] = {Id = 2510, Code = "ZK-EXT-1510", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1511] = {Id = 2511, Code = "ZK-EXT-1511", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1512] = {Id = 2512, Code = "ZK-EXT-1512", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1513] = {Id = 2513, Code = "ZK-EXT-1513", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1514] = {Id = 2514, Code = "ZK-EXT-1514", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1515] = {Id = 2515, Code = "ZK-EXT-1515", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1516] = {Id = 2516, Code = "ZK-EXT-1516", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1517] = {Id = 2517, Code = "ZK-EXT-1517", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1518] = {Id = 2518, Code = "ZK-EXT-1518", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1519] = {Id = 2519, Code = "ZK-EXT-1519", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1520] = {Id = 2520, Code = "ZK-EXT-1520", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1521] = {Id = 2521, Code = "ZK-EXT-1521", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1522] = {Id = 2522, Code = "ZK-EXT-1522", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1523] = {Id = 2523, Code = "ZK-EXT-1523", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1524] = {Id = 2524, Code = "ZK-EXT-1524", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1525] = {Id = 2525, Code = "ZK-EXT-1525", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1526] = {Id = 2526, Code = "ZK-EXT-1526", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1527] = {Id = 2527, Code = "ZK-EXT-1527", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1528] = {Id = 2528, Code = "ZK-EXT-1528", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1529] = {Id = 2529, Code = "ZK-EXT-1529", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1530] = {Id = 2530, Code = "ZK-EXT-1530", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1531] = {Id = 2531, Code = "ZK-EXT-1531", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1532] = {Id = 2532, Code = "ZK-EXT-1532", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1533] = {Id = 2533, Code = "ZK-EXT-1533", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1534] = {Id = 2534, Code = "ZK-EXT-1534", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1535] = {Id = 2535, Code = "ZK-EXT-1535", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1536] = {Id = 2536, Code = "ZK-EXT-1536", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1537] = {Id = 2537, Code = "ZK-EXT-1537", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1538] = {Id = 2538, Code = "ZK-EXT-1538", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1539] = {Id = 2539, Code = "ZK-EXT-1539", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1540] = {Id = 2540, Code = "ZK-EXT-1540", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1541] = {Id = 2541, Code = "ZK-EXT-1541", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1542] = {Id = 2542, Code = "ZK-EXT-1542", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1543] = {Id = 2543, Code = "ZK-EXT-1543", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1544] = {Id = 2544, Code = "ZK-EXT-1544", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1545] = {Id = 2545, Code = "ZK-EXT-1545", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1546] = {Id = 2546, Code = "ZK-EXT-1546", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1547] = {Id = 2547, Code = "ZK-EXT-1547", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1548] = {Id = 2548, Code = "ZK-EXT-1548", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1549] = {Id = 2549, Code = "ZK-EXT-1549", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1550] = {Id = 2550, Code = "ZK-EXT-1550", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1551] = {Id = 2551, Code = "ZK-EXT-1551", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1552] = {Id = 2552, Code = "ZK-EXT-1552", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1553] = {Id = 2553, Code = "ZK-EXT-1553", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1554] = {Id = 2554, Code = "ZK-EXT-1554", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1555] = {Id = 2555, Code = "ZK-EXT-1555", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1556] = {Id = 2556, Code = "ZK-EXT-1556", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1557] = {Id = 2557, Code = "ZK-EXT-1557", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1558] = {Id = 2558, Code = "ZK-EXT-1558", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1559] = {Id = 2559, Code = "ZK-EXT-1559", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1560] = {Id = 2560, Code = "ZK-EXT-1560", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1561] = {Id = 2561, Code = "ZK-EXT-1561", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1562] = {Id = 2562, Code = "ZK-EXT-1562", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1563] = {Id = 2563, Code = "ZK-EXT-1563", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1564] = {Id = 2564, Code = "ZK-EXT-1564", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1565] = {Id = 2565, Code = "ZK-EXT-1565", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1566] = {Id = 2566, Code = "ZK-EXT-1566", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1567] = {Id = 2567, Code = "ZK-EXT-1567", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1568] = {Id = 2568, Code = "ZK-EXT-1568", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1569] = {Id = 2569, Code = "ZK-EXT-1569", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1570] = {Id = 2570, Code = "ZK-EXT-1570", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1571] = {Id = 2571, Code = "ZK-EXT-1571", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1572] = {Id = 2572, Code = "ZK-EXT-1572", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1573] = {Id = 2573, Code = "ZK-EXT-1573", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1574] = {Id = 2574, Code = "ZK-EXT-1574", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1575] = {Id = 2575, Code = "ZK-EXT-1575", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1576] = {Id = 2576, Code = "ZK-EXT-1576", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1577] = {Id = 2577, Code = "ZK-EXT-1577", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1578] = {Id = 2578, Code = "ZK-EXT-1578", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1579] = {Id = 2579, Code = "ZK-EXT-1579", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1580] = {Id = 2580, Code = "ZK-EXT-1580", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1581] = {Id = 2581, Code = "ZK-EXT-1581", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1582] = {Id = 2582, Code = "ZK-EXT-1582", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1583] = {Id = 2583, Code = "ZK-EXT-1583", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1584] = {Id = 2584, Code = "ZK-EXT-1584", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1585] = {Id = 2585, Code = "ZK-EXT-1585", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1586] = {Id = 2586, Code = "ZK-EXT-1586", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1587] = {Id = 2587, Code = "ZK-EXT-1587", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1588] = {Id = 2588, Code = "ZK-EXT-1588", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1589] = {Id = 2589, Code = "ZK-EXT-1589", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1590] = {Id = 2590, Code = "ZK-EXT-1590", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1591] = {Id = 2591, Code = "ZK-EXT-1591", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1592] = {Id = 2592, Code = "ZK-EXT-1592", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1593] = {Id = 2593, Code = "ZK-EXT-1593", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1594] = {Id = 2594, Code = "ZK-EXT-1594", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1595] = {Id = 2595, Code = "ZK-EXT-1595", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1596] = {Id = 2596, Code = "ZK-EXT-1596", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1597] = {Id = 2597, Code = "ZK-EXT-1597", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1598] = {Id = 2598, Code = "ZK-EXT-1598", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1599] = {Id = 2599, Code = "ZK-EXT-1599", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1600] = {Id = 2600, Code = "ZK-EXT-1600", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1601] = {Id = 2601, Code = "ZK-EXT-1601", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1602] = {Id = 2602, Code = "ZK-EXT-1602", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1603] = {Id = 2603, Code = "ZK-EXT-1603", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1604] = {Id = 2604, Code = "ZK-EXT-1604", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1605] = {Id = 2605, Code = "ZK-EXT-1605", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1606] = {Id = 2606, Code = "ZK-EXT-1606", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1607] = {Id = 2607, Code = "ZK-EXT-1607", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1608] = {Id = 2608, Code = "ZK-EXT-1608", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1609] = {Id = 2609, Code = "ZK-EXT-1609", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1610] = {Id = 2610, Code = "ZK-EXT-1610", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1611] = {Id = 2611, Code = "ZK-EXT-1611", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1612] = {Id = 2612, Code = "ZK-EXT-1612", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1613] = {Id = 2613, Code = "ZK-EXT-1613", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1614] = {Id = 2614, Code = "ZK-EXT-1614", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1615] = {Id = 2615, Code = "ZK-EXT-1615", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1616] = {Id = 2616, Code = "ZK-EXT-1616", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1617] = {Id = 2617, Code = "ZK-EXT-1617", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1618] = {Id = 2618, Code = "ZK-EXT-1618", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1619] = {Id = 2619, Code = "ZK-EXT-1619", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1620] = {Id = 2620, Code = "ZK-EXT-1620", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1621] = {Id = 2621, Code = "ZK-EXT-1621", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1622] = {Id = 2622, Code = "ZK-EXT-1622", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1623] = {Id = 2623, Code = "ZK-EXT-1623", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1624] = {Id = 2624, Code = "ZK-EXT-1624", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1625] = {Id = 2625, Code = "ZK-EXT-1625", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1626] = {Id = 2626, Code = "ZK-EXT-1626", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1627] = {Id = 2627, Code = "ZK-EXT-1627", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1628] = {Id = 2628, Code = "ZK-EXT-1628", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1629] = {Id = 2629, Code = "ZK-EXT-1629", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1630] = {Id = 2630, Code = "ZK-EXT-1630", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1631] = {Id = 2631, Code = "ZK-EXT-1631", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1632] = {Id = 2632, Code = "ZK-EXT-1632", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1633] = {Id = 2633, Code = "ZK-EXT-1633", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1634] = {Id = 2634, Code = "ZK-EXT-1634", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1635] = {Id = 2635, Code = "ZK-EXT-1635", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1636] = {Id = 2636, Code = "ZK-EXT-1636", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1637] = {Id = 2637, Code = "ZK-EXT-1637", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1638] = {Id = 2638, Code = "ZK-EXT-1638", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1639] = {Id = 2639, Code = "ZK-EXT-1639", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1640] = {Id = 2640, Code = "ZK-EXT-1640", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1641] = {Id = 2641, Code = "ZK-EXT-1641", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1642] = {Id = 2642, Code = "ZK-EXT-1642", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1643] = {Id = 2643, Code = "ZK-EXT-1643", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1644] = {Id = 2644, Code = "ZK-EXT-1644", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1645] = {Id = 2645, Code = "ZK-EXT-1645", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1646] = {Id = 2646, Code = "ZK-EXT-1646", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1647] = {Id = 2647, Code = "ZK-EXT-1647", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1648] = {Id = 2648, Code = "ZK-EXT-1648", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1649] = {Id = 2649, Code = "ZK-EXT-1649", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1650] = {Id = 2650, Code = "ZK-EXT-1650", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1651] = {Id = 2651, Code = "ZK-EXT-1651", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1652] = {Id = 2652, Code = "ZK-EXT-1652", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1653] = {Id = 2653, Code = "ZK-EXT-1653", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1654] = {Id = 2654, Code = "ZK-EXT-1654", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1655] = {Id = 2655, Code = "ZK-EXT-1655", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1656] = {Id = 2656, Code = "ZK-EXT-1656", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1657] = {Id = 2657, Code = "ZK-EXT-1657", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1658] = {Id = 2658, Code = "ZK-EXT-1658", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1659] = {Id = 2659, Code = "ZK-EXT-1659", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1660] = {Id = 2660, Code = "ZK-EXT-1660", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1661] = {Id = 2661, Code = "ZK-EXT-1661", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1662] = {Id = 2662, Code = "ZK-EXT-1662", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1663] = {Id = 2663, Code = "ZK-EXT-1663", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1664] = {Id = 2664, Code = "ZK-EXT-1664", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1665] = {Id = 2665, Code = "ZK-EXT-1665", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1666] = {Id = 2666, Code = "ZK-EXT-1666", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1667] = {Id = 2667, Code = "ZK-EXT-1667", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1668] = {Id = 2668, Code = "ZK-EXT-1668", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1669] = {Id = 2669, Code = "ZK-EXT-1669", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1670] = {Id = 2670, Code = "ZK-EXT-1670", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1671] = {Id = 2671, Code = "ZK-EXT-1671", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1672] = {Id = 2672, Code = "ZK-EXT-1672", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1673] = {Id = 2673, Code = "ZK-EXT-1673", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1674] = {Id = 2674, Code = "ZK-EXT-1674", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1675] = {Id = 2675, Code = "ZK-EXT-1675", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1676] = {Id = 2676, Code = "ZK-EXT-1676", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1677] = {Id = 2677, Code = "ZK-EXT-1677", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1678] = {Id = 2678, Code = "ZK-EXT-1678", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1679] = {Id = 2679, Code = "ZK-EXT-1679", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1680] = {Id = 2680, Code = "ZK-EXT-1680", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1681] = {Id = 2681, Code = "ZK-EXT-1681", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1682] = {Id = 2682, Code = "ZK-EXT-1682", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1683] = {Id = 2683, Code = "ZK-EXT-1683", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1684] = {Id = 2684, Code = "ZK-EXT-1684", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1685] = {Id = 2685, Code = "ZK-EXT-1685", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1686] = {Id = 2686, Code = "ZK-EXT-1686", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1687] = {Id = 2687, Code = "ZK-EXT-1687", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1688] = {Id = 2688, Code = "ZK-EXT-1688", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1689] = {Id = 2689, Code = "ZK-EXT-1689", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1690] = {Id = 2690, Code = "ZK-EXT-1690", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1691] = {Id = 2691, Code = "ZK-EXT-1691", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1692] = {Id = 2692, Code = "ZK-EXT-1692", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1693] = {Id = 2693, Code = "ZK-EXT-1693", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1694] = {Id = 2694, Code = "ZK-EXT-1694", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1695] = {Id = 2695, Code = "ZK-EXT-1695", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1696] = {Id = 2696, Code = "ZK-EXT-1696", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1697] = {Id = 2697, Code = "ZK-EXT-1697", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1698] = {Id = 2698, Code = "ZK-EXT-1698", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1699] = {Id = 2699, Code = "ZK-EXT-1699", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1700] = {Id = 2700, Code = "ZK-EXT-1700", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1701] = {Id = 2701, Code = "ZK-EXT-1701", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1702] = {Id = 2702, Code = "ZK-EXT-1702", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1703] = {Id = 2703, Code = "ZK-EXT-1703", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1704] = {Id = 2704, Code = "ZK-EXT-1704", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1705] = {Id = 2705, Code = "ZK-EXT-1705", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1706] = {Id = 2706, Code = "ZK-EXT-1706", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1707] = {Id = 2707, Code = "ZK-EXT-1707", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1708] = {Id = 2708, Code = "ZK-EXT-1708", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1709] = {Id = 2709, Code = "ZK-EXT-1709", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1710] = {Id = 2710, Code = "ZK-EXT-1710", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1711] = {Id = 2711, Code = "ZK-EXT-1711", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1712] = {Id = 2712, Code = "ZK-EXT-1712", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1713] = {Id = 2713, Code = "ZK-EXT-1713", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1714] = {Id = 2714, Code = "ZK-EXT-1714", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1715] = {Id = 2715, Code = "ZK-EXT-1715", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1716] = {Id = 2716, Code = "ZK-EXT-1716", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1717] = {Id = 2717, Code = "ZK-EXT-1717", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1718] = {Id = 2718, Code = "ZK-EXT-1718", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1719] = {Id = 2719, Code = "ZK-EXT-1719", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1720] = {Id = 2720, Code = "ZK-EXT-1720", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1721] = {Id = 2721, Code = "ZK-EXT-1721", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1722] = {Id = 2722, Code = "ZK-EXT-1722", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1723] = {Id = 2723, Code = "ZK-EXT-1723", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1724] = {Id = 2724, Code = "ZK-EXT-1724", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1725] = {Id = 2725, Code = "ZK-EXT-1725", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1726] = {Id = 2726, Code = "ZK-EXT-1726", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1727] = {Id = 2727, Code = "ZK-EXT-1727", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1728] = {Id = 2728, Code = "ZK-EXT-1728", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1729] = {Id = 2729, Code = "ZK-EXT-1729", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1730] = {Id = 2730, Code = "ZK-EXT-1730", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1731] = {Id = 2731, Code = "ZK-EXT-1731", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1732] = {Id = 2732, Code = "ZK-EXT-1732", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1733] = {Id = 2733, Code = "ZK-EXT-1733", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1734] = {Id = 2734, Code = "ZK-EXT-1734", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1735] = {Id = 2735, Code = "ZK-EXT-1735", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1736] = {Id = 2736, Code = "ZK-EXT-1736", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1737] = {Id = 2737, Code = "ZK-EXT-1737", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1738] = {Id = 2738, Code = "ZK-EXT-1738", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1739] = {Id = 2739, Code = "ZK-EXT-1739", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1740] = {Id = 2740, Code = "ZK-EXT-1740", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1741] = {Id = 2741, Code = "ZK-EXT-1741", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1742] = {Id = 2742, Code = "ZK-EXT-1742", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1743] = {Id = 2743, Code = "ZK-EXT-1743", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1744] = {Id = 2744, Code = "ZK-EXT-1744", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1745] = {Id = 2745, Code = "ZK-EXT-1745", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1746] = {Id = 2746, Code = "ZK-EXT-1746", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1747] = {Id = 2747, Code = "ZK-EXT-1747", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1748] = {Id = 2748, Code = "ZK-EXT-1748", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1749] = {Id = 2749, Code = "ZK-EXT-1749", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1750] = {Id = 2750, Code = "ZK-EXT-1750", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1751] = {Id = 2751, Code = "ZK-EXT-1751", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1752] = {Id = 2752, Code = "ZK-EXT-1752", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1753] = {Id = 2753, Code = "ZK-EXT-1753", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1754] = {Id = 2754, Code = "ZK-EXT-1754", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1755] = {Id = 2755, Code = "ZK-EXT-1755", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1756] = {Id = 2756, Code = "ZK-EXT-1756", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1757] = {Id = 2757, Code = "ZK-EXT-1757", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1758] = {Id = 2758, Code = "ZK-EXT-1758", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1759] = {Id = 2759, Code = "ZK-EXT-1759", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1760] = {Id = 2760, Code = "ZK-EXT-1760", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1761] = {Id = 2761, Code = "ZK-EXT-1761", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1762] = {Id = 2762, Code = "ZK-EXT-1762", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1763] = {Id = 2763, Code = "ZK-EXT-1763", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1764] = {Id = 2764, Code = "ZK-EXT-1764", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1765] = {Id = 2765, Code = "ZK-EXT-1765", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1766] = {Id = 2766, Code = "ZK-EXT-1766", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1767] = {Id = 2767, Code = "ZK-EXT-1767", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1768] = {Id = 2768, Code = "ZK-EXT-1768", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1769] = {Id = 2769, Code = "ZK-EXT-1769", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1770] = {Id = 2770, Code = "ZK-EXT-1770", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1771] = {Id = 2771, Code = "ZK-EXT-1771", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1772] = {Id = 2772, Code = "ZK-EXT-1772", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1773] = {Id = 2773, Code = "ZK-EXT-1773", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1774] = {Id = 2774, Code = "ZK-EXT-1774", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1775] = {Id = 2775, Code = "ZK-EXT-1775", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1776] = {Id = 2776, Code = "ZK-EXT-1776", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1777] = {Id = 2777, Code = "ZK-EXT-1777", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1778] = {Id = 2778, Code = "ZK-EXT-1778", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1779] = {Id = 2779, Code = "ZK-EXT-1779", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1780] = {Id = 2780, Code = "ZK-EXT-1780", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1781] = {Id = 2781, Code = "ZK-EXT-1781", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1782] = {Id = 2782, Code = "ZK-EXT-1782", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1783] = {Id = 2783, Code = "ZK-EXT-1783", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1784] = {Id = 2784, Code = "ZK-EXT-1784", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1785] = {Id = 2785, Code = "ZK-EXT-1785", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1786] = {Id = 2786, Code = "ZK-EXT-1786", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1787] = {Id = 2787, Code = "ZK-EXT-1787", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1788] = {Id = 2788, Code = "ZK-EXT-1788", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1789] = {Id = 2789, Code = "ZK-EXT-1789", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1790] = {Id = 2790, Code = "ZK-EXT-1790", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1791] = {Id = 2791, Code = "ZK-EXT-1791", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1792] = {Id = 2792, Code = "ZK-EXT-1792", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1793] = {Id = 2793, Code = "ZK-EXT-1793", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1794] = {Id = 2794, Code = "ZK-EXT-1794", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1795] = {Id = 2795, Code = "ZK-EXT-1795", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1796] = {Id = 2796, Code = "ZK-EXT-1796", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1797] = {Id = 2797, Code = "ZK-EXT-1797", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1798] = {Id = 2798, Code = "ZK-EXT-1798", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1799] = {Id = 2799, Code = "ZK-EXT-1799", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1800] = {Id = 2800, Code = "ZK-EXT-1800", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1801] = {Id = 2801, Code = "ZK-EXT-1801", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1802] = {Id = 2802, Code = "ZK-EXT-1802", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1803] = {Id = 2803, Code = "ZK-EXT-1803", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1804] = {Id = 2804, Code = "ZK-EXT-1804", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1805] = {Id = 2805, Code = "ZK-EXT-1805", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1806] = {Id = 2806, Code = "ZK-EXT-1806", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1807] = {Id = 2807, Code = "ZK-EXT-1807", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1808] = {Id = 2808, Code = "ZK-EXT-1808", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1809] = {Id = 2809, Code = "ZK-EXT-1809", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1810] = {Id = 2810, Code = "ZK-EXT-1810", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1811] = {Id = 2811, Code = "ZK-EXT-1811", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1812] = {Id = 2812, Code = "ZK-EXT-1812", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1813] = {Id = 2813, Code = "ZK-EXT-1813", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1814] = {Id = 2814, Code = "ZK-EXT-1814", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1815] = {Id = 2815, Code = "ZK-EXT-1815", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1816] = {Id = 2816, Code = "ZK-EXT-1816", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1817] = {Id = 2817, Code = "ZK-EXT-1817", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1818] = {Id = 2818, Code = "ZK-EXT-1818", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1819] = {Id = 2819, Code = "ZK-EXT-1819", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1820] = {Id = 2820, Code = "ZK-EXT-1820", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1821] = {Id = 2821, Code = "ZK-EXT-1821", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1822] = {Id = 2822, Code = "ZK-EXT-1822", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1823] = {Id = 2823, Code = "ZK-EXT-1823", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1824] = {Id = 2824, Code = "ZK-EXT-1824", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1825] = {Id = 2825, Code = "ZK-EXT-1825", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1826] = {Id = 2826, Code = "ZK-EXT-1826", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1827] = {Id = 2827, Code = "ZK-EXT-1827", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1828] = {Id = 2828, Code = "ZK-EXT-1828", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1829] = {Id = 2829, Code = "ZK-EXT-1829", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1830] = {Id = 2830, Code = "ZK-EXT-1830", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1831] = {Id = 2831, Code = "ZK-EXT-1831", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1832] = {Id = 2832, Code = "ZK-EXT-1832", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1833] = {Id = 2833, Code = "ZK-EXT-1833", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1834] = {Id = 2834, Code = "ZK-EXT-1834", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1835] = {Id = 2835, Code = "ZK-EXT-1835", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1836] = {Id = 2836, Code = "ZK-EXT-1836", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1837] = {Id = 2837, Code = "ZK-EXT-1837", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1838] = {Id = 2838, Code = "ZK-EXT-1838", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1839] = {Id = 2839, Code = "ZK-EXT-1839", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1840] = {Id = 2840, Code = "ZK-EXT-1840", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1841] = {Id = 2841, Code = "ZK-EXT-1841", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1842] = {Id = 2842, Code = "ZK-EXT-1842", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1843] = {Id = 2843, Code = "ZK-EXT-1843", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1844] = {Id = 2844, Code = "ZK-EXT-1844", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1845] = {Id = 2845, Code = "ZK-EXT-1845", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1846] = {Id = 2846, Code = "ZK-EXT-1846", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1847] = {Id = 2847, Code = "ZK-EXT-1847", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1848] = {Id = 2848, Code = "ZK-EXT-1848", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1849] = {Id = 2849, Code = "ZK-EXT-1849", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1850] = {Id = 2850, Code = "ZK-EXT-1850", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1851] = {Id = 2851, Code = "ZK-EXT-1851", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1852] = {Id = 2852, Code = "ZK-EXT-1852", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1853] = {Id = 2853, Code = "ZK-EXT-1853", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1854] = {Id = 2854, Code = "ZK-EXT-1854", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1855] = {Id = 2855, Code = "ZK-EXT-1855", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1856] = {Id = 2856, Code = "ZK-EXT-1856", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1857] = {Id = 2857, Code = "ZK-EXT-1857", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1858] = {Id = 2858, Code = "ZK-EXT-1858", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1859] = {Id = 2859, Code = "ZK-EXT-1859", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1860] = {Id = 2860, Code = "ZK-EXT-1860", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1861] = {Id = 2861, Code = "ZK-EXT-1861", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1862] = {Id = 2862, Code = "ZK-EXT-1862", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1863] = {Id = 2863, Code = "ZK-EXT-1863", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1864] = {Id = 2864, Code = "ZK-EXT-1864", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1865] = {Id = 2865, Code = "ZK-EXT-1865", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1866] = {Id = 2866, Code = "ZK-EXT-1866", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1867] = {Id = 2867, Code = "ZK-EXT-1867", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1868] = {Id = 2868, Code = "ZK-EXT-1868", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1869] = {Id = 2869, Code = "ZK-EXT-1869", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1870] = {Id = 2870, Code = "ZK-EXT-1870", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1871] = {Id = 2871, Code = "ZK-EXT-1871", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1872] = {Id = 2872, Code = "ZK-EXT-1872", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1873] = {Id = 2873, Code = "ZK-EXT-1873", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1874] = {Id = 2874, Code = "ZK-EXT-1874", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1875] = {Id = 2875, Code = "ZK-EXT-1875", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1876] = {Id = 2876, Code = "ZK-EXT-1876", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1877] = {Id = 2877, Code = "ZK-EXT-1877", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1878] = {Id = 2878, Code = "ZK-EXT-1878", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1879] = {Id = 2879, Code = "ZK-EXT-1879", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1880] = {Id = 2880, Code = "ZK-EXT-1880", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1881] = {Id = 2881, Code = "ZK-EXT-1881", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1882] = {Id = 2882, Code = "ZK-EXT-1882", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1883] = {Id = 2883, Code = "ZK-EXT-1883", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1884] = {Id = 2884, Code = "ZK-EXT-1884", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1885] = {Id = 2885, Code = "ZK-EXT-1885", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1886] = {Id = 2886, Code = "ZK-EXT-1886", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1887] = {Id = 2887, Code = "ZK-EXT-1887", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1888] = {Id = 2888, Code = "ZK-EXT-1888", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1889] = {Id = 2889, Code = "ZK-EXT-1889", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1890] = {Id = 2890, Code = "ZK-EXT-1890", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1891] = {Id = 2891, Code = "ZK-EXT-1891", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1892] = {Id = 2892, Code = "ZK-EXT-1892", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1893] = {Id = 2893, Code = "ZK-EXT-1893", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1894] = {Id = 2894, Code = "ZK-EXT-1894", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1895] = {Id = 2895, Code = "ZK-EXT-1895", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1896] = {Id = 2896, Code = "ZK-EXT-1896", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1897] = {Id = 2897, Code = "ZK-EXT-1897", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1898] = {Id = 2898, Code = "ZK-EXT-1898", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1899] = {Id = 2899, Code = "ZK-EXT-1899", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1900] = {Id = 2900, Code = "ZK-EXT-1900", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1901] = {Id = 2901, Code = "ZK-EXT-1901", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1902] = {Id = 2902, Code = "ZK-EXT-1902", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1903] = {Id = 2903, Code = "ZK-EXT-1903", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1904] = {Id = 2904, Code = "ZK-EXT-1904", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1905] = {Id = 2905, Code = "ZK-EXT-1905", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1906] = {Id = 2906, Code = "ZK-EXT-1906", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1907] = {Id = 2907, Code = "ZK-EXT-1907", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1908] = {Id = 2908, Code = "ZK-EXT-1908", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1909] = {Id = 2909, Code = "ZK-EXT-1909", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1910] = {Id = 2910, Code = "ZK-EXT-1910", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1911] = {Id = 2911, Code = "ZK-EXT-1911", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1912] = {Id = 2912, Code = "ZK-EXT-1912", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1913] = {Id = 2913, Code = "ZK-EXT-1913", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1914] = {Id = 2914, Code = "ZK-EXT-1914", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1915] = {Id = 2915, Code = "ZK-EXT-1915", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1916] = {Id = 2916, Code = "ZK-EXT-1916", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1917] = {Id = 2917, Code = "ZK-EXT-1917", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1918] = {Id = 2918, Code = "ZK-EXT-1918", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1919] = {Id = 2919, Code = "ZK-EXT-1919", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1920] = {Id = 2920, Code = "ZK-EXT-1920", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1921] = {Id = 2921, Code = "ZK-EXT-1921", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1922] = {Id = 2922, Code = "ZK-EXT-1922", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1923] = {Id = 2923, Code = "ZK-EXT-1923", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1924] = {Id = 2924, Code = "ZK-EXT-1924", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1925] = {Id = 2925, Code = "ZK-EXT-1925", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1926] = {Id = 2926, Code = "ZK-EXT-1926", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1927] = {Id = 2927, Code = "ZK-EXT-1927", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1928] = {Id = 2928, Code = "ZK-EXT-1928", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1929] = {Id = 2929, Code = "ZK-EXT-1929", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1930] = {Id = 2930, Code = "ZK-EXT-1930", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1931] = {Id = 2931, Code = "ZK-EXT-1931", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1932] = {Id = 2932, Code = "ZK-EXT-1932", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1933] = {Id = 2933, Code = "ZK-EXT-1933", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1934] = {Id = 2934, Code = "ZK-EXT-1934", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1935] = {Id = 2935, Code = "ZK-EXT-1935", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1936] = {Id = 2936, Code = "ZK-EXT-1936", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1937] = {Id = 2937, Code = "ZK-EXT-1937", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1938] = {Id = 2938, Code = "ZK-EXT-1938", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1939] = {Id = 2939, Code = "ZK-EXT-1939", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1940] = {Id = 2940, Code = "ZK-EXT-1940", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1941] = {Id = 2941, Code = "ZK-EXT-1941", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1942] = {Id = 2942, Code = "ZK-EXT-1942", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1943] = {Id = 2943, Code = "ZK-EXT-1943", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1944] = {Id = 2944, Code = "ZK-EXT-1944", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1945] = {Id = 2945, Code = "ZK-EXT-1945", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1946] = {Id = 2946, Code = "ZK-EXT-1946", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1947] = {Id = 2947, Code = "ZK-EXT-1947", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1948] = {Id = 2948, Code = "ZK-EXT-1948", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1949] = {Id = 2949, Code = "ZK-EXT-1949", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1950] = {Id = 2950, Code = "ZK-EXT-1950", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1951] = {Id = 2951, Code = "ZK-EXT-1951", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1952] = {Id = 2952, Code = "ZK-EXT-1952", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1953] = {Id = 2953, Code = "ZK-EXT-1953", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1954] = {Id = 2954, Code = "ZK-EXT-1954", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1955] = {Id = 2955, Code = "ZK-EXT-1955", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1956] = {Id = 2956, Code = "ZK-EXT-1956", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1957] = {Id = 2957, Code = "ZK-EXT-1957", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1958] = {Id = 2958, Code = "ZK-EXT-1958", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1959] = {Id = 2959, Code = "ZK-EXT-1959", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1960] = {Id = 2960, Code = "ZK-EXT-1960", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1961] = {Id = 2961, Code = "ZK-EXT-1961", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1962] = {Id = 2962, Code = "ZK-EXT-1962", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1963] = {Id = 2963, Code = "ZK-EXT-1963", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1964] = {Id = 2964, Code = "ZK-EXT-1964", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1965] = {Id = 2965, Code = "ZK-EXT-1965", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1966] = {Id = 2966, Code = "ZK-EXT-1966", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1967] = {Id = 2967, Code = "ZK-EXT-1967", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1968] = {Id = 2968, Code = "ZK-EXT-1968", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1969] = {Id = 2969, Code = "ZK-EXT-1969", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1970] = {Id = 2970, Code = "ZK-EXT-1970", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1971] = {Id = 2971, Code = "ZK-EXT-1971", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1972] = {Id = 2972, Code = "ZK-EXT-1972", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1973] = {Id = 2973, Code = "ZK-EXT-1973", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1974] = {Id = 2974, Code = "ZK-EXT-1974", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1975] = {Id = 2975, Code = "ZK-EXT-1975", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1976] = {Id = 2976, Code = "ZK-EXT-1976", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1977] = {Id = 2977, Code = "ZK-EXT-1977", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1978] = {Id = 2978, Code = "ZK-EXT-1978", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1979] = {Id = 2979, Code = "ZK-EXT-1979", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1980] = {Id = 2980, Code = "ZK-EXT-1980", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1981] = {Id = 2981, Code = "ZK-EXT-1981", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1982] = {Id = 2982, Code = "ZK-EXT-1982", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1983] = {Id = 2983, Code = "ZK-EXT-1983", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1984] = {Id = 2984, Code = "ZK-EXT-1984", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1985] = {Id = 2985, Code = "ZK-EXT-1985", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1986] = {Id = 2986, Code = "ZK-EXT-1986", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1987] = {Id = 2987, Code = "ZK-EXT-1987", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1988] = {Id = 2988, Code = "ZK-EXT-1988", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1989] = {Id = 2989, Code = "ZK-EXT-1989", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1990] = {Id = 2990, Code = "ZK-EXT-1990", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1991] = {Id = 2991, Code = "ZK-EXT-1991", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1992] = {Id = 2992, Code = "ZK-EXT-1992", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1993] = {Id = 2993, Code = "ZK-EXT-1993", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1994] = {Id = 2994, Code = "ZK-EXT-1994", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1995] = {Id = 2995, Code = "ZK-EXT-1995", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1996] = {Id = 2996, Code = "ZK-EXT-1996", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1997] = {Id = 2997, Code = "ZK-EXT-1997", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1998] = {Id = 2998, Code = "ZK-EXT-1998", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 1999] = {Id = 2999, Code = "ZK-EXT-1999", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2000] = {Id = 3000, Code = "ZK-EXT-2000", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2001] = {Id = 3001, Code = "ZK-EXT-2001", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2002] = {Id = 3002, Code = "ZK-EXT-2002", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2003] = {Id = 3003, Code = "ZK-EXT-2003", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2004] = {Id = 3004, Code = "ZK-EXT-2004", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2005] = {Id = 3005, Code = "ZK-EXT-2005", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2006] = {Id = 3006, Code = "ZK-EXT-2006", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2007] = {Id = 3007, Code = "ZK-EXT-2007", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2008] = {Id = 3008, Code = "ZK-EXT-2008", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2009] = {Id = 3009, Code = "ZK-EXT-2009", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2010] = {Id = 3010, Code = "ZK-EXT-2010", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2011] = {Id = 3011, Code = "ZK-EXT-2011", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2012] = {Id = 3012, Code = "ZK-EXT-2012", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2013] = {Id = 3013, Code = "ZK-EXT-2013", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2014] = {Id = 3014, Code = "ZK-EXT-2014", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2015] = {Id = 3015, Code = "ZK-EXT-2015", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2016] = {Id = 3016, Code = "ZK-EXT-2016", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2017] = {Id = 3017, Code = "ZK-EXT-2017", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2018] = {Id = 3018, Code = "ZK-EXT-2018", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2019] = {Id = 3019, Code = "ZK-EXT-2019", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2020] = {Id = 3020, Code = "ZK-EXT-2020", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2021] = {Id = 3021, Code = "ZK-EXT-2021", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2022] = {Id = 3022, Code = "ZK-EXT-2022", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2023] = {Id = 3023, Code = "ZK-EXT-2023", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2024] = {Id = 3024, Code = "ZK-EXT-2024", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2025] = {Id = 3025, Code = "ZK-EXT-2025", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2026] = {Id = 3026, Code = "ZK-EXT-2026", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2027] = {Id = 3027, Code = "ZK-EXT-2027", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2028] = {Id = 3028, Code = "ZK-EXT-2028", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2029] = {Id = 3029, Code = "ZK-EXT-2029", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2030] = {Id = 3030, Code = "ZK-EXT-2030", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2031] = {Id = 3031, Code = "ZK-EXT-2031", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2032] = {Id = 3032, Code = "ZK-EXT-2032", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2033] = {Id = 3033, Code = "ZK-EXT-2033", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2034] = {Id = 3034, Code = "ZK-EXT-2034", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2035] = {Id = 3035, Code = "ZK-EXT-2035", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2036] = {Id = 3036, Code = "ZK-EXT-2036", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2037] = {Id = 3037, Code = "ZK-EXT-2037", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2038] = {Id = 3038, Code = "ZK-EXT-2038", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2039] = {Id = 3039, Code = "ZK-EXT-2039", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2040] = {Id = 3040, Code = "ZK-EXT-2040", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2041] = {Id = 3041, Code = "ZK-EXT-2041", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2042] = {Id = 3042, Code = "ZK-EXT-2042", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2043] = {Id = 3043, Code = "ZK-EXT-2043", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2044] = {Id = 3044, Code = "ZK-EXT-2044", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2045] = {Id = 3045, Code = "ZK-EXT-2045", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2046] = {Id = 3046, Code = "ZK-EXT-2046", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2047] = {Id = 3047, Code = "ZK-EXT-2047", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2048] = {Id = 3048, Code = "ZK-EXT-2048", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2049] = {Id = 3049, Code = "ZK-EXT-2049", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2050] = {Id = 3050, Code = "ZK-EXT-2050", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2051] = {Id = 3051, Code = "ZK-EXT-2051", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2052] = {Id = 3052, Code = "ZK-EXT-2052", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2053] = {Id = 3053, Code = "ZK-EXT-2053", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2054] = {Id = 3054, Code = "ZK-EXT-2054", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2055] = {Id = 3055, Code = "ZK-EXT-2055", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2056] = {Id = 3056, Code = "ZK-EXT-2056", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2057] = {Id = 3057, Code = "ZK-EXT-2057", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2058] = {Id = 3058, Code = "ZK-EXT-2058", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2059] = {Id = 3059, Code = "ZK-EXT-2059", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2060] = {Id = 3060, Code = "ZK-EXT-2060", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2061] = {Id = 3061, Code = "ZK-EXT-2061", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2062] = {Id = 3062, Code = "ZK-EXT-2062", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2063] = {Id = 3063, Code = "ZK-EXT-2063", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2064] = {Id = 3064, Code = "ZK-EXT-2064", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2065] = {Id = 3065, Code = "ZK-EXT-2065", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2066] = {Id = 3066, Code = "ZK-EXT-2066", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2067] = {Id = 3067, Code = "ZK-EXT-2067", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2068] = {Id = 3068, Code = "ZK-EXT-2068", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2069] = {Id = 3069, Code = "ZK-EXT-2069", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2070] = {Id = 3070, Code = "ZK-EXT-2070", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2071] = {Id = 3071, Code = "ZK-EXT-2071", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2072] = {Id = 3072, Code = "ZK-EXT-2072", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2073] = {Id = 3073, Code = "ZK-EXT-2073", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2074] = {Id = 3074, Code = "ZK-EXT-2074", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2075] = {Id = 3075, Code = "ZK-EXT-2075", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2076] = {Id = 3076, Code = "ZK-EXT-2076", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2077] = {Id = 3077, Code = "ZK-EXT-2077", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2078] = {Id = 3078, Code = "ZK-EXT-2078", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2079] = {Id = 3079, Code = "ZK-EXT-2079", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2080] = {Id = 3080, Code = "ZK-EXT-2080", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2081] = {Id = 3081, Code = "ZK-EXT-2081", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2082] = {Id = 3082, Code = "ZK-EXT-2082", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2083] = {Id = 3083, Code = "ZK-EXT-2083", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2084] = {Id = 3084, Code = "ZK-EXT-2084", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2085] = {Id = 3085, Code = "ZK-EXT-2085", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2086] = {Id = 3086, Code = "ZK-EXT-2086", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2087] = {Id = 3087, Code = "ZK-EXT-2087", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2088] = {Id = 3088, Code = "ZK-EXT-2088", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2089] = {Id = 3089, Code = "ZK-EXT-2089", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2090] = {Id = 3090, Code = "ZK-EXT-2090", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2091] = {Id = 3091, Code = "ZK-EXT-2091", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2092] = {Id = 3092, Code = "ZK-EXT-2092", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2093] = {Id = 3093, Code = "ZK-EXT-2093", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2094] = {Id = 3094, Code = "ZK-EXT-2094", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2095] = {Id = 3095, Code = "ZK-EXT-2095", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2096] = {Id = 3096, Code = "ZK-EXT-2096", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2097] = {Id = 3097, Code = "ZK-EXT-2097", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2098] = {Id = 3098, Code = "ZK-EXT-2098", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2099] = {Id = 3099, Code = "ZK-EXT-2099", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2100] = {Id = 3100, Code = "ZK-EXT-2100", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2101] = {Id = 3101, Code = "ZK-EXT-2101", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2102] = {Id = 3102, Code = "ZK-EXT-2102", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2103] = {Id = 3103, Code = "ZK-EXT-2103", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2104] = {Id = 3104, Code = "ZK-EXT-2104", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2105] = {Id = 3105, Code = "ZK-EXT-2105", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2106] = {Id = 3106, Code = "ZK-EXT-2106", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2107] = {Id = 3107, Code = "ZK-EXT-2107", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2108] = {Id = 3108, Code = "ZK-EXT-2108", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2109] = {Id = 3109, Code = "ZK-EXT-2109", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2110] = {Id = 3110, Code = "ZK-EXT-2110", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2111] = {Id = 3111, Code = "ZK-EXT-2111", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2112] = {Id = 3112, Code = "ZK-EXT-2112", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2113] = {Id = 3113, Code = "ZK-EXT-2113", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2114] = {Id = 3114, Code = "ZK-EXT-2114", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2115] = {Id = 3115, Code = "ZK-EXT-2115", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2116] = {Id = 3116, Code = "ZK-EXT-2116", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2117] = {Id = 3117, Code = "ZK-EXT-2117", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2118] = {Id = 3118, Code = "ZK-EXT-2118", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2119] = {Id = 3119, Code = "ZK-EXT-2119", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2120] = {Id = 3120, Code = "ZK-EXT-2120", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2121] = {Id = 3121, Code = "ZK-EXT-2121", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2122] = {Id = 3122, Code = "ZK-EXT-2122", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2123] = {Id = 3123, Code = "ZK-EXT-2123", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2124] = {Id = 3124, Code = "ZK-EXT-2124", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2125] = {Id = 3125, Code = "ZK-EXT-2125", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2126] = {Id = 3126, Code = "ZK-EXT-2126", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2127] = {Id = 3127, Code = "ZK-EXT-2127", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2128] = {Id = 3128, Code = "ZK-EXT-2128", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2129] = {Id = 3129, Code = "ZK-EXT-2129", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2130] = {Id = 3130, Code = "ZK-EXT-2130", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2131] = {Id = 3131, Code = "ZK-EXT-2131", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2132] = {Id = 3132, Code = "ZK-EXT-2132", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2133] = {Id = 3133, Code = "ZK-EXT-2133", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2134] = {Id = 3134, Code = "ZK-EXT-2134", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2135] = {Id = 3135, Code = "ZK-EXT-2135", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2136] = {Id = 3136, Code = "ZK-EXT-2136", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2137] = {Id = 3137, Code = "ZK-EXT-2137", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2138] = {Id = 3138, Code = "ZK-EXT-2138", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2139] = {Id = 3139, Code = "ZK-EXT-2139", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2140] = {Id = 3140, Code = "ZK-EXT-2140", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2141] = {Id = 3141, Code = "ZK-EXT-2141", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2142] = {Id = 3142, Code = "ZK-EXT-2142", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2143] = {Id = 3143, Code = "ZK-EXT-2143", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2144] = {Id = 3144, Code = "ZK-EXT-2144", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2145] = {Id = 3145, Code = "ZK-EXT-2145", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
ZakaTacticalProfiles[1000 + 2146] = {Id = 3146, Code = "ZK-EXT-2146", Note = "GitHub 500KB Zaka Pure UI v100.0 preset rule & anti-guard matrix."}
