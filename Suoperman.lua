--!strict
-- Superman Liquid Glass Flight + Dynamic Island + Slow-Glide / Impact FX

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ================= CẤU HÌNH MẶC ĐỊNH =================
local Config = {
	Enabled = false,
	SlowGlide = true,        -- Hiệu ứng bay chậm chạp / lướt trọng lực ngầu
	BaseSpeed = 72,          -- Tốc độ bay chuẩn
	SlowSpeed = 34,          -- Tốc độ khi bật chế độ chậm chạp / lướt
	BoostMultiplier = 1.65,  -- Giữ Shift để tăng tốc
	TurnResponsiveness = 14, -- Độ mượt khi bẻ lái tư thế Superman
	AirFX = true,            -- Hiệu ứng vệt gió / hạt năng lượng trên không
	LandingFX = true,        -- Hiệu ứng sóng xung kích & bụi khi chạm đất
}

-- ================= TRẠNG THÁI RUNTIME =================
local State = {
	Flying = false,
	Boosting = false,
	WasAirborne = false,
	PeakFallSpeed = 0,
	LastLandingTime = 0,
	MenuOpen = true,
	Uid = tostring(math.random(100000, 999999)),
}

local RigRefs = {
	Character = nil :: Model?,
	Humanoid = nil :: Humanoid?,
	RootPart = nil :: BasePart?,
	Attachment = nil :: Attachment?,
	LinearVel = nil :: LinearVelocity?,
	AlignOri = nil :: AlignOrientation?,
	FlightTrack = nil :: AnimationTrack?,
	LandingTrack = nil :: AnimationTrack?,
	Trail0 = nil :: Attachment?,
	Trail1 = nil :: Attachment?,
	Trail = nil :: Trail?,
	AirEmitter = nil :: ParticleEmitter?,
	Connections = {} :: { RBXScriptConnection },
}

