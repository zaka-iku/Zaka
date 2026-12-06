--!strict
-- Superman Liquid Glass Flight v3 - Multi-Pose, Rich Visuals, Dynamic Island & Smooth Menu

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ================= CẤU HÌNH MẶC ĐỊNH (CÂN ĐỐI CHO GAME ANTI KHẮT) =================
local Config = {
	Enabled = false,
	SlowGlide = true,        -- Bay chậm chạp / lướt trọng lực mượt
	BaseSpeed = 34,          -- Tốc độ chuẩn cân đối trên nhiều game
	SlowSpeed = 19,          -- Tốc độ khi lướt chậm
	BoostMultiplier = 1.28,  -- Giữ Shift để tăng tốc nhẹ, tránh nhảy vọt quá gắt
	MaxSafeSpeed = 52,       -- Giới hạn vận tốc an toàn
	TurnResponsiveness = 10, -- Độ mượt khi bẻ góc bay
	AirFX = true,            -- Vệt sáng, hạt gió, luồng vòng khí khi bay
	AuraLimbsFX = true,      -- Hào quang kính thở nhịp & vệt sáng tay chân
	LandingFX = true,        -- Sóng xung kích đa tầng & bụi khi đáp
	SoundFX = true,          -- Âm thanh gió lướt, lướt nhẹ & đáp chạm đất
	MenuAnim = true,         -- Animation chuyển động mượt cho menu & Dynamic Island
}

-- ================= TRẠNG THÁI RUNTIME =================
local State = {
	Flying = false,
	Boosting = false,
	WasAirborne = false,
	PeakFallSpeed = 0,
	LastLandingTime = 0,
	LastSlipstreamTime = 0,
	MenuOpen = true,
	PoseMode = "IDLE",       -- "IDLE" (đứng yên lơ lửng), "MOVE" (bay lao tới), "BOOST" (tăng tốc)
	Uid = tostring(math.random(100000, 999999)) .. "_" .. tostring(math.random(10, 99)),
}

type JointBackup = {
	Joint: Motor6D,
	DefaultC0: CFrame,
	TargetC0: CFrame,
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
	AuraBox = nil :: SelectionBox?,
	LimbTrails = {} :: { Trail },
	LimbAttachments = {} :: { Attachment },
	PoseJoints = {} :: { JointBackup },
	WindSound = nil :: Sound?,
	HoverSound = nil :: Sound?,
	LandSound = nil :: Sound?,
	Connections = {} :: { RBXScriptConnection },
}

