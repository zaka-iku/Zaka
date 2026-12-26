-- [[ ZAKA BLOX FRUITS - COMPACT CHEST & FIST GUARD MENU ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local GUI_NAME = "ZakaBF_Compact"
local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then
	old:Destroy()
end

-- // 1. CONFIG & STATE //
local Config = {
	AutoChest = false,
	ChestESP = false,
	FlySpeed = 140,
	CafeSafePos = Vector3.new(-384, 73, 298), -- Khu Cafe Sea 2 (chỉnh lại nếu ở Sea khác)
	KeyCycleSec = 14400, -- Ước lượng chu kỳ hiển thị (4h) nếu chưa có mốc thực
	SessionStart = os.clock(),
	SafeLocked = false,
	Flying = false,
	ServerKeyStatus = "Đang quét...",
}

local KEY_KEYWORDS = {
	"fist of darkness",
	"darkness",
	"god's chalice",
	"chalice",
	"key",
}

-- // 2. COMPACT LIQUID GLASS UI + TOGGLE //
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 118, 0, 36)
ToggleBtn.Position = UDim2.new(0.04, 0, 0.16, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 24, 38)
ToggleBtn.BackgroundTransparency = 0.15
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.TextColor3 = Color3.fromRGB(225, 248, 255)
ToggleBtn.Text = "ZAKA BF • MENU"
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(80, 210, 255)
ToggleStroke.Thickness = 1.2
ToggleStroke.Parent = ToggleBtn

local Panel = Instance.new("Frame")
Panel.Size = UDim2.new(0, 285, 0, 255)
Panel.Position = UDim2.new(0.5, -142.5, 0.5, -127.5)
Panel.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
Panel.BackgroundTransparency = 0.18
Panel.BorderSizePixel = 0
Panel.Parent = ScreenGui
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 18)

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(120, 205, 255)
PanelStroke.Transparency = 0.35
PanelStroke.Thickness = 1.2
PanelStroke.Parent = Panel

-- Kéo thả gọn (PC + Mobile)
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
			Panel.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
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
Title.Text = "ZAKA CHEST & KEY GUARD"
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
StatusBox.Size = UDim2.new(1, -20, 0, 52)
StatusBox.Position = UDim2.new(0, 10, 0, 38)
StatusBox.BackgroundColor3 = Color3.fromRGB(9, 13, 22)
StatusBox.BackgroundTransparency = 0.25
StatusBox.Font = Enum.Font.GothamSemibold
StatusBox.TextSize = 11
StatusBox.TextWrapped = true
StatusBox.TextXAlignment = Enum.TextXAlignment.Left
StatusBox.TextYAlignment = Enum.TextYAlignment.Center
StatusBox.TextColor3 = Color3.fromRGB(165, 235, 255)
StatusBox.Text = "Key Server: Đang kiểm tra...\nTimer: 00:00:00"
StatusBox.Parent = Panel
Instance.new("UICorner", StatusBox).CornerRadius = UDim.new(0, 10)

local function MakeToggle(text, yPos, callback)
	local active = false
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 34)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(26, 34, 50)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(235, 246, 255)
	btn.Text = "[OFF] " .. text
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
	btn.Size = UDim2.new(1, -20, 0, 32)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(36, 48, 72)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(240, 248, 255)
	btn.Text = text
	btn.Parent = Panel
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	btn.MouseButton1Click:Connect(callback)
end

-- // 3. CORE HELPERS (NO-SNAP FLY, KEY SCAN, CAFE SAFE) //
local function GetHRP()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
end

local function SetNoClip(char, enabled)
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CanCollide = not enabled
		end
	end
end

local ActiveTween
local function FlyToPos(targetPos, speed)
	local hrp, hum = GetHRP()
	if not hrp or not hum or hum.Health <= 0 then return false end

	if ActiveTween then
		ActiveTween:Cancel()
		ActiveTween = nil
	end

	Config.Flying = true
	local char = LocalPlayer.Character
	SetNoClip(char, true)

	local dist = (hrp.Position - targetPos).Magnitude
	local duration = math.clamp(dist / math.max(speed, 40), 0.15, 18)

	-- Giữ vận tốc bằng BodyVelocity nhẹ để hạn chế server kéo ngược khi chạm vật cản
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bv.Velocity = Vector3.zero
	bv.Parent = hrp

	local tween = TweenService:Create(
		hrp,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.new(targetPos + Vector3.new(0, 2.5, 0)) }
	)
	ActiveTween = tween

	local done = false
	tween.Completed:Connect(function()
		done = true
	end)
	tween:Play()

	local t0 = os.clock()
	while not done and Config.Flying and (os.clock() - t0) < duration + 1 do
		if Config.SafeLocked then
			tween:Cancel()
			break
		end
		RunService.Heartbeat:Wait()
	end

	pcall(function() bv:Destroy() end)
	SetNoClip(char, false)
	Config.Flying = false
	return not Config.SafeLocked
end

