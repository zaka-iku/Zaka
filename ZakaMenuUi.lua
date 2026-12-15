--[[
    ZAKA PURE UI v3.0 - MAIN MENU + LEFT VERTICAL RAIL (DOORS & MODULES)
    - Uses Zaka Pure UI v3.0 (6 vertical tabs, search bar, expandable cards with sliders/boxes,
      Speed max 500, Fly, Aimbot FOV, Hitbox, ESP, Chams, Touch TP, Bring NPC, Chat Spammer...)
    - Left vertical rail on the outer edge for switching cleanly (with confirmation) to DOORS / added menus
    - Safe guarded initialization so UI always renders cleanly
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10) or LocalPlayer:FindFirstChildOfClass("PlayerGui")

local function RandName(len)
    len = len or 12
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local buf = table.create(len)
    for i = 1, len do
        local idx = math.random(1, #chars)
        buf[i] = string.sub(chars, idx, idx)
    end
    return table.concat(buf)
end

local UI_TAG = "_ZAKA_V3_UNIFIED_"
local function GetSafeGuiParent()
    local okH, h = pcall(function() return gethui and gethui() end)
    if okH and h then return h end
    local okC, c = pcall(function() return CoreGui end)
    if okC and c then return c end
    return PlayerGui
end

local GuiRoot = GetSafeGuiParent()

pcall(function()
    for _, parentTarget in ipairs({GuiRoot, CoreGui, PlayerGui}) do
        if parentTarget then
            for _, item in ipairs(parentTarget:GetChildren()) do
                if item:IsA("ScreenGui") and (item.Name == "ZakaPureUI" or item:GetAttribute(UI_TAG)) then
                    pcall(function() item:Destroy() end)
                end
            end
        end
    end
end)

--==============================================================================--
--                            CẤU HÌNH HỆ THỐNG (SETTINGS)                       --
--==============================================================================--
local Settings = {
    -- Combat & Aimbot
    Aimbot = false,
    AimbotFOV = 120,
    AimbotSmooth = 0.25,
    SilentAim = false,
    AutoClicker = false,
    ClickDelay = 0.05,
    TargetStrafe = false,
    StrafeDistance = 12,
    StrafeSpeed = 6,
    TriggerBot = false,
    KillAura = false,
    KillAuraDist = 18,
    AutoBlock = false,
    FastAttack = false,
    AutoSkill = false,

    -- Hitbox Mở Rộng
    HitboxHead = false,
    HeadSize = 15,
    HitboxTorso = false,
    TorsoSize = Vector3.new(4, 6, 4),
    HitboxWeapon = false,
    WeaponSize = 5,
    HitboxTransparent = 0.5,
    HitboxLimb = false,
    LimbSize = 4,
    HitboxTeamCheck = false,
    HitboxAutoUpdate = true,

    -- Visuals & ESP
    ESP = false,
    ESPBox = true,
    ESPName = true,
    ESPHealth = true,
    ESPDistance = true,
    ESPMaxDist = 3500,
    Chams = false,
    ChamsColor = Color3.fromRGB(0, 200, 255),
    CustomCrosshair = false,
    CrosshairSize = 12,
    GlowTrail = false,
    Fullbright = false,
    FOVChanger = false,
    FOVValue = 90,
    Tracers = false,
    ESPHeadDot = false,
    NightVision = false,
    FPSBoost = false,

    -- Player & Movement
    Speed = false,
    SpeedValue = 26,
    Fly = false,
    FlySpeed = 50,
    FlyMode = "Camera",
    Noclip = false,
    InfiniteJump = false,
    SpinBot = false,
    SpinSpeed = 45,
    SpiderClimb = false,
    SpiderSpeed = 30,
    WaterWalk = false,
    Bhop = false,
    HighJump = false,
    JumpPower = 100,
    SuperDash = false,
    AutoRespawn = false,
    AntiRagdoll = false,
    GodModeVisual = false,

    -- World & Teleport
    TouchTP = false,
    NoClipParts = false,
    ServerHop = false,
    BringNPC = false,
    BringNPCMode = "Nearest",
    ClickDelete = false,
    AntiVoid = false,
    ServerRejoin = false,
    TimeChanger = false,
    GameTime = 14,
    GravityMod = false,
    GravityValue = 196.2,
    AutoCollectItems = false,
    InstantInteract = false,

    -- Troll & Fun
    ChatSpammer = false,
    SpamMessage = "Zaka Pure UI v3.0 - Ultimate Power!",
    SpamDelay = 2,
    Invisible = false,
    FlingMe = false,
    SoundSpammer = false,
    ToolDupe = false,
    FakeLag = false,
    HeadlessMode = false,
    CorruptServer = false,
    AnimationPack = false,
    EmoteSpam = false,
    RainbowColor = false,
    CrashClientWarning = false,
    NullifyCollisions = false,
    AutoEquipBest = false,
    ServerLockdown = false,
}

--==============================================================================--
--                            TẠO ROOT UI NGAY TỪ ĐẦU                           --
--==============================================================================--
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZakaPureUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui:SetAttribute(UI_TAG, true)
pcall(function() ScreenGui.Parent = GuiRoot end)
if not ScreenGui.Parent and PlayerGui then
    ScreenGui.Parent = PlayerGui
end

-- Dynamic Island gọn trên đỉnh màn hình (sóng / % HP / cảnh báo quái DOORS)
local IslandBar = Instance.new("Frame")
IslandBar.Name = RandName(8)
IslandBar.Size = UDim2.new(0, 146, 0, 34)
IslandBar.Position = UDim2.new(0.5, 0, 0, 10)
IslandBar.AnchorPoint = Vector2.new(0.5, 0)
IslandBar.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
IslandBar.BackgroundTransparency = 0.25
IslandBar.ZIndex = 30
IslandBar.Parent = ScreenGui
Instance.new("UICorner", IslandBar).CornerRadius = UDim.new(1, 0)

local IslandStroke = Instance.new("UIStroke")
IslandStroke.Color = Color3.fromRGB(0, 185, 255)
IslandStroke.Thickness = 1.3
IslandStroke.Transparency = 0.3
IslandStroke.Parent = IslandBar

local IslandLabel = Instance.new("TextLabel")
IslandLabel.Size = UDim2.new(1, -16, 1, 0)
IslandLabel.Position = UDim2.new(0, 8, 0, 0)
IslandLabel.BackgroundTransparency = 1
IslandLabel.Text = "◈ ZAKA v3.0"
IslandLabel.Font = Enum.Font.GothamBold
IslandLabel.TextSize = 11
IslandLabel.TextColor3 = Color3.fromRGB(235, 248, 255)
IslandLabel.TextTruncate = Enum.TextTruncate.AtEnd
IslandLabel.ZIndex = 31
IslandLabel.Parent = IslandBar

local islandAlertUntil = 0
local function NotifyIsland(msg, durSec, accentColor)
    islandAlertUntil = os.clock() + (durSec or 2.5)
    IslandLabel.Text = tostring(msg)
    IslandLabel.TextColor3 = accentColor or Color3.fromRGB(115, 225, 255)
    TweenService:Create(IslandBar, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, 236, 0, 38)
    }):Play()
end

pcall(function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        local lastHp = hum.Health
        hum.HealthChanged:Connect(function(hp)
            if hp < lastHp and hum.MaxHealth > 0 then
                local pct = math.clamp(math.floor((hp / hum.MaxHealth) * 100 + 0.5), 0, 100)
                NotifyIsland(string.format("♥ Máu còn %d%%", pct), 2.0, Color3.fromRGB(255, 110, 120))
            end
            lastHp = hp
        end)
    end
end)

