--[[
    Liquid Glass Surface Menu + DOORS Mode Switcher
    - Single unified interface: Confirm -> Smooth morph into DOORS mode -> Tap back to return
    - Keeps core DOORS features: Center Crosshair, Quick Keys + Key Visualizer, Lock Engines
    - Keeps Smart Dynamic Island (wave / HP% / alerts), spinning fish button, astral travel & server hop
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function RandName(len)
    len = len or 12
    local pool = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local buf = table.create(len)
    for i = 1, len do
        local idx = math.random(1, #pool)
        buf[i] = string.sub(pool, idx, idx)
    end
    return table.concat(buf)
end

local UI_MARKER = "_LG_DOORS_SWITCH_V5_"
for _, root in ipairs({(gethui and gethui()), CoreGui, PlayerGui}) do
    if root then
        for _, child in ipairs(root:GetChildren()) do
            if child:IsA("ScreenGui") and child:GetAttribute(UI_MARKER) then
                pcall(function() child:Destroy() end)
            end
        end
    end
end

local GuiParent = (gethui and gethui()) or CoreGui or PlayerGui

local T_EXPAND   = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_COLLAPSE = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSION  = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING   = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_SWITCH   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_ISLAND   = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandName(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(UI_MARKER, true)
ScreenGui.Parent = GuiParent

-- Chống xoay camera khi kéo vuốt trên UI
local sinkId = "LG_Sink_" .. RandName(8)
local sinking = false
local function SetSink(on)
    if on == sinking then return end
    sinking = on
    if on then
        ContextActionService:BindActionAtPriority(
            sinkId,
            function() return Enum.ContextActionResult.Sink end,
            false,
            Enum.ContextActionPriority.High.Value + 1000,
            Enum.UserInputType.Touch,
            Enum.UserInputType.MouseMovement,
            Enum.UserInputType.MouseButton1
        )
    else
        pcall(function() ContextActionService:UnbindAction(sinkId) end)
    end
end

-- Hàm tạo mặt kính lỏng + viền sáng + luồng sáng lướt
local function ApplyGlass(obj, radiusPx, strokePx, bgTrans)
    obj.Name = RandName(10)
    obj.BackgroundColor3 = Color3.fromRGB(16, 21, 32)
    obj.BackgroundTransparency = bgTrans or 0.34
    obj.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandName(8)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = obj

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandName(8)
    stroke.Thickness = strokePx or 1.35
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.2
    stroke.Parent = obj

    local grad = Instance.new("UIGradient")
    grad.Name = RandName(8)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(115, 220, 255)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(195, 145, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    grad.Rotation = 35
    grad.Parent = stroke

    local sheen = Instance.new("Frame")
    sheen.Name = RandName(8)
    sheen.Size = UDim2.new(0.3, 0, 2.2, 0)
    sheen.Position = UDim2.new(-0.45, 0, -0.6, 0)
    sheen.Rotation = 24
    sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sheen.BackgroundTransparency = 0.88
    sheen.BorderSizePixel = 0
    sheen.ZIndex = (obj.ZIndex or 2) + 1
    sheen.Parent = obj

    local sheenGrad = Instance.new("UIGradient")
    sheenGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.48),
        NumberSequenceKeypoint.new(1, 1)
    })
    sheenGrad.Parent = sheen

    task.spawn(function()
        local pos = -0.45
        while obj.Parent and ScreenGui.Parent do
            grad.Rotation = (grad.Rotation + 1.35) % 360
            pos = pos + 0.011
            if pos > 1.4 then pos = -0.45 end
            sheen.Position = UDim2.new(pos, 0, -0.6, 0)
            RunService.RenderStepped:Wait()
        end
    end)

    return corner, stroke
end

-- ==========================================
-- 1. TÂM NGẮM GỐC DOORS & KEY VISUALIZER
-- ==========================================
local CenterDot = Instance.new("Frame")
CenterDot.Name = RandName(8)
CenterDot.Size = UDim2.new(0, 5, 0, 5)
CenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
CenterDot.Position = UDim2.new(0.5, 0, 0.5, 0)
CenterDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CenterDot.BackgroundTransparency = 0.05
CenterDot.BorderSizePixel = 0
CenterDot.Visible = false
CenterDot.ZIndex = 5
CenterDot.Parent = ScreenGui
Instance.new("UICorner", CenterDot).CornerRadius = UDim.new(1, 0)

local CenterDotStroke = Instance.new("UIStroke")
CenterDotStroke.Color = Color3.fromRGB(10, 14, 22)
CenterDotStroke.Thickness = 1.2
CenterDotStroke.Transparency = 0.25
CenterDotStroke.Parent = CenterDot

local VisBar = Instance.new("Frame")
VisBar.Name = RandName(8)
VisBar.Size = UDim2.new(0, 360, 0, 42)
VisBar.Position = UDim2.new(0.02, 0, 0.84, 0)
VisBar.BackgroundTransparency = 1
VisBar.Visible = false
VisBar.ZIndex = 6
VisBar.Parent = ScreenGui

local VisLayout = Instance.new("UIListLayout")
VisLayout.FillDirection = Enum.FillDirection.Horizontal
VisLayout.SortOrder = Enum.SortOrder.LayoutOrder
VisLayout.Padding = UDim.new(0, 8)
VisLayout.Parent = VisBar

local activeKeyBadges = {}
local visCycleHue = 0

RunService.RenderStepped:Connect(function(dt)
    visCycleHue = (visCycleHue + dt * 0.75) % 1
    local col = Color3.fromHSV(visCycleHue, 0.85, 1)
    for _, item in pairs(activeKeyBadges) do
        if item and item.stroke and item.stroke.Parent then
            item.stroke.Color = col
        end
    end
end)

local function ShowKeyBadge(name)
    if not VisBar.Visible or activeKeyBadges[name] then return end
    local badge = Instance.new("TextLabel")
    badge.Name = RandName(6)
    badge.Size = UDim2.new(0, 44, 0, 38)
    badge.Text = name
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 11
    badge.TextColor3 = Color3.fromRGB(255, 255, 255)
    badge.ZIndex = 7
    badge.Parent = VisBar
    local _, st = ApplyGlass(badge, 12, 1.8, 0.45)
    activeKeyBadges[name] = {frame = badge, stroke = st}
end

local function HideKeyBadge(name)
    local item = activeKeyBadges[name]
    if item then
        pcall(function() item.frame:Destroy() end)
        activeKeyBadges[name] = nil
    end
end

-- ==========================================
-- 2. DYNAMIC ISLAND THÔNG MINH (SÓNG + % MÁU + CẢNH BÁO)
-- ==========================================
local ISLAND_BASE_W, ISLAND_BASE_H = 140, 36
local ISLAND_ALERT_W, ISLAND_ALERT_H = 232, 42
local MAIN_W, MAIN_H = 420, 290
local DOORS_W, DOORS_H = 470, 296
local TOP_Y = 14

local menuExpanded = false
local activeMode = "MAIN" -- "MAIN" | "DOORS"
local animBusy = false
local alertExpireAt = 0

local MainShell = Instance.new("Frame")
MainShell.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
MainShell.Position = UDim2.new(0.5, 0, 0, TOP_Y)
MainShell.AnchorPoint = Vector2.new(0.5, 0)
MainShell.Active = true
MainShell.ClipsDescendants = true
MainShell.ZIndex = 15
MainShell.Parent = ScreenGui

local ShellCorner, ShellStroke = ApplyGlass(MainShell, 26, 1.5, 0.32)

-- Sóng nhạc khi thu gọn (không chữ)
local WaveZone = Instance.new("TextButton")
WaveZone.Name = RandName(8)
WaveZone.Size = UDim2.new(1, 0, 1, 0)
WaveZone.BackgroundTransparency = 1
WaveZone.Text = ""
WaveZone.AutoButtonColor = false
WaveZone.Active = true
WaveZone.Visible = false
WaveZone.ZIndex = 25
WaveZone.Parent = MainShell

local SoundRing = Instance.new("Frame")
SoundRing.Name = RandName(8)
SoundRing.Size = UDim2.new(0, 22, 0, 22)
SoundRing.Position = UDim2.new(0.5, 0, 0.5, 0)
SoundRing.AnchorPoint = Vector2.new(0.5, 0.5)
SoundRing.BackgroundTransparency = 1
SoundRing.ZIndex = 26
SoundRing.Parent = WaveZone
Instance.new("UICorner", SoundRing).CornerRadius = UDim.new(1, 0)

local SoundRingStroke = Instance.new("UIStroke")
SoundRingStroke.Color = Color3.fromRGB(130, 225, 255)
SoundRingStroke.Thickness = 1.5
SoundRingStroke.Transparency = 0.2
SoundRingStroke.Parent = SoundRing

local waveBars = {}
local BAR_N = 7
local BAR_STEP = 6.5
local barSpan = (BAR_N - 1) * BAR_STEP + 3
for i = 1, BAR_N do
    local b = Instance.new("Frame")
    b.Name = RandName(6)
    b.Size = UDim2.new(0, 3, 0, 6)
    b.Position = UDim2.new(0.5, -barSpan / 2 + (i - 1) * BAR_STEP + 1.5, 0.5, 0)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.BackgroundColor3 = Color3.fromRGB(140, 225, 255)
    b.BorderSizePixel = 0
    b.ZIndex = 27
    b.Parent = WaveZone
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    table.insert(waveBars, b)
end

-- Vùng thông báo gọn trên Dynamic Island (% HP / cảnh báo / hồi chiêu)
local AlertZone = Instance.new("TextButton")
AlertZone.Name = RandName(8)
AlertZone.Size = UDim2.new(1, -16, 1, -8)
AlertZone.Position = UDim2.new(0.5, 0, 0.5, 0)
AlertZone.AnchorPoint = Vector2.new(0.5, 0.5)
AlertZone.BackgroundTransparency = 1
AlertZone.Text = ""
AlertZone.AutoButtonColor = false
AlertZone.Active = true
AlertZone.Visible = false
AlertZone.ZIndex = 28
AlertZone.Parent = MainShell

local AlertDot = Instance.new("Frame")
AlertDot.Name = RandName(6)
AlertDot.Size = UDim2.new(0, 8, 0, 8)
AlertDot.Position = UDim2.new(0, 6, 0.5, 0)
AlertDot.AnchorPoint = Vector2.new(0, 0.5)
AlertDot.BackgroundColor3 = Color3.fromRGB(255, 105, 115)
AlertDot.BorderSizePixel = 0
AlertDot.ZIndex = 29
AlertDot.Parent = AlertZone
Instance.new("UICorner", AlertDot).CornerRadius = UDim.new(1, 0)

local AlertText = Instance.new("TextLabel")
AlertText.Name = RandName(8)
AlertText.Size = UDim2.new(1, -24, 0.55, 0)
AlertText.Position = UDim2.new(0, 20, 0, 1)
AlertText.BackgroundTransparency = 1
AlertText.Text = ""
AlertText.Font = Enum.Font.GothamBold
AlertText.TextSize = 10.5
AlertText.TextColor3 = Color3.fromRGB(255, 255, 255)
AlertText.TextXAlignment = Enum.TextXAlignment.Left
AlertText.TextTruncate = Enum.TextTruncate.AtEnd
AlertText.ZIndex = 29
AlertText.Parent = AlertZone

local HpTrack = Instance.new("Frame")
HpTrack.Name = RandName(8)
HpTrack.Size = UDim2.new(1, -26, 0, 4)
HpTrack.Position = UDim2.new(0, 20, 1, -7)
HpTrack.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
HpTrack.BackgroundTransparency = 0.35
HpTrack.BorderSizePixel = 0
HpTrack.Visible = false
HpTrack.ZIndex = 29
HpTrack.Parent = AlertZone
Instance.new("UICorner", HpTrack).CornerRadius = UDim.new(1, 0)

local HpFill = Instance.new("Frame")
HpFill.Name = RandName(8)
HpFill.Size = UDim2.new(1, 0, 1, 0)
HpFill.BackgroundColor3 = Color3.fromRGB(85, 235, 155)
HpFill.BorderSizePixel = 0
HpFill.ZIndex = 30
HpFill.Parent = HpTrack
Instance.new("UICorner", HpFill).CornerRadius = UDim.new(1, 0)

local function PushIslandAlert(kind, msg, sec, ratio, dotColor)
    if menuExpanded then return end
    alertExpireAt = os.clock() + (sec or 2.4)
    AlertText.Text = tostring(msg or "")
    AlertDot.BackgroundColor3 = dotColor or Color3.fromRGB(125, 225, 255)

    if kind == "hp" and type(ratio) == "number" then
        local r = math.clamp(ratio, 0, 1)
        HpTrack.Visible = true
        TweenService:Create(HpFill, T_TENSION, {
            Size = UDim2.new(r, 0, 1, 0),
            BackgroundColor3 = r < 0.35 and Color3.fromRGB(255, 85, 95)
                or (r < 0.65 and Color3.fromRGB(255, 195, 75) or Color3.fromRGB(85, 235, 155))
        }):Play()
    else
        HpTrack.Visible = false
    end

    WaveZone.Visible = false
    AlertZone.Visible = true
    TweenService:Create(MainShell, T_ISLAND, {
        Size = UDim2.new(0, ISLAND_ALERT_W, 0, ISLAND_ALERT_H),
        Position = UDim2.new(0.5, 0, 0, TOP_Y)
    }):Play()
end

local prevHealth = nil
local function HookCharacterHealth(char)
    local hum = char and char:WaitForChild("Humanoid", 5)
    if not hum then return end
    prevHealth = hum.Health
    hum.HealthChanged:Connect(function(newHp)
        if prevHealth ~= nil and newHp < prevHealth and hum.MaxHealth > 0 then
            local pct = math.clamp(math.floor((newHp / hum.MaxHealth) * 100 + 0.5), 0, 100)
            PushIslandAlert("hp", string.format("Máu còn %d%%", pct), 2.2, newHp / hum.MaxHealth, Color3.fromRGB(255, 105, 115))
        end
        prevHealth = newHp
    end)
end
if LocalPlayer.Character then task.spawn(HookCharacterHealth, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c) task.spawn(HookCharacterHealth, c) end)

task.spawn(function()
    local phase = 0
    local ringT = 0
    while MainShell.Parent and ScreenGui.Parent do
        phase = phase + 0.18
        ringT = (ringT + 0.024) % 1
        if not menuExpanded then
            if os.clock() > alertExpireAt and AlertZone.Visible then
                AlertZone.Visible = false
                WaveZone.Visible = true
                TweenService:Create(MainShell, T_ISLAND, {
                    Size = UDim2.new(0, ISLAND_BASE_W, 0, ISLAND_BASE_H),
                    Position = UDim2.new(0.5, 0, 0, TOP_Y)
                }):Play()
            end
            if WaveZone.Visible then
                for idx, col in ipairs(waveBars) do
                    local d = math.abs(idx - (BAR_N + 1) / 2)
                    local env = 1 - d * 0.15
                    local amp = math.abs(math.sin(phase * 1.15 + idx * 0.9)) * env
                    col.Size = UDim2.new(0, 3, 0, 4 + amp * 16)
                    col.BackgroundColor3 = Color3.fromRGB(math.floor(110 + amp * 125), math.floor(195 + amp * 55), 255)
                end
                local sc = 0.65 + ringT * 1.45
                SoundRing.Size = UDim2.new(0, 20 * sc, 0, 20 * sc)
                SoundRingStroke.Transparency = 0.12 + ringT * 0.88
            end
        else
            WaveZone.Visible = false
            AlertZone.Visible = false
        end
        RunService.RenderStepped:Wait()
    end
end)

-- ==========================================
-- 3. NỘI DUNG MENU CHÍNH (MAIN VIEW)
-- ==========================================
local MainView = Instance.new("Frame")
MainView.Name = RandName(8)
MainView.Size = UDim2.new(1, 0, 1, 0)
MainView.BackgroundTransparency = 1
MainView.Visible = true
MainView.ZIndex = 16
MainView.Parent = MainShell

local HeaderBar = Instance.new("Frame")
HeaderBar.Name = RandName(8)
HeaderBar.Size = UDim2.new(1, -24, 0, 38)
HeaderBar.Position = UDim2.new(0, 12, 0, 10)
HeaderBar.BackgroundTransparency = 1
HeaderBar.ZIndex = 18
HeaderBar.Parent = MainView

local BrandPill = Instance.new("Frame")
BrandPill.Size = UDim2.new(0, 134, 1, 0)
BrandPill.Position = UDim2.new(0, 0, 0, 0)
BrandPill.ZIndex = 18
BrandPill.Parent = HeaderBar
ApplyGlass(BrandPill, 99, 1.15, 0.45)

local BrandLbl = Instance.new("TextLabel")
BrandLbl.Name = RandName(8)
BrandLbl.Size = UDim2.new(1, -14, 1, 0)
BrandLbl.Position = UDim2.new(0, 7, 0, 0)
BrandLbl.BackgroundTransparency = 1
BrandLbl.Text = "ASTRAL GLASS"
BrandLbl.Font = Enum.Font.GothamBlack
BrandLbl.TextSize = 11
BrandLbl.TextColor3 = Color3.fromRGB(245, 250, 255)
BrandLbl.ZIndex = 19
BrandLbl.Parent = BrandPill

-- Nút Icon Con Cá xoay tròn để thu gọn về Dynamic Island
local FishBtn = Instance.new("TextButton")
FishBtn.Size = UDim2.new(0, 38, 0, 38)
FishBtn.Position = UDim2.new(1, 0, 0, 0)
FishBtn.AnchorPoint = Vector2.new(1, 0)
FishBtn.Text = ""
FishBtn.AutoButtonColor = false
FishBtn.Active = true
FishBtn.ZIndex = 20
FishBtn.Parent = HeaderBar
ApplyGlass(FishBtn, 99, 1.3, 0.36)

local FishIcon = Instance.new("Frame")
FishIcon.Name = RandName(8)
FishIcon.Size = UDim2.new(0, 22, 0, 14)
FishIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
FishIcon.AnchorPoint = Vector2.new(0.5, 0.5)
FishIcon.BackgroundTransparency = 1
FishIcon.ZIndex = 21
FishIcon.Parent = FishBtn

local FishScale = Instance.new("UIScale")
FishScale.Scale = 1
FishScale.Parent = FishIcon

local fBody = Instance.new("Frame")
fBody.Name = RandName(6)
fBody.Size = UDim2.new(0, 14, 0, 11)
fBody.Position = UDim2.new(0, 1, 0.5, 0)
fBody.AnchorPoint = Vector2.new(0, 0.5)
fBody.BackgroundColor3 = Color3.fromRGB(125, 225, 255)
fBody.BackgroundTransparency = 0.12
fBody.BorderSizePixel = 0
fBody.ZIndex = 21
fBody.Parent = FishIcon
Instance.new("UICorner", fBody).CornerRadius = UDim.new(1, 0)

local fTail = Instance.new("Frame")
fTail.Name = RandName(6)
fTail.Size = UDim2.new(0, 7, 0, 9)
fTail.Position = UDim2.new(1, -4, 0.5, 0)
fTail.AnchorPoint = Vector2.new(0, 0.5)
fTail.BackgroundColor3 = Color3.fromRGB(195, 150, 255)
fTail.BackgroundTransparency = 0.18
fTail.BorderSizePixel = 0
fTail.ZIndex = 21
fTail.Parent = FishIcon
Instance.new("UICorner", fTail).CornerRadius = UDim.new(0, 5)

local fEye = Instance.new("Frame")
fEye.Name = RandName(6)
fEye.Size = UDim2.new(0, 3, 0, 3)
fEye.Position = UDim2.new(0, 4, 0.36, 0)
fEye.BackgroundColor3 = Color3.fromRGB(12, 18, 28)
fEye.BorderSizePixel = 0
fEye.ZIndex = 22
fEye.Parent = FishIcon
Instance.new("UICorner", fEye).CornerRadius = UDim.new(1, 0)

local function SpinFish(deg)
    TweenService:Create(FishIcon, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Rotation = FishIcon.Rotation + deg
    }):Play()
    TweenService:Create(FishScale, T_TENSION, {Scale = 1.25}):Play()
    task.delay(0.13, function()
        if FishScale.Parent then
            TweenService:Create(FishScale, T_SPRING, {Scale = 1}):Play()
        end
    end)
