--[[
    Liquid Glass Surface Menu - Left Vertical Menu Rail + Clean DOORS + 360 Fly & Sliders
    - Left vertical rail for added menus (DOORS & future game menus) + Top main tab bar
    - Confirm box before morphing into selected menu; tap back/main to return cleanly
    - DOORS module: True Door ESP, Usable Item ESP (no decorative shelves), Entity ESP + Island Alert
    - Free 360° Fly + customizable Speed & Fly speed sliders
    - Safe guarded init so menu still opens smoothly in high anti-cheat games
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15) or LocalPlayer:FindFirstChildOfClass("PlayerGui")

local function RandStr(len)
    len = len or 12
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local buf = table.create(len)
    for i = 1, len do
        local idx = math.random(1, #chars)
        buf[i] = string.sub(chars, idx, idx)
    end
    return table.concat(buf)
end

local UI_TAG = "_LG_LEFT_RAIL_V6_"
local function CleanOldGui()
    for _, container in ipairs({(pcall(function() return gethui and gethui() end) and gethui()), CoreGui, PlayerGui}) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("ScreenGui") and child:GetAttribute(UI_TAG) then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end
pcall(CleanOldGui)

local function ResolveGuiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local okC, c = pcall(function() return CoreGui end)
    if okC and c then return c end
    return PlayerGui
end

local GuiParent = ResolveGuiParent()

local T_EXPAND   = TweenInfo.new(0.44, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_COLLAPSE = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSION  = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING   = TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_SWITCH   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_ISLAND   = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandStr(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(UI_TAG, true)
pcall(function() ScreenGui.Parent = GuiParent end)
if not ScreenGui.Parent and PlayerGui then
    ScreenGui.Parent = PlayerGui
end

-- Mặt kính lỏng + viền sáng + luồng sáng lướt (không gây lỗi ở game anti-cheat)
local function ApplyGlass(obj, radiusPx, strokePx, bgTrans)
    obj.Name = RandStr(10)
    obj.BackgroundColor3 = Color3.fromRGB(16, 21, 32)
    obj.BackgroundTransparency = bgTrans or 0.34
    obj.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandStr(8)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = obj

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandStr(8)
    stroke.Thickness = strokePx or 1.35
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.2
    stroke.Parent = obj

    local grad = Instance.new("UIGradient")
    grad.Name = RandStr(8)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(115, 220, 255)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(195, 145, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    grad.Rotation = 35
    grad.Parent = stroke

    local sheen = Instance.new("Frame")
    sheen.Name = RandStr(8)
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
            task.wait(0.02)
        end
    end)

    return corner, stroke
end

-- ==========================================
-- 1. DYNAMIC ISLAND THÔNG MINH (SÓNG + % MÁU + CẢNH BÁO)
-- ==========================================
local ISLAND_BASE_W, ISLAND_BASE_H = 140, 36
local ISLAND_ALERT_W, ISLAND_ALERT_H = 236, 42
local PANEL_W, PANEL_H = 445, 298
local TOP_Y = 14

local menuExpanded = false
local currentViewMode = "MAIN" -- "MAIN" | "DOORS" (hoặc tên menu thêm vào)
local animBusy = false
local alertExpireAt = 0

local MainShell = Instance.new("Frame")
MainShell.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
MainShell.Position = UDim2.new(0.5, 0, 0, TOP_Y)
MainShell.AnchorPoint = Vector2.new(0.5, 0)
MainShell.Active = true
MainShell.ClipsDescendants = true
MainShell.ZIndex = 15
MainShell.Parent = ScreenGui

local ShellCorner, ShellStroke = ApplyGlass(MainShell, 26, 1.5, 0.32)

-- Sóng nhạc khi thu gọn (không chữ)
local WaveZone = Instance.new("TextButton")
WaveZone.Name = RandStr(8)
WaveZone.Size = UDim2.new(1, 0, 1, 0)
WaveZone.Position = UDim2.new(0, 0, 0, 0)
WaveZone.BackgroundTransparency = 1
WaveZone.Text = ""
WaveZone.AutoButtonColor = false
WaveZone.Active = true
WaveZone.Visible = false
WaveZone.ZIndex = 25
WaveZone.Parent = MainShell

local SoundRing = Instance.new("Frame")
SoundRing.Name = RandStr(8)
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
    b.Name = RandStr(6)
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

-- Vùng thông báo gọn trên Dynamic Island (% HP / cảnh báo quái / hồi chiêu)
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
    alertExpireAt = os.clock() + (sec or 2.5)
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
        task.wait(0.02)
    end
end)

-- ==========================================
-- 2. HÀNG DỌC BÊN TRÁI CHỨA CÁC MENU THÊM VÀO + VÙNG NỘI DUNG BÊN PHẢI
-- ==========================================
local LeftRail = Instance.new("ScrollingFrame")
LeftRail.Name = RandStr(8)
LeftRail.Size = UDim2.new(0, 82, 1, -20)
LeftRail.Position = UDim2.new(0, 10, 0, 10)
LeftRail.BackgroundTransparency = 1
LeftRail.ScrollBarThickness = 2
LeftRail.CanvasSize = UDim2.new(0, 0, 0, 0)
LeftRail.AutomaticCanvasSize = Enum.AutomaticSize.Y
LeftRail.ZIndex = 18
LeftRail.Parent = MainShell

local RailLayout = Instance.new("UIListLayout")
RailLayout.Padding = UDim.new(0, 7)
RailLayout.SortOrder = Enum.SortOrder.LayoutOrder
RailLayout.Parent = LeftRail

-- Vùng làm việc chính nằm bên cạnh hàng dọc bên trái
local RightWorkspace = Instance.new("Frame")
RightWorkspace.Name = RandStr(8)
RightWorkspace.Size = UDim2.new(1, -104, 1, -20)
RightWorkspace.Position = UDim2.new(0, 98, 0, 10)
RightWorkspace.BackgroundTransparency = 1
RightWorkspace.ClipsDescendants = true
RightWorkspace.ZIndex = 17
RightWorkspace.Parent = MainShell

-- Thanh tiêu đề + nút con cá xoay tròn trong RightWorkspace
local TopBar = Instance.new("Frame")
TopBar.Name = RandStr(8)
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundTransparency = 1
TopBar.ZIndex = 19
TopBar.Parent = RightWorkspace

local ModeTitlePill = Instance.new("Frame")
ModeTitlePill.Size = UDim2.new(0, 152, 1, 0)
ModeTitlePill.Position = UDim2.new(0, 0, 0, 0)
ModeTitlePill.ZIndex = 19
ModeTitlePill.Parent = TopBar
ApplyGlass(ModeTitlePill, 99, 1.15, 0.45)

local ModeTitleLbl = Instance.new("TextLabel")
ModeTitleLbl.Name = RandStr(8)
ModeTitleLbl.Size = UDim2.new(1, -12, 1, 0)
ModeTitleLbl.Position = UDim2.new(0, 6, 0, 0)
ModeTitleLbl.BackgroundTransparency = 1
ModeTitleLbl.Text = "MENU CHÍNH"
ModeTitleLbl.Font = Enum.Font.GothamBlack
ModeTitleLbl.TextSize = 10.5
ModeTitleLbl.TextColor3 = Color3.fromRGB(245, 250, 255)
ModeTitleLbl.ZIndex = 20
ModeTitleLbl.Parent = ModeTitlePill

-- Nút con cá xoay tròn để thu gọn về Dynamic Island
local FishBtn = Instance.new("TextButton")
FishBtn.Size = UDim2.new(0, 34, 0, 34)
FishBtn.Position = UDim2.new(1, 0, 0, 0)
FishBtn.AnchorPoint = Vector2.new(1, 0)
FishBtn.Text = ""
FishBtn.AutoButtonColor = false
FishBtn.Active = true
FishBtn.ZIndex = 20
FishBtn.Parent = TopBar
ApplyGlass(FishBtn, 99, 1.3, 0.36)

local FishIcon = Instance.new("Frame")
FishIcon.Name = RandStr(8)
FishIcon.Size = UDim2.new(0, 20, 0, 13)
FishIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
FishIcon.AnchorPoint = Vector2.new(0.5, 0.5)
FishIcon.BackgroundTransparency = 1
FishIcon.ZIndex = 21
FishIcon.Parent = FishBtn

local FishScale = Instance.new("UIScale")
FishScale.Scale = 1
FishScale.Parent = FishIcon

local fBody = Instance.new("Frame")
fBody.Name = RandStr(6)
fBody.Size = UDim2.new(0, 13, 0, 10)
fBody.Position = UDim2.new(0, 1, 0.5, 0)
fBody.AnchorPoint = Vector2.new(0, 0.5)
fBody.BackgroundColor3 = Color3.fromRGB(125, 225, 255)
fBody.BackgroundTransparency = 0.12
fBody.BorderSizePixel = 0
fBody.ZIndex = 21
fBody.Parent = FishIcon
Instance.new("UICorner", fBody).CornerRadius = UDim.new(1, 0)

local fTail = Instance.new("Frame")
fTail.Name = RandStr(6)
fTail.Size = UDim2.new(0, 6, 0, 8)
fTail.Position = UDim2.new(1, -4, 0.5, 0)
fTail.AnchorPoint = Vector2.new(0, 0.5)
fTail.BackgroundColor3 = Color3.fromRGB(195, 150, 255)
fTail.BackgroundTransparency = 0.18
fTail.BorderSizePixel = 0
fTail.ZIndex = 21
fTail.Parent = FishIcon
Instance.new("UICorner", fTail).CornerRadius = UDim.new(0, 5)

local fEye = Instance.new("Frame")
fEye.Name = RandStr(6)
fEye.Size = UDim2.new(0, 2.5, 0, 2.5)
fEye.Position = UDim2.new(0, 3.5, 0.36, 0)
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

-- ==========================================
-- 3. THANH TAB CHỨC NĂNG CHÍNH Ở TRÊN (KÉO VUỐT KÍNH LÕM)
-- ==========================================
local MainView = Instance.new("Frame")
MainView.Name = RandStr(8)
MainView.Size = UDim2.new(1, 0, 1, -40)
MainView.Position = UDim2.new(0, 0, 0, 40)
MainView.BackgroundTransparency = 1
MainView.Visible = true
MainView.ZIndex = 18
MainView.Parent = RightWorkspace

local TopTabStrip = Instance.new("Frame")
TopTabStrip.Size = UDim2.new(1, 0, 0, 32)
TopTabStrip.Position = UDim2.new(0, 0, 0, 0)
TopTabStrip.Active = true
TopTabStrip.ClipsDescendants = false
TopTabStrip.ZIndex = 19
TopTabStrip.Parent = MainView

local TopTabCorner = ApplyGlass(TopTabStrip, 99, 1.15, 0.55)

local TabBubble = Instance.new("Frame")
TabBubble.Name = RandStr(8)
TabBubble.Size = UDim2.new(1/3, -4, 1, -4)
TabBubble.Position = UDim2.new(0, 2, 0, 2)
TabBubble.BackgroundColor3 = Color3.fromRGB(145, 225, 255)
TabBubble.BackgroundTransparency = 0.72
TabBubble.BorderSizePixel = 0
TabBubble.ZIndex = 20
TabBubble.Parent = TopTabStrip

local TabBubbleCorner = Instance.new("UICorner")
TabBubbleCorner.CornerRadius = UDim.new(1, 0)
TabBubbleCorner.Parent = TabBubble

local TabBubbleStroke = Instance.new("UIStroke")
TabBubbleStroke.Color = Color3.fromRGB(235, 248, 255)
TabBubbleStroke.Thickness = 1.25
TabBubbleStroke.Transparency = 0.18
TabBubbleStroke.Parent = TabBubble

local MainPagesArea = Instance.new("Frame")
MainPagesArea.Name = RandStr(8)
MainPagesArea.Size = UDim2.new(1, 0, 1, -38)
MainPagesArea.Position = UDim2.new(0, 0, 0, 38)
MainPagesArea.BackgroundTransparency = 1
MainPagesArea.ClipsDescendants = true
MainPagesArea.ZIndex = 18
MainPagesArea.Parent = MainView

local TopTabTitles = {"Bay & Tốc độ", "Kỹ năng", "Server"}
local TopTabItems = {}
local MainPages = {}
local activeMainTab = 1

local function SwitchTopTab(idx)
    idx = math.clamp(idx, 1, #TopTabTitles)
    activeMainTab = idx
    TweenService:Create(TabBubble, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new((idx - 1) / #TopTabTitles, 2, 0, 2)
    }):Play()

    for i, pg in ipairs(MainPages) do
        local show = (i == idx)
        pg.Visible = show
        if show then
            pg.Position = UDim2.new(0, 0, 0, 8)
            TweenService:Create(pg, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        end
    end
end

local function ScrubTopTabs(absX, dragging)
    local left = TopTabStrip.AbsolutePosition.X
    local w = math.max(1, TopTabStrip.AbsoluteSize.X)
    local raw = (absX - left) / w
    local clamped = math.clamp(raw, 0, 0.999)
    local over = raw < 0 and math.clamp(math.abs(raw), 0, 0.5) or (raw > 1 and math.clamp(raw - 1, 0, 0.5) or 0)
    local idx = math.floor(clamped * #TopTabTitles) + 1
    SwitchTopTab(idx)

    if dragging then
        TweenService:Create(TopTabCorner, T_TENSION, {CornerRadius = UDim.new(0, 16 + over * 14)}):Play()
        TweenService:Create(TabBubble, T_TENSION, {
            Size = UDim2.new(1 / #TopTabTitles, 2 + over * 10, 1, 6 + over * 10),
            Position = UDim2.new((idx - 1) / #TopTabTitles, -(1 + over * 5), 0, -(3 + over * 5)),
            BackgroundTransparency = 0.55
        }):Play()
        TweenService:Create(TabBubbleCorner, T_TENSION, {CornerRadius = UDim.new(0, 16 + over * 10)}):Play()
    else
        TweenService:Create(TopTabCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
        TweenService:Create(TabBubble, T_SPRING, {
            Size = UDim2.new(1 / #TopTabTitles, -4, 1, -4),
            Position = UDim2.new((activeMainTab - 1) / #TopTabTitles, 2, 0, 2),
            BackgroundTransparency = 0.72
        }):Play()
        TweenService:Create(TabBubbleCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
    end

    local segW = w / #TopTabTitles
    for i, item in ipairs(TopTabItems) do
        local center = left + (i - 0.5) * segW
        local dist = math.abs((absX - center) / segW)
        local prox = dragging and math.clamp(1 - dist * 0.72, 0, 1) or (i == activeMainTab and 0.3 or 0)
        TweenService:Create(item.scale, T_TENSION, {Scale = 1 + prox * (0.2 + over * 0.2)}):Play()
        TweenService:Create(item.lbl, T_TENSION, {
            TextColor3 = prox > 0.25 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 192, 218)
        }):Play()
    end
end

for i, name in ipairs(TopTabTitles) do
    local seg = Instance.new("Frame")
    seg.Name = RandStr(8)
    seg.Size = UDim2.new(1 / #TopTabTitles, -4, 1, -4)
    seg.Position = UDim2.new((i - 1) / #TopTabTitles, 2, 0, 2)
    seg.BackgroundTransparency = 1
    seg.ZIndex = 21
    seg.Parent = TopTabStrip

    local lbl = Instance.new("TextLabel")
    lbl.Name = RandStr(8)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextColor3 = Color3.fromRGB(175, 192, 218)
    lbl.ZIndex = 22
    lbl.Parent = seg

    local sc = Instance.new("UIScale")
    sc.Scale = 1
    sc.Parent = seg
    table.insert(TopTabItems, {lbl = lbl, scale = sc})

    local sf = Instance.new("ScrollingFrame")
    sf.Name = RandStr(8)
    sf.Size = UDim2.new(1, 0, 1, 0)
    sf.BackgroundTransparency = 1
    sf.ScrollBarThickness = 2
    sf.ScrollBarImageColor3 = Color3.fromRGB(145, 220, 255)
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.Active = true
    sf.Visible = (i == 1)
    sf.ZIndex = 19
    sf.Parent = MainPagesArea

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 7)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = sf
    table.insert(MainPages, sf)
end

local isScrubbingTop = false
TopTabStrip.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        isScrubbingTop = true
        ScrubTopTabs(inp.Position.X, true)
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if isScrubbingTop and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
        ScrubTopTabs(inp.Position.X, true)
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if isScrubbingTop and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
        isScrubbingTop = false
        ScrubTopTabs(inp.Position.X, false)
    end
end)

-- ==========================================
-- 4. HÀM TẠO TOGGLE & SLIDER KÍNH LÕM BO TRÒN
-- ==========================================
local function CreateToggleRow(parent, title, desc, defaultOn, callback)
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -4, 0, 44)
    card.Text = ""
    card.AutoButtonColor = false
    card.Active = true
    card.ZIndex = 20
    card.Parent = parent

    local cCorner, cStroke = ApplyGlass(card, 15, 1.15, 0.52)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = card

    local tLbl = Instance.new("TextLabel")
    tLbl.Name = RandStr(8)
    tLbl.Size = UDim2.new(1, -70, 0, 18)
    tLbl.Position = UDim2.new(0, 10, 0, 5)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = title
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 11
    tLbl.TextColor3 = Color3.fromRGB(246, 250, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.ZIndex = 21
    tLbl.Parent = card

    local dLbl = Instance.new("TextLabel")
    dLbl.Name = RandStr(8)
    dLbl.Size = UDim2.new(1, -70, 0, 15)
    dLbl.Position = UDim2.new(0, 10, 0, 23)
    dLbl.BackgroundTransparency = 1
    dLbl.Text = desc
    dLbl.Font = Enum.Font.Gotham
    dLbl.TextSize = 9.5
    dLbl.TextColor3 = Color3.fromRGB(172, 190, 216)
    dLbl.TextXAlignment = Enum.TextXAlignment.Left
    dLbl.ZIndex = 21
    dLbl.Parent = card

    local state = defaultOn or false
    local track = Instance.new("Frame")
    track.Name = RandStr(8)
    track.Size = UDim2.new(0, 42, 0, 22)
    track.Position = UDim2.new(1, -10, 0.5, 0)
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.BackgroundColor3 = state and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62)
    track.BackgroundTransparency = state and 0.28 or 0.52
    track.ZIndex = 21
    track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local tStr = Instance.new("UIStroke")
    tStr.Color = Color3.fromRGB(220, 242, 255)
    tStr.Thickness = 1.15
    tStr.Transparency = 0.3
    tStr.Parent = track

    local thumb = Instance.new("Frame")
    thumb.Name = RandStr(8)
    thumb.Size = UDim2.new(0, 16, 0, 16)
    thumb.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    thumb.AnchorPoint = Vector2.new(0, 0.5)
    thumb.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
    thumb.BackgroundTransparency = 0.14
    thumb.ZIndex = 22
    thumb.Parent = track
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

    card.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(cScale, T_TENSION, {Scale = 1.04}):Play()
            TweenService:Create(cCorner, T_TENSION, {CornerRadius = UDim.new(0, 20)}):Play()
            TweenService:Create(cStroke, T_TENSION, {Transparency = 0.06, Thickness = 1.45}):Play()
        end
    end)

    card.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(cScale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(cCorner, T_SPRING, {CornerRadius = UDim.new(0, 15)}):Play()
            TweenService:Create(cStroke, T_SPRING, {Transparency = 0.2, Thickness = 1.15}):Play()
        end
    end)

    card.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(track, T_SWITCH, {
            BackgroundColor3 = state and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62),
            BackgroundTransparency = state and 0.28 or 0.52
        }):Play()
        TweenService:Create(thumb, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        }):Play()
        pcall(callback, state)
    end)
end

local function CreateActionRow(parent, title, desc, badge, callback)
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -4, 0, 42)
    card.Text = ""
    card.AutoButtonColor = false
    card.Active = true
    card.ZIndex = 20
    card.Parent = parent

    local cCorner, cStroke = ApplyGlass(card, 15, 1.15, 0.52)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = card

    local tLbl = Instance.new("TextLabel")
    tLbl.Name = RandStr(8)
    tLbl.Size = UDim2.new(1, -76, 0, 18)
    tLbl.Position = UDim2.new(0, 10, 0, 4)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = title
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 11
    tLbl.TextColor3 = Color3.fromRGB(246, 250, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.ZIndex = 21
    tLbl.Parent = card

    local dLbl = Instance.new("TextLabel")
    dLbl.Name = RandStr(8)
    dLbl.Size = UDim2.new(1, -76, 0, 15)
    dLbl.Position = UDim2.new(0, 10, 0, 22)
    dLbl.BackgroundTransparency = 1
    dLbl.Text = desc
    dLbl.Font = Enum.Font.Gotham
    dLbl.TextSize = 9.5
    dLbl.TextColor3 = Color3.fromRGB(172, 190, 216)
    dLbl.TextXAlignment = Enum.TextXAlignment.Left
    dLbl.ZIndex = 21
    dLbl.Parent = card

    local tag = Instance.new("Frame")
    tag.Name = RandStr(8)
    tag.Size = UDim2.new(0, 56, 0, 22)
    tag.Position = UDim2.new(1, -10, 0.5, 0)
    tag.AnchorPoint = Vector2.new(1, 0.5)
    tag.BackgroundColor3 = Color3.fromRGB(115, 195, 255)
    tag.BackgroundTransparency = 0.52
    tag.ZIndex = 21
    tag.Parent = card
    Instance.new("UICorner", tag).CornerRadius = UDim.new(1, 0)

    local tagLbl = Instance.new("TextLabel")
    tagLbl.Name = RandStr(8)
    tagLbl.Size = UDim2.new(1, 0, 1, 0)
    tagLbl.BackgroundTransparency = 1
    tagLbl.Text = badge or "DÙNG"
    tagLbl.Font = Enum.Font.GothamBold
    tagLbl.TextSize = 8.5
    tagLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tagLbl.ZIndex = 22
    tagLbl.Parent = tag

    card.MouseButton1Click:Connect(function()
        TweenService:Create(cScale, T_TENSION, {Scale = 1.04}):Play()
        task.delay(0.12, function()
            if cScale.Parent then TweenService:Create(cScale, T_SPRING, {Scale = 1}):Play() end
        end)
        pcall(callback)
    end)
end

local function CreateSliderRow(parent, label, minVal, maxVal, initialVal, onChanged)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -4, 0, 44)
    holder.ZIndex = 20
    holder.Parent = parent
    ApplyGlass(holder, 15, 1.1, 0.54)

    local topLine = Instance.new("TextLabel")
    topLine.Name = RandStr(8)
    topLine.Size = UDim2.new(1, -20, 0, 18)
    topLine.Position = UDim2.new(0, 10, 0, 4)
    topLine.BackgroundTransparency = 1
    topLine.Text = string.format("%s: %d", label, initialVal)
    topLine.Font = Enum.Font.GothamBold
    topLine.TextSize = 10.5
    topLine.TextColor3 = Color3.fromRGB(245, 250, 255)
    topLine.TextXAlignment = Enum.TextXAlignment.Left
    topLine.ZIndex = 21
    topLine.Parent = holder

    local bar = Instance.new("Frame")
    bar.Name = RandStr(8)
    bar.Size = UDim2.new(1, -20, 0, 8)
    bar.Position = UDim2.new(0, 10, 0, 26)
    bar.BackgroundColor3 = Color3.fromRGB(35, 48, 70)
    bar.BackgroundTransparency = 0.35
    bar.BorderSizePixel = 0
    bar.ZIndex = 21
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local initRatio = math.clamp((initialVal - minVal) / math.max(1, maxVal - minVal), 0, 1)
    local fill = Instance.new("Frame")
    fill.Name = RandStr(8)
    fill.Size = UDim2.new(initRatio, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(115, 215, 255)
    fill.BorderSizePixel = 0
    fill.ZIndex = 22
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Name = RandStr(8)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(initRatio, 0, 0.5, 0)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 23
    knob.Parent = bar
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local draggingSlider = false
    local function ApplyPointer(xPos)
        local left = bar.AbsolutePosition.X
        local w = math.max(1, bar.AbsoluteSize.X)
        local r = math.clamp((xPos - left) / w, 0, 1)
        local val = math.floor(minVal + r * (maxVal - minVal) + 0.5)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, 0, 0.5, 0)
        topLine.Text = string.format("%s: %d", label, val)
        pcall(onChanged, val)
    end

    holder.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSlider = true
            ApplyPointer(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if draggingSlider and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
            ApplyPointer(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if draggingSlider and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1) then
            draggingSlider = false
        end
    end)
end

-- ==========================================
-- 5. FLY 360° MỌI HƯỚNG + TÙY CHỈNH TỐC ĐỘ FLY & CHẠY
-- ==========================================
local customWalkSpeed = 28
local speedEnabled = false
local flySpeedVal = 55
local flyEnabled = false
local flyConn
local flyBV, flyBG
local upHeld, downHeld = false, false

-- Duy trì tốc độ chạy mượt khi bật (tránh bị reset nhẹ lúc di chuyển)
task.spawn(function()
    while ScreenGui.Parent do
        if speedEnabled then
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.WalkSpeed ~= customWalkSpeed then
                    hum.WalkSpeed = customWalkSpeed
                end
            end)
        end
        task.wait(0.25)
    end
end)

-- Cụm nút Lên / Xuống gọn khi bay 360°
local FlyAltitudePad = Instance.new("Frame")
FlyAltitudePad.Size = UDim2.new(0, 124, 0, 40)
FlyAltitudePad.Position = UDim2.new(0.5, 0, 0.84, 0)
FlyAltitudePad.AnchorPoint = Vector2.new(0.5, 0.5)
FlyAltitudePad.Visible = false
FlyAltitudePad.ZIndex = 30
FlyAltitudePad.Parent = ScreenGui
ApplyGlass(FlyAltitudePad, 99, 1.2, 0.36)

local function MakeAltBtn(txt, xOff, setFlag)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 54, 0, 30)
    b.Position = UDim2.new(0.5, xOff, 0.5, 0)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10.5
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.AutoButtonColor = false
    b.ZIndex = 31
    b.Parent = FlyAltitudePad
    ApplyGlass(b, 99, 1.1, 0.45)
    b.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType.MouseButton1 then
            setFlag(true)
        end
    end)
    b.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            setFlag(false)
        end
    end)
end

MakeAltBtn("Lên ▲", -29, function(v) upHeld = v end)
MakeAltBtn("Xuống ▼", 29, function(v) downHeld = v end)

local function StopFreeFly()
    flyEnabled = false
    FlyAltitudePad.Visible = false
    upHeld, downHeld = false, false
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    pcall(function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end)
end

local function StartFreeFly()
    StopFreeFly()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    flyEnabled = true
    FlyAltitudePad.Visible = true
    pcall(function() hum.PlatformStand = true end)

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    flyBV = bv

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 3000
    bg.Parent = root
    flyBG = bg

    flyConn = RunService.RenderStepped:Connect(function()
        if not flyEnabled or not root.Parent then
            StopFreeFly()
            return
        end
        local cam = workspace.CurrentCamera
        if not cam then return end

        -- Bay 360° theo đúng hướng nhìn camera + joystick/phím di chuyển
        local move = hum.MoveDirection
        local look = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector
        local vel = Vector3.zero

        if move.Magnitude > 0.05 then
            local forwardAmt = move:Dot(Vector3.new(look.X, 0, look.Z).Unit)
            local rightAmt = move:Dot(Vector3.new(right.X, 0, right.Z).Unit)
            local dir3D = (look * forwardAmt + right * rightAmt)
            if dir3D.Magnitude > 0.05 then
                vel = vel + dir3D.Unit * flySpeedVal
            end
        end

        if upHeld or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vel = vel + Vector3.new(0, flySpeedVal, 0)
        end
        if downHeld or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vel = vel - Vector3.new(0, flySpeedVal, 0)
        end

        bv.Velocity = vel
        bg.CFrame = CFrame.lookAt(root.Position, root.Position + look)
    end)
end

-- ==========================================
-- 6. KỸ NĂNG XUẤT HỒN BAY -> NHẬP HỒN & SERVER HOP
-- ==========================================
local savedSpiritCF = nil
local astralBusy = false
local spiritCooldownEnd = 0

local function RunSpiritOutOfBodyTravel()
    local now = os.clock()
    if now < spiritCooldownEnd then
        PushIslandAlert("alert", string.format("Hồi chiêu: %ds", math.ceil(spiritCooldownEnd - now)), 1.6, nil, Color3.fromRGB(255, 195, 80))
        return
    end
    if astralBusy then return end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if not root or not cam then return end

    astralBusy = true
    spiritCooldownEnd = now + 4
    PushIslandAlert("alert", "Đang xuất hồn bay...", 1.5, nil, Color3.fromRGB(125, 225, 255))

    local startCF = root.CFrame
    local destCF = savedSpiritCF or (root.CFrame * CFrame.new(0, 12, -55))

    local spiritOrb = Instance.new("Part")
    spiritOrb.Name = RandStr(10)
    spiritOrb.Shape = Enum.PartType.Ball
    spiritOrb.Size = Vector3.new(2.2, 2.2, 2.2)
    spiritOrb.Material = Enum.Material.Neon
    spiritOrb.Color = Color3.fromRGB(125, 225, 255)
    spiritOrb.Transparency = 0.25
    spiritOrb.CanCollide = false
    spiritOrb.Anchored = true
    spiritOrb.CFrame = startCF
    spiritOrb.Parent = workspace

    local prevType = cam.CameraType
    pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)

    for i = 1, 26 do
        if not spiritOrb.Parent then break end
        local t = i / 26
        local ease = 1 - math.pow(1 - t, 3)
        local arc = math.sin(t * math.pi) * 6
        local pos = startCF.Position:Lerp(destCF.Position, ease) + Vector3.new(0, arc, 0)
        spiritOrb.CFrame = CFrame.lookAt(pos, destCF.Position)
        pcall(function()
            cam.CFrame = CFrame.lookAt(pos + Vector3.new(0, 2.5, 7), destCF.Position)
        end)
        RunService.RenderStepped:Wait()
    end

    pcall(function()
        if root.Parent then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = destCF + Vector3.new(0, 2.5, 0)
        end
    end)

    task.wait(0.06)
    pcall(function() cam.CameraType = prevType end)
    pcall(function() spiritOrb:Destroy() end)
    astralBusy = false
    PushIslandAlert("alert", "Đã nhập hồn!", 1.5, nil, Color3.fromRGB(85, 235, 155))
