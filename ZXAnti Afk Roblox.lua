-- zxAfk HUB V5 | Anti-AFK Premium (Legit)

pcall(function()
	game.CoreGui.zxAfkHubV5:Destroy()
end)

-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- ================= STATE =================
local enabled = false
local moveMode = "Click"
local interval = 60
local startTime = 0
local lastAction = 0
local heartbeatConn
local hudVisible = true
local TOGGLE_KEY = Enum.KeyCode.RightShift

-- ================= THEMES =================
local Themes = {
	Violet = {bg=Color3.fromRGB(14,14,18), accent=Color3.fromRGB(170,80,255), button=Color3.fromRGB(60,30,90)},
	Blue   = {bg=Color3.fromRGB(12,14,18), accent=Color3.fromRGB(80,160,255), button=Color3.fromRGB(30,60,100)},
	Red    = {bg=Color3.fromRGB(18,12,12), accent=Color3.fromRGB(255,80,80), button=Color3.fromRGB(100,30,30)},
	Green  = {bg=Color3.fromRGB(12,18,14), accent=Color3.fromRGB(80,255,160), button=Color3.fromRGB(30,90,60)},
	Pink   = {bg=Color3.fromRGB(18,12,16), accent=Color3.fromRGB(255,120,200), button=Color3.fromRGB(100,40,70)},
	Orange = {bg=Color3.fromRGB(18,15,12), accent=Color3.fromRGB(255,170,80), button=Color3.fromRGB(120,70,30)},
	Cyan   = {bg=Color3.fromRGB(10,16,18), accent=Color3.fromRGB(80,220,255), button=Color3.fromRGB(30,80,100)},
	Mono   = {bg=Color3.fromRGB(18,18,18), accent=Color3.fromRGB(220,220,220), button=Color3.fromRGB(50,50,50)}
}

local themeNames = {}
for k in pairs(Themes) do table.insert(themeNames, k) end
table.sort(themeNames)
local currentTheme = themeNames[1]

-- ================= BLUR INTRO =================
local Blur = Instance.new("BlurEffect", Lighting)
Blur.Size = 0
TweenService:Create(Blur, TweenInfo.new(0.4), {Size = 18}):Play()

-- ================= UI =================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "zxAfkHubV5"

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.fromOffset(520 * 0.85, 420 * 0.85)
Main.Position = UDim2.fromScale(0.5, 0.55)
Main.AnchorPoint = Vector2.new(0.5,0.5)
Main.BackgroundColor3 = Themes[currentTheme].bg
Main.BackgroundTransparency = 1
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,18)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Thickness = 1.6
Stroke.Transparency = 0.2
Stroke.Color = Themes[currentTheme].accent

-- Glow animation
TweenService:Create(
	Stroke,
	TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{Transparency = 0.05}
):Play()

-- Intro animation
TweenService:Create(
	Main,
	TweenInfo.new(0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	{
		Size = UDim2.fromOffset(520, 420),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 0
	}
):Play()

task.delay(0.7, function()
	TweenService:Create(Blur, TweenInfo.new(0.3), {Size = 0}):Play()
	task.wait(0.3)
	Blur:Destroy()
end)

-- ================= TITLE =================
local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,-40,0,32)
Title.Position = UDim2.fromOffset(18,12)
Title.Text = "zxAfk HUB V5"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(240,240,255)
Title.BackgroundTransparency = 1

local Close = Instance.new("TextButton", Main)
Close.Size = UDim2.fromOffset(28,28)
Close.Position = UDim2.fromOffset(474,12)
Close.Text = "✕"
Close.Font = Enum.Font.GothamBold
Close.TextSize = 14
Close.TextColor3 = Color3.fromRGB(255,120,120)
Close.BackgroundTransparency = 1

-- ================= HELPERS =================
local function label(y, txt)
	local l = Instance.new("TextLabel", Main)
	l.Size = UDim2.new(1,-36,0,18)
	l.Position = UDim2.fromOffset(18,y)
	l.Text = txt
	l.Font = Enum.Font.Gotham
	l.TextSize = 13
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.fromRGB(210,210,225)
	l.BackgroundTransparency = 1
	return l
end

local function button(text, x, y, w)
	local b = Instance.new("TextButton", Main)
	b.Size = UDim2.fromOffset(w or 90, 28)
	b.Position = UDim2.fromOffset(x,y)
	b.Text = text
	b.Font = Enum.Font.Gotham
	b.TextSize = 12
	b.TextColor3 = Color3.fromRGB(255,255,255)
	b.BackgroundColor3 = Color3.fromRGB(40,40,40)
	b.BorderSizePixel = 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
	return b
end

-- ================= INFO =================
local Fps = label(58,"FPS: --")
local Ping = label(80,"Ping: --")
local Time = label(102,"Uptime: 00:00:00")
local Status = label(124,"● Disabled")
Status.TextColor3 = Color3.fromRGB(255,90,90)

