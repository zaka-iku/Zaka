-- [[ ZAKA BF - CHEST & KEY TRACKER UPGRADE ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local GUI_NAME = "ZakaBF_Upgrade"
local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then
	old:Destroy()
end

-- // 1. STATE & CONFIG //
local Config = {
	AutoChest = true,           -- Mặc định tự nhặt kể cả khi chưa thấy key
	IgnoreKeyLock = true,       -- Bật = vẫn nhặt rương dù có key trong server
	AutoCafeOnKey = false,      -- Tắt mặc định để không bị kẹt Cafe oan
	NoClip = true,
	ChestESP = false,
	HolderESP = false,
	SpectateHolder = false,     -- Rình tầm ngắm người đang cầm key
	FlySpeed = 115,
	CafeSafePos = Vector3.new(-384, 73, 298),
	KeyCycleSec = 14400,
	SessionStart = os.clock(),
	Flying = false,
	LastHolder = nil,
	HolderStatus = "Không xác nhận được (client giới hạn)",
}

local ActiveTween = nil
local ChestESPFolder = Instance.new("Folder")
ChestESPFolder.Name = "ZakaChestESP"

local HolderHighlight = Instance.new("Highlight")
HolderHighlight.Name = "ZakaHolderHL"
HolderHighlight.FillColor = Color3.fromRGB(255, 75, 110)
HolderHighlight.OutlineColor = Color3.fromRGB(255, 220, 90)
HolderHighlight.FillTransparency = 0.45
HolderHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

-- // 2. UI GỌN (PC + MOBILE) //
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui
ChestESPFolder.Parent = ScreenGui

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 124, 0, 36)
ToggleBtn.Position = UDim2.new(0.04, 0, 0.16, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 24, 38)
ToggleBtn.BackgroundTransparency = 0.15
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.TextColor3 = Color3.fromRGB(225, 248, 255)
ToggleBtn.Text = "ZAKA BF • V2"
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local Panel = Instance.new("Frame")
Panel.Size = UDim2.new(0, 310, 0, 368)
Panel.Position = UDim2.new(0.5, -155, 0.5, -184)
Panel.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
Panel.BackgroundTransparency = 0.16
Panel.BorderSizePixel = 0
Panel.Parent = ScreenGui
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 18)
Instance.new("UIStroke", Panel).Color = Color3.fromRGB(120, 205, 255)

do
	local dragging, dragInput, dragStart, startPos
	local function bindDrag(obj)
		obj.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = Panel.Position
				dragInput = input
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		obj.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
	end
	bindDrag(Panel)
	bindDrag(ToggleBtn)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput and dragStart and startPos then
			local delta = input.Position - dragStart
			Panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -44, 0, 28)
Title.Position = UDim2.new(0, 12, 0, 6)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(238, 248, 255)
Title.Text = "ZAKA CHEST & KEY RADAR"
Title.Parent = Panel

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(0, 26, 0, 26)
HideBtn.Position = UDim2.new(1, -34, 0, 7)
HideBtn.BackgroundColor3 = Color3.fromRGB(35, 45, 65)
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 12
HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HideBtn.Text = "—"
HideBtn.Parent = Panel
Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(1, 0)

local StatusBox = Instance.new("TextLabel")
StatusBox.Size = UDim2.new(1, -20, 0, 68)
StatusBox.Position = UDim2.new(0, 10, 0, 38)
StatusBox.BackgroundColor3 = Color3.fromRGB(9, 13, 22)
StatusBox.BackgroundTransparency = 0.25
StatusBox.Font = Enum.Font.GothamSemibold
StatusBox.TextSize = 11
StatusBox.TextWrapped = true
StatusBox.TextXAlignment = Enum.TextXAlignment.Left
StatusBox.TextColor3 = Color3.fromRGB(165, 235, 255)
StatusBox.Text = "Đang khởi tạo..."
StatusBox.Parent = Panel
Instance.new("UICorner", StatusBox).CornerRadius = UDim.new(0, 10)