-- ================= GIAO DIỆN LIQUID GLASS + DYNAMIC ISLAND CÓ ANIMATION =================
local function createGlassUI()
	local oldGui = player:FindFirstChildOfClass("PlayerGui") and player.PlayerGui:FindFirstChild("LiquidFlightGui_V3")
	if oldGui then
		oldGui:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LiquidFlightGui_V3"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local function styleGlass(frame: GuiObject, radius: number, strokeAlpha: number, g1: number, g2: number)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = frame

		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.25
		stroke.Color = Color3.fromRGB(255, 255, 255)
		stroke.Transparency = strokeAlpha
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = frame

		local grad = Instance.new("UIGradient")
		grad.Rotation = 135
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(175, 225, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 175, 255)),
		})
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, g1),
			NumberSequenceKeypoint.new(0.5, g2),
			NumberSequenceKeypoint.new(1, math.clamp(g1 + 0.08, 0, 1)),
		})
		grad.Parent = frame
	end

	-- ---- 1. DYNAMIC ISLAND VỚI HIỆU ỨNG NỞ / CO MƯỢT ----
	local island = Instance.new("Frame")
	island.Name = "DynamicIsland"
	island.AnchorPoint = Vector2.new(0.5, 0)
	island.Position = UDim2.new(0.5, 0, 0, 14)
	island.Size = UDim2.new(0, 248, 0, 38)
	island.BackgroundColor3 = Color3.fromRGB(15, 22, 36)
	island.BackgroundTransparency = 0.25
	island.BorderSizePixel = 0
	island.Parent = screenGui
	styleGlass(island, 19, 0.42, 0.70, 0.86)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 10, 0, 10)
	dot.Position = UDim2.new(0, 14, 0.5, -5)
	dot.BackgroundColor3 = Color3.fromRGB(120, 225, 255)
	dot.BorderSizePixel = 0
	dot.Parent = island
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local islandTitle = Instance.new("TextLabel")
	islandTitle.BackgroundTransparency = 1
	islandTitle.Position = UDim2.new(0, 32, 0, 0)
	islandTitle.Size = UDim2.new(1, -44, 1, 0)
	islandTitle.Font = Enum.Font.GothamBold
	islandTitle.TextSize = 12
	islandTitle.TextColor3 = Color3.fromRGB(246, 251, 255)
	islandTitle.TextXAlignment = Enum.TextXAlignment.Left
	islandTitle.Text = "GLASS FLIGHT  •  STANDBY"
	islandTitle.Parent = island

	local lastIslandText = ""
	local function pulseIsland(text: string, targetWidth: number, accentColor: Color3)
		if text == lastIslandText then
			return
		end
		lastIslandText = text
		islandTitle.Text = text
		dot.BackgroundColor3 = accentColor
		if Config.MenuAnim then
			TweenService:Create(island, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, targetWidth, 0, 40),
			}):Play()
			task.delay(0.16, function()
				if island.Parent then
					TweenService:Create(island, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.new(0, targetWidth - 4, 0, 38),
					}):Play()
				end
			end)
		else
			island.Size = UDim2.new(0, targetWidth - 4, 0, 38)
		end
	end

	-- ---- 2. NÚT BẬT / TẮT KÉO THẢ MƯỢT MÀ ----
	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = "GlassToggleBtn"
	toggleBtn.Position = UDim2.new(0, 22, 0.44, 0)
	toggleBtn.Size = UDim2.new(0, 144, 0, 44)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(22, 33, 52)
	toggleBtn.BackgroundTransparency = 0.24
	toggleBtn.BorderSizePixel = 0
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 13
	toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleBtn.Text = "⚡ BAY: TẮT"
	toggleBtn.AutoButtonColor = false
	toggleBtn.Parent = screenGui
	styleGlass(toggleBtn, 22, 0.34, 0.62, 0.84)

	-- ---- 3. BẢNG ĐIỀU KHIỂN LIQUID GLASS CÓ ANIMATION ----
	local panelExpandedHeight = 326
	local panel = Instance.new("Frame")
	panel.Name = "GlassPanel"
	panel.Position = UDim2.new(0, 22, 0.44, 54)
	panel.Size = UDim2.new(0, 264, 0, panelExpandedHeight)
	panel.BackgroundColor3 = Color3.fromRGB(16, 24, 40)
	panel.BackgroundTransparency = 0.22
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.Parent = screenGui
	styleGlass(panel, 20, 0.36, 0.60, 0.85)

	local header = Instance.new("TextLabel")
	header.BackgroundTransparency = 1
	header.Position = UDim2.new(0, 14, 0, 10)
	header.Size = UDim2.new(1, -66, 0, 22)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 12.5
	header.TextColor3 = Color3.fromRGB(238, 248, 255)
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Text = "SUPERMAN GLASS V3"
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
	Instance.new("UICorner", collapseBtn).CornerRadius = UDim.new(0, 8)

	local function setAuraAndLimbsEnabled(active: boolean)
		if RigRefs.AuraBox then
			RigRefs.AuraBox.Visible = active
		end
		for _, tr in ipairs(RigRefs.LimbTrails) do
			if tr and tr.Parent then
				tr.Enabled = active
			end
		end
	end

	local function makeSwitchRow(yPos: number, labelText: string, initial: boolean, onToggle: (boolean) -> ())
		local row = Instance.new("Frame")
		row.Position = UDim2.new(0, 12, 0, yPos)
		row.Size = UDim2.new(1, -24, 0, 31)
		row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		row.BackgroundTransparency = 0.88
		row.BorderSizePixel = 0
		row.Parent = panel
		styleGlass(row, 11, 0.65, 0.82, 0.92)

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.new(0, 10, 0, 0)
		lbl.Size = UDim2.new(1, -66, 1, 0)
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 11
		lbl.TextColor3 = Color3.fromRGB(240, 248, 255)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = labelText
		lbl.Parent = row

		local pill = Instance.new("TextButton")
		pill.Position = UDim2.new(1, -52, 0.5, -10)
		pill.Size = UDim2.new(0, 42, 0, 20)
		pill.BackgroundColor3 = initial and Color3.fromRGB(95, 205, 255) or Color3.fromRGB(65, 78, 100)
		pill.BackgroundTransparency = 0.2
		pill.BorderSizePixel = 0
		pill.Font = Enum.Font.GothamBold
		pill.TextSize = 10
		pill.TextColor3 = Color3.fromRGB(255, 255, 255)
		pill.Text = initial and "ON" or "OFF"
		pill.Parent = row
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 14, 0, 14)
		knob.Position = initial and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local active = initial
		pill.MouseButton1Click:Connect(function()
			active = not active
			pill.Text = active and "ON" or "OFF"
			local info = TweenInfo.new(Config.MenuAnim and 0.22 or 0.01, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			TweenService:Create(pill, info, {
				BackgroundColor3 = active and Color3.fromRGB(95, 205, 255) or Color3.fromRGB(65, 78, 100),
			}):Play()
			TweenService:Create(knob, info, {
				Position = active and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
			}):Play()
			onToggle(active)
		end)
	end

	-- Thanh chỉnh tốc độ an toàn
	local speedBar = Instance.new("Frame")
	speedBar.Position = UDim2.new(0, 12, 0, 278)
	speedBar.Size = UDim2.new(1, -24, 0, 36)
	speedBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	speedBar.BackgroundTransparency = 0.88
	speedBar.BorderSizePixel = 0
	speedBar.Parent = panel
	styleGlass(speedBar, 11, 0.65, 0.82, 0.92)

	local speedLabel = Instance.new("TextLabel")
	speedLabel.BackgroundTransparency = 1
	speedLabel.Position = UDim2.new(0, 10, 0, 0)
	speedLabel.Size = UDim2.new(0.60, 0, 1, 0)
	speedLabel.Font = Enum.Font.GothamMedium
	speedLabel.TextSize = 11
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
		Config.BaseSpeed = math.max(16, Config.BaseSpeed - 4)
		refreshSpeedText()
	end)

	plusBtn.MouseButton1Click:Connect(function()
		Config.BaseSpeed = math.min(Config.MaxSafeSpeed, Config.BaseSpeed + 4)
		refreshSpeedText()
	end)

	makeSwitchRow(40, "Bay chậm chạp (Slow Glide)", Config.SlowGlide, function(val)
		Config.SlowGlide = val
		refreshSpeedText()
		pulseIsland(val and "SLOW GLIDE  •  SMOOTH" or "CRUISE  •  BALANCED", 252, Color3.fromRGB(130, 235, 255))
	end)

	makeSwitchRow(76, "Hiệu ứng trên không (Air FX)", Config.AirFX, function(val)
		Config.AirFX = val
		if RigRefs.Trail then
			RigRefs.Trail.Enabled = val and State.Flying
		end
		if RigRefs.AirEmitter then
			RigRefs.AirEmitter.Enabled = val and State.Flying
		end
	end)

	makeSwitchRow(112, "Hào quang & tay chân (Aura FX)", Config.AuraLimbsFX, function(val)
		Config.AuraLimbsFX = val
		setAuraAndLimbsEnabled(val and State.Flying)
	end)

	makeSwitchRow(148, "Chạm đất đa tầng (Landing FX)", Config.LandingFX, function(val)
		Config.LandingFX = val
	end)

	makeSwitchRow(184, "Âm thanh gió & đáp (Sound FX)", Config.SoundFX, function(val)
		Config.SoundFX = val
		if not val then
			if RigRefs.WindSound then RigRefs.WindSound.Volume = 0 end
			if RigRefs.HoverSound then RigRefs.HoverSound.Volume = 0 end
		end
	end)

	makeSwitchRow(220, "Menu Animation mượt", Config.MenuAnim, function(val)
		Config.MenuAnim = val
	end)

	-- Kéo thả mượt mà cho nút bật tắt
	local dragging = false
	local dragInput: InputObject? = nil
	local dragStart = Vector2.zero
	local startPos = toggleBtn.Position

	local function syncPanelPosition()
		local target = UDim2.new(
			toggleBtn.Position.X.Scale,
			toggleBtn.Position.X.Offset,
			toggleBtn.Position.Y.Scale,
			toggleBtn.Position.Y.Offset + toggleBtn.Size.Y.Offset + 10
		)
		if Config.MenuAnim then
			TweenService:Create(panel, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = target,
			}):Play()
		else
			panel.Position = target
		end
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
		TweenService:Create(toggleBtn, TweenInfo.new(Config.MenuAnim and 0.25 or 0.01, Enum.EasingStyle.Quint), {
			BackgroundColor3 = enabled and Color3.fromRGB(32, 124, 184) or Color3.fromRGB(22, 33, 52),
		}):Play()

		if enabled then
			pulseIsland(Config.SlowGlide and "SUPERMAN  •  SLOW GLIDE" or "SUPERMAN  •  FLIGHT ON", 258, Color3.fromRGB(115, 255, 195))
		else
			pulseIsland("GLASS FLIGHT  •  STANDBY", 248, Color3.fromRGB(120, 225, 255))
		end
	end

	toggleBtn.MouseButton1Click:Connect(function()
		setFlightEnabled(not Config.Enabled)
	end)

	local function setMenuVisible(open: boolean)
		State.MenuOpen = open
		collapseBtn.Text = open and "—" or "+"
		local goalSize = open and UDim2.new(0, 264, 0, panelExpandedHeight) or UDim2.new(0, 264, 0, 40)
		if Config.MenuAnim then
			TweenService:Create(panel, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = goalSize,
			}):Play()
		else
			panel.Size = goalSize
		end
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
		setAuraAndLimbsEnabled = setAuraAndLimbsEnabled,
	}
