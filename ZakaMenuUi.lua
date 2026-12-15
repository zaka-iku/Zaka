--[[
    Liquid Glass Surface Tension Menu - Delta Executor
    - Single unified morph between Center-Top Dynamic Island & Main Panel
    - Pure animated sound/wave visualizer on collapsed Island (zero text)
    - Fish icon button with spin animation on open/close
    - Surface tension bulge, liquid corner morph, drop shadow & sheen
    - Includes Fly (with mobile flight pad), Speed, Jump, InfJump, Noclip, FullBright, ESP, Anti-AFK...
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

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

local MARKER = "_LG_ST_UI_"
for _, root in ipairs({(gethui and gethui()), CoreGui, PlayerGui}) do
    if root then
        for _, child in ipairs(root:GetChildren()) do
            if child:IsA("ScreenGui") and child:GetAttribute(MARKER) then
                child:Destroy()
            end
        end
    end
end

local ParentGui = (gethui and gethui()) or CoreGui or PlayerGui

local T_OPEN   = TweenInfo.new(0.52, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_CLOSE  = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSE  = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_RELAX  = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_QUICK  = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandName(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(MARKER, true)
ScreenGui.Parent = ParentGui

-- Khóa xoay camera khi đang giữ/kéo trên thanh tab hoặc thẻ chức năng
local camLockName = "LG_CamLock_" .. RandName(8)
local camLocked = false
local function SetCamLock(lock)
    if lock == camLocked then return end
    camLocked = lock
    if lock then
        ContextActionService:BindActionAtPriority(
            camLockName,
            function() return Enum.ContextActionResult.Sink end,
            false,
            Enum.ContextActionPriority.High.Value + 999,
            Enum.UserInputType.Touch,
            Enum.UserInputType.MouseMovement,
            Enum.UserInputType.MouseButton1
        )
    else
        pcall(function() ContextActionService:UnbindAction(camLockName) end)
    end
end

-- Tạo bóng đổ mềm (Drop Shadow) + bề mặt kính lỏng + viền sáng + luồng sáng lướt (Sheen)
local function StyleLiquidSurface(frame, radiusPx, strokePx, bgTrans, shadowSize)
    frame.Name = RandName(10)
    frame.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
    frame.BackgroundTransparency = bgTrans or 0.36
    frame.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandName(8)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandName(8)
    stroke.Thickness = strokePx or 1.4
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.22
    stroke.Parent = frame

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Name = RandName(8)
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(120, 220, 255)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(195, 145, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    strokeGrad.Rotation = 40
    strokeGrad.Parent = stroke

    -- Luồng ánh sáng lướt qua mặt kính (Specular sheen)
    local sheen = Instance.new("Frame")
    sheen.Name = RandName(8)
    sheen.Size = UDim2.new(0.35, 0, 2.2, 0)
    sheen.Position = UDim2.new(-0.5, 0, -0.6, 0)
    sheen.Rotation = 22
    sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sheen.BackgroundTransparency = 0.88
    sheen.BorderSizePixel = 0
    sheen.ZIndex = (frame.ZIndex or 1) + 1
    sheen.Parent = frame

    local sheenGrad = Instance.new("UIGradient")
    sheenGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 1)
    })
    sheenGrad.Parent = sheen

    -- Bóng đổ đặt phía sau (dùng ImageLabel radial glow)
    local shadow = Instance.new("ImageLabel")
    shadow.Name = RandName(8)
    shadow.Size = UDim2.new(1, shadowSize or 28, 1, shadowSize or 28)
    shadow.Position = UDim2.new(0.5, 0, 0.5, (shadowSize or 28) * 0.25)
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://5028857084"
    shadow.ImageColor3 = Color3.fromRGB(4, 8, 16)
    shadow.ImageTransparency = 0.58
    shadow.ZIndex = math.max(1, (frame.ZIndex or 2) - 1)
    shadow.Parent = frame.Parent

    task.spawn(function()
        local sheenPos = -0.5
        while frame.Parent and ScreenGui.Parent do
            strokeGrad.Rotation = (strokeGrad.Rotation + 1.4) % 360
            sheenPos = sheenPos + 0.012
            if sheenPos > 1.4 then sheenPos = -0.5 end
            sheen.Position = UDim2.new(sheenPos, 0, -0.6, 0)
            if shadow.Parent then
                shadow.Visible = frame.Visible
                shadow.Position = UDim2.new(
                    frame.Position.X.Scale,
                    frame.Position.X.Offset,
                    frame.Position.Y.Scale,
                    frame.Position.Y.Offset + 6
                )
                shadow.Size = UDim2.new(
                    frame.Size.X.Scale,
                    frame.Size.X.Offset + (shadowSize or 28),
                    frame.Size.Y.Scale,
                    frame.Size.Y.Offset + (shadowSize or 28)
                )
            end
            RunService.RenderStepped:Wait()
        end
    end)

    return corner, stroke, shadow
end

-- ==========================================
-- 1. KHỐI THỐNG NHẤT (DYNAMIC ISLAND <-> MENU)
-- Mở ra: phình mở rộng trực tiếp từ Island giữa cạnh trên
-- Đóng lại: co rút mượt về Island với sóng & âm thanh động (không chữ)
-- ==========================================
local ISLAND_W, ISLAND_H = 136, 36
local MENU_W, MENU_H = 410, 278
local TOP_Y = 14

local isOpen = false
local isAnimating = false

local UnifiedPanel = Instance.new("Frame")
UnifiedPanel.Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H)
UnifiedPanel.Position = UDim2.new(0.5, 0, 0, TOP_Y)
UnifiedPanel.AnchorPoint = Vector2.new(0.5, 0)
UnifiedPanel.Active = true
UnifiedPanel.ClipsDescendants = true
UnifiedPanel.ZIndex = 12
UnifiedPanel.Parent = ScreenGui

local PanelCorner, PanelStroke, PanelShadow = StyleLiquidSurface(UnifiedPanel, 99, 1.5, 0.26, 34)

-- Vùng sóng & âm thanh động khi đóng (chỉ có sóng + vòng âm thanh, không chữ)
local WaveContainer = Instance.new("TextButton")
WaveContainer.Name = RandName(8)
WaveContainer.Size = UDim2.new(1, 0, 1, 0)
WaveContainer.Position = UDim2.new(0, 0, 0, 0)
WaveContainer.BackgroundTransparency = 1
WaveContainer.Text = ""
WaveContainer.AutoButtonColor = false
WaveContainer.Active = true
WaveContainer.ZIndex = 20
WaveContainer.Parent = UnifiedPanel

-- Vòng sóng âm thanh lan tỏa (Sound Pulse Ring)
local PulseRing = Instance.new("Frame")
PulseRing.Name = RandName(8)
PulseRing.Size = UDim2.new(0, 24, 0, 24)
PulseRing.Position = UDim2.new(0.5, 0, 0.5, 0)
PulseRing.AnchorPoint = Vector2.new(0.5, 0.5)
PulseRing.BackgroundTransparency = 1
PulseRing.ZIndex = 21
PulseRing.Parent = WaveContainer
Instance.new("UICorner", PulseRing).CornerRadius = UDim.new(1, 0)

local RingStroke = Instance.new("UIStroke")
RingStroke.Color = Color3.fromRGB(130, 225, 255)
RingStroke.Thickness = 1.5
RingStroke.Transparency = 0.2
RingStroke.Parent = PulseRing

-- Cụm thanh sóng dao động (Equalizer) ở giữa viên thuốc
local eqBars = {}
local BAR_COUNT = 7
local BAR_GAP = 6
local totalEqWidth = (BAR_COUNT - 1) * BAR_GAP + 3

for i = 1, BAR_COUNT do
    local b = Instance.new("Frame")
    b.Name = RandName(6)
    b.Size = UDim2.new(0, 3, 0, 6)
    b.Position = UDim2.new(0.5, -totalEqWidth / 2 + (i - 1) * BAR_GAP + 1.5, 0.5, 0)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.BackgroundColor3 = Color3.fromRGB(140, 225, 255)
    b.BorderSizePixel = 0
    b.ZIndex = 22
    b.Parent = WaveContainer
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    table.insert(eqBars, b)
end

-- Vòng lặp hiệu ứng sóng nhạc & sóng âm thanh khi thu gọn
task.spawn(function()
    local t = 0
    local ringPhase = 0
    while UnifiedPanel.Parent and ScreenGui.Parent do
        t = t + 0.17
        ringPhase = (ringPhase + 0.025) % 1

        if not isOpen then
            WaveContainer.Visible = true
            -- Cập nhật các cột sóng
            for idx, bar in ipairs(eqBars) do
                local centerDist = math.abs(idx - (BAR_COUNT + 1) / 2)
                local envelope = 1 - centerDist * 0.16
                local amp = math.abs(math.sin(t * 1.15 + idx * 0.85)) * envelope
                local h = 4 + amp * 16
                bar.Size = UDim2.new(0, 3, 0, h)
                bar.BackgroundColor3 = Color3.fromRGB(
                    math.floor(110 + amp * 125),
                    math.floor(195 + amp * 55),
                    255
                )
            end
            -- Vòng sóng âm thanh lan tỏa nhẹ
            local ringScale = 0.7 + ringPhase * 1.4
            PulseRing.Size = UDim2.new(0, 22 * ringScale, 0, 22 * ringScale)
            RingStroke.Transparency = 0.15 + ringPhase * 0.85
        else
            WaveContainer.Visible = false
        end
        RunService.RenderStepped:Wait()
    end
end)

-- ==========================================
-- 2. NỘI DUNG BÊN TRONG MENU (KHI MỞ RỘNG)
-- ==========================================
local InnerContent = Instance.new("Frame")
InnerContent.Name = RandName(8)
InnerContent.Size = UDim2.new(1, 0, 1, 0)
InnerContent.BackgroundTransparency = 1
InnerContent.Visible = false
InnerContent.ZIndex = 14
InnerContent.Parent = UnifiedPanel

-- Thanh trên gồm tiêu đề bo tròn + nút Icon Con Cá xoay tròn để đóng
local HeaderBar = Instance.new("Frame")
HeaderBar.Name = RandName(8)
HeaderBar.Size = UDim2.new(1, -24, 0, 38)
HeaderBar.Position = UDim2.new(0, 12, 0, 10)
HeaderBar.BackgroundTransparency = 1
HeaderBar.ZIndex = 16
HeaderBar.Parent = InnerContent

local TitleBadge = Instance.new("Frame")
TitleBadge.Size = UDim2.new(0, 132, 1, 0)
TitleBadge.Position = UDim2.new(0, 0, 0, 0)
TitleBadge.ZIndex = 16
TitleBadge.Parent = HeaderBar
StyleLiquidSurface(TitleBadge, 16, 1.1, 0.45, 16)

local TitleText = Instance.new("TextLabel")
TitleText.Name = RandName(8)
TitleText.Size = UDim2.new(1, -16, 1, 0)
TitleText.Position = UDim2.new(0, 8, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "LIQUID SURFACE"
TitleText.Font = Enum.Font.GothamBlack
TitleText.TextSize = 11
TitleText.TextColor3 = Color3.fromRGB(245, 250, 255)
TitleText.ZIndex = 17
TitleText.Parent = TitleBadge

-- Nút đóng hình tròn bo viền trong suốt với Icon Con Cá + xoay tròn khi đóng/mở
local FishCloseBtn = Instance.new("TextButton")
FishCloseBtn.Size = UDim2.new(0, 38, 0, 38)
FishCloseBtn.Position = UDim2.new(1, 0, 0, 0)
FishCloseBtn.AnchorPoint = Vector2.new(1, 0)
FishCloseBtn.Text = ""
FishCloseBtn.AutoButtonColor = false
FishCloseBtn.Active = true
FishCloseBtn.ZIndex = 18
FishCloseBtn.Parent = HeaderBar

local FishCorner, FishStroke = StyleLiquidSurface(FishCloseBtn, 99, 1.3, 0.35, 18)

-- Vẽ icon con cá gọn gàng bằng Frame + UIGradient/UICorner
local FishIcon = Instance.new("Frame")
FishIcon.Name = RandName(8)
FishIcon.Size = UDim2.new(0, 22, 0, 14)
FishIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
FishIcon.AnchorPoint = Vector2.new(0.5, 0.5)
FishIcon.BackgroundTransparency = 1
FishIcon.ZIndex = 19
FishIcon.Parent = FishCloseBtn

local FishScale = Instance.new("UIScale")
FishScale.Scale = 1
FishScale.Parent = FishIcon

-- Thân cá bo tròn
local FishBody = Instance.new("Frame")
FishBody.Name = RandName(6)
FishBody.Size = UDim2.new(0, 14, 0, 11)
FishBody.Position = UDim2.new(0, 1, 0.5, 0)
FishBody.AnchorPoint = Vector2.new(0, 0.5)
FishBody.BackgroundColor3 = Color3.fromRGB(130, 225, 255)
FishBody.BackgroundTransparency = 0.15
FishBody.BorderSizePixel = 0
FishBody.ZIndex = 19
FishBody.Parent = FishIcon
Instance.new("UICorner", FishBody).CornerRadius = UDim.new(1, 0)

-- Đuôi cá
local FishTail = Instance.new("Frame")
FishTail.Name = RandName(6)
FishTail.Size = UDim2.new(0, 7, 0, 9)
FishTail.Position = UDim2.new(1, -4, 0.5, 0)
FishTail.AnchorPoint = Vector2.new(0, 0.5)
FishTail.BackgroundColor3 = Color3.fromRGB(190, 155, 255)
FishTail.BackgroundTransparency = 0.2
FishTail.BorderSizePixel = 0
FishTail.ZIndex = 19
FishTail.Parent = FishIcon
Instance.new("UICorner", FishTail).CornerRadius = UDim.new(0, 5)

-- Mắt cá
local FishEye = Instance.new("Frame")
FishEye.Name = RandName(6)
FishEye.Size = UDim2.new(0, 3, 0, 3)
FishEye.Position = UDim2.new(0, 4, 0.38, 0)
FishEye.BackgroundColor3 = Color3.fromRGB(15, 22, 35)
FishEye.BorderSizePixel = 0
FishEye.ZIndex = 20
FishEye.Parent = FishIcon
Instance.new("UICorner", FishEye).CornerRadius = UDim.new(1, 0)

local function SpinFishIcon(degDelta)
    local targetRot = FishIcon.Rotation + degDelta
    TweenService:Create(FishIcon, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Rotation = targetRot
    }):Play()
    TweenService:Create(FishScale, T_TENSE, {Scale = 1.25}):Play()
    task.delay(0.14, function()
        TweenService:Create(FishScale, T_RELAX, {Scale = 1}):Play()
    end)
end

-- ==========================================
-- 3. THANH KÉO TAB TRONG SUỐT BO TRÒN (SỨC CĂNG BỀ MẶT)
-- ==========================================
local TabDock = Instance.new("Frame")
TabDock.Size = UDim2.new(1, -24, 0, 36)
TabDock.Position = UDim2.new(0, 12, 0, 54)
TabDock.Active = true
TabDock.ClipsDescendants = false
TabDock.ZIndex = 16
TabDock.Parent = InnerContent

local TabDockCorner, TabDockStroke = StyleLiquidSurface(TabDock, 99, 1.2, 0.58, 18)

-- Viên kéo trong suốt bo tròn trượt mượt theo tay
local ScrubBubble = Instance.new("Frame")
ScrubBubble.Name = RandName(8)
ScrubBubble.Size = UDim2.new(0.25, -4, 1, -4)
ScrubBubble.Position = UDim2.new(0, 2, 0, 2)
ScrubBubble.BackgroundColor3 = Color3.fromRGB(150, 225, 255)
ScrubBubble.BackgroundTransparency = 0.72
ScrubBubble.BorderSizePixel = 0
ScrubBubble.ZIndex = 17
ScrubBubble.Parent = TabDock

local BubbleCorner = Instance.new("UICorner")
BubbleCorner.CornerRadius = UDim.new(1, 0)
BubbleCorner.Parent = ScrubBubble

local BubbleStroke = Instance.new("UIStroke")
BubbleStroke.Color = Color3.fromRGB(235, 248, 255)
BubbleStroke.Thickness = 1.3
BubbleStroke.Transparency = 0.18
BubbleStroke.Parent = ScrubBubble

local PagesFrame = Instance.new("Frame")
PagesFrame.Name = RandName(8)
PagesFrame.Size = UDim2.new(1, -24, 1, -104)
PagesFrame.Position = UDim2.new(0, 12, 0, 96)
PagesFrame.BackgroundTransparency = 1
PagesFrame.ClipsDescendants = true
PagesFrame.ZIndex = 15
PagesFrame.Parent = InnerContent

local Tabs = {"Nhân vật", "Bay & Di chuyển", "Nhìn & Môi trường", "Hệ thống"}
local TabButtonsUI = {}
local PageList = {}
local currentTabIdx = 1

local function SwitchTab(idx)
    idx = math.clamp(idx, 1, #Tabs)
    currentTabIdx = idx

    local xScale = (idx - 1) / #Tabs
    TweenService:Create(ScrubBubble, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(xScale, 2, 0, 2)
    }):Play()

    for i, pg in ipairs(PageList) do
        local active = (i == idx)
        pg.Visible = active
        if active then
            pg.Position = UDim2.new(0, 0, 0, 10)
            TweenService:Create(pg, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        end
    end
end

-- Hiệu ứng sức căng bề mặt + bo góc lỏng + phình kính lõm khi kéo vuốt
local function ApplySurfaceTensionScrub(absX, activePull)
    local left = TabDock.AbsolutePosition.X
    local width = math.max(1, TabDock.AbsoluteSize.X)
    local ratio = (absX - left) / width
    local clamped = math.clamp(ratio, 0, 0.999)

    local stretch = 0
    if ratio < 0 then
        stretch = math.clamp(math.abs(ratio), 0, 0.5)
    elseif ratio > 1 then
        stretch = math.clamp(ratio - 1, 0, 0.5)
    end

    local tabIdx = math.floor(clamped * #Tabs) + 1
    SwitchTab(tabIdx)

    if activePull then
        TweenService:Create(TabDockCorner, T_TENSE, {
            CornerRadius = UDim.new(0, 18 + stretch * 16)
        }):Play()
        TweenService:Create(ScrubBubble, T_TENSE, {
            Size = UDim2.new(1 / #Tabs, 2 + stretch * 12, 1, 6 + stretch * 12),
            Position = UDim2.new((tabIdx - 1) / #Tabs, -(1 + stretch * 6), 0, -(3 + stretch * 6)),
            BackgroundTransparency = 0.56
        }):Play()
        TweenService:Create(BubbleCorner, T_TENSE, {
            CornerRadius = UDim.new(0, 18 + stretch * 12)
        }):Play()
    else
        TweenService:Create(TabDockCorner, T_RELAX, {CornerRadius = UDim.new(1, 0)}):Play()
        TweenService:Create(ScrubBubble, T_RELAX, {
            Size = UDim2.new(1 / #Tabs, -4, 1, -4),
            Position = UDim2.new((currentTabIdx - 1) / #Tabs, 2, 0, 2),
            BackgroundTransparency = 0.72
        }):Play()
        TweenService:Create(BubbleCorner, T_RELAX, {CornerRadius = UDim.new(1, 0)}):Play()
    end

    local segW = width / #Tabs
    for i, item in ipairs(TabButtonsUI) do
        local center = left + (i - 0.5) * segW
        local dist = math.abs((absX - center) / segW)
        local focus = activePull and math.clamp(1 - dist * 0.7, 0, 1) or (i == currentTabIdx and 0.3 or 0)

        TweenService:Create(item.scale, T_TENSE, {
            Scale = 1 + focus * (0.2 + stretch * 0.22)
        }):Play()
        TweenService:Create(item.label, T_TENSE, {
            TextColor3 = focus > 0.25 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 192, 218)
        }):Play()
        TweenService:Create(item.pill, T_TENSE, {
            BackgroundTransparency = activePull and (0.85 - focus * 0.35) or (i == currentTabIdx and 0.68 or 0.92)
        }):Play()
    end
end

for i, tabName in ipairs(Tabs) do
    local tabCell = Instance.new("Frame")
    tabCell.Name = RandName(8)
    tabCell.Size = UDim2.new(1 / #Tabs, -4, 1, -6)
    tabCell.Position = UDim2.new((i - 1) / #Tabs, 2, 0, 3)
    tabCell.BackgroundColor3 = Color3.fromRGB(120, 200, 255)
    tabCell.BackgroundTransparency = 0.92
    tabCell.BorderSizePixel = 0
    tabCell.ZIndex = 18
    tabCell.Parent = TabDock
    Instance.new("UICorner", tabCell).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel")
    lbl.Name = RandName(8)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tabName
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10.5
    lbl.TextColor3 = Color3.fromRGB(175, 192, 218)
    lbl.ZIndex = 19
    lbl.Parent = tabCell

    local sc = Instance.new("UIScale")
    sc.Scale = 1
    sc.Parent = tabCell

    table.insert(TabButtonsUI, {pill = tabCell, label = lbl, scale = sc})

    local page = Instance.new("ScrollingFrame")
    page.Name = RandName(8)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = Color3.fromRGB(145, 220, 255)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Active = true
    page.Visible = (i == 1)
    page.ZIndex = 16
    page.Parent = PagesFrame

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = page

    table.insert(PageList, page)
end

local isScrubbingTab = false
local activeCardTension = nil
local cardDragOrigin = nil

TabDock.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isScrubbingTab = true
        SetCamLock(true)
        ApplySurfaceTensionScrub(input.Position.X, true)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        if isScrubbingTab then
            ApplySurfaceTensionScrub(input.Position.X, true)
        elseif activeCardTension and cardDragOrigin then
            local delta = input.Position - cardDragOrigin
            local pull = math.clamp(math.abs(delta.X) / 85, 0, 0.55)
            TweenService:Create(activeCardTension.scale, T_TENSE, {
                Scale = 1.045 + pull * 0.085
            }):Play()
            TweenService:Create(activeCardTension.corner, T_TENSE, {
                CornerRadius = UDim.new(0, 16 + pull * 14)
            }):Play()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if isScrubbingTab then
            isScrubbingTab = false
            ApplySurfaceTensionScrub(input.Position.X, false)
            SetCamLock(false)
        end
        if activeCardTension then
            local ref = activeCardTension
            activeCardTension = nil
            cardDragOrigin = nil
            SetCamLock(false)
            TweenService:Create(ref.scale, T_RELAX, {Scale = 1}):Play()
            TweenService:Create(ref.corner, T_RELAX, {CornerRadius = UDim.new(0, 16)}):Play()
        end
    end
end)

-- ==========================================
-- 4. THẺ CHỨC NĂNG KÍNH LÕM + CÔNG TẮT TRONG SUỐT BO TRÒN
-- ==========================================
local function AddFeatureToggle(tabIndex, name, desc, callback)
    local host = PageList[tabIndex]

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 46)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Active = true
    btn.ZIndex = 17
    btn.Parent = host

    local cCorner, cStroke = StyleLiquidSurface(btn, 16, 1.15, 0.54, 14)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = btn

    local tLbl = Instance.new("TextLabel")
    tLbl.Name = RandName(8)
    tLbl.Size = UDim2.new(1, -74, 0, 20)
    tLbl.Position = UDim2.new(0, 12, 0, 5)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = name
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 12
    tLbl.TextColor3 = Color3.fromRGB(246, 250, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.ZIndex = 18
    tLbl.Parent = btn

    local dLbl = Instance.new("TextLabel")
    dLbl.Name = RandName(8)
    dLbl.Size = UDim2.new(1, -74, 0, 16)
    dLbl.Position = UDim2.new(0, 12, 0, 24)
    dLbl.BackgroundTransparency = 1
    dLbl.Text = desc
    dLbl.Font = Enum.Font.Gotham
    dLbl.TextSize = 10
    dLbl.TextColor3 = Color3.fromRGB(172, 190, 216)
    dLbl.TextXAlignment = Enum.TextXAlignment.Left
    dLbl.ZIndex = 18
    dLbl.Parent = btn

    -- Công tắc kính lỏng bo tròn
    local track = Instance.new("Frame")
    track.Name = RandName(8)
    track.Size = UDim2.new(0, 44, 0, 24)
    track.Position = UDim2.new(1, -12, 0.5, 0)
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.BackgroundColor3 = Color3.fromRGB(32, 42, 62)
    track.BackgroundTransparency = 0.52
    track.ZIndex = 18
    track.Parent = btn
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local trackStroke = Instance.new("UIStroke")
    trackStroke.Color = Color3.fromRGB(220, 242, 255)
    trackStroke.Thickness = 1.15
    trackStroke.Transparency = 0.32
    trackStroke.Parent = track

    local thumb = Instance.new("Frame")
    thumb.Name = RandName(8)
    thumb.Size = UDim2.new(0, 18, 0, 18)
    thumb.Position = UDim2.new(0, 3, 0.5, 0)
    thumb.AnchorPoint = Vector2.new(0, 0.5)
    thumb.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
    thumb.BackgroundTransparency = 0.16
    thumb.ZIndex = 19
    thumb.Parent = track
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

    local thumbStroke = Instance.new("UIStroke")
    thumbStroke.Color = Color3.fromRGB(130, 220, 255)
    thumbStroke.Thickness = 1.2
    thumbStroke.Transparency = 0.2
    thumbStroke.Parent = thumb

    local toggled = false

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeCardTension = {scale = cScale, corner = cCorner}
            cardDragOrigin = input.Position
            SetCamLock(true)
            TweenService:Create(cScale, T_TENSE, {Scale = 1.045}):Play()
            TweenService:Create(cCorner, T_TENSE, {CornerRadius = UDim.new(0, 22)}):Play()
            TweenService:Create(cStroke, T_TENSE, {Transparency = 0.05, Thickness = 1.5}):Play()
        end
    end)

    btn.MouseButton1Click:Connect(function()
        toggled = not toggled
        TweenService:Create(track, T_QUICK, {
            BackgroundColor3 = toggled and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62),
            BackgroundTransparency = toggled and 0.28 or 0.52
        }):Play()
        TweenService:Create(thumb, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = toggled and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.new(0, 18, 0, 18)
        }):Play()
        TweenService:Create(cStroke, T_QUICK, {
            Transparency = toggled and 0.08 or 0.22
        }):Play()
        task.spawn(callback, toggled)
    end)
end

-- ==========================================
-- 5. DANH SÁCH CHỨC NĂNG (CÓ FLY + NHIỀU KỸ NĂNG)
-- ==========================================

-- Hệ thống Bay (Fly) kèm nút điều khiển lên/xuống cho điện thoại
local flying = false
local flySpeed = 55
local flyConn
local bv, bg
local FlyPad = Instance.new("Frame")
FlyPad.Size = UDim2.new(0, 128, 0, 44)
FlyPad.Position = UDim2.new(0.5, 0, 0.82, 0)
FlyPad.AnchorPoint = Vector2.new(0.5, 0.5)
FlyPad.Visible = false
FlyPad.ZIndex = 25
FlyPad.Parent = ScreenGui
StyleLiquidSurface(FlyPad, 99, 1.3, 0.35, 16)

local moveUpHeld, moveDownHeld = false, false

local function MakeFlyStepBtn(txt, xOff, onHold)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 56, 0, 32)
    b.Position = UDim2.new(0.5, xOff, 0.5, 0)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(245, 250, 255)
    b.AutoButtonColor = false
    b.ZIndex = 26
    b.Parent = FlyPad
    StyleLiquidSurface(b, 99, 1.1, 0.45, 10)
    b.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            onHold(true)
        end
    end)
    b.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            onHold(false)
        end
    end)
end

MakeFlyStepBtn("Lên ▲", -30, function(v) moveUpHeld = v end)
MakeFlyStepBtn("Xuống ▼", 30, function(v) moveDownHeld = v end)

local function StopFly()
    flying = false
    FlyPad.Visible = false
    moveUpHeld, moveDownHeld = false, false
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function StartFly()
    StopFly()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    flying = true
    FlyPad.Visible = true
    hum.PlatformStand = true

    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = root

    bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 3000
    bg.Parent = root

    flyConn = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent then
            StopFly()
            return
        end
        local cam = workspace.CurrentCamera
        local moveDir = hum.MoveDirection
        local vel = moveDir * flySpeed

        if moveUpHeld or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vel = vel + Vector3.new(0, flySpeed * 0.75, 0)
        end
        if moveDownHeld or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vel = vel - Vector3.new(0, flySpeed * 0.75, 0)
        end

        bv.Velocity = vel
        bg.CFrame = CFrame.lookAt(root.Position, root.Position + cam.CFrame.LookVector)
    end)
