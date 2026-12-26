local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Teams = game:GetService("Teams")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local PASSWORD = "ADMIN2026"
local authed = false

local isEspEnabled = false
local isLinesEnabled = true
local isLockToggled = false
local lockMode = nil
local isStretchEnabled = false
local isTripActive = false
local tripEndTime = 0
local activeTargets = {}
local flyEnabled = false
local noclipEnabled = false
local flyVelocity = nil
local FLY_SPEED = 60
local shootEnabled = false
local lastShot = 0
local SHOOT_INTERVAL = 0.1
local SCREEN_W, SCREEN_H = 721, 1577
local CENTER_X, CENTER_Y = SCREEN_W / 2, SCREEN_H / 2
local creditClicks = 0

local COLOR_ESP_VISIBLE = Color3.fromRGB(255, 150, 220)
local COLOR_ESP_HIDDEN  = Color3.fromRGB(255, 70, 120)
local COLOR_BTN_BG      = Color3.fromRGB(45, 20, 35)
local COLOR_BTN_ON      = Color3.fromRGB(60, 180, 90)
local COLOR_TEXT        = Color3.fromRGB(255, 255, 255)
local FONT              = Enum.Font.FredokaOne

local STUDS_TO_METERS = 0.28
local BASE_FOV = 70
local STRETCH_FOV = 110

local TEAM_PALETTE = {
	Color3.fromRGB(80, 160, 255),
	Color3.fromRGB(255, 70, 120),
	Color3.fromRGB(255, 140, 0),
	Color3.fromRGB(60, 180, 90),
	Color3.fromRGB(180, 120, 255),
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(0, 200, 200),
	Color3.fromRGB(255, 200, 0),
}

local TEAM_COLORS = {}
local TEAM_AIM = {}
local TEAM_ROWS = {}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TesterCheatGui2"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local tracerGui = Instance.new("ScreenGui")
tracerGui.Name = "TesterCheatTracers2"
tracerGui.IgnoreGuiInset = true
tracerGui.ResetOnSpawn = false
tracerGui.Parent = playerGui

local openButton = Instance.new("TextButton")
openButton.Name = "OpenButton"
openButton.Size = UDim2.new(0, 76, 0, 56)
openButton.Position = UDim2.new(0, 20, 0, 20)
openButton.BackgroundColor3 = COLOR_BTN_BG
openButton.TextColor3 = COLOR_TEXT
openButton.Font = FONT
openButton.TextSize = 14
openButton.Text = "pr3 GUI"
openButton.AutoButtonColor = false
openButton.Parent = screenGui

local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0.4, 0)
openCorner.Parent = openButton

local openStroke = Instance.new("UIStroke")
openStroke.Color = COLOR_ESP_VISIBLE
openStroke.Thickness = 2
openStroke.Parent = openButton

local passwordFrame = Instance.new("Frame")
passwordFrame.Name = "PasswordFrame"
passwordFrame.Size = UDim2.new(0, 280, 0, 130)
passwordFrame.Position = UDim2.new(0.5, -140, 0.5, -65)
passwordFrame.BackgroundColor3 = Color3.fromRGB(50, 25, 40)
passwordFrame.Visible = false
passwordFrame.Parent = screenGui

local passCorner = Instance.new("UICorner")
passCorner.CornerRadius = UDim.new(0, 12)
passCorner.Parent = passwordFrame

local passStroke = Instance.new("UIStroke")
passStroke.Color = COLOR_ESP_VISIBLE
passStroke.Thickness = 2
passStroke.Parent = passwordFrame

local passTitle = Instance.new("TextLabel")
passTitle.Size = UDim2.new(1, -20, 0, 30)
passTitle.Position = UDim2.new(0, 10, 0, 8)
passTitle.BackgroundTransparency = 1
passTitle.Text = "Введите пароль"
passTitle.TextColor3 = COLOR_TEXT
passTitle.Font = FONT
passTitle.TextSize = 16
passTitle.Parent = passwordFrame