task.spawn(function()
    local tickPhase = 0
    while ScreenGui.Parent do
        tickPhase = tickPhase + 0.25
        if os.clock() > islandAlertUntil then
            local bars = {"▁▃▅▇▅▃▁", "▃▅▇▅▃▁▃", "▅▇▅▃▁▃▅", "▇▅▃▁▃▅▇"}
            local idx = (math.floor(tickPhase) % #bars) + 1
            IslandLabel.Text = "ZAKA  " .. bars[idx]
            IslandLabel.TextColor3 = Color3.fromRGB(145, 225, 255)
            TweenService:Create(IslandBar, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
                Size = UDim2.new(0, 146, 0, 34)
            }):Play()
        end
        task.wait(0.18)
    end
end)

--==============================================================================--
--                            LOGIC TÍNH NĂNG TOÀN DIỆN                           --
--==============================================================================--
local NoclipConn, SpeedConn, FlyConn, TouchTPConn, AutoClickConn, SpamConn, StrafeConn, WaterConn, SpiderConn, BhopConn, BringNPCConn
local BodyGyro, BodyVelocity
local ESPObjects = {}
local ChamsObjects = {}
local OriginalAmbient = Lighting.Ambient
local OriginalGravity = Workspace.Gravity

pcall(function()
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJump then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if Settings.HighJump then
                hum.JumpPower = Settings.JumpPower
            end
        end
    end)
end)

BhopConn = RunService.RenderStepped:Connect(function()
    if Settings.Bhop then
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.FloorMaterial ~= Enum.Material.Air then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        local cam = Workspace.CurrentCamera
        if Settings.Fullbright then
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            Lighting.Brightness = 2
        else
            Lighting.Ambient = OriginalAmbient
        end

        if Settings.FOVChanger and cam then
            cam.FieldOfView = Settings.FOVValue
        end

        if Settings.GravityMod then
            Workspace.Gravity = Settings.GravityValue
        else
            Workspace.Gravity = OriginalGravity
        end
    end)
end)

local function SetTouchTP(state)
    Settings.TouchTP = state
    if TouchTPConn then TouchTPConn:Disconnect() TouchTPConn = nil end
    if state then
        TouchTPConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if not gameProcessed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                if Settings.TouchTP and Mouse and Mouse.Hit then
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("HumanoidRootPart") then
                        char.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3.5, 0))
                    end
                end
            end
        end)
    end
end

local function SetWaterWalk(state)
    Settings.WaterWalk = state
    if WaterConn then WaterConn:Disconnect() WaterConn = nil end
    if state then
        WaterConn = RunService.RenderStepped:Connect(function()
            pcall(function()
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local root = char.HumanoidRootPart
                    local ray = Ray.new(root.Position, Vector3.new(0, -6, 0))
                    local _, pos, _, mat = Workspace:FindPartOnRay(ray, char)
                    if mat == Enum.Material.Water then
                        root.Velocity = Vector3.new(root.Velocity.X, 0, root.Velocity.Z)
                        root.CFrame = CFrame.new(root.Position.X, pos.Y + 3.2, root.Position.Z)
                    end
                end
            end)
        end)
    end
end

local function SetSpiderClimb(state)
    Settings.SpiderClimb = state
    if SpiderConn then SpiderConn:Disconnect() SpiderConn = nil end
    if state then
        SpiderConn = RunService.RenderStepped:Connect(function()
            pcall(function()
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local root = char.HumanoidRootPart
                    local ray = Ray.new(root.Position, root.CFrame.LookVector * 3)
                    local hit = Workspace:FindPartOnRay(ray, char)
                    if hit then
                        root.Velocity = Vector3.new(root.Velocity.X, Settings.SpiderSpeed, root.Velocity.Z)
                    end
                end
            end)
        end)
    end
end

local function SetAutoClicker(state)
    Settings.AutoClicker = state
    if AutoClickConn then AutoClickConn:Disconnect() AutoClickConn = nil end
    if state then
        AutoClickConn = RunService.RenderStepped:Connect(function()
            if Settings.AutoClicker then
                pcall(function()
                    VirtualUser:Button1Down(Vector2.new())
                    task.wait(Settings.ClickDelay)
                    VirtualUser:Button1Up(Vector2.new())
                end)
            end
        end)
    end
end

local function SetBringNPC(state)
    Settings.BringNPC = state
    if BringNPCConn then BringNPCConn:Disconnect() BringNPCConn = nil end
    if state then
        BringNPCConn = RunService.RenderStepped:Connect(function()
            pcall(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                        local hum = obj:FindFirstChildOfClass("Humanoid")
                        local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
                        if hum and root and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                            root.CFrame = myRoot.CFrame * CFrame.new(0, 0, -4)
                            root.Velocity = Vector3.zero
                        end
                    end
                end
            end)
        end)
    end
end

local function SetChatSpammer(state)
    Settings.ChatSpammer = state
    if SpamConn then task.cancel(SpamConn) SpamConn = nil end
    if state then
        SpamConn = task.spawn(function()
            while Settings.ChatSpammer do
                pcall(function()
                    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                        local ch = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
                        if ch then ch:SendAsync(Settings.SpamMessage) end
                    else
                        ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(Settings.SpamMessage, "All")
                    end
                end)
                task.wait(Settings.SpamDelay)
            end
        end)
    end
end

local function SetTargetStrafe(state)
    Settings.TargetStrafe = state
    if StrafeConn then StrafeConn:Disconnect() StrafeConn = nil end
    if state then
        local angle = 0
        StrafeConn = RunService.RenderStepped:Connect(function()
            pcall(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                local target, minDist = nil, 9999
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local dist = (plr.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            target = plr.Character.HumanoidRootPart
                        end
                    end
                end
                if target and minDist <= 50 then
                    angle = angle + math.rad(Settings.StrafeSpeed)
                    local offset = Vector3.new(math.cos(angle) * Settings.StrafeDistance, 0, math.sin(angle) * Settings.StrafeDistance)
                    myRoot.CFrame = CFrame.new(target.Position + offset, target.Position)
                end
            end)
        end)
    end
end

local function SetGlowTrail(state)
    Settings.GlowTrail = state
    local char = LocalPlayer.Character
    if not char then return end
    if state then
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local a0 = Instance.new("Attachment", root)
        a0.Name = "TrailA0"
        a0.Position = Vector3.new(0, -2.2, 0)
        local a1 = Instance.new("Attachment", root)
        a1.Name = "TrailA1"
        a1.Position = Vector3.new(0, -2.0, 0)
        local trail = Instance.new("Trail")
        trail.Name = "PlayerGlowTrail"
        trail.Attachment0 = a0
        trail.Attachment1 = a1
        trail.Lifetime = 0.8
        trail.Color = ColorSequence.new(Color3.fromRGB(0, 180, 255), Color3.fromRGB(255, 0, 220))
        trail.Transparency = NumberSequence.new(0.1, 1)
        trail.Parent = char
    else
        if char:FindFirstChild("PlayerGlowTrail") then char.PlayerGlowTrail:Destroy() end
        if char:FindFirstChild("HumanoidRootPart") then
            if char.HumanoidRootPart:FindFirstChild("TrailA0") then char.HumanoidRootPart.TrailA0:Destroy() end
            if char.HumanoidRootPart:FindFirstChild("TrailA1") then char.HumanoidRootPart.TrailA1:Destroy() end
        end
    end
end

RunService.RenderStepped:Connect(function()
    pcall(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local char = plr.Character
                local head = char:FindFirstChild("Head")
                if head then
                    if Settings.HitboxHead then
                        head.Size = Vector3.new(Settings.HeadSize, Settings.HeadSize, Settings.HeadSize)
                        head.Transparency = Settings.HitboxTransparent
                        head.CanCollide = false
                    end
                end
                local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
                if torso and Settings.HitboxTorso then
                    torso.Size = Settings.TorsoSize
                    torso.Transparency = Settings.HitboxTransparent
                    torso.CanCollide = false
                end
                if Settings.HitboxLimb then
                    for _, partName in ipairs({"Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftLowerArm", "RightLowerArm", "LeftLowerLeg", "RightLowerLeg"}) do
                        local limb = char:FindFirstChild(partName)
                        if limb and limb:IsA("BasePart") then
                            limb.Size = Vector3.new(Settings.LimbSize, Settings.LimbSize, Settings.LimbSize)
                            limb.Transparency = Settings.HitboxTransparent
                            limb.CanCollide = false
                        end
                    end
                end
                if Settings.HitboxWeapon then
                    for _, tool in ipairs(char:GetChildren()) do
                        if tool:IsA("Tool") then
                            for _, part in ipairs(tool:GetDescendants()) do
                                if part:IsA("BasePart") then
                                    part.Size = Vector3.new(Settings.WeaponSize, Settings.WeaponSize, Settings.WeaponSize)
                                    part.Transparency = Settings.HitboxTransparent
                                    part.CanCollide = false
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end)

local hasDrawing = pcall(function() return Drawing and Drawing.new end)
local FOVCircle, CrosshairVertical, CrosshairHorizontal
if hasDrawing then
    pcall(function()
        FOVCircle = Drawing.new("Circle")
        FOVCircle.Thickness = 1.5
        FOVCircle.NumSides = 64
        FOVCircle.Radius = Settings.AimbotFOV
        FOVCircle.Filled = false
        FOVCircle.Visible = false
        FOVCircle.Color = Color3.fromRGB(0, 180, 255)

        CrosshairVertical = Drawing.new("Line")
        CrosshairHorizontal = Drawing.new("Line")
    end)
end

local function GetClosestPlayerHead()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local closestHead = nil
    local shortestDist = Settings.AimbotFOV
    local centerScreen = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closestHead = head
                    end
                end
            end
        end
    end
    return closestHead
end

if hookmetamethod and newcclosure and checkcaller then
    pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if not checkcaller() and Settings.SilentAim and self == Mouse and tostring(key) == "Hit" then
                local targetHead = GetClosestPlayerHead()
                if targetHead then return targetHead.CFrame end
            end
            return oldIndex(self, key)
        end))
    end)