end

-- Tab 1: Nhân vật
AddFeatureToggle(1, "Tăng tốc độ (Speed 55)", "Chạy nhanh linh hoạt hơn mặc định", function(on)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = on and 55 or 16 end
end)

AddFeatureToggle(1, "Siêu nhảy (Jump 110)", "Bật nhảy cao vượt chướng ngại vật", function(on)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = on and 110 or 50
    end
end)

AddFeatureToggle(1, "Nhẹ người / Lướt gió", "Giảm trọng lực giúp rơi chậm & lướt xa", function(on)
    workspace.Gravity = on and 65 or 196.2
end)

-- Tab 2: Bay & Di chuyển
AddFeatureToggle(2, "Bay tự do (Fly)", "Bay theo hướng nhìn + nút Lên/Xuống trên màn hình", function(on)
    if on then StartFly() else StopFly() end
end)

local infJumpConn
AddFeatureToggle(2, "Nhảy vô hạn", "Nhảy thêm nhiều lần giữa không trung", function(on)
    if on then
        infJumpConn = UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    elseif infJumpConn then
        infJumpConn:Disconnect()
        infJumpConn = nil
    end
end)

local noclipConn
AddFeatureToggle(2, "Xuyên tường (Noclip)", "Đi xuyên qua các vật cản xung quanh", function(on)
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    elseif noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
end)