local passBox = Instance.new("TextBox")
passBox.Size = UDim2.new(1, -20, 0, 34)
passBox.Position = UDim2.new(0, 10, 0, 42)
passBox.BackgroundColor3 = Color3.fromRGB(70, 35, 55)
passBox.TextColor3 = COLOR_TEXT
passBox.PlaceholderText = "Введите пароль"
passBox.Text = ""
passBox.Font = FONT
passBox.TextSize = 14
passBox.Parent = passwordFrame

local passOk = Instance.new("TextButton")
passOk.Size = UDim2.new(1, -20, 0, 32)
passOk.Position = UDim2.new(0, 10, 0, 86)
passOk.BackgroundColor3 = COLOR_BTN_BG
passOk.TextColor3 = COLOR_TEXT
passOk.Font = FONT
passOk.TextSize = 14
passOk.Text = "Войти"
passOk.Parent = passwordFrame

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(1, 0, 1, 0)
panel.Position = UDim2.new(0, 0, 0, 0)
panel.BackgroundColor3 = Color3.fromRGB(60, 30, 45)
panel.BackgroundTransparency = 0.05
panel.Visible = false
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 0)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(255, 150, 220)
panelStroke.Thickness = 3
panelStroke.Parent = panel

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(0, 600, 0, 60)
titleLabel.Position = UDim2.new(0, 40, 0, 20)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "team pr3typriinccess"
titleLabel.Font = FONT
titleLabel.TextSize = 34
titleLabel.TextColor3 = Color3.fromRGB(255, 150, 220)
titleLabel.TextStrokeTransparency = 0.2
titleLabel.Parent = panel

local panelDragging = false
local panelDragStart = nil
local panelStartPos = nil

titleLabel.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		panelDragging = true
		panelDragStart = input.Position
		panelStartPos = panel.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if panelDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - panelDragStart
		panel.Position = UDim2.new(
			panelStartPos.X.Scale, panelStartPos.X.Offset + delta.X,
			panelStartPos.Y.Scale, panelStartPos.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		panelDragging = false
	end
end)

local closePanel = Instance.new("TextButton")
closePanel.Size = UDim2.new(0, 40, 0, 40)
closePanel.Position = UDim2.new(1, -60, 0, 20)
closePanel.BackgroundColor3 = Color3.fromRGB(120, 40, 70)
closePanel.TextColor3 = COLOR_TEXT
closePanel.Font = FONT
closePanel.TextSize = 20
closePanel.Text = "X"
closePanel.Parent = panel

local function makeLabel(text, x, y)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, 300, 0, 22)
	l.Position = UDim2.new(0, x, 0, y)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Color3.fromRGB(255, 200, 235)
	l.Font = FONT
	l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = panel
	return l
end

local function makeButton(text, x, y, w, h)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, w or 260, 0, h or 40)
	b.Position = UDim2.new(0, x, 0, y)
	b.BackgroundColor3 = COLOR_BTN_BG
	b.TextColor3 = COLOR_TEXT
	b.Font = FONT
	b.TextSize = 14
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = panel
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(150, 80, 120)
	s.Thickness = 2
	s.Parent = b
	return b, s
end

makeLabel("ESP и Локи", 60, 100)
local espBtn, espStroke = makeButton("Смотреть связь :3", 60, 125)
local linesBtn, linesStroke = makeButton("Линии ESP: вкл", 60, 170)
local lockBtn, lockStroke = makeButton("Няшный лок (ближний): выкл", 60, 215)
local fastBtn, fastStroke = makeButton("Няшный лок (быстрый): выкл", 60, 260)
local tripBtn, tripStroke = makeButton("Ня~ трип :3", 60, 305)
local stretchBtn, stretchStroke = makeButton("Ня~ растяг :3", 60, 350)
local shootBtn, shootStroke = makeButton("Ножки в чулках :3: выкл", 60, 395)