end

local UI = createGlassUI()

-- ================= TƯ THẾ ĐỨNG YÊN LƠ LỬNG, BAY THẲNG & DÁNG CHUYỂN ĐỘNG =================
local function collectPoseJoints(character: Model, rootPart: BasePart): { JointBackup }
	local joints: { JointBackup } = {}
	local candidates = {
		Waist = CFrame.Angles(math.rad(14), 0, 0),
		Neck = CFrame.Angles(math.rad(-10), 0, 0),
		RootJoint = CFrame.Angles(math.rad(6), 0, 0),
	}

	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("Motor6D") then
			local offset = candidates[desc.Name]
			if offset then
				table.insert(joints, {
					Joint = desc,
					DefaultC0 = desc.C0,
					TargetC0 = desc.C0 * offset,
				})
			elseif desc.Part0 == rootPart and #joints == 0 then
				table.insert(joints, {
					Joint = desc,
					DefaultC0 = desc.C0,
					TargetC0 = desc.C0 * CFrame.Angles(math.rad(8), 0, 0),
				})
			end
		end
	end
	return joints
end

local function restorePoseJoints()
	for _, entry in ipairs(RigRefs.PoseJoints) do
		if entry.Joint and entry.Joint.Parent then
			entry.Joint.C0 = entry.DefaultC0
		end
	end