end

local autoReopenOnHop = true
local function QueueScriptReopen()
    if not autoReopenOnHop then return end
    local q = (queue_on_teleport or (syn and syn.queue_on_teleport))
    if q and getgenv and getgenv()._LG_RAW_SCRIPT_ then
        pcall(function() q(getgenv()._LG_RAW_SCRIPT_) end)
    end
end

local function QueryServers()
    local list = {}
    local cursor = ""
    for _ = 1, 3 do
        local url = string.format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
            game.PlaceId,
            cursor ~= "" and ("&cursor=" .. cursor) or ""
        )
        local ok, raw = pcall(function() return game:HttpGet(url) end)
        if not ok or not raw then break end
        local okD, parsed = pcall(function() return HttpService:JSONDecode(raw) end)
        if not okD or type(parsed) ~= "table" or type(parsed.data) ~= "table" then break end
        for _, srv in ipairs(parsed.data) do
            if type(srv) == "table" and srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 999) then
                table.insert(list, srv)
            end
        end
        if parsed.nextPageCursor and parsed.nextPageCursor ~= "" then cursor = parsed.nextPageCursor else break end
    end
    return list
end

-- ==========================================
-- 7. MODULE DOORS MỚI: ESP CỬA ĐÚNG + ESP ITEM DÙNG ĐƯỢC + ESP QUÁI & BÁO QUÁI ĐẾN
-- ==========================================
local DoorsView = Instance.new("Frame")
DoorsView.Name = RandStr(8)
DoorsView.Size = UDim2.new(1, 0, 1, -40)
DoorsView.Position = UDim2.new(0, 0, 0, 40)
DoorsView.BackgroundTransparency = 1
DoorsView.Visible = false
DoorsView.ZIndex = 18
DoorsView.Parent = RightWorkspace

