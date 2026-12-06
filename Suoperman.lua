--!strict
-- Superman Liquid Glass V4 | Double-Jump Flight | Interactive Glass Island | Cape & Aura | Multi-Pose | Anti-Rubberband

local tag = "_GLASS_FLIGHT_V4_CLEANUP"
if getgenv and type(getgenv()[tag]) == "function" then
	pcall(getgenv()[tag])
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ================= CẤU HÌNH =================
local Config = {
	Enabled = false,
	CustomSpeed = 48,         -- Tốc độ tùy chỉnh tự do (có thể nhập trực tiếp trên menu)
	SlowGlide = false,        -- Chế độ lướt chậm mượt
	BoostMultiplier = 1.45,   -- Giữ Shift để tăng tốc
	AntiRubberband = true,    -- Giới hạn gia tốc & làm mượt vận tốc để hạn chế server kéo giật về
	SafeStepCap = 78,         -- Ngưỡng vận tốc ổn định khi bật Anti-Rubberband
	DoubleJumpFly = true,     -- Nhảy 2 lần nhanh để bật/tắt bay
	CapeEnabled = true,       -- Áo choàng bay phấp phới chi tiết
	AuraEnabled = true,       -- Hào quang & vệt sáng dài
	DiveFX = true,            -- Hiệu ứng & tư thế riêng khi lao xuống
	LandingFX = true,         -- Sóng xung kích đa tầng khi đáp đất
	SoundFX = true,           -- Âm thanh gió, lao xuống & chạm đất
}

local State = {
	Flying = false,
	Boosting = false,
	WasAirborne = false,
	PeakFallSpeed = 0,
	LastJumpTap = 0,
	LastLandingTime = 0,
	LastDiveRingTime = 0,
	MenuOpen = true,
	IslandExpanded = false,
	PoseMode = "IDLE", -- "IDLE" | "CRUISE" | "DIVE"
	Uid = tostring(math.random(100000, 999999)),
}

type MotorPose = {
	Motor: Motor6D,
	DefaultC0: CFrame,
	HoverC0: CFrame,
	FlyC0: CFrame,
	DiveC0: CFrame,
}

type CapeSegment = {
	Part: Part,
	Motor: Motor6D,
	BaseC0: CFrame,
	Phase: number,
}

local Rig = {
	Character = nil :: Model?,
	Humanoid = nil :: Humanoid?,
	RootPart = nil :: BasePart?,
	BodyVel = nil :: BodyVelocity?,
	BodyGyro = nil :: BodyGyro?,
	AntiGrav = nil :: VectorForce?,
	RootAtt = nil :: Attachment?,
	Motors = {} :: { MotorPose },
	CapeFolder = nil :: Folder?,
	CapeSegments = {} :: { CapeSegment },
	AuraHighlight = nil :: Highlight?,
	LongTrails = {} :: { Trail },
	ExtraAtts = {} :: { Attachment },
	AirEmitter = nil :: ParticleEmitter?,
	DiveEmitter = nil :: ParticleEmitter?,
	WindSound = nil :: Sound?,
	DiveSound = nil :: Sound?,
	LandSound = nil :: Sound?,
	Conns = {} :: { RBXScriptConnection },
}

local GlobalConns: { RBXScriptConnection } = {}

-- ================= DỌN DẸP SẠCH SẼ =================
local function clearRig()
	for _, c in ipairs(Rig.Conns) do
		c:Disconnect()
	end
	table.clear(Rig.Conns)

	for _, m in ipairs(Rig.Motors) do
		if m.Motor and m.Motor.Parent then
			m.Motor.C0 = m.DefaultC0
		end
	end
	table.clear(Rig.Motors)
	table.clear(Rig.CapeSegments)
	table.clear(Rig.LongTrails)

	for _, a in ipairs(Rig.ExtraAtts) do
		if a and a.Parent then
			a:Destroy()
		end
	end
	table.clear(Rig.ExtraAtts)

	for _, obj in ipairs({
		Rig.BodyVel,
		Rig.BodyGyro,
		Rig.AntiGrav,
		Rig.RootAtt,
		Rig.CapeFolder,
		Rig.AuraHighlight,
		Rig.AirEmitter,
		Rig.DiveEmitter,
		Rig.WindSound,
		Rig.DiveSound,
		Rig.LandSound,
	}) do
		if obj and obj.Parent then
			obj:Destroy()
		end
	end

	Rig.BodyVel = nil
	Rig.BodyGyro = nil
	Rig.AntiGrav = nil
	Rig.RootAtt = nil
	Rig.CapeFolder = nil
	Rig.AuraHighlight = nil
	Rig.AirEmitter = nil
	Rig.DiveEmitter = nil
	Rig.WindSound = nil
	Rig.DiveSound = nil
	Rig.LandSound = nil
	Rig.RootPart = nil
	Rig.Humanoid = nil
	Rig.Character = nil
	State.Flying = false
end

if getgenv then
	getgenv()[tag] = function()
		for _, c in ipairs(GlobalConns) do
			c:Disconnect()
		end
		table.clear(GlobalConns)
		clearRig()
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if pg then
			local g = pg:FindFirstChild("LiquidFlightGui_V4")
			if g then
				g:Destroy()
			end
		end
	end
end