-- ================= TẠO UI LIQUID GLASS + DYNAMIC ISLAND =================
local function createGlassUI()
	local oldGui = player:FindFirstChildOfClass("PlayerGui") and player.PlayerGui:FindFirstChild("LiquidFlightGui")
	if oldGui then
		oldGui:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LiquidFlightGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local function addGlassStyle(frame: GuiObject, cornerRadius: number, strokeAlpha: number, gradAlpha1: number, gradAlpha2: number)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, cornerRadius)
		corner.Parent = frame

		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.2
		stroke.Color = Color3.fromRGB(255, 255, 255)
		stroke.Transparency = strokeAlpha
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = frame

		local grad = Instance.new("UIGradient")
		grad.Rotation = 135
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 225, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 175, 255)),
		})
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, gradAlpha1),
			NumberSequenceKeypoint.new(0.5, gradAlpha2),
			NumberSequenceKeypoint.new(1, gradAlpha1 + 0.08),
		})
		grad.Parent = frame
	end

	-- ---- 1. DYNAMIC ISLAND (Đỉnh màn hình) ----
	local island = Instance.new("Frame")
	island.Name = "DynamicIsland"
	island.AnchorPoint = Vector2.new(0.5, 0)
	island.Position = UDim2.new(0.5, 0, 0, 14)
	island.Size = UDim2.new(0, 236, 0, 38)
	island.BackgroundColor3 = Color3.fromRGB(16, 22, 34)
	island.BackgroundTransparency = 0.28
	island.BorderSizePixel = 0
	island.Parent = screenGui
	addGlassStyle(island, 19, 0.45, 0.72, 0.88)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 10, 0, 10)
	dot.Position = UDim2.new(0, 14, 0.5, -5)
	dot.BackgroundColor3 = Color3.fromRGB(120, 220, 255)
	dot.BorderSizePixel = 0
	dot.Parent = island
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot

	local islandTitle = Instance.new("TextLabel")
	islandTitle.BackgroundTransparency = 1
	islandTitle.Position = UDim2.new(0, 32, 0, 0)
	islandTitle.Size = UDim2.new(1, -44, 1, 0)
	islandTitle.Font = Enum.Font.GothamBold
	islandTitle.TextSize = 12.5
	islandTitle.TextColor3 = Color3.fromRGB(245, 250, 255)
	islandTitle.TextXAlignment = Enum.TextXAlignment.Left
	islandTitle.Text = "GLASS FLIGHT  •  STANDBY"
	islandTitle.Parent = island

	local function pulseIsland(text: string, targetWidth: number, accentColor: Color3)
		islandTitle.Text = text
		dot.BackgroundColor3 = accentColor
		TweenService:Create(island, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetWidth, 0, 38),
		}):Play()
	end

	-- ---- 2. NÚT BẬT / TẮT KÉO THẢ MƯỢT MÀ ----
	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = "GlassToggleBtn"
	toggleBtn.Position = UDim2.new(0, 22, 0.55, 0)
	toggleBtn.Size = UDim2.new(0, 138, 0, 44)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 52)
	toggleBtn.BackgroundTransparency = 0.25
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 13
	toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleBtn.Text = "⚡ BAY: TẮT"
	toggleBtn.AutoButtonColor = false
	toggleBtn.Parent = screenGui
	addGlassStyle(toggleBtn, 22, 0.35, 0.65, 0.85)

	-- ---- 3. BẢNG ĐIỀU KHIỂN LIQUID GLASS ----
	local panel = Instance.new("Frame")
	panel.Name = "GlassPanel"
	panel.Position = UDim2.new(0, 22, 0.55, 54)
	panel.Size = UDim2.new(0, 248, 0, 214)
	panel.BackgroundColor3 = Color3.fromRGB(18, 26, 42)
	panel.BackgroundTransparency = 0.24
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.Parent = screenGui
	addGlassStyle(panel, 20, 0.38, 0.62, 0.86)

	local header = Instance.new("TextLabel")
	header.BackgroundTransparency = 1
	header.Position = UDim2.new(0, 14, 0, 10)
	header.Size = UDim2.new(1, -64, 0, 22)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 13
	header.TextColor3 = Color3.fromRGB(235, 246, 255)
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Text = "SUPERMAN GLASS MENU"
	header.Parent = panel

	local collapseBtn = Instance.new("TextButton")
	collapseBtn.Position = UDim2.new(1, -40, 0, 9)
	collapseBtn.Size = UDim2.new(0, 28, 0, 24)
	collapseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	collapseBtn.BackgroundTransparency = 0.82
	collapseBtn.BorderSizePixel = 0
	collapseBtn.Font = Enum.Font.GothamBold
	collapseBtn.TextSize = 14
	collapseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	collapseBtn.Text = "—"
	collapseBtn.Parent = panel
	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 8)
	cCorner.Parent = collapseBtn

	local function makeSwitchRow(yPos: number, labelText: string, initial: boolean, onToggle: (boolean) -> ())
		local row = Instance.new("Frame")
		row.Position = UDim2.new(0, 12, 0, yPos)
		row.Size = UDim2.new(1, -24, 0, 36)
		row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		row.BackgroundTransparency = 0.88
		row.BorderSizePixel = 0
		row.Parent = panel
		addGlassStyle(row, 12, 0.65, 0.82, 0.92)

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.new(0, 10, 0, 0)
		lbl.Size = UDim2.new(1, -66, 1, 0)
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 12
		lbl.TextColor3 = Color3.fromRGB(240, 248, 255)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = labelText
		lbl.Parent = row

		local pill = Instance.new("TextButton")
		pill.Position = UDim2.new(1, -52, 0.5, -11)
		pill.Size = UDim2.new(0, 42, 0, 22)
		pill.BackgroundColor3 = initial and Color3.fromRGB(95, 205, 255) or Color3.fromRGB(65, 78, 100)
		pill.BackgroundTransparency = 0.2
		pill.BorderSizePixel = 0
		pill.Font = Enum.Font.GothamBold
		pill.TextSize = 10
		pill.TextColor3 = Color3.fromRGB(255, 255, 255)
		pill.Text = initial and "ON" or "OFF"
		pill.Parent = row
		local pCorner = Instance.new("UICorner")
		pCorner.CornerRadius = UDim.new(1, 0)
		pCorner.Parent = pill

		local active = initial
		pill.MouseButton1Click:Connect(function()
			active = not active
			pill.Text = active and "ON" or "OFF"
			TweenService:Create(pill, TweenInfo.new(0.2), {
				BackgroundColor3 = active and Color3.fromRGB(95, 205, 255) or Color3.fromRGB(65, 78, 100),
			}):Play()
			onToggle(active)
		end)
	end

	-- Nút điều chỉnh tốc độ nhanh
	local speedBar = Instance.new("Frame")
	speedBar.Position = UDim2.new(0, 12, 0, 162)
	speedBar.Size = UDim2.new(1, -24, 0, 38)
	speedBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	speedBar.BackgroundTransparency = 0.88
	speedBar.BorderSizePixel = 0
	speedBar.Parent = panel
	addGlassStyle(speedBar, 12, 0.65, 0.82, 0.92)

	local speedLabel = Instance.new("TextLabel")
	speedLabel.BackgroundTransparency = 1
	speedLabel.Position = UDim2.new(0, 10, 0, 0)
	speedLabel.Size = UDim2.new(0.58, 0, 1, 0)
	speedLabel.Font = Enum.Font.GothamMedium
	speedLabel.TextSize = 11.5
	speedLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
	speedLabel.TextXAlignment = Enum.TextXAlignment.Left
	speedLabel.Text = "Tốc độ: " .. tostring(Config.BaseSpeed)
	speedLabel.Parent = speedBar

	local minusBtn = Instance.new("TextButton")
	minusBtn.Position = UDim2.new(1, -64, 0.5, -12)
	minusBtn.Size = UDim2.new(0, 26, 0, 24)
	minusBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	minusBtn.BackgroundTransparency = 0.78
	minusBtn.BorderSizePixel = 0
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.TextSize = 14
	minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minusBtn.Text = "-"
	minusBtn.Parent = speedBar
	Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 7)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Position = UDim2.new(1, -33, 0.5, -12)
	plusBtn.Size = UDim2.new(0, 26, 0, 24)
	plusBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	plusBtn.BackgroundTransparency = 0.78
	plusBtn.BorderSizePixel = 0
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.TextSize = 14
	plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	plusBtn.Text = "+"
	plusBtn.Parent = speedBar
	Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 7)

	local function refreshSpeedText()
		speedLabel.Text = string.format("Tốc độ: %d%s", Config.BaseSpeed, Config.SlowGlide and " (Slow)" or "")
	end

	minusBtn.MouseButton1Click:Connect(function()
		Config.BaseSpeed = math.max(24, Config.BaseSpeed - 12)
		refreshSpeedText()
	end)

	plusBtn.MouseButton1Click:Connect(function()
		Config.BaseSpeed = math.min(180, Config.BaseSpeed + 12)
		refreshSpeedText()
	end)

	makeSwitchRow(44, "Bay chậm chạp (Slow Glide)", Config.SlowGlide, function(val)
		Config.SlowGlide = val
		refreshSpeedText()
		pulseIsland(val and "SLOW GLIDE  •  NGẦU" or "STANDARD FLIGHT", 244, Color3.fromRGB(130, 235, 255))
	end)

	makeSwitchRow(84, "Hiệu ứng trên không (Air FX)", Config.AirFX, function(val)
		Config.AirFX = val
		if RigRefs.Trail then
			RigRefs.Trail.Enabled = val and State.Flying
		end
		if RigRefs.AirEmitter then
			RigRefs.AirEmitter.Enabled = val and State.Flying
		end
	end)

	makeSwitchRow(124, "Chạm đất (Landing Shock)", Config.LandingFX, function(val)
		Config.LandingFX = val
	end)

	-- Kéo thả mượt mà cho nút bật tắt
	local dragging = false
	local dragInput: InputObject? = nil
	local dragStart = Vector2.zero
	local startPos = toggleBtn.Position

	local function syncPanelPosition()
		panel.Position = UDim2.new(
			toggleBtn.Position.X.Scale,
			toggleBtn.Position.X.Offset,
			toggleBtn.Position.Y.Scale,
			toggleBtn.Position.Y.Offset + toggleBtn.Size.Y.Offset + 10
		)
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

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			toggleBtn.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			syncPanelPosition()
		end
	end)

	local function setFlightEnabled(enabled: boolean)
		Config.Enabled = enabled
		State.Flying = enabled and (RigRefs.RootPart ~= nil)
		toggleBtn.Text = enabled and "⚡ BAY: BẬT" or "⚡ BAY: TẮT"
		TweenService:Create(toggleBtn, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
			BackgroundColor3 = enabled and Color3.fromRGB(32, 118, 175) or Color3.fromRGB(24, 34, 52),
		}):Play()

		if enabled then
			pulseIsland(Config.SlowGlide and "SUPERMAN  •  SLOW GLIDE" or "SUPERMAN  •  ACTIVE", 252, Color3.fromRGB(115, 255, 195))
		else
			pulseIsland("GLASS FLIGHT  •  STANDBY", 236, Color3.fromRGB(120, 220, 255))
		end
	end

	toggleBtn.MouseButton1Click:Connect(function()
		setFlightEnabled(not Config.Enabled)
	end)

	local function setMenuVisible(open: boolean)
		State.MenuOpen = open
		collapseBtn.Text = open and "—" or "+"
		TweenService:Create(panel, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = open and UDim2.new(0, 248, 0, 214) or UDim2.new(0, 248, 0, 40),
		}):Play()
	end

	collapseBtn.MouseButton1Click:Connect(function()
		setMenuVisible(not State.MenuOpen)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.RightShift then
			setMenuVisible(not State.MenuOpen)
		end
	end)

	return {
		pulseIsland = pulseIsland,
		setFlightEnabled = setFlightEnabled,
	}
