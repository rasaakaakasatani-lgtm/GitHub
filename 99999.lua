local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

if PlayerGui:FindFirstChild("MiniFlingGui") then
	PlayerGui.MiniFlingGui:Destroy()
end

local Settings = {
	HitboxEnabled = true,
	HitboxSize = 10,
	HitboxTransparency = 0.7,

	ESPEnabled = true,
	ESPFillTransparency = 0.5,

	GodMode = false,

	FlingDuration = 2.5,
	SpectateDuration = 1.6,

	FlingSpeed = 99999,
	FlingPower = 99999
}

local Gui = Instance.new("ScreenGui")
Gui.Name = "MiniFlingGui"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local function Corner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = object
end

local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.fromOffset(90, 38)
Toggle.Position = UDim2.new(0, 15, 0, 80)
Toggle.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Toggle.TextColor3 = Color3.new(1, 1, 1)
Toggle.Text = "☰ MENU"
Toggle.TextSize = 13
Toggle.Font = Enum.Font.GothamBold
Toggle.BorderSizePixel = 0
Toggle.Parent = Gui
Corner(Toggle, 10)

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(275, 510)
Main.Position = UDim2.new(0, 15, 0, 125)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Visible = false
Main.Active = true
Main.Parent = Gui
Corner(Main, 14)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Header.BorderSizePixel = 0
Header.Active = true
Header.Parent = Main
Corner(Header, 14)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.fromOffset(12, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ MINI FLING HUB"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -10, 1, -55)
Content.Position = UDim2.fromOffset(5, 50)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 5
Content.ScrollingDirection = Enum.ScrollingDirection.Y
Content.Active = true
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.Parent = Main

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 7)
ContentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ContentLayout.Parent = Content

local function MakeButton(text, height)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -14, 0, height or 36)
	button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Text = text
	button.TextSize = 12
	button.Font = Enum.Font.GothamBold
	button.BorderSizePixel = 0
	button.Parent = Content
	Corner(button, 8)
	return button
end

local function MakeLabel(text)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -14, 0, 22)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = 12
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = Content
	return label
end

local function MakeBox(placeholder)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -14, 0, 34)
	box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	box.TextColor3 = Color3.new(1, 1, 1)
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
	box.TextSize = 12
	box.Font = Enum.Font.Gotham
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.Parent = Content
	Corner(box, 8)
	return box
end

local SelectedPlayer = nil
local IsFlinging = false
local Spectating = false
local GodConnection = nil

local Dropdown = MakeButton("เลือกผู้เล่น ▼", 36)

local PlayerList = Instance.new("ScrollingFrame")
PlayerList.Size = UDim2.new(1, -14, 0, 115)
PlayerList.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
PlayerList.BorderSizePixel = 0
PlayerList.ScrollBarThickness = 5
PlayerList.ScrollingDirection = Enum.ScrollingDirection.Y
PlayerList.Active = true
PlayerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerList.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerList.Visible = false
PlayerList.Parent = Content
Corner(PlayerList, 8)

local PlayerLayout = Instance.new("UIListLayout")
PlayerLayout.Padding = UDim.new(0, 3)
PlayerLayout.Parent = PlayerList

local function RefreshPlayers()
	for _, child in ipairs(PlayerList:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local button = Instance.new("TextButton")
			button.Size = UDim2.new(1, -6, 0, 30)
			button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
			button.TextColor3 = Color3.new(1, 1, 1)
			button.Text = player.DisplayName .. "  @" .. player.Name
			button.TextSize = 11
			button.Font = Enum.Font.Gotham
			button.BorderSizePixel = 0
			button.Parent = PlayerList
			Corner(button, 6)

			button.MouseButton1Click:Connect(function()
				SelectedPlayer = player
				Dropdown.Text = player.DisplayName .. "  @" .. player.Name
				PlayerList.Visible = false
			end)
		end
	end
end

Dropdown.MouseButton1Click:Connect(function()
	PlayerList.Visible = not PlayerList.Visible

	if PlayerList.Visible then
		RefreshPlayers()
	end
end)

Players.PlayerAdded:Connect(RefreshPlayers)

Players.PlayerRemoving:Connect(function(player)
	if SelectedPlayer == player then
		SelectedPlayer = nil
		Dropdown.Text = "เลือกผู้เล่น ▼"
	end
end)

local GodButton = MakeButton("🛡 God Mode : OFF")

GodButton.MouseButton1Click:Connect(function()
	Settings.GodMode = not Settings.GodMode

	if Settings.GodMode then
		GodButton.Text = "🛡 God Mode : ON"
		GodButton.BackgroundColor3 = Color3.fromRGB(45, 145, 65)

		if GodConnection then
			GodConnection:Disconnect()
		end

		GodConnection = RunService.Heartbeat:Connect(function()
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if humanoid then
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)

				if humanoid.Health > 0 then
					humanoid.Health = humanoid.MaxHealth
				end
			end
		end)
	else
		GodButton.Text = "🛡 God Mode : OFF"
		GodButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)

		if GodConnection then
			GodConnection:Disconnect()
			GodConnection = nil
		end

		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		end
	end
