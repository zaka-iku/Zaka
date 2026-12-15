--[[
    UI Library: Liquid Glass & Dynamic Island (iOS 27 Concept)
    Optimized for: Delta Executor (Mobile & PC)
    Author: Custom Build
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Bảo vệ UI trên Delta (ưu tiên gethui hoặc CoreGui)
local TargetParent = (gethui and gethui()) or CoreGui or PlayerGui

-- Xóa UI cũ nếu chạy lại script
if TargetParent:FindFirstChild("LiquidGlass_iOS27") then
    TargetParent:FindFirstChild("LiquidGlass_iOS27"):Destroy()
end

-- Cấu hình Animation mượt (Spring / Quart)
local TweenSmooth = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TweenBounce = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TweenFast   = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Tạo ScreenGui chính
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LiquidGlass_iOS27"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = TargetParent

-- Hàm hỗ trợ tạo bo góc & viền Glass chuyển động
local function ApplyGlassStyle(instance, cornerRadius, strokeThickness, transparency)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, cornerRadius or 18)
    corner.Parent = instance

    instance.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
    instance.BackgroundTransparency = transparency or 0.28

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = strokeThickness or 1.4
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.25
    stroke.Parent = instance

    -- Hiệu ứng ánh sáng chạy trên viền Glass (Liquid Shimmer)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.3, Color3.fromRGB(110, 210, 255)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(180, 130, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255))
    })
    gradient.Rotation = 45
    gradient.Parent = stroke

    -- Xoay nhẹ ánh sáng viền liên tục
    task.spawn(function()
        while instance and instance.Parent do
            gradient.Rotation = (gradient.Rotation + 1.2) % 360
            RunService.RenderStepped:Wait()
        end
    end)

    return stroke, gradient
end

-- ==========================================
-- 1. DYNAMIC ISLAND (GÓC TRÊN BÊN PHẢI)
-- ==========================================
local DynamicIsland = Instance.new("TextButton")
DynamicIsland.Name = "DynamicIsland"
DynamicIsland.Size = UDim2.new(0, 135, 0, 34)
DynamicIsland.Position = UDim2.new(1, -20, 0, 16)
DynamicIsland.AnchorPoint = Vector2.new(1, 0)
DynamicIsland.Text = ""
DynamicIsland.AutoButtonColor = false
DynamicIsland.ClipsDescendants = true
DynamicIsland.ZIndex = 10
DynamicIsland.Parent = ScreenGui

ApplyGlassStyle(DynamicIsland, 99, 1.5, 0.18)

-- Chấm trạng thái phát sáng (Pulse Dot)
local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 14, 0.5, 0)
StatusDot.AnchorPoint = Vector2.new(0, 0.5)
StatusDot.BackgroundColor3 = Color3.fromRGB(80, 255, 170)
StatusDot.Parent = DynamicIsland
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

-- Sóng nhịp thở cho chấm trạng thái
task.spawn(function()
    while DynamicIsland.Parent do
        TweenService:Create(StatusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.6}):Play()
        task.wait(0.9)
        TweenService:Create(StatusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0}):Play()
        task.wait(0.9)
    end
end)

local IslandText = Instance.new("TextLabel")
IslandText.Size = UDim2.new(1, -34, 1, 0)
IslandText.Position = UDim2.new(0, 28, 0, 0)
IslandText.BackgroundTransparency = 1
IslandText.Text = "iOS 27 • Mở"
IslandText.Font = Enum.Font.GothamBold
IslandText.TextSize = 12
IslandText.TextColor3 = Color3.fromRGB(245, 248, 255)
IslandText.TextXAlignment = Enum.TextXAlignment.Left
IslandText.Parent = DynamicIsland

-- ==========================================
-- 2. KHUNG MENU CHÍNH (LIQUID GLASS)
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 390, 0, 255)
MainFrame.Position = UDim2.new(1, -20, 0, 58)
MainFrame.AnchorPoint = Vector2.new(1, 0)
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

ApplyGlassStyle(MainFrame, 24, 1.6, 0.25)