local DoorsScroll = Instance.new("ScrollingFrame")
DoorsScroll.Name = RandStr(8)
DoorsScroll.Size = UDim2.new(1, 0, 1, 0)
DoorsScroll.BackgroundTransparency = 1
DoorsScroll.ScrollBarThickness = 2
DoorsScroll.ScrollBarImageColor3 = Color3.fromRGB(145, 220, 255)
DoorsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DoorsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DoorsScroll.Active = true
DoorsScroll.ZIndex = 19
DoorsScroll.Parent = DoorsView

local DoorsLayout = Instance.new("UIListLayout")
DoorsLayout.Padding = UDim.new(0, 7)
DoorsLayout.SortOrder = Enum.SortOrder.LayoutOrder
DoorsLayout.Parent = DoorsScroll

local espFolder = Instance.new("Folder")
espFolder.Name = RandStr(10)
espFolder.Parent = ScreenGui

local doorEspOn = false
local itemEspOn = false
local entityEspOn = false
local entityAlertOn = false
local alertedEntities = {}

local function ClearEspTags(category)
    for _, child in ipairs(espFolder:GetChildren()) do
        if child:GetAttribute("Cat") == category then
            pcall(function() child:Destroy() end)
        end
    end
end

local function AttachEspVisual(targetInst, anchorPart, textStr, color3, catTag)
    if not targetInst or not anchorPart or not anchorPart.Parent then return end
    if targetInst:FindFirstChild("_LG_HL_") then return end

    local hl = Instance.new("Highlight")
    hl.Name = "_LG_HL_"
    hl.FillColor = color3
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.55
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = targetInst
    hl:SetAttribute("Cat", catTag)
    hl.Parent = espFolder

    local bb = Instance.new("BillboardGui")
    bb.Name = RandStr(8)
    bb.Size = UDim2.new(0, 110, 0, 20)
    bb.StudsOffset = Vector3.new(0, 2.2, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = anchorPart
    bb:SetAttribute("Cat", catTag)
    bb.Parent = espFolder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
    lbl.BackgroundTransparency = 0.35
    lbl.Text = textStr
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9.5
    lbl.TextColor3 = color3
    lbl.Parent = bb
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(1, 0)
end

-- Chỉ lấy vật phẩm dùng được thật sự (bỏ kệ sách / đồ trang trí)
local USABLE_ITEM_NAMES = {
    Key = true,
    KeyObtain = true,
    Lockpick = true,
    Lighter = true,
    Flashlight = true,
    Vitamins = true,
    Battery = true,
    Crucifix = true,
    SkeletonKey = true,
    Bandage = true,
    Shakelight = true,
    NVCS = true,
    LaserPointer = true
}

local function IsUsableDoorItem(obj)
    if not obj or not obj.Parent then return false end
    local n = obj.Name
    if USABLE_ITEM_NAMES[n] then return true end
    -- Chỉ nhận Tool hoặc Model/Part có ProximityPrompt/ClickDetector thực thụ (không phải kệ/tủ/đèn trang trí)
    if obj:IsA("Tool") then return true end
    local lower = string.lower(n)
    if string.find(lower, "shelf") or string.find(lower, "book") or string.find(lower, "drawer")
        or string.find(lower, "cabinet") or string.find(lower, "table") or string.find(lower, "chair")
        or string.find(lower, "plant") or string.find(lower, "curtain") or string.find(lower, "decor") then
        return false
    end
    if obj:FindFirstChildWhichIsA("ProximityPrompt", true) or obj:FindFirstChildWhichIsA("ClickDetector", true) then
        if string.find(lower, "key") or string.find(lower, "light") or string.find(lower, "battery")
            or string.find(lower, "vitamin") or string.find(lower, "lockpick") or string.find(lower, "crucifix") then
            return true
        end
    end
    return false
end

local function FindTrueDoorPart(room)
    if not room then return nil end
    local doorModel = room:FindFirstChild("Door")
    if doorModel then
        if doorModel:IsA("Model") and doorModel.PrimaryPart then
            return doorModel, doorModel.PrimaryPart
        end
        local p = doorModel:FindFirstChildWhichIsA("BasePart", true)
        if p then return doorModel, p end
    end
    return nil, nil
end

local DOOR_ENTITIES = {
    RushMoving = "Rush",
    AmbushMoving = "Ambush",
    Eyes = "Eyes",
    SeekMoving = "Seek",
    Screech = "Screech",
    Dupe = "Dupe",
    FigureRig = "Figure",
    Halt = "Halt"
}

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local rooms = workspace:FindFirstChild("CurrentRooms")

            -- 1. ESP Cửa đúng (phòng cao nhất hiện tại)
            if doorEspOn and rooms then
                ClearEspTags("door")
                local highest = -1
                local targetRoom = nil
                for _, r in ipairs(rooms:GetChildren()) do
                    local idx = tonumber(r.Name)
                    if idx and idx > highest then
                        highest = idx
                        targetRoom = r
                    end
                end
                if targetRoom then
                    local dModel, dPart = FindTrueDoorPart(targetRoom)
                    if dModel and dPart then
                        local distStr = root and string.format("Cửa #%d (%dm)", highest + 1, math.floor((dPart.Position - root.Position).Magnitude / 3.5)) or string.format("Cửa #%d", highest + 1)
                        AttachEspVisual(dModel, dPart, distStr, Color3.fromRGB(95, 235, 165), "door")
                    end
                end
            else
                ClearEspTags("door")
            end

            -- 2. ESP Item dùng được
            if itemEspOn and rooms then
                ClearEspTags("item")
                for _, desc in ipairs(rooms:GetDescendants()) do
                    if IsUsableDoorItem(desc) then
                        local part = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            AttachEspVisual(desc, part, desc.Name, Color3.fromRGB(255, 215, 95), "item")
                        end
                    end
                end
            else
                ClearEspTags("item")
            end

            -- 3. ESP Quái & Thông báo quái đến
            if entityEspOn or entityAlertOn then
                if entityEspOn then ClearEspTags("entity") end
                for _, obj in ipairs(workspace:GetChildren()) do
                    local labelName = DOOR_ENTITIES[obj.Name]
                    if labelName then
                        if entityAlertOn and not alertedEntities[obj] then
                            alertedEntities[obj] = true
                            PushIslandAlert("alert", "DOORS: " .. labelName .. " đang tới!", 3.2, nil, Color3.fromRGB(255, 85, 95))
                        end
                        if entityEspOn then
                            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                AttachEspVisual(obj, part, "Quái: " .. labelName, Color3.fromRGB(255, 95, 110), "entity")
                            end
                        end
                    end
                end
            else
                ClearEspTags("entity")
            end
        end)
        task.wait(0.35)
    end