end)

local HitboxButton = MakeButton("🎯 Hitbox : ON")
HitboxButton.BackgroundColor3 = Color3.fromRGB(45, 145, 65)

HitboxButton.MouseButton1Click:Connect(function()
	Settings.HitboxEnabled = not Settings.HitboxEnabled

	if Settings.HitboxEnabled then
		HitboxButton.Text = "🎯 Hitbox : ON"
		HitboxButton.BackgroundColor3 = Color3.fromRGB(45, 145, 65)
	else
		HitboxButton.Text = "🎯 Hitbox : OFF"
		HitboxButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	end
end)

local SizeLabel = MakeLabel("Hitbox Size: 10")

local SizeFrame = Instance.new("Frame")
SizeFrame.Size = UDim2.new(1, -14, 0, 34)
SizeFrame.BackgroundTransparency = 1
SizeFrame.Parent = Content

local Minus = Instance.new("TextButton")
Minus.Size = UDim2.fromOffset(45, 32)
Minus.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Minus.TextColor3 = Color3.new(1, 1, 1)
Minus.Text = "−"
Minus.TextSize = 20
Minus.Font = Enum.Font.GothamBold
Minus.BorderSizePixel = 0
Minus.Parent = SizeFrame
Corner(Minus, 8)

local SizeValue = Instance.new("TextLabel")
SizeValue.Size = UDim2.new(1, -100, 0, 32)
SizeValue.Position = UDim2.fromOffset(50, 0)
SizeValue.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
SizeValue.TextColor3 = Color3.new(1, 1, 1)
SizeValue.Text = "10"
SizeValue.TextSize = 13
SizeValue.Font = Enum.Font.GothamBold
SizeValue.Parent = SizeFrame
Corner(SizeValue, 8)

local Plus = Instance.new("TextButton")
Plus.Size = UDim2.fromOffset(45, 32)
Plus.Position = UDim2.new(1, -45, 0, 0)
Plus.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Plus.TextColor3 = Color3.new(1, 1, 1)
Plus.Text = "+"
Plus.TextSize = 20
Plus.Font = Enum.Font.GothamBold
Plus.BorderSizePixel = 0
Plus.Parent = SizeFrame
Corner(Plus, 8)

local function ChangeSize(amount)
	Settings.HitboxSize = math.max(
		1,
		Settings.HitboxSize + amount
	)

	SizeLabel.Text = "Hitbox Size: " .. Settings.HitboxSize
	SizeValue.Text = tostring(Settings.HitboxSize)
end

Minus.MouseButton1Click:Connect(function()
	ChangeSize(-1)
end)

Plus.MouseButton1Click:Connect(function()
	ChangeSize(1)
end)

local ESPButton = MakeButton("👁 ESP : ON")
ESPButton.BackgroundColor3 = Color3.fromRGB(45, 145, 65)

ESPButton.MouseButton1Click:Connect(function()
	Settings.ESPEnabled = not Settings.ESPEnabled

	if Settings.ESPEnabled then
		ESPButton.Text = "👁 ESP : ON"
		ESPButton.BackgroundColor3 = Color3.fromRGB(45, 145, 65)
	else
		ESPButton.Text = "👁 ESP : OFF"
		ESPButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	end
end)

MakeLabel("⚡ Fling Speed")

local SpeedBox = MakeBox("ใส่ความเร็ว")
SpeedBox.Text = tostring(Settings.FlingSpeed)

MakeLabel("💥 Fling Power")

local PowerBox = MakeBox("ใส่ความแรง")
PowerBox.Text = tostring(Settings.FlingPower)

MakeLabel("⏱ Fling Duration")

local DurationBox = MakeBox("วินาที")
DurationBox.Text = tostring(Settings.FlingDuration)

MakeLabel("👁 Spectate Duration")

local SpectateBox = MakeBox("วินาที")
SpectateBox.Text = tostring(Settings.SpectateDuration)

