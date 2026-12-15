--[[
    Liquid Glass Surface Menu - Fixed & Enhanced Build
    - Unified Dynamic Island <-> Menu animation (no stuck state, no clipped glow)
    - Pure animated sound wave when collapsed (zero text) + spinning fish icon button
    - Spirit Out-of-Body Fly -> Re-enter Teleport skill
    - Auto Re-Open menu on server hop + Rejoin / Random Server / Least Players Server
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function RandStr(len)
    len = len or 12
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local t = table.create(len)
    for i = 1, len do
        local r = math.random(1, #chars)
        t[i] = string.sub(chars, r, r)
    end
    return table.concat(t)
end

local UI_TAG_ATTR = "_LG_CORE_TAG_"
local function PurgePreviousUI()
    for _, container in ipairs({(gethui and gethui()), CoreGui, PlayerGui}) do
        if container then
            for _, obj in ipairs(container:GetChildren()) do
                if obj:IsA("ScreenGui") and obj:GetAttribute(UI_TAG_ATTR) then
                    pcall(function() obj:Destroy() end)
                end
            end
        end
    end
end
PurgePreviousUI()

local GuiParent = (gethui and gethui()) or CoreGui or PlayerGui

-- Tween mượt
local T_EXPAND   = TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local T_COLLAPSE = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
local T_TENSION  = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING   = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_SWITCH   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = RandStr(16)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(UI_TAG_ATTR, true)
ScreenGui.Parent = GuiParent

-- Chống xoay camera khi giữ kéo tab hoặc ô chức năng
local sinkActionId = "LG_Sink_" .. RandStr(8)
local isSinkingInput = false
local function SetInputSink(enable)
    if enable == isSinkingInput then return end
    isSinkingInput = enable
    if enable then
        ContextActionService:BindActionAtPriority(
            sinkActionId,
            function() return Enum.ContextActionResult.Sink end,
            false,
            Enum.ContextActionPriority.High.Value + 1000,
            Enum.UserInputType.Touch,
            Enum.UserInputType.MouseMovement,
            Enum.UserInputType.MouseButton1
        )
    else
        pcall(function() ContextActionService:UnbindAction(sinkActionId) end)
    end
end

-- Hàm tạo kính lỏng + viền sáng chạy + bóng đổ mềm (không làm hỏng bố cục)
local function ApplyGlassSurface(target, radiusPx, strokePx, bgTrans, enableShadow)
    target.Name = RandStr(10)
    target.BackgroundColor3 = Color3.fromRGB(16, 21, 32)
    target.BackgroundTransparency = bgTrans or 0.34
    target.BorderSizePixel = 0

    local corner = Instance.new("UICorner")
    corner.Name = RandStr(8)
    corner.CornerRadius = UDim.new(0, radiusPx or 18)
    corner.Parent = target

    local stroke = Instance.new("UIStroke")
    stroke.Name = RandStr(8)
    stroke.Thickness = strokePx or 1.4
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.2
    stroke.Parent = target

    local grad = Instance.new("UIGradient")
    grad.Name = RandStr(8)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(115, 220, 255)),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(195, 145, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    grad.Rotation = 30
    grad.Parent = stroke

    -- Ánh sáng kính lỏng lướt ngang
    local sheen = Instance.new("Frame")
    sheen.Name = RandStr(8)
    sheen.Size = UDim2.new(0.32, 0, 2.2, 0)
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
        NumberSequenceKeypoint.new(0.5, 0.48),
        NumberSequenceKeypoint.new(1, 1)
    })
    sheenGrad.Parent = sheen

    local shadowObj
    if enableShadow then
        shadowObj = Instance.new("ImageLabel")
        shadowObj.Name = RandStr(8)
        shadowObj.Size = UDim2.new(1, 36, 1, 36)
        shadowObj.Position = UDim2.new(0.5, 0, 0.5, 8)
        shadowObj.AnchorPoint = Vector2.new(0.5, 0.5)
        shadowObj.BackgroundTransparency = 1
        shadowObj.Image = "rbxassetid://5028857084"
        shadowObj.ImageColor3 = Color3.fromRGB(3, 6, 14)
        shadowObj.ImageTransparency = 0.55
        shadowObj.ZIndex = math.max(1, (target.ZIndex or 3) - 2)
        shadowObj.Parent = ScreenGui
    end

    task.spawn(function()
        local sPos = -0.45
        while target.Parent and ScreenGui.Parent do
            grad.Rotation = (grad.Rotation + 1.35) % 360
            sPos = sPos + 0.011
            if sPos > 1.4 then sPos = -0.45 end
            sheen.Position = UDim2.new(sPos, 0, -0.6, 0)

            if shadowObj and shadowObj.Parent then
                shadowObj.Visible = target.Visible
                local absPos = target.AbsolutePosition
                local absSize = target.AbsoluteSize
                shadowObj.Position = UDim2.new(0, absPos.X + absSize.X * 0.5, 0, absPos.Y + absSize.Y * 0.5 + 8)
                shadowObj.Size = UDim2.new(0, absSize.X + 36, 0, absSize.Y + 36)
            end
            RunService.RenderStepped:Wait()
        end
    end)

    return corner, stroke, shadowObj
end

-- ==========================================
-- 1. KHỐI THỐNG NHẤT DYNAMIC ISLAND <-> MENU
-- ==========================================
local ISLAND_W, ISLAND_H = 140, 36
local MENU_W, MENU_H = 420, 290
local TOP_OFFSET = 14

local menuExpanded = false
local animBusy = false

local MainShell = Instance.new("Frame")
MainShell.Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H)
MainShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
MainShell.AnchorPoint = Vector2.new(0.5, 0)
MainShell.Active = true
MainShell.ClipsDescendants = true
MainShell.ZIndex = 15
MainShell.Parent = ScreenGui

