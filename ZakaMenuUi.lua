--[[
    ZAKA PURE UI v3.0 - LIQUID GLASS DYNAMIC ISLAND (SOUL & 360 FLYCAm FIX)
    - Soul & Return (Xuất Hồn / Nhập Hồn) with 360-degree free camera rotation
      (touch/mouse drag anywhere + MoveDirection/WASD/Space/Ctrl) + return to soul spot or body
    - Fixed Fly (no inverted direction, smooth velocity, zero sudden death) & Speed (safe, anti-death)
    - Hold-drag vertical/horizontal scrolling for tabs & feature lists with liquid tension
    - Smart zero-delay Dynamic Island alerts (damage %, death + respawn countdown, kill, low-HP soul alert)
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
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10) or LocalPlayer:FindFirstChildOfClass("PlayerGui")

local function RandId(len)
    len = len or 12
    local pool = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local out = table.create(len)
    for i = 1, len do
        local idx = math.random(1, #pool)
        out[i] = string.sub(pool, idx, idx)
    end
    return table.concat(out)
end

local MARKER = "_ZAKA_LIQUID_SOUL_360_"
local function GetGuiContainer()
    local ok1, g1 = pcall(function() return gethui and gethui() end)
    if ok1 and g1 then return g1 end
    local ok2, g2 = pcall(function() return CoreGui end)
    if ok2 and g2 then return g2 end
    return PlayerGui
end

local GuiParent = GetGuiContainer()

pcall(function()
    for _, root in ipairs({GuiParent, CoreGui, PlayerGui}) do
        if root then
            for _, child in ipairs(root:GetChildren()) do
                if child:IsA("ScreenGui") and (child.Name == "ZakaPureUI" or child:GetAttribute(MARKER)) then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end)

--==============================================================================--
--                            CẤU HÌNH HỆ THỐNG (SETTINGS)                       --
--==============================================================================--
local Settings = {
    -- Combat & Aimbot
    Aimbot = false,
    AimbotFOV = 120,
    AimbotSmooth = 0.25,
    SilentAim = false,
    AutoClicker = false,
    ClickDelay = 0.05,
    TargetStrafe = false,
    StrafeDistance = 12,
    StrafeSpeed = 6,
    TriggerBot = false,
    KillAura = false,
    KillAuraDist = 18,
    AutoBlock = false,
    FastAttack = false,
    AutoSkill = false,
    Wallbang = false,
    NoRecoil = false,
    NoSpread = false,
    InstantReload = false,
    InfiniteAmmo = false,
    DamageBoost = false,
    OneHitAssist = false,
    CombatHealthESP = false,
    AutoParry = false,
    ClosestEnemyRadar = false,
    AutoDodgeDash = false,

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
    HitboxRoot = false,
    RootSize = 8,
    HitboxHighlight = false,

    -- Visuals & ESP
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
    Fullbright = false,
    FOVChanger = false,
    FOVValue = 90,
    Tracers = false,
    ESPHeadDot = false,
    NightVision = false,
    FPSBoost = false,
    SmartCrowdFPS = false,
    ReactiveGlassColor = true,

    -- Player & Movement (Xuất Hồn / Nhập Hồn + Fly 360 + Speed An Toàn)
    Speed = false,
    SpeedValue = 26,
    Fly = false,
    FlySpeed = 48,
    FlySmooth = 15,
    SoulMode = false,
    SoulSpeed = 58,
    SoulSensitivity = 0.26,
    SoulReturnToSoul = true,
    SmartLowHpAlert = true,
    Noclip = false,
    InfiniteJump = false,
    SpinBot = false,
    SpinSpeed = 45,
    SpiderClimb = false,
    SpiderSpeed = 30,
    WaterWalk = false,
    Bhop = false,
    HighJump = false,
    JumpPower = 100,
    SuperDash = false,
    AntiRagdoll = false,
    SafeAnchorSpot = false,

    -- World & Teleport
    TouchTP = false,
    NoClipParts = false,
    BringNPC = false,
    ClickDelete = false,
    AntiVoid = false,
    TimeChanger = false,
    GravityMod = false,
    GravityValue = 196.2,
    AutoCollectItems = false,
    InstantInteract = false,

    -- Troll & Fun
    ChatSpammer = false,
    SpamMessage = "Zaka Pure UI v3.0 - Ultimate Power!",
    SpamDelay = 2,
    Invisible = false,
    FlingMe = false,
    SoundSpammer = false,
    FakeLag = false,
    HeadlessMode = false,
    EmoteSpam = false,
    RainbowColor = false,
}

--==============================================================================--
--                 HỆ THỐNG CHẤT LỎNG, ĐỘ BÓNG & SỨC CĂNG BỀ MẬT                --
--==============================================================================--
local T_LIQUID_OPEN  = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_LIQUID_CLOSE = TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSION      = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING       = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_PILL         = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandId(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(MARKER, true)
pcall(function() ScreenGui.Parent = GuiParent end)
if not ScreenGui.Parent and PlayerGui then
    ScreenGui.Parent = PlayerGui
end

local GlassAccents = {}
local function DecorateTransparentGlass(target, radiusPx, strokePx, bgAlpha)
    target.Name = RandId(10)
    target.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
    target.BackgroundTransparency = bgAlpha or 0.44
    target.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandId(8)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = target

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandId(8)
    stroke.Thickness = strokePx or 1.35
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.22
    stroke.Parent = target

    local grad = Instance.new("UIGradient")
    grad.Name = RandId(8)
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
    sheen.Name = RandId(8)
    sheen.Size = UDim2.new(0.26, 0, 2.2, 0)
    sheen.Position = UDim2.new(-0.45, 0, -0.6, 0)
    sheen.Rotation = 24
    sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sheen.BackgroundTransparency = 0.89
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
        while target.Parent and ScreenGui.Parent do
            grad.Rotation = (grad.Rotation + 1.4) % 360
            pos = pos + 0.012
            if pos > 1.4 then pos = -0.45 end
            sheen.Position = UDim2.new(pos, 0, -0.6, 0)
            task.wait(0.025)
        end
    end)

    return corner, stroke
end

--==============================================================================--
--                  KHUNG DYNAMIC ISLAND CHẤT LỎNG + THÔNG BÁO TỨC THÌ        --
--==============================================================================--
local ISLAND_W, ISLAND_H = 148, 36
local ALERT_W, ALERT_H = 260, 44
local EXPAND_W, EXPAND_H = 536, 452
local TOP_OFFSET = 14

local isExpanded = false
local isMorphing = false
local activeSurface = "MAIN" -- "MAIN" | "DOORS"

local IslandShell = Instance.new("Frame")
IslandShell.Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
IslandShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
IslandShell.AnchorPoint = Vector2.new(0.5, 0)
IslandShell.Active = true
IslandShell.ClipsDescendants = true
IslandShell.ZIndex = 15
IslandShell.Parent = ScreenGui

local ShellCorner, ShellStroke = DecorateTransparentGlass(IslandShell, 28, 1.5, 0.38)

local WaveLayer = Instance.new("TextButton")
WaveLayer.Name = RandId(8)
WaveLayer.Size = UDim2.new(1, 0, 1, 0)
WaveLayer.BackgroundTransparency = 1
WaveLayer.Text = ""
WaveLayer.AutoButtonColor = false
WaveLayer.Active = true
WaveLayer.Visible = false
WaveLayer.ZIndex = 26
WaveLayer.Parent = IslandShell

local TensionRing = Instance.new("Frame")
TensionRing.Name = RandId(8)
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
    b.Name = RandId(6)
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
AlertLayer.Name = RandId(8)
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
StatusDot.Name = RandId(6)
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 6, 0.5, 0)
StatusDot.AnchorPoint = Vector2.new(0, 0.5)
StatusDot.BackgroundColor3 = Color3.fromRGB(115, 225, 255)
StatusDot.BorderSizePixel = 0
StatusDot.ZIndex = 30
StatusDot.Parent = AlertLayer
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local AlertCaption = Instance.new("TextLabel")
AlertCaption.Name = RandId(8)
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
ProgressBg.Name = RandId(8)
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
ProgressFill.Name = RandId(8)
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
            if Settings.SmartLowHpAlert and pct <= 25 and not lowHpWarned then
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
--          XUẤT HỒN / NHẬP HỒN (FLY CAM 360°), FLY MƯỢT & SPEED AN TOÀN       --
--==============================================================================--
local NoclipConn, SpeedConn, FlyConn, SoulConn, TouchTPConn, AutoClickConn, SpamConn, StrafeConn, WaterConn, SpiderConn, BhopConn, BringNPCConn, RadarConn
local BodyGyro, BodyVelocity
local SoulBodyAnchor = nil
local SoulBodyCFrame = nil
local SoulYaw = 0
local SoulPitch = -0.15
local SoulPos = Vector3.zero
local SoulDragId = nil
local SoulLastDragPos = nil
local ESPObjects = {}
local ChamsObjects = {}
local OriginalAmbient = Lighting.Ambient
local OriginalGravity = Workspace.Gravity

-- Kéo giữ xoay 360° khi đang Xuất Hồn (hỗ trợ cả cảm ứng và chuột)
UserInputService.InputBegan:Connect(function(inp, gp)
    if not Settings.SoulMode or gp then return end
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        SoulDragId = inp
        SoulLastDragPos = inp.Position
    end
end)

UserInputService.InputChanged:Connect(function(inp)
    if not Settings.SoulMode or inp ~= SoulDragId or not SoulLastDragPos then return end
    if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
        local dx = inp.Position.X - SoulLastDragPos.X
        local dy = inp.Position.Y - SoulLastDragPos.Y
        SoulLastDragPos = inp.Position
        SoulYaw = SoulYaw - dx * Settings.SoulSensitivity * 0.014
        SoulPitch = math.clamp(SoulPitch - dy * Settings.SoulSensitivity * 0.014, -1.48, 1.48)
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp == SoulDragId then
        SoulDragId = nil
        SoulLastDragPos = nil
    end
end)

local function ComputeSoulCFrame()
    local rot = CFrame.fromOrientation(SoulPitch, SoulYaw, 0)
    return CFrame.new(SoulPos) * rot
end

-- Xuất hồn (mở hồn bay 360°) & Nhập hồn (thu hồn về)
local SetSoulMode -- khai báo trước để gọi qua lại nếu cần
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
                SoulBodyAnchor.Name = RandId(10)
                SoulBodyAnchor.Size = Vector3.new(3, 4, 2)
                SoulBodyAnchor.Transparency = 1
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
            local startCFrame = (root and (root.CFrame * CFrame.new(0, 3.5, 6))) or cam.CFrame
            SoulPos = startCFrame.Position
            local _, yRot, xRot = startCFrame:ToOrientation()
            SoulYaw = yRot
            SoulPitch = math.clamp(xRot, -1.48, 1.48)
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

                -- Hỗ trợ xoay thêm bằng nút phải chuột nếu có
                if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                    local delta = UserInputService:GetMouseDelta()
                    SoulYaw = SoulYaw - delta.X * Settings.SoulSensitivity * 0.014
                    SoulPitch = math.clamp(SoulPitch - delta.Y * Settings.SoulSensitivity * 0.014, -1.48, 1.48)
                end

                local viewCF = ComputeSoulCFrame()
                local moveDir = Vector3.zero

                -- Joystick / MoveDirection từ Humanoid
                if h and h.MoveDirection.Magnitude > 0.02 then
                    local md = h.MoveDirection
                    local forward = viewCF.LookVector
                    local right = viewCF.RightVector
                    moveDir = moveDir + (forward * (-md.Z)) + (right * md.X)
                end

                -- Phím WASD / Mũi tên / Space / Ctrl
                if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                    moveDir = moveDir + viewCF.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                    moveDir = moveDir - viewCF.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                    moveDir = moveDir + viewCF.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputType:IsKeyDown(Enum.KeyCode.Left) then
                    moveDir = moveDir - viewCF.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                    moveDir = moveDir + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                    moveDir = moveDir - Vector3.new(0, 1, 0)
                end

                if moveDir.Magnitude > 0.01 then
                    SoulPos = SoulPos + (moveDir.Unit * Settings.SoulSpeed * math.min(dt, 0.05))
                end

                local nextCF = ComputeSoulCFrame()
                c.CFrame = c.CFrame:Lerp(nextCF, math.clamp(dt * 20, 0.2, 0.9))
            end)
        end)

        ShowSmartBanner("alert", "👻 Đã xuất hồn • Kéo màn hình xoay 360°", 2.0, nil, Color3.fromRGB(165, 195, 255))
    end)