-- ================= MOVEMENT =================
label(152,"Movement Mode:")
local ClickBtn = button("Click",18,172)
local CamBtn   = button("Camera",114,172)
local JumpBtn  = button("Jump",210,172)
local WalkBtn  = button("Walk",306,172)

local function setMode(m)
	moveMode = m
	Status.Text = "● Mode: "..m
	Status.TextColor3 = Themes[currentTheme].accent
end

ClickBtn.MouseButton1Click:Connect(function() setMode("Click") end)
CamBtn.MouseButton1Click:Connect(function() setMode("Camera") end)
JumpBtn.MouseButton1Click:Connect(function() setMode("Jump") end)
WalkBtn.MouseButton1Click:Connect(function() setMode("Walk") end)

-- ================= INTERVAL =================
label(206,"Interval:")
button("1 min",18,226).MouseButton1Click:Connect(function() interval=60 Status.Text="● Interval: 1 min" end)
button("5 min",114,226).MouseButton1Click:Connect(function() interval=300 Status.Text="● Interval: 5 min" end)
button("10 min",210,226).MouseButton1Click:Connect(function() interval=600 Status.Text="● Interval: 10 min" end)

-- ================= THEMES =================
label(260,"Themes:")
local startX, startY, pad = 18, 280, 8
for i,name in ipairs(themeNames) do
	local b = button(name, startX + ((i-1)%4)*(90+pad), startY + math.floor((i-1)/4)*36)
	b.BackgroundColor3 = Themes[name].button
	b.MouseButton1Click:Connect(function()
		currentTheme = name
		Main.BackgroundColor3 = Themes[name].bg
		Stroke.Color = Themes[name].accent
		Status.TextColor3 = Themes[name].accent
		Toggle.BackgroundColor3 = Themes[name].button
	end)
end

-- ================= TOGGLE =================
Toggle = Instance.new("TextButton", Main)
Toggle.Size = UDim2.fromOffset(480,38)
Toggle.Position = UDim2.fromOffset(20,370)
Toggle.Text = "ENABLE"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 14
Toggle.TextColor3 = Color3.fromRGB(255,255,255)
Toggle.BackgroundColor3 = Themes[currentTheme].button
Toggle.BorderSizePixel = 0
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(0,14)

-- ================= TOGGLE ANIMATION =================
local function pulseToggle(color)
	TweenService:Create(
		Toggle,
		TweenInfo.new(0.15),
		{Size = UDim2.fromOffset(500,42), BackgroundColor3 = color}
	):Play()
	task.wait(0.15)
	TweenService:Create(
		Toggle,
		TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{Size = UDim2.fromOffset(480,38)}
	):Play()
end

-- ================= STATS =================
local frames, last = 0, tick()
RunService.RenderStepped:Connect(function()
	frames += 1
	if tick() - last >= 1 then
		Fps.Text = "FPS: "..frames
		frames = 0
		last = tick()
	end
end)

task.spawn(function()
	while task.wait(1) do
		pcall(function()
			Ping.Text = "Ping: "..Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
		end)
	end
end)

task.spawn(function()
	while task.wait(1) do
		if enabled then
			local t = os.time() - startTime
			Time.Text = string.format("Uptime: %02d:%02d:%02d",
				math.floor(t/3600),
				math.floor(t%3600/60),
				t%60
			)
		end
	end
end)

-- ================= ANTI AFK =================
local function doMove()
	if moveMode == "Click" then
		VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
		task.wait(0.2)
		VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
	elseif moveMode == "Camera" then
		workspace.CurrentCamera.CFrame *= CFrame.Angles(0, math.rad(1), 0)
	elseif moveMode == "Jump" then
		humanoid.Jump = true
	elseif moveMode == "Walk" then
		humanoid:Move(Vector3.new(0.5,0,0), true)
		task.wait(0.2)
		humanoid:Move(Vector3.new(-0.5,0,0), true)
	end
end

local function enable()
	enabled = true
	startTime = os.time()
	lastAction = 0
	Toggle.Text = "DISABLE"
	Status.Text = "● Active ("..moveMode..")"
	Status.TextColor3 = Color3.fromRGB(140,255,180)
	pulseToggle(Color3.fromRGB(80,200,120))

	heartbeatConn = RunService.Heartbeat:Connect(function()
		if os.clock() - lastAction >= interval then
			lastAction = os.clock()
			doMove()
		end
	end)
end

local function disable()
	enabled = false
	Toggle.Text = "ENABLE"
	Status.Text = "● Disabled"
	Status.TextColor3 = Color3.fromRGB(255,90,90)
	Time.Text = "Uptime: 00:00:00"
	pulseToggle(Color3.fromRGB(200,80,80))
	if heartbeatConn then heartbeatConn:Disconnect() end
end

Toggle.MouseButton1Click:Connect(function()
	if enabled then disable() else enable() end
end)

-- ================= HUD TOGGLE KEY =================
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == TOGGLE_KEY then
		hudVisible = not hudVisible
		Main.Visible = hudVisible
	end
end)

Close.MouseButton1Click:Connect(function()
	if heartbeatConn then heartbeatConn:Disconnect() end
	Gui:Destroy()
end)