makeLabel("Опасно", 60, 455)
local flyBtn, flyStroke = makeButton("FLY: выкл", 60, 480)
local noclipBtn, noclipStroke = makeButton("NOCLIP: выкл", 60, 525)

makeLabel("Команды: цвет ESP и аимбот", 420, 100)
local teamFrame = Instance.new("Frame")
teamFrame.Size = UDim2.new(0, 400, 0, 400)
teamFrame.Position = UDim2.new(0, 420, 0, 130)
teamFrame.BackgroundTransparency = 1
teamFrame.Parent = panel

local teamEmpty = Instance.new("TextLabel")
teamEmpty.Size = UDim2.new(1, 0, 0, 24)
teamEmpty.Position = UDim2.new(0, 0, 0, 0)
teamEmpty.BackgroundTransparency = 1
teamEmpty.Text = "В игре нет команд"
teamEmpty.TextColor3 = Color3.fromRGB(200, 150, 180)
teamEmpty.Font = FONT
teamEmpty.TextSize = 14
teamEmpty.TextXAlignment = Enum.TextXAlignment.Left
teamEmpty.Parent = teamFrame

local function refreshTeamColors()
	for _, t in ipairs(activeTargets) do
		if t.player then
			local c = teamColor(t.player)
			t.stroke.Color = c
			t.nameLabel.TextColor3 = c
			t.distLabel.TextColor3 = c
			t.tracerLine.BackgroundColor3 = c
		end
	end
end