end

local function ReturnSoulToBody(toSoulSpot)
    if SoulConn then SoulConn:Disconnect() SoulConn = nil end
    Settings.SoulMode = false
    SoulDragId = nil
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
            if toSoulSpot and SoulPos and SoulPos.Magnitude > 0.1 then
                root.CFrame = CFrame.new(SoulPos + Vector3.new(0, 2.5, 0))
            elseif SoulBodyCFrame then
                root.CFrame = SoulBodyCFrame + Vector3.new(0, 1.5, 0)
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

-- Fly mượt mà (không bị ngược LookVector, không gây rơi chết khi bật/tắt)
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
    BodyGyro.Name = RandId(8)
    BodyGyro.P = 9e4
    BodyGyro.D = 1200
    BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
    BodyGyro.cframe = root.CFrame
    BodyGyro.Parent = root

    BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.Name = RandId(8)
    BodyVelocity.velocity = Vector3.zero
    BodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
    BodyVelocity.P = 1250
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

        if c then
            local camCF = c.CFrame
            local lookFlat = Vector3.new(camCF.LookVector.X, camCF.LookVector.Y * 0.65, camCF.LookVector.Z)
            if lookFlat.Magnitude > 0.001 then lookFlat = lookFlat.Unit else lookFlat = Vector3.new(0, 0, -1) end
            local rightFlat = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
            if rightFlat.Magnitude > 0.001 then rightFlat = rightFlat.Unit else rightFlat = Vector3.new(1, 0, 0) end

            -- Trong Roblox, MoveDirection.Z âm là đẩy tới, dương là lùi; dùng trực tiếp theo hướng camera để không bao giờ bị ngược
            local md = h.MoveDirection
            local moveVec = Vector3.zero
            if md.Magnitude > 0.02 then
                moveVec = moveVec + (lookFlat * (-md.Z)) + (rightFlat * md.X)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                moveVec = moveVec + lookFlat
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                moveVec = moveVec - lookFlat
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
                moveVec = moveVec + rightFlat
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
                moveVec = moveVec - rightFlat
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveVec = moveVec + Vector3.new(0, 0.85, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveVec = moveVec - Vector3.new(0, 0.85, 0)
            end

            local desiredVel = (moveVec.Magnitude > 0.01) and (moveVec.Unit * Settings.FlySpeed) or Vector3.zero
            BodyVelocity.velocity = BodyVelocity.velocity:Lerp(desiredVel, math.clamp(dt * Settings.FlySmooth, 0.14, 0.88))

            local targetFacing = (moveVec.Magnitude > 0.05)
                and CFrame.lookAt(r.Position, r.Position + Vector3.new(moveVec.X, moveVec.Y * 0.35, moveVec.Z))
                or CFrame.lookAt(r.Position, r.Position + Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z))
            BodyGyro.cframe = BodyGyro.cframe:Lerp(targetFacing, math.clamp(dt * 14, 0.12, 0.75))
        end
    end)
