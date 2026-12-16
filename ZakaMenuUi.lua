
-- [[ ZAKA SHELL + 1 SKILL TEST: XUẤT HỒN / NHẬP HỒN ]] --
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local GUI_TAG = "ZakaShell_01"

local function ResolveGuiParent()
	if type(gethui) == "function" then
		local ok, container = pcall(gethui)
		if ok and typeof(container) == "Instance" then
			return container
		end
	end

	local okCore = pcall(function()
		return CoreGui:FindFirstChildOfClass("Folder") or CoreGui
	end)
	if okCore then
		return CoreGui
	end

	return PlayerGui
end

local TargetParent = ResolveGuiParent()
local oldGui = TargetParent:FindFirstChild(GUI_TAG) or PlayerGui:FindFirstChild(GUI_TAG)
if oldGui then
	pcall(function()
		oldGui:Destroy()
	end)
end

-- // 1. ROOT GUI //
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_TAG
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if type(syn) == "table" and type(syn.protect_gui) == "function" then
	pcall(syn.protect_gui, ScreenGui)
elseif type(protect_gui) == "function" then
	pcall(protect_gui, ScreenGui)
end

local mounted = pcall(function()
	ScreenGui.Parent = TargetParent
end)
if not mounted then
	ScreenGui.Parent = PlayerGui
end

-- // 2. LIQUID GLASS MAIN WINDOW //
local MainFrame = Instance.new("Frame")
MainFrame.Name = "Window"
MainFrame.Size = UDim2.new(0, 560, 0, 350)
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
MainFrame.BackgroundTransparency = 0.24
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 22)

local WindowStroke = Instance.new("UIStroke")
WindowStroke.Thickness = 1.4
WindowStroke.Transparency = 0.35
WindowStroke.Color = Color3.fromRGB(125, 205, 255)
WindowStroke.Parent = MainFrame

local GlassGrad = Instance.new("UIGradient")
GlassGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 215, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 140, 255)),
})
GlassGrad.Rotation = 30
GlassGrad.Parent = WindowStroke

-- // 3. DYNAMIC ISLAND BAR //
local Island = Instance.new("Frame")
Island.Name = "Island"
Island.Size = UDim2.new(0, 320, 0, 36)
Island.Position = UDim2.new(0.5, -160, 0, 10)
Island.BackgroundColor3 = Color3.fromRGB(10, 13, 20)
Island.BackgroundTransparency = 0.16
Island.BorderSizePixel = 0
Island.Parent = MainFrame
Instance.new("UICorner", Island).CornerRadius = UDim.new(1, 0)

local IslandStroke = Instance.new("UIStroke")
IslandStroke.Thickness = 1.1
IslandStroke.Transparency = 0.4
IslandStroke.Color = Color3.fromRGB(95, 185, 255)
IslandStroke.Parent = Island

local Dot = Instance.new("Frame")
Dot.Size = UDim2.new(0, 9, 0, 9)
Dot.Position = UDim2.new(0, 13, 0.5, -4.5)
Dot.BackgroundColor3 = Color3.fromRGB(70, 230, 160)
Dot.BorderSizePixel = 0
Dot.Parent = Island
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

local IslandLabel = Instance.new("TextLabel")
IslandLabel.Size = UDim2.new(1, -84, 1, 0)
IslandLabel.Position = UDim2.new(0, 29, 0, 0)
IslandLabel.BackgroundTransparency = 1
IslandLabel.Font = Enum.Font.GothamBold
IslandLabel.TextSize = 12
IslandLabel.TextXAlignment = Enum.TextXAlignment.Left
IslandLabel.TextColor3 = Color3.fromRGB(238, 246, 255)
IslandLabel.Text = "ZAKA SHELL  •  Soul Skill Ready"
IslandLabel.Parent = Island

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -56, 0.5, -12)
MinBtn.BackgroundColor3 = Color3.fromRGB(32, 40, 56)
MinBtn.BackgroundTransparency = 0.25
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.TextColor3 = Color3.fromRGB(220, 238, 255)
MinBtn.Text = "—"
MinBtn.Parent = Island
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(1, 0)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
CloseBtn.BackgroundColor3 = Color3.fromRGB(215, 65, 85)
CloseBtn.BackgroundTransparency = 0.2
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Text = "✕"
CloseBtn.Parent = Island
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

local function PulseIsland(msg)
	IslandLabel.Text = msg
	TweenService:Create(Island, TweenInfo.new(0.2), {
		Size = UDim2.new(0, 355, 0, 40),
		Position = UDim2.new(0.5, -177.5, 0, 8),
	}):Play()
	task.delay(1.8, function()
		if Island and Island.Parent then
			TweenService:Create(Island, TweenInfo.new(0.22), {
				Size = UDim2.new(0, 320, 0, 36),
				Position = UDim2.new(0.5, -160, 0, 10),
			}):Play()
		end
	end)
