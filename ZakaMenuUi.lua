--[[
    Liquid Glass Menu - Custom Build for Delta Executor
    - Center-Top Dynamic Island with Equalizer Wave when collapsed
    - Concave / Lens Magnification + Liquid Corner morph on scrub & over-drag
    - Touch/Mouse input sink to prevent camera rotation while scrubbing
    - Obfuscated instance names & safe parent for UI anti-detection
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Sinh tên ngẫu nhiên tránh bị quét theo tên cố định
local function RandomName(len)
    len = len or 12
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local out = {}
    for i = 1, len do
        local idx = math.random(1, #chars)
        out[i] = string.sub(chars, idx, idx)
    end
    return table.concat(out)
end

-- Dọn UI cũ nếu tìm thấy marker ẩn
local MARKER_ATTR = "_LG_ACTIVE_"
local function CleanupOldUI()
    for _, container in ipairs({(gethui and gethui()), CoreGui, PlayerGui}) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("ScreenGui") and child:GetAttribute(MARKER_ATTR) == true then
                    child:Destroy()
                end
            end
        end
    end
end
CleanupOldUI()

local TargetParent = (gethui and gethui()) or CoreGui or PlayerGui

-- Tween presets
local T_SPRING_OPEN  = TweenInfo.new(0.48, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_QUINT_CLOSE  = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local T_SMOOTH       = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_FAST         = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_LENS         = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Tạo ScreenGui bảo vệ
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandomName(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(MARKER_ATTR, true)

pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
    end
end)
ScreenGui.Parent = TargetParent

-- Chặn xoay camera khi người dùng đang kéo vuốt trên UI
local CAM_SINK_ACTION = "LG_SinkCamera_" .. RandomName(8)
local isInputSunk = false

local function SetCameraSink(active)
    if active == isInputSunk then return end
    isInputSunk = active
    if active then
        ContextActionService:BindActionAtPriority(
            CAM_SINK_ACTION,
            function()
                return Enum.ContextActionResult.Sink
            end,
            false,
            Enum.ContextActionPriority.High.Value + 500,
            Enum.UserInputType.Touch,
            Enum.UserInputType.MouseMovement,
            Enum.UserInputType.MouseButton1
        )
    else
        pcall(function()
            ContextActionService:UnbindAction(CAM_SINK_ACTION)
        end)
    end
end

-- Hàm tạo phong cách kính lỏng (Liquid Glass) + viền sáng chuyển động
local function ApplyLiquidGlass(inst, radiusPx, strokePx, bgTrans, strokeTrans)
    inst.Name = RandomName(10)
    inst.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
    inst.BackgroundTransparency = bgTrans or 0.34
    inst.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandomName(8)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = inst

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandomName(8)
    stroke.Thickness = strokePx or 1.4
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = strokeTrans or 0.22
    stroke.Parent = inst

    local grad = Instance.new("UIGradient")
    grad.Name = RandomName(8)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(125, 215, 255)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(190, 145, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    grad.Rotation = 35
    grad.Parent = stroke

    task.spawn(function()
        while inst.Parent and ScreenGui.Parent do
            grad.Rotation = (grad.Rotation + 1.35) % 360
            RunService.RenderStepped:Wait()
        end
    end)

    return corner, stroke, grad
end

-- ==========================================
-- 1. DYNAMIC ISLAND Ở GIỮA CẠNH TRÊN
-- ==========================================
local IslandBtn = Instance.new("TextButton")
IslandBtn.Size = UDim2.new(0, 144, 0, 34)
IslandBtn.Position = UDim2.new(0.5, 0, 0, 14)
IslandBtn.AnchorPoint = Vector2.new(0.5, 0)
IslandBtn.Text = ""
IslandBtn.AutoButtonColor = false
IslandBtn.Active = true
IslandBtn.ClipsDescendants = true
IslandBtn.ZIndex = 20
IslandBtn.Parent = ScreenGui

local IslandCorner, IslandStroke = ApplyLiquidGlass(IslandBtn, 99, 1.5, 0.22, 0.2)

-- Nhóm sóng nhạc (Equalizer) khi thu gọn menu
local WaveHolder = Instance.new("Frame")
WaveHolder.Name = RandomName(8)
WaveHolder.Size = UDim2.new(0, 32, 0, 18)
WaveHolder.Position = UDim2.new(0, 14, 0.5, 0)
WaveHolder.AnchorPoint = Vector2.new(0, 0.5)
WaveHolder.BackgroundTransparency = 1
WaveHolder.ZIndex = 22
WaveHolder.Parent = IslandBtn

local waveBars = {}
for i = 1, 4 do
    local bar = Instance.new("Frame")
    bar.Name = RandomName(6)
    bar.Size = UDim2.new(0, 3.5, 0, 6)
    bar.Position = UDim2.new(0, (i - 1) * 7, 0.5, 0)
    bar.AnchorPoint = Vector2.new(0, 0.5)
    bar.BackgroundColor3 = Color3.fromRGB(125, 230, 255)
    bar.BorderSizePixel = 0
    bar.ZIndex = 23
    bar.Parent = WaveHolder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    table.insert(waveBars, bar)
end

local IslandLabel = Instance.new("TextLabel")
IslandLabel.Name = RandomName(8)
IslandLabel.Size = UDim2.new(1, -54, 1, 0)
IslandLabel.Position = UDim2.new(0, 50, 0, 0)
IslandLabel.BackgroundTransparency = 1
IslandLabel.Text = "Mở Menu"
IslandLabel.Font = Enum.Font.GothamBold
IslandLabel.TextSize = 12
IslandLabel.TextColor3 = Color3.fromRGB(245, 249, 255)
IslandLabel.TextXAlignment = Enum.TextXAlignment.Left
IslandLabel.ZIndex = 22
IslandLabel.Parent = IslandBtn

local isMenuOpen = false

-- Chạy hiệu ứng làn sóng to nhỏ kiểu nhạc đang phát khi thu gọn
task.spawn(function()
    local phase = 0
    while IslandBtn.Parent and ScreenGui.Parent do
        phase = phase + 0.18
        for idx, bar in ipairs(waveBars) do
            if not isMenuOpen then
                local wave = math.abs(math.sin(phase + idx * 0.95))
                local targetH = 4 + wave * 13
                bar.Size = UDim2.new(0, 3.5, 0, targetH)
                bar.BackgroundColor3 = Color3.fromRGB(110 + wave * 110, 210, 255)
            else
                bar.Size = UDim2.new(0, 3.5, 0, 5)
                bar.BackgroundColor3 = Color3.fromRGB(130, 245, 185)
            end
        end
        RunService.RenderStepped:Wait()
    end
end)

-- ==========================================
-- 2. KHUNG MENU CHÍNH (LIQUID GLASS)
-- ==========================================
local MainMenu = Instance.new("Frame")
MainMenu.Size = UDim2.new(0, 400, 0, 265)
MainMenu.Position = UDim2.new(0.5, 0, 0, 56)
MainMenu.AnchorPoint = Vector2.new(0.5, 0)
MainMenu.Active = true
MainMenu.ClipsDescendants = true
MainMenu.Visible = false
MainMenu.ZIndex = 10
MainMenu.Parent = ScreenGui

local MenuCorner, MenuStroke = ApplyLiquidGlass(MainMenu, 26, 1.6, 0.30, 0.18)

-- Đốm sáng kính lỏng trôi bên dưới lớp kính
local LiquidOrb = Instance.new("ImageLabel")
LiquidOrb.Name = RandomName(8)
LiquidOrb.Size = UDim2.new(0, 250, 0, 250)
LiquidOrb.Position = UDim2.new(0.25, 0, 0.2, 0)
LiquidOrb.BackgroundTransparency = 1
LiquidOrb.Image = "rbxassetid://5028857084"
LiquidOrb.ImageColor3 = Color3.fromRGB(110, 195, 255)
LiquidOrb.ImageTransparency = 0.80
LiquidOrb.ZIndex = 11
LiquidOrb.Parent = MainMenu

task.spawn(function()
    local t = 0
    while MainMenu.Parent and ScreenGui.Parent do
        t = t + 0.018
        LiquidOrb.Position = UDim2.new(0.32 + math.sin(t) * 0.24, 0, 0.22 + math.cos(t * 0.85) * 0.22, 0)
        RunService.RenderStepped:Wait()
    end
end)

-- Thanh tiêu đề nhỏ gọn
local TopBar = Instance.new("Frame")
TopBar.Name = RandomName(8)
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundTransparency = 1
TopBar.ZIndex = 13
TopBar.Parent = MainMenu

local MenuTitle = Instance.new("TextLabel")
MenuTitle.Name = RandomName(8)
MenuTitle.Size = UDim2.new(0.7, 0, 1, 0)
MenuTitle.Position = UDim2.new(0, 16, 0, 0)
MenuTitle.BackgroundTransparency = 1
MenuTitle.Text = "GLASS MENU"
MenuTitle.Font = Enum.Font.GothamBlack
MenuTitle.TextSize = 13
MenuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
MenuTitle.TextXAlignment = Enum.TextXAlignment.Left
MenuTitle.ZIndex = 13
MenuTitle.Parent = TopBar

local CollapseBtn = Instance.new("TextButton")
CollapseBtn.Size = UDim2.new(0, 64, 0, 24)
CollapseBtn.Position = UDim2.new(1, -14, 0.5, 0)
CollapseBtn.AnchorPoint = Vector2.new(1, 0.5)
CollapseBtn.Text = "Thu gọn"
CollapseBtn.Font = Enum.Font.GothamBold
CollapseBtn.TextSize = 11
CollapseBtn.TextColor3 = Color3.fromRGB(230, 242, 255)
CollapseBtn.AutoButtonColor = false
CollapseBtn.Active = true
CollapseBtn.ZIndex = 14
CollapseBtn.Parent = TopBar
ApplyLiquidGlass(CollapseBtn, 12, 1, 0.42, 0.28)

-- ==========================================
-- 3. THANH KÉO TÌM TAB CÓ HIỆU ỨNG KÍNH LÕM & KÉO VƯỢT NGƯỠNG
-- ==========================================
local TabStrip = Instance.new("Frame")
TabStrip.Size = UDim2.new(1, -28, 0, 36)
TabStrip.Position = UDim2.new(0, 14, 0, 40)
TabStrip.Active = true
TabStrip.ClipsDescendants = false -- Cho phép tab phình kính lõm tràn nhẹ đẹp mắt
TabStrip.ZIndex = 14
TabStrip.Parent = MainMenu

local TabStripCorner, TabStripStroke = ApplyLiquidGlass(TabStrip, 15, 1.2, 0.45, 0.25)

-- Viên thuốc kính lõm trượt theo ngón tay khi giữ & kéo
local LensPill = Instance.new("Frame")
LensPill.Name = RandomName(8)
LensPill.Size = UDim2.new(0.25, -4, 1, -4)
LensPill.Position = UDim2.new(0, 2, 0, 2)
LensPill.AnchorPoint = Vector2.new(0, 0)
LensPill.BackgroundColor3 = Color3.fromRGB(130, 210, 255)
LensPill.BackgroundTransparency = 0.62
LensPill.ZIndex = 15
LensPill.Parent = TabStrip

local LensPillCorner = Instance.new("UICorner")
LensPillCorner.CornerRadius = UDim.new(0, 13)
LensPillCorner.Parent = LensPill

local LensPillStroke = Instance.new("UIStroke")
LensPillStroke.Color = Color3.fromRGB(220, 245, 255)
LensPillStroke.Thickness = 1.4
LensPillStroke.Transparency = 0.15
LensPillStroke.Parent = LensPill

-- Khung chứa các trang chức năng
local BodyArea = Instance.new("Frame")
BodyArea.Name = RandomName(8)
BodyArea.Size = UDim2.new(1, -28, 1, -88)
BodyArea.Position = UDim2.new(0, 14, 0, 82)
BodyArea.BackgroundTransparency = 1
BodyArea.ClipsDescendants = true
BodyArea.ZIndex = 13
BodyArea.Parent = MainMenu

local TabsConfig = {
    {Label = "Nhân vật"},
    {Label = "Di chuyển"},
    {Label = "Hiển thị"},
    {Label = "Hệ thống"}
}

local TabLabels = {}
local TabPages = {}
local ActiveTab = 1

local function SetActiveTab(idx)
    idx = math.clamp(idx, 1, #TabsConfig)
    ActiveTab = idx

    local targetX = (idx - 1) / #TabsConfig
    TweenService:Create(LensPill, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(targetX, 2, 0, 2)
    }):Play()

    for i, page in ipairs(TabPages) do
        local isCurr = (i == idx)
        page.Visible = isCurr
        if isCurr then
            page.Position = UDim2.new(0, 0, 0, 8)
            TweenService:Create(page, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        end
    end
end

-- Cập nhật hiệu ứng phình kính lõm + bo góc lỏng theo vị trí kéo (hỗ trợ kéo vượt rìa)
local function ApplyScrubLensEffect(screenX, isActiveScrub)
    local stripX = TabStrip.AbsolutePosition.X
    local stripW = math.max(1, TabStrip.AbsoluteSize.X)
    local rawRatio = (screenX - stripX) / stripW
    local clampedRatio = math.clamp(rawRatio, 0, 0.999)

    -- Tính độ vượt rìa (overshoot) khi kéo vượt trái/phải
    local overshoot = 0
    if rawRatio < 0 then
        overshoot = math.clamp(math.abs(rawRatio), 0, 0.45)
    elseif rawRatio > 1 then
        overshoot = math.clamp(rawRatio - 1, 0, 0.45)
    end

    local tabIndex = math.floor(clampedRatio * #TabsConfig) + 1
    SetActiveTab(tabIndex)

    if isActiveScrub then
        -- Khi kéo vượt ngưỡng, thanh TabStrip giãn bo góc & viền sáng mạnh hơn
        TweenService:Create(TabStripCorner, T_LENS, {
            CornerRadius = UDim.new(0, 15 + overshoot * 18)
        }):Play()
        TweenService:Create(TabStripStroke, T_LENS, {
            Thickness = 1.2 + overshoot * 2.2,
            Transparency = math.clamp(0.25 - overshoot * 0.4, 0.05, 0.4)
        }):Play()

        -- Viên kính lõm phình to & bo góc lỏng
        TweenService:Create(LensPill, T_LENS, {
            Size = UDim2.new(1 / #TabsConfig, -2, 1, 6 + overshoot * 14),
            Position = UDim2.new((tabIndex - 1) / #TabsConfig, 1, 0, -(3 + overshoot * 7)),
            BackgroundTransparency = 0.42
        }):Play()
        TweenService:Create(LensPillCorner, T_LENS, {
            CornerRadius = UDim.new(0, 16 + overshoot * 12)
        }):Play()
    else
        TweenService:Create(TabStripCorner, T_SMOOTH, {
            CornerRadius = UDim.new(0, 15)
        }):Play()
        TweenService:Create(TabStripStroke, T_SMOOTH, {
            Thickness = 1.2,
            Transparency = 0.25
        }):Play()
        TweenService:Create(LensPill, T_SMOOTH, {
            Size = UDim2.new(1 / #TabsConfig, -4, 1, -4),
            Position = UDim2.new((ActiveTab - 1) / #TabsConfig, 2, 0, 2),
            BackgroundTransparency = 0.62
        }):Play()
        TweenService:Create(LensPillCorner, T_SMOOTH, {
            CornerRadius = UDim.new(0, 13)
        }):Play()
    end

    -- Phóng to từng Tab chữ như kính lõm dựa trên khoảng cách tới vị trí kéo
    local tabWidth = stripW / #TabsConfig
    for i, lbl in ipairs(TabLabels) do
        local tabCenterX = stripX + (i - 0.5) * tabWidth
        local distTabs = math.abs((screenX - tabCenterX) / tabWidth)
        local proximity = isActiveScrub and math.clamp(1 - distTabs * 0.75, 0, 1) or (i == ActiveTab and 0.35 or 0)

        TweenService:Create(lbl, T_LENS, {
            TextSize = 11 + proximity * 3.5,
            TextColor3 = proximity > 0.3 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 186, 212)
        }):Play()

        local scale = lbl:FindFirstChildOfClass("UIScale")
        if scale then
            TweenService:Create(scale, T_LENS, {
                Scale = 1 + proximity * (0.18 + overshoot * 0.2)
            }):Play()
        end
    end
end

-- Tạo các Tab & Trang cuộn
for i, cfg in ipairs(TabsConfig) do
    local lbl = Instance.new("TextLabel")
    lbl.Name = RandomName(8)
    lbl.Size = UDim2.new(1 / #TabsConfig, 0, 1, 0)
    lbl.Position = UDim2.new((i - 1) / #TabsConfig, 0, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = cfg.Label
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(170, 186, 212)
    lbl.ZIndex = 17
    lbl.Parent = TabStrip

    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = lbl

    table.insert(TabLabels, lbl)

    local page = Instance.new("ScrollingFrame")
    page.Name = RandomName(8)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = Color3.fromRGB(145, 215, 255)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Active = true
    page.Visible = (i == 1)
    page.ZIndex = 14
    page.Parent = BodyArea

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    table.insert(TabPages, page)
end

-- Biến quản lý kéo vuốt tab + kéo vuốt thẻ chức năng (không xoay camera)
local scrubbingTabs = false
local scrubbingCard = nil
local cardStartPos = nil

TabStrip.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        scrubbingTabs = true
        SetCameraSink(true)
        ApplyScrubLensEffect(input.Position.X, true)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        if scrubbingTabs then
            ApplyScrubLensEffect(input.Position.X, true)
        elseif scrubbingCard and cardStartPos then
            local delta = input.Position - cardStartPos
            local overPull = math.clamp(math.abs(delta.X) / 90, 0, 0.5)
            TweenService:Create(scrubbingCard.scale, T_LENS, {
                Scale = 1.04 + overPull * 0.08
            }):Play()
            TweenService:Create(scrubbingCard.corner, T_LENS, {
                CornerRadius = UDim.new(0, 14 + overPull * 14)
            }):Play()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if scrubbingTabs then
            scrubbingTabs = false
            ApplyScrubLensEffect(input.Position.X, false)
            SetCameraSink(false)
        end
        if scrubbingCard then
            local c = scrubbingCard
            scrubbingCard = nil
            cardStartPos = nil
            SetCameraSink(false)
            TweenService:Create(c.scale, T_SMOOTH, {Scale = 1}):Play()
            TweenService:Create(c.corner, T_SMOOTH, {CornerRadius = UDim.new(0, 14)}):Play()
        end
    end
end)

-- ==========================================
-- 4. NÚT BẬT / TẮT LIQUID GLASS + KÍNH LÕM KHI VUỐT
-- ==========================================
local function CreateLiquidToggle(tabIdx, title, subtitle, onToggle)
    local parentPage = TabPages[tabIdx]

    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -6, 0, 46)
    card.Text = ""
    card.AutoButtonColor = false
    card.Active = true
    card.ZIndex = 15
    card.Parent = parentPage

    local cardCorner, cardStroke = ApplyLiquidGlass(card, 14, 1.1, 0.48, 0.26)
    local cardScale = Instance.new("UIScale")
    cardScale.Scale = 1
    cardScale.Parent = card

    local lblTitle = Instance.new("TextLabel")
    lblTitle.Name = RandomName(8)
    lblTitle.Size = UDim2.new(1, -72, 0, 20)
    lblTitle.Position = UDim2.new(0, 12, 0, 5)
    lblTitle.BackgroundTransparency = 1
    lblTitle.Text = title
    lblTitle.Font = Enum.Font.GothamBold
    lblTitle.TextSize = 12
    lblTitle.TextColor3 = Color3.fromRGB(246, 250, 255)
    lblTitle.TextXAlignment = Enum.TextXAlignment.Left
    lblTitle.ZIndex = 16
    lblTitle.Parent = card

    local lblSub = Instance.new("TextLabel")
    lblSub.Name = RandomName(8)
    lblSub.Size = UDim2.new(1, -72, 0, 16)
    lblSub.Position = UDim2.new(0, 12, 0, 24)
    lblSub.BackgroundTransparency = 1
    lblSub.Text = subtitle
    lblSub.Font = Enum.Font.Gotham
    lblSub.TextSize = 10
    lblSub.TextColor3 = Color3.fromRGB(172, 188, 214)
    lblSub.TextXAlignment = Enum.TextXAlignment.Left
    lblSub.ZIndex = 16
    lblSub.Parent = card

    -- Công tắc gạt Liquid Glass trong suốt
    local glassTrack = Instance.new("Frame")
    glassTrack.Name = RandomName(8)
    glassTrack.Size = UDim2.new(0, 44, 0, 24)
    glassTrack.Position = UDim2.new(1, -12, 0.5, 0)
    glassTrack.AnchorPoint = Vector2.new(1, 0.5)
    glassTrack.BackgroundColor3 = Color3.fromRGB(35, 45, 65)
    glassTrack.BackgroundTransparency = 0.45
    glassTrack.ZIndex = 16
    glassTrack.Parent = card
    Instance.new("UICorner", glassTrack).CornerRadius = UDim.new(1, 0)

    local trackStroke = Instance.new("UIStroke")
    trackStroke.Color = Color3.fromRGB(210, 238, 255)
    trackStroke.Thickness = 1.1
    trackStroke.Transparency = 0.35
    trackStroke.Parent = glassTrack

    -- Viên kính lỏng trượt bên trong công tắc
    local glassThumb = Instance.new("Frame")
    glassThumb.Name = RandomName(8)
    glassThumb.Size = UDim2.new(0, 18, 0, 18)
    glassThumb.Position = UDim2.new(0, 3, 0.5, 0)
    glassThumb.AnchorPoint = Vector2.new(0, 0.5)
    glassThumb.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
    glassThumb.BackgroundTransparency = 0.12
    glassThumb.ZIndex = 17
    glassThumb.Parent = glassTrack
    Instance.new("UICorner", glassThumb).CornerRadius = UDim.new(1, 0)

    local thumbStroke = Instance.new("UIStroke")
    thumbStroke.Color = Color3.fromRGB(130, 220, 255)
    thumbStroke.Thickness = 1.2
    thumbStroke.Transparency = 0.2
    thumbStroke.Parent = glassThumb

    local state = false

    card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            scrubbingCard = {scale = cardScale, corner = cardCorner}
            cardStartPos = input.Position
            SetCameraSink(true)
            TweenService:Create(cardScale, T_LENS, {Scale = 1.04}):Play()
            TweenService:Create(cardCorner, T_LENS, {CornerRadius = UDim.new(0, 20)}):Play()
            TweenService:Create(cardStroke, T_LENS, {Transparency = 0.05, Thickness = 1.5}):Play()
        end
    end)

    card.MouseButton1Click:Connect(function()
        state = not state

        TweenService:Create(glassTrack, T_FAST, {
            BackgroundColor3 = state and Color3.fromRGB(65, 210, 155) or Color3.fromRGB(35, 45, 65),
            BackgroundTransparency = state and 0.25 or 0.45
        }):Play()

        TweenService:Create(glassThumb, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.new(0, 18, 0, 18)
        }):Play()

        TweenService:Create(cardStroke, T_FAST, {
            Transparency = state and 0.08 or 0.26
        }):Play()

        task.spawn(onToggle, state)
    end)
end

-- ==========================================
-- 5. CÁC CHỨC NĂNG MẪU
-- ==========================================
CreateLiquidToggle(1, "Tăng tốc độ (Speed 50)", "Tăng tốc độ di chuyển nhân vật", function(on)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = on and 50 or 16 end
end)

CreateLiquidToggle(1, "Nhảy cao (Jump 100)", "Tăng lực nhảy vượt địa hình", function(on)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = on and 100 or 50
    end
end)

local infJumpConn
CreateLiquidToggle(2, "Nhảy vô hạn", "Nhảy liên tục trên không trung", function(on)
    if on then
        infJumpConn = UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
    end
end)

local noclipConn
CreateLiquidToggle(2, "Xuyên tường (Noclip)", "Bỏ va chạm vật cản cho nhân vật", function(on)
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    end
end)

CreateLiquidToggle(3, "Viền người chơi", "Hiển thị viền sáng quanh người chơi khác", function(on)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local tag = plr.Character:FindFirstChild("_LG_HL_")
            if on and not tag then
                tag = Instance.new("Highlight")
                tag.Name = "_LG_HL_"
                tag.FillColor = Color3.fromRGB(115, 210, 255)
                tag.OutlineColor = Color3.fromRGB(255, 255, 255)
                tag.FillTransparency = 0.55
                tag.Parent = plr.Character
            elseif not on and tag then
                tag:Destroy()
            end
        end
    end
end)

CreateLiquidToggle(4, "Chống treo máy (Anti-AFK)", "Giữ kết nối khi đứng yên lâu", function(on)
    if on then
        local vu = game:GetService("VirtualUser")
        LocalPlayer.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end)

-- ==========================================
-- 6. ĐÓNG / MỞ DYNAMIC ISLAND GIỮA TRÊN <-> MENU
-- ==========================================
local function SetMenuState(open)
    isMenuOpen = open
    if open then
        MainMenu.Visible = true
        MainMenu.Size = UDim2.new(0, 144, 0, 34)
        MainMenu.Position = UDim2.new(0.5, 0, 0, 14)
        MainMenu.BackgroundTransparency = 0.85

        IslandLabel.Text = "Đang mở"
        TweenService:Create(IslandBtn, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 128, 0, 32)
        }):Play()

        TweenService:Create(MainMenu, T_SPRING_OPEN, {
            Size = UDim2.new(0, 400, 0, 265),
            Position = UDim2.new(0.5, 0, 0, 56),
            BackgroundTransparency = 0.30
        }):Play()
    else
        IslandLabel.Text = "Sóng nhạc"
        TweenService:Create(IslandBtn, T_SMOOTH, {
            Size = UDim2.new(0, 148, 0, 36)
        }):Play()

        local closeAnim = TweenService:Create(MainMenu, T_QUINT_CLOSE, {
            Size = UDim2.new(0, 144, 0, 34),
            Position = UDim2.new(0.5, 0, 0, 14),
            BackgroundTransparency = 0.95
        })
        closeAnim:Play()
        closeAnim.Completed:Connect(function()
            if not isMenuOpen then
                MainMenu.Visible = false
            end
        end)
    end
end

IslandBtn.MouseButton1Click:Connect(function()
    SetMenuState(not isMenuOpen)
end)

CollapseBtn.MouseButton1Click:Connect(function()
    SetMenuState(false)
end)

-- Khởi tạo mặc định
SetActiveTab(1)
SetMenuState(true)