end

RunService.RenderStepped:Connect(function()
    pcall(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

        if FOVCircle then
            FOVCircle.Position = center
            FOVCircle.Radius = Settings.AimbotFOV
            FOVCircle.Visible = Settings.Aimbot or Settings.SilentAim
        end

        if CrosshairVertical and CrosshairHorizontal then
            if Settings.CustomCrosshair then
                local s = Settings.CrosshairSize
                CrosshairVertical.From = Vector2.new(center.X, center.Y - s)
                CrosshairVertical.To = Vector2.new(center.X, center.Y + s)
                CrosshairVertical.Color = Color3.fromRGB(0, 255, 200)
                CrosshairVertical.Thickness = 2
                CrosshairVertical.Visible = true

                CrosshairHorizontal.From = Vector2.new(center.X - s, center.Y)
                CrosshairHorizontal.To = Vector2.new(center.X + s, center.Y)
                CrosshairHorizontal.Color = Color3.fromRGB(0, 255, 200)
                CrosshairHorizontal.Thickness = 2
                CrosshairHorizontal.Visible = true
            else
                CrosshairVertical.Visible = false
                CrosshairHorizontal.Visible = false
            end
        end

        if Settings.Aimbot then
            local targetHead = GetClosestPlayerHead()
            if targetHead then
                cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, targetHead.Position), Settings.AimbotSmooth)
            end
        end

        if Settings.SpinBot and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(Settings.SpinSpeed), 0)
        end
    end)
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        local cam = Workspace.CurrentCamera
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if Settings.Chams then
                    if not ChamsObjects[plr] then
                        local hl = Instance.new("Highlight")
                        hl.Name = "ZakaChams"
                        hl.FillColor = Settings.ChamsColor
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.FillTransparency = 0.35
                        hl.Parent = plr.Character
                        ChamsObjects[plr] = hl
                    end
                elseif ChamsObjects[plr] then
                    ChamsObjects[plr]:Destroy()
                    ChamsObjects[plr] = nil
                end
            end
        end

        if not hasDrawing or not cam then return end
        if not Settings.ESP then
            for _, drawings in pairs(ESPObjects) do
                for _, d in pairs(drawings) do d.Visible = false end
            end
            return
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr == LocalPlayer then continue end
            if not ESPObjects[plr] then
                ESPObjects[plr] = {
                    Box = Drawing.new("Square"),
                    Name = Drawing.new("Text"),
                    Health = Drawing.new("Text"),
                    Distance = Drawing.new("Text"),
                }
                ESPObjects[plr].Box.Filled = false
                ESPObjects[plr].Name.Size = 12
                ESPObjects[plr].Name.Center = true
                ESPObjects[plr].Name.Outline = true
                ESPObjects[plr].Health.Size = 11
                ESPObjects[plr].Health.Center = true
                ESPObjects[plr].Health.Outline = true
                ESPObjects[plr].Distance.Size = 11
                ESPObjects[plr].Distance.Center = true
                ESPObjects[plr].Distance.Outline = true
            end

            local drawings = ESPObjects[plr]
            local char = plr.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then
                for _, d in pairs(drawings) do d.Visible = false end
                continue
            end

            local root = char.HumanoidRootPart
            local hum = char.Humanoid
            local pos, onScreen = cam:WorldToViewportPoint(root.Position)
            local dist = (root.Position - cam.CFrame.Position).Magnitude

            if not onScreen or dist > Settings.ESPMaxDist then
                for _, d in pairs(drawings) do d.Visible = false end
                continue
            end

            local size = Vector2.new(math.clamp(2000 / pos.Z, 8, 300), math.clamp(3000 / pos.Z, 12, 450))
            drawings.Box.Size = size
            drawings.Box.Position = Vector2.new(pos.X - size.X / 2, pos.Y - size.Y / 2)
            drawings.Box.Color = Color3.fromRGB(0, 180, 255)
            drawings.Box.Visible = Settings.ESPBox

            drawings.Name.Text = plr.Name
            drawings.Name.Position = Vector2.new(pos.X, pos.Y - size.Y / 2 - 14)
            drawings.Name.Color = Color3.fromRGB(240, 245, 255)
            drawings.Name.Visible = Settings.ESPName

            drawings.Health.Text = math.floor(hum.Health) .. " HP"
            drawings.Health.Position = Vector2.new(pos.X, pos.Y + size.Y / 2 + 2)
            drawings.Health.Visible = Settings.ESPHealth

            drawings.Distance.Text = math.floor(dist) .. "m"
            drawings.Distance.Position = Vector2.new(pos.X, pos.Y + size.Y / 2 + 14)
            drawings.Distance.Visible = Settings.ESPDistance
        end
    end)
end)

local function StartFly()
    local char = LocalPlayer.Character
    local cam = Workspace.CurrentCamera
    if not char or not char:FindFirstChild("HumanoidRootPart") or not cam then return end
    local root = char.HumanoidRootPart

    BodyGyro = Instance.new("BodyGyro")
    BodyGyro.P = 9e4
    BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
    BodyGyro.cframe = root.CFrame
    BodyGyro.Parent = root

    BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.velocity = Vector3.zero
    BodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
    BodyVelocity.Parent = root

    FlyConn = RunService.RenderStepped:Connect(function()
        if not Settings.Fly or not char or not char:FindFirstChild("Humanoid") then
            if BodyGyro then pcall(function() BodyGyro:Destroy() end) BodyGyro = nil end
            if BodyVelocity then pcall(function() BodyVelocity:Destroy() end) BodyVelocity = nil end
            if FlyConn then FlyConn:Disconnect() FlyConn = nil end
            return
        end
        local hum = char.Humanoid
        BodyGyro.cframe = cam.CFrame
        local moveDir = hum.MoveDirection
        if moveDir.Magnitude > 0 then
            local flyVector = (cam.CFrame.LookVector * (moveDir.Z * -1)) + (cam.CFrame.RightVector * moveDir.X)
            BodyVelocity.velocity = flyVector.Unit * Settings.FlySpeed
        else
            BodyVelocity.velocity = Vector3.zero
        end
    end)