-- Hiệu ứng nền lỏng trôi nhẹ bên trong Menu (Ambient Liquid Blob)
local LiquidGlow = Instance.new("ImageLabel")
LiquidGlow.Size = UDim2.new(0, 260, 0, 260)
LiquidGlow.Position = UDim2.new(0.2, 0, 0.2, 0)
LiquidGlow.BackgroundTransparency = 1
LiquidGlow.Image = "rbxassetid://5028857084" -- Soft radial glow
LiquidGlow.ImageColor3 = Color3.fromRGB(95, 175, 255)
LiquidGlow.ImageTransparency = 0.82
LiquidGlow.ZIndex = 1
LiquidGlow.Parent = MainFrame

task.spawn(function()
    local t = 0
    while MainFrame.Parent do
        t = t + 0.02
        LiquidGlow.Position = UDim2.new(0.3 + math.sin(t) * 0.25, 0, 0.2 + math.cos(t * 0.8) * 0.25, 0)
        RunService.RenderStepped:Wait()
    end
end)

-- Header Menu
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundTransparency = 1
Header.ZIndex = 3
Header.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.7, 0, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "LIQUID HUB  |  DELTA"
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 13
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 3
TitleLabel.Parent = Header

-- Nút thu gọn về Dynamic Island ở góc phải Header
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 62, 0, 24)
CloseBtn.Position = UDim2.new(1, -14, 0.5, 0)
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Text = "Thu gọn"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
CloseBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
CloseBtn.ZIndex = 4
CloseBtn.Parent = Header
ApplyGlassStyle(CloseBtn, 12, 1, 0.4)

-- ==========================================
-- 3. THANH KÉO TÌM CHỨC NĂNG (SCRUBBING BAR)
-- Giữ & kéo ngón tay qua lại để chuyển tab cực mượt
-- ==========================================
local TabBarContainer = Instance.new("Frame")
TabBarContainer.Size = UDim2.new(1, -28, 0, 34)
TabBarContainer.Position = UDim2.new(0, 14, 0, 42)
TabBarContainer.ZIndex = 3
TabBarContainer.Parent = MainFrame
ApplyGlassStyle(TabBarContainer, 14, 1, 0.45)

-- Viên thuốc sáng trượt theo tab đang chọn (Liquid Pill Indicator)
local ActivePill = Instance.new("Frame")
ActivePill.Size = UDim2.new(0.25, -6, 1, -6)
ActivePill.Position = UDim2.new(0, 3, 0, 3)
ActivePill.BackgroundColor3 = Color3.fromRGB(115, 190, 255)
ActivePill.BackgroundTransparency = 0.65
ActivePill.ZIndex = 4
ActivePill.Parent = TabBarContainer
Instance.new("UICorner", ActivePill).CornerRadius = UDim.new(0, 11)

local PillStroke = Instance.new("UIStroke")
PillStroke.Color = Color3.fromRGB(200, 235, 255)
PillStroke.Thickness = 1
PillStroke.Parent = ActivePill

-- Vùng chứa nội dung các Tab
local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, -28, 1, -88)
ContentContainer.Position = UDim2.new(0, 14, 0, 82)
ContentContainer.BackgroundTransparency = 1
ContentContainer.ClipsDescendants = true
ContentContainer.ZIndex = 3
ContentContainer.Parent = MainFrame

-- Dữ liệu các Tab
local TabsData = {
    {Name = "Nhân vật", Icon = "⚡"},
    {Name = "Di chuyển", Icon = "🚀"},
    {Name = "Hiển thị", Icon = "👁️"},
    {Name = "Hệ thống", Icon = "⚙️"}
}

local TabButtons = {}
local TabPages = {}
local CurrentTabIndex = 1