-- ================= GIAO DIỆN LIQUID GLASS & INTERACTIVE GLASS ISLAND =================
local function buildGlassUI()
	local pg = player:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild("LiquidFlightGui_V4")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "LiquidFlightGui_V4"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = pg

	local function applyLiquidGlass(obj: GuiObject, radius: number, strokeAlpha: number, gTop: number, gBot: number)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = obj

		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.3
		stroke.Color = Color3.fromRGB(255, 255, 255)
		stroke.Transparency = strokeAlpha
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = obj

		local grad = Instance.new("UIGradient")
		grad.Rotation = 135
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(180, 228, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 178, 255)),
		})
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, gTop),
			NumberSequenceKeypoint.new(0.5, (gTop + gBot) * 0.5),
			NumberSequenceKeypoint.new(1, gBot),
		})
		grad.Parent = obj
	end

	-- ---- 1. GLASS ISLAND TƯƠNG TÁC (ẤN ĐỂ MỞ TO / THU NHỎ & BẬT TẮT BAY) ----
	local islandBtn = Instance.new("TextButton")
	islandBtn.Name = "GlassIsland"
	islandBtn.AnchorPoint = Vector2.new(0.5, 0)
	islandBtn.Position = UDim2.new(0.5, 0, 0, 12)
	islandBtn.Size = UDim2.new(0, 232, 0, 38)
	islandBtn.BackgroundColor3 = Color3.fromRGB(14, 21, 35)
	islandBtn.BackgroundTransparency = 0.22
	islandBtn.BorderSizePixel = 0
	islandBtn.Text = ""
	islandBtn.AutoButtonColor = false
	islandBtn.ClipsDescendants = true
	islandBtn.Parent = gui
	applyLiquidGlass(islandBtn, 20, 0.36, 0.66, 0.85)

	local statusDot = Instance.new("Frame")
	statusDot.Size = UDim2.new(0, 10, 0, 10)
	statusDot.Position = UDim2.new(0, 14, 0, 14)
	statusDot.BackgroundColor3 = Color3.fromRGB(120, 225, 255)
	statusDot.BorderSizePixel = 0
	statusDot.Parent = islandBtn
	Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

	local islandMainText = Instance.new("TextLabel")
	islandMainText.BackgroundTransparency = 1
	islandMainText.Position = UDim2.new(0, 32, 0, 0)
	islandMainText.Size = UDim2.new(1, -78, 0, 38)
	islandMainText.Font = Enum.Font.GothamBold
	islandMainText.TextSize = 12
	islandMainText.TextColor3 = Color3.fromRGB(246, 251, 255)
	islandMainText.TextXAlignment = Enum.TextXAlignment.Left
	islandMainText.Text = "SUPERMAN  •  TẮT"
	islandMainText.Parent = islandBtn

	local expandPill = Instance.new("TextButton")
	expandPill.Position = UDim2.new(1, -38, 0, 8)
	expandPill.Size = UDim2.new(0, 28, 0, 22)
	expandPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	expandPill.BackgroundTransparency = 0.8
	expandPill.BorderSizePixel = 0
	expandPill.Font = Enum.Font.GothamBold
	expandPill.TextSize = 12
	expandPill.TextColor3 = Color3.fromRGB(255, 255, 255)
	expandPill.Text = "⤢"
	expandPill.Parent = islandBtn
	Instance.new("UICorner", expandPill).CornerRadius = UDim.new(1, 0)

	local islandSubText = Instance.new("TextLabel")
	islandSubText.BackgroundTransparency = 1
	islandSubText.Position = UDim2.new(0, 16, 0, 38)
	islandSubText.Size = UDim2.new(1, -32, 0, 34)
	islandSubText.Font = Enum.Font.GothamMedium
	islandSubText.TextSize = 11
	islandSubText.TextColor3 = Color3.fromRGB(195, 232, 255)
	islandSubText.TextXAlignment = Enum.TextXAlignment.Left
	islandSubText.Text = "Chạm Island hoặc nhảy 2 lần (Space x2) để bay"
	islandSubText.Parent = islandBtn

	local function updateIslandVisual(label: string, accent: Color3)
		islandMainText.Text = label
		statusDot.BackgroundColor3 = accent
		local w = State.IslandExpanded and 318 or 244
		local h = State.IslandExpanded and 78 or 38
		TweenService:Create(islandBtn, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, w, 0, h),
		}):Play()
	end

	expandPill.MouseButton1Click:Connect(function()
		State.IslandExpanded = not State.IslandExpanded
		expandPill.Text = State.IslandExpanded and "⤡" or "⤢"
		updateIslandVisual(islandMainText.Text, statusDot.BackgroundColor3)
	end)

	-- ---- 2. NÚT BẬT / TẮT KÉO THẢ MƯỢT ----
	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = "GlassToggle"
	toggleBtn.Position = UDim2.new(0, 20, 0.38, 0)
	toggleBtn.Size = UDim2.new(0, 148, 0, 44)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 31, 50)
	toggleBtn.BackgroundTransparency = 0.22
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 13
	toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleBtn.Text = "⚡ BAY: TẮT"
	toggleBtn.AutoButtonColor = false
	toggleBtn.Parent = gui
	applyLiquidGlass(toggleBtn, 22, 0.34, 0.62, 0.84)

	-- ---- 3. MENU LIQUID GLASS ĐÓNG/MỞ MƯỢT & TÙY CHỈNH TỐC ĐỘ ----
	local fullHeight = 368
	local panel = Instance.new("Frame")
	panel.Name = "GlassPanel"
	panel.Position = UDim2.new(0, 20, 0.38, 54)
	panel.Size = UDim2.new(0, 272, 0, fullHeight)
	panel.BackgroundColor3 = Color3.fromRGB(15, 23, 39)
	panel.BackgroundTransparency = 0.20
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.Parent = gui
	applyLiquidGlass(panel, 20, 0.35, 0.58, 0.84)

	local header = Instance.new("TextLabel")
	header.BackgroundTransparency = 1
	header.Position = UDim2.new(0, 14, 0, 10)
	header.Size = UDim2.new(1, -64, 0, 22)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 12.5
	header.TextColor3 = Color3.fromRGB(240, 249, 255)
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Text = "SUPERMAN GLASS V4"
	header.Parent = panel

	local collapseBtn = Instance.new("TextButton")
	collapseBtn.Position = UDim2.new(1, -40, 0, 9)
	collapseBtn.Size = UDim2.new(0, 28, 0, 24)
	collapseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	collapseBtn.BackgroundTransparency = 0.8
	collapseBtn.BorderSizePixel = 0
	collapseBtn.Font = Enum.Font.GothamBold
	collapseBtn.TextSize = 14
	collapseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	collapseBtn.Text = "—"
	collapseBtn.Parent = panel
	Instance.new("UICorner", collapseBtn).CornerRadius = UDim.new(0, 8)

	local function addSwitch(y: number, title: string, init: boolean, callback: (boolean) -> ())
		local row = Instance.new("Frame")
		row.Position = UDim2.new(0, 12, 0, y)
		row.Size = UDim2.new(1, -24, 0, 31)
		row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		row.BackgroundTransparency = 0.88
		row.BorderSizePixel = 0
		row.Parent = panel
		applyLiquidGlass(row, 11, 0.65, 0.82, 0.92)

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.new(0, 10, 0, 0)
		lbl.Size = UDim2.new(1, -66, 1, 0)
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 11
		lbl.TextColor3 = Color3.fromRGB(240, 248, 255)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = title
		lbl.Parent = row

		local pill = Instance.new("TextButton")
		pill.Position = UDim2.new(1, -52, 0.5, -10)
		pill.Size = UDim2.new(0, 42, 0, 20)
		pill.BackgroundColor3 = init and Color3.fromRGB(95, 205, 255) or Color3.fromRGB(65, 78, 100)
		pill.BackgroundTransparency = 0.2
		pill.BorderSizePixel = 0
		pill.Text = ""
		pill.Parent = row
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 14, 0, 14)
		knob.Position = init and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local state = init
		pill.MouseButton1Click:Connect(function()
			state = not state
			local ti = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			TweenService:Create(pill, ti, {
				BackgroundColor3 = state and Color3.fromRGB(95, 205, 255) or Color3.fromRGB(65, 78, 100),
			}):Play()
			TweenService:Create(knob, ti, {
				Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
			}):Play()
			callback(state)
		end)
	end

	-- Hàng nhập tốc độ tùy chỉnh + nút tăng giảm
	local speedRow = Instance.new("Frame")
	speedRow.Position = UDim2.new(0, 12, 0, 294)
	speedRow.Size = UDim2.new(1, -24, 0, 62)
	speedRow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	speedRow.BackgroundTransparency = 0.88
	speedRow.BorderSizePixel = 0
	speedRow.Parent = panel
	applyLiquidGlass(speedRow, 12, 0.65, 0.82, 0.92)

	local speedTitle = Instance.new("TextLabel")
	speedTitle.BackgroundTransparency = 1
	speedTitle.Position = UDim2.new(0, 10, 0, 4)
	speedTitle.Size = UDim2.new(0.55, 0, 0, 24)
	speedTitle.Font = Enum.Font.GothamMedium
	speedTitle.TextSize = 11
	speedTitle.TextColor3 = Color3.fromRGB(235, 246, 255)
	speedTitle.TextXAlignment = Enum.TextXAlignment.Left
	speedTitle.Text = "Tốc độ bay tùy chỉnh:"
	speedTitle.Parent = speedRow

	local speedBox = Instance.new("TextBox")
	speedBox.Position = UDim2.new(1, -116, 0, 4)
	speedBox.Size = UDim2.new(0, 46, 0, 24)
	speedBox.BackgroundColor3 = Color3.fromRGB(16, 26, 44)
	speedBox.BackgroundTransparency = 0.25
	speedBox.BorderSizePixel = 0
	speedBox.Font = Enum.Font.GothamBold
	speedBox.TextSize = 11.5
	speedBox.TextColor3 = Color3.fromRGB(145, 232, 255)
	speedBox.Text = tostring(Config.CustomSpeed)
	speedBox.ClearTextOnFocus = false
	speedBox.Parent = speedRow
	Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 7)

	local minusBtn = Instance.new("TextButton")
	minusBtn.Position = UDim2.new(1, -64, 0, 4)
	minusBtn.Size = UDim2.new(0, 26, 0, 24)
	minusBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	minusBtn.BackgroundTransparency = 0.78
	minusBtn.BorderSizePixel = 0
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.TextSize = 14
	minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minusBtn.Text = "-"
	minusBtn.Parent = speedRow
	Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 7)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Position = UDim2.new(1, -33, 0, 4)
	plusBtn.Size = UDim2.new(0, 26, 0, 24)
	plusBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	plusBtn.BackgroundTransparency = 0.78
	plusBtn.BorderSizePixel = 0
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.TextSize = 14
	plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	plusBtn.Text = "+"
	plusBtn.Parent = speedRow
	Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 7)

	local function applySpeed(val: number)
		local clamped = math.clamp(math.floor(val + 0.5), 12, 260)
		Config.CustomSpeed = clamped
		speedBox.Text = tostring(clamped)
		islandSubText.Text = string.format("Tốc độ: %d • Anti-Rubberband: %s", clamped, Config.AntiRubberband and "BẬT" or "TẮT")
	end

	speedBox.FocusLost:Connect(function()
		local n = tonumber(speedBox.Text)
		if n then
			applySpeed(n)
		else
			speedBox.Text = tostring(Config.CustomSpeed)
		end
	end)

	minusBtn.MouseButton1Click:Connect(function()
		applySpeed(Config.CustomSpeed - 8)
	end)

	plusBtn.MouseButton1Click:Connect(function()
		applySpeed(Config.CustomSpeed + 8)
	end)

	-- Các nút preset tốc độ nhanh
	local presets = {
		{ label = "Chậm 24", val = 24, x = 8 },
		{ label = "Chuẩn 48", val = 48, x = 88 },
		{ label = "Nhanh 95", val = 95, x = 168 },
	}
	for _, p in ipairs(presets) do
		local b = Instance.new("TextButton")
		b.Position = UDim2.new(0, p.x, 0, 34)
		b.Size = UDim2.new(0, 72, 0, 22)
		b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		b.BackgroundTransparency = 0.82
		b.BorderSizePixel = 0
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10.5
		b.TextColor3 = Color3.fromRGB(235, 248, 255)
		b.Text = p.label
		b.Parent = speedRow
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		b.MouseButton1Click:Connect(function()
			applySpeed(p.val)
		end)
	end

	addSwitch(40, "Anti giật ngược (Anti-Rubberband)", Config.AntiRubberband, function(v)
		Config.AntiRubberband = v
		applySpeed(Config.CustomSpeed)
	end)

	addSwitch(76, "Nhảy 2 lần tự bay (Space x2)", Config.DoubleJumpFly, function(v)
		Config.DoubleJumpFly = v
	end)

	addSwitch(112, "Áo choàng bay chi tiết (Cape)", Config.CapeEnabled, function(v)
		Config.CapeEnabled = v
		for _, seg in ipairs(Rig.CapeSegments) do
			seg.Part.Transparency = v and 0.08 or 1
		end
	end)

	addSwitch(148, "Hào quang & vệt sáng dài (Aura)", Config.AuraEnabled, function(v)
		Config.AuraEnabled = v
		if Rig.AuraHighlight then
			Rig.AuraHighlight.Enabled = v and State.Flying
		end
		for _, tr in ipairs(Rig.LongTrails) do
			if tr and tr.Parent then
				tr.Enabled = v and State.Flying
			end
		end
	end)

	addSwitch(184, "Lao xuống & sóng đáp (Dive/Land)", Config.DiveFX, function(v)
		Config.DiveFX = v
		Config.LandingFX = v
	end)

	addSwitch(220, "Bay lướt chậm (Slow Glide)", Config.SlowGlide, function(v)
		Config.SlowGlide = v
	end)

	addSwitch(256, "Âm thanh gió, lao & đáp (Sound)", Config.SoundFX, function(v)
		Config.SoundFX = v
		if not v then
			if Rig.WindSound then Rig.WindSound.Volume = 0 end
			if Rig.DiveSound then Rig.DiveSound.Volume = 0 end
		end
	end)

	-- Kéo thả mượt nút bật tắt
	local dragging = false
	local dragInput: InputObject? = nil
	local dragStart = Vector2.zero
	local startPos = toggleBtn.Position

	local function syncPanelPos()
		TweenService:Create(panel, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(
				toggleBtn.Position.X.Scale,
				toggleBtn.Position.X.Offset,
				toggleBtn.Position.Y.Scale,
				toggleBtn.Position.Y.Offset + toggleBtn.Size.Y.Offset + 10
			),
		}):Play()
	end

	toggleBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = toggleBtn.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	toggleBtn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	table.insert(GlobalConns, UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			toggleBtn.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			syncPanelPos()
		end
	end))

	local function setFlightEnabled(enabled: boolean)
		Config.Enabled = enabled
		toggleBtn.Text = enabled and "⚡ BAY: BẬT" or "⚡ BAY: TẮT"
		TweenService:Create(toggleBtn, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {
			BackgroundColor3 = enabled and Color3.fromRGB(30, 126, 188) or Color3.fromRGB(20, 31, 50),
		}):Play()

		if enabled then
			updateIslandVisual("SUPERMAN  •  ĐANG BAY", Color3.fromRGB(115, 255, 195))
		else
			updateIslandVisual("SUPERMAN  •  TẮT", Color3.fromRGB(120, 225, 255))
		end
	end

	toggleBtn.MouseButton1Click:Connect(function()
		setFlightEnabled(not Config.Enabled)
	end)

	islandBtn.MouseButton1Click:Connect(function()
		setFlightEnabled(not Config.Enabled)
	end)

	local function toggleMenuOpen()
		State.MenuOpen = not State.MenuOpen
		collapseBtn.Text = State.MenuOpen and "—" or "+"
		TweenService:Create(panel, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = State.MenuOpen and UDim2.new(0, 272, 0, fullHeight) or UDim2.new(0, 272, 0, 40),
		}):Play()
	end

	collapseBtn.MouseButton1Click:Connect(toggleMenuOpen)

	table.insert(GlobalConns, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.RightShift then
			toggleMenuOpen()
		end
	end))

	return {
		setFlightEnabled = setFlightEnabled,
		updateIslandVisual = updateIslandVisual,
	}