end

local function clearCharacterRig()
	for _, conn in ipairs(RigRefs.Connections) do
		conn:Disconnect()
	end
	table.clear(RigRefs.Connections)

	restorePoseJoints()
	table.clear(RigRefs.PoseJoints)

	for _, tr in ipairs(RigRefs.LimbTrails) do
		if tr and tr.Parent then
			tr:Destroy()
		end
	end
	table.clear(RigRefs.LimbTrails)

	for _, att in ipairs(RigRefs.LimbAttachments) do
		if att and att.Parent then
			att:Destroy()
		end
	end
	table.clear(RigRefs.LimbAttachments)

	for _, inst in ipairs({
		RigRefs.LinearVel,
		RigRefs.AlignOri,
		RigRefs.Attachment,
		RigRefs.Trail0,
		RigRefs.Trail1,
		RigRefs.Trail,
		RigRefs.AirEmitter,
		RigRefs.AuraBox,
		RigRefs.WindSound,
		RigRefs.HoverSound,
		RigRefs.LandSound,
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
	RigRefs.AuraBox = nil
	RigRefs.WindSound = nil
	RigRefs.HoverSound = nil
	RigRefs.LandSound = nil
	RigRefs.FlightTrack = nil
	RigRefs.LandingTrack = nil
	RigRefs.RootPart = nil
	RigRefs.Humanoid = nil
	RigRefs.Character = nil
	State.Flying = false
	State.PoseMode = "IDLE"
end

local function attachLimbTrails(character: Model)
	local limbNames = {
		"Left Arm", "Right Arm", "Left Leg", "Right Leg",
		"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
		"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
	}

	for _, partName in ipairs(limbNames) do
		local limb = character:FindFirstChild(partName)
		if limb and limb:IsA("BasePart") then
			local a0 = Instance.new("Attachment")
			a0.Name = "LA0_" .. State.Uid
			a0.Position = Vector3.new(0, limb.Size.Y * 0.35, 0)
			a0.Parent = limb

			local a1 = Instance.new("Attachment")
			a1.Name = "LA1_" .. State.Uid
			a1.Position = Vector3.new(0, -limb.Size.Y * 0.35, 0)
			a1.Parent = limb

			local trail = Instance.new("Trail")
			trail.Name = "LT_" .. State.Uid
			trail.Attachment0 = a0
			trail.Attachment1 = a1
			trail.Lifetime = 0.26
			trail.MinLength = 0.1
			trail.LightEmission = 0.75
			trail.Color = ColorSequence.new(Color3.fromRGB(190, 245, 255), Color3.fromRGB(105, 180, 255))
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.28),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.Enabled = false
			trail.Parent = limb

			table.insert(RigRefs.LimbAttachments, a0)
			table.insert(RigRefs.LimbAttachments, a1)
			table.insert(RigRefs.LimbTrails, trail)
		end
	end
end

local function loadSupermanAnimations(humanoid: Humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)

	local flightAnim = Instance.new("Animation")
	flightAnim.AnimationId = "rbxassetid://507766666"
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

-- ================= HIỆU ỨNG TRÊN KHÔNG & CHẠM ĐẤT ĐA TẦNG =================
local function spawnSlipstreamRing(rootPart: BasePart, movingDir: Vector3)
	if not Config.AirFX then
		return
	end
	local now = os.clock()
	if now - State.LastSlipstreamTime < 0.22 then
		return
	end
	State.LastSlipstreamTime = now

	local ring = Instance.new("Part")
	ring.Name = "SlipRing_" .. State.Uid
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Material = Enum.Material.Glass
	ring.Color = State.Boosting and Color3.fromRGB(255, 238, 165) or Color3.fromRGB(165, 235, 255)
	ring.Transparency = 0.35
	ring.Size = Vector3.new(0.14, 3.6, 3.6)

	local dir = movingDir.Magnitude > 0.01 and movingDir.Unit or rootPart.CFrame.LookVector
	local orient = CFrame.lookAt(rootPart.Position - dir * 1.6, rootPart.Position) * CFrame.Angles(0, 0, math.rad(90))
	ring.CFrame = orient
	ring.Parent = workspace

	TweenService:Create(ring, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.05, 8.2, 8.2),
		Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.32)