-- Hàm chuyển Tab mượt mà
local function SelectTab(index)
    index = math.clamp(index, 1, #TabsData)
    if CurrentTabIndex == index and TabPages[index].Visible then return end
    CurrentTabIndex = index

    -- Di chuyển viên thuốc chỉ báo
    local targetX = (index - 1) / #TabsData
    TweenService:Create(ActivePill, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(targetX, 3, 0, 3)
    }):Play()

    -- Cập nhật màu chữ & trang nội dung
    for i, btn in ipairs(TabButtons) do
        local isSelected = (i == index)
        TweenService:Create(btn, TweenFast, {
            TextColor3 = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 180, 205),
            TextSize = isSelected and 12 or 11
        }):Play()

        local page = TabPages[i]
        if isSelected then
            page.Visible = true
            page.Position = UDim2.new(0, 0, 0, 12)
            TweenService:Create(page, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        else
            page.Visible = false
        end
    end
end

-- Khởi tạo các nút Tab và Trang nội dung
for i, data in ipairs(TabsData) do
    local btn = Instance.new("TextLabel")
    btn.Size = UDim2.new(1 / #TabsData, 0, 1, 0)
    btn.Position = UDim2.new((i - 1) / #TabsData, 0, 0, 0)
    btn.BackgroundTransparency = 1
    btn.Text = data.Icon .. " " .. data.Name
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Color3.fromRGB(165, 180, 205)
    btn.ZIndex = 5
    btn.Parent = TabBarContainer
    table.insert(TabButtons, btn)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Color3.fromRGB(150, 210, 255)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Visible = (i == 1)
    scroll.ZIndex = 4
    scroll.Parent = ContentContainer

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 8)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scroll

    table.insert(TabPages, scroll)
end

-- Xử lý giữ và kéo ngón tay trên TabBar để lướt tìm chức năng (Touch & Mouse Scrubbing)
local isScrubbing = false

local function UpdateScrubPosition(inputPos)
    local absPos = TabBarContainer.AbsolutePosition.X
    local absSize = TabBarContainer.AbsoluteSize.X
    local relativeX = math.clamp((inputPos.X - absPos) / absSize, 0, 0.999)
    local targetIndex = math.floor(relativeX * #TabsData) + 1
    SelectTab(targetIndex)
end

TabBarContainer.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isScrubbing = true
        -- Phóng nhẹ thanh Tab khi chạm vào tạo cảm giác xúc giác
        TweenService:Create(ActivePill, TweenFast, {BackgroundTransparency = 0.45}):Play()
        UpdateScrubPosition(input.Position)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isScrubbing and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        UpdateScrubPosition(input.Position)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if isScrubbing and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        isScrubbing = false
        TweenService:Create(ActivePill, TweenFast, {BackgroundTransparency = 0.65}):Play()
    end
end)

-- ==========================================
-- 4. HÀM TẠO NÚT BẬT/TẮT (TOGGLE) PHONG CÁCH GLASS
-- ==========================================
local function CreateGlassToggle(tabIndex, title, desc, callback)
    local page = TabPages[tabIndex]
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -4, 0, 44)
    card.Text = ""
    card.AutoButtonColor = false
    card.ZIndex = 4
    card.Parent = page
    ApplyGlassStyle(card, 14, 1, 0.52)

    local lblTitle = Instance.new("TextLabel")
    lblTitle.Size = UDim2.new(1, -65, 0, 20)
    lblTitle.Position = UDim2.new(0, 12, 0, 5)
    lblTitle.BackgroundTransparency = 1
    lblTitle.Text = title
    lblTitle.Font = Enum.Font.GothamBold
    lblTitle.TextSize = 12
    lblTitle.TextColor3 = Color3.fromRGB(245, 250, 255)
    lblTitle.TextXAlignment = Enum.TextXAlignment.Left
    lblTitle.ZIndex = 5
    lblTitle.Parent = card

    local lblDesc = Instance.new("TextLabel")
    lblDesc.Size = UDim2.new(1, -65, 0, 16)
    lblDesc.Position = UDim2.new(0, 12, 0, 23)
    lblDesc.BackgroundTransparency = 1
    lblDesc.Text = desc
    lblDesc.Font = Enum.Font.Gotham
    lblDesc.TextSize = 10
    lblDesc.TextColor3 = Color3.fromRGB(170, 185, 210)
    lblDesc.TextXAlignment = Enum.TextXAlignment.Left
    lblDesc.ZIndex = 5
    lblDesc.Parent = card

    -- Công tắc gạt iOS
    local switchBg = Instance.new("Frame")
    switchBg.Size = UDim2.new(0, 40, 0, 22)
    switchBg.Position = UDim2.new(1, -12, 0.5, 0)
    switchBg.AnchorPoint = Vector2.new(1, 0.5)
    switchBg.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
    switchBg.ZIndex = 5
    switchBg.Parent = card
    Instance.new("UICorner", switchBg).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0.5, 0)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.ZIndex = 6
    knob.Parent = switchBg
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local toggled = false
    card.MouseButton1Click:Connect(function()
        toggled = not toggled
        TweenService:Create(switchBg, TweenFast, {
            BackgroundColor3 = toggled and Color3.fromRGB(75, 215, 145) or Color3.fromRGB(60, 70, 90)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = toggled and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        }):Play()
        task.spawn(callback, toggled)
    end)