end

local UI = buildGlassUI()

-- ================= TƯ THẾ ĐỨNG THẲNG TRÊN KHÔNG, BAY NGANG & LAO XUỐNG =================
local function buildCharacterPoses(character: Model)
	table.clear(Rig.Motors)
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("Motor6D") then
			local name = desc.Name
			local hoverC0 = desc.C0
			local flyC0 = desc.C0
			local diveC0 = desc.C0

			if name == "Right Shoulder" or name == "RightShoulder" then
				-- Tay phải giơ thẳng về phía trước kiểu Superman
				hoverC0 = desc.C0 * CFrame.Angles(0, 0, math.rad(12))
				flyC0 = desc.C0 * CFrame.Angles(math.rad(165), 0, math.rad(-8))
				diveC0 = desc.C0 * CFrame.Angles(math.rad(175), 0, math.rad(-4))
			elseif name == "Left Shoulder" or name == "LeftShoulder" then
				-- Tay trái ép sát hông khi bay ngang, duỗi thẳng khi lao xuống
				hoverC0 = desc.C0 * CFrame.Angles(0, 0, math.rad(-12))
				flyC0 = desc.C0 * CFrame.Angles(math.rad(-14), 0, math.rad(10))
				diveC0 = desc.C0 * CFrame.Angles(math.rad(175), 0, math.rad(4))
			elseif name == "Neck" then
				-- Ngẩng đầu nhìn thẳng về phía trước khi nằm ngang
				hoverC0 = desc.C0 * CFrame.Angles(math.rad(-4), 0, 0)
				flyC0 = desc.C0 * CFrame.Angles(math.rad(-58), 0, 0)
				diveC0 = desc.C0 * CFrame.Angles(math.rad(-68), 0, 0)
			elseif name == "Waist" then
				hoverC0 = desc.C0 * CFrame.Angles(math.rad(4), 0, 0)
				flyC0 = desc.C0 * CFrame.Angles(math.rad(14), 0, 0)
				diveC0 = desc.C0 * CFrame.Angles(math.rad(20), 0, 0)
			elseif name == "Right Hip" or name == "RightHip" or name == "Left Hip" or name == "LeftHip" then
				hoverC0 = desc.C0 * CFrame.Angles(math.rad(-4), 0, 0)
				flyC0 = desc.C0 * CFrame.Angles(math.rad(-8), 0, 0)
				diveC0 = desc.C0 * CFrame.Angles(math.rad(-12), 0, 0)
			end

			table.insert(Rig.Motors, {
				Motor = desc,
				DefaultC0 = desc.C0,
				HoverC0 = hoverC0,
				FlyC0 = flyC0,
				DiveC0 = diveC0,
			})
		end
	end