end

-- // 4. CON CÁ THU GỌN //
local FishDock = Instance.new("Frame")
FishDock.Name = "FishDock"
FishDock.Size = UDim2.new(0, 122, 0, 44)
FishDock.Position = UDim2.new(0.04, 0, 0.16, 0)
FishDock.BackgroundColor3 = Color3.fromRGB(15, 24, 38)
FishDock.BackgroundTransparency = 0.18
FishDock.Visible = false
FishDock.Active = true
FishDock.Draggable = true
FishDock.Parent = ScreenGui
Instance.new("UICorner", FishDock).CornerRadius = UDim.new(1, 0)

local FishStroke = Instance.new("UIStroke")
FishStroke.Thickness = 1.3
FishStroke.Color = Color3.fromRGB(80, 205, 255)
FishStroke.Parent = FishDock

local FishBtn = Instance.new("TextButton")
FishBtn.Size = UDim2.new(1, 0, 1, 0)
FishBtn.BackgroundTransparency = 1
FishBtn.Font = Enum.Font.GothamBold
FishBtn.TextSize = 12
FishBtn.TextColor3 = Color3.fromRGB(225, 248, 255)
FishBtn.Text = "><(((º>  ZAKA"
FishBtn.Parent = FishDock

-- // 5. KHUNG TAB & CANVAS //
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Size = UDim2.new(1, -24, 1, -58)
Body.Position = UDim2.new(0, 12, 0, 50)
Body.BackgroundTransparency = 1
Body.Parent = MainFrame

local TabList = Instance.new("ScrollingFrame")
TabList.Name = "Tabs"
TabList.Size = UDim2.new(0, 140, 1, 0)
TabList.BackgroundColor3 = Color3.fromRGB(13, 17, 26)
TabList.BackgroundTransparency = 0.35
TabList.BorderSizePixel = 0
TabList.ScrollBarThickness = 2
TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabList.Parent = Body
Instance.new("UICorner", TabList).CornerRadius = UDim.new(0, 16)

local TabLayout = Instance.new("UIListLayout")
TabLayout.Padding = UDim.new(0, 6)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabList

local TabPad = Instance.new("UIPadding")
TabPad.PaddingTop = UDim.new(0, 8)
TabPad.PaddingLeft = UDim.new(0, 8)
TabPad.PaddingRight = UDim.new(0, 8)
TabPad.PaddingBottom = UDim.new(0, 8)
TabPad.Parent = TabList

local Canvas = Instance.new("ScrollingFrame")
Canvas.Name = "Canvas"
Canvas.Size = UDim2.new(1, -150, 1, 0)
Canvas.Position = UDim2.new(0, 150, 0, 0)
Canvas.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
Canvas.BackgroundTransparency = 0.35
Canvas.BorderSizePixel = 0
Canvas.ScrollBarThickness = 3
Canvas.CanvasSize = UDim2.new(0, 0, 0, 0)
Canvas.AutomaticCanvasSize = Enum.AutomaticSize.Y
Canvas.Parent = Body
Instance.new("UICorner", Canvas).CornerRadius = UDim.new(0, 16)

local CanvasLayout = Instance.new("UIListLayout")
CanvasLayout.Padding = UDim.new(0, 8)
CanvasLayout.SortOrder = Enum.SortOrder.LayoutOrder
CanvasLayout.Parent = Canvas

local CanvasPad = Instance.new("UIPadding")
CanvasPad.PaddingTop = UDim.new(0, 10)
CanvasPad.PaddingLeft = UDim.new(0, 10)
CanvasPad.PaddingRight = UDim.new(0, 10)
CanvasPad.PaddingBottom = UDim.new(0, 10)
CanvasPad.Parent = Canvas

-- // 6. KỸ NĂNG DUY NHẤT: XUẤT HỒN / NHẬP HỒN //
local SoulState = {
	OutOfBody = false,
	SoulPart = nil,
	SoulConn = nil,
	BodyAnchor = nil,
	SoulSpeed = 42,
}

local function DestroySoul()
	if SoulState.SoulConn then
		SoulState.SoulConn:Disconnect()
		SoulState.SoulConn = nil
	end
	if SoulState.BodyAnchor then
		pcall(function()
			SoulState.BodyAnchor:Destroy()
		end)
		SoulState.BodyAnchor = nil
	end
	if SoulState.SoulPart then
		pcall(function()
			SoulState.SoulPart:Destroy()
		end)
		SoulState.SoulPart = nil
	end
	SoulState.OutOfBody = false

	pcall(function()
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			Camera.CameraSubject = hum
		end
	end)