local ApplyButton = MakeButton("✓ APPLY SETTINGS", 38)
ApplyButton.BackgroundColor3 = Color3.fromRGB(55, 120, 190)

ApplyButton.MouseButton1Click:Connect(function()
	local speed = tonumber(SpeedBox.Text)
	local power = tonumber(PowerBox.Text)
	local duration = tonumber(DurationBox.Text)
	local spectate = tonumber(SpectateBox.Text)

	if speed then
		Settings.FlingSpeed = speed
	end

	if power then
		Settings.FlingPower = power
	end

	if duration and duration > 0 then
		Settings.FlingDuration = duration
	end

	if spectate and spectate > 0 then
		Settings.SpectateDuration = spectate
	end

	SpeedBox.Text = tostring(Settings.FlingSpeed)
	PowerBox.Text = tostring(Settings.FlingPower)
	DurationBox.Text = tostring(Settings.FlingDuration)
	SpectateBox.Text = tostring(Settings.SpectateDuration)

	ApplyButton.Text = "✓ APPLIED"

	task.delay(1, function()
		if ApplyButton.Parent then
			ApplyButton.Text = "✓ APPLY SETTINGS"
		end
	end)
end)

local FlingButton = MakeButton("⚡ FLING PLAYER", 42)
FlingButton.BackgroundColor3 = Color3.fromRGB(190, 45, 45)

local SpectateButton = MakeButton("👁 SPECTATE : OFF", 38)
SpectateButton.BackgroundColor3 = Color3.fromRGB(55, 95, 170)

local function StopSpectate()
	Spectating = false

	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	Camera.CameraType = Enum.CameraType.Custom

	if humanoid then
		Camera.CameraSubject = humanoid
	end

	SpectateButton.Text = "👁 SPECTATE : OFF"
	SpectateButton.BackgroundColor3 = Color3.fromRGB(55, 95, 170)
end

local function StartSpectate(player)
	if not player then
		return false
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return false
	end

	Spectating = true

	Camera.CameraType = Enum.CameraType.Custom
	Camera.CameraSubject = humanoid

	SpectateButton.Text = "👁 SPECTATE : " .. player.DisplayName
	SpectateButton.BackgroundColor3 = Color3.fromRGB(45, 145, 65)

	return true
end

SpectateButton.MouseButton1Click:Connect(function()
	if Spectating then
		StopSpectate()
	elseif SelectedPlayer then
		StartSpectate(SelectedPlayer)
	end
end)

local function ApplyESP(character)
	if not character then
		return
	end

	local highlight = character:FindFirstChild("ESPHighlight")

	if not highlight then
		highlight = Instance.new("Highlight")
		highlight.Name = "ESPHighlight"
		highlight.Parent = character
	end

	highlight.Adornee = character
	highlight.Enabled = Settings.ESPEnabled
	highlight.FillColor = Color3.fromRGB(255, 0, 0)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = Settings.ESPFillTransparency
	highlight.OutlineTransparency = 0
end

local function ApplyHitbox(character)
	if not character then
		return
	end

	local root = character:FindFirstChild("HumanoidRootPart")

	if not root then
		return
	end

	if Settings.HitboxEnabled then
		local size = Settings.HitboxSize

		root.Size = Vector3.new(size, size, size)
		root.Transparency = Settings.HitboxTransparency
		root.Color = Color3.fromRGB(255, 0, 0)
		root.Material = Enum.Material.ForceField
		root.CanCollide = false
	else
		root.Size = Vector3.new(2, 2, 1)
		root.Transparency = 1
	end
end

local function ProcessPlayer(player)
	if player == LocalPlayer then
		return
	end

	local function CharacterAdded(character)
		character:WaitForChild("HumanoidRootPart", 10)
		ApplyESP(character)
		ApplyHitbox(character)
	end

	if player.Character then
		CharacterAdded(player.Character)
	end

	player.CharacterAdded:Connect(CharacterAdded)
end

for _, player in ipairs(Players:GetPlayers()) do
	ProcessPlayer(player)
end

Players.PlayerAdded:Connect(ProcessPlayer)

RunService.RenderStepped:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			ApplyESP(player.Character)
			ApplyHitbox(player.Character)
		end
	end
end)

local function SpectateForDuration(player)
	if not StartSpectate(player) then
		return
	end

	task.delay(Settings.SpectateDuration, function()
		if Spectating then
			StopSpectate()
		end
	end)
end