local function rebuildTeamRows()
	for _, r in pairs(TEAM_ROWS) do
		r.row:Destroy()
	end
	TEAM_ROWS = {}
	local teamList = Teams:GetTeams()
	if #teamList == 0 then
		teamEmpty.Visible = true
		return
	end
	teamEmpty.Visible = false
	local idx = 0
	for _, team in ipairs(teamList) do
		local name = team.Name
		if TEAM_COLORS[name] == nil then
			local tc = team.TeamColor and team.TeamColor.Color or nil
			if tc and not (tc.R == 1 and tc.G == 1 and tc.B == 1) then
				TEAM_COLORS[name] = tc
			else
				TEAM_COLORS[name] = TEAM_PALETTE[(idx % #TEAM_PALETTE) + 1]
			end
		end
		if TEAM_AIM[name] == nil then
			TEAM_AIM[name] = true
		end
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 40)
		row.Position = UDim2.new(0, 0, 0, idx * 45)
		row.BackgroundTransparency = 1
		row.Parent = teamFrame

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0, 120, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = name
		lbl.TextColor3 = COLOR_TEXT
		lbl.Font = FONT
		lbl.TextSize = 14
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local aimBtn = Instance.new("TextButton")
		aimBtn.Size = UDim2.new(0, 110, 0, 30)
		aimBtn.Position = UDim2.new(0, 130, 0, 5)
		aimBtn.BackgroundColor3 = COLOR_BTN_BG
		aimBtn.TextColor3 = COLOR_TEXT
		aimBtn.Font = FONT
		aimBtn.TextSize = 12
		aimBtn.Text = "Аим: " .. (TEAM_AIM[name] and "вкл" or "выкл")
		aimBtn.Parent = row
		aimBtn.MouseButton1Click:Connect(function()
			TEAM_AIM[name] = not TEAM_AIM[name]
			aimBtn.Text = "Аим: " .. (TEAM_AIM[name] and "вкл" or "выкл")
		end)

		local colorBtn = Instance.new("TextButton")
		colorBtn.Size = UDim2.new(0, 60, 0, 30)
		colorBtn.Position = UDim2.new(0, 250, 0, 5)
		colorBtn.BackgroundColor3 = TEAM_COLORS[name]
		colorBtn.Text = ""
		colorBtn.Parent = row
		colorBtn.MouseButton1Click:Connect(function()
			local cur = TEAM_COLORS[name]
			local i = 1
			for j, c in ipairs(TEAM_PALETTE) do
				if c == cur then i = (j % #TEAM_PALETTE) + 1 break end
			end
			TEAM_COLORS[name] = TEAM_PALETTE[i]
			colorBtn.BackgroundColor3 = TEAM_PALETTE[i]
			refreshTeamColors()
		end)

		TEAM_ROWS[name] = {row = row, aimBtn = aimBtn, colorBtn = colorBtn}
		idx = idx + 1
	end
end

Teams.ChildAdded:Connect(rebuildTeamRows)
Teams.ChildRemoved:Connect(function(removed)
	if TEAM_ROWS[removed.Name] then
		TEAM_ROWS[removed.Name].row:Destroy()
		TEAM_ROWS[removed.Name] = nil
	end
end)

local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(1, -20, 0, 24)
credit.Position = UDim2.new(0, 10, 1, -40)
credit.BackgroundTransparency = 1
credit.Text = "team pr3typriinccess"
credit.TextColor3 = Color3.fromRGB(255, 180, 230)
credit.Font = FONT
credit.TextSize = 14
credit.Parent = panel

credit.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		creditClicks = creditClicks + 1
		if creditClicks >= 5 then
			creditClicks = 0
			pcall(function()
				localPlayer:Kick("すぐに")
			end)
		end
	end
end)

openButton.MouseButton1Click:Connect(function()
	if not authed then
		passwordFrame.Visible = not passwordFrame.Visible
	else
		panel.Visible = not panel.Visible
		openButton.Text = panel.Visible and "X" or "pr3 GUI"
	end
end)

passOk.MouseButton1Click:Connect(function()
	if passBox.Text == PASSWORD then
		authed = true
		passwordFrame.Visible = false
		panel.Visible = true
		openButton.Text = "X"
		rebuildTeamRows()
	else
		passBox.Text = ""
		passBox.PlaceholderText = "Неверный пароль"
	end
end)

closePanel.MouseButton1Click:Connect(function()
	panel.Visible = false
	openButton.Text = "pr3 GUI"
end)

local function getTeam(player)
	if player.Team then
		return player.Team.Name
	end
	return nil
end

local function teamColor(player)
	local tn = getTeam(player)
	if tn and TEAM_COLORS[tn] then
		return TEAM_COLORS[tn]
	end
	return COLOR_ESP_VISIBLE
end

local function teamAim(player)
	local tn = getTeam(player)
	if tn and TEAM_AIM[tn] ~= nil then
		return TEAM_AIM[tn]
	end
	return true
end

local function spawnKillEffect(position)
	local roll = math.random(1, 3)
	if roll == 1 then
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1, 1, 1)
		part.Position = position
		part.Anchored = true
		part.CanCollide = false
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(255, 120, 220)
		part.Transparency = 0.1
		part.Parent = workspace
		local light = Instance.new("PointLight")
		light.Color = part.Color
		light.Range = 20
		light.Brightness = 5
		light.Parent = part
		TweenService:Create(part, TweenInfo.new(0.7, Enum.EasingStyle.Quad), {
			Size = Vector3.new(14, 14, 14),
			Transparency = 1
		}):Play()
		TweenService:Create(light, TweenInfo.new(0.7), {Brightness = 0, Range = 0}):Play()
		task.delay(0.7, function() part:Destroy() end)
	elseif roll == 2 then
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(2, 2, 2)
		part.Position = position
		part.Anchored = true
		part.CanCollide = false
		part.Material = Enum.Material.ForceField
		part.Color = Color3.fromRGB(180, 120, 255)
		part.Transparency = 0.5
		part.Parent = workspace
		TweenService:Create(part, TweenInfo.new(1.2, Enum.EasingStyle.Sine), {
			Size = Vector3.new(10, 10, 10),
			Transparency = 1
		}):Play()
		task.delay(1.2, function() part:Destroy() end)
	else
		local part = Instance.new("Part")
		part.Size = Vector3.new(1, 1, 1)
		part.Position = position
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.Parent = workspace
		local fire = Instance.new("Fire")
		fire.Size = 8
		fire.Heat = 10
		fire.Color = Color3.fromRGB(255, 120, 60)
		fire.SecondaryColor = Color3.fromRGB(255, 200, 80)
		fire.Parent = part
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 140, 60)
		light.Range = 16
		light.Brightness = 4
		light.Parent = part
		task.delay(1.2, function() part:Destroy() end)
	end