end

-- Thanh kéo Tab kính lõm bo tròn
local TabStrip = Instance.new("Frame")
TabStrip.Size = UDim2.new(1, -24, 0, 36)
TabStrip.Position = UDim2.new(0, 12, 0, 54)
TabStrip.Active = true
TabStrip.ClipsDescendants = false
TabStrip.ZIndex = 18
TabStrip.Parent = MainView

local TabCorner = ApplyGlass(TabStrip, 99, 1.2, 0.56)

local ScrubPill = Instance.new("Frame")
ScrubPill.Name = RandName(8)
ScrubPill.Size = UDim2.new(0.25, -4, 1, -4)
ScrubPill.Position = UDim2.new(0, 2, 0, 2)
ScrubPill.BackgroundColor3 = Color3.fromRGB(145, 225, 255)
ScrubPill.BackgroundTransparency = 0.72
ScrubPill.BorderSizePixel = 0
ScrubPill.ZIndex = 19
ScrubPill.Parent = TabStrip

local ScrubCorner = Instance.new("UICorner")
ScrubCorner.CornerRadius = UDim.new(1, 0)
ScrubCorner.Parent = ScrubPill

local ScrubStroke = Instance.new("UIStroke")
ScrubStroke.Color = Color3.fromRGB(235, 248, 255)
ScrubStroke.Thickness = 1.3
ScrubStroke.Transparency = 0.18
ScrubStroke.Parent = ScrubPill