local ShellCorner, ShellStroke = ApplyGlassSurface(MainShell, 99, 1.5, 0.25, true)

-- Vùng sóng nhạc & sóng âm thanh động khi thu gọn (chỉ có sóng, không chữ)
local WaveHitButton = Instance.new("TextButton")
WaveHitButton.Name = RandStr(8)
WaveHitButton.Size = UDim2.new(1, 0, 1, 0)
WaveHitButton.Position = UDim2.new(0, 0, 0, 0)
WaveHitButton.BackgroundTransparency = 1
WaveHitButton.Text = ""
WaveHitButton.AutoButtonColor = false
WaveHitButton.Active = true
WaveHitButton.ZIndex = 25
WaveHitButton.Parent = MainShell

local SoundRing = Instance.new("Frame")
SoundRing.Name = RandStr(8)
SoundRing.Size = UDim2.new(0, 22, 0, 22)
SoundRing.Position = UDim2.new(0.5, 0, 0.5, 0)
SoundRing.AnchorPoint = Vector2.new(0.5, 0.5)
SoundRing.BackgroundTransparency = 1
SoundRing.ZIndex = 26
SoundRing.Parent = WaveHitButton
Instance.new("UICorner", SoundRing).CornerRadius = UDim.new(1, 0)

local SoundRingStroke = Instance.new("UIStroke")
SoundRingStroke.Color = Color3.fromRGB(130, 225, 255)
SoundRingStroke.Thickness = 1.5
SoundRingStroke.Transparency = 0.2
SoundRingStroke.Parent = SoundRing

local waveColumns = {}
local COL_NUM = 7
local COL_STEP = 6.5
local totalWaveW = (COL_NUM - 1) * COL_STEP + 3

for i = 1, COL_NUM do
    local col = Instance.new("Frame")
    col.Name = RandStr(6)
    col.Size = UDim2.new(0, 3, 0, 6)
    col.Position = UDim2.new(0.5, -totalWaveW / 2 + (i - 1) * COL_STEP + 1.5, 0.5, 0)
    col.AnchorPoint = Vector2.new(0.5, 0.5)
    col.BackgroundColor3 = Color3.fromRGB(140, 225, 255)
    col.BorderSizePixel = 0
    col.ZIndex = 27
    col.Parent = WaveHitButton
    Instance.new("UICorner", col).CornerRadius = UDim.new(1, 0)
    table.insert(waveColumns, col)
end

task.spawn(function()
    local phase = 0
    local pulse = 0
    while MainShell.Parent and ScreenGui.Parent do
        phase = phase + 0.18
        pulse = (pulse + 0.024) % 1

        if not menuExpanded then
            WaveHitButton.Visible = true
            for idx, col in ipairs(waveColumns) do
                local distCenter = math.abs(idx - (COL_NUM + 1) / 2)
                local env = 1 - distCenter * 0.15
                local val = math.abs(math.sin(phase * 1.15 + idx * 0.9)) * env
                col.Size = UDim2.new(0, 3, 0, 4 + val * 16)
                col.BackgroundColor3 = Color3.fromRGB(
                    math.floor(110 + val * 125),
                    math.floor(195 + val * 55),
                    255
                )
            end
            local sc = 0.65 + pulse * 1.45
            SoundRing.Size = UDim2.new(0, 20 * sc, 0, 20 * sc)
            SoundRingStroke.Transparency = 0.12 + pulse * 0.88
        else
            WaveHitButton.Visible = false
        end
        RunService.RenderStepped:Wait()
    end
end)

-- ==========================================
-- 2. NỘI DUNG MENU BÊN TRONG
-- ==========================================
local MenuBody = Instance.new("Frame")
MenuBody.Name = RandStr(8)
MenuBody.Size = UDim2.new(1, 0, 1, 0)
MenuBody.BackgroundTransparency = 1
MenuBody.Visible = false
MenuBody.ZIndex = 16
MenuBody.Parent = MainShell

-- Thanh trên gồm badge bo tròn & nút icon con cá xoay tròn
local TopHeader = Instance.new("Frame")
TopHeader.Name = RandStr(8)
TopHeader.Size = UDim2.new(1, -24, 0, 38)
TopHeader.Position = UDim2.new(0, 12, 0, 10)
TopHeader.BackgroundTransparency = 1
TopHeader.ZIndex = 18
TopHeader.Parent = MenuBody