end

local function spawnLandingEffect(rootPart: BasePart, impactStrength: number)
	if Config.SoundFX and RigRefs.LandSound then
		RigRefs.LandSound.PlaybackSpeed = math.clamp(0.82 + (impactStrength / 120), 0.82, 1.32)
		RigRefs.LandSound.Volume = math.clamp(0.28 + (impactStrength / 80), 0.28, 0.85)
		RigRefs.LandSound:Play()
	end

	if not Config.LandingFX then
		return
	end
	local now = os.clock()
	if now - State.LastLandingTime < 0.24 then
		return
	end
	State.LastLandingTime = now

	local footPos = rootPart.Position - Vector3.new(0, rootPart.Size.Y * 0.5 + 1.8, 0)
	local scale = math.clamp(impactStrength / 45, 0.65, 1.85)

	-- Tầng 1: Vòng kính nở nhanh sát mặt đất
	local outerRing = Instance.new("Part")
	outerRing.Name = "LandOuter_" .. State.Uid
	outerRing.Shape = Enum.PartType.Cylinder
	outerRing.Anchored = true
	outerRing.CanCollide = false
	outerRing.CanQuery = false
	outerRing.CanTouch = false
	outerRing.Material = Enum.Material.Glass
	outerRing.Color = Color3.fromRGB(155, 232, 255)
	outerRing.Transparency = 0.22
	outerRing.Size = Vector3.new(0.22, 2.4, 2.4)
	outerRing.CFrame = CFrame.new(footPos + Vector3.new(0, 0.14, 0)) * CFrame.Angles(0, 0, math.rad(90))
	outerRing.Parent = workspace

	TweenService:Create(outerRing, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.06, 12.5 * scale, 12.5 * scale),
		Transparency = 1,
	}):Play()
	Debris:AddItem(outerRing, 0.42)

	-- Tầng 2: Vòng sáng nội tâm tạo độ sâu
	local innerRing = Instance.new("Part")
	innerRing.Name = "LandInner_" .. State.Uid
	innerRing.Shape = Enum.PartType.Cylinder
	innerRing.Anchored = true
	innerRing.CanCollide = false
	innerRing.CanQuery = false
	innerRing.CanTouch = false
	innerRing.Material = Enum.Material.Neon
	innerRing.Color = Color3.fromRGB(220, 248, 255)
	innerRing.Transparency = 0.35
	innerRing.Size = Vector3.new(0.12, 1.4, 1.4)
	innerRing.CFrame = CFrame.new(footPos + Vector3.new(0, 0.18, 0)) * CFrame.Angles(0, 0, math.rad(90))
	innerRing.Parent = workspace

	TweenService:Create(innerRing, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.04, 7.2 * scale, 7.2 * scale),
		Transparency = 1,
	}):Play()
	Debris:AddItem(innerRing, 0.3)

	-- Tầng 3: Hạt bụi & tia năng lượng văng tỏa
	local burstPart = Instance.new("Part")
	burstPart.Name = "LandBurst_" .. State.Uid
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
	emitter.Color = ColorSequence.new(Color3.fromRGB(210, 245, 255), Color3.fromRGB(110, 185, 255))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.65 * scale),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(0.25, 0.52)
	emitter.Speed = NumberRange.new(8 * scale, 20 * scale)
	emitter.SpreadAngle = Vector2.new(70, 70)
	emitter.Drag = 6.5
	emitter.LightEmission = 0.7
	emitter.Parent = att
	emitter:Emit(math.floor(16 * scale))

	Debris:AddItem(burstPart, 0.85)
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
	RigRefs.PoseJoints = collectPoseJoints(character, rootPart)

	local att = Instance.new("Attachment")
	att.Name = "Att_" .. State.Uid
	att.Parent = rootPart
	RigRefs.Attachment = att

	local lv = Instance.new("LinearVelocity")
	lv.Name = "LV_" .. State.Uid
	lv.Attachment0 = att
	lv.MaxForce = 26000
	lv.VectorVelocity = Vector3.zero
	lv.Enabled = false
	lv.Parent = rootPart
	RigRefs.LinearVel = lv

	local ao = Instance.new("AlignOrientation")
	ao.Name = "AO_" .. State.Uid
	ao.Attachment0 = att
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Responsiveness = Config.TurnResponsiveness
	ao.MaxTorque = 26000
	ao.Enabled = false
	ao.Parent = rootPart
	RigRefs.AlignOri = ao

	local auraBox = Instance.new("SelectionBox")
	auraBox.Name = "Aura_" .. State.Uid
	auraBox.Adornee = character
	auraBox.Color3 = Color3.fromRGB(155, 232, 255)
	auraBox.SurfaceColor3 = Color3.fromRGB(120, 205, 255)
	auraBox.LineThickness = 0.032
	auraBox.SurfaceTransparency = 0.88
	auraBox.Transparency = 0.35
	auraBox.Visible = false
	auraBox.Parent = rootPart
	RigRefs.AuraBox = auraBox

	attachLimbTrails(character)

	local t0 = Instance.new("Attachment", rootPart)
	t0.Position = Vector3.new(0, 1.35, 0.35)
	local t1 = Instance.new("Attachment", rootPart)
	t1.Position = Vector3.new(0, -1.45, 0.35)

	local trail = Instance.new("Trail")
	trail.Attachment0 = t0
	trail.Attachment1 = t1
	trail.Lifetime = 0.34
	trail.MinLength = 0.14
	trail.LightEmission = 0.72
	trail.Color = ColorSequence.new(Color3.fromRGB(165, 235, 255), Color3.fromRGB(95, 165, 255))
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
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
	airEmitter.Lifetime = NumberRange.new(0.22, 0.45)
	airEmitter.Rate = 36
	airEmitter.Speed = NumberRange.new(4, 9)
	airEmitter.SpreadAngle = Vector2.new(180, 180)
	airEmitter.LightEmission = 0.68
	airEmitter.Enabled = false
	airEmitter.Parent = att

	local windSound = Instance.new("Sound")
	windSound.Name = "Wind_" .. State.Uid
	windSound.SoundId = "rbxassetid://12222200"
	windSound.Looped = true
	windSound.Volume = 0
	windSound.PlaybackSpeed = 0.9
	windSound.Parent = rootPart
	windSound:Play()

	local hoverSound = Instance.new("Sound")
	hoverSound.Name = "Hover_" .. State.Uid
	hoverSound.SoundId = "rbxassetid://12222030"
	hoverSound.Looped = true
	hoverSound.Volume = 0
	hoverSound.PlaybackSpeed = 0.68
	hoverSound.Parent = rootPart
	hoverSound:Play()

	local landSound = Instance.new("Sound")
	landSound.Name = "Land_" .. State.Uid
	landSound.SoundId = "rbxassetid://12222084"
	landSound.Looped = false
	landSound.Volume = 0.65
	landSound.Parent = rootPart

	RigRefs.Trail0 = t0
	RigRefs.Trail1 = t1
	RigRefs.Trail = trail
	RigRefs.AirEmitter = airEmitter
	RigRefs.WindSound = windSound
	RigRefs.HoverSound = hoverSound
	RigRefs.LandSound = landSound

	loadSupermanAnimations(humanoid)

	local stateConn = humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping then
			State.WasAirborne = true
		elseif newState == Enum.HumanoidStateType.Landed then
			if State.WasAirborne and rootPart then
				local fallSpeed = math.max(State.PeakFallSpeed, math.abs(rootPart.AssemblyLinearVelocity.Y))
				if fallSpeed > 12 then
					spawnLandingEffect(rootPart, fallSpeed)
					if RigRefs.LandingTrack then
						pcall(function()
							RigRefs.LandingTrack:Play(0.08, 1, 1.12)
						end)
					end
					if Config.Enabled then
						UI.pulseIsland("SUPERMAN  •  LANDED", 244, Color3.fromRGB(165, 235, 255))
					end
				end
			end
			State.WasAirborne = false
			State.PeakFallSpeed = 0
		end
	end)

	local diedConn = humanoid.Died:Connect(function()
		State.Flying = false
		restorePoseJoints()
		UI.setAuraAndLimbsEnabled(false)
		if lv then lv.Enabled = false end
		if ao then ao.Enabled = false end
		if windSound then windSound.Volume = 0 end
		if hoverSound then hoverSound.Volume = 0 end
	end)

	table.insert(RigRefs.Connections, stateConn)
	table.insert(RigRefs.Connections, diedConn)