local MainPagesHost = Instance.new("Frame")
MainPagesHost.Name = RandName(8)
MainPagesHost.Size = UDim2.new(1, -24, 1, -104)
MainPagesHost.Position = UDim2.new(0, 12, 0, 96)
MainPagesHost.BackgroundTransparency = 1
MainPagesHost.ClipsDescendants = true
MainPagesHost.ZIndex = 17
MainPagesHost.Parent = MainView

local MainTabs = {"Kỹ năng", "DOORS", "Server", "Hệ thống"}
local MainTabItems = {}
local MainPages = {}
local curMainTab = 1

local function SelectMainTab(idx)
    idx = math.clamp(idx, 1, #MainTabs)
    curMainTab = idx
    TweenService:Create(ScrubPill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new((idx - 1) / #MainTabs, 2, 0, 2)
    }):Play()
    for i, pg in ipairs(MainPages) do
        local vis = (i == idx)
        pg.Visible = vis
        if vis then
            pg.Position = UDim2.new(0, 0, 0, 8)
            TweenService:Create(pg, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        end
    end
end

local function ApplyTabScrub(absX, active)
    local left = TabStrip.AbsolutePosition.X
    local w = math.max(1, TabStrip.AbsoluteSize.X)
    local raw = (absX - left) / w
    local clamped = math.clamp(raw, 0, 0.999)
    local over = raw < 0 and math.clamp(math.abs(raw), 0, 0.5) or (raw > 1 and math.clamp(raw - 1, 0, 0.5) or 0)
    local idx = math.floor(clamped * #MainTabs) + 1
    SelectMainTab(idx)

    if active then
        TweenService:Create(TabCorner, T_TENSION, {CornerRadius = UDim.new(0, 18 + over * 16)}):Play()
        TweenService:Create(ScrubPill, T_TENSION, {
            Size = UDim2.new(1 / #MainTabs, 2 + over * 12, 1, 6 + over * 12),
            Position = UDim2.new((idx - 1) / #MainTabs, -(1 + over * 6), 0, -(3 + over * 6)),
            BackgroundTransparency = 0.54
        }):Play()
        TweenService:Create(ScrubCorner, T_TENSION, {CornerRadius = UDim.new(0, 18 + over * 12)}):Play()
    else
        TweenService:Create(TabCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
        TweenService:Create(ScrubPill, T_SPRING, {
            Size = UDim2.new(1 / #MainTabs, -4, 1, -4),
            Position = UDim2.new((curMainTab - 1) / #MainTabs, 2, 0, 2),
            BackgroundTransparency = 0.72
        }):Play()
        TweenService:Create(ScrubCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
    end

    local segW = w / #MainTabs
    for i, item in ipairs(MainTabItems) do
        local center = left + (i - 0.5) * segW
        local dist = math.abs((absX - center) / segW)
        local prox = active and math.clamp(1 - dist * 0.72, 0, 1) or (i == curMainTab and 0.3 or 0)
        TweenService:Create(item.scale, T_TENSION, {Scale = 1 + prox * (0.22 + over * 0.22)}):Play()
        TweenService:Create(item.label, T_TENSION, {
            TextColor3 = prox > 0.25 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 192, 218)
        }):Play()
        TweenService:Create(item.pill, T_TENSION, {
            BackgroundTransparency = active and (0.86 - prox * 0.36) or (i == curMainTab and 0.68 or 0.92)
        }):Play()
    end
end

for i, name in ipairs(MainTabs) do
    local pill = Instance.new("Frame")
    pill.Name = RandName(8)
    pill.Size = UDim2.new(1 / #MainTabs, -4, 1, -6)
    pill.Position = UDim2.new((i - 1) / #MainTabs, 2, 0, 3)
    pill.BackgroundColor3 = Color3.fromRGB(125, 205, 255)
    pill.BackgroundTransparency = 0.92
    pill.BorderSizePixel = 0
    pill.ZIndex = 20
    pill.Parent = TabStrip
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel")
    lbl.Name = RandName(8)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10.5
    lbl.TextColor3 = Color3.fromRGB(175, 192, 218)
    lbl.ZIndex = 21
    lbl.Parent = pill

    local sc = Instance.new("UIScale")
    sc.Scale = 1
    sc.Parent = pill
    table.insert(MainTabItems, {pill = pill, label = lbl, scale = sc})

    local sf = Instance.new("ScrollingFrame")
    sf.Name = RandName(8)
    sf.Size = UDim2.new(1, 0, 1, 0)
    sf.BackgroundTransparency = 1
    sf.ScrollBarThickness = 2
    sf.ScrollBarImageColor3 = Color3.fromRGB(145, 220, 255)
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.Active = true
    sf.Visible = (i == 1)
    sf.ZIndex = 18
    sf.Parent = MainPagesHost

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = sf
    table.insert(MainPages, sf)
end

local scrubbingMainTab = false
local heldCard = nil
local heldOrigin = nil

TabStrip.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        scrubbingMainTab = true
        SetSink(true)
        ApplyTabScrub(inp.Position.X, true)
    end
end)

UserInputService.InputChanged:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement then
        if scrubbingMainTab then
            ApplyTabScrub(inp.Position.X, true)
        elseif heldCard and heldOrigin then
            local d = inp.Position - heldOrigin
            local pull = math.clamp(math.abs(d.X) / 85, 0, 0.55)
            TweenService:Create(heldCard.scale, T_TENSION, {Scale = 1.045 + pull * 0.085}):Play()
            TweenService:Create(heldCard.corner, T_TENSION, {CornerRadius = UDim.new(0, 16 + pull * 14)}):Play()
        end
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        if scrubbingMainTab then
            scrubbingMainTab = false
            ApplyTabScrub(inp.Position.X, false)
            SetSink(false)
        end
        if heldCard then
            local ref = heldCard
            heldCard = nil
            heldOrigin = nil
            SetSink(false)
            TweenService:Create(ref.scale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(ref.corner, T_SPRING, {CornerRadius = UDim.new(0, 16)}):Play()
        end
    end
end)

local function AddGlassRow(parent, title, desc, isAction, defaultOn, badgeText, onCall)
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -6, 0, 46)
    card.Text = ""
    card.AutoButtonColor = false
    card.Active = true
    card.ZIndex = 19
    card.Parent = parent

    local cCorner, cStroke = ApplyGlass(card, 16, 1.15, 0.52)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = card

    local tLbl = Instance.new("TextLabel")
    tLbl.Name = RandName(8)
    tLbl.Size = UDim2.new(1, -84, 0, 20)
    tLbl.Position = UDim2.new(0, 12, 0, 5)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = title
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 11.5
    tLbl.TextColor3 = Color3.fromRGB(246, 250, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.ZIndex = 20
    tLbl.Parent = card

    local dLbl = Instance.new("TextLabel")
    dLbl.Name = RandName(8)
    dLbl.Size = UDim2.new(1, -84, 0, 16)
    dLbl.Position = UDim2.new(0, 12, 0, 24)
    dLbl.BackgroundTransparency = 1
    dLbl.Text = desc
    dLbl.Font = Enum.Font.Gotham
    dLbl.TextSize = 9.5
    dLbl.TextColor3 = Color3.fromRGB(172, 190, 216)
    dLbl.TextXAlignment = Enum.TextXAlignment.Left
    dLbl.ZIndex = 20
    dLbl.Parent = card

    local state = defaultOn or false
    local track, thumb, pillBtn

    if not isAction then
        track = Instance.new("Frame")
        track.Name = RandName(8)
        track.Size = UDim2.new(0, 44, 0, 24)
        track.Position = UDim2.new(1, -12, 0.5, 0)
        track.AnchorPoint = Vector2.new(1, 0.5)
        track.BackgroundColor3 = state and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62)
        track.BackgroundTransparency = state and 0.28 or 0.52
        track.ZIndex = 20
        track.Parent = card
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
        local tStr = Instance.new("UIStroke")
        tStr.Color = Color3.fromRGB(220, 242, 255)
        tStr.Thickness = 1.15
        tStr.Transparency = 0.3
        tStr.Parent = track

        thumb = Instance.new("Frame")
        thumb.Name = RandName(8)
        thumb.Size = UDim2.new(0, 18, 0, 18)
        thumb.Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        thumb.AnchorPoint = Vector2.new(0, 0.5)
        thumb.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
        thumb.BackgroundTransparency = 0.14
        thumb.ZIndex = 21
        thumb.Parent = track
        Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
        local thStr = Instance.new("UIStroke")
        thStr.Color = Color3.fromRGB(130, 220, 255)
        thStr.Thickness = 1.2
        thStr.Transparency = 0.2
        thStr.Parent = thumb
    else
        pillBtn = Instance.new("Frame")
        pillBtn.Name = RandName(8)
        pillBtn.Size = UDim2.new(0, 64, 0, 24)
        pillBtn.Position = UDim2.new(1, -12, 0.5, 0)
        pillBtn.AnchorPoint = Vector2.new(1, 0.5)
        pillBtn.BackgroundColor3 = Color3.fromRGB(115, 195, 255)
        pillBtn.BackgroundTransparency = 0.55
        pillBtn.ZIndex = 20
        pillBtn.Parent = card
        Instance.new("UICorner", pillBtn).CornerRadius = UDim.new(1, 0)
        local bStr = Instance.new("UIStroke")
        bStr.Color = Color3.fromRGB(225, 246, 255)
        bStr.Thickness = 1.1
        bStr.Transparency = 0.25
        bStr.Parent = pillBtn

        local bLbl = Instance.new("TextLabel")
        bLbl.Name = RandName(8)
        bLbl.Size = UDim2.new(1, 0, 1, 0)
        bLbl.BackgroundTransparency = 1
        bLbl.Text = badgeText or "KÍCH"
        bLbl.Font = Enum.Font.GothamBold
        bLbl.TextSize = 8.5
        bLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        bLbl.ZIndex = 21
        bLbl.Parent = pillBtn
    end

    card.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            heldCard = {scale = cScale, corner = cCorner}
            heldOrigin = inp.Position
            SetSink(true)
            TweenService:Create(cScale, T_TENSION, {Scale = 1.045}):Play()
            TweenService:Create(cCorner, T_TENSION, {CornerRadius = UDim.new(0, 22)}):Play()
            TweenService:Create(cStroke, T_TENSION, {Transparency = 0.05, Thickness = 1.5}):Play()
        end
    end)

    card.MouseButton1Click:Connect(function()
        if isAction then
            if pillBtn then
                TweenService:Create(pillBtn, T_TENSION, {BackgroundTransparency = 0.2}):Play()
                task.delay(0.15, function()
                    if pillBtn.Parent then
                        TweenService:Create(pillBtn, T_SPRING, {BackgroundTransparency = 0.55}):Play()
                    end
                end)
            end
            task.spawn(onCall)
        else
            state = not state
            if track and thumb then
                TweenService:Create(track, T_SWITCH, {
                    BackgroundColor3 = state and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62),
                    BackgroundTransparency = state and 0.28 or 0.52
                }):Play()
                TweenService:Create(thumb, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                }):Play()
            end
            TweenService:Create(cStroke, T_SWITCH, {Transparency = state and 0.08 or 0.2}):Play()
            task.spawn(onCall, state)
        end
    end)
end

-- ==========================================
-- 4. HỘP XÁC NHẬN MỞ MENU DOORS & CHUYỂN ĐỔI MƯỢT (KHÔNG BẬT NHIỀU MENU)
-- ==========================================
local ConfirmBox = Instance.new("Frame")
ConfirmBox.Name = RandName(8)
ConfirmBox.Size = UDim2.new(1, -28, 0, 126)
ConfirmBox.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Visible = false
ConfirmBox.ZIndex = 24
ConfirmBox.Parent = MainShell
ApplyGlass(ConfirmBox, 20, 1.4, 0.22)

local ConfirmScale = Instance.new("UIScale")
ConfirmScale.Scale = 0.9
ConfirmScale.Parent = ConfirmBox

local ConfirmLbl = Instance.new("TextLabel")
ConfirmLbl.Name = RandName(8)
ConfirmLbl.Size = UDim2.new(1, -24, 0, 52)
ConfirmLbl.Position = UDim2.new(0, 12, 0, 12)
ConfirmLbl.BackgroundTransparency = 1
ConfirmLbl.Text = "Xác nhận mở DOORS Menu?\nGiao diện sẽ chuyển sang chế độ DOORS."
ConfirmLbl.Font = Enum.Font.GothamBold
ConfirmLbl.TextSize = 12
ConfirmLbl.TextColor3 = Color3.fromRGB(248, 252, 255)
ConfirmLbl.ZIndex = 25
ConfirmLbl.Parent = ConfirmBox

local function MakeConfirmBtn(caption, xPos, fillCol, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.44, 0, 0, 34)
    b.Position = UDim2.new(xPos, 0, 1, -16)
    b.AnchorPoint = Vector2.new(xPos > 0.5 and 1 or 0, 1)
    b.Text = caption
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11.5
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.AutoButtonColor = false
    b.ZIndex = 25
    b.Parent = ConfirmBox
    ApplyGlass(b, 99, 1.2, 0.35)
    b.BackgroundColor3 = fillCol
    b.MouseButton1Click:Connect(onClick)
    return b
end

-- ==========================================
-- 5. GIAO DIỆN DOORS CHUYỂN ĐỔI NGAY TRONG CÙNG MỘT KHUNG
-- ==========================================
local DoorsView = Instance.new("Frame")
DoorsView.Name = RandName(8)
DoorsView.Size = UDim2.new(1, 0, 1, 0)
DoorsView.BackgroundTransparency = 1
DoorsView.Visible = false
DoorsView.ZIndex = 16
DoorsView.Parent = MainShell

local DoorsHeader = Instance.new("Frame")
DoorsHeader.Name = RandName(8)
DoorsHeader.Size = UDim2.new(1, -24, 0, 38)
DoorsHeader.Position = UDim2.new(0, 12, 0, 10)
DoorsHeader.BackgroundTransparency = 1
DoorsHeader.ZIndex = 18
DoorsHeader.Parent = DoorsView

-- Nút bấm quay về Menu chính mượt mà
local BackToMainBtn = Instance.new("TextButton")
BackToMainBtn.Size = UDim2.new(0, 118, 1, 0)
BackToMainBtn.Position = UDim2.new(0, 0, 0, 0)
BackToMainBtn.Text = "← Về Menu"
BackToMainBtn.Font = Enum.Font.GothamBold
BackToMainBtn.TextSize = 11.5
BackToMainBtn.TextColor3 = Color3.fromRGB(245, 250, 255)
BackToMainBtn.AutoButtonColor = false
BackToMainBtn.ZIndex = 19
BackToMainBtn.Parent = DoorsHeader
ApplyGlass(BackToMainBtn, 99, 1.2, 0.42)

local DoorsTag = Instance.new("TextLabel")
DoorsTag.Name = RandName(8)
DoorsTag.Size = UDim2.new(0, 150, 1, 0)
DoorsTag.Position = UDim2.new(0.5, 0, 0, 0)
DoorsTag.AnchorPoint = Vector2.new(0.5, 0)
DoorsTag.BackgroundTransparency = 1
DoorsTag.Text = "DOORS ENGINE"
DoorsTag.Font = Enum.Font.GothamBlack
DoorsTag.TextSize = 11.5
DoorsTag.TextColor3 = Color3.fromRGB(130, 225, 255)
DoorsTag.ZIndex = 19
DoorsTag.Parent = DoorsHeader

local DoorsFishBtn = Instance.new("TextButton")
DoorsFishBtn.Size = UDim2.new(0, 38, 0, 38)
DoorsFishBtn.Position = UDim2.new(1, 0, 0, 0)
DoorsFishBtn.AnchorPoint = Vector2.new(1, 0)
DoorsFishBtn.Text = "🐟"
DoorsFishBtn.Font = Enum.Font.GothamBold
DoorsFishBtn.TextSize = 16
DoorsFishBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DoorsFishBtn.AutoButtonColor = false
DoorsFishBtn.ZIndex = 20
DoorsFishBtn.Parent = DoorsHeader
ApplyGlass(DoorsFishBtn, 99, 1.3, 0.36)

-- Cột trái: Các nút phím ảo + hiển thị phím đang bấm
local DoorsKeysPanel = Instance.new("ScrollingFrame")
DoorsKeysPanel.Name = RandName(8)
DoorsKeysPanel.Size = UDim2.new(0.54, -16, 1, -62)
DoorsKeysPanel.Position = UDim2.new(0, 12, 0, 54)
DoorsKeysPanel.BackgroundTransparency = 1
DoorsKeysPanel.ScrollBarThickness = 2
DoorsKeysPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
DoorsKeysPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
DoorsKeysPanel.ZIndex = 18
DoorsKeysPanel.Parent = DoorsView

local KeysGrid = Instance.new("UIGridLayout")
KeysGrid.CellSize = UDim2.new(0, 74, 0, 34)
KeysGrid.CellPadding = UDim2.new(0, 6, 0, 6)
KeysGrid.SortOrder = Enum.SortOrder.LayoutOrder
KeysGrid.Parent = DoorsKeysPanel

local quickKeyList = {
    {label = "W", key = Enum.KeyCode.W},
    {label = "A", key = Enum.KeyCode.A},
    {label = "S", key = Enum.KeyCode.S},
    {label = "D", key = Enum.KeyCode.D},
    {label = "E", key = Enum.KeyCode.E},
    {label = "Shift", key = Enum.KeyCode.LeftShift},
    {label = "Space", key = Enum.KeyCode.Space},
    {label = "R", key = Enum.KeyCode.R},
    {label = "[L-Mouse]", mouse = "L"},
    {label = "[R-Mouse]", mouse = "R"}
}

for _, kInfo in ipairs(quickKeyList) do
    local kBtn = Instance.new("TextButton")
    kBtn.Text = kInfo.label
    kBtn.Font = Enum.Font.GothamBold
    kBtn.TextSize = 11
    kBtn.TextColor3 = Color3.fromRGB(245, 250, 255)
    kBtn.AutoButtonColor = false
    kBtn.ZIndex = 19
    kBtn.Parent = DoorsKeysPanel
    ApplyGlass(kBtn, 12, 1.15, 0.48)

    kBtn.MouseButton1Down:Connect(function()
        kBtn.BackgroundColor3 = Color3.fromRGB(65, 165, 255)
        ShowKeyBadge(kInfo.label)
        if kInfo.key then
            pcall(function() VirtualInputManager:SendKeyEvent(true, kInfo.key, false, game) end)
        elseif kInfo.mouse then
            pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, kInfo.mouse == "L" and 0 or 1, true, game, 0) end)
        end
    end)

    kBtn.MouseButton1Up:Connect(function()
        kBtn.BackgroundColor3 = Color3.fromRGB(16, 21, 32)
        HideKeyBadge(kInfo.label)
        if kInfo.key then
            pcall(function() VirtualInputManager:SendKeyEvent(false, kInfo.key, false, game) end)
        elseif kInfo.mouse then
            pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, kInfo.mouse == "L" and 0 or 1, false, game, 0) end)
        end
    end)
end

-- Cột phải: Tâm ngắm chuẩn DOORS + Key Visualizer + Lock Engine
local DoorsEnginePanel = Instance.new("ScrollingFrame")
DoorsEnginePanel.Name = RandName(8)
DoorsEnginePanel.Size = UDim2.new(0.46, -14, 1, -62)
DoorsEnginePanel.Position = UDim2.new(0.54, 4, 0, 54)
DoorsEnginePanel.BackgroundTransparency = 1
DoorsEnginePanel.ScrollBarThickness = 2
DoorsEnginePanel.CanvasSize = UDim2.new(0, 0, 0, 0)
DoorsEnginePanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
DoorsEnginePanel.ZIndex = 18
DoorsEnginePanel.Parent = DoorsView

local EngLayout = Instance.new("UIListLayout")
EngLayout.Padding = UDim.new(0, 7)
EngLayout.SortOrder = Enum.SortOrder.LayoutOrder
EngLayout.Parent = DoorsEnginePanel

local activeLockMode = 0 -- 0: Tắt | 1: LockCenter | 2: CFrame Delta | 3: Touch Swipe
local lastPointer = UserInputService:GetMouseLocation()
local camSens = 0.35

AddGlassRow(DoorsEnginePanel, "Tâm ngắm gốc DOORS", "Dấu chấm giữa màn hình 50% - 50%", false, false, nil, function(on)
    CenterDot.Visible = on
end)

AddGlassRow(DoorsEnginePanel, "Hiển thị phím bấm", "Hiện phím đang giữ ở góc dưới trái", false, false, nil, function(on)
    VisBar.Visible = on
    if not on then
        for k in pairs(activeKeyBadges) do HideKeyBadge(k) end
    end
end)

local function SetLockEngine(modeId, labelText)
    if activeLockMode == modeId then
        activeLockMode = 0
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        PushIslandAlert("alert", "Lock Engine: TẮT", 1.5, nil, Color3.fromRGB(185, 195, 215))
    else
        activeLockMode = modeId
        lastPointer = UserInputService:GetMouseLocation()
        PushIslandAlert("alert", "Lock: " .. labelText, 1.6, nil, Color3.fromRGB(95, 225, 165))
    end
end

AddGlassRow(DoorsEnginePanel, "Lock 1: LockCenter", "Khóa tâm chuột về giữa màn hình", true, false, "M1", function()
    SetLockEngine(1, "LockCenter")
end)

AddGlassRow(DoorsEnginePanel, "Lock 2: CFrame Delta", "Xoay góc nhìn mượt theo độ dịch chuyển", true, false, "M2", function()
    SetLockEngine(2, "CFrame Delta")
end)

AddGlassRow(DoorsEnginePanel, "Lock 3: Touch Swipe", "Giả lập vuốt cảm ứng bên phải màn hình", true, false, "M3", function()
    SetLockEngine(3, "Touch Swipe")
end)

UserInputService.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton2 then
        lastPointer = UserInputService:GetMouseLocation()
        ShowKeyBadge("[R-Mouse]")
    elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
        ShowKeyBadge("[L-Mouse]")
    elseif inp.UserInputType == Enum.UserInputType.Keyboard then
        ShowKeyBadge(inp.KeyCode.Name)
    end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton2 then
        HideKeyBadge("[R-Mouse]")
    elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
        HideKeyBadge("[L-Mouse]")
    elseif inp.UserInputType == Enum.UserInputType.Keyboard then
        HideKeyBadge(inp.KeyCode.Name)
    end
end)