local BrandPill = Instance.new("Frame")
BrandPill.Size = UDim2.new(0, 134, 1, 0)
BrandPill.Position = UDim2.new(0, 0, 0, 0)
BrandPill.ZIndex = 18
BrandPill.Parent = TopHeader
ApplyGlassSurface(BrandPill, 99, 1.15, 0.45, false)

local BrandTitle = Instance.new("TextLabel")
BrandTitle.Name = RandStr(8)
BrandTitle.Size = UDim2.new(1, -14, 1, 0)
BrandTitle.Position = UDim2.new(0, 7, 0, 0)
BrandTitle.BackgroundTransparency = 1
BrandTitle.Text = "ASTRAL GLASS"
BrandTitle.Font = Enum.Font.GothamBlack
BrandTitle.TextSize = 11
BrandTitle.TextColor3 = Color3.fromRGB(245, 250, 255)
BrandTitle.ZIndex = 19
BrandTitle.Parent = BrandPill

-- Nút Icon Con Cá bo tròn trong suốt + xoay tròn khi đóng/mở
local FishBtn = Instance.new("TextButton")
FishBtn.Size = UDim2.new(0, 38, 0, 38)
FishBtn.Position = UDim2.new(1, 0, 0, 0)
FishBtn.AnchorPoint = Vector2.new(1, 0)
FishBtn.Text = ""
FishBtn.AutoButtonColor = false
FishBtn.Active = true
FishBtn.ZIndex = 20
FishBtn.Parent = TopHeader
ApplyGlassSurface(FishBtn, 99, 1.3, 0.36, false)

local FishRig = Instance.new("Frame")
FishRig.Name = RandStr(8)
FishRig.Size = UDim2.new(0, 22, 0, 14)
FishRig.Position = UDim2.new(0.5, 0, 0.5, 0)
FishRig.AnchorPoint = Vector2.new(0.5, 0.5)
FishRig.BackgroundTransparency = 1
FishRig.ZIndex = 21
FishRig.Parent = FishBtn

local FishRigScale = Instance.new("UIScale")
FishRigScale.Scale = 1
FishRigScale.Parent = FishRig

local fBody = Instance.new("Frame")
fBody.Name = RandStr(6)
fBody.Size = UDim2.new(0, 14, 0, 11)
fBody.Position = UDim2.new(0, 1, 0.5, 0)
fBody.AnchorPoint = Vector2.new(0, 0.5)
fBody.BackgroundColor3 = Color3.fromRGB(125, 225, 255)
fBody.BackgroundTransparency = 0.12
fBody.BorderSizePixel = 0
fBody.ZIndex = 21
fBody.Parent = FishRig
Instance.new("UICorner", fBody).CornerRadius = UDim.new(1, 0)

local fTail = Instance.new("Frame")
fTail.Name = RandStr(6)
fTail.Size = UDim2.new(0, 7, 0, 9)
fTail.Position = UDim2.new(1, -4, 0.5, 0)
fTail.AnchorPoint = Vector2.new(0, 0.5)
fTail.BackgroundColor3 = Color3.fromRGB(195, 150, 255)
fTail.BackgroundTransparency = 0.18
fTail.BorderSizePixel = 0
fTail.ZIndex = 21
fTail.Parent = FishRig
Instance.new("UICorner", fTail).CornerRadius = UDim.new(0, 5)

local fEye = Instance.new("Frame")
fEye.Name = RandStr(6)
fEye.Size = UDim2.new(0, 3, 0, 3)
fEye.Position = UDim2.new(0, 4, 0.36, 0)
fEye.BackgroundColor3 = Color3.fromRGB(12, 18, 28)
fEye.BorderSizePixel = 0
fEye.ZIndex = 22
fEye.Parent = FishRig
Instance.new("UICorner", fEye).CornerRadius = UDim.new(1, 0)

local function AnimateFishSpin(deltaDeg)
    local nextRot = FishRig.Rotation + deltaDeg
    TweenService:Create(FishRig, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Rotation = nextRot
    }):Play()
    TweenService:Create(FishRigScale, T_TENSION, {Scale = 1.25}):Play()
    task.delay(0.13, function()
        TweenService:Create(FishRigScale, T_SPRING, {Scale = 1}):Play()
    end)
end

-- ==========================================
-- 3. THANH KÉO TAB TRONG SUỐT BO TRÒN (KÍNH LÕM & SỨC CĂNG)
-- ==========================================
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -24, 0, 36)
TabBar.Position = UDim2.new(0, 12, 0, 54)
TabBar.Active = true
TabBar.ClipsDescendants = false
TabBar.ZIndex = 18
TabBar.Parent = MenuBody

local TabBarCorner, TabBarStroke = ApplyGlassSurface(TabBar, 99, 1.2, 0.56, false)

local ActiveLens = Instance.new("Frame")
ActiveLens.Name = RandStr(8)
ActiveLens.Size = UDim2.new(0.25, -4, 1, -4)
ActiveLens.Position = UDim2.new(0, 2, 0, 2)
ActiveLens.BackgroundColor3 = Color3.fromRGB(145, 225, 255)
ActiveLens.BackgroundTransparency = 0.72
ActiveLens.BorderSizePixel = 0
ActiveLens.ZIndex = 19
ActiveLens.Parent = TabBar