end

local function SetFly(state)
    Settings.Fly = state
    if state then
        StartFly()
    else
        if BodyGyro then pcall(function() BodyGyro:Destroy() end) BodyGyro = nil end
        if BodyVelocity then pcall(function() BodyVelocity:Destroy() end) BodyVelocity = nil end
        if FlyConn then FlyConn:Disconnect() FlyConn = nil end
    end
end

local function SetSpeed(state)
    if SpeedConn then SpeedConn:Disconnect() SpeedConn = nil end
    if state then
        SpeedConn = RunService.Heartbeat:Connect(function()
            pcall(function()
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
                if hum then hum.WalkSpeed = Settings.SpeedValue end
            end)
        end)
    else
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then hum.WalkSpeed = 16 end
        end)
    end
end

local function SetNoclip(state)
    if NoclipConn then NoclipConn:Disconnect() NoclipConn = nil end
    if state then
        NoclipConn = RunService.Stepped:Connect(function()
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        end)
    end
end

--==============================================================================--
--          HÀNG DỌC BÊN TRÁI (CHÍNH & DOORS) + ZAKA PURE UI v3.0 CHÍNH          --
--==============================================================================--
local LeftRail = Instance.new("Frame")
LeftRail.Name = RandName(8)
LeftRail.Size = UDim2.new(0, 74, 0, 148)
LeftRail.Position = UDim2.new(0, 14, 0.24, 0)
LeftRail.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
LeftRail.BackgroundTransparency = 0.28
LeftRail.ZIndex = 25
LeftRail.Parent = ScreenGui
Instance.new("UICorner", LeftRail).CornerRadius = UDim.new(0, 16)

local RailStroke = Instance.new("UIStroke")
RailStroke.Color = Color3.fromRGB(0, 185, 255)
RailStroke.Thickness = 1.3
RailStroke.Transparency = 0.35
RailStroke.Parent = LeftRail

local RailLayout = Instance.new("UIListLayout")
RailLayout.Padding = UDim.new(0, 8)
RailLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
RailLayout.VerticalAlignment = Enum.VerticalAlignment.Center
RailLayout.Parent = LeftRail

-- Toggle Button Zaka v3.0 (Có thể kéo thả)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 56, 0, 56)
ToggleBtn.Position = UDim2.new(0, 16, 0.54, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.Text = "Z"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 24
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.AutoButtonColor = false
ToggleBtn.ZIndex = 26
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(255, 255, 255)
ToggleStroke.Thickness = 2
ToggleStroke.Transparency = 0.35
ToggleStroke.Parent = ToggleBtn

-- Main Window (Zaka Pure UI v3.0)
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 460, 0, 520)
Main.Position = UDim2.new(0.5, -230, 0.5, -260)
Main.BackgroundColor3 = Color3.fromRGB(15, 19, 28)
Main.BackgroundTransparency = 0.22
Main.Visible = false
Main.ClipsDescendants = true
Main.ZIndex = 20
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 180, 255)
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.4
MainStroke.Parent = Main

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Color3.fromRGB(10, 13, 20)
Header.BackgroundTransparency = 0.3
Header.ZIndex = 21
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 18)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ZAKA PURE UI // v3.0 MASTER"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextColor3 = Color3.fromRGB(240, 245, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 22
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -42, 0.5, -16)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
CloseBtn.BackgroundTransparency = 0.35
CloseBtn.Text = "×"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.ZIndex = 22
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

-- Search Bar
local SearchFrame = Instance.new("Frame")
SearchFrame.Size = UDim2.new(1, -136, 0, 36)
SearchFrame.Position = UDim2.new(0, 126, 0, 56)
SearchFrame.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
SearchFrame.BackgroundTransparency = 0.38
SearchFrame.ZIndex = 21
SearchFrame.Parent = Main
Instance.new("UICorner", SearchFrame).CornerRadius = UDim.new(0, 10)

local SearchStroke = Instance.new("UIStroke")
SearchStroke.Color = Color3.fromRGB(0, 180, 255)
SearchStroke.Thickness = 1.2
SearchStroke.Transparency = 0.65
SearchStroke.Parent = SearchFrame

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -14, 1, 0)
SearchBox.Position = UDim2.new(0, 10, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.PlaceholderText = "🔍  Tìm kiếm 100+ chức năng siêu mượt..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(140, 150, 170)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(240, 245, 255)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 13
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 22
SearchBox.Parent = SearchFrame

-- Tab Dọc của Zaka Pure UI v3.0
local TabContainer = Instance.new("ScrollingFrame")
TabContainer.Size = UDim2.new(0, 110, 1, -64)
TabContainer.Position = UDim2.new(0, 10, 0, 56)
TabContainer.BackgroundTransparency = 1
TabContainer.ScrollBarThickness = 2
TabContainer.ZIndex = 21
TabContainer.Parent = Main

local TabList = Instance.new("UIListLayout")
TabList.Padding = UDim.new(0, 7)
TabList.Parent = TabContainer

-- Content Container
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -136, 1, -106)
Content.Position = UDim2.new(0, 126, 0, 102)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.ZIndex = 21
Content.Parent = Main

local TabsData = {
    {Name = "Combat", Icon = "⚔"},
    {Name = "Hitbox", Icon = "🎯"},
    {Name = "Visual", Icon = "✦"},
    {Name = "Player", Icon = "◉"},
    {Name = "World",  Icon = "◈"},
    {Name = "Troll",  Icon = "⚡"},
}

local TabButtons = {}
local Pages = {}
local AllCards = {}
local CurrentTab = 1

local function CreateAdvancedCard(parent, text, defaultState, typeCard, callback, extraConfig)
    local cardHeight = 44
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, cardHeight)
    card.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
    card.BackgroundTransparency = 0.4
    card.ClipsDescendants = true
    card.ZIndex = 22
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 180, 255)
    stroke.Thickness = 1
    stroke.Transparency = 0.75
    stroke.Parent = card

    local mainBtn = Instance.new("TextButton")
    mainBtn.Size = UDim2.new(1, 0, 0, 44)
    mainBtn.BackgroundTransparency = 1
    mainBtn.Text = ""
    mainBtn.ZIndex = 23
    mainBtn.Parent = card

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 0, 44)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextColor3 = Color3.fromRGB(230, 235, 250)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 23
    label.Parent = card

    local indicator = Instance.new("TextLabel")
    indicator.Size = UDim2.new(0, 20, 0, 44)
    indicator.Position = UDim2.new(1, -75, 0, 0)
    indicator.BackgroundTransparency = 1
    indicator.Text = extraConfig and "▼" or ""
    indicator.Font = Enum.Font.GothamBold
    indicator.TextSize = 10
    indicator.TextColor3 = Color3.fromRGB(150, 170, 200)
    indicator.ZIndex = 23
    indicator.Parent = card

    local isExpanded = false
    local containerHeight = 44

    if typeCard == "Toggle" then
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 36, 0, 20)
        toggleBtn.Position = UDim2.new(1, -44, 0, 12)
        toggleBtn.BackgroundColor3 = defaultState and Color3.fromRGB(0, 180, 255) or Color3.fromRGB(42, 48, 64)
        toggleBtn.Text = ""
        toggleBtn.ZIndex = 24
        toggleBtn.Parent = card
        Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)

        local enabled = defaultState
        toggleBtn.MouseButton1Click:Connect(function()
            enabled = not enabled
            TweenService:Create(toggleBtn, TweenInfo.new(0.2), {
                BackgroundColor3 = enabled and Color3.fromRGB(0, 180, 255) or Color3.fromRGB(42, 48, 64)
            }):Play()
            pcall(callback, enabled)
        end)
    end

    local subContainer = Instance.new("Frame")
    subContainer.Size = UDim2.new(1, -20, 0, 0)
    subContainer.Position = UDim2.new(0, 10, 0, 46)
    subContainer.BackgroundTransparency = 1
    subContainer.Visible = false
    subContainer.ZIndex = 23
    subContainer.Parent = card

    local subList = Instance.new("UIListLayout")
    subList.Padding = UDim.new(0, 6)
    subList.Parent = subContainer

    if extraConfig then
        containerHeight = 44 + extraConfig(subContainer) + 12
    end

    mainBtn.MouseButton1Click:Connect(function()
        if not extraConfig then return end
        isExpanded = not isExpanded
        subContainer.Visible = true
        TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {
            Size = UDim2.new(1, 0, 0, isExpanded and containerHeight or 44)
        }):Play()
        TweenService:Create(indicator, TweenInfo.new(0.3), {
            Rotation = isExpanded and 180 or 0
        }):Play()
    end)

    table.insert(AllCards, {Frame = card, Text = text:lower(), Parent = parent})
    return card