end

local function SetFly(state)
    Settings.Fly = state
    if state then
        StartFlySafe()
    else
        StopFlyRig()
    end
end

-- Speed chạy an toàn (không gây die khi mới bật hoặc khi đang xuất hồn/rơi)
local function SetSpeed(state)
    Settings.Speed = state
    if SpeedConn then SpeedConn:Disconnect() SpeedConn = nil end
    if state then
        SpeedConn = RunService.Heartbeat:Connect(function()
            if not Settings.Speed or Settings.SoulMode then return end
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and not hum.Sit and not hum.PlatformStand then
                    if hum.WalkSpeed ~= Settings.SpeedValue then
                        hum.WalkSpeed = Settings.SpeedValue
                    end
                end
            end)
        end)
    else
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                hum.WalkSpeed = 16
            end
        end)
    end
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.35)
    if Settings.Speed then SetSpeed(true) end
    if Settings.Fly then StartFlySafe() end
end)

--==============================================================================--
--                            CÁC TÍNH NĂNG PHỤ TRỢ KHÁC                         --
--==============================================================================--
local function SetNoclip(state)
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
                            root.CFrame = myRoot.CFrame * CFrame.new(0, 0, -4)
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
        if not char then return end
        if state then
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local a0 = Instance.new("Attachment", root)
            a0.Name = "TrailA0"
            a0.Position = Vector3.new(0, -2.2, 0)
            local a1 = Instance.new("Attachment", root)
            a1.Name = "TrailA1"
            a1.Position = Vector3.new(0, -2.0, 0)
            local trail = Instance.new("Trail")
            trail.Name = "PlayerGlowTrail"
            trail.Attachment0 = a0
            trail.Attachment1 = a1
            trail.Lifetime = 0.8
            trail.Color = ColorSequence.new(Color3.fromRGB(0, 180, 255), Color3.fromRGB(255, 0, 220))
            trail.Transparency = NumberSequence.new(0.1, 1)
            trail.Parent = char
        else
            if char:FindFirstChild("PlayerGlowTrail") then char.PlayerGlowTrail:Destroy() end
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                if root:FindFirstChild("TrailA0") then root.TrailA0:Destroy() end
                if root:FindFirstChild("TrailA1") then root.TrailA1:Destroy() end
            end
        end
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
                local bestPlr, bestD = nil, 120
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
        if hum and hum.Health > 0 and Settings.HighJump and not Settings.SoulMode then
            hum.JumpPower = Settings.JumpPower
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

        if Settings.SmartCrowdFPS and #Players:GetPlayers() >= 14 then
            Lighting.GlobalShadows = false
        end
    end)
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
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

local hasDrawing = pcall(function() return Drawing and Drawing.new end)
local FOVCircle, CrosshairVertical, CrosshairHorizontal
if hasDrawing then
    pcall(function()
        FOVCircle = Drawing.new("Circle")
        FOVCircle.Thickness = 1.5
        FOVCircle.NumSides = 64
        FOVCircle.Radius = Settings.AimbotFOV
        FOVCircle.Filled = false
        FOVCircle.Visible = false
        FOVCircle.Color = Color3.fromRGB(0, 180, 255)
        CrosshairVertical = Drawing.new("Line")
        CrosshairHorizontal = Drawing.new("Line")
    end)
end

local function GetClosestPlayerHead()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local closestHead, shortestDist = nil, Settings.AimbotFOV
    local centerScreen = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closestHead = head
                    end
                end
            end
        end
    end
    return closestHead
end

if hookmetamethod and newcclosure and checkcaller then
    pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if not checkcaller() and Settings.SilentAim and self == LocalPlayer:GetMouse() and tostring(key) == "Hit" then
                local targetHead = GetClosestPlayerHead()
                if targetHead then return targetHead.CFrame end
            end
            return oldIndex(self, key)
        end))
    end)
end

RunService.RenderStepped:Connect(function()
    pcall(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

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
            local targetHead = GetClosestPlayerHead()
            if targetHead then
                cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, targetHead.Position), Settings.AimbotSmooth)
            end
        end

        if Settings.SpinBot and not Settings.SoulMode and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Settings.SpinSpeed), 0)
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if Settings.Chams then
                    if not ChamsObjects[plr] then
                        local hl = Instance.new("Highlight")
                        hl.Name = "ZakaChams"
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
--       KÉO GIỮ LÊN XUỐNG (HOLD-DRAG) CHO TAB & CHỨC NĂNG TRONG DYNAMIC ISLAND --
--==============================================================================--
local BodyHost = Instance.new("Frame")
BodyHost.Name = RandId(8)
BodyHost.Size = UDim2.new(1, 0, 1, 0)
BodyHost.BackgroundTransparency = 1
BodyHost.Visible = true
BodyHost.ZIndex = 16
BodyHost.Parent = IslandShell