local ActiveLensCorner = Instance.new("UICorner")
ActiveLensCorner.CornerRadius = UDim.new(1, 0)
ActiveLensCorner.Parent = ActiveLens

local ActiveLensStroke = Instance.new("UIStroke")
ActiveLensStroke.Color = Color3.fromRGB(235, 248, 255)
ActiveLensStroke.Thickness = 1.3
ActiveLensStroke.Transparency = 0.18
ActiveLensStroke.Parent = ActiveLens

local PageHost = Instance.new("Frame")
PageHost.Name = RandStr(8)
PageHost.Size = UDim2.new(1, -24, 1, -104)
PageHost.Position = UDim2.new(0, 12, 0, 96)
PageHost.BackgroundTransparency = 1
PageHost.ClipsDescendants = true
PageHost.ZIndex = 17
PageHost.Parent = MenuBody

local TabTitles = {"Kỹ năng", "Di chuyển", "Server", "Hệ thống"}
local TabItems = {}
local TabFrames = {}
local selectedTab = 1

local function SelectPage(idx)
    idx = math.clamp(idx, 1, #TabTitles)
    selectedTab = idx

    TweenService:Create(ActiveLens, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new((idx - 1) / #TabTitles, 2, 0, 2)
    }):Play()

    for i, fr in ipairs(TabFrames) do
        local show = (i == idx)
        fr.Visible = show
        if show then
            fr.Position = UDim2.new(0, 0, 0, 8)
            TweenService:Create(fr, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        end
    end
end

local function ApplyTabScrubEffect(pointerX, dragging)
    local left = TabBar.AbsolutePosition.X
    local w = math.max(1, TabBar.AbsoluteSize.X)
    local rawRatio = (pointerX - left) / w
    local clamped = math.clamp(rawRatio, 0, 0.999)

    local over = 0
    if rawRatio < 0 then
        over = math.clamp(math.abs(rawRatio), 0, 0.5)
    elseif rawRatio > 1 then
        over = math.clamp(rawRatio - 1, 0, 0.5)
    end

    local idx = math.floor(clamped * #TabTitles) + 1
    SelectPage(idx)

    if dragging then
        TweenService:Create(TabBarCorner, T_TENSION, {
            CornerRadius = UDim.new(0, 18 + over * 16)
        }):Play()
        TweenService:Create(ActiveLens, T_TENSION, {
            Size = UDim2.new(1 / #TabTitles, 2 + over * 12, 1, 6 + over * 12),
            Position = UDim2.new((idx - 1) / #TabTitles, -(1 + over * 6), 0, -(3 + over * 6)),
            BackgroundTransparency = 0.54
        }):Play()
        TweenService:Create(ActiveLensCorner, T_TENSION, {
            CornerRadius = UDim.new(0, 18 + over * 12)
        }):Play()
    else
        TweenService:Create(TabBarCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
        TweenService:Create(ActiveLens, T_SPRING, {
            Size = UDim2.new(1 / #TabTitles, -4, 1, -4),
            Position = UDim2.new((selectedTab - 1) / #TabTitles, 2, 0, 2),
            BackgroundTransparency = 0.72
        }):Play()
        TweenService:Create(ActiveLensCorner, T_SPRING, {CornerRadius = UDim.new(1, 0)}):Play()
    end

    local segW = w / #TabTitles
    for i, item in ipairs(TabItems) do
        local center = left + (i - 0.5) * segW
        local dist = math.abs((pointerX - center) / segW)
        local prox = dragging and math.clamp(1 - dist * 0.72, 0, 1) or (i == selectedTab and 0.3 or 0)

        TweenService:Create(item.scale, T_TENSION, {
            Scale = 1 + prox * (0.22 + over * 0.22)
        }):Play()
        TweenService:Create(item.text, T_TENSION, {
            TextColor3 = prox > 0.25 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 192, 218)
        }):Play()
        TweenService:Create(item.bg, T_TENSION, {
            BackgroundTransparency = dragging and (0.86 - prox * 0.36) or (i == selectedTab and 0.68 or 0.92)
        }):Play()
    end
end

for i, title in ipairs(TabTitles) do
    local pill = Instance.new("Frame")
    pill.Name = RandStr(8)
    pill.Size = UDim2.new(1 / #TabTitles, -4, 1, -6)
    pill.Position = UDim2.new((i - 1) / #TabTitles, 2, 0, 3)
    pill.BackgroundColor3 = Color3.fromRGB(125, 205, 255)
    pill.BackgroundTransparency = 0.92
    pill.BorderSizePixel = 0
    pill.ZIndex = 20
    pill.Parent = TabBar
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local txt = Instance.new("TextLabel")
    txt.Name = RandStr(8)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = title
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 10.5
    txt.TextColor3 = Color3.fromRGB(175, 192, 218)
    txt.ZIndex = 21
    txt.Parent = pill

    local sc = Instance.new("UIScale")
    sc.Scale = 1
    sc.Parent = pill

    table.insert(TabItems, {bg = pill, text = txt, scale = sc})

    local scroller = Instance.new("ScrollingFrame")
    scroller.Name = RandStr(8)
    scroller.Size = UDim2.new(1, 0, 1, 0)
    scroller.BackgroundTransparency = 1
    scroller.ScrollBarThickness = 2
    scroller.ScrollBarImageColor3 = Color3.fromRGB(145, 220, 255)
    scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroller.Active = true
    scroller.Visible = (i == 1)
    scroller.ZIndex = 18
    scroller.Parent = PageHost

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroller

    table.insert(TabFrames, scroller)
end

local draggingTabBar = false
local heldCardData = nil
local heldStartPos = nil

TabBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingTabBar = true
        SetInputSink(true)
        ApplyTabScrubEffect(input.Position.X, true)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        if draggingTabBar then
            ApplyTabScrubEffect(input.Position.X, true)
        elseif heldCardData and heldStartPos then
            local delta = input.Position - heldStartPos
            local pull = math.clamp(math.abs(delta.X) / 85, 0, 0.55)
            TweenService:Create(heldCardData.scale, T_TENSION, {
                Scale = 1.045 + pull * 0.085
            }):Play()
            TweenService:Create(heldCardData.corner, T_TENSION, {
                CornerRadius = UDim.new(0, 16 + pull * 14)
            }):Play()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if draggingTabBar then
            draggingTabBar = false
            ApplyTabScrubEffect(input.Position.X, false)
            SetInputSink(false)
        end
        if heldCardData then
            local ref = heldCardData
            heldCardData = nil
            heldStartPos = nil
            SetInputSink(false)
            TweenService:Create(ref.scale, T_SPRING, {Scale = 1}):Play()
            TweenService:Create(ref.corner, T_SPRING, {CornerRadius = UDim.new(0, 16)}):Play()
        end
    end
end)

-- ==========================================
-- 4. THẺ CHỨC NĂNG KÍNH LÕM & CÔNG TẮT BO TRÒN
-- ==========================================
local function CreateGlassCard(tabIdx, title, desc, isActionButton, initialState, onTrigger)
    local parentFrame = TabFrames[tabIdx]

    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -6, 0, 46)
    card.Text = ""
    card.AutoButtonColor = false
    card.Active = true
    card.ZIndex = 19
    card.Parent = parentFrame

    local cCorner, cStroke = ApplyGlassSurface(card, 16, 1.15, 0.52, false)
    local cScale = Instance.new("UIScale")
    cScale.Scale = 1
    cScale.Parent = card

    local lblT = Instance.new("TextLabel")
    lblT.Name = RandStr(8)
    lblT.Size = UDim2.new(1, -78, 0, 20)
    lblT.Position = UDim2.new(0, 12, 0, 5)
    lblT.BackgroundTransparency = 1
    lblT.Text = title
    lblT.Font = Enum.Font.GothamBold
    lblT.TextSize = 12
    lblT.TextColor3 = Color3.fromRGB(246, 250, 255)
    lblT.TextXAlignment = Enum.TextXAlignment.Left
    lblT.ZIndex = 20
    lblT.Parent = card

    local lblD = Instance.new("TextLabel")
    lblD.Name = RandStr(8)
    lblD.Size = UDim2.new(1, -78, 0, 16)
    lblD.Position = UDim2.new(0, 12, 0, 24)
    lblD.BackgroundTransparency = 1
    lblD.Text = desc
    lblD.Font = Enum.Font.Gotham
    lblD.TextSize = 10
    lblD.TextColor3 = Color3.fromRGB(172, 190, 216)
    lblD.TextXAlignment = Enum.TextXAlignment.Left
    lblD.ZIndex = 20
    lblD.Parent = card

    local activeState = initialState or false
    local track, thumb, actionBadge

    if not isActionButton then
        track = Instance.new("Frame")
        track.Name = RandStr(8)
        track.Size = UDim2.new(0, 44, 0, 24)
        track.Position = UDim2.new(1, -12, 0.5, 0)
        track.AnchorPoint = Vector2.new(1, 0.5)
        track.BackgroundColor3 = activeState and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62)
        track.BackgroundTransparency = activeState and 0.28 or 0.52
        track.ZIndex = 20
        track.Parent = card
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local tStroke = Instance.new("UIStroke")
        tStroke.Color = Color3.fromRGB(220, 242, 255)
        tStroke.Thickness = 1.15
        tStroke.Transparency = 0.3
        tStroke.Parent = track

        thumb = Instance.new("Frame")
        thumb.Name = RandStr(8)
        thumb.Size = UDim2.new(0, 18, 0, 18)
        thumb.Position = activeState and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        thumb.AnchorPoint = Vector2.new(0, 0.5)
        thumb.BackgroundColor3 = Color3.fromRGB(245, 252, 255)
        thumb.BackgroundTransparency = 0.14
        thumb.ZIndex = 21
        thumb.Parent = track
        Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

        local thStroke = Instance.new("UIStroke")
        thStroke.Color = Color3.fromRGB(130, 220, 255)
        thStroke.Thickness = 1.2
        thStroke.Transparency = 0.2
        thStroke.Parent = thumb
    else
        actionBadge = Instance.new("Frame")
        actionBadge.Name = RandStr(8)
        actionBadge.Size = UDim2.new(0, 56, 0, 24)
        actionBadge.Position = UDim2.new(1, -12, 0.5, 0)
        actionBadge.AnchorPoint = Vector2.new(1, 0.5)
        actionBadge.BackgroundColor3 = Color3.fromRGB(115, 195, 255)
        actionBadge.BackgroundTransparency = 0.55
        actionBadge.ZIndex = 20
        actionBadge.Parent = card
        Instance.new("UICorner", actionBadge).CornerRadius = UDim.new(1, 0)

        local bStroke = Instance.new("UIStroke")
        bStroke.Color = Color3.fromRGB(225, 246, 255)
        bStroke.Thickness = 1.1
        bStroke.Transparency = 0.25
        bStroke.Parent = actionBadge

        local bTxt = Instance.new("TextLabel")
        bTxt.Name = RandStr(8)
        bTxt.Size = UDim2.new(1, 0, 1, 0)
        bTxt.BackgroundTransparency = 1
        bTxt.Text = "KÍCH"
        bTxt.Font = Enum.Font.GothamBold
        bTxt.TextSize = 10
        bTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
        bTxt.ZIndex = 21
        bTxt.Parent = actionBadge
    end

    card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            heldCardData = {scale = cScale, corner = cCorner}
            heldStartPos = input.Position
            SetInputSink(true)
            TweenService:Create(cScale, T_TENSION, {Scale = 1.045}):Play()
            TweenService:Create(cCorner, T_TENSION, {CornerRadius = UDim.new(0, 22)}):Play()
            TweenService:Create(cStroke, T_TENSION, {Transparency = 0.05, Thickness = 1.5}):Play()
        end
    end)

    card.MouseButton1Click:Connect(function()
        if isActionButton then
            if actionBadge then
                TweenService:Create(actionBadge, T_TENSION, {BackgroundTransparency = 0.2}):Play()
                task.delay(0.15, function()
                    if actionBadge.Parent then
                        TweenService:Create(actionBadge, T_SPRING, {BackgroundTransparency = 0.55}):Play()
                    end
                end)
            end
            task.spawn(onTrigger)
        else
            activeState = not activeState
            if track and thumb then
                TweenService:Create(track, T_SWITCH, {
                    BackgroundColor3 = activeState and Color3.fromRGB(70, 215, 160) or Color3.fromRGB(32, 42, 62),
                    BackgroundTransparency = activeState and 0.28 or 0.52
                }):Play()
                TweenService:Create(thumb, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = activeState and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                }):Play()
            end
            TweenService:Create(cStroke, T_SWITCH, {
                Transparency = activeState and 0.08 or 0.2
            }):Play()
            task.spawn(onTrigger, activeState)
        end
    end)
end

-- ==========================================
-- 5. KỸ NĂNG XUẤT HỒN BAY TỚI ĐÍCH RỒI NHẬP HỒN
-- ==========================================
local savedSpiritCFrame = nil
local isAstralTraveling = false

local function GetBestSpiritDestination()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    -- Nếu có điểm đánh dấu đã lưu thì ưu tiên bay tới đó, không thì bay về phía trước 55 studs
    if savedSpiritCFrame then
        return savedSpiritCFrame
    end
    return root.CFrame * CFrame.new(0, 14, -55)
end

local function PerformSpiritAstralTravel()
    if isAstralTraveling then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local cam = workspace.CurrentCamera
    if not root or not hum or not cam then return end

    isAstralTraveling = true
    local startCF = root.CFrame
    local targetCF = GetBestSpiritDestination()

    -- Tạo khối linh hồn phát sáng bay trước (không làm giật vị trí tức thì của nhân vật)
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

    local origCamType = cam.CameraType
    cam.CameraType = Enum.CameraType.Scriptable

    -- Bước 1: Xuất hồn — linh hồn & camera bay lướt tới điểm đích
    local travelSteps = 26
    for step = 1, travelSteps do
        if not spiritOrb.Parent then break end
        local alpha = step / travelSteps
        local smoothAlpha = 1 - math.pow(1 - alpha, 3)
        local arcLift = math.sin(alpha * math.pi) * 6
        local currentPos = startCF.Position:Lerp(targetCF.Position, smoothAlpha) + Vector3.new(0, arcLift, 0)
        local lookAtPos = targetCF.Position

        spiritOrb.CFrame = CFrame.lookAt(currentPos, lookAtPos)
        cam.CFrame = CFrame.lookAt(currentPos + Vector3.new(0, 2.5, 7), lookAtPos)
        RunService.RenderStepped:Wait()
    end

    -- Bước 2: Nhập hồn — chuyển xác/nhân vật về điểm linh hồn đã đáp tới và thu hồi hồn
    if root.Parent then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = targetCF + Vector3.new(0, 2.5, 0)
    end

    task.wait(0.08)
    cam.CameraType = origCamType
    pcall(function() spiritOrb:Destroy() end)
    isAstralTraveling = false
end

-- ==========================================
-- 6. TỰ ĐỘNG MỞ LẠI MENU KHI VÀO SERVER & ĐỔI SERVER
-- ==========================================
local autoReopenMenu = true
local rawSourceCode = nil

pcall(function()
    if getgenv and getgenv()._LG_RAW_SCRIPT_ then
        rawSourceCode = getgenv()._LG_RAW_SCRIPT_
    end
end)

local function QueueAutoReopen()
    if not autoReopenMenu then return end
    local qFunc = (queue_on_teleport or (syn and syn.queue_on_teleport))
    if qFunc and rawSourceCode then
        pcall(function()
            qFunc(rawSourceCode)
        end)
    end
end

local function RejoinCurrentServer()
    QueueAutoReopen()
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end

local function FetchPublicServers()
    local servers = {}
    local cursor = ""
    for _ = 1, 3 do
        local url = string.format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
            game.PlaceId,
            cursor ~= "" and ("&cursor=" .. cursor) or ""
        )
        local ok, raw = pcall(function()
            return game:HttpGet(url)
        end)
        if not ok or not raw then break end

        local decoded
        ok, decoded = pcall(function()
            return HttpService:JSONDecode(raw)
        end)
        if not ok or type(decoded) ~= "table" or type(decoded.data) ~= "table" then break end

        for _, srv in ipairs(decoded.data) do
            if type(srv) == "table" and srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 999) then
                table.insert(servers, srv)
            end
        end

        if decoded.nextPageCursor and decoded.nextPageCursor ~= "" then
            cursor = decoded.nextPageCursor
        else
            break
        end
    end
    return servers
end

local function HopRandomServer()
    QueueAutoReopen()
    local list = FetchPublicServers()
    if #list > 0 then
        local chosen = list[math.random(1, #list)]
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.id, LocalPlayer)
        end)
    else
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
end

local function HopLeastPlayersServer()
    QueueAutoReopen()
    local list = FetchPublicServers()
    if #list > 0 then
        table.sort(list, function(a, b)
            return (a.playing or 0) < (b.playing or 0)
        end)
        local fewest = list[1]
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, fewest.id, LocalPlayer)
        end)
    else
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
end