end

local UI = createGlassUI()

-- ================= HIỆU ỨNG TRÊN KHÔNG & CHẠM ĐẤT =================
local function clearCharacterRig()
	for _, conn in ipairs(RigRefs.Connections) do
		conn:Disconnect()
	end
	table.clear(RigRefs.Connections)

	for _, inst in ipairs({
		RigRefs.LinearVel,
		RigRefs.AlignOri,
		RigRefs.Attachment,
		RigRefs.Trail0,
		RigRefs.Trail1,
		RigRefs.Trail,
		RigRefs.AirEmitter,
	}) do
		if inst and inst.Parent then
			inst:Destroy()
		end
	end

	RigRefs.LinearVel = nil
	RigRefs.AlignOri = nil
	RigRefs.Attachment = nil
	RigRefs.Trail0 = nil
	RigRefs.Trail1 = nil
	RigRefs.Trail = nil
	RigRefs.AirEmitter = nil
	RigRefs.FlightTrack = nil
	RigRefs.LandingTrack = nil
	RigRefs.RootPart = nil
	RigRefs.Humanoid = nil
	RigRefs.Character = nil
	State.Flying = false
end

local function loadSupermanAnimations(humanoid: Humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)

	-- Animation tư thế bay lướt / siêu nhân (tương thích R6 & R15 cơ bản)
	local flightAnim = Instance.new("Animation")
	flightAnim.AnimationId = "rbxassetid://507766666" -- Fallback chuẩn nếu map chặn ID ngoài
	pcall(function()
		RigRefs.FlightTrack = animator:LoadAnimation(flightAnim)
		if RigRefs.FlightTrack then
			RigRefs.FlightTrack.Priority = Enum.AnimationPriority.Action
			RigRefs.FlightTrack.Looped = true
		end
	end)

	local landAnim = Instance.new("Animation")
	landAnim.AnimationId = "rbxassetid://507765000"
	pcall(function()
		RigRefs.LandingTrack = animator:LoadAnimation(landAnim)
		if RigRefs.LandingTrack then
			RigRefs.LandingTrack.Priority = Enum.AnimationPriority.Action4
			RigRefs.LandingTrack.Looped = false
		end
	end)