-- Kéo giữ (hold-drag) trực tiếp theo ngón tay/chuột: chỉ cuộn khi kéo vượt ngưỡng giữ (6px)
local function EnableHoldDrag(scrollFrame, horizontalAxis)
    local activeInput = nil
    local anchorScreenPos = nil
    local anchorCanvasPos = nil
    local holdingScroll = false

    scrollFrame.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            activeInput = inp
            anchorScreenPos = inp.Position
            anchorCanvasPos = scrollFrame.CanvasPosition
            holdingScroll = false
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if activeInput and inp == activeInput and anchorScreenPos then
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                local delta = inp.Position - anchorScreenPos
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
                    holdingScroll = true
                end
                if holdingScroll then
                    local maxX = math.max(0, scrollFrame.AbsoluteCanvasSize.X - scrollFrame.AbsoluteSize.X)
                    local maxY = math.max(0, scrollFrame.AbsoluteCanvasSize.Y - scrollFrame.AbsoluteSize.Y)
                    if horizontalAxis then
                        local nx = math.clamp(anchorCanvasPos.X - delta.X * 1.15, 0, maxX)
                        scrollFrame.CanvasPosition = Vector2.new(nx, scrollFrame.CanvasPosition.Y)
                    else
                        local ny = math.clamp(anchorCanvasPos.Y - delta.Y * 1.15, 0, maxY)
                        scrollFrame.CanvasPosition = Vector2.new(scrollFrame.CanvasPosition.X, ny)
                    end
                end
            end
        end
    end)

    local function ReleaseHold(inp)
        if inp == activeInput then
            activeInput = nil
            anchorScreenPos = nil
            anchorCanvasPos = nil
            holdingScroll = false
        end
    end
    scrollFrame.InputEnded:Connect(ReleaseHold)
    UserInputService.InputEnded:Connect(ReleaseHold)
end

-- Hàng dọc bên trái (glass bo góc tròn trong suốt, kéo giữ lên xuống mượt)
local LeftMenuRail = Instance.new("ScrollingFrame")
LeftMenuRail.Name = RandId(8)
LeftMenuRail.Size = UDim2.new(0, 86, 1, -20)
LeftMenuRail.Position = UDim2.new(0, 10, 0, 10)
LeftMenuRail.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
LeftMenuRail.BackgroundTransparency = 0.56
LeftMenuRail.ScrollBarThickness = 2
LeftMenuRail.CanvasSize = UDim2.new(0, 0, 0, 0)
LeftMenuRail.AutomaticCanvasSize = Enum.AutomaticSize.Y
LeftMenuRail.ZIndex = 18
LeftMenuRail.Parent = BodyHost
Instance.new("UICorner", LeftMenuRail).CornerRadius = UDim.new(0, 18)
local railStroke = Instance.new("UIStroke")
railStroke.Color = Color3.fromRGB(145, 225, 255)
railStroke.Thickness = 1.2
railStroke.Transparency = 0.35
railStroke.Parent = LeftMenuRail
EnableHoldDrag(LeftMenuRail, false)

local LeftRailLayout = Instance.new("UIListLayout")
LeftRailLayout.Padding = UDim.new(0, 7)
LeftRailLayout.SortOrder = Enum.SortOrder.LayoutOrder
LeftRailLayout.Parent = LeftMenuRail

local ContentHost = Instance.new("Frame")
ContentHost.Name = RandId(8)
ContentHost.Size = UDim2.new(1, -108, 1, -20)
ContentHost.Position = UDim2.new(0, 102, 0, 10)
ContentHost.BackgroundTransparency = 1
ContentHost.ClipsDescendants = true
ContentHost.ZIndex = 17
ContentHost.Parent = BodyHost

local TopStrip = Instance.new("Frame")
TopStrip.Name = RandId(8)
TopStrip.Size = UDim2.new(1, 0, 0, 34)
TopStrip.Position = UDim2.new(0, 0, 0, 0)
TopStrip.BackgroundTransparency = 1
TopStrip.ZIndex = 19
TopStrip.Parent = ContentHost

local ModePill = Instance.new("Frame")
ModePill.Size = UDim2.new(0, 198, 1, 0)
ModePill.Position = UDim2.new(0, 0, 0, 0)
ModePill.ZIndex = 19
ModePill.Parent = TopStrip
DecorateTransparentGlass(ModePill, 99, 1.2, 0.48)

local ModeLabel = Instance.new("TextLabel")
ModeLabel.Size = UDim2.new(1, -12, 1, 0)
ModeLabel.Position = UDim2.new(0, 6, 0, 0)
ModeLabel.BackgroundTransparency = 1
ModeLabel.Text = "ZAKA v3.0 // LIQUID GLASS"
ModeLabel.Font = Enum.Font.GothamBlack
ModeLabel.TextSize = 10
ModeLabel.TextColor3 = Color3.fromRGB(245, 250, 255)
ModeLabel.ZIndex = 20
ModeLabel.Parent = ModePill

-- Nút hiệu ứng con cá đóng / mở
local FishToggleBtn = Instance.new("TextButton")
FishToggleBtn.Name = RandId(8)
FishToggleBtn.Size = UDim2.new(0, 90, 1, 0)
FishToggleBtn.Position = UDim2.new(1, 0, 0, 0)
FishToggleBtn.AnchorPoint = Vector2.new(1, 0)
FishToggleBtn.Text = ""
FishToggleBtn.AutoButtonColor = false
FishToggleBtn.ZIndex = 20
FishToggleBtn.Parent = TopStrip
local fishCorner, fishStroke = DecorateTransparentGlass(FishToggleBtn, 99, 1.3, 0.44)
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
FishActionText.Text = "Đóng"
FishActionText.Font = Enum.Font.GothamBold
FishActionText.TextSize = 10
FishActionText.TextColor3 = Color3.fromRGB(240, 250, 255)
FishActionText.ZIndex = 22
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