end

local function attachDeathEffect(player)
	local function hookCharacter(char)
		local humanoid = char:WaitForChild("Humanoid", 5)
		if not humanoid then return end
		humanoid.Died:Connect(function()
			local pos = (char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position)
				or (char:FindFirstChild("Head") and char.Head.Position)
				or char:GetPivot().Position
			spawnKillEffect(pos)
		end)
	end
	if player.Character then hookCharacter(player.Character) end
	player.CharacterAdded:Connect(hookCharacter)
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= localPlayer then attachDeathEffect(p) end
end
Players.PlayerAdded:Connect(function(p)
	if p ~= localPlayer then attachDeathEffect(p) end
end)

local visRayParams = RaycastParams.new()
visRayParams.FilterType = Enum.RaycastFilterType.Exclude
visRayParams.IgnoreWater = true

local function isVisible(camera, model, part)
	local origin = camera.CFrame.Position
	local dir = part.Position - origin
	local ignore = {model}
	if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
	visRayParams.FilterDescendantsInstances = ignore
	local res = workspace:Raycast(origin, dir, visRayParams)
	if res then return false end
	local sp, on = camera:WorldToViewportPoint(part.Position)
	return on and sp.Z > 0
end

local function createBox(parentGui, tracerParent, adornee, nameText, enabled)
	local uid = tostring(math.random(1, 1e9))
	local billboard = Instance.new("BillboardGui")
	billboard.Name = uid .. "_ESP"
	billboard.Adornee = adornee
	billboard.Size = UDim2.fromScale(4.5, 7.2)
	billboard.AlwaysOnTop = true
	billboard.Enabled = enabled
	billboard.ResetOnSpawn = false
	billboard.Parent = parentGui

	local nl = Instance.new("TextLabel")
	nl.Size = UDim2.new(1, 0, 0.14, 0)
	nl.BackgroundTransparency = 1
	nl.Text = nameText
	nl.TextColor3 = COLOR_ESP_HIDDEN
	nl.TextStrokeTransparency = 0
	nl.Font = FONT
	nl.TextScaled = true
	nl.Parent = billboard

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0.9, 0, 0.72, 0)
	frame.Position = UDim2.new(0.05, 0, 0.14, 0)
	frame.BackgroundTransparency = 1
	frame.Parent = billboard

	local stroke = Instance.new("UIStroke")
	stroke.Color = COLOR_ESP_HIDDEN
	stroke.Thickness = 2
	stroke.Parent = frame

	local hpBg = Instance.new("Frame")
	hpBg.Size = UDim2.new(0.9, 0, 0.03, 0)
	hpBg.Position = UDim2.new(0.05, 0, 0.86, 0)
	hpBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	hpBg.BorderSizePixel = 0
	hpBg.Parent = billboard

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBg

	local dl = Instance.new("TextLabel")
	dl.Size = UDim2.new(1, 0, 0.13, 0)
	dl.Position = UDim2.new(0, 0, 0.87, 0)
	dl.BackgroundTransparency = 1
	dl.Text = "0м"
	dl.TextColor3 = COLOR_ESP_HIDDEN
	dl.TextStrokeTransparency = 0
	dl.Font = FONT
	dl.TextScaled = true
	dl.Parent = billboard

	local tracer = Instance.new("Frame")
	tracer.Name = uid .. "_Tracer"
	tracer.AnchorPoint = Vector2.new(0.5, 0.5)
	tracer.BorderSizePixel = 0
	tracer.BackgroundColor3 = COLOR_ESP_HIDDEN
	tracer.Visible = false
	tracer.Parent = tracerParent

	return {billboard = billboard, stroke = stroke, nameLabel = nl, distLabel = dl, hpFill = hpFill, hpBg = hpBg, tracerLine = tracer, player = nil}