RunService.RenderStepped:Connect(function()
    if activeLockMode == 0 then return end
    local cam = workspace.CurrentCamera
    if not cam then return end

    if activeLockMode == 1 then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    elseif activeLockMode == 2 then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        local curPos = UserInputService:GetMouseLocation()
        local delta = curPos - lastPointer
        lastPointer = curPos
        if delta.Magnitude > 0 then
            local xAng = math.rad(-delta.X * camSens)
            local yAng = math.rad(-delta.Y * camSens)
            local cf = cam.CFrame
            cam.CFrame = CFrame.new(cf.Position)
                * CFrame.Angles(0, xAng, 0)
                * cf:ToWorldSpace(CFrame.Angles(yAng, 0, 0)).Rotation
        end
    elseif activeLockMode == 3 then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        local curPos = UserInputService:GetMouseLocation()
        local delta = curPos - lastPointer
        lastPointer = curPos
        if delta.Magnitude > 0 then
            pcall(function()
                VirtualInputManager:SendPanGestureEvent(
                    Vector2.new(cam.ViewportSize.X * 0.75, cam.ViewportSize.Y * 0.5),
                    delta * camSens,
                    0,
                    Enum.UserInputState.Change,
                    game
                )
            end)
        end
    end
end)

-- Hàm chuyển đổi mượt giữa MAIN <-> DOORS trên cùng 1 khung
local function MorphBetweenViews(targetMode)
    if animBusy or activeMode == targetMode then return end
    animBusy = true
    activeMode = targetMode

    if targetMode == "DOORS" then
        MainView.Visible = false
        DoorsView.Visible = false
        local tw = TweenService:Create(MainShell, T_EXPAND, {
            Size = UDim2.new(0, DOORS_W, 0, DOORS_H),
            Position = UDim2.new(0.5, 0, 0, TOP_Y)
        })
        tw:Play()
        task.delay(0.16, function()
            if activeMode == "DOORS" and MainShell.Parent then
                DoorsView.Visible = true
            end
        end)
        tw.Completed:Connect(function()
            if activeMode == "DOORS" then
                DoorsView.Visible = true
            end
            animBusy = false
        end)
    else
        DoorsView.Visible = false
        MainView.Visible = false
        activeLockMode = 0
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        local tw = TweenService:Create(MainShell, T_EXPAND, {
            Size = UDim2.new(0, MAIN_W, 0, MAIN_H),
            Position = UDim2.new(0.5, 0, 0, TOP_Y)
        })
        tw:Play()
        task.delay(0.16, function()
            if activeMode == "MAIN" and MainShell.Parent then
                MainView.Visible = true
            end
        end)
        tw.Completed:Connect(function()
            if activeMode == "MAIN" then
                MainView.Visible = true
            end
            animBusy = false
        end)
    end
