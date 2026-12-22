
--==================================================
-- ZAKA PURE UI V4.0
-- ULTIMATE LIQUID GLASS
-- ROBLOX STUDIO / LOCAL SCRIPT
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CLEANUP
local old = PlayerGui:FindFirstChild("ZakaPureUI")
if old then old:Destroy() end

-- THEME
local Theme = {
    Background = Color3.fromRGB(10, 12, 22),
    Surface = Color3.fromRGB(22, 25, 40),
    Card = Color3.fromRGB(30, 34, 52),
    Purple = Color3.fromRGB(155, 105, 255),
    Cyan = Color3.fromRGB(55, 220, 255),
    White = Color3.fromRGB(245, 247, 255),
    Muted = Color3.fromRGB(145, 153, 180),
    Green = Color3.fromRGB(70, 230, 160)
}

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(obj, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function Outline(obj, color, transparency)
    New("UIStroke", {
        Color = color,
        Transparency = transparency or 0.5,
        Thickness = 1
    }, obj)
end

local function Animate(obj, properties, duration)
    local tween = TweenService:Create(
        obj,
        TweenInfo.new(
            duration or 0.25,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        properties
    )
    tween:Play()
    return tween
end

-- ROOT
local Gui = New("ScreenGui", {
    Name = "ZakaPureUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

-- RESPONSIVE SCALE
local ScaleRoot = New("UIScale", {
    Scale = 1
}, Gui)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local size = camera.ViewportSize

    ScaleRoot.Scale = math.clamp(
        math.min(size.X / 900, size.Y / 650),
        0.65,
        1
    )
end

UpdateScale()
workspace.CurrentCamera:GetPropertyChangedSignal(
    "ViewportSize"
):Connect(UpdateScale)

--==================================================
-- DYNAMIC ISLAND
--==================================================

local Island = New("TextButton", {
    Name = "DynamicIsland",
    Size = UDim2.fromOffset(185, 43),
    Position = UDim2.new(0.5, -92, 0, 12),
    BackgroundColor3 = Color3.fromRGB(5, 6, 12),
    Text = "",
    AutoButtonColor = false,
    ZIndex = 20
}, Gui)

Corner(Island, 25)
Outline(Island, Theme.Purple, 0.25)

local IslandDot = New("Frame", {
    Size = UDim2.fromOffset(8, 8),
    Position = UDim2.fromOffset(15, 17),
    BackgroundColor3 = Theme.Green,
    ZIndex = 21
}, Island)
Corner(IslandDot, 10)

local IslandTitle = New("TextLabel", {
    Position = UDim2.fromOffset(30, 0),
    Size = UDim2.new(1, -40, 1, 0),
    BackgroundTransparency = 1,
    Text = "ZAKA SYSTEM  •  READY",
    TextColor3 = Theme.White,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 21
}, Island)

local function NotifyIsland(message, color)
    IslandTitle.Text = message
    IslandDot.BackgroundColor3 = color or Theme.Cyan

    Animate(Island, {
        Size = UDim2.fromOffset(245, 48),
        Position = UDim2.new(0.5, -122, 0, 10)
    }, 0.25)

    task.delay(2.5, function()
        Animate(Island, {
            Size = UDim2.fromOffset(185, 43),
            Position = UDim2.new(0.5, -92, 0, 12)
        }, 0.3)

        IslandTitle.Text = "ZAKA SYSTEM  •  READY"
        IslandDot.BackgroundColor3 = Theme.Green
    end)
end

--==================================================
-- MAIN WINDOW
--==================================================

local Main = New("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(690, 465),
    Position = UDim2.new(0.5, -345, 0.5, -232),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = 0.06,
    BorderSizePixel = 0,
    Visible = false
}, Gui)

Corner(Main, 20)
Outline(Main, Theme.Purple, 0.2)

New("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(23, 19, 45))
    }),
    Rotation = 45
}, Main)

-- HEADER
local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0
}, Main)
Corner(Header, 20)