end

local function setupPlayer(player)
	if player == localPlayer then return end
	local function build(char)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		if not hrp then return end
		local ui = createBox(playerGui, tracerGui, hrp, "связь: " .. player.Name, isEspEnabled)
		ui.character = char
		ui.hrp = hrp
		ui.player = player
		table.insert(activeTargets, ui)
	end
	if player.Character then task.spawn(build, player.Character) end
	player.CharacterAdded:Connect(build)
end

for _, p in ipairs(Players:GetPlayers()) do
	setupPlayer(p)
end
Players.PlayerAdded:Connect(setupPlayer)

local function getAllPlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character and teamAim(p) then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			local part = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
			if h and h.Health > 0 and part then
				table.insert(list, {model = p.Character, part = part, player = p})
			end
		end
	end
	return list
end

local function closestVisible(camera, list)
	local best, bestDist = nil, math.huge
	local origin = camera.CFrame.Position
	for _, t in ipairs(list) do
		if isVisible(camera, t.model, t.part) then
			local d = (t.part.Position - origin).Magnitude
			if d < bestDist then
				bestDist = d
				best = t.part
			end
		end
	end
	return best
end

local function fastestVisible(camera, list)
	local best, bestSpeed = nil, -1
	for _, t in ipairs(list) do
		if isVisible(camera, t.model, t.part) then
			local hrp = t.model:FindFirstChild("HumanoidRootPart")
			local speed = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
			if speed > bestSpeed then
				bestSpeed = speed
				best = t.part
			end
		end
	end
	return best
end

local colorCorrection = Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "TesterTrip2"
colorCorrection.Enabled = false
colorCorrection.Parent = workspace.CurrentCamera