--==============================================================================--
--       MENU CHÍNH (TOÀN BỘ 7 TAB & KỸ NĂNG MỚI KHÔNG LẶP LẠI)               --
--==============================================================================--
local MainPanel = Instance.new("Frame")
MainPanel.Name = RandId(8)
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
DecorateTransparentGlass(SearchBoxShell, 99, 1.15, 0.52)

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -16, 1, 0)
SearchInput.Position = UDim2.new(0, 10, 0, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.PlaceholderText = "🔍 Tìm chức năng Zaka v3.0..."
SearchInput.PlaceholderColor3 = Color3.fromRGB(155, 175, 205)
SearchInput.Text = ""
SearchInput.TextColor3 = Color3.fromRGB(245, 250, 255)
SearchInput.Font = Enum.Font.Gotham
SearchInput.TextSize = 11
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.ClearTextOnFocus = false
SearchInput.ZIndex = 20
SearchInput.Parent = SearchBoxShell

-- Thanh tab ngang kéo giữ lên/xuống-ngang + glass bo góc tròn trong suốt
local TopTabsBar = Instance.new("ScrollingFrame")
TopTabsBar.Name = RandId(8)
TopTabsBar.Size = UDim2.new(1, 0, 0, 32)
TopTabsBar.Position = UDim2.new(0, 0, 0, 35)
TopTabsBar.BackgroundColor3 = Color3.fromRGB(16, 23, 38)
TopTabsBar.BackgroundTransparency = 0.58
TopTabsBar.ScrollBarThickness = 0
TopTabsBar.CanvasSize = UDim2.new(0, 0, 0, 0)
TopTabsBar.AutomaticCanvasSize = Enum.AutomaticSize.X
TopTabsBar.ZIndex = 19
TopTabsBar.Parent = MainPanel
Instance.new("UICorner", TopTabsBar).CornerRadius = UDim.new(1, 0)
local topBarStroke = Instance.new("UIStroke")
topBarStroke.Color = Color3.fromRGB(130, 225, 255)
topBarStroke.Thickness = 1.1
topBarStroke.Transparency = 0.35
topBarStroke.Parent = TopTabsBar
EnableHoldDrag(TopTabsBar, true)

local TopTabsLayout = Instance.new("UIListLayout")
TopTabsLayout.FillDirection = Enum.FillDirection.Horizontal
TopTabsLayout.Padding = UDim.new(0, 6)
TopTabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
TopTabsLayout.Parent = TopTabsBar

local PagesContainer = Instance.new("Frame")
PagesContainer.Name = RandId(8)
PagesContainer.Size = UDim2.new(1, 0, 1, -74)
PagesContainer.Position = UDim2.new(0, 0, 0, 73)
PagesContainer.BackgroundTransparency = 1
PagesContainer.ClipsDescendants = true
PagesContainer.ZIndex = 18
PagesContainer.Parent = MainPanel

local TabsMeta = {
    {Name = "Combat", Icon = "⚔"},
    {Name = "Hitbox", Icon = "🎯"},
    {Name = "Visual", Icon = "✦"},
    {Name = "Player", Icon = "◉"},
    {Name = "World",  Icon = "◈"},
    {Name = "Troll",  Icon = "⚡"},
    {Name = "Setting",Icon = "⚙"},
}

local TabBtns = {}
local TabPages = {}
local CardsList = {}
local CurrentTabIdx = 1

local function MakeLiquidCard(parent, titleText, defaultState, callback, buildSubInputs)
    local baseH = 42
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -4, 0, baseH)
    card.ClipsDescendants = true
    card.ZIndex = 20
    card.Parent = parent

    local cCorner, cStroke = DecorateTransparentGlass(card, 16, 1.15, 0.54)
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
    lbl.Text = titleText .. (buildSubInputs and "  ▾" or "")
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

    hitArea.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(cScale, T_TENSION, {Scale = 1.03}):Play()
            TweenService:Create(cCorner, T_TENSION, {CornerRadius = UDim.new(0, 21)}):Play()
            TweenService:Create(cStroke, T_TENSION, {Transparency = 0.05}):Play()
        end
    end)

    hitArea.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(cScale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(cCorner, T_SPRING, {CornerRadius = UDim.new(0, 16)}):Play()
            TweenService:Create(cStroke, T_SPRING, {Transparency = 0.22}):Play()
        end
    end)

    swBg.MouseButton1Click:Connect(function()
        enabled = not enabled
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
            Size = UDim2.new(1, -4, 0, expandedCard and fullH or baseH)
        }):Play()
    end)

    table.insert(CardsList, {Frame = card, Key = titleText:lower(), Page = parent})
    return card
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
    local _, tStr = DecorateTransparentGlass(tBtn, 99, 1.15, 0.56)

    local pg = Instance.new("ScrollingFrame")
    pg.Name = RandId(8)
    pg.Size = UDim2.new(1, 0, 1, 0)
    pg.BackgroundTransparency = 1
    pg.ScrollBarThickness = 2
    pg.ScrollBarImageColor3 = Color3.fromRGB(130, 220, 255)
    pg.Visible = (idx == 1)
    pg.CanvasSize = UDim2.new(0, 0, 0, 0)
    pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pg.ZIndex = 19
    pg.Parent = PagesContainer
    EnableHoldDrag(pg, false)

    local pgLayout = Instance.new("UIListLayout")
    pgLayout.Padding = UDim.new(0, 7)
    pgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pgLayout.Parent = pg

    if idx == 1 then -- COMBAT (kỹ năng không lặp lại)
        MakeLiquidCard(pg, "Aimbot Lock Head", false, function(v) Settings.Aimbot = v end, function(sub)
            return MakeSubBox(sub, "FOV Vòng tròn Aim (20 - 500):", Settings.AimbotFOV, function(txt)
                local n = tonumber(txt)
                if n then Settings.AimbotFOV = math.clamp(n, 20, 500) if FOVCircle then FOVCircle.Radius = Settings.AimbotFOV end end
            end)
        end)
        MakeLiquidCard(pg, "Silent Aim Engine", false, function(v) Settings.SilentAim = v end)
        MakeLiquidCard(pg, "Auto Clicker / Fast Attack", false, function(v) SetAutoClicker(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ Click (giây, 0.01 - 1):", Settings.ClickDelay, function(txt)
                local n = tonumber(txt)
                if n then Settings.ClickDelay = math.clamp(n, 0.01, 1) end
            end)
        end)
        MakeLiquidCard(pg, "Target Strafe (Xoay vòng địch)", false, function(v) SetTargetStrafe(v) end)
        MakeLiquidCard(pg, "Radar Kẻ Địch Gần Nhất", false, function(v) SetClosestEnemyRadar(v) end)
        MakeLiquidCard(pg, "Lướt Né Đòn Nhanh (Dash)", false, function(v)
            Settings.AutoDodgeDash = v
            if v then
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if root then root.CFrame = root.CFrame * CFrame.new(-10, 0, 4) end
                end)
            end
        end)
        MakeLiquidCard(pg, "TriggerBot (Tự bắn khi rê trúng)", false, function(v) Settings.TriggerBot = v end)
        MakeLiquidCard(pg, "KillAura (Chém tự động xung quanh)", false, function(v) Settings.KillAura = v end)
        MakeLiquidCard(pg, "Auto Block (Tự đỡ đòn)", false, function(v) Settings.AutoBlock = v end)
        MakeLiquidCard(pg, "Fast Attack (Đánh siêu tốc)", false, function(v) Settings.FastAttack = v end)
        MakeLiquidCard(pg, "Auto Skill Spammer", false, function(v) Settings.AutoSkill = v end)
        MakeLiquidCard(pg, "Anti Aim / Spinbot Combat", false, function(v) Settings.SpinBot = v end)
        MakeLiquidCard(pg, "Wallbang Bullet Assist", false, function(v) Settings.Wallbang = v end)
        MakeLiquidCard(pg, "No Recoil Gun Mod", false, function(v) Settings.NoRecoil = v end)
        MakeLiquidCard(pg, "No Spread Gun Mod", false, function(v) Settings.NoSpread = v end)
        MakeLiquidCard(pg, "Instant Reload Assist", false, function(v) Settings.InstantReload = v end)
        MakeLiquidCard(pg, "Infinite Ammo Assist", false, function(v) Settings.InfiniteAmmo = v end)
        MakeLiquidCard(pg, "Damage Multiplier Assist", false, function(v) Settings.DamageBoost = v end)
        MakeLiquidCard(pg, "One Hit KO Assist", false, function(v) Settings.OneHitAssist = v end)
        MakeLiquidCard(pg, "Auto Parry / Counter", false, function(v) Settings.AutoParry = v end)

    elseif idx == 2 then -- HITBOX (kỹ năng không lặp lại)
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
        MakeLiquidCard(pg, "Mở rộng Hitbox Tay Chân (Limb)", false, function(v) Settings.HitboxLimb = v end)
        MakeLiquidCard(pg, "Mở rộng Hitbox RootPart", false, function(v) Settings.HitboxRoot = v end)
        MakeLiquidCard(pg, "Độ trong suốt Hitbox (0.5)", false, function(v) Settings.HitboxTransparent = v and 0.5 or 0 end)
        MakeLiquidCard(pg, "Team Check Hitbox", false, function(v) Settings.HitboxTeamCheck = v end)
        MakeLiquidCard(pg, "Auto Update Hitbox Loop", true, function(v) Settings.HitboxAutoUpdate = v end)
        MakeLiquidCard(pg, "Viền sáng vùng Hitbox", false, function(v) Settings.HitboxHighlight = v; Settings.Chams = v end)
        MakeLiquidCard(pg, "Reset Mọi Hitbox Về Mặc Định", false, function(v)
            Settings.HitboxHead = false; Settings.HitboxTorso = false; Settings.HitboxWeapon = false; Settings.HitboxLimb = false; Settings.HitboxRoot = false
        end)

    elseif idx == 3 then -- VISUAL (kỹ năng không lặp lại)
        MakeLiquidCard(pg, "ESP Box (Khung người chơi)", false, function(v) Settings.ESP = v end, function(sub)
            return MakeSubBox(sub, "Khoảng cách tối đa ESP (mét):", Settings.ESPMaxDist, function(txt)
                local n = tonumber(txt)
                if n then Settings.ESPMaxDist = n end
            end)
        end)
        MakeLiquidCard(pg, "Chams Wallhack Fill Color", false, function(v) Settings.Chams = v end)
        MakeLiquidCard(pg, "Custom Crosshair (Tâm ngắm)", false, function(v) Settings.CustomCrosshair = v end, function(sub)
            return MakeSubBox(sub, "Kích thước tâm ngắm (4 - 40):", Settings.CrosshairSize, function(txt)
                local n = tonumber(txt)
                if n then Settings.CrosshairSize = math.clamp(n, 4, 40) end
            end)
        end)
        MakeLiquidCard(pg, "Glow Trail (Vệt sáng sau lưng)", false, function(v) SetGlowTrail(v) end)
        MakeLiquidCard(pg, "Fullbright (Sáng rực bản đồ)", false, function(v) Settings.Fullbright = v end)
        MakeLiquidCard(pg, "FOV Changer (Đổi góc nhìn)", false, function(v) Settings.FOVChanger = v end, function(sub)
            return MakeSubBox(sub, "Góc nhìn FOV (50 - 120):", Settings.FOVValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.FOVValue = math.clamp(n, 50, 120) end
            end)
        end)
        MakeLiquidCard(pg, "Tự Tối Ưu FPS Khi Đông Người", false, function(v) Settings.SmartCrowdFPS = v end)
        MakeLiquidCard(pg, "Viền Kính Đổi Màu Theo Thông Báo", true, function(v) Settings.ReactiveGlassColor = v end)
        MakeLiquidCard(pg, "ESP Tên người chơi", true, function(v) Settings.ESPName = v end)
        MakeLiquidCard(pg, "ESP Thanh máu mục tiêu", true, function(v) Settings.ESPHealth = v end)
        MakeLiquidCard(pg, "ESP Khoảng cách (m)", true, function(v) Settings.ESPDistance = v end)
        MakeLiquidCard(pg, "Chams Xanh Ngọc", false, function(v) Settings.ChamsColor = Color3.fromRGB(0, 235, 190); Settings.Chams = v end)
        MakeLiquidCard(pg, "Chams Đỏ Cảnh Báo", false, function(v) Settings.ChamsColor = Color3.fromRGB(255, 85, 110); Settings.Chams = v end)
        MakeLiquidCard(pg, "Xóa sương mù bản đồ", false, function(v)
            pcall(function() Lighting.FogEnd = v and 1e6 or 1000 end)
        end)
        MakeLiquidCard(pg, "Tăng tương phản hình ảnh", false, function(v)
            pcall(function() Lighting.ExposureCompensation = v and 0.35 or 0 end)
        end)

    elseif idx == 4 then -- PLAYER (Xuất hồn / Nhập hồn + Fly 360 + Speed an toàn)
        MakeLiquidCard(pg, "Xuất Hồn / Nhập Hồn (Fly Cam 360°)", false, function(v) SetSoulMode(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ bay hồn (10 - 250):", Settings.SoulSpeed, function(txt)
                local n = tonumber(txt)
                if n then Settings.SoulSpeed = math.clamp(n, 10, 250) end
            end)
        end)
        MakeLiquidCard(pg, "Nhập Hồn Tại Vị Trí Hồn Đang Đứng", false, function(v)
            if v then ReturnSoulToBody(true) end
        end)
        MakeLiquidCard(pg, "Nhập Hồn Về Lại Xác Cũ", false, function(v)
            if v then ReturnSoulToBody(false) end
        end)
        MakeLiquidCard(pg, "Fly Mode Mượt (Không Ngược, An Toàn)", false, function(v) SetFly(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ bay Fly (5 - 240):", Settings.FlySpeed, function(txt)
                local n = tonumber(txt)
                if n then Settings.FlySpeed = math.clamp(n, 5, 240) end
            end)
        end)
        MakeLiquidCard(pg, "Speed Walk An Toàn (Max 500)", false, function(v) SetSpeed(v) end, function(sub)
            return MakeSubBox(sub, "Tốc độ chạy (16 - 500):", Settings.SpeedValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.SpeedValue = math.clamp(n, 16, 500) end
            end)
        end)
        MakeLiquidCard(pg, "Cảnh Báo Thông Minh Khi Máu <= 25%", true, function(v) Settings.SmartLowHpAlert = v end)
        MakeLiquidCard(pg, "Noclip (Đi xuyên tường)", false, function(v) SetNoclip(v) end)
        MakeLiquidCard(pg, "Infinite Jump (Nhảy vô tận)", false, function(v) Settings.InfiniteJump = v end)
        MakeLiquidCard(pg, "High Jump (Nhảy cao)", false, function(v) Settings.HighJump = v end, function(sub)
            return MakeSubBox(sub, "Độ cao nhảy (50 - 500):", Settings.JumpPower, function(txt)
                local n = tonumber(txt)
                if n then Settings.JumpPower = math.clamp(n, 50, 500) end
            end)
        end)
        MakeLiquidCard(pg, "Bunny Hop (Bhop)", false, function(v) Settings.Bhop = v end)
        MakeLiquidCard(pg, "Spider Climb (Bám tường)", false, function(v) SetSpiderClimb(v) end)
        MakeLiquidCard(pg, "Jesus Mode (Đi trên nước)", false, function(v) SetWaterWalk(v) end)
        MakeLiquidCard(pg, "SpinBot Player", false, function(v) Settings.SpinBot = v end)
        MakeLiquidCard(pg, "Chống ngã / Anti Ragdoll", false, function(v)
            Settings.AntiRagdoll = v
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not v) hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not v) end
            end)
        end)
        MakeLiquidCard(pg, "Lướt Nhanh Về Phía Trước", false, function(v)
            Settings.SuperDash = v
            if v and not Settings.SoulMode then
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if root then root.CFrame = root.CFrame + root.CFrame.LookVector * 14 end
                end)
            end
        end)

    elseif idx == 5 then -- WORLD (kỹ năng không lặp lại)
        MakeLiquidCard(pg, "Touch TP (Chạm đâu Tele đó)", false, function(v) SetTouchTP(v) end)
        MakeLiquidCard(pg, "Bring NPC / Quái lại gần", false, function(v) SetBringNPC(v) end)
        MakeLiquidCard(pg, "Gravity Modifier (Chỉnh trọng lực)", false, function(v) Settings.GravityMod = v end, function(sub)
            return MakeSubBox(sub, "Trọng lực (0 - 500):", Settings.GravityValue, function(txt)
                local n = tonumber(txt)
                if n then Settings.GravityValue = math.clamp(n, 0, 500) end
            end)
        end)
        MakeLiquidCard(pg, "Anti Void", false, function(v) Settings.AntiVoid = v end)
        MakeLiquidCard(pg, "Instant Interact (Hold = 0)", false, function(v)
            Settings.InstantInteract = v
            if v then
                pcall(function()
                    for _, pr in ipairs(Workspace:GetDescendants()) do
                        if pr:IsA("ProximityPrompt") then pr.HoldDuration = 0 end
                    end
                end)
            end
        end)
        MakeLiquidCard(pg, "Auto Collect Prompts Gần", false, function(v)
            Settings.AutoCollectItems = v
            if v then
                pcall(function()
                    for _, pr in ipairs(Workspace:GetDescendants()) do
                        if pr:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(pr) end) end
                    end
                end)
            end
        end)
        MakeLiquidCard(pg, "Chỉnh giờ Ban Ngày (14h)", false, function(v) if v then pcall(function() Lighting.ClockTime = 14 end) end end)
        MakeLiquidCard(pg, "Chỉnh giờ Ban Đêm (0h)", false, function(v) if v then pcall(function() Lighting.ClockTime = 0 end) end end)
        MakeLiquidCard(pg, "Server Rejoin Nhanh", false, function(v)
            if v then pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end
        end)
        MakeLiquidCard(pg, "Nâng Người Chơi Thoát Vực (+20 Studs)", false, function(v)
            if v and not Settings.SoulMode then
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if root then root.CFrame = root.CFrame + Vector3.new(0, 20, 0) end
                end)
            end
        end)

    elseif idx == 6 then -- TROLL (kỹ năng không lặp lại)
        MakeLiquidCard(pg, "Spam Chat Tự Động", false, function(v) SetChatSpammer(v) end, function(sub)
            return MakeSubBox(sub, "Nội dung chat spam:", Settings.SpamMessage, function(txt)
                if txt ~= "" then Settings.SpamMessage = txt end
            end)
        end)
        MakeLiquidCard(pg, "Invisible (Tàng hình nhân vật)", false, function(v)
            Settings.Invisible = v
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") or p:IsA("Decal") then
                            p.Transparency = v and 1 or 0
                        end
                    end
                end
            end)
        end)
        MakeLiquidCard(pg, "Fling Player Xung Quanh", false, function(v)
            Settings.FlingMe = v
            pcall(function()
                local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if root then root.AssemblyAngularVelocity = v and Vector3.new(0, 999, 0) or Vector3.zero end
            end)
        end)
        MakeLiquidCard(pg, "Sound Audio Spammer", false, function(v)
            Settings.SoundSpammer = v
            if v then
                pcall(function()
                    for _, s in ipairs(Workspace:GetDescendants()) do
                        if s:IsA("Sound") and not s.Playing then pcall(function() s:Play() end) end
                    end
                end)
            end
        end)
        MakeLiquidCard(pg, "Fake Lag Network", false, function(v)
            Settings.FakeLag = v
            pcall(function()
                local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if root and not Settings.SoulMode then root.Anchored = v end
            end)
        end)
        MakeLiquidCard(pg, "Headless Character Effect", false, function(v)
            Settings.HeadlessMode = v
            pcall(function()
                local head = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
                if head then head.Transparency = v and 1 or 0 end
            end)
        end)
        MakeLiquidCard(pg, "Nhảy /e dance", false, function(v) if v then pcall(function() Players:Chat("/e dance") end) end end)
        MakeLiquidCard(pg, "Nhảy /e laugh", false, function(v) if v then pcall(function() Players:Chat("/e laugh") end) end end)
        MakeLiquidCard(pg, "Đổi Màu Cầu Vồng Nhân Vật", false, function(v)
            Settings.RainbowColor = v
            if v then
                pcall(function()
                    for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
                        if p:IsA("BasePart") then p.Color = Color3.fromHSV(os.clock() % 1, 0.85, 1) end
                    end
                end)
            end
        end)
        MakeLiquidCard(pg, "Reset Mọi Hiệu Ứng Troll", false, function(v)
            if v then
                Settings.ChatSpammer = false; Settings.Invisible = false; Settings.FlingMe = false; Settings.FakeLag = false
                pcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if root then root.Anchored = false; root.AssemblyAngularVelocity = Vector3.zero end
                end)
            end
        end)

    elseif idx == 7 then -- SETTING (cài đặt & kiểm thử thông báo)
        MakeLiquidCard(pg, "Đổi kích thước Dynamic Island", false, nil, function(sub)
            return MakeSubBox(sub, "W, H (mặc định: 536, 452):", "536, 452", function(txt)
                local s = string.split(txt, ",")
                if #s >= 2 and isExpanded then
                    EXPAND_W = math.clamp(tonumber(s[1]) or 536, 380, 760)
                    EXPAND_H = math.clamp(tonumber(s[2]) or 452, 320, 660)
                    TweenService:Create(IslandShell, T_SPRING, {
                        Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H)
                    }):Play()
                end
            end)
        end)
        MakeLiquidCard(pg, "Test thông báo % HP trên Island", false, function(v)
            if v then ShowSmartBanner("hp", "Máu còn 45% HP", 2.2, 0.45, Color3.fromRGB(255, 195, 75)) end
        end)
        MakeLiquidCard(pg, "Test thông báo Hạ Gục trên Island", false, function(v)
            if v then ShowSmartBanner("kill", "⚔ Đã hạ gục mục tiêu", 2.2, nil, Color3.fromRGB(95, 240, 165)) end
        end)
        MakeLiquidCard(pg, "Test đếm ngược hồi sinh", false, function(v)
            if v then BeginDeathCountdown() end
        end)
        MakeLiquidCard(pg, "Xoá Giao Diện (Unload UI)", false, function(v)
            if v then
                SetSoulMode(false)
                SetFly(false)
                SetSpeed(false)
                pcall(function() ScreenGui:Destroy() end)
            end
        end)
    end

    table.insert(TabBtns, {btn = tBtn, stroke = tStr})
    table.insert(TabPages, pg)