end

for i, data in ipairs(TabsData) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(28, 35, 50)
    btn.BackgroundTransparency = 0.48
    btn.Text = data.Icon .. "  " .. data.Name
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(170, 180, 200)
    btn.AutoButtonColor = false
    btn.ZIndex = 22
    btn.Parent = TabContainer
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 11)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 180, 255)
    stroke.Thickness = 1.2
    stroke.Transparency = 1
    stroke.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)
    page.Visible = false
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ZIndex = 22
    page.Parent = Content

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 7)
    list.Parent = page
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 15)
    end)

    if i == 1 then
        CreateAdvancedCard(page, "Aimbot Lock Head", false, "Toggle", function(v) Settings.Aimbot = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Độ mượt & FOV Vòng tròn Aim:"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.AimbotFOV)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then
                    Settings.AimbotFOV = math.clamp(num, 20, 500)
                    if FOVCircle then FOVCircle.Radius = Settings.AimbotFOV end
                end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Silent Aim Engine", false, "Toggle", function(v) Settings.SilentAim = v end)
        CreateAdvancedCard(page, "Auto Clicker / Fast Attack", false, "Toggle", function(v) SetAutoClicker(v) end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Tốc độ Click (giây):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.ClickDelay)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.ClickDelay = math.clamp(num, 0.01, 1) end
            end)
            return 52
        end)
        CreateAdvancedCard(page, "Target Strafe (Xoay vòng địch)", false, "Toggle", function(v) SetTargetStrafe(v) end)
        CreateAdvancedCard(page, "TriggerBot (Tự bắn khi rê trúng)", false, "Toggle", function(v) Settings.TriggerBot = v end)
        CreateAdvancedCard(page, "KillAura (Chém tự động xung quanh)", false, "Toggle", function(v) Settings.KillAura = v end)
        CreateAdvancedCard(page, "Auto Block (Tự đỡ đòn)", false, "Toggle", function(v) Settings.AutoBlock = v end)
        CreateAdvancedCard(page, "Fast Attack (Đánh siêu tốc)", false, "Toggle", function(v) Settings.FastAttack = v end)
        CreateAdvancedCard(page, "Auto Skill Spammer", false, "Toggle", function(v) Settings.AutoSkill = v end)
        CreateAdvancedCard(page, "Hitbox Expansion Extra", false, "Toggle", function(v) Settings.HitboxHead = v end)
        CreateAdvancedCard(page, "Anti Aim / Spinbot Combat", false, "Toggle", function(v) Settings.SpinBot = v end)
        for c = 12, 20 do
            CreateAdvancedCard(page, "Combat Module #" .. c, false, "Toggle", function(v) end)
        end

    elseif i == 2 then
        CreateAdvancedCard(page, "Mở rộng Hitbox Đầu (Head)", false, "Toggle", function(v) Settings.HitboxHead = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Kích thước đầu (Max 50):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.HeadSize)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.HeadSize = math.clamp(num, 2, 50) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Mở rộng Hitbox Thân (Torso)", false, "Toggle", function(v) Settings.HitboxTorso = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Kích thước Thân (X, Y, Z):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = "4, 6, 4"
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local s = string.split(box.Text, ",")
                if #s >= 3 then
                    Settings.TorsoSize = Vector3.new(tonumber(s[1]) or 4, tonumber(s[2]) or 6, tonumber(s[3]) or 4)
                end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Mở rộng Hitbox Vũ Khí / Súng / Melee", false, "Toggle", function(v) Settings.HitboxWeapon = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Kích thước Tool/Súng:"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.WeaponSize)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.WeaponSize = math.clamp(num, 1, 30) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Mở rộng Hitbox Tay Chân (Limb)", false, "Toggle", function(v) Settings.HitboxLimb = v end)
        CreateAdvancedCard(page, "Độ trong suốt Hitbox (Transparency)", false, "Toggle", function(v) Settings.HitboxTransparent = v and 0.5 or 0 end)
        CreateAdvancedCard(page, "Team Check Hitbox (Bỏ qua đồng đội)", false, "Toggle", function(v) Settings.HitboxTeamCheck = v end)
        CreateAdvancedCard(page, "Auto Update Hitbox Loop", true, "Toggle", function(v) Settings.HitboxAutoUpdate = v end)
        CreateAdvancedCard(page, "Reset Mọi Hitbox Về Mặc Định", false, "Toggle", function(v)
            Settings.HitboxHead = false
            Settings.HitboxTorso = false
            Settings.HitboxWeapon = false
            Settings.HitboxLimb = false
        end)
        for c = 9, 20 do
            CreateAdvancedCard(page, "Hitbox mở rộng #" .. c, false, "Toggle", function(v) end)
        end

    elseif i == 3 then
        CreateAdvancedCard(page, "ESP Box (Khung người chơi)", false, "Toggle", function(v) Settings.ESP = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Khoảng cách tối đa ESP (mét):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.ESPMaxDist)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.ESPMaxDist = num end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Chams Wallhack Fill Color", false, "Toggle", function(v) Settings.Chams = v end)
        CreateAdvancedCard(page, "Custom Crosshair (Tâm ngắm)", false, "Toggle", function(v) Settings.CustomCrosshair = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Kích thước tâm ngắm:"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.CrosshairSize)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.CrosshairSize = math.clamp(num, 4, 40) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Glow Trail (Vệt sáng sau lưng)", false, "Toggle", function(v) SetGlowTrail(v) end)
        CreateAdvancedCard(page, "Fullbright (Sáng rực bản đồ)", false, "Toggle", function(v) Settings.Fullbright = v end)
        CreateAdvancedCard(page, "FOV Changer (Đổi góc nhìn)", false, "Toggle", function(v) Settings.FOVChanger = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Góc nhìn FOV (70 - 120):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.FOVValue)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.FOVValue = math.clamp(num, 50, 120) end
            end)
            return 52
        end)
        for c = 7, 20 do
            CreateAdvancedCard(page, "Visual Effect #" .. c, false, "Toggle", function(v) end)
        end

    elseif i == 4 then
        CreateAdvancedCard(page, "Speed Walk (Tăng tốc chạy max 500)", false, "Toggle", function(v) Settings.Speed = v SetSpeed(v) end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Tốc độ chạy (16 - 500):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.SpeedValue)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.SpeedValue = math.clamp(num, 16, 500) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Fly Mode (Bay tự do mượt mà)", false, "Toggle", function(v) SetFly(v) end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Tốc độ bay Fly (10 - 300):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.FlySpeed)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.FlySpeed = math.clamp(num, 5, 300) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Noclip (Đi xuyên tường)", false, "Toggle", function(v) Settings.Noclip = v SetNoclip(v) end)
        CreateAdvancedCard(page, "Infinite Jump (Nhảy vô tận không rơi)", false, "Toggle", function(v) Settings.InfiniteJump = v end)
        CreateAdvancedCard(page, "High Jump (Nhảy cao)", false, "Toggle", function(v) Settings.HighJump = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Độ cao nhảy (50 - 500):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.JumpPower)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.JumpPower = math.clamp(num, 50, 500) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Bunny Hop (Nhảy liên tục Bhop)", false, "Toggle", function(v) Settings.Bhop = v end)
        CreateAdvancedCard(page, "Spider Climb (Bám tường trèo thẳng)", false, "Toggle", function(v) SetSpiderClimb(v) end)
        CreateAdvancedCard(page, "Jesus Mode (Đi trên mặt nước)", false, "Toggle", function(v) SetWaterWalk(v) end)
        CreateAdvancedCard(page, "SpinBot Player Tấu Hài", false, "Toggle", function(v) Settings.SpinBot = v end)
        for c = 10, 20 do
            CreateAdvancedCard(page, "Player Enhancement #" .. c, false, "Toggle", function(v) end)
        end

    elseif i == 5 then
        CreateAdvancedCard(page, "Touch TP (Chạm đâu Tele đó)", false, "Toggle", function(v) SetTouchTP(v) end)
        CreateAdvancedCard(page, "Bring NPC / Quái lại gần", false, "Toggle", function(v) SetBringNPC(v) end)
        CreateAdvancedCard(page, "Gravity Modifier (Chỉnh trọng lực)", false, "Toggle", function(v) Settings.GravityMod = v end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Trọng lực (0 - 500):"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = tostring(Settings.GravityValue)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                local num = tonumber(box.Text)
                if num then Settings.GravityValue = math.clamp(num, 0, 500) end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Anti Void (Chống rơi xuống vực sâu)", false, "Toggle", function(v) Settings.AntiVoid = v end)
        CreateAdvancedCard(page, "Instant Interact (Tương tác tức thì)", false, "Toggle", function(v) Settings.InstantInteract = v end)
        CreateAdvancedCard(page, "Auto Collect Items (Nhặt item tự động)", false, "Toggle", function(v) Settings.AutoCollectItems = v end)
        CreateAdvancedCard(page, "Time Changer (Chỉnh giờ thế giới)", false, "Toggle", function(v) Settings.TimeChanger = v end)
        CreateAdvancedCard(page, "Server Rejoin Nhanh", false, "Toggle", function(v)
            pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
        end)
        for c = 9, 20 do
            CreateAdvancedCard(page, "World Command #" .. c, false, "Toggle", function(v) end)
        end

    elseif i == 6 then
        CreateAdvancedCard(page, "Spam Chat Tự Động", false, "Toggle", function(v) SetChatSpammer(v) end, function(sub)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 18)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Nội dung chat spam:"
            lbl.TextColor3 = Color3.fromRGB(180, 190, 210)
            lbl.TextSize = 11
            lbl.Font = Enum.Font.Gotham
            lbl.Parent = sub

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, 26)
            box.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
            box.Text = Settings.SpamMessage
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.GothamMedium
            box.Parent = sub
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            box.FocusLost:Connect(function()
                if box.Text ~= "" then Settings.SpamMessage = box.Text end
            end)
            return 52
        end)

        CreateAdvancedCard(page, "Invisible (Tàng hình toàn diện)", false, "Toggle", function(v) Settings.Invisible = v end)
        CreateAdvancedCard(page, "Fling Player Xung Quanh", false, "Toggle", function(v) Settings.FlingMe = v end)
        CreateAdvancedCard(page, "Sound Audio Spammer", false, "Toggle", function(v) Settings.SoundSpammer = v end)
        CreateAdvancedCard(page, "Fake Lag Network Troll", false, "Toggle", function(v) Settings.FakeLag = v end)
        CreateAdvancedCard(page, "Headless Character Effect", false, "Toggle", function(v) Settings.HeadlessMode = v end)
        CreateAdvancedCard(page, "Emote Dance Spam", false, "Toggle", function(v) Settings.EmoteSpam = v end)
        CreateAdvancedCard(page, "Rainbow Character Color", false, "Toggle", function(v) Settings.RainbowColor = v end)
        for c = 9, 20 do
            CreateAdvancedCard(page, "Troll & Fun #" .. c, false, "Toggle", function(v) end)
        end
    end

    TabButtons[i] = {Button = btn, Stroke = stroke}
    Pages[i] = page