local function MakeToggle(text, defaultState, yPos, callback)
	local active = defaultState
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 32)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = active and Color3.fromRGB(24, 120, 195) or Color3.fromRGB(26, 34, 50)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11.5
	btn.TextColor3 = Color3.fromRGB(235, 246, 255)
	btn.Text = (active and "[ON]  " or "[OFF] ") .. text
	btn.Parent = Panel
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	btn.MouseButton1Click:Connect(function()
		active = not active
		btn.Text = (active and "[ON]  " or "[OFF] ") .. text
		btn.BackgroundColor3 = active and Color3.fromRGB(24, 120, 195) or Color3.fromRGB(26, 34, 50)
		callback(active)
	end)
	return btn
end

local function MakeAction(text, yPos, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 30)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(36, 48, 72)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11.5
	btn.TextColor3 = Color3.fromRGB(240, 248, 255)
	btn.Text = text
	btn.Parent = Panel
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	btn.MouseButton1Click:Connect(callback)
end

-- // 3. CORE LOGIC //
local function GetHRP()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

local function ApplyNoClip(char, enabled)
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = not enabled
		end
	end
end

local function ClearCafeAnchor()
	local hrp = GetHRP()
	local hold = hrp and hrp:FindFirstChild("ZakaSafeHold")
	if hold then hold:Destroy() end
end

local function FlyToPos(targetPos, speed)
	local hrp, hum = GetHRP()
	if not hrp or not hum or hum.Health <= 0 then return false end
	if ActiveTween then ActiveTween:Cancel() ActiveTween = nil end

	Config.Flying = true
	local char = LocalPlayer.Character
	ApplyNoClip(char, true)

	local dist = (hrp.Position - targetPos).Magnitude
	local duration = math.clamp(dist / math.max(speed, 50), 0.12, 16)

	local tween = TweenService:Create(
		hrp,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0)) }
	)
	ActiveTween = tween

	local done = false
	tween.Completed:Connect(function() done = true end)
	tween:Play()

	local t0 = os.clock()
	while not done and Config.Flying and (os.clock() - t0) < duration + 0.8 do
		if Config.AutoCafeOnKey and not Config.IgnoreKeyLock and Config.LastHolder then
			tween:Cancel()
			break
		end
		RunService.Heartbeat:Wait()
	end

	Config.Flying = false
	ApplyNoClip(char, Config.NoClip)
	return true
end

-- Bộ lọc chặt hơn: tránh bắt nhầm mọi đồ có chữ "key"
local function IsFistOfDarkness(name)
	local lower = string.lower(name or "")
	return string.find(lower, "fist of darkness", 1, true) ~= nil
		or string.find(lower, "darkness", 1, true) ~= nil
end

local function DetectKeyHolder()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			for _, obj in ipairs(plr.Character:GetChildren()) do
				if obj:IsA("Tool") and IsFistOfDarkness(obj.Name) then
					return plr
				end
			end
		end
	end
	return nil
end

local function UpdateHolderVisuals(holder)
	if Config.HolderESP and holder and holder.Character then
		HolderHighlight.Adornee = holder.Character
		HolderHighlight.Parent = ScreenGui
	else
		HolderHighlight.Parent = nil
	end

	local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if Config.SpectateHolder and holder and holder.Character then
		local hHum = holder.Character:FindFirstChildOfClass("Humanoid")
		if hHum then
			Camera.CameraSubject = hHum
			return
		end
	end
	if myHum then
		Camera.CameraSubject = myHum
	end
end

