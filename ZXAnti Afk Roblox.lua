-- zxAfk HUB V2 | Walk Fixed (MoveTo)

pcall(function()
	game.CoreGui.zxAfkHubV2:Destroy()
end)

-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- ================= CHARACTER =================
local character, humanoid, hrp
local function bindCharacter(char)
	character = char
	humanoid = char:WaitForChild("Humanoid")
	hrp = char:WaitForChild("HumanoidRootPart")
end
bindCharacter(player.Character or player.CharacterAdded:Wait())
player.CharacterAdded:Connect(bindCharacter)

-- ================= STATE =================
local enabled = false
local mode = "Walk"
local interval = 60
local lastAction = 0
local startTime = 0
local conn
local hudVisible = true
local TOGGLE_KEY = Enum.KeyCode.RightShift

-- ================= THEMES =================
local Themes = {
	Purple = {bg=Color3.fromRGB(14,14,18), accent=Color3.fromRGB(170,80,255), button=Color3.fromRGB(60,30,90)},
	Blue   = {bg=Color3.fromRGB(12,14,18), accent=Color3.fromRGB(80,160,255), button=Color3.fromRGB(30,60,100)},
	Red    = {bg=Color3.fromRGB(18,12,12), accent=Color3.fromRGB(255,80,80), button=Color3.fromRGB(100,30,30)},
	Green  = {bg=Color3.fromRGB(12,18,14), accent=Color3.fromRGB(80,255,160), button=Color3.fromRGB(30,90,60)},
	Cyan   = {bg=Color3.fromRGB(10,16,18), accent=Color3.fromRGB(80,220,255), button=Color3.fromRGB(30,80,100)}
}

local themeNames = {}
for k in pairs(Themes) do table.insert(themeNames,k) end
table.sort(themeNames)
local currentTheme = themeNames[1]

-- ================= UI =================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "zxAntiAfkV2"

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.fromOffset(520,420)
Main.Position = UDim2.fromScale(0.5,0.5)
Main.AnchorPoint = Vector2.new(0.5,0.5)
Main.BackgroundColor3 = Themes[currentTheme].bg
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,18)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Themes[currentTheme].accent
Stroke.Thickness = 1.5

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
	b.Size = UDim2.fromOffset(w or 90,28)
	b.Position = UDim2.fromOffset(x,y)
	b.Text = text
	b.Font = Enum.Font.Gotham
	b.TextSize = 12
	b.TextColor3 = Color3.new(1,1,1)
	b.BackgroundColor3 = Themes[currentTheme].button
	b.BorderSizePixel = 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
	return b
end

-- ================= TITLE =================
local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,-40,0,32)
Title.Position = UDim2.fromOffset(18,12)
Title.Text = "zxAfk HUB V5.4"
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

-- ================= INFO =================
local Status = label(60,"● Disabled")
Status.TextColor3 = Color3.fromRGB(255,90,90)
local Time = label(82,"Uptime: 00:00:00")

-- ================= MODES =================
label(120,"AFK Mode:")
local WalkBtn = button("Walk",18,140)
local JumpBtn = button("Jump",114,140)

local function setMode(m)
	mode = m
	Status.Text = "● Mode: "..m
	Status.TextColor3 = Themes[currentTheme].accent
end

WalkBtn.MouseButton1Click:Connect(function() setMode("Walk") end)
JumpBtn.MouseButton1Click:Connect(function() setMode("Jump") end)

-- ================= INTERVAL =================
label(180,"Interval:")
button("30s",18,200).MouseButton1Click:Connect(function() interval=30 end)
button("1 min",114,200).MouseButton1Click:Connect(function() interval=60 end)
button("3 min",210,200).MouseButton1Click:Connect(function() interval=180 end)

-- ================= THEMES =================
label(240,"Themes:")
local sx, sy = 18, 260
for i,name in ipairs(themeNames) do
	local b = button(name, sx + ((i-1)%4)*98, sy + math.floor((i-1)/4)*36)
	b.MouseButton1Click:Connect(function()
		currentTheme = name
		Main.BackgroundColor3 = Themes[name].bg
		Stroke.Color = Themes[name].accent
		Status.TextColor3 = Themes[name].accent
		for _,obj in ipairs(Main:GetChildren()) do
			if obj:IsA("TextButton") and obj ~= Close then
				obj.BackgroundColor3 = Themes[name].button
			end
		end
	end)
end

-- ================= TOGGLE =================
local Toggle = Instance.new("TextButton", Main)
Toggle.Size = UDim2.fromOffset(480,40)
Toggle.Position = UDim2.fromOffset(20,370)
Toggle.Text = "ENABLE"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 14
Toggle.TextColor3 = Color3.new(1,1,1)
Toggle.BackgroundColor3 = Themes[currentTheme].button
Toggle.BorderSizePixel = 0
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(0,14)

-- ================= ACTION =================
local function rand(a,b) return a + math.random()*(b-a) end

local function doAction()
	if not humanoid or not hrp then return end

	if mode == "Walk" then
		humanoid.WalkSpeed = 16
		local offset = Vector3.new(rand(-3,3),0,rand(-3,3))
		humanoid:MoveTo(hrp.Position + offset)

	elseif mode == "Jump" then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end

-- ================= ENABLE / DISABLE =================
local function enable()
	enabled = true
	startTime = os.time()
	lastAction = 0
	Toggle.Text = "DISABLE"
	Status.Text = "● Active ("..mode..")"
	Status.TextColor3 = Color3.fromRGB(120,255,160)

	conn = RunService.Stepped:Connect(function()
		if os.clock() - lastAction >= interval then
			lastAction = os.clock()
			doAction()
		end
	end)
end

local function disable()
	enabled = false
	Toggle.Text = "ENABLE"
	Status.Text = "● Disabled"
	Status.TextColor3 = Color3.fromRGB(255,90,90)
	Time.Text = "Uptime: 00:00:00"
	if conn then conn:Disconnect() conn=nil end
end

Toggle.MouseButton1Click:Connect(function()
	if enabled then disable() else enable() end
end)

-- ================= UPTIME =================
task.spawn(function()
	while task.wait(1) do
		if enabled then
			local t = os.time() - startTime
			Time.Text = string.format(
				"Uptime: %02d:%02d:%02d",
				math.floor(t/3600),
				math.floor(t%3600/60),
				t%60
			)
		end
	end
end)

-- ================= HUD / CLOSE =================
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if i.KeyCode == TOGGLE_KEY then
		hudVisible = not hudVisible
		Main.Visible = hudVisible
	end
end)

Close.MouseButton1Click:Connect(function()
	if conn then conn:Disconnect() end
	Gui:Destroy()
end)
