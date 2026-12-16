--[[
    ZAKA PURE UI v8.1 - FIXED MENU VISIBILITY (LIQUID GLASS + DYNAMIC ISLAND)
    - Sửa lỗi không hiện menu do xung đột AutomaticSize / ClipsDescendants / lỗi khối
    - Giữ nguyên 3 phần mở rộng: Tab Skills + VFX, Tinh chỉnh KillAura/Aimbot, Mở rộng DOORS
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
--                      CẤU HÌNH HỆ THỐNG (SETTINGS v8.1 FULL)                --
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

    -- Visuals & ESP + Motion FX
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

    -- Skills Nâng Cao (Tab Skills)
    PhaseStep = false,
    PhaseStepDistance = 16,
    BlinkSnapDistance = 28,
    AntiApproachPush = false,
    ApproachPushRadius = 10,
    ApproachPushForce = 120,
    SafeAirAnchor = false,
    AutoSprintBoost = false,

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

    -- Troll & Fun
    ChatSpammer = false,
    SpamMessage = "Zaka Pure UI v8.1",
    SpamDelay = 2,
    Invisible = false,
    FlingMe = false,
    FlingSpinPower = 999,
    SoundSpammer = false,
    FakeLag = false,
    HeadlessMode = false,
    RainbowColor = false,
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

-- Nút mở nhanh luôn nằm góc trái trên để không bao giờ bị mất menu khi thu gọn/lỗi
local QuickReopenBtn = Instance.new("TextButton")
QuickReopenBtn.Size = UDim2.new(0, 92, 0, 32)
QuickReopenBtn.Position = UDim2.new(0, 14, 0, TOP_OFFSET)
QuickReopenBtn.Text = "✦ Zaka v8.1"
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
                ShowSmartBanner("kill", "⚔ Đã hạ gục " .. tostring(labelName), 2.3, nil, Color3.fromRGB(95, 240, 165))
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
        task.wait(1.2)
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
--       BỐ CỤC MENU CHÍNH (CỐ ĐỊNH KÍCH THƯỚC AN TOÀN, KHÔNG MẤT KHUẤT)      --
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
ModePill.Size = UDim2.new(0, 210, 1, 0)
ModePill.Position = UDim2.new(0, 0, 0, 0)
ModePill.ZIndex = 19
ModePill.Parent = TopStrip
DecorateTransparentGlass(ModePill, 99, 1.2, 0.44)

local ModeLabel = Instance.new("TextLabel")
ModeLabel.Size = UDim2.new(1, -12, 1, 0)
ModeLabel.Position = UDim2.new(0, 6, 0, 0)
ModeLabel.BackgroundTransparency = 1
ModeLabel.Text = "ZAKA v8.1 // STEALTH GLASS"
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

--==============================================================================--
--       MENU CHÍNH (GIỮ KÉO CHỌN TAB TỨC THÌ + TAB SKILLS + ANIMATION)       --
--==============================================================================--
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
SearchInput.PlaceholderText = "🔍 Tìm chức năng Zaka v8.1..."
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
TopTabsBar.CanvasSize = UDim2.new(0, 740, 0, 0)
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
        AddRow("Chống Rơi Vực & Khóa Hướng Khi Lướt", true, function(v)
            Settings.DashSafeVoid = v; Settings.DashLockView = v
        end)
        AddRow("Bật Bộ Nút Nổi Kỹ Năng Nhanh", false, function(v)
            DashFloatBtn.Visible = v; DodgeFloatBtn.Visible = v; SoulFloatBtn.Visible = v; FlyFloatBtn.Visible = v
        end)

    elseif idx == 3 then -- HITBOX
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

    elseif idx == 4 then -- VISUAL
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

    elseif idx == 5 then -- PLAYER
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

    elseif idx == 6 then -- WORLD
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

    elseif idx == 7 then -- TROLL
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

    elseif idx == 8 then -- SETTING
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
                ModeLabel.Text = "ZAKA v8.1 // STEALTH GLASS"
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

AddLeftRailBtn("Zaka v8", "MAIN", "Menu Chính Zaka v8.1")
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

-- Ép hiển thị ngay lập tức
isExpanded = true
IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
IslandShell.Visible = true
BodyHost.Visible = true
MainPanel.Visible = true