-- ==========================================
-- 7. ĐĂNG KÝ CÁC CHỨC NĂNG THEO TAB
-- ==========================================

-- Tab 1: Kỹ năng
CreateGlassCard(1, "Xuất hồn bay -> Nhập hồn", "Bay linh hồn tới đích rồi nhập hồn dịch chuyển", true, false, function()
    PerformSpiritAstralTravel()
end)

CreateGlassCard(1, "Lưu vị trí xuất hồn", "Đánh dấu tọa độ hiện tại làm điểm bay tới", true, false, function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        savedSpiritCFrame = root.CFrame
    end
end)

local softSpeedOn = false
CreateGlassCard(1, "Tăng tốc ổn định (Speed 42)", "Giữ tốc độ mượt, hạn chế giật bất thường", true, false, function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        softSpeedOn = not softSpeedOn
        hum.WalkSpeed = softSpeedOn and 42 or 16
    end
end)

CreateGlassCard(1, "Nhẹ người / Lướt không trung", "Giảm trọng lực giúp bay lượn & đáp êm", false, false, function(on)
    workspace.Gravity = on and 70 or 196.2
end)

-- Tab 2: Di chuyển
local flyActive = false
local flySpeed = 52
local flyLoop
local flyBV, flyBG
local upHeld, downHeld = false, false