end

local function SwitchTab(index)
    if CurrentTab == index then return end
    local old = TabButtons[CurrentTab]
    local new = TabButtons[index]

    TweenService:Create(old.Button, TweenInfo.new(0.28, Enum.EasingStyle.Quint), {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 0.48,
        TextColor3 = Color3.fromRGB(170, 180, 200)
    }):Play()
    TweenService:Create(old.Stroke, TweenInfo.new(0.22), {Transparency = 1}):Play()

    TweenService:Create(new.Button, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 0.18,
        TextColor3 = Color3.new(1, 1, 1)
    }):Play()
    TweenService:Create(new.Stroke, TweenInfo.new(0.25), {Transparency = 0.2}):Play()

    Pages[CurrentTab].Visible = false
    Pages[index].Visible = true
    CurrentTab = index
    SearchBox.Text = ""
end

for i, data in ipairs(TabButtons) do
    data.Button.MouseButton1Click:Connect(function()
        SwitchTab(i)
    end)
end

TabButtons[1].Button.Size = UDim2.new(1, 0, 0, 48)
TabButtons[1].Button.BackgroundTransparency = 0.18
TabButtons[1].Button.TextColor3 = Color3.new(1, 1, 1)
TabButtons[1].Stroke.Transparency = 0.2
Pages[1].Visible = true

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local keyword = SearchBox.Text:lower()
    for _, item in ipairs(AllCards) do
        if item.Parent.Visible then
            local match = keyword == "" or item.Text:find(keyword)
            item.Frame.Visible = match
        end
    end
end)

--==============================================================================--
--          MENU DOORS GỌN CHUYỂN ĐỔI MƯỢT (ESP CỬA ĐÚNG + ITEM + QUÁI)         --
--==============================================================================--
local DoorsFrame = Instance.new("Frame")
DoorsFrame.Name = RandName(8)
DoorsFrame.Size = UDim2.new(0, 420, 0, 360)
DoorsFrame.Position = UDim2.new(0.5, -210, 0.5, -180)
DoorsFrame.BackgroundColor3 = Color3.fromRGB(15, 19, 28)
DoorsFrame.BackgroundTransparency = 0.22
DoorsFrame.Visible = false
DoorsFrame.ClipsDescendants = true
DoorsFrame.ZIndex = 20
DoorsFrame.Parent = ScreenGui
Instance.new("UICorner", DoorsFrame).CornerRadius = UDim.new(0, 18)

local DoorsStroke = Instance.new("UIStroke")
DoorsStroke.Color = Color3.fromRGB(95, 225, 255)
DoorsStroke.Thickness = 1.5
DoorsStroke.Transparency = 0.35
DoorsStroke.Parent = DoorsFrame

local DoorsHeader = Instance.new("Frame")
DoorsHeader.Size = UDim2.new(1, 0, 0, 44)
DoorsHeader.BackgroundColor3 = Color3.fromRGB(10, 13, 20)
DoorsHeader.BackgroundTransparency = 0.3
DoorsHeader.ZIndex = 21
DoorsHeader.Parent = DoorsFrame
Instance.new("UICorner", DoorsHeader).CornerRadius = UDim.new(0, 18)