end)

CreateToggleRow(DoorsScroll, "ESP Cửa đúng", "Đánh dấu cửa mở đường tiếp theo", false, function(on)
    doorEspOn = on
    if not on then ClearEspTags("door") end
end)

CreateToggleRow(DoorsScroll, "ESP Item dùng được", "Chỉ hiện chìa khóa/đèn/thuốc, bỏ kệ trang trí", false, function(on)
    itemEspOn = on
    if not on then ClearEspTags("item") end
end)

CreateToggleRow(DoorsScroll, "ESP Quái", "Làm nổi bật quái xuất hiện trong phòng", false, function(on)
    entityEspOn = on
    if not on then ClearEspTags("entity") end
end)

CreateToggleRow(DoorsScroll, "Thông báo quái đến", "Báo lên Dynamic Island khi quái spawn", false, function(on)
    entityAlertOn = on
    if on then
        PushIslandAlert("alert", "Đã bật cảnh báo quái DOORS", 1.8, nil, Color3.fromRGB(255, 195, 80))
    end
end)

-- ==========================================
-- 8. HỘP XÁC NHẬN MỞ MENU TỪ HÀNG DỌC BÊN TRÁI (KHÔNG MỞ NHIỀU MENU)
-- ==========================================
local ConfirmOverlay = Instance.new("Frame")
ConfirmOverlay.Name = RandStr(8)
ConfirmOverlay.Size = UDim2.new(1, -12, 0, 122)
ConfirmOverlay.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmOverlay.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmOverlay.Visible = false
ConfirmOverlay.ZIndex = 26
ConfirmOverlay.Parent = RightWorkspace
ApplyGlass(ConfirmOverlay, 20, 1.35, 0.22)