FlingButton.MouseButton1Click:Connect(function()
	if IsFlinging then
		return
	end

	local target = SelectedPlayer

	if not target then
		FlingButton.Text = "เลือกผู้เล่นก่อน!"
		task.wait(1)
		FlingButton.Text = "⚡ FLING PLAYER"
		return
	end

	local myCharacter = LocalPlayer.Character
	local targetCharacter = target.Character

	local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")

	if not myRoot or not targetRoot then
		FlingButton.Text = "เป้าหมายไม่อยู่ในแมพ!"
		task.wait(1)
		FlingButton.Text = "⚡ FLING PLAYER"
		return
	end

	IsFlinging = true

	FlingButton.Text = "⚡ FLINGING..."
	FlingButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)

	local originalCFrame = myRoot.CFrame

	for _, part in ipairs(myCharacter:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(
		math.huge,
		math.huge,
		math.huge
	)
	bodyVelocity.Velocity = Vector3.new(
		Settings.FlingSpeed,
		Settings.FlingSpeed,
		Settings.FlingSpeed
	)
	bodyVelocity.Parent = myRoot

	local angularVelocity = Instance.new("BodyAngularVelocity")
	angularVelocity.MaxTorque = Vector3.new(
		math.huge,
		math.huge,
		math.huge
	)
	angularVelocity.AngularVelocity = Vector3.new(
		Settings.FlingPower,
		Settings.FlingPower,
		Settings.FlingPower
	)
	angularVelocity.Parent = myRoot

	local startTime = os.clock()

	local connection

	connection = RunService.Heartbeat:Connect(function()
		if os.clock() - startTime >= Settings.FlingDuration
			or not targetRoot.Parent
			or not myRoot.Parent then

			if connection then
				connection:Disconnect()
			end

			return
		end

		local offset = Vector3.new(
			math.random(-20, 20) / 10,
			math.random(-20, 20) / 10,
			math.random(-20, 20) / 10
		)

		local rotation = CFrame.Angles(
			math.rad(math.random(0, 360)),
			math.rad(math.random(0, 360)),
			math.rad(math.random(0, 360))
		)

		myRoot.CFrame =
			targetRoot.CFrame *
			CFrame.new(offset) *
			rotation

		myRoot.AssemblyLinearVelocity = Vector3.new(
			Settings.FlingSpeed,
			Settings.FlingSpeed,
			Settings.FlingSpeed
		)

		myRoot.AssemblyAngularVelocity = Vector3.new(
			Settings.FlingPower,
			Settings.FlingPower,
			Settings.FlingPower
		)
	end)

	task.wait(Settings.FlingDuration)

	if connection then
		connection:Disconnect()
	end

	if bodyVelocity then
		bodyVelocity:Destroy()
	end

	if angularVelocity then
		angularVelocity:Destroy()
	end

	if myRoot and myRoot.Parent then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = originalCFrame
	end

	for _, part in ipairs(myCharacter:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = true
		end
	end

	IsFlinging = false

	FlingButton.Text = "⚡ FLING PLAYER"
	FlingButton.BackgroundColor3 = Color3.fromRGB(190, 45, 45)

	task.wait(0.1)

	if target.Parent and target.Character then
		SpectateForDuration(target)
	end
end)

LocalPlayer.CharacterAdded:Connect(function(character)
	if Settings.GodMode then
		local humanoid = character:WaitForChild("Humanoid")

		task.wait(0.2)

		humanoid:SetStateEnabled(
			Enum.HumanoidStateType.Dead,
			false
		)

		humanoid.Health = humanoid.MaxHealth
	end

	if Spectating then
		task.wait(0.5)

		if SelectedPlayer
			and SelectedPlayer.Parent
			and SelectedPlayer.Character then

			StartSpectate(SelectedPlayer)
		else
			StopSpectate()
		end
	end
end)

local Dragging = false
local DragInput
local DragStart
local StartPosition

Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		Dragging = true
		DragStart = input.Position
		StartPosition = Main.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				Dragging = false
			end
		end)
	end
end)

Header.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		DragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if Dragging and input == DragInput then
		local delta = input.Position - DragStart

		Main.Position = UDim2.new(
			StartPosition.X.Scale,
			StartPosition.X.Offset + delta.X,
			StartPosition.Y.Scale,
			StartPosition.Y.Offset + delta.Y
		)
	end
end)

Toggle.MouseButton1Click:Connect(function()
	Main.Visible = not Main.Visible

	Toggle.Text = Main.Visible
		and "✕ CLOSE"
		or "☰ MENU"
end)

RefreshPlayers()
