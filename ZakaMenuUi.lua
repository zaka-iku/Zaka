
--[[
    ZAKA ADMIN V1.0
    Universal Admin UI
    Mobile + PC
    Designed for your own Roblox experiences
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove old menu
local Old = PlayerGui:FindFirstChild("ZAKA_ADMIN")
if Old then Old:Destroy() end

-- CONFIG
local Config = {
    Hitbox = 5,
    AttackSpeed = 1,
    CombatEnabled = false
}

local Theme = {
    Background = Color3.fromRGB(12, 14, 23),
    Panel = Color3.fromRGB(20, 23, 36),
    Element = Color3.fromRGB(29, 33, 49),
    Purple = Color3.fromRGB(151, 103, 255),
    Cyan = Color3.fromRGB(45, 211, 255),
    White = Color3.fromRGB(240, 243, 255),
    Gray = Color3.fromRGB(145, 151, 175)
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
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function Stroke(obj, color, transparency)
    New("UIStroke", {
        Color = color,
        Thickness = 1,
        Transparency = transparency or 0.4
    }, obj)
end

local function Tween(obj, props, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quint),
        props
    ):Play()
end

-- SCREEN GUI
local Gui = New("ScreenGui", {
    Name = "ZAKA_ADMIN",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

-- FLOATING OPEN BUTTON
local Floating = New("TextButton", {
    Name = "FloatingButton",
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 18, 0.5, 0),
    BackgroundColor3 = Theme.Panel,
    Text = "Z",
    TextColor3 = Theme.Cyan,
    TextSize = 27,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Gui)

Corner(Floating, 18)
Stroke(Floating, Theme.Cyan, 0.15)

-- MAIN WINDOW
local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 650, 0, 440),
    Position = UDim2.new(0.5, -325, 0.5, -220),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Visible = true
}, Gui)

Corner(Main, 16)
Stroke(Main, Theme.Purple, 0.2)

local Scale = New("UIScale", {
    Scale = 1
}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    Scale.Scale = math.min(
        1,
        (viewport.X - 20) / 650,
        (viewport.Y - 30) / 440
    )
end

UpdateScale()
workspace.CurrentCamera:GetPropertyChangedSignal(
    "ViewportSize"
):Connect(UpdateScale)

-- HEADER
local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Corner(Header, 16)

New("TextLabel", {
    Position = UDim2.fromOffset(18, 7),
    Size = UDim2.fromOffset(220, 26),
    BackgroundTransparency = 1,
    Text = "ZAKA ADMIN",
    TextColor3 = Theme.White,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

New("TextLabel", {
    Position = UDim2.fromOffset(19, 32),
    Size = UDim2.fromOffset(250, 16),
    BackgroundTransparency = 1,
    Text = "UNIVERSAL CONTROL PANEL",
    TextColor3 = Theme.Cyan,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = New("TextButton", {
    Size = UDim2.fromOffset(35, 32),
    Position = UDim2.new(1, -45, 0, 12),
    BackgroundColor3 = Color3.fromRGB(65, 30, 45),
    Text = "×",
    TextColor3 = Color3.fromRGB(255, 120, 140),
    TextSize = 23,
    Font = Enum.Font.GothamBold
}, Header)

Corner(Close, 9)

local Minimize = New("TextButton", {
    Size = UDim2.fromOffset(35, 32),
    Position = UDim2.new(1, -87, 0, 12),
    BackgroundColor3 = Theme.Element,
    Text = "−",
    TextColor3 = Theme.White,
    TextSize = 23,
    Font = Enum.Font.GothamBold
}, Header)

Corner(Minimize, 9)

-- SIDEBAR
local Sidebar = New("Frame", {
    Position = UDim2.fromOffset(0, 58),
    Size = UDim2.new(0, 165, 1, -58),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

local SideList = New("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

New("UIPadding", {
    PaddingTop = UDim.new(0, 15),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10)
}, Sidebar)

-- CONTENT
local Content = New("Frame", {
    Position = UDim2.fromOffset(180, 70),
    Size = UDim2.new(1, -195, 1, -83),
    BackgroundTransparency = 1
}, Main)

local Pages = {}
local Buttons = {}
local CurrentPage

local function CreatePage(name)
    local Page = New("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, Content)

    local Layout = New("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Page)

    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Page.CanvasSize = UDim2.new(
            0, 0, 0, Layout.AbsoluteContentSize.Y + 15
        )
    end)

    Pages[name] = Page
    return Page
end

local function SwitchPage(name)
    for n, page in pairs(Pages) do
        page.Visible = n == name
    end

    for n, button in pairs(Buttons) do
        Tween(button, {
            BackgroundColor3 =
                n == name and Theme.Purple or Theme.Element
        })
    end

    CurrentPage = name
end

local function AddTab(name, symbol)
    local Button = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = Theme.Element,
        Text = symbol .. "  " .. name,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false
    }, Sidebar)

    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12)
    }, Button)

    Corner(Button, 9)

    Buttons[name] = Button
    CreatePage(name)

    Button.Activated:Connect(function()
        SwitchPage(name)
    end)
end

-- COMPONENTS
local function Section(page, title)
    local Frame = New("Frame", {
        Size = UDim2.new(1, -5, 0, 36),
        BackgroundTransparency = 1
    }, page)

    New("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Cyan,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Frame)

    return Frame
end

local function Info(page, title, description)
    local Frame = New("Frame", {
        Size = UDim2.new(1, -5, 0, 65),
        BackgroundColor3 = Theme.Panel
    }, page)

    Corner(Frame, 10)
    Stroke(Frame, Theme.Purple, 0.8)

    New("TextLabel", {
        Position = UDim2.fromOffset(13, 8),
        Size = UDim2.new(1, -25, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Frame)

    New("TextLabel", {
        Position = UDim2.fromOffset(13, 30),
        Size = UDim2.new(1, -25, 0, 27),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Theme.Gray,
        TextSize = 10,
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Frame)

    return Frame
end

local function Slider(page, title, min, max, default, callback)
    local Frame = New("Frame", {
        Size = UDim2.new(1, -5, 0, 75),
        BackgroundColor3 = Theme.Panel
    }, page)

    Corner(Frame, 10)
    Stroke(Frame, Theme.Purple, 0.8)

    New("TextLabel", {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(0.7, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Frame)

    local Value = New("TextLabel", {
        Position = UDim2.new(0.75, 0, 0, 8),
        Size = UDim2.new(0.2, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = Theme.Cyan,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right
    }, Frame)

    local Bar = New("Frame", {
        Position = UDim2.fromOffset(12, 43),
        Size = UDim2.new(1, -24, 0, 7),
        BackgroundColor3 = Theme.Element
    }, Frame)

    Corner(Bar, 5)

    local Fill = New("Frame", {
        Size = UDim2.new((default-min)/(max-min), 0, 1, 0),
        BackgroundColor3 = Theme.Cyan
    }, Bar)

    Corner(Fill, 5)

    local Knob = New("Frame", {
        Size = UDim2.fromOffset(15, 15),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default-min)/(max-min), 0, 0.5, 0),
        BackgroundColor3 = Theme.White
    }, Bar)

    Corner(Knob, 10)

    local dragging = false
    local current = default

    local function SetValue(input)
        local x = math.clamp(
            (input.Position.X - Bar.AbsolutePosition.X) /
            Bar.AbsoluteSize.X, 0, 1
        )

        current = math.floor((min + x * (max-min))*10 + 0.5)/10

        local percent = (current-min)/(max-min)

        Fill.Size = UDim2.new(percent, 0, 1, 0)
        Knob.Position = UDim2.new(percent, 0, 0.5, 0)
        Value.Text = tostring(current)

        callback(current)
    end

    local HitArea = New("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = ""
    }, Bar)

    HitArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            SetValue(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            SetValue(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return Frame
end

local function Toggle(page, title, default, callback)
    local State = default

    local Button = New("TextButton", {
        Size = UDim2.new(1, -5, 0, 45),
        BackgroundColor3 = Theme.Panel,
        Text = "",
        AutoButtonColor = false
    }, page)

    Corner(Button, 10)
    Stroke(Button, Theme.Purple, 0.8)

    New("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Button)

    local Switch = New("Frame", {
        Size = UDim2.fromOffset(39, 21),
        Position = UDim2.new(1, -52, 0.5, -10),
        BackgroundColor3 = Theme.Element
    }, Button)

    Corner(Switch, 20)

    local Dot = New("Frame", {
        Size = UDim2.fromOffset(15, 15),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.White
    }, Switch)

    Corner(Dot, 20)

    local function Update()
        Tween(Switch, {
            BackgroundColor3 = State and Theme.Purple or Theme.Element
        })

        Tween(Dot, {
            Position = State and UDim2.fromOffset(21, 3)
                or UDim2.fromOffset(3, 3)
        })

        callback(State)
    end

    Button.Activated:Connect(function()
        State = not State
        Update()
    end)

    Update()
    return Button
end

-- TABS
local TabData = {
    {"Dashboard", "⌂"},
    {"Player", "♙"},
    {"Character", "◈"},
    {"Combat", "⚔"},
    {"Visual", "◉"},
    {"World", "◇"},
    {"Utilities", "⚙"},
    {"Settings", "☷"}
}

for _, data in ipairs(TabData) do
    AddTab(data[1], data[2])
end

-- DASHBOARD
local Dash = Pages.Dashboard

Section(Dash, "OVERVIEW")

Info(Dash, "Welcome to ZAKA ADMIN",
    "Your personal universal control panel.")

Info(Dash, "SYSTEM STATUS", "Interface loaded successfully.")

Info(Dash, "PLAYER",
    "Username: " .. Player.Name)

Info(Dash, "VERSION", "ZAKA ADMIN V1.0")

-- PLAYER
local PlayerPage = Pages.Player

Section(PlayerPage, "PLAYER MANAGEMENT")

Info(PlayerPage, "Player Management",
    "Player administration interface.")

Info(PlayerPage, "Player List",
    "Player selection and management can be integrated here.")

-- CHARACTER
local CharacterPage = Pages.Character

Section(CharacterPage, "CHARACTER CONTROL")

Toggle(CharacterPage, "Character Preview", false, function(v)
    print("Character Preview:", v)
end)

Info(CharacterPage, "Character Settings",
    "Character configuration interface.")

-- COMBAT
local Combat = Pages.Combat

Section(Combat, "COMBAT CONFIGURATION")

Info(Combat, "Weapon Configuration",
    "Settings interface for weapons in your own experience.")

Slider(Combat, "Hitbox Size", 1, 20, 5, function(v)
    Config.Hitbox = v
    print("Hitbox Config:", v)
end)

Slider(Combat, "Attack Speed", 1, 5, 1, function(v)
    Config.AttackSpeed = v
    print("Attack Speed Config:", v)
end)

Toggle(Combat, "Combat Configuration", false, function(v)
    Config.CombatEnabled = v
    print("Combat Config Enabled:", v)
end)

Info(Combat, "INTEGRATION",
    "Connect these settings to your own server-authoritative weapon system.")

-- VISUAL
local Visual = Pages.Visual

Section(Visual, "VISUAL SETTINGS")

Toggle(Visual, "Interface Effects", true, function(v)
    print("Interface Effects:", v)
end)

Toggle(Visual, "Show Notifications", true, function(v)
    print("Notifications:", v)
end)

-- WORLD
local World = Pages.World

Section(World, "WORLD SETTINGS")

Info(World, "Environment",
    "World configuration interface.")

-- UTILITIES
local Utilities = Pages.Utilities

Section(Utilities, "UTILITIES")

Toggle(Utilities, "Show FPS", false, function(v)
    print("FPS Display:", v)
end)

Toggle(Utilities, "Show Player Information", false, function(v)
    print("Player Information:", v)
end)

-- SETTINGS
local Settings = Pages.Settings

Section(Settings, "MENU SETTINGS")

Toggle(Settings, "Menu Animation", true, function(v)
    print("Animation:", v)
end)

Info(Settings, "Controls",
    "Use the floating Z button to open your menu.")

-- OPEN/CLOSE
local Open = true

local function SetOpen(value)
    Open = value
    Main.Visible = value
    Floating.Visible = not value
end

Floating.Activated:Connect(function()
    SetOpen(true)
end)

Close.Activated:Connect(function()
    SetOpen(false)
end)

Minimize.Activated:Connect(function()
    SetOpen(false)
end)

-- DRAG WINDOW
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

UserInputService.InputChanged:Connect(function(input)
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

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- KEYBOARD
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightControl then
        SetOpen(not Open)
    end
end)

-- INITIAL PAGE
SwitchPage("Dashboard")

print("ZAKA ADMIN V1.0 LOADED")