end

-- ================= VÒNG LẶP ĐỘNG LỰC HỌC, DÁNG ĐỨNG YÊN / BAY / ĐỘNG & ÂM THANH =================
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
		UI.setAuraAndLimbsEnabled(shouldFly and Config.AuraLimbsFX)

		if shouldFly then
			humanoid:ChangeState(Enum.HumanoidStateType.Physics)
			if RigRefs.FlightTrack and not RigRefs.FlightTrack.IsPlaying then
				pcall(function()
					RigRefs.FlightTrack:Play(0.18)
				end)
			end
		else
			restorePoseJoints()
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			if RigRefs.FlightTrack and RigRefs.FlightTrack.IsPlaying then
				pcall(function()
					RigRefs.FlightTrack:Stop(0.15)
				end)
			end
		end
	end

	if not State.Flying then
		local fade = math.clamp(1 - dt * 10, 0, 1)
		if RigRefs.WindSound then RigRefs.WindSound.Volume *= fade end
		if RigRefs.HoverSound then RigRefs.HoverSound.Volume *= fade end
		return
	end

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
		moveDir += Vector3.new(0, 0.68, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
		moveDir -= Vector3.new(0, 0.68, 0)
	end

	if moveDir.Magnitude > 0.001 then
		moveDir = moveDir.Unit
	end

	local isMoving = moveDir.Magnitude > 0.05
	local targetSpeed = Config.SlowGlide and Config.SlowSpeed or Config.BaseSpeed
	if State.Boosting and isMoving then
		targetSpeed *= Config.BoostMultiplier
	end
	targetSpeed = math.min(targetSpeed, Config.MaxSafeSpeed)

	local tClock = os.clock()
	local hoverBob = math.sin(tClock * 3.2) * (Config.SlowGlide and 1.35 or 2.1)

	local desiredVel: Vector3
	if isMoving then
		desiredVel = moveDir * targetSpeed
	else
		if Config.SlowGlide then
			local drift = rootPart.AssemblyLinearVelocity:Lerp(Vector3.new(0, hoverBob, 0), math.clamp(dt * 2.2, 0, 1))
			desiredVel = drift
		else
			desiredVel = Vector3.new(0, hoverBob * 0.65, 0)
		end
	end

	if desiredVel.Magnitude > Config.MaxSafeSpeed then
		desiredVel = desiredVel.Unit * Config.MaxSafeSpeed
	end

	local smoothFactor = Config.SlowGlide and math.clamp(dt * 4.6, 0, 1) or math.clamp(dt * 8.5, 0, 1)
	lv.VectorVelocity = lv.VectorVelocity:Lerp(desiredVel, smoothFactor)

	-- Dáng đứng yên lơ lửng vs dáng bay thẳng Superman vs dáng chuyển động bẻ góc
	local lookDir = isMoving and moveDir or camCF.LookVector
	local pitchAngle = if isMoving then math.rad(-90) else math.rad(-14 + math.sin(tClock * 3.2) * 4)
	local bankAngle = if isMoving then math.clamp(-camCF.RightVector:Dot(moveDir) * 0.28, -0.35, 0.35) else 0
	local targetCFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + lookDir) * CFrame.Angles(pitchAngle, 0, bankAngle)
	ao.CFrame = targetCFrame

	local poseScale = if isMoving then 1 else 0.32
	for _, entry in ipairs(RigRefs.PoseJoints) do
		if entry.Joint and entry.Joint.Parent then
			local goalC0 = entry.DefaultC0:Lerp(entry.TargetC0, poseScale)
			entry.Joint.C0 = entry.Joint.C0:Lerp(goalC0, math.clamp(dt * 9, 0, 1))
		end
	end

	-- Cập nhật trạng thái Dynamic Island theo dáng đang hoạt động
	local nextPose = if not isMoving then "IDLE" elseif State.Boosting then "BOOST" else "MOVE"
	if nextPose ~= State.PoseMode then
		State.PoseMode = nextPose
		if nextPose == "IDLE" then
			UI.pulseIsland("HOVER  •  STANDING GLIDE", 252, Color3.fromRGB(145, 225, 255))
		elseif nextPose == "BOOST" then
			UI.pulseIsland("SURGE  •  BOOST ACTIVE", 250, Color3.fromRGB(255, 228, 135))
		else
			UI.pulseIsland(Config.SlowGlide and "SUPERMAN  •  SLOW GLIDE" or "SUPERMAN  •  STRAIGHT FLIGHT", 268, Color3.fromRGB(115, 255, 195))
		end
	end

	-- Vòng luồng khí động khi bay hoặc tăng tốc
	if isMoving and (State.Boosting or rootPart.AssemblyLinearVelocity.Magnitude > Config.BaseSpeed * 0.72) then
		spawnSlipstreamRing(rootPart, moveDir)
	end

	-- Nhịp hào quang kính
	if RigRefs.AuraBox and RigRefs.AuraBox.Visible then
		local pulse = 0.32 + 0.08 * math.sin(tClock * 4.5)
		RigRefs.AuraBox.Transparency = pulse
		RigRefs.AuraBox.SurfaceTransparency = 0.85 + 0.05 * math.cos(tClock * 4.5)
	end

	-- Âm thanh gió bay & âm thanh lơ lửng đứng yên
	local speedRatio = math.clamp(rootPart.AssemblyLinearVelocity.Magnitude / Config.MaxSafeSpeed, 0, 1.2)
	if RigRefs.WindSound then
		if Config.SoundFX then
			local targetVol = if isMoving then math.clamp(0.12 + speedRatio * 0.42, 0.12, 0.52) else 0.03
			local targetPitch = math.clamp(0.75 + speedRatio * 0.58 + (State.Boosting and 0.12 or 0), 0.75, 1.45)
			RigRefs.WindSound.Volume += (targetVol - RigRefs.WindSound.Volume) * math.clamp(dt * 8, 0, 1)
			RigRefs.WindSound.PlaybackSpeed += (targetPitch - RigRefs.WindSound.PlaybackSpeed) * math.clamp(dt * 8, 0, 1)
		else
			RigRefs.WindSound.Volume = 0
		end
	end

	if RigRefs.HoverSound then
		if Config.SoundFX then
			local hoverVol = if not isMoving then 0.08 + 0.03 * math.sin(tClock * 3.2) else 0.02
			RigRefs.HoverSound.Volume += (hoverVol - RigRefs.HoverSound.Volume) * math.clamp(dt * 6, 0, 1)
			RigRefs.HoverSound.PlaybackSpeed = 0.65 + 0.05 * math.sin(tClock * 3.2)
		else
			RigRefs.HoverSound.Volume = 0
		end
	end

	local activeColor = if State.Boosting
		then ColorSequence.new(Color3.fromRGB(255, 235, 150), Color3.fromRGB(95, 220, 255))
		elseif Config.SlowGlide then ColorSequence.new(Color3.fromRGB(165, 245, 255), Color3.fromRGB(130, 155, 255))
		else ColorSequence.new(Color3.fromRGB(150, 225, 255), Color3.fromRGB(90, 160, 255))

	if RigRefs.Trail then
		RigRefs.Trail.Color = activeColor
	end
	for _, tr in ipairs(RigRefs.LimbTrails) do
		if tr and tr.Parent then
			tr.Color = activeColor
		end
	end
end)

if player.Character then
	setupCharacter(player.Character)
end
player.CharacterAdded:Connect(setupCharacter)