end

local function XuatHon()
	if SoulState.OutOfBody then
		return
	end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then
		PulseIsland("Chưa tìm thấy nhân vật")
		return
	end

	DestroySoul()
	SoulState.OutOfBody = true

	-- Giữ nhẹ xác/thân gốc bằng BodyPosition thay vì đổi trạng thái bất thường
	local anchor = Instance.new("BodyPosition")
	anchor.Name = "ZakaSoulAnchor"
	anchor.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	anchor.P = 1e4
	anchor.D = 1e3
	anchor.Position = hrp.Position
	anchor.Parent = hrp
	SoulState.BodyAnchor = anchor

	-- Tạo khối hồn bán trong suốt không va chạm
	local soul = Instance.new("Part")
	soul.Name = "ZakaSoulOrb"
	soul.Size = Vector3.new(1.8, 1.8, 1.8)
	soul.Shape = Enum.PartType.Ball
	soul.Material = Enum.Material.Neon
	soul.Color = Color3.fromRGB(115, 220, 255)
	soul.Transparency = 0.35
	soul.CanCollide = false
	soul.Anchored = true
	soul.CFrame = hrp.CFrame * CFrame.new(0, 2.5, 0)
	soul.Parent = workspace
	SoulState.SoulPart = soul

	pcall(function()
		Camera.CameraSubject = soul
	end)

	SoulState.SoulConn = RunService.RenderStepped:Connect(function(dt)
		if not SoulState.OutOfBody or not soul or not soul.Parent then
			return
		end

		local move = Vector3.zero
		local cf = Camera.CFrame
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end

		local nextPos = soul.Position
		if move.Magnitude > 0 then
			nextPos += move.Unit * SoulState.SoulSpeed * math.min(dt, 0.1)
		end
		soul.CFrame = CFrame.new(nextPos, nextPos + cf.LookVector)
	end)

	PulseIsland("Đã xuất hồn (WASD + Space/Ctrl)")
end

local function NhapHon(bringBodyToSoul)
	if not SoulState.OutOfBody then
		PulseIsland("Đang ở trong xác")
		return
	end

	local soulPos = SoulState.SoulPart and SoulState.SoulPart.Position
	DestroySoul()

	if bringBodyToSoul and soulPos then
		pcall(function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = CFrame.new(soulPos)
			end
		end)
		PulseIsland("Đã nhập hồn & đưa xác tới vị trí hồn")
	else
		PulseIsland("Đã nhập hồn về xác gốc")
	end
end

-- // 7. GIAO DIỆN 1 TAB DUY NHẤT ĐỂ TEST //
local function MakeBtn(text, onClick)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 38)
	b.BackgroundColor3 = Color3.fromRGB(28, 38, 56)
	b.BackgroundTransparency = 0.2
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Color3.fromRGB(238, 248, 255)
	b.Text = text
	b.Parent = Canvas
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 11)
	b.MouseButton1Click:Connect(function()
		pcall(onClick)
	end)
	return b
end

local SoulTab = Instance.new("TextButton")
SoulTab.Size = UDim2.new(1, 0, 0, 36)
SoulTab.BackgroundColor3 = Color3.fromRGB(32, 95, 155)
SoulTab.BackgroundTransparency = 0.22
SoulTab.Font = Enum.Font.GothamBold
SoulTab.TextSize = 12
SoulTab.TextColor3 = Color3.fromRGB(240, 248, 255)
SoulTab.Text = "Xuất / Nhập Hồn"
SoulTab.Parent = TabList
Instance.new("UICorner", SoulTab).CornerRadius = UDim.new(0, 10)

MakeBtn("1. Xuất Hồn (Bay tự do)", XuatHon)
MakeBtn("2. Nhập Hồn (Về xác gốc)", function()
	NhapHon(false)
end)
MakeBtn("3. Nhập Hồn (Kéo xác tới hồn)", function()
	NhapHon(true)
end)

-- // 8. ĐIỀU KHIỂN MENU & DỌN DẸP //
MinBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	FishDock.Visible = true
end)

FishBtn.MouseButton1Click:Connect(function()
	FishDock.Visible = false
	MainFrame.Visible = true
	PulseIsland("ZAKA SHELL Restored")
end)

CloseBtn.MouseButton1Click:Connect(function()
	NhapHon(false)
	pcall(function()
		ScreenGui:Destroy()
	end)
end)