end

local function spawnLandingEffect(rootPart: BasePart, impactStrength: number)
	if not Config.LandingFX then
		return
	end
	local now = os.clock()
	if now - State.LastLandingTime < 0.25 then
		return
	end
	State.LastLandingTime = now

	local footPos = rootPart.Position - Vector3.new(0, rootPart.Size.Y * 0.5 + 1.8, 0)
	local scale = math.clamp(impactStrength / 45, 0.65, 2.2)

	-- Vòng sóng kính/năng lượng nở ra trên mặt đất
	local ring = Instance.new("Part")
	ring.Name = "FX_Ring_" .. State.Uid
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Material = Enum.Material.Glass
	ring.Color = Color3.fromRGB(145, 225, 255)
	ring.Transparency = 0.25
	ring.Size = Vector3.new(0.25, 2.2, 2.2)
	ring.CFrame = CFrame.new(footPos + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = workspace

	TweenService:Create(ring, TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.08, 12 * scale, 12 * scale),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.4)

	-- Hạt bụi / năng lượng chạm đất
	local burstPart = Instance.new("Part")
	burstPart.Name = "FX_Burst_" .. State.Uid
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
	emitter.Color = ColorSequence.new(Color3.fromRGB(200, 240, 255), Color3.fromRGB(110, 185, 255))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.65 * scale),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.25, 0.5)
	emitter.Speed = NumberRange.new(8 * scale, 22 * scale)
	emitter.SpreadAngle = Vector2.new(65, 65)
	emitter.Drag = 6
	emitter.LightEmission = 0.65
	emitter.Parent = att
	emitter:Emit(math.floor(14 * scale))

	Debris:AddItem(burstPart, 0.8)