end

local function OpenConfirmDoors()
    if ConfirmBox.Visible then return end
    ConfirmBox.Visible = true
    ConfirmScale.Scale = 0.85
    TweenService:Create(ConfirmScale, T_SPRING, {Scale = 1}):Play()
end

local function CloseConfirmDoors()
    local tw = TweenService:Create(ConfirmScale, T_TENSION, {Scale = 0.88})
    tw:Play()
    tw.Completed:Connect(function()
        ConfirmBox.Visible = false
    end)
end

MakeConfirmBtn("Xác nhận", 0.05, Color3.fromRGB(55, 175, 125), function()
    CloseConfirmDoors()
    task.delay(0.1, function()
        MorphBetweenViews("DOORS")
    end)
end)

MakeConfirmBtn("Hủy", 0.95, Color3.fromRGB(165, 55, 65), function()
    CloseConfirmDoors()
end)

BackToMainBtn.MouseButton1Click:Connect(function()
    MorphBetweenViews("MAIN")
end)

-- ==========================================
-- 6. KỸ NĂNG XUẤT HỒN BAY -> NHẬP HỒN & SERVER HOP
-- ==========================================
local savedSpiritCF = nil
local astralRunning = false
local spiritCdEnd = 0

local function DoSpiritTravel()
    local now = os.clock()
    if now < spiritCdEnd then
        PushIslandAlert("alert", string.format("Hồi chiêu: %ds", math.ceil(spiritCdEnd - now)), 1.6, nil, Color3.fromRGB(255, 195, 80))
        return
    end
    if astralRunning then return end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if not root or not cam then return end

    astralRunning = true
    spiritCdEnd = now + 4
    PushIslandAlert("alert", "Đang xuất hồn bay...", 1.5, nil, Color3.fromRGB(125, 225, 255))

    local startCF = root.CFrame
    local destCF = savedSpiritCF or (root.CFrame * CFrame.new(0, 12, -55))

    local orb = Instance.new("Part")
    orb.Name = RandName(10)
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(2.2, 2.2, 2.2)
    orb.Material = Enum.Material.Neon
    orb.Color = Color3.fromRGB(125, 225, 255)
    orb.Transparency = 0.25
    orb.CanCollide = false
    orb.Anchored = true
    orb.CFrame = startCF
    orb.Parent = workspace

    local origType = cam.CameraType
    cam.CameraType = Enum.CameraType.Scriptable

    for i = 1, 26 do
        if not orb.Parent then break end
        local t = i / 26
        local ease = 1 - math.pow(1 - t, 3)
        local arc = math.sin(t * math.pi) * 6
        local pos = startCF.Position:Lerp(destCF.Position, ease) + Vector3.new(0, arc, 0)
        orb.CFrame = CFrame.lookAt(pos, destCF.Position)
        cam.CFrame = CFrame.lookAt(pos + Vector3.new(0, 2.5, 7), destCF.Position)
        RunService.RenderStepped:Wait()
    end

    if root.Parent then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = destCF + Vector3.new(0, 2.5, 0)
    end
    task.wait(0.06)
    cam.CameraType = origType
    pcall(function() orb:Destroy() end)
    astralRunning = false
    PushIslandAlert("alert", "Đã nhập hồn!", 1.5, nil, Color3.fromRGB(85, 235, 155))