end

-- ================= TẠO ÁO CHOÀNG CHI TIẾT & HÀO QUANG VỆT DÀI =================
local function buildDetailedCapeAndTrails(character: Model, rootPart: BasePart)
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or rootPart
	if not torso or not torso:IsA("BasePart") then
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "CapeFX_" .. State.Uid
	folder.Parent = character
	Rig.CapeFolder = folder

	local prevPart: BasePart = torso
	local segmentCount = 5
	for i = 1, segmentCount do
		local seg = Instance.new("Part")
		seg.Name = "CapeSeg_" .. tostring(i) .. "_" .. State.Uid
		seg.Size = Vector3.new(2.05 + i * 0.14, 0.72, 0.08)
		seg.Material = Enum.Material.SmoothPlastic
		seg.Color = if i == segmentCount then Color3.fromRGB(225, 185, 70) else Color3.fromRGB(185, 22, 34)
		seg.Transparency = Config.CapeEnabled and 0.08 or 1
		seg.CanCollide = false
		seg.CanQuery = false
		seg.CanTouch = false
		seg.Massless = true
		seg.Parent = folder

		local m = Instance.new("Motor6D")
		m.Name = "CapeMotor_" .. tostring(i)
		m.Part0 = prevPart
		m.Part1 = seg
		local offset = if i == 1
			then CFrame.new(0, torso.Size.Y * 0.42, torso.Size.Z * 0.5 + 0.08) * CFrame.Angles(math.rad(14), 0, 0)
			else CFrame.new(0, -0.68, 0.03) * CFrame.Angles(math.rad(5), 0, 0)
		m.C0 = offset
		m.Parent = prevPart

		table.insert(Rig.CapeSegments, {
			Part = seg,
			Motor = m,
			BaseC0 = offset,
			Phase = i * 0.75,
		})

		-- Vệt sáng dài ở mép cuối áo choàng
		if i == segmentCount then
			local c0 = Instance.new("Attachment", seg)
			c0.Position = Vector3.new(-seg.Size.X * 0.48, -0.3, 0)
			local c1 = Instance.new("Attachment", seg)
			c1.Position = Vector3.new(seg.Size.X * 0.48, -0.3, 0)

			local capeTrail = Instance.new("Trail")
			capeTrail.Attachment0 = c0
			capeTrail.Attachment1 = c1
			capeTrail.Lifetime = 1.05
			capeTrail.MinLength = 0.08
			capeTrail.LightEmission = 0.75
			capeTrail.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 75, 85)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 215, 110)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 215, 255)),
			})
			capeTrail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.7, 0.6),
				NumberSequenceKeypoint.new(1, 1),
			})
			capeTrail.Enabled = false
			capeTrail.Parent = seg

			table.insert(Rig.ExtraAtts, c0)
			table.insert(Rig.ExtraAtts, c1)
			table.insert(Rig.LongTrails, capeTrail)
		end

		prevPart = seg
	end

	-- Vệt sáng dài cho hai tay & hai chân
	local limbTargets = {
		"Left Arm", "Right Arm", "Left Leg", "Right Leg",
		"LeftHand", "RightHand", "LeftFoot", "RightFoot",
	}
	for _, limbName in ipairs(limbTargets) do
		local part = character:FindFirstChild(limbName)
		if part and part:IsA("BasePart") then
			local a0 = Instance.new("Attachment", part)
			a0.Position = Vector3.new(0, part.Size.Y * 0.3, 0)
			local a1 = Instance.new("Attachment", part)
			a1.Position = Vector3.new(0, -part.Size.Y * 0.3, 0)

			local tr = Instance.new("Trail")
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = 0.85
			tr.MinLength = 0.08
			tr.LightEmission = 0.8
			tr.Color = ColorSequence.new(Color3.fromRGB(165, 238, 255), Color3.fromRGB(95, 165, 255))
			tr.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			})
			tr.Enabled = false
			tr.Parent = part

			table.insert(Rig.ExtraAtts, a0)
			table.insert(Rig.ExtraAtts, a1)
			table.insert(Rig.LongTrails, tr)
		end
	end

	-- Hào quang Highlight viền kính phát sáng quanh toàn thân
	local hl = Instance.new("Highlight")
	hl.Name = "AuraHL_" .. State.Uid
	hl.Adornee = character
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.FillColor = Color3.fromRGB(115, 210, 255)
	hl.OutlineColor = Color3.fromRGB(220, 248, 255)
	hl.FillTransparency = 0.86
	hl.OutlineTransparency = 0.22
	hl.Enabled = false
	hl.Parent = character
	Rig.AuraHighlight = hl