local ConfirmScale = Instance.new("UIScale")
ConfirmScale.Scale = 0.88
ConfirmScale.Parent = ConfirmOverlay

local ConfirmPrompt = Instance.new("TextLabel")
ConfirmPrompt.Name = RandStr(8)
ConfirmPrompt.Size = UDim2.new(1, -20, 0, 50)
ConfirmPrompt.Position = UDim2.new(0, 10, 0, 10)
ConfirmPrompt.BackgroundTransparency = 1
ConfirmPrompt.Text = "Xác nhận mở menu?"
ConfirmPrompt.Font = Enum.Font.GothamBold
ConfirmPrompt.TextSize = 11.5
ConfirmPrompt.TextColor3 = Color3.fromRGB(250, 252, 255)
ConfirmPrompt.ZIndex = 27
ConfirmPrompt.Parent = ConfirmOverlay

local pendingTargetMode = nil

local function HideConfirmBox()
    local tw = TweenService:Create(ConfirmScale, T_TENSION, {Scale = 0.88})
    tw:Play()
    tw.Completed:Connect(function()
        ConfirmOverlay.Visible = false
    end)
end

local function SwitchWorkspaceMode(targetMode)
    if animBusy then return end
    if currentViewMode == targetMode then return end
    animBusy = true
    currentViewMode = targetMode

    MainView.Visible = false
    DoorsView.Visible = false

    task.delay(0.14, function()
        if currentViewMode == targetMode and MainShell.Parent then
            if targetMode == "MAIN" then
                ModeTitleLbl.Text = "MENU CHÍNH"
                MainView.Visible = true
            elseif targetMode == "DOORS" then
                ModeTitleLbl.Text = "MENU DOORS"
                DoorsView.Visible = true
            end
        end
        animBusy = false
    end)