end

local function setupCharacter(character: Model)
	clearCharacterRig()

	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local rootPart = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoid or not rootPart then
		return
	end

	RigRefs.Character = character
	RigRefs.Humanoid = humanoid
	RigRefs.RootPart = rootPart

	local att = Instance.new("Attachment")
	att.Name = "Att_" .. State.Uid
	att.Parent = rootPart
	RigRefs.Attachment = att

	local lv = Instance.new("LinearVelocity")
	lv.Name = "LV_" .. State.Uid
	lv.Attachment0 = att
	lv.MaxForce = 55000
	lv.VectorVelocity = Vector3.zero
	lv.Enabled = false
	lv.Parent = rootPart
	RigRefs.LinearVel = lv

	local ao = Instance.new("AlignOrientation")
	ao.Name = "AO_" .. State.Uid
	ao.Attachment0 = att
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Responsiveness = Config.TurnResponsiveness
	ao.MaxTorque = 45000
	ao.Enabled = false
	ao.Parent = rootPart
	RigRefs.AlignOri = ao

	-- Vệt sáng / vệt gió trên không
	local t0 = Instance.new("Attachment", rootPart)
	t0.Position = Vector3.new(0, 1.3, 0.35)
	local t1 = Instance.new("Attachment", rootPart)
	t1.Position = Vector3.new(0, -1.4, 0.35)

	local trail = Instance.new("Trail")
	trail.Attachment0 = t0
	trail.Attachment1 = t1
	trail.Lifetime = 0.32
	trail.MinLength = 0.15
	trail.LightEmission = 0.7
	trail.Color = ColorSequence.new(Color3.fromRGB(165, 235, 255), Color3.fromRGB(95, 165, 255))
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Enabled = false
	trail.Parent = rootPart

	local airEmitter = Instance.new("ParticleEmitter")
	airEmitter.Color = ColorSequence.new(Color3.fromRGB(220, 248, 255), Color3.fromRGB(120, 195, 255))
	airEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 0),
	})
	airEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	airEmitter.Lifetime = NumberRange.new(0.2, 0.42)
	airEmitter.Rate = 36
	airEmitter.Speed = NumberRange.new(4, 10)
	airEmitter.SpreadAngle = Vector2.new(180, 180)
	airEmitter.LightEmission = 0.65
	airEmitter.Enabled = false
	airEmitter.Parent = att

	RigRefs.Trail0 = t0
	RigRefs.Trail1 = t1
	RigRefs.Trail = trail
	RigRefs.AirEmitter = airEmitter

	loadSupermanAnimations(humanoid)

	-- Theo dõi chạm đất để phát hiệu ứng & animation đáp
	local stateConn = humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping then
			State.WasAirborne = true
		elseif newState == Enum.HumanoidStateType.Landed then
			if State.WasAirborne and rootPart then
				local fallSpeed = math.max(State.PeakFallSpeed, math.abs(rootPart.AssemblyLinearVelocity.Y))
				if fallSpeed > 14 then
					spawnLandingEffect(rootPart, fallSpeed)
					if RigRefs.LandingTrack then
						pcall(function()
							RigRefs.LandingTrack:Play(0.08, 1, 1.15)
						end)
					end
				end
			end
			State.WasAirborne = false
			State.PeakFallSpeed = 0
		end
	end)

	local diedConn = humanoid.Died:Connect(function()
		State.Flying = false
		if lv then lv.Enabled = false end
		if ao then ao.Enabled = false end
	end)

	table.insert(RigRefs.Connections, stateConn)
	table.insert(RigRefs.Connections, diedConn)
