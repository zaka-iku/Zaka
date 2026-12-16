-- [[ ZAKA GLASS HUB - RESTORED UI + WORKING ASTRAL SOUL + HARDENED SHELL ]] --
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local GUI_NAME = "ZakaGlassHub"

-- // 1. TẦNG ANTI & MOUNT AN TOÀN CHO MENU //
local function GetSafeParent()
	if type(gethui) == "function" then
		local ok, container = pcall(gethui)
		if ok and typeof(container) == "Instance" then
			return container
		end
	end
	local okCore, coreRes = pcall(function()
		return CoreGui
	end)
	if okCore and typeof(coreRes) == "Instance" then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Name = "_zprobe"
			f.Parent = coreRes
			f:Destroy()
		end)
		if testOk then
			return coreRes
		end
	end
	return PlayerGui
end

local function HardenGui(gui)
	pcall(function()
		gui.Name = GUI_NAME
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.DisplayOrder = 999999
	end)
	pcall(function()
		if type(syn) == "table" and type(syn.protect_gui) == "function" then
			syn.protect_gui(gui)
		elseif type(protect_gui) == "function" then
			protect_gui(gui)
		elseif type(clonefunction) == "function" then
			-- giữ môi trường sạch, không lộ biến toàn cục
		end
	end)
end

local MountParent = GetSafeParent()

-- Dọn bản cũ ở mọi nơi có thể mount
for _, container in ipairs({ MountParent, PlayerGui, CoreGui }) do
	pcall(function()
		local old = container:FindFirstChild(GUI_NAME)
		if old then
			old:Destroy()
		end
	end)
end

-- // 2. TRẠNG THÁI & CẤU HÌNH //
local State = {
	SoulActive = false,
	SoulSpeed = 48,
	ReturnBodyToSoul = false,
	SoulPart = nil,
	SoulVel = nil,
	SoulGyro = nil,
	BodyLockPos = nil,
	BodyLockGyro = nil,
	SavedRootCF = nil,
	RenderConn = nil,
	ActiveTab = "Main",
}

-- // 3. GIAO DIỆN LIQUID GLASS + DYNAMIC ISLAND + CON CÁ //
local ScreenGui = Instance.new("ScreenGui")
HardenGui(ScreenGui)

local mountedOk = pcall(function()
	ScreenGui.Parent = MountParent
end)
if not mountedOk then
	ScreenGui.Parent = PlayerGui
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 620, 0, 390)
MainFrame.Position = UDim2.new(0.5, -310, 0.5, -195)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 21, 32)
MainFrame.BackgroundTransparency = 0.2
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 22)

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.25
MainStroke.Color = Color3.fromRGB(130, 215, 255)
MainStroke.Parent = MainFrame

local GlassGrad = Instance.new("UIGradient")
GlassGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(135, 215, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 130, 255)),
})
GlassGrad.Rotation = 35
GlassGrad.Parent = MainStroke

-- Dynamic Island Top Bar
local IslandBar = Instance.new("Frame")
IslandBar.Name = "DynamicIsland"
IslandBar.Size = UDim2.new(0, 360, 0, 38)
IslandBar.Position = UDim2.new(0.5, -180, 0, 10)
IslandBar.BackgroundColor3 = Color3.fromRGB(9, 12, 19)
IslandBar.BackgroundTransparency = 0.12
IslandBar.BorderSizePixel = 0
IslandBar.Parent = MainFrame
Instance.new("UICorner", IslandBar).CornerRadius = UDim.new(1, 0)