end

local autoReopen = true
local function QueueSelf()
    if not autoReopen then return end
    local q = (queue_on_teleport or (syn and syn.queue_on_teleport))
    if q and getgenv and getgenv()._LG_RAW_SCRIPT_ then
        pcall(function() q(getgenv()._LG_RAW_SCRIPT_) end)
    end
end

local function QueryPublicServers()
    local out = {}
    local cursor = ""
    for _ = 1, 3 do
        local url = string.format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
            game.PlaceId,
            cursor ~= "" and ("&cursor=" .. cursor) or ""
        )
        local ok, raw = pcall(function() return game:HttpGet(url) end)
        if not ok or not raw then break end
        local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then break end
        for _, s in ipairs(data.data) do
            if type(s) == "table" and s.id and s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 999) then
                table.insert(out, s)
            end
        end
        if data.nextPageCursor and data.nextPageCursor ~= "" then cursor = data.nextPageCursor else break end
    end
    return out
end

-- Đăng ký các dòng chức năng cho Menu chính
AddGlassRow(MainPages[1], "Xuất hồn bay -> Nhập hồn", "Bay linh hồn tới đích rồi nhập hồn (có hồi chiêu)", true, false, "DÙNG", function()
    DoSpiritTravel()
end)

AddGlassRow(MainPages[1], "Lưu điểm xuất hồn", "Lưu vị trí hiện tại làm điểm bay tới", true, false, "LƯU", function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        savedSpiritCF = root.CFrame
        PushIslandAlert("alert", "Đã lưu điểm xuất hồn", 1.5, nil, Color3.fromRGB(125, 225, 255))
    end
end)