end

local function AskConfirmMode(targetMode, displayName)
    if currentViewMode == targetMode then
        SwitchWorkspaceMode("MAIN")
        return
    end
    pendingTargetMode = targetMode
    ConfirmPrompt.Text = string.format("Xác nhận mở %s?\nGiao diện sẽ chuyển sang menu này.", displayName)
    ConfirmOverlay.Visible = true
    ConfirmScale.Scale = 0.86
    TweenService:Create(ConfirmScale, T_SPRING, {Scale = 1}):Play()
end

local function MakeDlgBtn(text, xAnchor, color3, onPress)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.44, 0, 0, 32)
    b.Position = UDim2.new(xAnchor > 0.5 and 0.94 or 0.06, 0, 1, -14)
    b.AnchorPoint = Vector2.new(xAnchor > 0.5 and 1 or 0, 1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.AutoButtonColor = false
    b.ZIndex = 27
    b.Parent = ConfirmOverlay
    ApplyGlass(b, 99, 1.15, 0.35)
    b.BackgroundColor3 = color3
    b.MouseButton1Click:Connect(onPress)
end

MakeDlgBtn("Xác nhận", 1, Color3.fromRGB(55, 175, 125), function()
    local modeToGo = pendingTargetMode
    pendingTargetMode = nil
    HideConfirmBox()
    task.delay(0.1, function()
        if modeToGo then SwitchWorkspaceMode(modeToGo) end
    end)
end)

MakeDlgBtn("Hủy", 0, Color3.fromRGB(165, 55, 65), function()
    pendingTargetMode = nil
    HideConfirmBox()
end)

-- Tạo nút trên hàng dọc bên trái (bấm lại menu đang mở để trở về Menu chính)
local function AddLeftRailItem(shortLabel, modeKey, fullTitle)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -2, 0, 38)
    b.Text = shortLabel
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10.5
    b.TextColor3 = Color3.fromRGB(245, 250, 255)
    b.AutoButtonColor = false
    b.ZIndex = 19
    b.Parent = LeftRail
    local cCorner, cStroke = ApplyGlass(b, 14, 1.2, 0.46)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = b

    b.MouseButton1Click:Connect(function()
        TweenService:Create(cScale, T_TENSION, {Scale = 1.06}):Play()
        task.delay(0.12, function()
            if cScale.Parent then TweenService:Create(cScale, T_SPRING, {Scale = 1}):Play() end
        end)
        if modeKey == "MAIN" then
            HideConfirmBox()
            SwitchWorkspaceMode("MAIN")
        else
            AskConfirmMode(modeKey, fullTitle)
        end
    end)
    return b