local IslandStroke = Instance.new("UIStroke")
IslandStroke.Thickness = 1.2
IslandStroke.Transparency = 0.35
IslandStroke.Color = Color3.fromRGB(95, 195, 255)
IslandStroke.Parent = IslandBar

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 10, 0, 10)
StatusDot.Position = UDim2.new(0, 14, 0.5, -5)
StatusDot.BackgroundColor3 = Color3.fromRGB(45, 235, 145)
StatusDot.BorderSizePixel = 0
StatusDot.Parent = IslandBar
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local IslandTitle = Instance.new("TextLabel")
IslandTitle.Size = UDim2.new(1, -90, 1, 0)
IslandTitle.Position = UDim2.new(0, 32, 0, 0)
IslandTitle.BackgroundTransparency = 1
IslandTitle.Font = Enum.Font.GothamBold
IslandTitle.TextSize = 13
IslandTitle.TextXAlignment = Enum.TextXAlignment.Left
IslandTitle.TextColor3 = Color3.fromRGB(242, 249, 255)
IslandTitle.Text = "ZAKA HUB  •  Liquid Glass Ready"
IslandTitle.Parent = IslandBar

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 26, 0, 26)
MinimizeBtn.Position = UDim2.new(1, -62, 0.5, -13)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(32, 41, 58)
MinimizeBtn.BackgroundTransparency = 0.2
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 14
MinimizeBtn.TextColor3 = Color3.fromRGB(225, 242, 255)
MinimizeBtn.Text = "—"
MinimizeBtn.Parent = IslandBar
Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(1, 0)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 65, 85)
CloseBtn.BackgroundTransparency = 0.18
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Text = "✕"
CloseBtn.Parent = IslandBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

local function NotifyIsland(msg, color)
	pcall(function()
		IslandTitle.Text = msg
		if color then
			StatusDot.BackgroundColor3 = color
		end
		TweenService:Create(IslandBar, TweenInfo.new(0.2), {
			Size = UDim2.new(0, 415, 0, 42),
			Position = UDim2.new(0.5, -207.5, 0, 8),
		}):Play()
		task.delay(2.2, function()
			if IslandBar and IslandBar.Parent then
				TweenService:Create(IslandBar, TweenInfo.new(0.24), {
					Size = UDim2.new(0, 360, 0, 38),
					Position = UDim2.new(0.5, -180, 0, 10),
				}):Play()
			end
		end)
	end)
end

-- Con cá thu gọn (Mini Fish Dock)
local FishDock = Instance.new("Frame")
FishDock.Name = "ZakaFishDock"
FishDock.Size = UDim2.new(0, 128, 0, 48)
FishDock.Position = UDim2.new(0.05, 0, 0.18, 0)
FishDock.BackgroundColor3 = Color3.fromRGB(15, 25, 42)
FishDock.BackgroundTransparency = 0.16
FishDock.Visible = false
FishDock.Active = true
FishDock.Draggable = true
FishDock.Parent = ScreenGui
Instance.new("UICorner", FishDock).CornerRadius = UDim.new(1, 0)

local FishStroke = Instance.new("UIStroke")
FishStroke.Color = Color3.fromRGB(80, 215, 255)
FishStroke.Thickness = 1.4
FishStroke.Parent = FishDock

local FishButton = Instance.new("TextButton")
FishButton.Size = UDim2.new(1, 0, 1, 0)
FishButton.BackgroundTransparency = 1
FishButton.Font = Enum.Font.GothamBold
FishButton.TextSize = 13
FishButton.TextColor3 = Color3.fromRGB(225, 248, 255)
FishButton.Text = "><(((º>  ZAKA"
FishButton.Parent = FishDock

-- Nút nổi nhanh để Nhập Hồn khi đang xuất hồn (hỗ trợ cả thu nhỏ / mobile)
local QuickSoulBtn = Instance.new("TextButton")
QuickSoulBtn.Name = "QuickSoulReturn"
QuickSoulBtn.Size = UDim2.new(0, 152, 0, 38)
QuickSoulBtn.Position = UDim2.new(0.5, -76, 0.84, 0)
QuickSoulBtn.BackgroundColor3 = Color3.fromRGB(25, 130, 210)
QuickSoulBtn.BackgroundTransparency = 0.15
QuickSoulBtn.Font = Enum.Font.GothamBold
QuickSoulBtn.TextSize = 12
QuickSoulBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
QuickSoulBtn.Text = "✦ NHẬP HỒN NGAY"
QuickSoulBtn.Visible = false
QuickSoulBtn.Active = true
QuickSoulBtn.Draggable = true
QuickSoulBtn.Parent = ScreenGui
Instance.new("UICorner", QuickSoulBtn).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", QuickSoulBtn).Color = Color3.fromRGB(150, 225, 255)