local FlyControlBar = Instance.new("Frame")
FlyControlBar.Size = UDim2.new(0, 134, 0, 44)
FlyControlBar.Position = UDim2.new(0.5, 0, 0.84, 0)
FlyControlBar.AnchorPoint = Vector2.new(0.5, 0.5)
FlyControlBar.Visible = false
FlyControlBar.ZIndex = 30
FlyControlBar.Parent = ScreenGui
ApplyGlassSurface(FlyControlBar, 99, 1.2, 0.36, false)

local function CreateFlyStep(caption, offsetX, setter)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 58, 0, 32)
    b.Position = UDim2.new(0.5, offsetX, 0.5, 0)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Text = caption
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(245, 250, 255)
    b.AutoButtonColor = false
    b.ZIndex = 31
    b.Parent = FlyControlBar
    ApplyGlassSurface(b, 99, 1.1, 0.45, false)

    b.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            setter(true)
        end
    end)
    b.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            setter(false)
        end
    end)
end

CreateFlyStep("Lên ▲", -32, function(v) upHeld = v end)
CreateFlyStep("Xuống ▼", 32, function(v) downHeld = v end)

local function StopFlight()
    flyActive = false
    FlyControlBar.Visible = false
    upHeld, downHeld = false, false
    if flyLoop then flyLoop:Disconnect() flyLoop = nil end
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function StartFlight()
    StopFlight()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    flyActive = true
    FlyControlBar.Visible = true
    hum.PlatformStand = true

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 2800
    flyBG.Parent = root

    flyLoop = RunService.RenderStepped:Connect(function()
        if not flyActive or not root.Parent then
            StopFlight()
            return
        end
        local cam = workspace.CurrentCamera
        local vel = hum.MoveDirection * flySpeed
        if upHeld or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vel = vel + Vector3.new(0, flySpeed * 0.72, 0)
        end
        if downHeld or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vel = vel - Vector3.new(0, flySpeed * 0.72, 0)
        end
        flyBV.Velocity = vel
        flyBG.CFrame = CFrame.lookAt(root.Position, root.Position + cam.CFrame.LookVector)
    end)