end

local function SelectTab(newIdx)
    if newIdx == CurrentTabIdx then return end
    local prev = TabBtns[CurrentTabIdx]
    local curr = TabBtns[newIdx]

    TweenService:Create(prev.btn, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, 76, 1, -4),
        BackgroundTransparency = 0.56,
        TextColor3 = Color3.fromRGB(180, 198, 224)
    }):Play()
    TweenService:Create(prev.stroke, TweenInfo.new(0.2), {Transparency = 0.35}):Play()

    TweenService:Create(curr.btn, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 88, 1, -2),
        BackgroundTransparency = 0.28,
        TextColor3 = Color3.new(1, 1, 1)
    }):Play()
    TweenService:Create(curr.stroke, TweenInfo.new(0.24), {Transparency = 0.05}):Play()

    TabPages[CurrentTabIdx].Visible = false
    TabPages[newIdx].Visible = true
    CurrentTabIdx = newIdx
    SearchInput.Text = ""
end

for i, item in ipairs(TabBtns) do
    item.btn.MouseButton1Click:Connect(function()
        SelectTab(i)
    end)
end
TabBtns[1].btn.Size = UDim2.new(0, 88, 1, -2)
TabBtns[1].btn.BackgroundTransparency = 0.28
TabBtns[1].btn.TextColor3 = Color3.new(1, 1, 1)
TabBtns[1].stroke.Transparency = 0.05

SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(SearchInput.Text)
    for _, entry in ipairs(CardsList) do
        if entry.Page.Visible then
            entry.Frame.Visible = (q == "" or string.find(entry.Key, q, 1, true) ~= nil)
        end
    end
end)

--==============================================================================--
--       MODULE DOORS TRONG CÙNG DYNAMIC ISLAND (ESP CỬA ĐÚNG + ITEM + QUÁI)   --
--==============================================================================--
local DoorsPanel = Instance.new("ScrollingFrame")
DoorsPanel.Name = RandId(8)
DoorsPanel.Size = UDim2.new(1, 0, 1, -40)
DoorsPanel.Position = UDim2.new(0, 0, 0, 40)
DoorsPanel.BackgroundTransparency = 1
DoorsPanel.ScrollBarThickness = 2
DoorsPanel.ScrollBarImageColor3 = Color3.fromRGB(130, 220, 255)
DoorsPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
DoorsPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
DoorsPanel.Visible = false
DoorsPanel.ZIndex = 18
DoorsPanel.Parent = ContentHost
EnableHoldDrag(DoorsPanel, false)

local DoorsListLayout = Instance.new("UIListLayout")
DoorsListLayout.Padding = UDim.new(0, 7)
DoorsListLayout.SortOrder = Enum.SortOrder.LayoutOrder
DoorsListLayout.Parent = DoorsPanel