end

-- ================= HIỆU ỨNG LAO XUỐNG & ĐÁP ĐẤT =================
local function spawnDiveShockRing(rootPart: BasePart, dir: Vector3)
	if not Config.DiveFX then
		return
	end
	local now = os.clock()
	if now - State.LastDiveRingTime < 0.16 then
		return
	end
	State.LastDiveRingTime = now

	local ring = Instance.new("Part")
	ring.Name = "DiveRing_" .. State.Uid
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Material = Enum.Material.Glass
	ring.Color = Color3.fromRGB(255, 225, 130)
	ring.Transparency = 0.28
	ring.Size = Vector3.new(0.16, 4.2, 4.2)
	ring.CFrame = CFrame.lookAt(rootPart.Position + dir * 1.4, rootPart.Position + dir * 3) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = workspace

	TweenService:Create(ring, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.05, 11.5, 11.5),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.38)
end

local function spawnLandingShockwave(rootPart: BasePart, impactSpeed: number)
	if Config.SoundFX and Rig.LandSound then
		Rig.LandSound.PlaybackSpeed = math.clamp(0.8 + impactSpeed / 130, 0.8, 1.3)
		Rig.LandSound.Volume = math.clamp(0.3 + impactSpeed / 85, 0.3, 0.9)
		Rig.LandSound:Play()
	end

	if not Config.LandingFX then
		return
	end
	local now = os.clock()
	if now - State.LastLandingTime < 0.25 then
		return
	end
	State.LastLandingTime = now

	local footPos = rootPart.Position - Vector3.new(0, rootPart.Size.Y * 0.5 + 1.8, 0)
	local scale = math.clamp(impactSpeed / 48, 0.75, 2.2)

	for layer = 1, 2 do
		local ring = Instance.new("Part")
		ring.Name = "LandWave_" .. tostring(layer) .. "_" .. State.Uid
		ring.Shape = Enum.PartType.Cylinder
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.Material = layer == 1 and Enum.Material.Glass or Enum.Material.Neon
		ring.Color = layer == 1 and Color3.fromRGB(155, 232, 255) or Color3.fromRGB(255, 235, 165)
		ring.Transparency = 0.22
		ring.Size = Vector3.new(0.2, 2.2 * layer, 2.2 * layer)
		ring.CFrame = CFrame.new(footPos + Vector3.new(0, 0.14 * layer, 0)) * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = workspace

		TweenService:Create(ring, TweenInfo.new(0.35 + layer * 0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.05, (11 + layer * 4.5) * scale, (11 + layer * 4.5) * scale),
			Transparency = 1,
		}):Play()
		Debris:AddItem(ring, 0.55)
	end

	local burstPart = Instance.new("Part")
	burstPart.Anchored = true
	burstPart.Transparency = 1
	burstPart.CanCollide = false
	burstPart.CanQuery = false
	burstPart.CanTouch = false
	burstPart.Size = Vector3.new(1, 1, 1)
	burstPart.CFrame = CFrame.new(footPos)
	burstPart.Parent = workspace

	local att = Instance.new("Attachment", burstPart)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromRGB(215, 245, 255), Color3.fromRGB(115, 190, 255))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.75 * scale),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.35, 0.75)
	emitter.Speed = NumberRange.new(9 * scale, 22 * scale)
	emitter.SpreadAngle = Vector2.new(75, 75)
	emitter.Drag = 6
	emitter.LightEmission = 0.72
	emitter.Parent = att
	emitter:Emit(math.floor(20 * scale))

	Debris:AddItem(burstPart, 1.0)