-- Sidebar & Content Panel
local BodyHolder = Instance.new("Frame")
BodyHolder.Name = "BodyHolder"
BodyHolder.Size = UDim2.new(1, -24, 1, -62)
BodyHolder.Position = UDim2.new(0, 12, 0, 54)
BodyHolder.BackgroundTransparency = 1
BodyHolder.Parent = MainFrame

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 152, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(13, 18, 28)
Sidebar.BackgroundTransparency = 0.32
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 3
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.Parent = BodyHolder
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 16)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 6)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)
SidePad.PaddingBottom = UDim.new(0, 8)
SidePad.Parent = Sidebar

local ContentPanel = Instance.new("ScrollingFrame")
ContentPanel.Name = "ContentPanel"
ContentPanel.Size = UDim2.new(1, -164, 1, 0)
ContentPanel.Position = UDim2.new(0, 164, 0, 0)
ContentPanel.BackgroundColor3 = Color3.fromRGB(14, 20, 32)
ContentPanel.BackgroundTransparency = 0.32
ContentPanel.BorderSizePixel = 0
ContentPanel.ScrollBarThickness = 4
ContentPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentPanel.Parent = BodyHolder
Instance.new("UICorner", ContentPanel).CornerRadius = UDim.new(0, 16)

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 8)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = ContentPanel

local ContentPad = Instance.new("UIPadding")
ContentPad.PaddingTop = UDim.new(0, 10)
ContentPad.PaddingLeft = UDim.new(0, 10)
ContentPad.PaddingRight = UDim.new(0, 10)
ContentPad.PaddingBottom = UDim.new(0, 12)
ContentPad.Parent = ContentPanel

-- // 4. LOGIC XUẤT HỒN / NHẬP HỒN (CHẠY ĐƯỢC & DI CHUYỂN ĐƯỢC) //
local function CleanupSoulObjects()
	if State.RenderConn then
		State.RenderConn:Disconnect()
		State.RenderConn = nil
	end
	for _, obj in ipairs({ State.SoulVel, State.SoulGyro, State.SoulPart, State.BodyLockPos, State.BodyLockGyro }) do
		if obj then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
	State.SoulVel = nil
	State.SoulGyro = nil
	State.SoulPart = nil
	State.BodyLockPos = nil
	State.BodyLockGyro = nil
	State.SoulActive = false
	QuickSoulBtn.Visible = false

	pcall(function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			Camera.CameraSubject = hum
		end
	end)
end