end

-- ================= VÒNG LẶP BAY SUPERMAN & SLOW GLIDE =================
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		State.Boosting = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		State.Boosting = false
	end
end)

RunService.RenderStepped:Connect(function(dt)
	local rootPart = RigRefs.RootPart
	local humanoid = RigRefs.Humanoid
	local lv = RigRefs.LinearVel
	local ao = RigRefs.AlignOri
	if not rootPart or not humanoid or not lv or not ao then
		return
	end

	-- Ghi nhận tốc độ rơi tối đa khi đang trên không
	if rootPart.AssemblyLinearVelocity.Y < 0 then
		State.PeakFallSpeed = math.max(State.PeakFallSpeed, math.abs(rootPart.AssemblyLinearVelocity.Y))
	end

	local shouldFly = Config.Enabled and humanoid.Health > 0
	if shouldFly ~= State.Flying then
		State.Flying = shouldFly
		lv.Enabled = shouldFly
		ao.Enabled = shouldFly

		if RigRefs.Trail then
			RigRefs.Trail.Enabled = shouldFly and Config.AirFX
		end
		if RigRefs.AirEmitter then
			RigRefs.AirEmitter.Enabled = shouldFly and Config.AirFX
		end
		if shouldFly then
			humanoid:ChangeState(Enum.HumanoidStateType.Physics)
			if RigRefs.FlightTrack and not RigRefs.FlightTrack.IsPlaying then
				pcall(function()
					RigRefs.FlightTrack:Play(0.18)
				end)
			end
		else
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			if RigRefs.FlightTrack and RigRefs.FlightTrack.IsPlaying then
				pcall(function()
					RigRefs.FlightTrack:Stop(0.15)
				end)
			end
		end
	end

	if not State.Flying then
		return
	end

	-- Tính hướng di chuyển theo camera + phím WASD / Space / Ctrl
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
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		moveDir += Vector3.new(0, 0.75, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
		moveDir -= Vector3.new(0, 0.75, 0)
	end

	if moveDir.Magnitude > 0.001 then
		moveDir = moveDir.Unit
	end

	local targetSpeed = Config.SlowGlide and Config.SlowSpeed or Config.BaseSpeed
	if State.Boosting then
		targetSpeed *= Config.BoostMultiplier
	end

	-- Hiệu ứng bay chậm chạp / lướt trọng lực: giữ lơ lửng êm, lướt chậm có độ trôi
	local desiredVel: Vector3
	if moveDir.Magnitude > 0 then
		desiredVel = moveDir * targetSpeed
	else
		if Config.SlowGlide then
			-- Lướt trôi chậm rãi khi thả phím
			desiredVel = rootPart.AssemblyLinearVelocity:Lerp(Vector3.zero, math.clamp(dt * 2.4, 0, 1))
		else
			desiredVel = Vector3.zero
		end
	end

	local smoothFactor = Config.SlowGlide and math.clamp(dt * 5.5, 0, 1) or math.clamp(dt * 11, 0, 1)
	lv.VectorVelocity = lv.VectorVelocity:Lerp(desiredVel, smoothFactor)

	-- Tư thế nằm ngang kiểu Superman lao tới khi có hướng di chuyển
	local lookDir = moveDir.Magnitude > 0.05 and moveDir or camCF.LookVector
	local pitchAngle = moveDir.Magnitude > 0.05 and math.rad(-75) or math.rad(-15)
	local targetCFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + lookDir) * CFrame.Angles(pitchAngle, 0, 0)
	ao.CFrame = targetCFrame

	-- Đổi màu vệt sáng khi Boost hoặc Slow Glide
	if RigRefs.Trail then
		if State.Boosting then
			RigRefs.Trail.Color = ColorSequence.new(Color3.fromRGB(255, 235, 150), Color3.fromRGB(95, 220, 255))
		elseif Config.SlowGlide then
			RigRefs.Trail.Color = ColorSequence.new(Color3.fromRGB(165, 245, 255), Color3.fromRGB(130, 155, 255))
		else
			RigRefs.Trail.Color = ColorSequence.new(Color3.fromRGB(150, 225, 255), Color3.fromRGB(90, 160, 255))
		end
	end
end)

if player.Character then
	setupCharacter(player.Character)
end
player.CharacterAdded:Connect(setupCharacter)