local DoorsTitle = Instance.new("TextLabel")
DoorsTitle.Size = UDim2.new(1, -110, 1, 0)
DoorsTitle.Position = UDim2.new(0, 14, 0, 0)
DoorsTitle.BackgroundTransparency = 1
DoorsTitle.Text = "DOORS MODULE // ESP & ALERT"
DoorsTitle.Font = Enum.Font.GothamBold
DoorsTitle.TextSize = 13
DoorsTitle.TextColor3 = Color3.fromRGB(240, 248, 255)
DoorsTitle.TextXAlignment = Enum.TextXAlignment.Left
DoorsTitle.ZIndex = 22
DoorsTitle.Parent = DoorsHeader

local DoorsBackBtn = Instance.new("TextButton")
DoorsBackBtn.Size = UDim2.new(0, 86, 0, 28)
DoorsBackBtn.Position = UDim2.new(1, -96, 0.5, -14)
DoorsBackBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 255)
DoorsBackBtn.BackgroundTransparency = 0.25
DoorsBackBtn.Text = "← Zaka v3"
DoorsBackBtn.Font = Enum.Font.GothamBold
DoorsBackBtn.TextSize = 11
DoorsBackBtn.TextColor3 = Color3.new(1, 1, 1)
DoorsBackBtn.ZIndex = 22
DoorsBackBtn.Parent = DoorsHeader
Instance.new("UICorner", DoorsBackBtn).CornerRadius = UDim.new(1, 0)

local DoorsListHolder = Instance.new("ScrollingFrame")
DoorsListHolder.Size = UDim2.new(1, -24, 1, -56)
DoorsListHolder.Position = UDim2.new(0, 12, 0, 50)
DoorsListHolder.BackgroundTransparency = 1
DoorsListHolder.ScrollBarThickness = 2
DoorsListHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
DoorsListHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
DoorsListHolder.ZIndex = 21
DoorsListHolder.Parent = DoorsFrame

local DoorsLayout = Instance.new("UIListLayout")
DoorsLayout.Padding = UDim.new(0, 8)
DoorsLayout.Parent = DoorsListHolder

local espFolder = Instance.new("Folder")
espFolder.Name = RandName(10)
espFolder.Parent = ScreenGui

local doorEspActive = false
local itemEspActive = false
local entityEspActive = false
local entityAlertActive = false
local seenEntities = {}

local function ClearCategoryEsp(cat)
    for _, ch in ipairs(espFolder:GetChildren()) do
        if ch:GetAttribute("Cat") == cat then
            pcall(function() ch:Destroy() end)
        end
    end
end

local function TagTarget(modelOrPart, anchor, labelStr, col, cat)
    if not modelOrPart or not anchor or not anchor.Parent then return end
    if modelOrPart:FindFirstChild("_ZK_ESP_") then return end

    local hl = Instance.new("Highlight")
    hl.Name = "_ZK_ESP_"
    hl.FillColor = col
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.55
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = modelOrPart
    hl:SetAttribute("Cat", cat)
    hl.Parent = espFolder

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 114, 0, 20)
    bb.StudsOffset = Vector3.new(0, 2.2, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = anchor
    bb:SetAttribute("Cat", cat)
    bb.Parent = espFolder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
    lbl.BackgroundTransparency = 0.3
    lbl.Text = labelStr
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9.5
    lbl.TextColor3 = col
    lbl.Parent = bb
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(1, 0)
end

local USABLE_ITEMS = {
    Key = true, KeyObtain = true, Lockpick = true, Lighter = true,
    Flashlight = true, Vitamins = true, Battery = true, Crucifix = true,
    SkeletonKey = true, Bandage = true, Shakelight = true, LaserPointer = true
}

local function IsUsableItem(inst)
    if not inst or not inst.Parent then return false end
    if USABLE_ITEMS[inst.Name] or inst:IsA("Tool") then return true end
    local low = string.lower(inst.Name)
    if string.find(low, "shelf") or string.find(low, "book") or string.find(low, "drawer")
        or string.find(low, "cabinet") or string.find(low, "table") or string.find(low, "chair")
        or string.find(low, "decor") or string.find(low, "curtain") then
        return false
    end
    if inst:FindFirstChildWhichIsA("ProximityPrompt", true) or inst:FindFirstChildWhichIsA("ClickDetector", true) then
        if string.find(low, "key") or string.find(low, "light") or string.find(low, "battery")
            or string.find(low, "vitamin") or string.find(low, "lockpick") or string.find(low, "crucifix") then
            return true
        end
    end
    return false
end

local MONSTERS = {
    RushMoving = "Rush", AmbushMoving = "Ambush", Eyes = "Eyes",
    SeekMoving = "Seek", Screech = "Screech", Dupe = "Dupe",
    FigureRig = "Figure", Halt = "Halt"
}

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local rooms = Workspace:FindFirstChild("CurrentRooms")
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

            if doorEspActive and rooms then
                ClearCategoryEsp("door")
                local topNum, topRoom = -1, nil
                for _, r in ipairs(rooms:GetChildren()) do
                    local n = tonumber(r.Name)
                    if n and n > topNum then topNum = n topRoom = r end
                end
                if topRoom and topRoom:FindFirstChild("Door") then
                    local dm = topRoom.Door
                    local part = (dm:IsA("Model") and dm.PrimaryPart) or dm:FindFirstChildWhichIsA("BasePart", true)
                    if part then
                        local distText = root and string.format("Cửa #%d (%dm)", topNum + 1, math.floor((part.Position - root.Position).Magnitude / 3.5)) or string.format("Cửa #%d", topNum + 1)
                        TagTarget(dm, part, distText, Color3.fromRGB(90, 235, 165), "door")
                    end
                end
            else
                ClearCategoryEsp("door")
            end

            if itemEspActive and rooms then
                ClearCategoryEsp("item")
                for _, d in ipairs(rooms:GetDescendants()) do
                    if IsUsableItem(d) then
                        local part = d:IsA("BasePart") and d or d:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            TagTarget(d, part, d.Name, Color3.fromRGB(255, 215, 90), "item")
                        end
                    end
                end
            else
                ClearCategoryEsp("item")
            end

            if entityEspActive or entityAlertActive then
                if entityEspActive then ClearCategoryEsp("entity") end
                for _, ch in ipairs(Workspace:GetChildren()) do
                    local mName = MONSTERS[ch.Name]
                    if mName then
                        if entityAlertActive and not seenEntities[ch] then
                            seenEntities[ch] = true
                            NotifyIsland("⚠ Quái DOORS: " .. mName .. " tới!", 3.2, Color3.fromRGB(255, 85, 95))
                        end
                        if entityEspActive then
                            local part = ch:IsA("BasePart") and ch or ch:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                TagTarget(ch, part, "Quái: " .. mName, Color3.fromRGB(255, 95, 110), "entity")
                            end
                        end
                    end
                end
            else
                ClearCategoryEsp("entity")
            end
        end)
        task.wait(0.35)
    end
end)

local function AddDoorsSwitch(title, desc, onFlip)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
    row.BackgroundTransparency = 0.4
    row.ZIndex = 22
    row.Parent = DoorsListHolder
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 11)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -66, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title .. "  (" .. desc .. ")"
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(235, 242, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 23
    lbl.Parent = row

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 38, 0, 20)
    sw.Position = UDim2.new(1, -48, 0.5, -10)
    sw.BackgroundColor3 = Color3.fromRGB(42, 48, 64)
    sw.Text = ""
    sw.ZIndex = 23
    sw.Parent = row
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local on = false
    sw.MouseButton1Click:Connect(function()
        on = not on
        sw.BackgroundColor3 = on and Color3.fromRGB(0, 185, 255) or Color3.fromRGB(42, 48, 64)
        pcall(onFlip, on)
    end)
end

AddDoorsSwitch("ESP Cửa đúng", "Cửa mở đường tiếp theo", function(v) doorEspActive = v end)
AddDoorsSwitch("ESP Item dùng được", "Bỏ kệ sách/đồ trang trí", function(v) itemEspActive = v end)
AddDoorsSwitch("ESP Quái", "Đánh dấu quái spawn", function(v) entityEspActive = v end)
AddDoorsSwitch("Thông báo quái đến", "Báo lên thanh trên", function(v) entityAlertActive = v end)