AddGlassRow(MainPages[2], "Mở DOORS Menu", "Xác nhận và chuyển sang giao diện DOORS", true, false, "MỞ", function()
    OpenConfirmDoors()
end)

AddGlassRow(MainPages[3], "Tự động mở lại khi vào server", "Tự bật lại menu sau khi đổi server", false, true, nil, function(on)
    autoReopen = on
    if on then QueueSelf() end
end)

AddGlassRow(MainPages[3], "Vào lại server này", "Rejoin đúng server hiện tại", true, false, "VÀO", function()
    QueueSelf()
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end)

AddGlassRow(MainPages[3], "Vào server ngẫu nhiên", "Chuyển sang server khác ngẫu nhiên", true, false, "ĐỔI", function()
    QueueSelf()
    local list = QueryPublicServers()
    if #list > 0 then
        local pick = list[math.random(1, #list)]
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LocalPlayer) end)
    else
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end
end)

AddGlassRow(MainPages[3], "Vào server ít người nhất", "Vào server công khai ít người nhất", true, false, "VÀO", function()
    QueueSelf()
    local list = QueryPublicServers()
    if #list > 0 then
        table.sort(list, function(a, b) return (a.playing or 0) < (b.playing or 0) end)
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, list[1].id, LocalPlayer) end)
    else
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end
end)