local espFolder = Instance.new("Folder")
espFolder.Name = RandId(10)
espFolder.Parent = ScreenGui

local doorEspOn, itemEspOn, entityEspOn, entityAlertOn = false, false, false, false
local alertedMobs = {}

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
    SkeletonKey = true, Bandage = true, Shakelight = true, LaserPointer = true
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
            or string.find(low, "vitamin") or string.find(low, "lockpick") or string.find(low, "crucifix") then
            return true
        end
    end
    return false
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
MakeLiquidCard(DoorsPanel, "ESP Quái", false, function(v) entityEspOn = v end)
MakeLiquidCard(DoorsPanel, "Thông báo quái đến", false, function(v)
    entityAlertOn = v
    if v then ShowSmartBanner("alert", "Đã bật cảnh báo quái DOORS", 1.8, nil, Color3.fromRGB(255, 195, 80)) end
end)

--==============================================================================--
--       HỘP XÁC NHẬN CHUYỂN MENU TRÊN HÀNG DỌC TRÁI (KHÔNG MỞ CHỒNG MENU)    --
--==============================================================================--
local ConfirmBox = Instance.new("Frame")
ConfirmBox.Name = RandId(8)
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
                ModeLabel.Text = "ZAKA v3.0 // LIQUID GLASS"
                MainPanel.Visible = true
            elseif targetMode == "DOORS" then
                ModeLabel.Text = "DOORS // LIQUID GLASS"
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
    b.Size = UDim2.new(1, -6, 0, 38)
    b.Text = shortTitle
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10.5
    b.TextColor3 = Color3.fromRGB(245, 250, 255)
    b.AutoButtonColor = false
    b.ZIndex = 19
    b.Parent = LeftMenuRail
    local rCorner, rStroke = DecorateTransparentGlass(b, 16, 1.2, 0.50)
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

AddLeftRailBtn("Zaka v3", "MAIN", "Menu Chính Zaka v3.0")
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

    TweenService:Create(FishBody, T_SPRING, {Size = UDim2.new(0, 22, 0, 14), Position = UDim2.new(0, 22, 0.5, 0)}):Play()
    TweenService:Create(ShellCorner, T_LIQUID_OPEN, {CornerRadius = UDim.new(0, 28)}):Play()
    local tw = TweenService:Create(IslandShell, T_LIQUID_OPEN, {
        Size = UDim2.new(0, EXPAND_W, 0, EXPAND_H),
        Position = UDim2.new(0.5, 0, 0, TOP_OFFSET),
        BackgroundTransparency = 0.38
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
WaveLayer.MouseButton1Click:Connect(ExpandFromWave)
AlertLayer.MouseButton1Click:Connect(ExpandFromWave)

-- Khởi tạo mở sẵn bảng Dynamic Island chất lỏng
isExpanded = true
BodyHost.Visible = true