New("TextLabel", {
    Position = UDim2.fromOffset(20, 10),
    Size = UDim2.fromOffset(250, 27),
    BackgroundTransparency = 1,
    Text = "ZAKA PURE UI",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

New("TextLabel", {
    Position = UDim2.fromOffset(21, 37),
    Size = UDim2.fromOffset(260, 17),
    BackgroundTransparency = 1,
    Text = "ULTIMATE EDITION  •  V4.0",
    TextColor3 = Theme.Cyan,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local function HeaderButton(text, x, color)
    local b = New("TextButton", {
        Size = UDim2.fromOffset(34, 32),
        Position = UDim2.new(1, x, 0, 16),
        BackgroundColor3 = Theme.Card,
        Text = text,
        TextColor3 = color,
        TextSize = 18,
        Font = Enum.Font.GothamBold
    }, Header)
    Corner(b, 9)
    return b
end

local Close = HeaderButton("×", -45, Color3.fromRGB(255, 110, 130))
local Minimize = HeaderButton("−", -87, Theme.White)

-- SIDEBAR
local Sidebar = New("Frame", {
    Position = UDim2.fromOffset(0, 65),
    Size = UDim2.new(0, 175, 1, -65),
    BackgroundColor3 = Theme.Surface,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0
}, Main)

New("UIPadding", {
    PaddingTop = UDim.new(0, 14),
    PaddingLeft = UDim.new(0, 11),
    PaddingRight = UDim.new(0, 11)
}, Sidebar)

local SideLayout = New("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

-- CONTENT
local Content = New("Frame", {
    Position = UDim2.fromOffset(190, 78),
    Size = UDim2.new(1, -205, 1, -91),
    BackgroundTransparency = 1
}, Main)

local Pages = {}
local TabButtons = {}

local function CreatePage(name)
    local page = New("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, Content)

    local layout = New("UIListLayout", {
        Padding = UDim.new(0, 11),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    layout:GetPropertyChangedSignal(
        "AbsoluteContentSize"
    ):Connect(function()
        page.CanvasSize = UDim2.new(
            0, 0, 0, layout.AbsoluteContentSize.Y + 15
        )
    end)

    Pages[name] = page
    return page
end

local function SwitchTab(name)
    for key, page in pairs(Pages) do
        page.Visible = key == name
    end

    for key, button in pairs(TabButtons) do
        Animate(button, {
            BackgroundColor3 =
                key == name and Theme.Purple or Theme.Card
        }, 0.2)
    end

    NotifyIsland("OPENING  •  " .. string.upper(name))
end

local function AddTab(name, icon)
    local button = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.Card,
        Text = icon .. "   " .. name,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false
    }, Sidebar)

    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12)
    }, button)

    Corner(button, 10)

    TabButtons[name] = button
    CreatePage(name)

    button.Activated:Connect(function()
        SwitchTab(name)
    end)
end

--==================================================
-- UI COMPONENTS
--==================================================

local function Section(page, title)
    local label = New("TextLabel", {
        Size = UDim2.new(1, -5, 0, 29),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Cyan,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, page)
    return label
end

local function Card(page, title, description)
    local frame = New("Frame", {
        Size = UDim2.new(1, -5, 0, 72),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.05
    }, page)

    Corner(frame, 12)
    Outline(frame, Theme.Purple, 0.75)

    New("TextLabel", {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -25, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)

    New("TextLabel", {
        Position = UDim2.fromOffset(14, 34),
        Size = UDim2.new(1, -25, 0, 27),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Theme.Muted,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)

    return frame
end

local function Toggle(page, title, callback)
    local state = false

    local button = New("TextButton", {
        Size = UDim2.new(1, -5, 0, 47),
        BackgroundColor3 = Theme.Surface,
        Text = "",
        AutoButtonColor = false
    }, page)

    Corner(button, 11)
    Outline(button, Theme.Purple, 0.8)

    New("TextLabel", {
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)

    local switch = New("Frame", {
        Size = UDim2.fromOffset(40, 22),
        Position = UDim2.new(1, -55, 0.5, -11),
        BackgroundColor3 = Theme.Card
    }, button)

    Corner(switch, 20)

    local dot = New("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.White
    }, switch)
    Corner(dot, 20)

    button.Activated:Connect(function()
        state = not state

        Animate(switch, {
            BackgroundColor3 = state and Theme.Purple or Theme.Card
        })

        Animate(dot, {
            Position = state and UDim2.fromOffset(21, 3)
                or UDim2.fromOffset(3, 3)
        })

        callback(state)
        NotifyIsland(title .. (state and "  ON" or "  OFF"))
    end)

    return button
end

local function Slider(page, title, min, max, default, callback)
    local frame = New("Frame", {
        Size = UDim2.new(1, -5, 0, 76),
        BackgroundColor3 = Theme.Surface
    }, page)

    Corner(frame, 11)
    Outline(frame, Theme.Purple, 0.8)

    New("TextLabel", {
        Position = UDim2.fromOffset(13, 8),
        Size = UDim2.new(0.7, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, frame)

    local valueLabel = New("TextLabel", {
        Position = UDim2.new(0.75, 0, 0, 8),
        Size = UDim2.new(0.2, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = Theme.Cyan,
        TextSize = 12,
        Font = Enum.Font.GothamBold
    }, frame)

    local bar = New("Frame", {
        Position = UDim2.fromOffset(13, 45),
        Size = UDim2.new(1, -26, 0, 7),
        BackgroundColor3 = Theme.Card
    }, frame)
    Corner(bar, 8)

    local fill = New("Frame", {
        Size = UDim2.new((default-min)/(max-min), 0, 1, 0),
        BackgroundColor3 = Theme.Cyan
    }, bar)
    Corner(fill, 8)

    local active = false

    local function SetValue(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) /
            bar.AbsoluteSize.X, 0, 1
        )

        local value = math.floor(
            (min + percent * (max-min))*10 + 0.5
        ) / 10

        local p = (value-min)/(max-min)

        fill.Size = UDim2.new(p, 0, 1, 0)
        valueLabel.Text = tostring(value)

        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            active = true
            SetValue(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if active and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            SetValue(input)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            active = false
        end
    end)

    return frame
end

--==================================================
-- TABS
--==================================================

local tabData = {
    {"Home", "⌂"},
    {"Combat", "⚔"},
    {"Movement", "➤"},
    {"Visual", "◉"},
    {"Player", "♙"},
    {"Utilities", "◇"},
    {"Settings", "⚙"}
}

for _, data in ipairs(tabData) do
    AddTab(data[1], data[2])
end

-- HOME
Section(Pages.Home, "WELCOME BACK")

Card(Pages.Home, "ZAKA PURE UI V4.0",
    "Ultimate Liquid Glass control interface.")

Card(Pages.Home, "SYSTEM STATUS",
    "Interface successfully initialized.")

Card(Pages.Home, "DEVICE",
    UIS.TouchEnabled and "Touch Device" or "Keyboard / Mouse")

Card(Pages.Home, "USER",
    Player.DisplayName .. "  @" .. Player.Name)

-- COMBAT
Section(Pages.Combat, "COMBAT CONFIGURATION")

Card(Pages.Combat, "WEAPON SYSTEM",
    "Configuration preview for your own experience.")

Slider(Pages.Combat, "Hitbox Size", 1, 20, 5, function(value)
    print("Hitbox configuration:", value)
end)

Slider(Pages.Combat, "Attack Speed", 1, 5, 1, function(value)
    print("Attack speed configuration:", value)
end)

Toggle(Pages.Combat, "Combat Configuration", function(value)
    print("Combat enabled:", value)
end)

-- MOVEMENT
Section(Pages.Movement, "MOVEMENT CONTROL")

Card(Pages.Movement, "MOVEMENT SYSTEM",
    "Configure movement features for your own game.")

Slider(Pages.Movement, "Walk Speed Setting", 8, 32, 16,
    function(value)
        print("Walk speed setting:", value)
    end)

Slider(Pages.Movement, "Fly Speed Setting", 10, 100, 40,
    function(value)
        print("Fly speed setting:", value)
    end)

Toggle(Pages.Movement, "Fly Configuration", function(value)
    print("Fly configuration:", value)
end)

-- VISUAL
Section(Pages.Visual, "VISUAL EXPERIENCE")

Toggle(Pages.Visual, "Interface Glow", function(value)
    print("Glow:", value)
end)

Toggle(Pages.Visual, "Dynamic Island", function(value)
    Island.Visible = value
end)

Toggle(Pages.Visual, "Notifications", function(value)
    print("Notifications:", value)
end)

-- PLAYER
Section(Pages.Player, "PLAYER MANAGEMENT")

Card(Pages.Player, "PLAYER INFORMATION",
    "Current player: " .. Player.Name)

Card(Pages.Player, "CHARACTER",
    "Character status monitoring.")

-- UTILITIES
Section(Pages.Utilities, "QUICK UTILITIES")

Toggle(Pages.Utilities, "Performance Information", function(value)
    print("Performance display:", value)
end)

Toggle(Pages.Utilities, "UI Notifications", function(value)
    print("UI notifications:", value)
end)

-- SETTINGS
Section(Pages.Settings, "PERSONALIZATION")

Toggle(Pages.Settings, "Island Notifications", function(value)
    print("Island notifications:", value)
end)

Card(Pages.Settings, "ABOUT",
    "ZAKA PURE UI V4.0 - Liquid Glass Edition")

--==================================================
-- OPEN / CLOSE
--==================================================

local Floating = New("TextButton", {
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 18, 0.5, 0),
    BackgroundColor3 = Theme.Surface,
    Text = "Z",
    TextColor3 = Theme.Cyan,
    TextSize = 24,
    Font = Enum.Font.GothamBlack,
    Visible = true
}, Gui)

Corner(Floating, 18)
Outline(Floating, Theme.Cyan, 0.15)

local Open = false

local function ShowMenu(value)
    Open = value

    if value then
        Main.Visible = true
        Main.Size = UDim2.fromOffset(640, 420)

        Animate(Main, {
            Size = UDim2.fromOffset(690, 465)
        }, 0.3)

        Floating.Visible = false
        NotifyIsland("ZAKA MENU  •  OPEN")
    else
        Animate(Main, {
            Size = UDim2.fromOffset(640, 420)
        }, 0.2)

        task.delay(0.2, function()
            Main.Visible = false
            Floating.Visible = true
        end)

        NotifyIsland("ZAKA MENU  •  CLOSED")
    end
end

Floating.Activated:Connect(function()
    ShowMenu(true)
end)

Close.Activated:Connect(function()
    ShowMenu(false)
end)

Minimize.Activated:Connect(function()
    ShowMenu(false)
end)

Island.Activated:Connect(function()
    ShowMenu(not Open)
end)

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightControl then
        ShowMenu(not Open)
    end
end)

--==================================================
-- DRAG WINDOW
--==================================================

local dragging = false
local dragStart
local startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- INITIALIZE
SwitchTab("Home")
ShowMenu(false)

print("================================")
print(" ZAKA PURE UI V4.0 INITIALIZED")
print(" LIQUID GLASS SYSTEM READY")
print("================================")