AddGlassRow(MainPages[4], "Sáng toàn map", "Tăng độ sáng & giảm sương mù tối", false, false, nil, function(on)
    if on then
        Lighting.Brightness = 2.4
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 12
        Lighting.FogEnd = 10000
    end
end)

local afkLoop
AddGlassRow(MainPages[4], "Chống văng AFK", "Giữ kết nối khi đứng yên lâu", false, false, nil, function(on)
    if on then
        local vu = game:GetService("VirtualUser")
        afkLoop = LocalPlayer.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    elseif afkLoop then
        afkLoop:Disconnect()
        afkLoop = nil
    end
end)

-- ==========================================
-- 7. ĐÓNG / MỞ DYNAMIC ISLAND <-> MENU MƯỢT MÀ
-- ==========================================
local function CollapseToIsland()
    if animBusy or not menuExpanded then return end
    animBusy = true
    menuExpanded = false
    ConfirmBox.Visible = false
    MainView.Visible = false
    DoorsView.Visible = false
    activeLockMode = 0
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    SpinFish(-180)

    TweenService:Create(ShellCorner, T_COLLAPSE, {CornerRadius = UDim.new(1, 0)}):Play()
    local tw = TweenService:Create(MainShell, T_COLLAPSE, {
        Size = UDim2.new(0, ISLAND_BASE_W, 0, ISLAND_BASE_H),
        Position = UDim2.new(0.5, 0, 0, TOP_Y),
        BackgroundTransparency = 0.24
    })
    tw:Play()
    tw.Completed:Connect(function()
        if not menuExpanded then
            WaveZone.Visible = true
        end
        animBusy = false
    end)
end

local function ExpandFromIsland()
    if animBusy or menuExpanded then return end
    animBusy = true
    menuExpanded = true
    WaveZone.Visible = false
    AlertZone.Visible = false
    SpinFish(180)

    local targetW = (activeMode == "DOORS") and DOORS_W or MAIN_W
    local targetH = (activeMode == "DOORS") and DOORS_H or MAIN_H

    TweenService:Create(ShellCorner, T_EXPAND, {CornerRadius = UDim.new(0, 26)}):Play()
    local tw = TweenService:Create(MainShell, T_EXPAND, {
        Size = UDim2.new(0, targetW, 0, targetH),
        Position = UDim2.new(0.5, 0, 0, TOP_Y),
        BackgroundTransparency = 0.32
    })
    tw:Play()
    task.delay(0.16, function()
        if menuExpanded and MainShell.Parent then
            if activeMode == "DOORS" then
                DoorsView.Visible = true
            else
                MainView.Visible = true
            end
        end
    end)
    tw.Completed:Connect(function()
        if menuExpanded then
            if activeMode == "DOORS" then
                DoorsView.Visible = true
            else
                MainView.Visible = true
            end
        end
        animBusy = false
    end)
end

FishBtn.MouseButton1Click:Connect(CollapseToIsland)
DoorsFishBtn.MouseButton1Click:Connect(CollapseToIsland)
WaveZone.MouseButton1Click:Connect(ExpandFromIsland)
AlertZone.MouseButton1Click:Connect(ExpandFromIsland)

-- Khởi tạo
SelectMainTab(1)
menuExpanded = true
QueueSelf()