local function XuatHon()
	if State.SoulActive then
		NotifyIsland("Đang xuất hồn rồi!", Color3.fromRGB(120, 210, 255))
		return
	end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then
		NotifyIsland("Không tìm thấy nhân vật", Color3.fromRGB(255, 110, 120))
		return
	end

	CleanupSoulObjects()
	State.SoulActive = true
	State.SavedRootCF = hrp.CFrame

	-- Giữ thân xác tại chỗ bằng BodyPosition + BodyGyro (không làm hỏng Humanoid state)
	local bPos = Instance.new("BodyPosition")
	bPos.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bPos.P = 1.5e4
	bPos.D = 1.2e3
	bPos.Position = hrp.Position
	bPos.Parent = hrp
	State.BodyLockPos = bPos

	local bGyro = Instance.new("BodyGyro")
	bGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bGyro.P = 1e4
	bGyro.CFrame = hrp.CFrame
	bGyro.Parent = hrp
	State.BodyLockGyro = bGyro

	-- Tạo khối linh hồn di chuyển bằng vật lý mượt (hỗ trợ cả WASD lẫn joystick mobile)
	local soul = Instance.new("Part")
	soul.Size = Vector3.new(2, 2, 2)
	soul.Shape = Enum.PartType.Ball
	soul.Material = Enum.Material.Neon
	soul.Color = Color3.fromRGB(95, 220, 255)
	soul.Transparency = 0.25
	soul.CanCollide = false
	soul.Massless = true
	soul.CFrame = hrp.CFrame * CFrame.new(0, 3, 0)
	soul.Parent = workspace
	State.SoulPart = soul

	local att = Instance.new("Attachment")
	att.Parent = soul

	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = 1e6
	lv.VectorVelocity = Vector3.zero
	lv.Parent = soul
	State.SoulVel = lv

	local ao = Instance.new("AlignOrientation")
	ao.Attachment0 = att
	ao.MaxTorque = 1e6
	ao.Responsiveness = 25
	ao.CFrame = soul.CFrame
	ao.Parent = soul
	State.SoulGyro = ao

	pcall(function()
		Camera.CameraSubject = soul
	end)
	QuickSoulBtn.Visible = true

	State.RenderConn = RunService.RenderStepped:Connect(function()
		if not State.SoulActive or not soul or not soul.Parent then
			return
		end

		local camCF = Camera.CFrame
		local dir = Vector3.zero

		-- Hỗ trợ joystick / MoveDirection trên cả PC & Mobile
		local currentHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if currentHum and currentHum.MoveDirection.Magnitude > 0.05 then
			local md = currentHum.MoveDirection
			dir += Vector3.new(md.X, 0, md.Z)
		end

		-- Hỗ trợ phím WASD / Space / LeftControl trên bàn phím
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

		if dir.Magnitude > 0 then
			lv.VectorVelocity = dir.Unit * State.SoulSpeed
		else
			lv.VectorVelocity = Vector3.zero
		end

		ao.CFrame = CFrame.new(soul.Position, soul.Position + camCF.LookVector)
	end)

	NotifyIsland("Đã Xuất Hồn — Di chuyển tự do!", Color3.fromRGB(95, 220, 255))
end

local function NhapHon(moveBodyToSoul)
	if not State.SoulActive then
		NotifyIsland("Hiện đang ở trong xác", Color3.fromRGB(220, 235, 255))
		return
	end

	local targetCF = nil
	if moveBodyToSoul and State.SoulPart and State.SoulPart.Parent then
		targetCF = CFrame.new(State.SoulPart.Position)
	elseif State.SavedRootCF then
		targetCF = State.SavedRootCF
	end

	CleanupSoulObjects()

	if targetCF then
		pcall(function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = targetCF
			end
		end)
	end

	NotifyIsland(moveBodyToSoul and "Đã Nhập Hồn tới vị trí linh hồn!" or "Đã Nhập Hồn về xác gốc!", Color3.fromRGB(45, 235, 145))
end

QuickSoulBtn.MouseButton1Click:Connect(function()
	NhapHon(State.ReturnBodyToSoul)
end)

-- // 5. TẠO GIAO DIỆN TAB GIỐNG MENU CŨ //
local function ClearContent()
	for _, child in ipairs(ContentPanel:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function AddSection(title, order)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 24)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(125, 215, 255)
	lbl.Text = title
	lbl.LayoutOrder = order
	lbl.Parent = ContentPanel
end

local function AddButton(label, order, fn)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 38)
	btn.BackgroundColor3 = Color3.fromRGB(30, 40, 58)
	btn.BackgroundTransparency = 0.2
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(240, 248, 255)
	btn.Text = label
	btn.LayoutOrder = order
	btn.Parent = ContentPanel
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 11)
	btn.MouseButton1Click:Connect(function()
		pcall(fn)
	end)
	return btn
end