end

AddLeftRailItem("Chính", "MAIN", "Menu Chính")
AddLeftRailItem("DOORS", "DOORS", "Menu DOORS")

-- ==========================================
-- 9. NỘI DUNG CÁC TAB CHÍNH Ở TRÊN
-- ==========================================
-- Tab 1: Bay & Tốc độ (Fly 360° + thanh trượt tùy chỉnh tốc độ)
CreateToggleRow(MainPages[1], "Bay 360° mọi hướng", "Bay theo góc nhìn + nút Lên/Xuống", false, function(on)
    if on then StartFreeFly() else StopFreeFly() end
end)

CreateSliderRow(MainPages[1], "Tốc độ Fly", 15, 160, flySpeedVal, function(val)
    flySpeedVal = val
end)

CreateToggleRow(MainPages[1], "Tăng tốc chạy (Speed)", "Duy trì tốc độ di chuyển đã chọn", false, function(on)
    speedEnabled = on
    pcall(function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = on and customWalkSpeed or 16 end
    end)
end)

CreateSliderRow(MainPages[1], "Tốc độ chạy", 16, 120, customWalkSpeed, function(val)
    customWalkSpeed = val
    if speedEnabled then
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = customWalkSpeed end
        end)
    end
end)

-- Tab 2: Kỹ năng
CreateActionRow(MainPages[2], "Xuất hồn bay -> Nhập hồn", "Bay linh hồn tới đích rồi nhập hồn", "DÙNG", function()
    RunSpiritOutOfBodyTravel()
end)