end

-- ==========================================
-- 5. THÊM CHỨC NĂNG MẪU VÀO CÁC TAB
-- ==========================================
CreateGlassToggle(1, "Tăng tốc độ (Speed 50)", "Giúp nhân vật chạy nhanh mượt mà", function(state)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = state and 50 or 16 end
end)

CreateGlassToggle(1, "Nhảy siêu cao (Jump 100)", "Tăng lực bật nhảy vượt địa hình", function(state)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = state and 100 or 50
    end
end)

local infJumpConn
CreateGlassToggle(2, "Nhảy vô hạn (Infinite Jump)", "Chạm nút nhảy liên tục trên không", function(state)
    if state then
        infJumpConn = UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if infJumpConn then infJumpConn:Disconnect() end
    end
end)

local noclipConn
CreateGlassToggle(2, "Đi xuyên tường (Noclip)", "Di chuyển xuyên qua mọi vật cản", function(state)
    if state then
        noclipConn = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, v in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() end
    end
end)

CreateGlassToggle(3, "Định vị người chơi (ESP Highlight)", "Làm nổi bật viền người chơi khác", function(state)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("GlassESP")
            if state and not hl then
                hl = Instance.new("Highlight")
                hl.Name = "GlassESP"
                hl.FillColor = Color3.fromRGB(100, 200, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Parent = plr.Character
            elseif not state and hl then
                hl:Destroy()
            end
        end
    end
end)

CreateGlassToggle(4, "Chống văng AFK (Anti-AFK)", "Tự động giữ kết nối không bị kick", function(state)
    if state then
        local vu = game:GetService("VirtualUser")
        LocalPlayer.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end)

-- ==========================================
-- 6. ANIMATION ĐÓNG / MỞ DYNAMIC ISLAND <-> MENU
-- ==========================================
local isMenuOpen = false

local function ToggleMenu(openState)
    isMenuOpen = openState
    if isMenuOpen then
        -- Dynamic Island giãn nở nhẹ báo hiệu mở
        TweenService:Create(DynamicIsland, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 155, 0, 34)
        }):Play()
        IslandText.Text = "iOS 27 • Đang mở"
        StatusDot.BackgroundColor3 = Color3.fromRGB(115, 190, 255)

        -- Bung khung Menu chính từ góc trên bên phải
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 135, 0, 34)
        MainFrame.Position = UDim2.new(1, -20, 0, 16)
        MainFrame.BackgroundTransparency = 0.85

        TweenService:Create(MainFrame, TweenBounce, {
            Size = UDim2.new(0, 390, 0, 255),
            Position = UDim2.new(1, -20, 0, 58),
            BackgroundTransparency = 0.25
        }):Play()
    else
        -- Thu gọn Menu chính hút ngược vào Dynamic Island
        TweenService:Create(DynamicIsland, TweenSmooth, {
            Size = UDim2.new(0, 135, 0, 34)
        }):Play()
        IslandText.Text = "iOS 27 • Mở"
        StatusDot.BackgroundColor3 = Color3.fromRGB(80, 255, 170)

        local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 135, 0, 34),
            Position = UDim2.new(1, -20, 0, 16),
            BackgroundTransparency = 0.95
        })
        closeTween:Play()
        closeTween.Completed:Connect(function()
            if not isMenuOpen then
                MainFrame.Visible = false
            end
        end)
    end
end

DynamicIsland.MouseButton1Click:Connect(function()
    ToggleMenu(not isMenuOpen)
end)

CloseBtn.MouseButton1Click:Connect(function()
    ToggleMenu(false)
end)

-- Chọn Tab đầu tiên và mở sẵn menu khi vừa chạy script
SelectTab(1)
ToggleMenu(true)