end

-- ================= THIẾT LẬP NHÂN VẬT =================
local function setupCharacter(character: Model)
	clearCharacterRig()

	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local rootPart = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid or not rootPart then
		return
	end

	Rig.Character = character
	Rig.Humanoid = humanoid
	Rig.RootPart = rootPart

	buildCharacterPoses(character)
	buildDetailedCapeAndTrails(character, rootPart)

	local att = Instance.new("Attachment")
	att.Name = "RootAtt_" .. State.Uid
	att.Parent = rootPart
	Rig.RootAtt = att

	-- Dùng BodyVelocity + BodyGyro (tương thích cực cao trên executor & hầu hết game)
	local bv = Instance.new("BodyVelocity")
	bv.Name = "BV_" .. State.Uid
	bv.MaxForce = Vector3.zero
	bv.P = 4500
	bv.Velocity = Vector3.zero
	bv.Parent = rootPart
	Rig.BodyVel = bv

	local bg = Instance.new("BodyGyro")
	bg.Name = "BG_" .. State.Uid
	bg.MaxTorque = Vector3.zero
	bg.P = 9000
	bg.D = 450
	bg.CFrame = rootPart.CFrame
	bg.Parent = rootPart
	Rig.BodyGyro = bg

	-- Hạt gió dài khi bay & hạt lửa/khí nén khi lao xuống
	local airEmitter = Instance.new("ParticleEmitter")
	airEmitter.Color = ColorSequence.new(Color3.fromRGB(220, 248, 255), Color3.fromRGB(115, 195, 255))
	airEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.28),
		NumberSequenceKeypoint.new(1, 0),
	})
	airEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.18),
		NumberSequenceKeypoint.new(1, 1),
	})
	airEmitter.Lifetime = NumberRange.new(0.45, 0.95)
	airEmitter.Rate = 42
	airEmitter.Speed = NumberRange.new(4, 10)
	airEmitter.SpreadAngle = Vector2.new(180, 180)
	airEmitter.LightEmission = 0.72
	airEmitter.Enabled = false
	airEmitter.Parent = att
	Rig.AirEmitter = airEmitter

	local diveEmitter = Instance.new("ParticleEmitter")
	diveEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 240, 165), Color3.fromRGB(255, 135, 75))
	diveEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	diveEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	diveEmitter.Lifetime = NumberRange.new(0.35, 0.75)
	diveEmitter.Rate = 55
	diveEmitter.Speed = NumberRange.new(6, 14)
	diveEmitter.SpreadAngle = Vector2.new(35, 35)
	diveEmitter.LightEmission = 0.85
	diveEmitter.Enabled = false
	diveEmitter.Parent = att
	Rig.DiveEmitter = diveEmitter

	local windSound = Instance.new("Sound")
	windSound.SoundId = "rbxassetid://12222200"
	windSound.Looped = true
	windSound.Volume = 0
	windSound.Parent = rootPart
	windSound:Play()
	Rig.WindSound = windSound

	local diveSound = Instance.new("Sound")
	diveSound.SoundId = "rbxassetid://12222030"
	diveSound.Looped = true
	diveSound.Volume = 0
	diveSound.PlaybackSpeed = 1.35
	diveSound.Parent = rootPart
	diveSound:Play()
	Rig.DiveSound = diveSound

	local landSound = Instance.new("Sound")
	landSound.SoundId = "rbxassetid://12222084"
	landSound.Looped = false
	landSound.Volume = 0.7
	landSound.Parent = rootPart
	Rig.LandSound = landSound

	-- Nhảy 2 lần nhanh (hỗ trợ cả bàn phím Space & nút Jump trên điện thoại)
	table.insert(Rig.Conns, humanoid.Jumping:Connect(function(active)
		if not active or not Config.DoubleJumpFly then
			return
		end
		local now = os.clock()
		if now - State.LastJumpTap <= 0.34 then
			State.LastJumpTap = 0
			UI.setFlightEnabled(not Config.Enabled)
		else
			State.LastJumpTap = now
		end
	end))

	table.insert(Rig.Conns, humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping then
			State.WasAirborne = true
		elseif newState == Enum.HumanoidStateType.Landed then
			if State.WasAirborne and rootPart then
				local fallSpeed = math.max(State.PeakFallSpeed, math.abs(rootPart.AssemblyLinearVelocity.Y))
				if fallSpeed > 12 then
					spawnLandingShockwave(rootPart, fallSpeed)
				end
			end
			State.WasAirborne = false
			State.PeakFallSpeed = 0
		end
	end))

	table.insert(Rig.Conns, humanoid.Died:Connect(function()
		State.Flying = false
		if bv then bv.MaxForce = Vector3.zero end
		if bg then bg.MaxTorque = Vector3.zero end
	end))