--==============================================================================--
--          HỘP XÁC NHẬN CHUYỂN MENU (KHÔNG BẬT CHỒNG NHIỀU MENU)             --
--==============================================================================--
local ConfirmModal = Instance.new("Frame")
ConfirmModal.Name = RandName(8)
ConfirmModal.Size = UDim2.new(0, 290, 0, 126)
ConfirmModal.Position = UDim2.new(0.5, -145, 0.5, -63)
ConfirmModal.BackgroundColor3 = Color3.fromRGB(16, 21, 32)
ConfirmModal.BackgroundTransparency = 0.15
ConfirmModal.Visible = false
ConfirmModal.ZIndex = 35
ConfirmModal.Parent = ScreenGui
Instance.new("UICorner", ConfirmModal).CornerRadius = UDim.new(0, 16)

local ConfirmStroke = Instance.new("UIStroke")
ConfirmStroke.Color = Color3.fromRGB(0, 190, 255)
ConfirmStroke.Thickness = 1.4
ConfirmStroke.Parent = ConfirmModal

local ConfirmText = Instance.new("TextLabel")
ConfirmText.Size = UDim2.new(1, -20, 0, 54)
ConfirmText.Position = UDim2.new(0, 10, 0, 10)
ConfirmText.BackgroundTransparency = 1
ConfirmText.Text = "Xác nhận chuyển sang DOORS Menu?"
ConfirmText.Font = Enum.Font.GothamBold
ConfirmText.TextSize = 12
ConfirmText.TextColor3 = Color3.new(1, 1, 1)
ConfirmText.ZIndex = 36
ConfirmText.Parent = ConfirmModal

local OkConfirmBtn = Instance.new("TextButton")
OkConfirmBtn.Size = UDim2.new(0.42, 0, 0, 32)
OkConfirmBtn.Position = UDim2.new(0.54, 0, 1, -14)
OkConfirmBtn.AnchorPoint = Vector2.new(0, 1)
OkConfirmBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 120)
OkConfirmBtn.Text = "Xác nhận"
OkConfirmBtn.Font = Enum.Font.GothamBold
OkConfirmBtn.TextSize = 11
OkConfirmBtn.TextColor3 = Color3.new(1, 1, 1)
OkConfirmBtn.ZIndex = 36
OkConfirmBtn.Parent = ConfirmModal
Instance.new("UICorner", OkConfirmBtn).CornerRadius = UDim.new(1, 0)

local CancelConfirmBtn = Instance.new("TextButton")
CancelConfirmBtn.Size = UDim2.new(0.42, 0, 0, 32)
CancelConfirmBtn.Position = UDim2.new(0.04, 0, 1, -14)
CancelConfirmBtn.AnchorPoint = Vector2.new(0, 1)
CancelConfirmBtn.BackgroundColor3 = Color3.fromRGB(170, 55, 65)
CancelConfirmBtn.Text = "Hủy"
CancelConfirmBtn.Font = Enum.Font.GothamBold
CancelConfirmBtn.TextSize = 11
CancelConfirmBtn.TextColor3 = Color3.new(1, 1, 1)
CancelConfirmBtn.ZIndex = 36
CancelConfirmBtn.Parent = ConfirmModal
Instance.new("UICorner", CancelConfirmBtn).CornerRadius = UDim.new(1, 0)

local activeSurface = "MAIN" -- "MAIN" | "DOORS"
local pendingSurface = nil
local isOpen = false

local function ApplySurfaceVisibility()
    if not isOpen then
        Main.Visible = false
        DoorsFrame.Visible = false
        return
    end
    Main.Visible = (activeSurface == "MAIN")
    DoorsFrame.Visible = (activeSurface == "DOORS")
end

local function OpenMenu()
    if isOpen then return end
    isOpen = true
    ApplySurfaceVisibility()

    local targetFrame = (activeSurface == "DOORS") and DoorsFrame or Main
    local targetSize = (activeSurface == "DOORS") and UDim2.new(0, 420, 0, 360) or UDim2.new(0, 460, 0, 520)
    local targetPos = (activeSurface == "DOORS") and UDim2.new(0.5, -210, 0.5, -180) or UDim2.new(0.5, -230, 0.5, -260)

    targetFrame.Size = UDim2.new(0, 0, 0, 0)
    targetFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    targetFrame.BackgroundTransparency = 1

    TweenService:Create(targetFrame, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = targetSize,
        Position = targetPos,
        BackgroundTransparency = 0.22
    }):Play()
end

local function CloseMenu()
    if not isOpen then return end
    isOpen = false
    ConfirmModal.Visible = false
    Main.Visible = false
    DoorsFrame.Visible = false
end

local function RequestSurface(targetName, labelText)
    if activeSurface == targetName then
        if not isOpen then OpenMenu() end
        return
    end
    pendingSurface = targetName
    ConfirmText.Text = "Xác nhận mở " .. labelText .. "?"
    ConfirmModal.Visible = true
end

OkConfirmBtn.MouseButton1Click:Connect(function()
    local nextSurf = pendingSurface
    pendingSurface = nil
    ConfirmModal.Visible = false
    if nextSurf then
        activeSurface = nextSurf
        isOpen = true
        ApplySurfaceVisibility()
        local f = (activeSurface == "DOORS") and DoorsFrame or Main
        f.Size = (activeSurface == "DOORS") and UDim2.new(0, 420, 0, 360) or UDim2.new(0, 460, 0, 520)
        f.Position = (activeSurface == "DOORS") and UDim2.new(0.5, -210, 0.5, -180) or UDim2.new(0.5, -230, 0.5, -260)
        f.BackgroundTransparency = 0.22
    end
end)

CancelConfirmBtn.MouseButton1Click:Connect(function()
    pendingSurface = nil
    ConfirmModal.Visible = false
end)

DoorsBackBtn.MouseButton1Click:Connect(function()
    activeSurface = "MAIN"
    isOpen = true
    ApplySurfaceVisibility()
    Main.Size = UDim2.new(0, 460, 0, 520)
    Main.Position = UDim2.new(0.5, -230, 0.5, -260)
    Main.BackgroundTransparency = 0.22
end)

-- Nút hàng dọc bên trái: Chính (Zaka v3.0) & DOORS
local function CreateRailButton(txt, onTap)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 60, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(26, 34, 52)
    b.BackgroundTransparency = 0.35
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10.5
    b.TextColor3 = Color3.new(1, 1, 1)
    b.ZIndex = 26
    b.Parent = LeftRail
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.MouseButton1Click:Connect(onTap)
    return b
end

CreateRailButton("Zaka v3", function()
    activeSurface = "MAIN"
    isOpen = true
    ApplySurfaceVisibility()
    Main.Size = UDim2.new(0, 460, 0, 520)
    Main.Position = UDim2.new(0.5, -230, 0.5, -260)
    Main.BackgroundTransparency = 0.22
end)

CreateRailButton("DOORS", function()
    RequestSurface("DOORS", "DOORS Menu")
end)

ToggleBtn.MouseButton1Click:Connect(function()
    if isOpen then CloseMenu() else OpenMenu() end
end)
CloseBtn.MouseButton1Click:Connect(CloseMenu)

-- Kéo thả nút Toggle
local dragging, dragStart, startPos
ToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = ToggleBtn.Position
    end
end)
ToggleBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        ToggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Mở sẵn Zaka Pure UI v3.0 ngay khi chạy
isOpen = true
activeSurface = "MAIN"
Main.Visible = true
Main.BackgroundTransparency = 0.22
print("✅ Zaka Pure UI v3.0 Main + Left Rail Loaded!")