end

CreateGlassCard(2, "Bay tự do (Fly)", "Bay theo hướng nhìn + nút Lên/Xuống trên màn hình", false, false, function(on)
    if on then StartFlight() else StopFlight() end
end)

local infJumpConn
CreateGlassCard(2, "Nhảy vô hạn", "Nhảy thêm trên không khi cần vượt địa hình", false, false, function(on)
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
CreateGlassCard(2, "Xuyên tường (Noclip)", "Bỏ va chạm vật cản cho nhân vật", false, false, function(on)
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

-- Tab 3: Server
CreateGlassCard(3, "Tự động mở lại menu khi vào server", "Tự bật lại giao diện sau khi đổi hoặc vào lại server", false, true, function(on)
    autoReopenMenu = on
    if on then QueueAutoReopen() end
end)

CreateGlassCard(3, "Vào lại server này", "Rejoin đúng server hiện tại (JobId)", true, false, function()
    RejoinCurrentServer()
end)

CreateGlassCard(3, "Vào server ngẫu nhiên", "Chuyển sang một server khác ngẫu nhiên", true, false, function()
    HopRandomServer()
end)

CreateGlassCard(3, "Vào server ít người nhất", "Tìm và vào server công khai ít người chơi nhất", true, false, function()
    HopLeastPlayersServer()
end)

-- Tab 4: Hệ thống
CreateGlassCard(4, "Sáng toàn map", "Tăng độ sáng & xóa sương mù tối", false, false, function(on)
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

local afkLoopConn
CreateGlassCard(4, "Chống văng AFK", "Giữ kết nối khi đứng yên lâu", false, false, function(on)
    if on then
        local vu = game:GetService("VirtualUser")
        afkLoopConn = LocalPlayer.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    elseif afkLoopConn then
        afkLoopConn:Disconnect()
        afkLoopConn = nil
    end
end)

-- ==========================================
-- 8. ĐIỀU KHIỂN ĐÓNG / MỞ MƯỢT KHÔNG KẸT
-- ==========================================
local function SetMenuExpanded(targetOpen)
    if animBusy then return end
    if menuExpanded == targetOpen and MainShell.Visible then return end

    animBusy = true
    menuExpanded = targetOpen

    if menuExpanded then
        AnimateFishSpin(180)
        WaveHitButton.Visible = false
        MenuBody.Visible = false -- Chỉ hiện nội dung sau khi khung nở đủ lớn để không bị cắt

        TweenService:Create(ShellCorner, T_EXPAND, {
            CornerRadius = UDim.new(0, 26)
        }):Play()

        local openTween = TweenService:Create(MainShell, T_EXPAND, {
            Size = UDim2.new(0, MENU_W, 0, MENU_H),
            Position = UDim2.new(0.5, 0, 0, TOP_OFFSET),
            BackgroundTransparency = 0.34
        })
        openTween:Play()

        task.delay(0.16, function()
            if menuExpanded and MainShell.Parent then
                MenuBody.Visible = true
            end
        end)

        openTween.Completed:Connect(function()
            if menuExpanded then
                MenuBody.Visible = true
            end
            animBusy = false
        end)
    else
        AnimateFishSpin(-180)
        MenuBody.Visible = false

        TweenService:Create(ShellCorner, T_COLLAPSE, {
            CornerRadius = UDim.new(1, 0)
        }):Play()

        local closeTween = TweenService:Create(MainShell, T_COLLAPSE, {
            Size = UDim2.new(0, ISLAND_W, 0, ISLAND_H),
            Position = UDim2.new(0.5, 0, 0, TOP_OFFSET),
            BackgroundTransparency = 0.24
        })
        closeTween:Play()
        closeTween.Completed:Connect(function()
            if not menuExpanded then
                WaveHitButton.Visible = true
            end
            animBusy = false
        end)
    end
end

WaveHitButton.MouseButton1Click:Connect(function()
    if not menuExpanded then
        SetMenuExpanded(true)
    end
end)

FishBtn.MouseButton1Click:Connect(function()
    if menuExpanded then
        SetMenuExpanded(false)
    end
end)

-- Mở sẵn giao diện khi vừa khởi chạy (không khóa animBusy)
SelectPage(1)
menuExpanded = true
WaveHitButton.Visible = false
MenuBody.Visible = true
ShellCorner.CornerRadius = UDim.new(0, 26)
MainShell.Size = UDim2.new(0, MENU_W, 0, MENU_H)
MainShell.Position = UDim2.new(0.5, 0, 0, TOP_OFFSET)
MainShell.BackgroundTransparency = 0.34
QueueAutoReopen()