end

-- ================= VÒNG LẶP BAY CHÍNH =================
table.insert(GlobalConns, UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		State.Boosting = true
	end
end))

table.insert(GlobalConns, UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		State.Boosting = false
	end
end))

table.insert(GlobalConns, RunService.RenderStepped:Connect(function(dt)
	local rootPart = Rig.RootPart
	local humanoid = Rig.Humanoid
	local bv = Rig.BodyVel
	local bg = Rig.BodyGyro
	if not rootPart or not humanoid or not bv or not bg then
		return
	end

	if rootPart.AssemblyLinearVelocity.Y < 0 then
		State.PeakFallSpeed = math.max(State.PeakFallSpeed, math.abs(rootPart.AssemblyLinearVelocity.Y))
	end

	local shouldFly = Config.Enabled and humanoid.Health > 0
	if shouldFly ~= State.Flying then
		State.Flying = shouldFly
		if shouldFly then
			-- Nhấc nhẹ khỏi mặt đất để không bị ma sát sàn giữ lại
			rootPart.AssemblyLinearVelocity = Vector3.new(rootPart.AssemblyLinearVelocity.X, 16, rootPart.AssemblyLinearVelocity.Z)
			bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
			bg.CFrame = rootPart.CFrame
			humanoid.PlatformStand = false
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		else
			bv.MaxForce = Vector3.zero
			bv.Velocity = Vector3.zero
			bg.MaxTorque = Vector3.zero
			for _, m in ipairs(Rig.Motors) do
				if m.Motor and m.Motor.Parent then
					m.Motor.C0 = m.DefaultC0
				end
			end
		end

		if Rig.AuraHighlight then
			Rig.AuraHighlight.Enabled = shouldFly and Config.AuraEnabled
		end
		if Rig.AirEmitter then
			Rig.AirEmitter.Enabled = shouldFly and Config.AuraEnabled
		end
		for _, tr in ipairs(Rig.LongTrails) do
			if tr and tr.Parent then
				tr.Enabled = shouldFly and Config.AuraEnabled
			end
		end
	end

	if not State.Flying then
		if Rig.WindSound then Rig.WindSound.Volume *= math.clamp(1 - dt * 10, 0, 1) end
		if Rig.DiveSound then Rig.DiveSound.Volume *= math.clamp(1 - dt * 10, 0, 1) end
		return
	end

	-- Giữ trạng thái Freefall nhẹ nhàng thay vì Physics để tránh anti-cheat kéo giật về
	if humanoid:GetState() == Enum.HumanoidStateType.Landed or humanoid:GetState() == Enum.HumanoidStateType.Running then
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end

	-- Hướng di chuyển từ bàn phím (WASD/Space/Ctrl) + hỗ trợ cần điều khiển điện thoại (MoveDirection)
	local camCF = camera.CFrame
	local moveDir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		moveDir += camCF.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		moveDir -= camCF.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		moveDir -= camCF.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		moveDir += camCF.RightVector
	end
	if moveDir.Magnitude < 0.05 and humanoid.MoveDirection.Magnitude > 0.05 then
		local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
		local forwardAmt = flatLook.Magnitude > 0.01 and flatLook.Unit:Dot(humanoid.MoveDirection) or 0
		moveDir = humanoid.MoveDirection + Vector3.new(0, camCF.LookVector.Y * forwardAmt, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		moveDir += Vector3.new(0, 0.85, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
		moveDir -= Vector3.new(0, 0.85, 0)
	end

	if moveDir.Magnitude > 0.001 then
		moveDir = moveDir.Unit
	end

	local isMoving = moveDir.Magnitude > 0.05
	local isDiving = isMoving and moveDir.Y < -0.58 and Config.DiveFX

	local speed = Config.CustomSpeed
	if Config.SlowGlide then
		speed *= 0.55
	end
	if State.Boosting and isMoving then
		speed *= Config.BoostMultiplier
	end
	if isDiving then
		speed *= 1.25
	end
	if Config.AntiRubberband then
		speed = math.min(speed, Config.SafeStepCap)
	end

	local tClock = os.clock()
	local desiredVel: Vector3
	if isMoving then
		desiredVel = moveDir * speed
	else
		-- Đứng yên lơ lửng trên không trung với nhịp thở nhẹ
		desiredVel = Vector3.new(0, math.sin(tClock * 2.8) * 1.4, 0)
	end

	local accel = Config.AntiRubberband and math.clamp(dt * 6.2, 0, 1) or math.clamp(dt * 11, 0, 1)
	bv.Velocity = bv.Velocity:Lerp(desiredVel, accel)

	-- 3 DÁNG BAY ĐỒNG BỘ MẠNG (NGƯỜI KHÁC CŨNG NHÌN THẤY):
	-- 1. Đứng yên trên không: Dáng đứng thẳng oai vệ hướng theo camera
	-- 2. Bay di chuyển: Nằm ngang người thẳng tắp kiểu Superman + nghiêng cánh khi rẽ
	-- 3. Lao xuống: Chúi thẳng đầu tốc độ cao
	local lookDir = isMoving and moveDir or Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
	if lookDir.Magnitude < 0.01 then
		lookDir = rootPart.CFrame.LookVector
	end

	local pitch = 0
	local bank = 0
	if isDiving then
		pitch = math.rad(-92)
		bank = math.sin(tClock * 12) * 0.05
	elseif isMoving then
		pitch = math.rad(-88)
		bank = math.clamp(-camCF.RightVector:Dot(moveDir) * 0.35, -0.45, 0.45)
	else
		-- Dáng đứng thẳng trên không trung khi đứng yên
		pitch = math.rad(-3 + math.sin(tClock * 2.8) * 2)
		bank = 0
	end

	local targetCF = CFrame.lookAt(rootPart.Position, rootPart.Position + lookDir) * CFrame.Angles(pitch, 0, bank)
	bg.CFrame = bg.CFrame:Lerp(targetCF, math.clamp(dt * 10, 0, 1))

	-- Cập nhật khớp tay/cổ/lưng cho từng tư thế
	for _, m in ipairs(Rig.Motors) do
		if m.Motor and m.Motor.Parent then
			local goal = if isDiving then m.DiveC0 elseif isMoving then m.FlyC0 else m.HoverC0
			m.Motor.C0 = m.Motor.C0:Lerp(goal, math.clamp(dt * 10, 0, 1))
		end
	end

	-- Hiệu ứng áo choàng phấp phới chi tiết theo tốc độ bay
	local velMag = bv.Velocity.Magnitude
	local flutterFreq = 5 + velMag * 0.16
	local flutterAmp = math.clamp(0.06 + velMag * 0.004, 0.06, 0.24)
	local liftAngle = if isMoving then math.rad(16) else math.rad(4)
	for idx, seg in ipairs(Rig.CapeSegments) do
		if seg.Motor and seg.Motor.Parent then
			local wave = math.sin(tClock * flutterFreq - seg.Phase) * flutterAmp * (idx * 0.45)
			local segLift = if idx == 1 then liftAngle else liftAngle * 0.22
			seg.Motor.C0 = seg.BaseC0 * CFrame.Angles(segLift + wave, wave * 0.35, 0)
		end
	end

	-- Hiệu ứng lao xuống riêng & cập nhật Glass Island
	if Rig.DiveEmitter then
		Rig.DiveEmitter.Enabled = isDiving
	end
	if isDiving then
		spawnDiveShockRing(rootPart, moveDir)
	end

	local nextPose = if isDiving then "DIVE" elseif isMoving then "CRUISE" else "IDLE"
	if nextPose ~= State.PoseMode then
		State.PoseMode = nextPose
		if nextPose == "DIVE" then
			UI.updateIslandVisual("SUPERMAN  •  LAO XUỐNG", Color3.fromRGB(255, 215, 115))
		elseif nextPose == "CRUISE" then
			UI.updateIslandVisual("SUPERMAN  •  BAY NGANG", Color3.fromRGB(115, 255, 195))
		else
			UI.updateIslandVisual("SUPERMAN  •  ĐỨNG TRÊN KHÔNG", Color3.fromRGB(145, 225, 255))
		end
	end

	-- Âm thanh gió bay & âm thanh rít khi lao xuống
	if Rig.WindSound then
		if Config.SoundFX then
			local vTarget = if isMoving then math.clamp(0.14 + (velMag / 90) * 0.45, 0.14, 0.6) else 0.04
			Rig.WindSound.Volume += (vTarget - Rig.WindSound.Volume) * math.clamp(dt * 8, 0, 1)
			Rig.WindSound.PlaybackSpeed = math.clamp(0.78 + velMag / 85, 0.78, 1.55)
		else
			Rig.WindSound.Volume = 0
		end
	end

	if Rig.DiveSound then
		if Config.SoundFX and isDiving then
			Rig.DiveSound.Volume += (0.42 - Rig.DiveSound.Volume) * math.clamp(dt * 10, 0, 1)
		else
			Rig.DiveSound.Volume *= math.clamp(1 - dt * 10, 0, 1)
		end
	end
end))

if player.Character then
	setupCharacter(player.Character)
end
table.insert(GlobalConns, player.CharacterAdded:Connect(setupCharacter))