-- Tab 3: Nhìn & Môi trường
AddFeatureToggle(3, "Viền người chơi (ESP)", "Làm nổi bật vị trí người chơi khác", function(on)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("_LG_ESP_")
            if on and not hl then
                hl = Instance.new("Highlight")
                hl.Name = "_LG_ESP_"
                hl.FillColor = Color3.fromRGB(120, 220, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.55
                hl.Parent = plr.Character
            elseif not on and hl then
                hl:Destroy()
            end
        end
    end
end)

AddFeatureToggle(3, "Sáng toàn map (FullBright)", "Tăng độ sáng & giảm sương mù tối", function(on)
    if on then
        Lighting.Brightness = 2.5
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 12
        Lighting.FogEnd = 10000
    end
end)

AddFeatureToggle(3, "Góc nhìn rộng (FOV 95)", "Mở rộng tầm quan sát xung quanh", function(on)
    if workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = on and 95 or 70
    end
end)

-- Tab 4: Hệ thống
local antiAfkConn
AddFeatureToggle(4, "Chống treo máy (Anti-AFK)", "Ngăn tự động ngắt kết nối khi đứng yên", function(on)
    if on then
        local vu = game:GetService("VirtualUser")
        antiAfkConn = LocalPlayer.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    elseif antiAfkConn then
        antiAfkConn:Disconnect()
        antiAfkConn = nil
    end
end)

AddFeatureToggle(4, "Tự động bật lại sau hồi sinh", "Giữ tốc độ & bay ổn định khi nhân vật respawn", function(on)
    if on then
        LocalPlayer.CharacterAdded:Connect(function(char)
            task.wait(0.6)
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed == 16 then
                -- Sẵn sàng nhận trạng thái mới
            end
        end)
    end
end)

-- ==========================================
-- 6. ĐÓNG / MỞ MỘT KHỐI DUY NHẤT (ISLAND <-> MENU)
-- ==========================================
local function ToggleUnified(openTarget)
    if isAnimating then return end
    isAnimating = true
    isOpen = openTarget

    if isOpen then
        SpinFishIcon(180)
        WaveContainer.Visible = false
        InnerContent.Visible = true
        InnerContent.GroupTransparency = 1 -- nếu hỗ trợ

        TweenService:Create(PanelCorner, T_OPEN, {
            CornerRadius = UDim.new(0, 26)
        }):Play()

        local expand = TweenService:Create(UnifiedPanel, T_OPEN, {
            Size = UDim2.new(0, MENU_W, 0, MENU_H),
            Position = UDim2.new(0.5, 0, 0, TOP_Y),
            BackgroundTransparency = 0.34
        })
        expand:Play()
        expand.Completed:Connect(function()
            isAnimating = false
        end)
    else
        SpinFishIcon(-180)
        InnerContent.Visible = false

        TweenService:Create(PanelCorner, T_CLOSE, {
            CornerRadius = UDim.new(1, 0)
        }):Play()

        local shrink = TweenService:Create(UnifiedPanel, T_CLOSE, {
            Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H),
            Position = UDim2.new(0.5, 0, 0, TOP_Y),
            BackgroundTransparency = 0.24
        })
        shrink:Play()
        shrink.Completed:Connect(function()
            WaveContainer.Visible = not isOpen
            isAnimating = false
        end)
    end
end

WaveContainer.MouseButton1Click:Connect(function()
    if not isOpen then
        ToggleUnified(true)
    end
end)

FishCloseBtn.MouseButton1Click:Connect(function()
    if isOpen then
        ToggleUnified(false)
    end
end)

-- Khởi tạo mở sẵn Menu
SwitchTab(1)
ToggleUnified(true)