local function IsKeyName(name)
	local lower = string.lower(name or "")
	for _, kw in ipairs(KEY_KEYWORDS) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function ScanServerKey()
	-- Quét túi đồ & nhân vật người chơi trong server
	for _, plr in ipairs(Players:GetPlayers()) do
		local bp = plr:FindFirstChild("Backpack")
		if bp then
			for _, item in ipairs(bp:GetChildren()) do
				if IsKeyName(item.Name) then
					return "CÓ KEY (" .. plr.Name .. " giữ)"
				end
			end
		end
		if plr.Character then
			for _, item in ipairs(plr.Character:GetChildren()) do
				if (item:IsA("Tool") or item:IsA("BasePart")) and IsKeyName(item.Name) then
					return "CÓ KEY (" .. plr.Name .. " cầm)"
				end
			end
		end
	end

	-- Quét vật thể rớt trong workspace
	for _, obj in ipairs(workspace:GetChildren()) do
		if (obj:IsA("Tool") or obj:IsA("BasePart")) and IsKeyName(obj.Name) then
			return "CÓ KEY (Rớt trên map)"
		end
	end

	return "Chưa thấy key trong server"
end

local function HoldSafeAtCafe()
	Config.SafeLocked = true
	Config.AutoChest = false

	local hrp = GetHRP()
	if hrp then
		FlyToPos(Config.CafeSafePos, Config.FlySpeed * 1.25)
		local anchor = hrp:FindFirstChild("ZakaSafeHold") or Instance.new("BodyPosition")
		anchor.Name = "ZakaSafeHold"
		anchor.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		anchor.P = 2e4
		anchor.D = 1500
		anchor.Position = Config.CafeSafePos
		anchor.Parent = hrp
	end
end

local function FindNearestChest()
	local hrp = GetHRP()
	if not hrp then return nil end

	local best, bestDist = nil, math.huge
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest") then
			if obj.Transparency < 1 then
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

-- // 4. CHEST ESP //
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ZakaChestESP"
ESPFolder.Parent = ScreenGui

local function ClearESP()
	for _, v in ipairs(ESPFolder:GetChildren()) do
		v:Destroy()
	end
end

local function RefreshESP()
	ClearESP()
	if not Config.ChestESP then return end
	local hrp = GetHRP()
	if not hrp then return end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest") and obj.Transparency < 1 then
			local bb = Instance.new("BillboardGui")
			bb.Adornee = obj
			bb.Size = UDim2.new(0, 110, 0, 26)
			bb.AlwaysOnTop = true
			bb.Parent = ESPFolder

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 11
			lbl.TextColor3 = Color3.fromRGB(255, 225, 90)
			local dist = math.floor((obj.Position - hrp.Position).Magnitude)
			lbl.Text = "Chest [" .. dist .. "m]"
			lbl.Parent = bb
		end
	end
end

-- // 5. CONTROLS //
MakeToggle("Auto nhặt rương (Bay mượt)", 98, function(v)
	Config.SafeLocked = false
	local hrp = GetHRP()
	local hold = hrp and hrp:FindFirstChild("ZakaSafeHold")
	if hold then hold:Destroy() end
	Config.AutoChest = v
end)

MakeToggle("Định vị rương (ESP)", 138, function(v)
	Config.ChestESP = v
	RefreshESP()
end)

MakeAction("Bay về Khu Cafe & Đứng im", 178, function()
	HoldSafeAtCafe()
end)

MakeAction("Mở khóa đứng im Cafe", 214, function()
	Config.SafeLocked = false
	local hrp = GetHRP()
	local hold = hrp and hrp:FindFirstChild("ZakaSafeHold")
	if hold then hold:Destroy() end
end)

HideBtn.MouseButton1Click:Connect(function()
	Panel.Visible = false
end)

ToggleBtn.MouseButton1Click:Connect(function()
	Panel.Visible = not Panel.Visible
end)

-- // 6. LOOPS //
task.spawn(function()
	while ScreenGui.Parent do
		Config.ServerKeyStatus = ScanServerKey()
		if string.find(Config.ServerKeyStatus, "CÓ KEY", 1, true) and not Config.SafeLocked then
			HoldSafeAtCafe()
		end

		local elapsed = math.floor(os.clock() - Config.SessionStart)
		local rem = math.max(0, Config.KeyCycleSec - (elapsed % Config.KeyCycleSec))
		local h = math.floor(rem / 3600)
		local m = math.floor((rem % 3600) / 60)
		local s = rem % 60

		local modeTxt = Config.SafeLocked and "SAFE CAFE (ĐỨNG IM)" or (Config.AutoChest and "AUTO CHEST" or "IDLE")
		StatusBox.Text = string.format(
			"Key Server: %s\nƯớc lượng ra key: %02d:%02d:%02d  |  %s",
			Config.ServerKeyStatus,
			h, m, s,
			modeTxt
		)
		task.wait(1)
	end
end)

task.spawn(function()
	while ScreenGui.Parent do
		if Config.AutoChest and not Config.SafeLocked and not Config.Flying then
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
		if Config.ChestESP then
			RefreshESP()
		end
		task.wait(2.5)
	end
end)