local blurEffect = Instance.new("BlurEffect")
blurEffect.Name = "TesterTripBlur2"
blurEffect.Enabled = false
blurEffect.Parent = workspace.CurrentCamera

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera then return end

	if isTripActive then
		if os.clock() >= tripEndTime then
			isTripActive = false
			tripBtn.Text = "Ня~ трип :3"
			tripStroke.Color = Color3.fromRGB(150, 80, 120)
			colorCorrection.Negative = false
			colorCorrection.Enabled = false
			blurEffect.Enabled = false
		else
			local t = os.clock()
			camera.CFrame = camera.CFrame * CFrame.new(math.sin(t * 14) * 0.5, math.sin(t * 9) * 0.15, 0)
		end
	end

	camera.FieldOfView = isStretchEnabled and STRETCH_FOV or BASE_FOV

	if flyEnabled and flyVelocity then
		local char = localPlayer.Character
		if char then
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
			if move.Magnitude < 0.1 then move = camera.CFrame.LookVector end
			flyVelocity.Velocity = move.Unit * FLY_SPEED
		end
	end

	if noclipEnabled then
		local char = localPlayer.Character
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					p.CanCollide = false
				end
			end
		end
	end

	if shootEnabled and (tick() - lastShot) >= SHOOT_INTERVAL then
		lastShot = tick()
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(CENTER_X, CENTER_Y, 0, true, game, 1)
			VirtualInputManager:SendMouseButtonEvent(CENTER_X, CENTER_Y, 0, false, game, 1)
		end)
	end

	local origin = camera.CFrame.Position
	local screenBottom = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)

	for i = #activeTargets, 1, -1 do
		local t = activeTargets[i]
		local part = t.hrp
		local model = t.character
		if part and part.Parent and model and model.Parent then
			local c = teamColor(t.player)
			t.billboard.Enabled = isEspEnabled
			if isEspEnabled then
				t.stroke.Color = c
				t.nameLabel.TextColor3 = c
				t.distLabel.TextColor3 = c
				local h = model:FindFirstChildOfClass("Humanoid")
				if h and t.hpFill then
					local ratio = math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1)
					t.hpFill.Size = UDim2.new(ratio, 0, 1, 0)
					if ratio > 0.5 then
						t.hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
					elseif ratio > 0.25 then
						t.hpFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
					else
						t.hpFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
					end
				end
				local ignore = {model}
				if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
				rayParams.FilterDescendantsInstances = ignore
				local dir = part.Position - origin
				local res = workspace:Raycast(origin, dir, rayParams)
				local hidden = res ~= nil
				t.distLabel.Text = math.floor(dir.Magnitude * STUDS_TO_METERS) .. "м"
				local sp = camera:WorldToViewportPoint(part.Position - Vector3.new(0, 2.5, 0))
				if isLinesEnabled and sp.Z > 0 then
					local tp = Vector2.new(sp.X, sp.Y)
					local center = (screenBottom + tp) / 2
					local diff = tp - screenBottom
					t.tracerLine.Position = UDim2.fromOffset(center.X, center.Y)
					t.tracerLine.Size = UDim2.fromOffset(diff.Magnitude, 1.5)
					t.tracerLine.Rotation = math.deg(math.atan2(diff.Y, diff.X))
					t.tracerLine.BackgroundColor3 = c
					t.tracerLine.Visible = true
				else
					t.tracerLine.Visible = false
				end
				t.stroke.Transparency = hidden and 0.5 or 0
			else
				t.tracerLine.Visible = false
			end
		else
			t.billboard:Destroy()
			t.tracerLine:Destroy()
			table.remove(activeTargets, i)
		end
	end

	if isLockToggled and lockMode then
		local list = getAllPlayers()
		local targetPart
		if lockMode == "fastest" then
			targetPart = fastestVisible(camera, list)
		else
			targetPart = closestVisible(camera, list)
		end
		if targetPart then
			camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position, targetPart.Position), 0.2)
		end
	end
end)

local function setBtn(b, s, on, onText, offText)
	b.Text = on and onText or offText
	s.Color = on and COLOR_ESP_VISIBLE or Color3.fromRGB(150, 80, 120)
end

espBtn.MouseButton1Click:Connect(function()
	isEspEnabled = not isEspEnabled
	setBtn(espBtn, espStroke, isEspEnabled, "Связь смотрится :3", "Смотреть связь :3")
end)

linesBtn.MouseButton1Click:Connect(function()
	isLinesEnabled = not isLinesEnabled
	setBtn(linesBtn, linesStroke, isLinesEnabled, "Линии ESP: вкл", "Линии ESP: выкл")
end)

lockBtn.MouseButton1Click:Connect(function()
	lockMode = (lockMode == "closest") and nil or "closest"
	setBtn(lockBtn, lockStroke, lockMode == "closest", "Няшный лок (ближний): вкл", "Няшный лок (ближний): выкл")
	setBtn(fastBtn, fastStroke, false, "Няшный лок (быстрый): вкл", "Няшный лок (быстрый): выкл")
end)

fastBtn.MouseButton1Click:Connect(function()
	lockMode = (lockMode == "fastest") and nil or "fastest"
	setBtn(fastBtn, fastStroke, lockMode == "fastest", "Няшный лок (быстрый): вкл", "Няшный лок (быстрый): выкл")
	setBtn(lockBtn, lockStroke, false, "Няшный лок (ближний): вкл", "Няшный лок (ближний): выкл")
end)