CreateActionRow(MainPages[2], "Lưu điểm xuất hồn", "Lưu vị trí hiện tại làm điểm bay tới", "LƯU", function()
    pcall(function()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            savedSpiritCF = root.CFrame
            PushIslandAlert("alert", "Đã lưu điểm xuất hồn", 1.5, nil, Color3.fromRGB(125, 225, 255))
        end
    end)
end)

CreateToggleRow(MainPages[2], "Sáng toàn map", "Tăng độ sáng & giảm sương mù", false, function(on)
    pcall(function()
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
end)

-- Tab 3: Server
CreateToggleRow(MainPages[3], "Tự mở lại khi đổi server", "Giữ menu tự bật lại khi vào server mới", true, function(on)
    autoReopenOnHop = on
    if on then QueueScriptReopen() end
end)

CreateActionRow(MainPages[3], "Vào lại server này", "Rejoin đúng server hiện tại", "VÀO", function()
    QueueScriptReopen()
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end)

CreateActionRow(MainPages[3], "Vào server ngẫu nhiên", "Chuyển sang server khác ngẫu nhiên", "ĐỔI", function()
    QueueScriptReopen()
    local list = QueryServers()
    if #list > 0 then
        local pick = list[math.random(1, #list)]
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LocalPlayer) end)
    else
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end
end)

CreateActionRow(MainPages[3], "Vào server ít người nhất", "Vào server công khai ít người nhất", "VÀO", function()
    QueueScriptReopen()
    local list = QueryServers()
    if #list > 0 then
        table.sort(list, function(a, b) return (a.playing or 0) < (b.playing or 0) end)
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, list[1].id, LocalPlayer) end)
    else
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end
end)

-- ==========================================
-- 10. ĐÓNG / MỞ DYNAMIC ISLAND <-> MENU MƯỢT MÀ
-- ==========================================
local function CollapseIsland()
    if animBusy or not menuExpanded then return end
    animBusy = true
    menuExpanded = false
    ConfirmOverlay.Visible = false
    RightWorkspace.Visible = false
    LeftRail.Visible = false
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

local function ExpandIsland()
    if animBusy or menuExpanded then return end
    animBusy = true
    menuExpanded = true
    WaveZone.Visible = false
    AlertZone.Visible = false
    SpinFish(180)

    TweenService:Create(ShellCorner, T_EXPAND, {CornerRadius = UDim.new(0, 26)}):Play()
    local tw = TweenService:Create(MainShell, T_EXPAND, {
        Size = UDim2.new(0, PANEL_W, 0, PANEL_H),
        Position = UDim2.new(0.5, 0, 0, TOP_Y),
        BackgroundTransparency = 0.32
    })
    tw:Play()
    task.delay(0.15, function()
        if menuExpanded and MainShell.Parent then
            LeftRail.Visible = true
            RightWorkspace.Visible = true
        end
    end)
    tw.Completed:Connect(function()
        if menuExpanded then
            LeftRail.Visible = true
            RightWorkspace.Visible = true
        end
        animBusy = false
    end)
end

FishBtn.MouseButton1Click:Connect(CollapseIsland)
WaveZone.MouseButton1Click:Connect(ExpandIsland)
AlertZone.MouseButton1Click:Connect(ExpandIsland)

SwitchTopTab(1)
menuExpanded = true
QueueScriptReopen()