local function FindNearestChest()
	local hrp = GetHRP()
	if not hrp then return nil end
	local best, bestDist = nil, math.huge

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local n = string.lower(obj.Name)
			if (n == "chest1" or n == "chest2" or n == "chest3" or string.find(n, "chest", 1, true)) and obj.Transparency < 1 then
				local d = (obj.Position - hrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					best = obj
				end
			end
		end
	end
	return best
end

local function RefreshChestESP()
	for _, v in ipairs(ChestESPFolder:GetChildren()) do v:Destroy() end
	if not Config.ChestESP then return end
	local hrp = GetHRP()
	if not hrp then return end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest", 1, true) and obj.Transparency < 1 then
			local bb = Instance.new("BillboardGui")
			bb.Adornee = obj
			bb.Size = UDim2.new(0, 108, 0, 24)
			bb.AlwaysOnTop = true
			bb.Parent = ChestESPFolder

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 11
			lbl.TextColor3 = Color3.fromRGB(255, 225, 90)
			lbl.Text = "Chest [" .. math.floor((obj.Position - hrp.Position).Magnitude) .. "m]"
			lbl.Parent = bb
		end
	end
end

-- // 4. TOGGLES & ACTIONS //
MakeToggle("Auto nhặt rương (kể cả chưa có key)", Config.AutoChest, 114, function(v) Config.AutoChest = v end)
MakeToggle("Bỏ qua khóa key khi nhặt rương", Config.IgnoreKeyLock, 150, function(v) Config.IgnoreKeyLock = v end)
MakeToggle("Tự chạy Cafe khi thấy cầm Key", Config.AutoCafeOnKey, 186, function(v)
	Config.AutoCafeOnKey = v
	if not v then ClearCafeAnchor() end
end)
MakeToggle("NoClip (xuyên vật cản)", Config.NoClip, 222, function(v)
	Config.NoClip = v
	ApplyNoClip(LocalPlayer.Character, v)
end)
MakeToggle("Định vị rương (ESP)", Config.ChestESP, 258, function(v)
	Config.ChestESP = v
	RefreshChestESP()
end)
MakeToggle("Rình tầm ngắm người cầm Key", Config.SpectateHolder, 294, function(v)
	Config.SpectateHolder = v
	Config.HolderESP = v
	UpdateHolderVisuals(Config.LastHolder)
end)

MakeAction("Bay về Cafe thủ công / Mở khóa đứng im", 332, function()
	ClearCafeAnchor()
	FlyToPos(Config.CafeSafePos, Config.FlySpeed * 1.2)
end)

HideBtn.MouseButton1Click:Connect(function()
	Panel.Visible = false
end)
ToggleBtn.MouseButton1Click:Connect(function()
	Panel.Visible = not Panel.Visible
end)

-- // 5. LOOPS //
RunService.Stepped:Connect(function()
	if Config.NoClip then
		ApplyNoClip(LocalPlayer.Character, true)
	end
end)

task.spawn(function()
	while ScreenGui.Parent do
		local holder = DetectKeyHolder()
		Config.LastHolder = holder
		UpdateHolderVisuals(holder)

		if holder then
			Config.HolderStatus = holder.Name .. " (đang cầm trên tay)"
			if Config.AutoCafeOnKey and not Config.IgnoreKeyLock then
				local hrp = GetHRP()
				if hrp and (hrp.Position - Config.CafeSafePos).Magnitude > 18 then
					FlyToPos(Config.CafeSafePos, Config.FlySpeed * 1.2)
				end
			end
		else
			Config.HolderStatus = "Không thấy ai cầm (server ẩn túi đồ)"
		end

		local elapsed = math.floor(os.clock() - Config.SessionStart)
		local rem = math.max(0, Config.KeyCycleSec - (elapsed % Config.KeyCycleSec))
		StatusBox.Text = string.format(
			"Key Holder: %s\nTimer ước lượng (client): %02d:%02d:%02d\nChế độ: %s",
			Config.HolderStatus,
			math.floor(rem / 3600),
			math.floor((rem % 3600) / 60),
			rem % 60,
			Config.AutoChest and "AUTO CHEST ON" or "IDLE"
		)
		task.wait(1)
	end
end)

task.spawn(function()
	while ScreenGui.Parent do
		if Config.AutoChest and not Config.Flying then
			local chest = FindNearestChest()
			if chest then
				FlyToPos(chest.Position, Config.FlySpeed)
			end
		end
		task.wait(0.35)
	end
end)

task.spawn(function()
	while ScreenGui.Parent do
		if Config.ChestESP then RefreshChestESP() end
		task.wait(2.5)
	end
end)