tripBtn.MouseButton1Click:Connect(function()
	if isTripActive then return end
	isTripActive = true
	tripEndTime = os.clock() + 10
	setBtn(tripBtn, tripStroke, true, "Трип идёт ~ :3", "Ня~ трип :3")
	colorCorrection.Enabled = true
	colorCorrection.Negative = true
	colorCorrection.Contrast = 0.75
	colorCorrection.Saturation = 0.8
	colorCorrection.Brightness = 0.1
	colorCorrection.TintColor = Color3.fromRGB(255, 200, 255)
	blurEffect.Enabled = true
	blurEffect.Size = 6
end)

stretchBtn.MouseButton1Click:Connect(function()
	isStretchEnabled = not isStretchEnabled
	setBtn(stretchBtn, stretchStroke, isStretchEnabled, "Растяг ~ :3", "Ня~ растяг :3")
	if not isStretchEnabled then workspace.CurrentCamera.FieldOfView = BASE_FOV end
end)

shootBtn.MouseButton1Click:Connect(function()
	shootEnabled = not shootEnabled
	setBtn(shootBtn, shootStroke, shootEnabled, "Ножки в чулках :3: вкл", "Ножки в чулках :3: выкл")
end)

flyBtn.MouseButton1Click:Connect(function()
	if flyEnabled then
		flyEnabled = false
		setBtn(flyBtn, flyStroke, false, "FLY: вкл", "FLY: выкл")
		if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
		local char = localPlayer.Character
		if char then
			local h = char:FindFirstChildOfClass("Humanoid")
			if h then h.PlatformStand = false end
		end
	else
		local char = localPlayer.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local h = char:FindFirstChildOfClass("Humanoid")
			if hrp and h then
				flyEnabled = true
				setBtn(flyBtn, flyStroke, true, "FLY: вкл", "FLY: выкл")
				h.PlatformStand = true
				if flyVelocity then flyVelocity:Destroy() end
				flyVelocity = Instance.new("BodyVelocity")
				flyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				flyVelocity.Velocity = Vector3.zero
				flyVelocity.Parent = hrp
			end
		end
	end
end)

noclipBtn.MouseButton1Click:Connect(function()
	noclipEnabled = not noclipEnabled
	setBtn(noclipBtn, noclipStroke, noclipEnabled, "NOCLIP: вкл", "NOCLIP: выкл")
	local char = localPlayer.Character
	if char then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				p.CanCollide = not noclipEnabled
			end
		end
	end
end)

local lockCircle = Instance.new("TextButton")
lockCircle.Size = UDim2.new(0, 70, 0, 70)
lockCircle.AnchorPoint = Vector2.new(0.5, 0.5)
lockCircle.Position = UDim2.new(1, -70, 1, -120)
lockCircle.BackgroundColor3 = COLOR_BTN_BG
lockCircle.BackgroundTransparency = 0.15
lockCircle.TextColor3 = COLOR_TEXT
lockCircle.Font = FONT
lockCircle.TextScaled = true
lockCircle.Text = "ня~ :3"
lockCircle.Parent = screenGui

local circleCorner = Instance.new("UICorner")
circleCorner.CornerRadius = UDim.new(0.5, 0)
circleCorner.Parent = lockCircle

local circleStroke = Instance.new("UIStroke")
circleStroke.Color = COLOR_ESP_HIDDEN
circleStroke.Thickness = 2
circleStroke.Parent = lockCircle

local dragging, dragStart, startPos, dragMoved = false, nil, nil, false
lockCircle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragMoved = false
		dragStart = input.Position
		startPos = lockCircle.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		if delta.Magnitude > 5 then dragMoved = true end
		lockCircle.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

lockCircle.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not dragMoved then
			isLockToggled = not isLockToggled
			circleStroke.Color = isLockToggled and COLOR_ESP_VISIBLE or COLOR_ESP_HIDDEN
			lockCircle.BackgroundColor3 = isLockToggled and COLOR_BTN_ON or COLOR_BTN_BG
			lockCircle.Text = isLockToggled and "лок ~ :3" or "ня~ :3"
		end
		dragging = false
	end
end)