local function BuildTab(tabName)
	ClearContent()
	State.ActiveTab = tabName

	if tabName == "Main" then
		AddSection("ZAKA HUB • XUẤT / NHẬP HỒN", 1)
		AddButton("✦ Xuất Hồn (Di chuyển tự do)", 2, XuatHon)
		AddButton("✦ Nhập Hồn (Quay về xác gốc)", 3, function()
			NhapHon(false)
		end)
		AddButton("✦ Nhập Hồn (Kéo xác tới vị trí hồn)", 4, function()
			NhapHon(true)
		end)
		AddButton("Chế độ nút Nhập Hồn nhanh: " .. (State.ReturnBodyToSoul and "Kéo xác tới hồn" or "Về xác gốc"), 5, function(btn)
			State.ReturnBodyToSoul = not State.ReturnBodyToSoul
			BuildTab("Main")
		end)
		AddButton("Tốc độ linh hồn: " .. tostring(State.SoulSpeed) .. " (Bấm để đổi 35 / 48 / 70)", 6, function()
			if State.SoulSpeed == 48 then
				State.SoulSpeed = 70
			elseif State.SoulSpeed == 70 then
				State.SoulSpeed = 35
			else
				State.SoulSpeed = 48
			end
			BuildTab("Main")
		end)

	elseif tabName == "GlassUI" then
		AddSection("LIQUID GLASS & ANTI SHELL", 1)
		AddButton("Theme: Ocean Cyan", 2, function()
			MainStroke.Color = Color3.fromRGB(0, 190, 255)
			NotifyIsland("Theme: Ocean Cyan", Color3.fromRGB(0, 190, 255))
		end)
		AddButton("Theme: Liquid Violet", 3, function()
			MainStroke.Color = Color3.fromRGB(175, 95, 255)
			NotifyIsland("Theme: Liquid Violet", Color3.fromRGB(175, 95, 255))
		end)

	elseif tabName == "System" then
		AddSection("SYSTEM & CLEANUP", 1)
		AddButton("Thu gọn thành Con Cá", 2, function()
			MainFrame.Visible = false
			FishDock.Visible = true
		end)
		AddButton("Hủy sạch Menu & Linh hồn", 3, function()
			CleanupSoulObjects()
			pcall(function()
				ScreenGui:Destroy()
			end)
		end)
	end
end

local Tabs = { "Main", "GlassUI", "System" }
local TabBtns = {}

for i, tName in ipairs(Tabs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 36)
	b.BackgroundColor3 = (tName == State.ActiveTab) and Color3.fromRGB(32, 95, 155) or Color3.fromRGB(26, 33, 48)
	b.BackgroundTransparency = 0.22
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 12
	b.TextColor3 = Color3.fromRGB(235, 245, 255)
	b.Text = tName
	b.LayoutOrder = i
	b.Parent = Sidebar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	TabBtns[tName] = b

	b.MouseButton1Click:Connect(function()
		for k, btn in pairs(TabBtns) do
			btn.BackgroundColor3 = (k == tName) and Color3.fromRGB(32, 95, 155) or Color3.fromRGB(26, 33, 48)
		end
		BuildTab(tName)
	end)
end

-- // 6. NÚT THU GỌN / MỞ LẠI / ĐÓNG //
MinimizeBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	FishDock.Visible = true
end)

FishButton.MouseButton1Click:Connect(function()
	FishDock.Visible = false
	MainFrame.Visible = true
	NotifyIsland("ZAKA HUB Restored", Color3.fromRGB(45, 235, 145))
end)

CloseBtn.MouseButton1Click:Connect(function()
	CleanupSoulObjects()
	pcall(function()
		ScreenGui:Destroy()
	end)
end)

LocalPlayer.CharacterAdded:Connect(function()
	CleanupSoulObjects()
end)

BuildTab("Main")
NotifyIsland("ZAKA HUB Ready • Xuất/Nhập Hồn", Color3.fromRGB(45, 235, 145))
