
local startedAt = os.clock()
local logLines = {}
local debugGui, debugFrame, debugLabel

local function addLog(message)
	message = tostring(message)
	table.insert(logLines, message)
	while #logLines > 9 do
		table.remove(logLines, 1)
	end
	if debugLabel and debugLabel.Parent then
		debugLabel.Text = table.concat(logLines, "\n")
	end
	print(message)
end

pcall(function()
	local plr = game:GetService("Players").LocalPlayer
	local pg = plr and plr:FindFirstChild("PlayerGui")
	if not pg then return end

	debugGui = Instance.new("ScreenGui")
	debugGui.Name = "ClipperHub_Debug"
	debugGui.IgnoreGuiInset = true
	debugGui.DisplayOrder = 100
	debugGui.Parent = pg

	debugFrame = Instance.new("Frame")
	debugFrame.Size = UDim2.fromOffset(340, 150)
	debugFrame.Position = UDim2.fromOffset(12, 44)
	debugFrame.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
	debugFrame.BackgroundTransparency = 0.1
	debugFrame.BorderSizePixel = 0
	debugFrame.Visible = false
	debugFrame.Parent = debugGui
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(0, 8)
	dc.Parent = debugFrame
	local ds = Instance.new("UIStroke")
	ds.Color = Color3.fromRGB(0, 150, 255)
	ds.Thickness = 1
	ds.Transparency = 0.3
	ds.Parent = debugFrame

	debugLabel = Instance.new("TextLabel")
	debugLabel.Size = UDim2.new(1, -16, 1, -16)
	debugLabel.Position = UDim2.fromOffset(8, 8)
	debugLabel.BackgroundTransparency = 1
	debugLabel.Text = ""
	debugLabel.Font = Enum.Font.Code
	debugLabel.TextSize = 10
	debugLabel.TextColor3 = Color3.fromRGB(180, 225, 255)
	debugLabel.TextWrapped = true
	debugLabel.TextXAlignment = Enum.TextXAlignment.Left
	debugLabel.TextYAlignment = Enum.TextYAlignment.Top
	debugLabel.Parent = debugFrame

	local logBtn = Instance.new("TextButton")
	logBtn.Size = UDim2.fromOffset(44, 26)
	logBtn.Position = UDim2.fromOffset(12, 12)
	logBtn.BackgroundColor3 = Color3.fromRGB(17, 23, 38)
	logBtn.BorderSizePixel = 0
	logBtn.Text = "LOG"
	logBtn.Font = Enum.Font.GothamBold
	logBtn.TextSize = 11
	logBtn.TextColor3 = Color3.fromRGB(120, 205, 255)
	logBtn.Parent = debugGui
	local lc = Instance.new("UICorner")
	lc.CornerRadius = UDim.new(0, 6)
	lc.Parent = logBtn
	logBtn.MouseButton1Click:Connect(function()
		debugFrame.Visible = not debugFrame.Visible
	end)
end)

addLog("[ClipperHub] mulai...")

local loaded, loadError = pcall(function()

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then error("Players.LocalPlayer tidak ditemukan. Script ini harus jadi LocalScript / dijalankan di client.") end
local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 5)
if not playerGui then error("PlayerGui tidak ditemukan pada pemain.") end
local camera = workspace.CurrentCamera

local CONFIG = {
	Name = "ClipperHub",
	Version = "2.3",
	LogoAsset = "rbxassetid://102269948329032",
	ToggleKey = Enum.KeyCode.P,
	Width = 700,
	Height = 440,
}

local TAB_ICONS = {
	Home       = "rbxassetid://7733960981",
	Pengaturan = "rbxassetid://7734053495",
	Kontrol    = "rbxassetid://7734058803",
	Visual     = "rbxassetid://7734021595",
	MainFarm   = "rbxassetid://7743872071",
	DeepFreeze = "rbxassetid://7734059180",
	Upgrade    = "rbxassetid://7743874262",
	AutoSell   = "rbxassetid://7734056813",
}

local C = {
	bg        = Color3.fromRGB(8, 10, 18),
	bgSoft    = Color3.fromRGB(13, 17, 28),
	panel     = Color3.fromRGB(17, 23, 38),
	card      = Color3.fromRGB(23, 31, 50),
	cardHover = Color3.fromRGB(31, 43, 70),
	blue      = Color3.fromRGB(0, 150, 255),
	blueDeep  = Color3.fromRGB(0, 95, 190),
	blueSoft  = Color3.fromRGB(55, 180, 255),
	text      = Color3.fromRGB(238, 245, 255),
	dim       = Color3.fromRGB(145, 160, 195),
	line      = Color3.fromRGB(35, 55, 90),
}

local Tempete = {
	Theme = C,
	Settings = { Animate = true, Duration = 0.18, Hover = true, NotifyDuration = 3 },
}

local function make(className, props, parent)
	local inst = Instance.new(className)
	for key, value in pairs(props) do
		inst[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function round(inst, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = inst
	return corner
end

local function outline(inst, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or C.blue
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.35
	stroke.Parent = inst
	return stroke
end

local function inset(inst, px)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, px)
	pad.PaddingBottom = UDim.new(0, px)
	pad.PaddingLeft = UDim.new(0, px)
	pad.PaddingRight = UDim.new(0, px)
	pad.Parent = inst
	return pad
end

local function stack(inst, gap)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap or 8)
	list.Parent = inst
	return list
end

local function tween(inst, goal, duration)
	if Tempete.Settings.Animate then
		local info = TweenInfo.new(duration or Tempete.Settings.Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(inst, info, goal):Play()
	else
		for key, value in pairs(goal) do
			inst[key] = value
		end
	end
end

local function hover(btn, normal, over, isActive)
	btn.MouseEnter:Connect(function()
		if Tempete.Settings.Hover and not (isActive and isActive()) then
			tween(btn, { BackgroundColor3 = over })
		end
	end)
	btn.MouseLeave:Connect(function()
		if Tempete.Settings.Hover then
			tween(btn, { BackgroundColor3 = (isActive and isActive()) and C.blueDeep or normal })
		end
	end)
end

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[ClipperHub] " .. tostring(err))
	end
end

local function draggable(handle, target, connections)
	local active = false
	local start, origin
	table.insert(connections, handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active = true
			start = input.Position
			origin = target.Position
		end
	end))
	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if not active then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local delta = input.Position - start
		target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active = false
		end
	end))
end

local TabMT = {}
TabMT.__index = TabMT

local function addCard(tab, height)
	local frame = make("Frame", {
		Size = UDim2.new(1, -4, 0, height),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		LayoutOrder = tab._order,
	}, tab.Frame)
	tab._order += 1
	round(frame, 9)
	local stroke = outline(frame, C.line, 1, 0.35)
	table.insert(tab.Window._strokes, stroke)
	table.insert(tab.Window._cards, frame)
	return frame
end

function TabMT:AddSection(title)
	local frame = make("Frame", {
		Size = UDim2.new(1, -4, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
	}, self.Frame)
	self._order += 1
	local label = make("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "-- " .. tostring(title) .. " --",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.blueSoft,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	inset(label, 4)
	return frame
end

function TabMT:AddLabel(text, height)
	local frame = addCard(self, height or 36)
	local label = make("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = C.text,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	return label
end

function TabMT:AddButton(text, callback)
	local button = make("TextButton", {
		Size = UDim2.new(1, -4, 0, 42),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = self._order,
	}, self.Frame)
	self._order += 1
	round(button, 9)
	local stroke = outline(button, C.line, 1, 0.35)
	table.insert(self.Window._strokes, stroke)
	table.insert(self.Window._cards, button)

	make("Frame", {
		Size = UDim2.fromOffset(3, 20),
		Position = UDim2.fromOffset(0, 11),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, button)
	make("TextLabel", {
		Size = UDim2.new(1, -30, 1, 0),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, button)

	hover(button, C.card, C.cardHover)
	button.MouseButton1Click:Connect(function()
		safeCall(callback)
	end)
	return button
end

function TabMT:AddToggle(text, default, callback)
	local frame = addCard(self, 44)
	make("TextLabel", {
		Size = UDim2.new(1, -70, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)

	local state = default == true
	local box = make("TextButton", {
		Size = UDim2.fromOffset(44, 24),
		Position = UDim2.new(1, -56, 0.5, -12),
		BackgroundColor3 = state and C.blue or C.bg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
	}, frame)
	round(box, 12)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
		BackgroundColor3 = state and Color3.new(1, 1, 1) or C.dim,
		BorderSizePixel = 0,
	}, box)
	round(knob, 9)

	box.MouseButton1Click:Connect(function()
		state = not state
		tween(box, { BackgroundColor3 = state and C.blue or C.bg })
		tween(knob, {
			Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = state and Color3.new(1, 1, 1) or C.dim,
		})
		safeCall(callback, state)
	end)
	return frame
end

function TabMT:AddSlider(text, min, max, default, callback, decimals)
	min = min or 0
	max = max or 100
	decimals = decimals or 0

	local frame = addCard(self, 64)
	make("TextLabel", {
		Size = UDim2.new(1, -90, 0, 20),
		Position = UDim2.fromOffset(12, 7),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	local valueLabel = make("TextLabel", {
		Size = UDim2.fromOffset(70, 20),
		Position = UDim2.new(1, -80, 0, 7),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.blueSoft,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, frame)

	local track = make("Frame", {
		Size = UDim2.new(1, -28, 0, 6),
		Position = UDim2.fromOffset(14, 40),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
	}, frame)
	round(track, 3)
	local fill = make("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, track)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, track)
	round(knob, 7)

	local function apply(value, notify)
		value = math.clamp(value, min, max)
		local ratio = (max > min) and ((value - min) / (max - min)) or 0
		fill.Size = UDim2.fromScale(ratio, 1)
		knob.Position = UDim2.fromScale(ratio, 0.5)
		valueLabel.Text = string.format("%." .. decimals .. "f", value)
		if notify then safeCall(callback, value) end
	end

	apply(default or min, false)

	local dragging = false
	local function update(input)
		local pos = track.AbsolutePosition.X
		local size = math.max(1, track.AbsoluteSize.X)
		local ratio = math.clamp((input.Position.X - pos) / size, 0, 1)
		apply(min + ratio * (max - min), true)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(input)
		end
	end)
	table.insert(self.Window._connections, UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			update(input)
		end
	end))
	table.insert(self.Window._connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	return frame
end

function TabMT:AddTextBox(placeholder, callback)
	local frame = addCard(self, 56)
	local box = make("TextBox", {
		Size = UDim2.new(1, -24, 0, 36),
		Position = UDim2.fromOffset(12, 10),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = tostring(placeholder),
		PlaceholderColor3 = C.dim,
		TextColor3 = C.text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		ClearTextOnFocus = false,
	}, frame)
	round(box, 8)
	outline(box, C.line, 1, 0.35)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then safeCall(callback, box.Text) end
	end)
	return box
end

function Tempete:CreateWindow(opts)
	opts = opts or {}
	local name = opts.Name or CONFIG.Name
	local version = opts.Version or CONFIG.Version
	local logoAsset = opts.Logo or CONFIG.LogoAsset
	local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local baseW = math.min(opts.Width or CONFIG.Width, viewport.X - 32)
	local baseH = math.min(opts.Height or CONFIG.Height, viewport.Y - 32)
	local baseSize = UDim2.fromOffset(math.floor(baseW), math.floor(baseH))

	local uiHost = playerGui
	pcall(function()
		local h
		if type(gethui) == "function" then
			h = gethui()
		elseif type(get_hui) == "function" then
			h = get_hui()
		elseif type(syn) == "table" and type(syn.protect_gui) == "function" then
			h = game:GetService("CoreGui")
		end
		if h then uiHost = h end
	end)

	local gui = make("ScreenGui", {
		Name = "ClipperHub_TempeteUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 2147483646,
	})
	pcall(function()
		if type(syn) == "table" and type(syn.protect_gui) == "function" then
			syn.protect_gui(gui)
		end
	end)
	pcall(function() gui.Parent = uiHost end)
	if gui.Parent ~= uiHost then
		uiHost = playerGui
		gui.Parent = uiHost
	end
	addLog("[ClipperHub] ScreenGui dibuat di " .. tostring(uiHost.Name))

	local main = make("Frame", {
		Name = "MainWindow",
		Size = baseSize,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	round(main, 14)
	local mainStroke = outline(main, C.blue, 1.5, 0.35)

	local topbar = make("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 58),
		BackgroundColor3 = C.bgSoft,
		BorderSizePixel = 0,
	}, main)
	make("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, topbar)

	local logoBox = make("Frame", {
		Name = "LogoBox",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.fromOffset(8, 7),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, topbar)
	round(logoBox, 10)
	outline(logoBox, C.blue, 1, 0.3)
	local logo = make("ImageLabel", {
		Name = "Logo",
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromOffset(6, 6),
		BackgroundTransparency = 1,
		Image = logoAsset,
		ScaleType = Enum.ScaleType.Fit,
	}, logoBox)

	make("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -170, 0, 24),
		Position = UDim2.fromOffset(62, 10),
		BackgroundTransparency = 1,
		Text = name,
		Font = Enum.Font.GothamBold,
		TextSize = 19,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, topbar)
	make("TextLabel", {
		Name = "Subtitle",
		Size = UDim2.new(1, -170, 0, 18),
		Position = UDim2.fromOffset(63, 34),
		BackgroundTransparency = 1,
		Text = "Tempete UI  |  v" .. version,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, topbar)

	local minBtn = make("TextButton", {
		Name = "Minimize",
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -80, 0.5, -15),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "-",
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = C.text,
	}, topbar)
	round(minBtn, 8)
	local closeBtn = make("TextButton", {
		Name = "Close",
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -44, 0.5, -15),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "x",
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = C.text,
	}, topbar)
	round(closeBtn, 8)
	hover(minBtn, C.card, C.blueDeep)
	hover(closeBtn, C.card, Color3.fromRGB(200, 45, 60))

	local body = make("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 1, -86),
		Position = UDim2.fromOffset(0, 58),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
	}, main)
	local sidebar = make("ScrollingFrame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 158, 1, 0),
		BackgroundColor3 = C.bgSoft,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.blue,
		ScrollBarImageTransparency = 0.3,
		HorizontalScrollBarInset = Enum.ScrollBarInset.None,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		Selectable = false,
	}, body)
	local sidebarList = Instance.new("UIListLayout")
	sidebarList.FillDirection = Enum.FillDirection.Vertical
	sidebarList.SortOrder = Enum.SortOrder.LayoutOrder
	sidebarList.Padding = UDim.new(0, 8)
	sidebarList.Parent = sidebar
	local sidebarPad = Instance.new("UIPadding")
	sidebarPad.PaddingTop = UDim.new(0, 12)
	sidebarPad.PaddingLeft = UDim.new(0, 8)
	sidebarPad.PaddingRight = UDim.new(0, 8)
	sidebarPad.Parent = sidebar
	make("Frame", {
		Name = "Divider",
		Size = UDim2.fromOffset(2, math.floor(baseH) - 86),
		Position = UDim2.fromOffset(158, 0),
		BackgroundColor3 = C.line,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
	}, body)
	local content = make("ScrollingFrame", {
		Name = "Content",
		Size = UDim2.new(1, -160, 1, 0),
		Position = UDim2.fromOffset(160, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.blue,
		ScrollBarImageTransparency = 0.3,
		HorizontalScrollBarInset = Enum.ScrollBarInset.None,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
	}, body)

	local footer = make("Frame", {
		Name = "Footer",
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.new(0, 0, 1, -28),
		BackgroundColor3 = C.bgSoft,
		BorderSizePixel = 0,
	}, main)
	local statusLabel = make("TextLabel", {
		Name = "Status",
		Size = UDim2.new(1, -130, 1, 0),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Text = "Siap. Ketuk logo ClipperHub untuk buka/tutup UI.",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, footer)
	local keyHint = make("TextLabel", {
		Name = "KeyHint",
		Size = UDim2.fromOffset(110, 28),
		Position = UDim2.new(1, -120, 0, 0),
		BackgroundTransparency = 1,
		Text = "ClipperHub",
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.blueSoft,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, footer)

	local toasts = make("Frame", {
		Name = "Toasts",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, gui)

	local window = {
		Gui = gui, Main = main, Topbar = topbar, Body = body,
		Sidebar = sidebar, Content = content, Footer = footer,
		Logo = logo, StatusLabel = statusLabel,
		Tabs = {}, ActiveTab = nil, Visible = true, Minimized = false,
		Scale = 1, Rebinding = false,
		_surfaces = { main, topbar, body, sidebar, footer },
		_cards = {}, _strokes = { mainStroke }, _connections = {},
	}

	table.insert(window._connections, sidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sidebar.CanvasSize = UDim2.new(0, 0, 0,
			math.max(sidebar.AbsoluteWindowSize.Y, sidebarList.AbsoluteContentSize.Y + 24))
	end))
	table.insert(window._connections, content:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		if window.ActiveTab then
			content.CanvasSize = UDim2.new(0, 0, 0,
				math.max(content.AbsoluteWindowSize.Y, window.ActiveTab.Layout.AbsoluteContentSize.Y + 24))
		end
	end))

	function window:SetStatus(text)
		statusLabel.Text = tostring(text)
	end

	function window:Notify(message, duration)
		local index = #toasts:GetChildren()
		local y = 66 + index * 56
		local toast = make("Frame", {
			Size = UDim2.fromOffset(300, 48),
			Position = UDim2.new(1, -16, 1, -(y - 8)),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = C.panel,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, toasts)
		round(toast, 10)
		outline(toast, C.blue, 1, 0.3)
		local bar = make("Frame", {
			Size = UDim2.fromOffset(4, 48),
			BackgroundColor3 = C.blue,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, toast)
		local label = make("TextLabel", {
			Size = UDim2.new(1, -28, 1, 0),
			Position = UDim2.fromOffset(16, 0),
			BackgroundTransparency = 1,
			Text = tostring(message),
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = C.text,
			TextTransparency = 1,
			TextWrapped = true,
		}, toast)
		tween(toast, { BackgroundTransparency = 0, Position = UDim2.new(1, -16, 1, -y) }, 0.2)
		tween(bar, { BackgroundTransparency = 0 }, 0.2)
		tween(label, { TextTransparency = 0 }, 0.2)
		task.delay(duration or Tempete.Settings.NotifyDuration, function()
			if toast.Parent ~= toasts then return end
			tween(toast, { BackgroundTransparency = 1, Position = UDim2.new(1, -16, 1, -(y - 16)) }, 0.25)
			tween(bar, { BackgroundTransparency = 1 }, 0.25)
			tween(label, { TextTransparency = 1 }, 0.25)
			task.wait(0.3)
			toast:Destroy()
		end)
	end

	function window:Toggle(force)
		if force == true then
			window.Visible = true
		elseif force == false then
			window.Visible = false
		else
			window.Visible = not window.Visible
		end
		if window.Visible and window.Minimized then
			window:Minimize(false)
		end
		main.Visible = window.Visible
	end

	function window:Minimize(force)
		if force == nil then
			window.Minimized = not window.Minimized
		else
			window.Minimized = force == true
		end
		body.Visible = true
		footer.Visible = true
		minBtn.Text = "-"
		main.Visible = not window.Minimized and window.Visible
	end

	function window:SetScale(scale)
		window.Scale = math.clamp(scale, 0.6, 1.25)
		main.Size = UDim2.fromOffset(math.floor(baseW * window.Scale), math.floor(baseH * window.Scale))
		for _, tab in ipairs(window.Tabs) do
			window:RefreshCanvas(tab)
		end
	end

	function window:GetTab(tabName)
		for _, tab in ipairs(window.Tabs) do
			if tab.Name == tabName then
				return tab
			end
		end
		return nil
	end

	function window:RefreshCanvas(tab)
		if not tab then return end
		task.defer(function()
			if window._destroyed or window.ActiveTab ~= tab then return end
			local height = tab.Layout.AbsoluteContentSize.Y + 24
			content.CanvasSize = UDim2.new(0, 0, 0, math.max(content.AbsoluteWindowSize.Y, height))
		end)
	end

	function window:RefreshSidebar()
		sidebar.CanvasSize = UDim2.new(0, 0, 0,
			math.max(sidebar.AbsoluteWindowSize.Y, sidebarList.AbsoluteContentSize.Y + 24))
	end

	function window:SelectTab(tab)
		if not tab then return end
		window.ActiveTab = tab
		content.CanvasPosition = Vector2.new(0, 0)
		for _, other in ipairs(window.Tabs) do
			local active = other == tab
			other.Active = active
			other.Frame.Visible = active
			other.Button.BackgroundColor3 = active and C.blueDeep or C.card
			other.Label.TextColor3 = active and C.text or C.dim
			if other.Icon then
				other.Icon.ImageColor3 = active and C.text or C.dim
			end
			other.Accent.Visible = active
		end
		window:RefreshCanvas(tab)
		window:SetStatus("Tab: " .. tab.Name)
	end

	function window:SetTransparency(alpha)
		alpha = math.clamp(alpha, 0, 1)
		for _, inst in ipairs(window._surfaces) do
			inst.BackgroundTransparency = alpha
		end
		for _, inst in ipairs(window._cards) do
			inst.BackgroundTransparency = alpha
		end
	end

	function window:SetBorder(on)
		for _, stroke in ipairs(window._strokes) do
			stroke.Transparency = on and 0.35 or 1
		end
	end

	function window:SetDarkMode(on)
		main.BackgroundColor3 = on and C.bg or Color3.fromRGB(16, 22, 38)
		topbar.BackgroundColor3 = on and C.bgSoft or Color3.fromRGB(22, 30, 50)
		body.BackgroundColor3 = on and C.bg or Color3.fromRGB(16, 22, 38)
		sidebar.BackgroundColor3 = on and C.bgSoft or Color3.fromRGB(22, 30, 50)
		footer.BackgroundColor3 = on and C.bgSoft or Color3.fromRGB(22, 30, 50)
	end

	function window:AddTab(tabName, icon)
		local tab = { Name = tabName, Window = window, _order = 0 }

		local button = make("TextButton", {
			Name = "Tab_" .. tabName,
			Size = UDim2.new(1, -16, 0, 40),
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = #window.Tabs + 1,
		}, sidebar)
		round(button, 8)
		local tabStroke = outline(button, C.line, 1, 0.35)
		local accent = make("Frame", {
			Size = UDim2.fromOffset(3, 22),
			Position = UDim2.fromOffset(0, 9),
			BackgroundColor3 = C.blue,
			BorderSizePixel = 0,
			Visible = false,
		}, button)
		local iconImage
		if icon then
			iconImage = make("ImageLabel", {
				Name = "Icon",
				Size = UDim2.fromOffset(18, 18),
				Position = UDim2.fromOffset(10, 11),
				BackgroundTransparency = 1,
				Image = icon,
				ImageColor3 = C.dim,
				ScaleType = Enum.ScaleType.Fit,
			}, button)
		end
		local label = make("TextLabel", {
			Size = UDim2.new(1, iconImage and -44 or -30, 1, 0),
			Position = UDim2.fromOffset(iconImage and 36 or 14, 0),
			BackgroundTransparency = 1,
			Text = tabName,
			Font = Enum.Font.GothamSemibold,
			TextSize = 12,
			TextColor3 = C.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, button)
		hover(button, C.card, C.cardHover, function() return window.ActiveTab == tab end)

		local frame = make("Frame", {
			Name = "Page_" .. tabName,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
		}, content)
		local layout = stack(frame, 10)
		inset(frame, 10)

		tab.Button = button
		tab.Accent = accent
		tab.Icon = iconImage
		tab.Label = label
		tab.Frame = frame
		tab.Layout = layout

		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			if window.ActiveTab == tab then
				window:RefreshCanvas(tab)
			end
		end)
		button.MouseButton1Click:Connect(function()
			window:SelectTab(tab)
		end)
		pcall(function()
			button.TouchTap:Connect(function()
				window:SelectTab(tab)
			end)
		end)

		table.insert(window.Tabs, tab)
		table.insert(window._cards, button)
		table.insert(window._strokes, tabStroke)
		window:RefreshSidebar()
		if #window.Tabs == 1 then
			window:SelectTab(tab)
		end
		return setmetatable(tab, TabMT)
	end

	function window:Destroy()
		if window._destroyed then return end
		window._destroyed = true
		for _, connection in ipairs(window._connections) do
			connection:Disconnect()
		end
		gui:Destroy()
		floatGui:Destroy()
	end

	draggable(topbar, main, window._connections)

	local floatGui = make("ScreenGui", {
		Name = "ClipperHub_Float",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 2147483647,
	})
	pcall(function()
		if type(syn) == "table" and type(syn.protect_gui) == "function" then
			syn.protect_gui(floatGui)
		end
	end)
	pcall(function() floatGui.Parent = uiHost end)
	if floatGui.Parent ~= uiHost then
		floatGui.Parent = playerGui
	end

	local floatBtn = make("ImageButton", {
		Name = "FloatToggle",
		Size = UDim2.fromOffset(52, 52),
		Position = UDim2.fromOffset(12, 130),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Image = CONFIG.LogoAsset,
		ImageColor3 = Color3.new(1, 1, 1),
		ScaleType = Enum.ScaleType.Fit,
	}, floatGui)
	round(floatBtn, 15)
	outline(floatBtn, C.blue, 1.5, 0.25)
	floatBtn.MouseButton1Click:Connect(function()
		window:Toggle()
	end)
	draggable(floatBtn, floatBtn, window._connections)
	window.FloatGui = floatGui
	window.FloatButton = floatBtn

	task.spawn(function()
		while not window._destroyed do
			task.wait(1)
			if gui.Parent ~= uiHost then
				pcall(function() gui.Parent = uiHost end)
			end
			if floatGui.Parent ~= uiHost then
				pcall(function() floatGui.Parent = uiHost end)
			end
			if floatBtn.Parent ~= floatGui then
				pcall(function() floatBtn.Parent = floatGui end)
			end
			gui.DisplayOrder = 2147483646
			floatGui.DisplayOrder = 2147483647
			gui.Enabled = true
			floatGui.Enabled = true
		end
	end)

	minBtn.MouseButton1Click:Connect(function()
		window:Minimize()
	end)
	closeBtn.MouseButton1Click:Connect(function()
		window:Toggle(false)
	end)

	table.insert(window._connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == CONFIG.ToggleKey then
			window:Toggle()
		end
	end))

	local LINKS = {
		YouTube = "https://m.youtube.com/@lang-clipper",
		Discord = "https://discord.gg/4MnFZNzvk",
	}

	local function copyCommunityLink(url, name)
		if type(setclipboard) == "function" then
			setclipboard(url)
			window:Notify(name .. " disalin ke clipboard.", 2)
		else
			window:Notify("setclipboard tidak tersedia di executor ini.", 2)
		end
	end

	local home = window:AddTab("Home", TAB_ICONS.Home)
	home:AddSection("Selamat datang")
	home:AddLabel("Selamat datang di ClipperHub")
	home:AddLabel("Gunakan sidebar untuk berpindah ke fitur.")
	home:AddLabel("Geser bagian atas jendela untuk memindahkan UI. Ketuk logo ClipperHub di sisi kiri untuk buka/tutup.")

	home:AddSection("Komunitas")
	home:AddLabel("YouTube: " .. LINKS.YouTube)
	home:AddLabel("Discord: " .. LINKS.Discord)
	home:AddButton("Salin link YouTube", function()
		copyCommunityLink(LINKS.YouTube, "Link YouTube")
	end)
	home:AddButton("Salin link Discord", function()
		copyCommunityLink(LINKS.Discord, "Link Discord")
	end)

	local settings = window:AddTab("Pengaturan", TAB_ICONS.Pengaturan)
	settings:AddSection("Tampilan")
	settings:AddSlider("Ukuran UI", 0.7, 1.2, 1, function(value)
		window:SetScale(value)
	end, 2)
	settings:AddSlider("Transparansi Panel", 0, 0.6, 0, function(value)
		window:SetTransparency(value)
	end, 2)
	settings:AddToggle("Efek Animasi", true, function(on)
		Tempete.Settings.Animate = on
	end)
	settings:AddSlider("Durasi Animasi", 0.05, 0.5, 0.18, function(value)
		Tempete.Settings.Duration = value
	end, 2)
	settings:AddSection("Notifikasi")
	settings:AddSlider("Durasi Notifikasi", 1, 6, 3, function(value)
		Tempete.Settings.NotifyDuration = value
	end, 0)
	settings:AddLabel("Notifikasi muncul di kanan bawah jendela saat tombol ditekan.")

	local controls = window:AddTab("Kontrol", TAB_ICONS.Kontrol)
	controls:AddSection("Jendela")
	controls:AddButton("Tampilkan / Sembunyikan UI", function()
		window:Toggle()
	end)
	controls:AddButton("Kecilkan / Besarkan", function()
		window:Minimize()
	end)
	controls:AddButton("Kembalikan Posisi", function()
		main.Position = UDim2.fromScale(0.5, 0.5)
		window:Notify("Posisi UI dikembalikan ke tengah.")
	end)
	controls:AddButton("Tutup UI", function()
		window:Toggle(false)
	end)
	controls:AddLabel("Logo melayang di sisi kiri dipakai untuk buka/tutup tanpa keyboard.")
	controls:AddSection("Log")
	controls:AddToggle("Panel Log", false, function(on)
		if debugFrame and debugFrame.Parent then
			debugFrame.Visible = on
		end
		window:SetStatus("Panel log: " .. (on and "tampil" or "tersembunyi"))
	end)

	local visual = window:AddTab("Visual", TAB_ICONS.Visual)
	visual:AddSection("Tema & Efek")
	visual:AddToggle("Border Biru", true, function(on)
		window:SetBorder(on)
	end)
	visual:AddToggle("Mode Gelap", true, function(on)
		window:SetDarkMode(on)
	end)
	visual:AddToggle("Efek Hover", true, function(on)
		Tempete.Settings.Hover = on
	end)
	visual:AddSlider("Transparansi Panel", 0, 0.6, 0, function(value)
		window:SetTransparency(value)
	end, 2)

	window:SelectTab(home)
	addLog("[ClipperHub] " .. tostring(#window.Tabs) .. " tab selesai dibuat")

 
 
 
 
 
local MODULES = {}

 
 
MODULES.logging = function(ctx)
ctx.buildId="clipperhub-tffa-v10"
local function inert() return false end
ctx.log=inert
ctx.snapshot=inert
ctx.traceReply=inert
ctx.flushRuntimeLog=inert
ctx.finishRuntimeLog=inert
ctx.getLogText=function()return '' end
ctx.logStats=function()return {count=0,bytes=0,dropped=0,suppressed=0}end
ctx.flushLog=function()return true,'Logging disabled'end
end


 
 
MODULES.config = function(ctx)
local Http = ctx.services.Http
local function save(...) return ctx.save(...) end
ctx.dataRoot="ClipperHub"
function ctx.dataPath(name) return ctx.dataRoot.."/"..name end
local folderReady=false
function ctx.ensureDataFolder()
    if folderReady then return true end
    if type(isfolder)=="function" then
        local ok,exists=pcall(isfolder,ctx.dataRoot)
        if ok and exists then folderReady=true; return true end
    end
    if type(makefolder)=="function" then
        local ok=pcall(makefolder,ctx.dataRoot)
        if ok then folderReady=true; return true end
    end
    return false,"Executor folder access is unavailable"
end

local cfg = {Train=false, X2=false, Throw=false, Equip=false, AllInOne=false, ThrowsPerTurn=1, Upgrade=false, Food=false,
    Sell=false, SellAtCount=50, AutoSaveConfig=false, BoostFPS=false, AntiAFK=true, PlotUpgrade=false, IndexClaim=false, IndexCollect=false,
     
    X2ThrowSpeed=true,
     
    MenuKey="RightControl",
    DreamlandAuto=false, DreamlandClaim=false, DreamlandStop24=true, DreamlandTarget="Auto",
    DreamlandCash=false,DreamlandTraining=false,DreamlandPotion=false,DreamlandPotionTarget=4,
    FeastFarm=false,FeastCook=false,FeastCookSize="Regular",FeastClaim=false,FeastGobbler=false,FeastIndex=false,FeastMega=false,
    FreezePieces=false,FreezeIndex=false,FreezePlace=false,FreezeCube=false,
     
    SellMode="Filtered", SellIncomeMax="",
    SellNormal=true, SellGold=false, SellDiamond=false, SellEmerald=false, SellRuby=false, SellRainbow=false,
     
    TrainSeconds=60, KeepPercent=30, ThrowX=19, ThrowY=4.82, ThrowZ=-43}
 
 
cfg.SellFilter=false
for _,r in ipairs({"Common","Uncommon","Rare","Epic","Legendary"}) do cfg["SellR_"..r]=true end
for _,r in ipairs({"Mythic","Secret","Divine","Celestial","Eternal","Cosmic","Supreme","Sovereign"}) do cfg["SellR_"..r]=false end
cfg.SellM_Normal=true
for _,m in ipairs({"Gold","Diamond","Emerald","Ruby","Rainbow","Champion","Lucid","Dream"}) do cfg["SellM_"..m]=false end
local configFile = ctx.dataPath("ClipperHub-TFFA.json")
if type(readfile) == "function" then
    local function readConfig(path) return pcall(function() return Http:JSONDecode(readfile(path)) end) end
    local ok,data=readConfig(configFile)
     
    if not ok or type(data)~="table" then ok,data=readConfig("ClipperHub-TFFA.json") end
    if ok and type(data) == "table" then
        for k, v in pairs(cfg) do
            local value=data[k]
            if type(value) == type(v) and (type(value)~="number"
                or (value==value and value>-math.huge and value<math.huge)) then cfg[k] = value end
        end
         
        if data.AutoSaveConfig==nil then cfg.AutoSaveConfig=true end
    end
end
cfg.TrainSeconds = math.floor(math.clamp(cfg.TrainSeconds, 5, 3600))
cfg.ThrowsPerTurn = math.floor(math.clamp(cfg.ThrowsPerTurn,1,100))
cfg.DreamlandPotionTarget=math.floor(math.clamp(cfg.DreamlandPotionTarget,1,10000))
if cfg.SellAtCount~=cfg.SellAtCount or math.abs(cfg.SellAtCount)==math.huge then cfg.SellAtCount=50 end
cfg.SellAtCount = math.floor(math.clamp(cfg.SellAtCount,1,1000000))
cfg.KeepPercent = math.clamp(cfg.KeepPercent, 0, 100)
 
if not ({RightShift=true,LeftControl=true,RightControl=true,Insert=true,F1=true,F2=true})[cfg.MenuKey] then cfg.MenuKey="RightControl" end
if cfg.SellMode~="All" and cfg.SellMode~="Filtered" then cfg.SellMode="Filtered" end
if not ({Regular=true,Big=true,Mega=true})[cfg.FeastCookSize] then cfg.FeastCookSize="Regular" end
if not ({Auto=true,Taiga=true,DeepWaters=true,MythicalParadise=true,PhantomHarbor=true,EclipseKingdom=true})[cfg.DreamlandTarget] then
    cfg.DreamlandTarget="Auto"
end
local pendingJson,nextRetryAt,writing=nil,0,false
local function inCinema()
    return ctx.state and (ctx.state.cinemaPending or ctx.state.nativeCinemaActive or ctx.state.throwCommitted or ctx.state.throwViewArmed
        or (ctx.cinemaPrompt and ctx.cinemaPrompt())
        or (ctx.petReceiptCinemaActive and ctx.petReceiptCinemaActive()))
end
function ctx.flushConfig()
    if not pendingJson then return true end
    if inCinema() then return true,"queued until cinema ends" end
    if writing then return true,"queued behind current config write" end
    if os.clock()<nextRetryAt then return false,"waiting to retry config write" end
    local payload=pendingJson
    writing=true
    local ok,err=pcall(function()
        assert(type(writefile)=="function","Executor does not support writefile")
        assert(ctx.ensureDataFolder(),"Executor cannot create/access ClipperHub folder")
        writefile(configFile,payload)
    end)
    writing=false
    if ok then
        if pendingJson==payload then pendingJson=nil end

    else
        nextRetryAt=os.clock()+30

    end
    return ok,err
end
local function queueSave()
    local ok,json=pcall(function() return Http:JSONEncode(cfg) end)
    if not ok then return false,tostring(json) end
     
     
    pendingJson=json
    return ctx.flushConfig()
end
function ctx.save()
    if not cfg.AutoSaveConfig then return false,"Auto Save Config is OFF" end
    return queueSave()
end
 
 
function ctx.saveConfigNow() return queueSave() end
function ctx.setAutoSaveConfig(enabled)
    cfg.AutoSaveConfig=enabled==true
     
    return queueSave()
end

ctx.cfg, ctx.configFile = cfg, configFile
end


 
 
MODULES.utilities = function(ctx)
local player = ctx.player
local pg = ctx.pg
local function amount(...) return ctx.amount(...) end
local function click(...) return ctx.click(...) end
local function closeAnimals(...) return ctx.closeAnimals(...) end
local function find(...) return ctx.find(...) end
local function money(...) return ctx.money(...) end
local function onScreen(...) return ctx.onScreen(...) end
local function pause(...) return ctx.pause(...) end
local function rootPart(...) return ctx.rootPart(...) end
local function ui(...) return ctx.ui(...) end
local function visible(...) return ctx.visible(...) end
local function waitFor(...) return ctx.waitFor(...) end

local allInOneFeatures={Train=true,X2=true,Throw=true}
function ctx.featureEnabled(name)
    local cfg=ctx.cfg or {}
    if name=="Throw" and ctx.state.dreamlandThrowActive then
        local target=ctx.state.dreamlandTarget
        if target and target.mode=='index' then return cfg.IndexCollect==true end
        if target and target.mode=='gobbler' then return cfg.FeastGobbler==true end
        if target and target.mode=='feast' then return cfg.FeastIndex==true end
        if target and target.mode=='freeze' then return cfg.FreezePieces==true or cfg.FreezeIndex==true end
        return cfg.DreamlandAuto==true
    end
     
     
    if cfg.FeastFarm==true and (name=="Throw" or name=="Train" or name=="X2")
        and ctx.feastFarmActive and ctx.feastFarmActive() then
        return name=="Throw"
    end
    return cfg[name]==true or (cfg.AllInOne==true and allInOneFeatures[name]==true)
end
function ctx.actionActive(name)
    if name=="Throw" and ctx.state.alive and ctx.state.throwCommitted then return true end
    if ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent() then return false end
    if name=="Throw" and ctx.state.dreamlandThrowActive
        and ctx.dreamlandThrowAllowed and not ctx.dreamlandThrowAllowed() then return false end
    return ctx.state.alive and ctx.state.running and ctx.featureEnabled(name)
        and not (ctx.state.throwViewArmed and not ctx.state.throwCommitted)
        and not (name~="Throw" and (ctx.state.throwCommitted or ctx.state.throwDraining
            or ctx.state.cinemaPending or ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))))
        and not (ctx.state.nativeCinemaActive and (ctx.state.nativeCinemaManual or name~="Throw"))
        and not (name=="Sell" and ctx.purchaseInterruptReady and ctx.purchaseInterruptReady())
        and not (ctx.state.actionFeature==name and ctx.state.actionRevision~=ctx.state.controlRevision)
end
function ctx.checkAction()
    assert(ctx.state.alive and (ctx.state.running or ctx.state.throwDraining),"Stopped")
    local name=ctx.state.actionFeature
    assert(not ctx.state.nativeCinemaActive or name=="Throw","Game throw in progress")
     
     
    if name then assert(ctx.actionActive(name),"Action changed") end
end
function ctx.completeCommittedThrow()
    ctx.state.throwCommitted=false; ctx.state.throwDraining=false
    if ctx.refreshMenuState then pcall(ctx.refreshMenuState) end
end

function ctx.find(root, dotted)
    for name in dotted:gmatch("[^.]+") do
        root = root and root:FindFirstChild(name)
        if not root then return nil end
    end
    return root
end
function ctx.ui(path) return find(pg, path) end
function ctx.visible(obj)
    if not obj then return false end
    while obj and obj ~= pg do
        if obj:IsA("GuiObject") and not obj.Visible then return false end
        if (obj:IsA("ScreenGui") or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui")) and not obj.Enabled then return false end
        obj = obj.Parent
    end
    return true
end
function ctx.rootPart()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    assert(hum and hum.Health > 0, "Character unavailable")
    return assert(char:FindFirstChild("HumanoidRootPart"), "Character root unavailable")
end
function ctx.waitFor(fn, seconds)
    local deadline = os.clock() + seconds
    repeat
        ctx.checkAction()
        local result = fn()
        if result then return result end
        task.wait(0.05)
    until os.clock() >= deadline
     
     
    error("Timed out: " .. tostring(ctx.state.statusText or "waiting for game state"), 0)
end
function ctx.pause(seconds)
    waitFor(function() return os.clock() >= seconds end, math.max(0.1, seconds-os.clock()+1))
end
function ctx.onScreen(obj)
    if not visible(obj) then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local p, s = obj.AbsolutePosition, obj.AbsoluteSize
    return s.X > 0 and s.Y > 0 and p.X+s.X > 0 and p.Y+s.Y > 0
        and p.X < cam.ViewportSize.X and p.Y < cam.ViewportSize.Y
end
function ctx.closeAnimals()
    local equipPath = "AnimalsPanelGui.AnimalsPanel.Body.Content.EquipBest"
    if not onScreen(ui(equipPath)) then return end
    for attempt = 1, 2 do
        local close = ui("AnimalsPanelGui.AnimalsPanel.Body.Header.CloseButton")
        assert(close, "Animals CloseButton not found")
        click(close)
        local deadline = os.clock()+2
        repeat
            pause(os.clock()+0.1)
            if not onScreen(ui(equipPath)) then return end
        until os.clock() > deadline

    end
    error("My Animals did not close", 0)
end
 
local suffix = {k=1e3,m=1e6,b=1e9,t=1e12,qa=1e15,qi=1e18,sx=1e21,sp=1e24,
    oc=1e27,no=1e30,dc=1e33,ud=1e36,dd=1e39,td=1e42,qad=1e45,qid=1e48,
    sxd=1e51,spd=1e54,ocd=1e57,nod=1e60,vg=1e63}
function ctx.plainText(str)
    return str:gsub("<[^>]*>", ""):gsub("\194\160", " "):gsub("\226\128\175", " ")
end
function ctx.amount(str)
    str = ctx.plainText(str):gsub(",", "")
    local start, finish, n = str:find("(%d+%.?%d*)")
    if not n or str:sub(1,start-1):match("%-%s*$") then return nil end
    local rest = str:sub(finish+1)
    if rest:match("^%.%d") then return nil end
    local exponent = rest:match("^([eE][%+%-]?%d+)")
    if exponent then n = n .. exponent; rest = rest:sub(#exponent+1) end
    local s = rest:match("^%s*([%a]*)"):lower()
    if (s ~= "" and not suffix[s]) or (exponent and s ~= "") then return nil end
    local value = tonumber(n)
    value = value and value*(suffix[s] or 1)
    return value and value == value and value < math.huge and value or nil
end
function ctx.currencyAmount(str)
    local text = ctx.plainText(str)
    local at = text:find("$",1,true)
    if not at or not text:sub(at+1):match("^%s*%d") then return nil end
    return amount(text:sub(at+1))
end
function ctx.rateAmount(str)
    local text = ctx.plainText(str)
    if not text:lower():match("/%s*s") then return nil end
    if text:find("$",1,true) then return ctx.currencyAmount(text) end
    return amount(text)
end

 
 
local worldGuis = {}
local function indexGui(obj)
    if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then worldGuis[obj] = true end
end
if pg and ctx.connections then
    for _, obj in ipairs(pg:GetDescendants()) do indexGui(obj) end
    table.insert(ctx.connections, pg.DescendantAdded:Connect(indexGui))
    table.insert(ctx.connections, pg.DescendantRemoving:Connect(function(obj) worldGuis[obj] = nil end))
end
function ctx.attachedGuis(target)
    local result = {}
    if not target then return result end
    for gui in pairs(worldGuis) do
        if gui.Parent then
            local anchor = gui.Adornee
            while anchor do
                if anchor == target then table.insert(result,gui); break end
                anchor = anchor.Parent
            end
        end
    end
    return result
end
function ctx.dataSample(root, limit)
    local result = {}
    if not root then return {"missing root"} end
    local objects = {root}
    for _, obj in ipairs(root:GetDescendants()) do table.insert(objects,obj) end
    for _, obj in ipairs(objects) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            if obj.Text ~= "" then
                table.insert(result,obj:GetFullName() .. " text=" .. string.format("%q",obj.Text:sub(1,180)))
            end
        end
        if #result >= limit then break end
    end
    return result
end
function ctx.worldGuiSample(limit)
    local result = {}
    for gui in pairs(worldGuis) do
        if gui.Parent then
            local anchor = gui.Adornee
            table.insert(result,gui:GetFullName() .. " adornee=" .. (anchor and anchor:GetFullName() or "nil"))
            if #result >= limit then break end
        end
    end
    return result
end
 
function ctx.dataIssue() end
function ctx.money()
    local l = ui("StatsGui.Container.MoneyDisplay.ValueLabel")
    local value = l and (ctx.currencyAmount(l.Text) or amount(l.Text))
    return value
end
end


 
 
MODULES.input = function(ctx)
local function click(...) return ctx.click(...) end
local function clickAt(...) return ctx.clickAt(...) end
local function move(...) return ctx.move(...) end
local function rootPart(...) return ctx.rootPart(...) end
local function visible(...) return ctx.visible(...) end

local pointer
local touches={}
function ctx.releasePointer()
    local owned=pointer
    if not owned then return true end
    if owned.releasing then return true end
    owned.releasing=true
    local ok,err=pcall(owned.up)
    owned.releasing=false
    owned.failedRelease=not ok
    if ok and pointer==owned then pointer=nil; ctx.state.pointerBusy=false end
    return ok,err
end
local function pointerClick(down,up)
    assert(ctx.state.alive,"Stopped")
    if pointer and pointer.failedRelease then ctx.releasePointer() end
    assert(not pointer,"Pointer input is already in progress")
    local owned={up=up}
    pointer=owned; ctx.state.pointerBusy=true
    local ok,err=pcall(function()
        down()
        if pointer==owned and ctx.state.alive then task.wait(0.05) end
    end)
     
    local released,reason=true,nil
    if pointer==owned then released,reason=ctx.releasePointer() end
    if not ok then error(err,0) end
    assert(released,reason)
end
local function mouseCapabilityDenied(err)
    local text=tostring(err)
    return text:find('SendMouseButtonEvent',1,true) and text:find('lacking capability RobloxScript',1,true)
end
local function executorMouse()
     
     
    local ok,moveMouse,pressMouse,releaseMouse,active=pcall(function()
        local env=ctx.env or {}
        return env.mousemoveabs or mousemoveabs,env.mouse1press or mouse1press,
            env.mouse1release or mouse1release,env.isrbxactive or env.isgameactive or isrbxactive or isgameactive
    end)
    assert(ok and type(moveMouse)=='function' and type(pressMouse)=='function'
        and type(releaseMouse)=='function' and type(active)=='function',
        'Throw input unavailable: executor mouse APIs/focus check are missing')
    local focused,inGame=pcall(active)
    assert(focused and inGame==true,'Throw input paused: Roblox window is not focused')
    return {move=moveMouse,down=pressMouse,up=releaseMouse,active=active}
end
function ctx.clickAt(x, y, allowed, beforePress,allowExecutorMouse)
    local vim = game:GetService("VirtualInputManager")
    local cancelled,rejected,executor
    pointerClick(function()
        local owned,revision=pointer,ctx.state.controlRevision
        assert(not allowed or allowed(),"Pointer action cancelled before press")

        pcall(function() vim:SendMouseMoveEvent(x, y, game) end)
        if beforePress then
            assert(not allowed or allowed(),"Pointer action changed before press")
            beforePress()
        end
        local ok,err=pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
        if ok then return end
        if not mouseCapabilityDenied(err) then error(err,0) end
         
         
        rejected=true
        if not allowExecutorMouse then error(err,0) end
        local backend=executorMouse()
        assert(pointer==owned and ctx.state.alive and ctx.state.controlRevision==revision
            and (not allowed or allowed()),'Pointer action changed before fallback move')
        assert(backend.move(x,y)~=false,'Executor mouse move failed')
        local focused,inGame=pcall(backend.active)
        assert(pointer==owned and ctx.state.alive and ctx.state.controlRevision==revision
            and focused and inGame==true and (not allowed or allowed()),'Pointer action changed before fallback press')
        executor=backend;rejected=false
        assert(executor.down()~=false,'Executor mouse press failed')
    end,function()
        if rejected then return end
        local ok,valid=pcall(function() return not allowed or allowed() end)
        if not ok or not valid then
             
             
            cancelled=ok and 'Pointer action cancelled before release' or valid
            if executor then
                assert(executor.move(0,0)~=false,'Executor cancel position unavailable')
                assert(executor.up()~=false,'Executor mouse release failed')
            else
                pcall(function() vim:SendMouseMoveEvent(0,0,game) end)
                vim:SendMouseButtonEvent(0,0,0,false,game,0)
            end
        elseif executor then assert(executor.up()~=false,'Executor mouse release failed')
        else vim:SendMouseButtonEvent(x,y,0,false,game,0) end
    end)
    if cancelled then error(cancelled,0) end
end
table.insert(ctx.disposers,ctx.releasePointer)
local keys={}
local function releaseKey(key)
    local owned=keys[key]
    if not owned or owned.releasing then return true end
    owned.releasing=true
    local ok,err=pcall(function() owned.vim:SendKeyEvent(false,key,false,game) end)
    owned.releasing=false; owned.failedRelease=not ok
    if ok and keys[key]==owned then keys[key]=nil end
    return ok,err
end
function ctx.releaseKeyInputs()
    for key in pairs(keys) do releaseKey(key) end
end
function ctx.tapKey(key)
    assert(ctx.state.alive,"Stopped")
    if keys[key] and keys[key].failedRelease then releaseKey(key) end
    assert(not keys[key],"Key input is already in progress")
    local owned={vim=game:GetService("VirtualInputManager")}
    keys[key]=owned
    local ok,err=pcall(function()
        owned.vim:SendKeyEvent(true,key,false,game)
        if keys[key]==owned and ctx.state.alive then task.wait(0.05) end
    end)
    local released,reason=true,nil
    if keys[key]==owned then released,reason=releaseKey(key) end
    if not ok then error(err,0) end
    assert(released,reason)
end
table.insert(ctx.disposers,ctx.releaseKeyInputs)
local function ended(input)
    if not input then return false end
    local checked,state=pcall(function() return input.UserInputState end)
    return checked and (state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel)
end
function ctx.cinemaPointerAvailable()
    if not ctx.state.alive or pointer then return false end
    local uis=ctx.services.UIS
     
     
    local ok,box=pcall(function() return uis:GetFocusedTextBox() end)
    if ok and box then return false,"textbox focused" end
    local leftReleased
    for _,button in ipairs({Enum.UserInputType.MouseButton1,Enum.UserInputType.MouseButton2}) do
        local checked,held=pcall(function() return uis:IsMouseButtonPressed(button) end)
        if checked and held then return false,"mouse button held" end
        if button==Enum.UserInputType.MouseButton1 and checked and held==false then leftReleased=true end
    end
     
     
    for touch in pairs(touches) do if ended(touch) then touches[touch]=nil end end
    if next(touches) then return false,"touch held" end
    for _,drag in pairs({ctx.view.dragState,ctx.view.launcherDrag}) do
        if drag.active then
            local checked,kind=pcall(function() return drag.input and drag.input.UserInputType end)
             
             
             
            if ended(drag.input) or (leftReleased and checked and kind==Enum.UserInputType.MouseButton1) then
                drag.active,drag.input=false,nil
            else return false,"menu drag active" end
        end
    end
    return true
end

 
table.insert(ctx.connections, ctx.services.UIS.InputBegan:Connect(function(key, processed)
    if key.UserInputType==Enum.UserInputType.Touch then touches[key]=true end
    local pending = ctx.state.lastCinemaInput
    if pending and not pending.observed and os.clock()-pending.started <= 0.4
        and key.UserInputType == Enum.UserInputType.MouseButton1 then
        pending.observed, pending.processed = true, processed

    end
end))
table.insert(ctx.connections,ctx.services.UIS.InputEnded:Connect(function(key) touches[key]=nil end))
local focusOK,focusLost=pcall(function() return ctx.services.UIS.WindowFocusReleased end)
if focusOK and focusLost then
    table.insert(ctx.connections,focusLost:Connect(function()
        touches={}
        if ctx.releaseMenuPointerCapture then ctx.releaseMenuPointerCapture() end
        for _,drag in pairs({ctx.view.dragState,ctx.view.launcherDrag}) do
            if drag.active then drag.active,drag.input=false,nil; drag.suppressClick=true end
        end
    end))
end
 
 
local nativeInput
function ctx.prepareNativeThrow()
    if nativeInput then return nativeInput end
    local scripts=ctx.player:FindFirstChild('PlayerScripts')
    local client=scripts and scripts:FindFirstChild('Client')
    local controllers=client and client:FindFirstChild('Controllers')
    local actions=controllers and controllers:FindFirstChild('InputActions')
    local state=controllers and controllers:FindFirstChild('ClientState')
    assert(actions and actions:IsA('ModuleScript') and state and state:IsA('ModuleScript'),
        'Background throw input unavailable: native InputActions/ClientState missing')
    local api,native=require(actions),require(state)
    local fire=(ctx.env and ctx.env.firesignal) or firesignal
    assert(type(api)=='table' and type(api.GetAction)=='function' and type(native)=='table' and type(fire)=='function',
        'Background throw input unavailable: native Confirm dispatch unsupported')
    nativeInput={api=api,state=native,fire=fire}
    return nativeInput
end
function ctx.confirmNativeThrow(kind)
    assert(not ctx.state.backgroundInputBusy,'Background throw confirmation is already running')
    local revision,serial=ctx.state.controlRevision,ctx.state.nativeCinemaSerial
    local sequence=ctx.pg:FindFirstChild('ThrowSequence')
    local input=ctx.prepareNativeThrow()
    local function validate()
        local available,reason=ctx.cinemaPointerAvailable()
        assert(available,reason or 'Throw input is busy')
        assert(ctx.state.controlRevision==revision and ctx.state.nativeCinemaSerial==serial,
            'Background throw input cancelled: throw changed')
        assert(input.state.Busy=='Throw' and sequence and ctx.pg:FindFirstChild('ThrowSequence')==sequence,
            'Background throw input paused: native throw is not active')
         
         
         
        assert(not ctx.state.nativeCompletePending
            and not (ctx.state.nativeCinemaActive and ctx.state.nativeCompleteSeen),
            'Background throw input paused: native completion is already running')
        local bar=ctx.ui('ThrowSequence.Meter.Bar')
        if kind=='meter' then
            local marker=bar and bar:FindFirstChild('Marker')
            local text=marker and marker:FindFirstChild('Text')
            local power=text and tonumber(text.Text:gsub('<[^>]*>',''):match('[+%-]?%d+'))
            assert(ctx.actionActive('Throw') and ctx.state.throwCommitted and ctx.visible(bar) and power and power>=20,
                'Background throw input paused: actual +20 meter changed')
        else
            assert(kind=='cinema' and (ctx.state.cinemaPending or ctx.state.nativeCinemaActive)
                and (ctx.state.nativeCinemaActive or ctx.cinemaPrompt() or not ctx.visible(bar)),
                'Background throw input paused: no native cinema confirmation')
        end
    end
    validate()
    local action=input.api.GetAction('Confirm')
    assert(action and action:IsA('InputAction'),'Background throw input unavailable: native Confirm is not ready')
    local signal=action.Pressed
     
     
    validate()
    ctx.state.backgroundInputBusy=true
    if ctx.snapshot then pcall(ctx.snapshot,'INPUT_DISPATCH',{kind=kind}) end
    local ok,err=pcall(input.fire,signal)
    ctx.state.backgroundInputBusy=false
    if ctx.snapshot then pcall(ctx.snapshot,ok and 'INPUT_RETURN' or 'INPUT_ERROR',{kind=kind,reason=not ok and err or nil}) end
    if not ok then error(err,0) end
    return true
end
function ctx.cinemaTap(x, y, method)
    local pending = {method=method, started=os.clock(), observed=false}
    ctx.state.lastCinemaInput = pending
    if method == "VirtualUser" then
        local user = game:GetService("VirtualUser")
        local camera = assert(workspace.CurrentCamera, "Camera unavailable")
        local point = Vector2.new(x,y)
        local cf=camera.CFrame
        pointerClick(function()
            user:CaptureController()
            user:Button1Down(point,cf)
        end,function() user:Button1Up(point,cf) end)
    else
        ctx.clickAt(x,y,nil,nil,true)
    end
end
function ctx.clearTapPoint(preferredX,preferredY)
    local available,reason=ctx.cinemaPointerAvailable()
    if not available then return nil,reason or "pointer input in progress" end
    local camera=workspace.CurrentCamera
    if not camera then return nil,"camera unavailable" end
    local size=camera.ViewportSize
    local inset=game:GetService("GuiService"):GetGuiInset()
    local candidates={{preferredX or size.X*0.6,preferredY or size.Y*0.47}}
    for _,y in ipairs({0.48,0.68,0.3}) do
        for _,x in ipairs({0.88,0.12,0.75,0.25,0.5}) do candidates[#candidates+1]={size.X*x,size.Y*y} end
    end
    local function covers(obj,x,y)
        if not obj or not obj.Visible then return false end
        local p,s=obj.AbsolutePosition,obj.AbsoluteSize
        return x>=p.X-8 and x<=p.X+s.X+8 and y>=p.Y-8 and y<=p.Y+s.Y+8
    end
    local blocked="menu/receipt bounds or viewport edge"
    for _,point in ipairs(candidates) do
        local x,y=math.floor(point[1]),math.floor(point[2])
        if x>=24 and y>=24 and x<size.X-24 and y<size.Y-24
            and not covers(ctx.view.panel,x-inset.X,y-inset.Y) and not covers(ctx.view.reopen,x-inset.X,y-inset.Y)
            and not covers(ctx.view.petReceipt,x-inset.X,y-inset.Y) then
            local safe=true
            for _,hit in ipairs(ctx.pg:GetGuiObjectsAtPosition(x-inset.X,y-inset.Y)) do
                if visible(hit) and (hit:IsA("GuiButton") or hit.Active) then
                    local host=hit:FindFirstAncestorOfClass("ScreenGui")
                    if not host or (host.Name~="ThrowSequence" and host.Name~="ScreenFX") then
                        safe=false; blocked="PlayerGui control "..hit:GetFullName(); break
                    end
                end
            end
            if safe then
                local core=game:GetService("CoreGui")
                local ok,hits=pcall(function() return core:GetGuiObjectsAtPosition(x-inset.X,y-inset.Y) end)
                if ok and type(hits)=="table" then
                    for _,hit in ipairs(hits) do
                        if visible(hit) and (hit:IsA("GuiButton") or hit.Active) then
                            safe=false; blocked="CoreGui control "..hit:GetFullName(); break
                        end
                    end
                end
            end
            if safe then return x,y end
        end
    end
    return nil,blocked
end
 
function ctx.buttonSignal(obj)
    if not (obj and obj:IsA("GuiButton")) then return nil, "Equip Best button not initialized" end
    if type(getconnections) ~= "function" or type(firesignal) ~= "function" then
        return nil, "Background button input requires getconnections and firesignal"
    end
    for _, name in ipairs({"Activated", "MouseButton1Click"}) do
        local signal = obj[name]
        local ok, listeners = pcall(getconnections, signal)
        if ok then
            for _, listener in ipairs(listeners) do
                if listener.Enabled ~= false then return signal, name end
            end
        end
    end
    return nil, "Equip Best button has no available input handler"
end
function ctx.clickHidden(obj)
    local signal, name = ctx.buttonSignal(obj)
    assert(signal, name)

    firesignal(signal)
end
function ctx.click(obj)

    assert(obj and obj:IsA("GuiButton") and visible(obj), "Button unavailable or hidden")
     
    if type(getconnections) == "function" and type(firesignal) == "function" then
        for _, name in ipairs({"Activated", "MouseButton1Click"}) do
            local signal = obj[name]
            local ok, listeners = pcall(getconnections, signal)
            if ok and #listeners > 0 then

                firesignal(signal)
                return
            end
        end
    end
     
    local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
    local inset = game:GetService("GuiService"):GetGuiInset()
    local screen = obj:FindFirstAncestorOfClass("ScreenGui")
    local offset = screen and screen.IgnoreGuiInset and Vector2.new() or inset
    local camera = workspace.CurrentCamera
    if not (pos.X >= 0 and pos.Y >= 0 and camera
        and pos.X + size.X <= camera.ViewportSize.X
        and pos.Y+size.Y+offset.Y <= camera.ViewportSize.Y) then
        assert(type(firesignal) == "function", "Button off screen; signal dispatch unavailable")
        firesignal(obj.Activated)
        return
    end
     
     
     
    local function covered(x,y)
        for _,root in ipairs({ctx.view and ctx.view.panel,ctx.view and ctx.view.reopen}) do
            if root and root.Visible then
                local ok,inside=pcall(function()
                    local p,s=root.AbsolutePosition,root.AbsoluteSize
                    return x>=p.X and x<p.X+s.X and y>=p.Y and y<p.Y+s.Y
                end)
                if ok and inside then return true end
            end
        end
        return false
    end
    local cx,cy=pos.X+size.X/2,pos.Y+size.Y/2
    if covered(cx,cy) then
        cx=nil
        for _,fy in ipairs({0.5,0.25,0.75,0.12,0.88}) do
            for _,fx in ipairs({0.5,0.25,0.75,0.12,0.88}) do
                local x,y=pos.X+size.X*fx,pos.Y+size.Y*fy
                if not covered(x,y) then cx,cy=x,y; break end
            end
            if cx then break end
        end
        assert(cx,"Hub menu covers "..tostring(obj.Name).."; minimize the menu")
    end
    clickAt(cx+offset.X, cy+offset.Y)
end
 
 
local function inside(obj,scope)
    while obj do if obj==scope then return true end; obj=obj.Parent end
    return false
end
local function canvasBounds(obj,left,top,right,bottom,scope)
    local ancestor=obj.Parent
    while ancestor and ancestor~=scope do
        if ancestor:IsA("GuiObject") and ancestor.ClipsDescendants then
            local p,s=ancestor.AbsolutePosition,ancestor.AbsoluteSize
            left,top=math.max(left,p.X),math.max(top,p.Y)
            right,bottom=math.min(right,p.X+s.X),math.min(bottom,p.Y+s.Y)
        end
        ancestor=ancestor.Parent
    end
    if right-left<4 or bottom-top<4 then return nil,"Button is clipped/off canvas" end
    return (left+right)/2,(top+bottom)/2,left,top,right,bottom
end
 
 
function ctx.worldButtonPoint(obj,pixelX,pixelY)
    local sign=obj:FindFirstAncestorOfClass("SurfaceGui")
    if not sign then return nil,"No supported SurfaceGui canvas" end
    if not visible(obj) or sign.Active==false or obj.Active==false then return nil,"Sign input is disabled" end
    local anchor=sign.Adornee or sign.Parent
    if not anchor or not anchor:IsA("BasePart") or anchor.CanQuery==false then return nil,"Queryable sign part unavailable" end
    local size=anchor.Size
    local face=sign.Face
     
    local faces={
        [Enum.NormalId.Front]={0,0,-1,-1,0,0,0,-1,0,size.X,size.Y},
        [Enum.NormalId.Back]={0,0,1,1,0,0,0,-1,0,size.X,size.Y},
        [Enum.NormalId.Right]={1,0,0,0,0,-1,0,-1,0,size.Z,size.Y},
        [Enum.NormalId.Left]={-1,0,0,0,0,1,0,-1,0,size.Z,size.Y},
        [Enum.NormalId.Top]={0,1,0,1,0,0,0,0,1,size.X,size.Z},
        [Enum.NormalId.Bottom]={0,-1,0,1,0,0,0,0,-1,size.X,size.Z},
    }
    local basis=faces[face]
    if not basis then return nil,"Unknown sign face" end
    local canvas=sign.AbsoluteSize
    if not canvas or canvas.X<=0 or canvas.Y<=0 then return nil,"Sign canvas has no size" end
    local origin=sign.AbsolutePosition
    local p,s=obj.AbsolutePosition,obj.AbsoluteSize
    local lx,ly,left,top,right,bottom=canvasBounds(obj,math.max(origin.X,p.X),math.max(origin.Y,p.Y),
        math.min(origin.X+canvas.X,p.X+s.X),math.min(origin.Y+canvas.Y,p.Y+s.Y),sign)
    if not lx then return nil,ly end
    local u,v=(lx-origin.X)/canvas.X-0.5,(ly-origin.Y)/canvas.Y-0.5
    local point=anchor.CFrame:PointToWorldSpace(Vector3.new(
        basis[1]*size.X/2+basis[4]*u*basis[10]+basis[7]*v*basis[11],
        basis[2]*size.Y/2+basis[5]*u*basis[10]+basis[8]*v*basis[11],
        basis[3]*size.Z/2+basis[6]*u*basis[10]+basis[9]*v*basis[11]))
    local camera=workspace.CurrentCamera
    if not camera then return nil,"Camera unavailable" end
    local normal=anchor.CFrame:VectorToWorldSpace(Vector3.new(basis[1],basis[2],basis[3]))
    if pixelX and pixelY then
        local ok,ray=pcall(function() return camera:ViewportPointToRay(pixelX,pixelY) end)
        if ok and ray then
            local function dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
            local denominator=dot(ray.Direction,normal)
            if math.abs(denominator)<1e-6 then return nil,"Pointer ray misses sign plane" end
            local depth=dot(point-ray.Origin,normal)/denominator
            if depth<=0 then return nil,"Pointer is behind sign" end
            local hit=Vector3.new(ray.Origin.X+ray.Direction.X*depth,
                ray.Origin.Y+ray.Direction.Y*depth,ray.Origin.Z+ray.Direction.Z*depth)
            local offset=hit-point
            local across=anchor.CFrame:VectorToWorldSpace(Vector3.new(basis[4],basis[5],basis[6]))
            local down=anchor.CFrame:VectorToWorldSpace(Vector3.new(basis[7],basis[8],basis[9]))
            lx=lx+dot(offset,across)*canvas.X/basis[10]
            ly=ly+dot(offset,down)*canvas.Y/basis[11]
            if lx<left+1 or lx>right-1 or ly<top+1 or ly>bottom-1 then
                return nil,"Pointer left the live sign button"
            end
            point=hit
        else
            local centre= camera:WorldToViewportPoint(point)
            if math.abs(centre.X-pixelX)>=1 or math.abs(centre.Y-pixelY)>=1 then
                return nil,"Sign moved; precise pointer projection unavailable"
            end
        end
    end
    local toward=camera.CFrame.Position-point
    if toward.X*normal.X+toward.Y*normal.Y+toward.Z*normal.Z<=0 then return nil,"Sign faces away from camera" end
    if sign.MaxDistance and sign.MaxDistance>0 and toward.Magnitude>sign.MaxDistance then return nil,"Sign exceeds display distance" end
    local screen,onScreen=camera:WorldToViewportPoint(point)
    if not onScreen or screen.Z<=0 then return nil,"Sign is off screen" end
    return {x=screen.X,y=screen.Y,world=point,anchor=anchor,scope=sign,lx=lx,ly=ly,face=face}
end
function ctx.worldButtonOnScreen(obj)
    if obj:FindFirstAncestorOfClass("SurfaceGui") then return ctx.worldButtonPoint(obj)~=nil end
     
    if obj:FindFirstAncestorOfClass("BillboardGui") then return false end
    return ctx.onScreen(obj)
end
function ctx.worldSignApproach(obj,range)
    local sign=obj and obj:FindFirstAncestorOfClass("SurfaceGui")
    if not sign then return nil,"No supported SurfaceGui sign" end
    if not visible(obj) or sign.Active==false or obj.Active==false then return nil,"Sign input is disabled" end
    local anchor=sign.Adornee or sign.Parent
    if not anchor or not anchor:IsA("BasePart") or anchor.CanQuery==false then return nil,"Sign part unavailable" end
    local normals={
        [Enum.NormalId.Front]={0,0,-1},[Enum.NormalId.Back]={0,0,1},
        [Enum.NormalId.Right]={1,0,0},[Enum.NormalId.Left]={-1,0,0},
        [Enum.NormalId.Top]={0,1,0},[Enum.NormalId.Bottom]={0,-1,0},
    }
    local basis=normals[sign.Face]
    if not basis then return nil,"Unknown sign face" end
    local normal=anchor.CFrame:VectorToWorldSpace(Vector3.new(basis[1],basis[2],basis[3]))
    if math.abs(normal.Y)>0.5 then return nil,"Sign face has no safe ground approach" end
    local root=rootPart()
    local camera=workspace.CurrentCamera
    local offset=camera and camera.CFrame.Position-root.Position or Vector3.new()
    local behind=math.max(0,-(offset.X*normal.X+offset.Y*normal.Y+offset.Z*normal.Z))
    local half=(math.abs(basis[1])*anchor.Size.X+math.abs(basis[2])*anchor.Size.Y+math.abs(basis[3])*anchor.Size.Z)/2
    local distance=half+5+behind
    if range then
         
         
        local dx,dz=anchor.Position.X-range.position.X,anchor.Position.Z-range.position.Z
        local dy=root.Position.Y-range.position.Y
        local along=dx*normal.X+dz*normal.Z
        local remaining=range.limit*range.limit-dy*dy-(dx*dx+dz*dz-along*along)
        if remaining<=0 then return nil,"Plot range has no safe ground approach" end
        distance=math.min(distance,math.sqrt(remaining)-along)
        if distance<half+2 then return nil,"Plot range has no safe front approach" end
    end
    local target=anchor.Position+Vector3.new(normal.X*distance,0,normal.Z*distance)
    return Vector3.new(target.X,root.Position.Y,target.Z)
end
function ctx.clickWorldButton(obj,allowed,beforeInput,options)
    local point,reason=ctx.worldButtonPoint(obj)
    assert(point,reason)
    local camera=workspace.CurrentCamera
    local inset=game:GetService("GuiService"):GetGuiInset()
    local gx,gy=point.x-inset.X,point.y-inset.Y
    local panel=ctx.view.panel
    local old=panel and panel.Visible
    local p,s=panel and panel.AbsolutePosition,panel and panel.AbsoluteSize
    local overlap=old and gx>=p.X and gx<=p.X+s.X and gy>=p.Y and gy<=p.Y+s.Y
    if overlap then panel.Visible=false end
    local ok,err=pcall(function()
        local available,why=ctx.cinemaPointerAvailable()
        assert(available,why or "Pointer is busy")
        assert(not allowed or allowed(),"World action cancelled")
         
         
         
        local vim=game:GetService("VirtualInputManager")
        local prepare=options and options.preparePlot
        local stable,checks=0,prepare and 12 or 1
        for sample=1,checks do
            if prepare then pcall(function() vim:SendMouseMoveEvent(point.x,point.y,game) end)
            else vim:SendMouseMoveEvent(point.x,point.y,game) end
            task.wait(0.05)
            assert(ctx.state.alive and workspace.CurrentCamera==camera,"World camera changed")
            assert(not allowed or allowed(),"World action cancelled")
            available,why=ctx.cinemaPointerAvailable()
            assert(available,why or "Pointer is busy")
            local settled,reason=ctx.worldButtonPoint(obj)
            assert(settled,reason)
            local unchanged=settled.anchor==point.anchor and settled.scope==point.scope
                and math.abs(settled.x-point.x)<1 and math.abs(settled.y-point.y)<1
            if not prepare then
                assert(unchanged,"Sign/camera moved during hover")
                break
            end
            stable=unchanged and stable+1 or 0
            if stable>=2 then break end
            assert(sample<checks,"Waiting for plot sign to settle")
            point=settled; gx,gy=point.x-inset.X,point.y-inset.Y
            if old and not overlap and gx>=p.X and gx<=p.X+s.X and gy>=p.Y and gy<=p.Y+s.Y then
                overlap=true; panel.Visible=false; stable=0
            end
        end
         
         
        for _,hit in ipairs(ctx.pg:GetGuiObjectsAtPosition(gx,gy)) do
            if hit:FindFirstAncestorOfClass("ScreenGui") and visible(hit) and (hit:IsA("GuiButton") or hit.Active) then
                error("World button covered by screen control: "..hit:GetFullName())
            end
        end
        local coreOK,coreHits=pcall(function()
            return game:GetService("CoreGui"):GetGuiObjectsAtPosition(gx,gy)
        end)
        if coreOK and type(coreHits)=="table" then
            for _,hit in ipairs(coreHits) do
                assert(not (visible(hit) and (hit:IsA("GuiButton") or hit.Active)),
                    "World button covered by a CoreGui control")
            end
        end
        local nodes=point.scope:GetDescendants()
        assert(#nodes<=256,"Sign canvas is too complex to hit-test safely")
        for _,hit in ipairs(nodes) do
            if hit:IsA("GuiObject") and hit~=obj and not inside(obj,hit) and not inside(hit,obj)
                and visible(hit) and (hit:IsA("GuiButton") or hit.Active)
                and (hit.ZIndex or 1)>=(obj.ZIndex or 1) then
                local hp,hs=hit.AbsolutePosition,hit.AbsoluteSize
                assert(not (point.lx>=hp.X and point.lx<=hp.X+hs.X and point.ly>=hp.Y and point.ly<=hp.Y+hs.Y),
                    "World button covered by another sign control")
            end
        end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances=ctx.player.Character and {ctx.player.Character} or {}
        local origin=camera.CFrame.Position
        local delta=point.world-origin
        local hit=workspace:Raycast(origin,Vector3.new(delta.X*1.001,delta.Y*1.001,delta.Z*1.001),params)
        assert(hit and hit.Instance==point.anchor and (hit.Position-point.world).Magnitude<0.2,"Sign is obstructed in the world")
        assert(not allowed or allowed(),"World action cancelled")
         
        local fresh,why=ctx.worldButtonPoint(obj)
        assert(fresh and math.abs(fresh.x-point.x)<1 and math.abs(fresh.y-point.y)<1,why or "Sign/camera moved before input")
        available,reason=ctx.cinemaPointerAvailable()
        assert(available,reason or "Pointer is busy")
        if beforeInput and not (options and options.preparePlot) then beforeInput() end
        clickAt(point.x,point.y,function()
            if workspace.CurrentCamera~=camera or (allowed and not allowed()) then return false end
            if options and options.preparePlot then
                 
                 
                 
                local latest=ctx.worldButtonPoint(obj,point.x,point.y)
                if not latest or latest.anchor~=point.anchor or latest.scope~=point.scope or latest.face~=point.face then return false end
                local delta=latest.world-camera.CFrame.Position
                local rayHit=workspace:Raycast(camera.CFrame.Position,
                    Vector3.new(delta.X*1.001,delta.Y*1.001,delta.Z*1.001),params)
                return rayHit and rayHit.Instance==latest.anchor and (rayHit.Position-latest.world).Magnitude<0.2
            end
            local latest=ctx.worldButtonPoint(obj)
            return latest and math.abs(latest.x-point.x)<1 and math.abs(latest.y-point.y)<1
        end,options and options.preparePlot and beforeInput or nil)
    end)
    if overlap and ctx.state.alive then panel.Visible=old and ctx.view.menuOpen~=false end
    if not ok then error(err,0) end
end
function ctx.clickScreenButton(obj, allowed, beforeInput, options)
    assert(obj and obj:IsA("GuiButton") and visible(obj), "Screen button unavailable")
    if obj:FindFirstAncestorOfClass("SurfaceGui") then return ctx.clickWorldButton(obj,allowed,beforeInput,options) end
    assert(not obj:FindFirstAncestorOfClass("BillboardGui"),"BillboardGui requires projected coordinates; no input sent")
    local camera=assert(workspace.CurrentCamera,"Camera unavailable")
    local inset=game:GetService("GuiService"):GetGuiInset()
    local function bounds()
        assert(obj.Parent and visible(obj),"Screen button no longer visible")
        local p,s=obj.AbsolutePosition,obj.AbsoluteSize
        local left,top=math.max(-inset.X,p.X),math.max(-inset.Y,p.Y)
        local right,bottom=math.min(camera.ViewportSize.X-inset.X,p.X+s.X),math.min(camera.ViewportSize.Y-inset.Y,p.Y+s.Y)
        local ancestor=obj.Parent
        while ancestor and ancestor~=ctx.pg do
            if ancestor:IsA("GuiObject") and ancestor.ClipsDescendants then
                local a,b=ancestor.AbsolutePosition,ancestor.AbsoluteSize
                left,top=math.max(left,a.X),math.max(top,a.Y)
                right,bottom=math.min(right,a.X+b.X),math.min(bottom,a.Y+b.Y)
            end
            ancestor=ancestor.Parent
        end
        assert(right-left>=4 and bottom-top>=4,"Screen button is clipped/off screen")
        return left,top,right,bottom
    end
    local function covers(overlay,gx,gy)
        if not overlay or not overlay.Visible then return false end
        local p,s=overlay.AbsolutePosition,overlay.AbsoluteSize
        return gx>=p.X and gx<=p.X+s.X and gy>=p.Y and gy<=p.Y+s.Y
    end
    local function targetAt(gx,gy)
        local hits=ctx.pg:GetGuiObjectsAtPosition(gx,gy)
        local target
        for _,hit in ipairs(hits) do
            if visible(hit) and (hit:IsA("GuiButton") or hit.Active) then target=hit; break end
        end
        if target~=obj then return false end
        local ok,coreHits=pcall(function()
            return game:GetService('CoreGui'):GetGuiObjectsAtPosition(gx,gy)
        end)
        if ok and type(coreHits)=='table' then
            for _,hit in ipairs(coreHits) do
                if visible(hit) and (hit:IsA('GuiButton') or hit.Active) then return false end
            end
        end
        return true
    end
    local function choose()
        local left,top,right,bottom=bounds()
         
         
        for _,uv in ipairs({{0.5,0.5},{0.75,0.5},{0.25,0.5},{0.5,0.75},{0.5,0.25},
            {0.75,0.75},{0.25,0.75},{0.75,0.25},{0.25,0.25}}) do
            local gx,gy=math.floor(left+(right-left)*uv[1]),math.floor(top+(bottom-top)*uv[2])
            if not covers(ctx.view.panel,gx,gy) and not covers(ctx.view.reopen,gx,gy)
                and not covers(ctx.view.petReceipt,gx,gy) and targetAt(gx,gy) then return gx,gy end
        end
    end
    local panel=ctx.view.panel
    local wasVisible=panel and panel.Visible
    local hidden=false
    local ok,err=pcall(function()
        local available,reason=ctx.cinemaPointerAvailable()
        assert(available,reason or "Pointer is busy")
        assert(not allowed or allowed(),"Screen action cancelled")
        local gx,gy=choose()
        local left,top,right,bottom=bounds()
        local pp,ps=panel and panel.AbsolutePosition,panel and panel.AbsoluteSize
        local overlap=wasVisible and pp.X<right and pp.X+ps.X>left and pp.Y<bottom and pp.Y+ps.Y>top
        if not gx and overlap then
            panel.Visible=false; hidden=true
             
            task.wait(0.05)
            gx,gy=choose()
        end
        assert(gx,"Screen button is covered by another control")
        local x,y=gx+inset.X,gy+inset.Y
        local function fresh()
            if not ctx.state.alive or not obj.Parent or not visible(obj) then return false end
            if allowed and not allowed() then return false end
            local left,top,right,bottom=bounds()
            return workspace.CurrentCamera==camera and gx>=left and gx<right and gy>=top and gy<bottom
                and not covers(ctx.view.panel,gx,gy) and not covers(ctx.view.reopen,gx,gy)
                and not covers(ctx.view.petReceipt,gx,gy) and targetAt(gx,gy)
        end
        assert(fresh(),"Screen action changed before input")
        available,reason=ctx.cinemaPointerAvailable()
        assert(available,reason or "Pointer is busy")
        if beforeInput then beforeInput() end

        clickAt(x,y,fresh)
    end)
    if hidden and ctx.state.alive then panel.Visible=wasVisible and ctx.view.menuOpen~=false end
    if not ok then error(err,0) end
end

function ctx.move(pos, settleSeconds)

    ctx.checkAction()
    local root = rootPart()
    root.CFrame = CFrame.new(pos)
    root.AssemblyLinearVelocity = Vector3.new()
    if settleSeconds == nil then settleSeconds = 0.25 end
    if settleSeconds > 0 then task.wait(settleSeconds) end
end
end


 
 
MODULES.training = function(ctx)
local cfg = ctx.cfg
local function click(...) return ctx.click(...) end
local function doTrain(...) return ctx.doTrain(...) end
local function find(...) return ctx.find(...) end
local function move(...) return ctx.move(...) end
local function pause(...) return ctx.pause(...) end
local function rootPart(...) return ctx.rootPart(...) end
local function say(...) return ctx.say(...) end
local function stopTraining(...) return ctx.stopTraining(...) end
local function training(...) return ctx.training(...) end
local function ui(...) return ctx.ui(...) end
local function visible(...) return ctx.visible(...) end
local function waitFor(...) return ctx.waitFor(...) end

 
 
 
 
local apiModule,apiCache
local function trainingApi()
    local ok,api=pcall(function()
        local scripts=ctx.player:FindFirstChild('PlayerScripts')
        local client=scripts and scripts:FindFirstChild('Client')
        local controllers=client and client:FindFirstChild('Controllers')
        local module=controllers and controllers:FindFirstChild('TrainingController')
        if not module or not module:IsA('ModuleScript') then return nil end
        if module==apiModule and apiCache then return apiCache end
        local value=require(module)
        if type(value)~='table' then return nil end
        apiModule,apiCache=module,value
        return value
    end)
    return ok and api or nil
end
local function isButton(obj)
    local ok,yes=pcall(function() return obj~=nil and obj:IsA('GuiButton') end)
    return ok and yes==true
end
local function stopButton()
    local api=trainingApi()
    if api and type(api.GetStopButton)=='function' then
        local ok,button=pcall(api.GetStopButton)
        if ok and isButton(button) then return button end
    end
    local button=ui("TrainingGui.Holder.StopButton")
    if isButton(button) then return button end
    local gui=ui("TrainingGui")
    if gui then
        local ok,found=pcall(function() return gui:FindFirstChild('StopButton',true) end)
        if ok and isButton(found) then return found end
    end
    button=ui("TrainingSequence.Button")  
    if isButton(button) then return button end
    return nil
end
ctx.trainingStopButton=stopButton
function ctx.training()
    local api=trainingApi()
    if api and type(api.IsRunning)=='function' then
        local ok,running=pcall(api.IsRunning)
        if ok and running then return true end
    end
    local button=stopButton()
    return button~=nil and visible(button)
end
local function nativeStop()
    local api=trainingApi()
    if not api or type(api.Stop)~='function' then return false end
    return (pcall(api.Stop))
end
function ctx.stopTraining()
    if ctx.state.nativeCinemaActive or ctx.state.throwViewArmed or ctx.state.throwCommitted
        or ctx.state.cinemaPending or visible(ui("ThrowSequence.Meter.Bar"))
        or (ctx.cinemaPrompt and ctx.cinemaPrompt()) then return end
    if training() then
        ctx.state.hubTraining=false
        if nativeStop() then
            local settle=os.clock()+2
            while training() and os.clock()<settle do task.wait(0.05) end
        end
        if training() then
            local button=stopButton()
            if button and visible(button) then pcall(click,button) end
        end
        waitFor(function() return not training() end, 6)
         
        pause(os.clock()+0.8)
        waitFor(function() return not rootPart().Anchored end, 5)
    end
end
 
 
local lastTap,lastWarn=-math.huge,-math.huge
local function fireBonus(bonus)
    if type(firesignal)~='function' then return false,'firesignal unavailable on this executor' end
    for _,name in ipairs({'Activated','MouseButton1Click'}) do
        local signal=bonus[name]
        local live=true
        if type(getconnections)=='function' then
            local ok,list=pcall(getconnections,signal)
            live=ok and type(list)=='table' and #list>0
        end
        if live then
            local ok,err=pcall(firesignal,signal)
            if ok then return true end
            return false,(tostring(err):gsub('[\r\n].*',''))
        end
    end
    return false,'bonus has no input handler'
end
function ctx.tapTrainingBonus()
    if not ctx.actionActive("X2") or not training() then return end
    if ctx.state.cinemaPending or (ctx.cinemaPrompt and ctx.cinemaPrompt())
        or visible(ui("ThrowSequence.Meter.Bar")) then return end
    local bonus=ui("TrainingSequence.TapBonusLayer.TapBonus")
    if isButton(bonus) and visible(bonus) and os.clock()-lastTap>0.6 then
        lastTap=os.clock()
        local ok,reason=fireBonus(bonus)
        if not ok and os.clock()-lastWarn>10 then
            lastWarn=os.clock()
            ctx.say("X2 skipped: "..tostring(reason or 'unavailable'))
        end
    end
end
function ctx.doTrain(seconds)
    if not ctx.actionActive("Train") then return end
    say("Training...")
    local turn=ctx.cfg.AllInOne and ctx.state.allInOneTurn
    local deadline=turn and turn.trainDeadline
    if deadline and os.clock()>=deadline then return end
    local function enter(limit)
        if limit and os.clock()>=limit then return false end
        ctx.state.hubTraining=true
        if training() then return true end
        local spot = find(workspace, "LocalPlotProps.TrainingArea.TrainingSpot")
        assert(spot and spot:IsA("BasePart"), "Training spot not found")
        move(spot.Position + Vector3.new(0, 2.4, 0))
        waitFor(function() return training() or (limit and os.clock()>=limit) end, 8)
        if not training() then return false end
        say("Training...")
        return true
    end
    if not enter(deadline) then return end
    deadline=deadline or os.clock()+(seconds or cfg.TrainSeconds)
    if turn then turn.trainDeadline=deadline end
    while ctx.actionActive("Train") and os.clock() < deadline do
        if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then break end
         
         
        if not cfg.AllInOne and ctx.dreamlandShopReady and ctx.dreamlandShopReady() then break end
        if ctx.serviceSell then ctx.serviceSell() end
        if ctx.servicePurchases then ctx.servicePurchases() end
        if not ctx.actionActive("Train") or os.clock()>=deadline then break end
        if not training() and not enter(deadline) then break end
        assert(training(), "Training ended unexpectedly")
        ctx.tapTrainingBonus()
        task.wait(0.08)
    end
    if ctx.state.running then stopTraining() end
end
end


 
 
MODULES.plots = function(ctx)
local ownerKeys={"OwnerUserId","OwnerId","Owner","PlayerUserId"}
local function playerId(value,players)
    if typeof(value)=="Instance" then
        if value:IsA("Player") then return value.UserId end
        return nil
    end
    local id=tonumber(value)
    local found
    local text=type(value)=="string" and ctx.plainText(value):match("^%s*(.-)%s*$") or nil
    if text then text=text:gsub("^@","") end
    for _,player in ipairs(players or ctx.services.Players:GetPlayers()) do
        if (id and id==player.UserId) or text==player.Name or (text and text==player.DisplayName) then
            if found and found~=player.UserId then return nil end
            found=player.UserId
        end
    end
    return found
end
local function tagGui(tag)
    if tag:IsA("BillboardGui") or tag:IsA("SurfaceGui") then return tag end
     
    local nested=tag:FindFirstChild("OwnerTag")
    if nested then return nested end
    if tag:IsA("ObjectValue") then
        local value=tag.Value
        if value and (value:IsA("BillboardGui") or value:IsA("SurfaceGui")) then return value end
    end
end
local function nameLabel(tag)
    local gui=tagGui(tag)
    local label=gui and gui:FindFirstChild("Name")
    return label and (label:IsA("TextLabel") or label:IsA("TextButton")) and label or nil
end
 
function ctx.watchPlotTag(tag,changed)
    local connections,guiConnections={},{}
    local childConnections,tagChildConnections={},{}
    local labelConnection
    local function clearGui()
        for _,connection in ipairs(guiConnections) do connection:Disconnect() end
        guiConnections={}
        for _,connection in pairs(childConnections) do connection:Disconnect() end
        childConnections={}
        if labelConnection then labelConnection:Disconnect(); labelConnection=nil end
    end
    local function bindLabel()
        if labelConnection then labelConnection:Disconnect(); labelConnection=nil end
        local label=nameLabel(tag)
        if label then labelConnection=label:GetPropertyChangedSignal("Text"):Connect(changed) end
        changed()
    end
    local function bindGui()
        clearGui()
        local gui=tagGui(tag)
        if gui then
            local function added(child)
                if not childConnections[child] then
                    childConnections[child]=child:GetPropertyChangedSignal("Name"):Connect(bindLabel)
                end
                bindLabel()
            end
            guiConnections[#guiConnections+1]=gui.ChildAdded:Connect(added)
            guiConnections[#guiConnections+1]=gui.ChildRemoved:Connect(function(child)
                if childConnections[child] then childConnections[child]:Disconnect(); childConnections[child]=nil end
                bindLabel()
            end)
            for _,child in ipairs(gui:GetChildren()) do added(child) end
        end
        bindLabel()
    end
    if tag:IsA("ObjectValue") or tag:IsA("StringValue") or tag:IsA("IntValue") or tag:IsA("NumberValue") then
        connections[#connections+1]=tag:GetPropertyChangedSignal("Value"):Connect(bindGui)
    end
    if not (tag:IsA("BillboardGui") or tag:IsA("SurfaceGui")) then
        local function added(child)
            if not tagChildConnections[child] then
                tagChildConnections[child]=child:GetPropertyChangedSignal("Name"):Connect(bindGui)
            end
            bindGui()
        end
        connections[#connections+1]=tag.ChildAdded:Connect(added)
        connections[#connections+1]=tag.ChildRemoved:Connect(function(child)
            if tagChildConnections[child] then tagChildConnections[child]:Disconnect(); tagChildConnections[child]=nil end
            bindGui()
        end)
        for _,child in ipairs(tag:GetChildren()) do added(child) end
    end
    connections[#connections+1]=tag.AttributeChanged:Connect(changed)
    bindGui()
    return {Disconnect=function()
        clearGui(); for _,connection in ipairs(connections) do connection:Disconnect() end
        for _,connection in pairs(tagChildConnections) do connection:Disconnect() end
    end}
end
function ctx.plotOwner(plot,players)
    local plots=workspace:FindFirstChild("Plots")
    if not plot or not plots or plot.Parent~=plots then return nil,"not a plot" end
    local owner,unknown,conflict
    local function accept(value)
        if value==nil or value=="" then return end
        local id=playerId(value,players)
        if not id then unknown=true
        elseif owner and owner~=id then conflict=true
        else owner=id end
    end
    for _,key in ipairs(ownerKeys) do accept(plot:GetAttribute(key)) end
    local tag=plot:FindFirstChild("OwnerTag")
    if tag then
        local label=nameLabel(tag)
        if tagGui(tag) then
            if label then accept(label.Text) else unknown=true end
        elseif tag:IsA("ObjectValue") or tag:IsA("StringValue") or tag:IsA("IntValue") or tag:IsA("NumberValue") then accept(tag.Value) end
        for _,key in ipairs(ownerKeys) do accept(tag:GetAttribute(key)) end
    end
    if conflict or unknown then return nil,conflict and "conflicting owner" or "unresolved owner tag" end
    return owner,owner and "explicit plot owner" or "owner not initialized"
end
function ctx.plotDiagnostics()
    local result={}
    local plots=workspace:FindFirstChild("Plots")
    if not plots then return {"Workspace.Plots missing"} end
    for i,plot in ipairs(plots:GetChildren()) do
        if i>16 then break end
        local id,reason=ctx.plotOwner(plot)
        local tag=plot:FindFirstChild("OwnerTag")
        result[#result+1]=plot:GetFullName().." owner="..tostring(id).." reason="..reason
            .." OwnerTagClass="..(tag and tag.ClassName or "nil")
        local label=tag and nameLabel(tag)
        if label then result[#result+1]=label:GetFullName().." Text="..string.format("%q",label.Text) end
        if tag and (tag:IsA("ObjectValue") or tag:IsA("StringValue") or tag:IsA("IntValue") or tag:IsA("NumberValue")) then
            local value=tag.Value
            result[#result+1]=" OwnerTag.Value="..(typeof(value)=="Instance" and value:GetFullName() or tostring(value))
            if typeof(value)=="Instance" and (value:IsA("BillboardGui") or value:IsA("SurfaceGui")) then
                for _,line in ipairs(ctx.dataSample(value,3)) do result[#result+1]=line end
            end
        end
    end
    return result
end
end


 
 
MODULES.cinema = function(ctx)
local pg = ctx.pg
local connections = ctx.connections
local function cinemaPrompt(...) return ctx.cinemaPrompt(...) end
local function finishThrowCinema(...) return ctx.finishThrowCinema(...) end
local function onScreen(...) return ctx.onScreen(...) end
local function promptKind(...) return ctx.promptKind(...) end
local function say(...) return ctx.say(...) end
local function ui(...) return ctx.ui(...) end
local function visible(...) return ctx.visible(...) end
local function textAlpha(obj)
    return ctx.cinemaTextTransparency and ctx.cinemaTextTransparency(obj) or obj.TextTransparency
end
 
 
 
local function maintain(method)
    if ctx[method] then
        local ok,err=pcall(ctx[method])
        if not ok and ctx.log then pcall(ctx.log,'MAINTENANCE_ERROR',{method=method,reason=err}) end
    end
end
local function inSequence(obj)
    local host=obj:FindFirstAncestorOfClass("ScreenGui")
    return host and host.Name=="ThrowSequence" and host.Parent==pg
end

 
local promptCandidates, textConnections = {}, {}
function ctx.promptKind(text)
    text = text:gsub("<[^>]*>", ""):lower():gsub("%s+", " ")
    text = text:match("^%s*(.-)%s*$"):gsub("[!%.]+$", "")
    if text == "tap to continue" then return "continue" end
    if text == "tap to skip" then return "skip" end
end
local function indexText(obj)
    if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) or textConnections[obj] then return end
    promptCandidates[obj] = promptKind(obj.Text)
    textConnections[obj] = obj:GetPropertyChangedSignal("Text"):Connect(function()
        promptCandidates[obj] = promptKind(obj.Text)
    end)
end
for _, obj in ipairs(pg:GetDescendants()) do indexText(obj) end
ctx.state.cinemaContinueSerial = 0
function ctx.cinemaPrompt()
     
     
    local direct = ui("ThrowSequence.Text")
    if direct and (direct:IsA("TextLabel") or direct:IsA("TextButton")) then
        local kind = promptKind(direct.Text)
        if kind and onScreen(direct) and textAlpha(direct) < 0.98 then return direct, kind end
    end
    local skip
    for obj, kind in pairs(promptCandidates) do
        if obj.Parent and inSequence(obj) and onScreen(obj) and textAlpha(obj) < 0.98 then
            if kind == "continue" then return obj, kind end
            skip = obj
        end
    end
    if skip then return skip, "skip" end
end
table.insert(connections, pg.DescendantAdded:Connect(indexText))
table.insert(connections, pg.DescendantRemoving:Connect(function(obj)
    promptCandidates[obj] = nil
    if textConnections[obj] then textConnections[obj]:Disconnect(); textConnections[obj] = nil end
end))
 
 
local function observeCinema(prompt)
    local hud = ui("HUD.RightSideButtons.AnimalsButton")
    local hudVisible = visible(hud)
    local meterVisible = visible(ui("ThrowSequence.Meter.Bar"))
    if ctx.state.cinemaPending and not ctx.state.cinemaObserved
        and (prompt or ctx.state.nativeCinemaActive or (hud and not hudVisible and not meterVisible)) then
        ctx.state.cinemaObserved = true

    end
    return hudVisible, meterVisible
end
 
 
task.spawn(function()
    local lastObj, lastKind, lastTap = nil, nil, 0
    local promptSeenAt,gapTaps,observedSerial=nil,0,nil
    while ctx.state.alive do
        ctx.state.cinemaWatcherAt=os.clock()
        for _,method in ipairs({"updateCinemaSpeed","updateNativeCinema"}) do
            maintain(method)
        end
         
         
        maintain('observePetReceipt')
        ctx.state.cinemaWatcherStage='input'
        if ctx.state.running or ctx.state.throwDraining or (ctx.state.nativeCinemaActive and ctx.state.nativeCinemaManual
            and ctx.throwSpeedEnabled and ctx.throwSpeedEnabled()) then
            local ok,err=pcall(function()
                if ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent() and not ctx.state.nativeCinemaActive then return end
                if ctx.tapTrainingBonus then ctx.tapTrainingBonus() end
                if observedSerial~=ctx.state.nativeCinemaSerial then
                    observedSerial=ctx.state.nativeCinemaSerial
                    promptSeenAt,gapTaps=nil,0
                    lastObj,lastKind=nil,nil
                end
                if not ctx.state.cinemaPending and not ctx.state.nativeCinemaActive then promptSeenAt,gapTaps=nil,0 end
                 
                 
                if ctx.state.nativeCompletePending or (ctx.state.nativeCinemaActive
                    and (ctx.state.nativeCompleteSeen or ctx.state.nativeReplyReturned==true
                        or ctx.state.nativeInputStoppedSerial==ctx.state.nativeCinemaSerial)) then return end
                local obj, kind = cinemaPrompt()
                local fast=not ctx.throwSpeedEnabled or ctx.throwSpeedEnabled()
                if obj and not ctx.state.cinemaPending and not ctx.state.nativeCinemaManual then
                    ctx.state.cinemaContinueSerial = 0
                    ctx.state.cinemaInterrupted = false
                    ctx.state.cinemaObserved = false
                    ctx.state.cinemaPending = true
                end
                local hudVisible,meterVisible = observeCinema(obj)
                if obj then promptSeenAt,gapTaps=os.clock(),0 end
                 
                 
                local transition = fast and not obj and (ctx.state.cinemaPending or ctx.state.nativeCinemaActive) and not ctx.state.nativeCompletePending
                    and promptSeenAt and os.clock()-promptSeenAt<=6 and gapTaps<4
                    and ctx.ui("HUD.RightSideButtons.AnimalsButton") and not meterVisible and not hudVisible
                if hudVisible then promptSeenAt,gapTaps=nil,0 end
                if transition then kind = "transition" end
                 
                 
                if not fast and kind~="continue" then return end
                local ready = os.clock()-lastTap >= 0.75
                    or (obj and (obj ~= lastObj or kind ~= lastKind))
                if (obj or transition) and ready and ctx.cinemaPointerAvailable() then
                    if not ctx.state.nativeCinemaManual then ctx.state.cinemaPending = true end
                     
                    lastObj, lastKind, lastTap = obj, kind, os.clock()
                    local clicked, clickError = pcall(ctx.confirmNativeThrow,'cinema')
                    if not clicked then
                        if ctx.snapshot then pcall(ctx.snapshot,'CINEMA_INPUT_ERROR',{reason=clickError}) end
                        local reason=tostring(clickError):match('^[^\r\n]+') or 'native confirmation failed'
                        say('Throw: '..reason:gsub('^.-:%d+:%s*',''):sub(1,170))
                        error(clickError,0)
                    end
                    if transition then gapTaps=gapTaps+1 end
                    if kind == "continue" and not ctx.state.nativeCinemaManual then
                        ctx.state.cinemaContinueSerial = ctx.state.cinemaContinueSerial+1
                    end

                elseif not obj and not transition then
                    lastObj, lastKind = nil, nil
                end
            end)
            if not ok and ctx.log then pcall(ctx.log,'MAINTENANCE_ERROR',{method='cinemaInput',reason=err}) end
        else
            promptSeenAt,gapTaps=nil,0
            lastObj,lastKind=nil,nil
        end
        maintain('updateThrowPresentation')
        maintain('updateBoostFPS')
        maintain('flushConfig')
        ctx.state.cinemaWatcherStage='waiting'
        task.wait(0.15)
    end
end)
function ctx.finishThrowCinema()
    ctx.state.cinemaPending = true
    maintain('updateThrowPresentation')
    say("Throw: waiting for native result / background confirmation...")
    local returnedAt
    local initialMeter=ui('ThrowSequence.Meter.Bar')
    local initialCharacter=ctx.player.Character
    local initialRoot=initialCharacter and initialCharacter:FindFirstChild('HumanoidRootPart')
    local initialAnchored=initialRoot and initialRoot.Anchored
    local initialNativeSerial=ctx.state.nativeCinemaSerial
    local acceptanceUnproven=ctx.state.throwCommitted==true and not ctx.state.nativeCinemaActive
        and initialMeter~=nil and visible(initialMeter) and not ctx.state.cinemaObserved
    local rejectedAt
    while ctx.state.alive and (ctx.state.running or ctx.state.throwDraining) do
         
         
        if ctx.updateNativeCinema then ctx.updateNativeCinema() end
        local prompt = cinemaPrompt()
        local hudVisible, meterVisible = observeCinema(prompt)
        if acceptanceUnproven then
            if ctx.state.nativeCinemaActive or ctx.state.nativeCinemaSerial~=initialNativeSerial
                or ctx.state.cinemaObserved or prompt or not meterVisible then
                acceptanceUnproven=false; rejectedAt=nil
            elseif ctx.state.throwCommitted and ctx.player.Character==initialCharacter
                and initialRoot and initialRoot.Parent and initialRoot.Anchored==initialAnchored
                and ui('ThrowSequence.Meter.Bar')==initialMeter then
                 
                 
                 
                 
                rejectedAt=rejectedAt or os.clock()
                if os.clock()-rejectedAt>=3 then
                    ctx.state.cinemaPending=false; ctx.state.cinemaInterrupted=false
                    ctx.state.cinemaObserved=false; ctx.state.cinemaContinueSerial=0
                    if ctx.cancelUnacceptedThrowObservation then ctx.cancelUnacceptedThrowObservation() end
                    if ctx.completeCommittedThrow then ctx.completeCommittedThrow() end
                    if ctx.cancelThrowViewArm then ctx.cancelThrowViewArm() end

                    error('Throw input was not accepted; preserving the unfinished batch',0)
                end
            else rejectedAt=nil end
        end
         
         
        local interrupted = ctx.state.cinemaInterrupted
         
         
         
        local hudRecovery = ctx.state.cinemaContinueSerial == 0 and not interrupted
        if not ctx.state.nativeCompletePending and not ctx.state.nativeCinemaActive
            and not prompt and (ctx.state.cinemaContinueSerial > 0 or interrupted or ctx.state.cinemaObserved)
            and hudVisible and not meterVisible then
            returnedAt = returnedAt or (ctx.state.nativeViewCompleted and ctx.state.nativeGameplayReadyAt) or os.clock()
             
             
            local fastReturn=ctx.state.nativeViewCompleted and ctx.state.nativeReturnVerified==true
            if os.clock()-returnedAt >= (fastReturn and (hudRecovery and 0.15 or 0.1) or (hudRecovery and 1.2 or 0.8)) then
                if ctx.state.nativeThrowFailed then
                    ctx.state.cinemaPending=false; ctx.state.cinemaInterrupted=false
                    ctx.state.cinemaObserved=false; ctx.state.cinemaContinueSerial=0
                    if ctx.completeCommittedThrow then ctx.completeCommittedThrow() end
                    error("Game rejected the throw; preserving the unfinished batch",0)
                end
                 
                 
                 
                 
                local owned=ctx.state.throwCommitted==true
                if owned then
                    ctx.state.completedThrows = ctx.state.completedThrows+1
                    ctx.state.lastThrowCompletedAt = os.clock()
                end
                ctx.state.cinemaPending = false
                ctx.state.cinemaInterrupted = false
                ctx.state.cinemaObserved = false
                ctx.state.cinemaContinueSerial = 0
                if ctx.finishThrowPresentation then
                    pcall(ctx.finishThrowPresentation)
                end
                if ctx.completeCommittedThrow then ctx.completeCommittedThrow() end

                say(not ctx.state.running and "Ready. Turn On A Feature." or (owned and "Throw completed." or "Cinema completed."))
                return
            end
        else
            returnedAt = nil
        end
        task.wait(0.15)
    end
    error("Stopped", 0)
end

ctx.promptTextConnections = textConnections
table.insert(ctx.disposers, function()
    for _, connection in pairs(textConnections) do connection:Disconnect() end
end)
end


 
 
MODULES.cinema_view = function(ctx)
local RunService = ctx.services.RunService
local prepared, session, failed, normalFov, loopOffset
local nativeCharacter, nativeObserved, nativeReturnedAt
local binding = "ClipperHubThrowView"
 
 
local aimObserved=false
local aimNodes,aimConnections={},{}
local aimNextRetry=0
 
 
local hiddenAlpha = 0.999999
function ctx.throwSpeedEnabled()
    if ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent() then return false end
    local mode=ctx.state.throwSpeedMode
    if mode~=nil then return mode end
    return not ctx.cfg or ctx.cfg.X2ThrowSpeed~=false
end
local function same(a,b)
    if a==b then return true end
    if typeof(a)~="NumberSequence" or typeof(b)~="NumberSequence" then return false end
    local x,y=a.Keypoints,b.Keypoints
    if #x~=#y then return false end
    for i,key in ipairs(x) do
        if key.Time~=y[i].Time or key.Value~=y[i].Value or key.Envelope~=y[i].Envelope then return false end
    end
    return true
end
local function active()
    return ctx.state.alive and ctx.throwSpeedEnabled() and (ctx.state.throwPreparing or ctx.state.throwViewArmed or ctx.state.nativeCinemaActive
        or (not ctx.state.nativeViewCompleted and (ctx.state.running or ctx.state.throwDraining)
            and (ctx.featureEnabled("Throw") or ctx.state.throwCommitted) and ctx.state.cinemaPending))
end
local function root()
    local char = ctx.player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end
function ctx.captureThrowView(atMeter)
    if session and session.bound then
        local view=session.view
        if atMeter and not ctx.state.nativeCinemaActive and not view.fixed and view.part.Parent then
             
             
             
            local position=view.part.Position
            local delta=position-view.position
            view.cf=view.cf+delta
            if view.focus then view.focus=view.focus+delta end
            view.position,view.fixed=position,true
            if ctx.snapshot then pcall(ctx.snapshot,'CAMERA_FIXED',{fixed=true}) end
        end
        return
    end
    if ctx.state.nativeCinemaActive then return end
    ctx.state.nativeViewCompleted=false
    ctx.state.nativeGameplayReadyAt=nil
    ctx.state.nativeReturnVerified=nil
    failed = false
    local camera,part = workspace.CurrentCamera,root()
    prepared = nil
    if not camera or not part then return end
    local cf,focus,fov = camera.CFrame,camera.Focus,camera.FieldOfView
    normalFov=normalFov or 70
    if not atMeter then normalFov = camera.CameraType ~= Enum.CameraType.Scriptable and fov or 70 end
    local toRoot=Vector3.new()-part.Position
     
     
     
     
     
    local recent=not atMeter and loopOffset and ctx.state.lastNativeReturnedAt
        and os.clock()-ctx.state.lastNativeReturnedAt<10
    local far=cf and (cf.Position-part.Position).Magnitude>60
    if recent then
        cf,focus,fov=loopOffset.cf+part.Position,loopOffset.focus and loopOffset.focus+part.Position,loopOffset.fov
    elseif (camera.CameraType == Enum.CameraType.Scriptable and not atMeter) or not cf or far then
         
         
        cf = CFrame.new(part.Position+Vector3.new(0,7,14),part.Position+Vector3.new(0,2,0))
        focus,fov = CFrame.new(part.Position),70
    end
    if not atMeter then loopOffset={cf=cf+toRoot,focus=focus and focus+toRoot,fov=fov or 70} end
    prepared = {cf=cf,focus=focus,fov=fov or 70,position=part.Position,part=part,fixed=atMeter==true}
end
local function restoreGui(s)
     
     
    for _,mask in ipairs(s.ownedMasks) do pcall(function() mask:Destroy() end) end
    s.ownedMasks={}
    for obj,properties in pairs(s.guis) do
        for property,record in pairs(properties) do
            if record.connection then record.connection:Disconnect() end
            if obj.Parent then pcall(function()
                 
                 
                local current=obj[property]
                if not same(current,record.forced) then record.wanted=current end
                obj[property] = record.wanted
            end) end
        end
    end
    s.guis = {}
end
function ctx.releaseCinemaView(completed)
    local s = session
    if not s then return end
    if ctx.snapshot then pcall(ctx.snapshot,'CAMERA_RELEASE',{completed_return=completed==true,fixed=s.view.fixed==true}) end
    session = nil
    ctx.state.cinemaViewActive = false
    ctx.state.throwAimHidden = false
    if s.bound then RunService:UnbindFromRenderStep(binding) end
    for _,connection in ipairs(s.connections) do connection:Disconnect() end
    restoreGui(s)
    for camera,saved in pairs(s.cameras) do
        pcall(function()
            if completed and camera == workspace.CurrentCamera then
                local char = ctx.player.Character
                local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                camera.CameraType = Enum.CameraType.Custom
                if humanoid then camera.CameraSubject = humanoid end
                camera.FieldOfView = s.normalFov or s.view.fov
                 
                if saved.returnCf then camera.CFrame=saved.returnCf end
                if saved.returnFocus then camera.Focus=saved.returnFocus end
            else
                camera.CameraType = saved.wantedKind or saved.kind
                if saved.subject then camera.CameraSubject = saved.subject end
                camera.CFrame,camera.Focus,camera.FieldOfView = saved.wantedCf or saved.cf,saved.wantedFocus or saved.focus,saved.wantedFov or saved.fov
            end
        end)
    end
end
local function applyCamera(s,camera,saved)
    if saved.writing or session~=s then return end
    saved.writing=true
    local delta=s.view.fixed and Vector3.new() or s.view.part.Position-s.view.position
    camera.CameraType=Enum.CameraType.Scriptable
    camera.CFrame=s.view.cf+delta
    if s.view.focus then camera.Focus=s.view.focus+delta end
    camera.FieldOfView=s.view.fov
    saved.forcedKind,saved.forcedCf,saved.forcedFocus,saved.forcedFov=camera.CameraType,camera.CFrame,camera.Focus,camera.FieldOfView
    saved.writing=false
end
local function watchCamera(s,camera)
    local saved={kind=camera.CameraType,subject=camera.CameraSubject,cf=camera.CFrame,focus=camera.Focus,fov=camera.FieldOfView}
    s.cameras[camera]=saved
    if type(camera.GetPropertyChangedSignal)=="function" then
        for _,p in ipairs({{"CameraType","Kind"},{"CFrame","Cf"},{"Focus","Focus"},{"FieldOfView","Fov"}}) do
            local property,suffix=p[1],p[2]
            table.insert(s.connections,camera:GetPropertyChangedSignal(property):Connect(function()
                if session~=s or saved.writing then return end
                local value=camera[property]
                if value==saved["forced"..suffix] then return end
                saved["wanted"..suffix]=value
                local normal=(saved.wantedKind or saved.kind)==Enum.CameraType.Custom
                if normal then
                    if property=="CFrame" then saved.returnCf=value end
                    if property=="Focus" then saved.returnFocus=value end
                    if ctx.state.nativeReplyReturned==true and not s.view.part.Anchored then saved.normalAfterReply=true end
                end
                local ok,err=pcall(applyCamera,s,camera,saved)
                if not ok then failed=true; ctx.releaseCinemaView(false);  end
            end))
        end
    end
    return saved
end
local function maskProperties(obj,targets)
    local s = session
    if not s or s.guis[obj] then return end
    s.guiCount=s.guiCount+1; s.guis[obj]={}
    for property,forced in pairs(targets) do
        local record={wanted=obj[property],writing=false}
        s.guis[obj][property]=record
        record.connection=obj:GetPropertyChangedSignal(property):Connect(function()
            if record.writing or session~=s then return end
            local value=obj[property]
            if same(value,record.forced) then return end
            record.wanted=value
            record.writing=true; obj[property]=forced; record.forced=obj[property]; record.writing=false
        end)
        record.writing=true; obj[property]=forced; record.forced=obj[property]; record.writing=false
    end
end
local function maskDrawing(obj)
    local s=session
    local gradient=obj:FindFirstChildOfClass("UIGradient")
    if gradient then
         
        maskProperties(gradient,{Transparency=NumberSequence.new(1),Enabled=true})
    else
        local mask=Instance.new("UIGradient")
        mask.Name="ClipperHubCinemaMask"
        mask.Transparency=NumberSequence.new(1)
        s.maskSet[mask]=true
        s.ownedMasks[#s.ownedMasks+1]=mask
        mask.Parent=obj
    end
end
local function hide(obj)
    local s = session
    if not s or s.guis[obj] then return end
     
     
    local node,scope = obj,false
    while node and node ~= ctx.pg do
        local parent = node.Parent
        if (node.Name == "ThrowSequence" and parent == ctx.pg)
            or (node.Name == "ScreenFX" and parent == ctx.pg)
            or (node.Name == "LuckyCatch" and parent == ctx.pg) then scope=true; break end
        node = parent
    end
    if not scope then return end
    if obj:IsA("UIGradient") and not s.maskSet[obj] and s.guis[obj.Parent] then
        maskProperties(obj,{Transparency=NumberSequence.new(1),Enabled=true}); return
    end
    local drawing=obj:IsA("Frame") or obj:IsA("TextLabel") or obj:IsA("TextButton")
        or obj:IsA("ImageLabel") or obj:IsA("ImageButton") or obj:IsA("ViewportFrame")
    if drawing then
        s.guiCount=s.guiCount+1; s.guis[obj]={}
        maskDrawing(obj)
        return
    end
    if obj:IsA("UIStroke") then maskProperties(obj,{Enabled=false}); return end
     
     
    local properties = {}
    if obj:IsA("GuiObject") then table.insert(properties,"BackgroundTransparency") end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        table.insert(properties,"TextTransparency"); table.insert(properties,"TextStrokeTransparency")
    end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then table.insert(properties,"ImageTransparency") end
    if obj:IsA("CanvasGroup") then table.insert(properties,"GroupTransparency") end
    if #properties == 0 then return end
    local targets={}
    for _,property in ipairs(properties) do
        targets[property]=hiddenAlpha
    end
    maskProperties(obj,targets)
end
local function maskEffect(obj)
    local targets
    if obj:IsA("BlurEffect") or obj:IsA("BloomEffect") or obj:IsA("SunRaysEffect")
        or obj:IsA("DepthOfFieldEffect") or obj:IsA("ColorCorrectionEffect") then
         
        targets={Enabled=false}
    end
    if targets then maskProperties(obj,targets) end
end
local function watchEffects(host)
    local s=session
    if not s or not host or s.effectHosts[host] or type(host.GetChildren)~="function" then return end
    s.effectHosts[host]=true
    for _,obj in ipairs(host:GetChildren()) do
        maskEffect(obj)
    end
    table.insert(s.connections,host.ChildAdded:Connect(maskEffect))
end
local function indexRoot(gui)
    if gui.Parent ~= ctx.pg then return end
    local scope
    if gui.Name == "ThrowSequence" then scope=gui
    elseif gui.Name == "ScreenFX" or gui.Name == "LuckyCatch" then scope=gui end
    if scope then
        hide(scope)
        for _,obj in ipairs(scope:GetDescendants()) do
            hide(obj)
        end
    end
end
local function watchThrowFolder(s)
    local ok,folder=pcall(function() return workspace:FindFirstChild('ThrowSequence_'..ctx.player.Name) end)
    if not ok or not folder or not folder:IsA('Folder') or s.worldHosts[folder] then return end
    s.worldHosts[folder]=true
    local function hideWorld(obj)
        if session~=s or s.guis[obj] then return end
        local values={}
        if obj:IsA('BasePart') then values.LocalTransparencyModifier=1
        elseif obj:IsA('Decal') or obj:IsA('Texture') then values.Transparency=1
        elseif obj:IsA('ParticleEmitter') then values.Enabled=false; values.Transparency=NumberSequence.new(1); values.Rate=0
        elseif obj:IsA('Beam') or obj:IsA('Trail') then values.Enabled=false; values.Transparency=NumberSequence.new(1)
        elseif obj:IsA('Smoke') then values.Enabled=false; values.Opacity=0
        elseif obj:IsA('Fire') or obj:IsA('Sparkles')
            or obj:IsA('Highlight') or obj:IsA('Light') or obj:IsA('BillboardGui') or obj:IsA('SurfaceGui') then values.Enabled=false
        elseif obj:IsA('Explosion') then values.Visible=false end
        if next(values) then maskProperties(obj,values) end
    end
    for _,obj in ipairs(folder:GetDescendants()) do hideWorld(obj) end
    s.connections[#s.connections+1]=folder.DescendantAdded:Connect(hideWorld)
    s.connections[#s.connections+1]=folder.DescendantRemoving:Connect(function(obj)
        local records=s.guis[obj]
        if not records then return end
        s.guis[obj]=nil
        for property,record in pairs(records) do
            if record.connection then record.connection:Disconnect() end
            pcall(function()
                local current=obj[property]
                obj[property]=same(current,record.forced) and record.wanted or current
            end)
        end
    end)
end
local function draw(s)
    if session ~= s then return end
    if not active() or not s.view.part.Parent then ctx.releaseCinemaView(false); return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local saved=s.cameras[camera] or watchCamera(s,camera)
     
     
    if camera.CameraType==Enum.CameraType.Custom then
        saved.returnCf,saved.returnFocus=camera.CFrame,camera.Focus
        if saved.forcedKind and not s.view.part.Anchored then saved.wantedKind=Enum.CameraType.Custom end
        if ctx.state.nativeReplyReturned==true and not s.view.part.Anchored then saved.normalAfterReply=true end
    end
     
    applyCamera(s,camera,saved)
end
function ctx.beginThrowApproachView()
    ctx.state.throwPreparing=ctx.throwSpeedEnabled() or false
    if ctx.state.throwPreparing then ctx.updateCinemaView() end
end
function ctx.armThrowView()
    if not ctx.state.alive or ctx.state.nativeCinemaActive or ctx.state.throwViewArmed then return end
    if ctx.updateCinemaSpeed then pcall(ctx.updateCinemaSpeed) end
    ctx.state.throwSpeedMode=not ctx.cfg or ctx.cfg.X2ThrowSpeed~=false
    ctx.captureThrowView(true)
    ctx.state.throwViewArmed=true; ctx.state.throwViewArmedAt=os.clock()
    ctx.updateCinemaView()
end
function ctx.cancelThrowViewArm()
    ctx.state.throwViewArmed=false
    if not ctx.state.nativeCinemaActive and not ctx.state.cinemaPending then ctx.state.throwSpeedMode=nil end
    if not ctx.state.nativeCinemaActive and not ctx.state.cinemaPending then ctx.releaseCinemaView(false) end
end
function ctx.cinemaTextTransparency(obj)
    local properties = session and session.guis[obj]
    local record = properties and properties.TextTransparency
    return record and record.wanted or obj.TextTransparency
end
function ctx.updateCinemaView()
    local controlCamera=active()
    local aiming=aimObserved and ctx.state.alive and ctx.throwSpeedEnabled() and ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
    if not controlCamera and not aiming then ctx.releaseCinemaView(false); return end
    if session then
        watchEffects(workspace.CurrentCamera)
        watchThrowFolder(session)
        if not controlCamera or session.bound then return end
         
         
        ctx.releaseCinemaView(false)
    end
    if failed then return end
    if prepared and not prepared.part.Parent then prepared = nil end
    if aiming and not controlCamera then ctx.captureThrowView(true)
    elseif not prepared then ctx.captureThrowView() end
    if not prepared then return end
    local s = {view=prepared,normalFov=normalFov,cameras={},guis={},ownedMasks={},maskSet={},guiCount=0,effectHosts={},worldHosts={},connections={}}
    session = s
    local ok,err = pcall(function()
        watchEffects(ctx.services.Lighting)
        watchEffects(workspace.CurrentCamera)
         
        for _,name in ipairs({"ScreenFX","ThrowSequence","LuckyCatch"}) do
            local gui = ctx.pg:FindFirstChild(name)
            if gui then indexRoot(gui) end
        end
        watchThrowFolder(s)
        table.insert(s.connections,ctx.pg.DescendantAdded:Connect(function(obj)
            hide(obj); indexRoot(obj)
        end))
        if controlCamera then
            s.bound=true
            RunService:BindToRenderStep(binding,Enum.RenderPriority.Last.Value+1,function()
                local rendered,reason = pcall(draw,s)
                if not rendered then
                    failed = true
                    ctx.releaseCinemaView(false)

                end
            end)
            draw(s)
        end
    end)
    if not ok then
        failed = true; ctx.releaseCinemaView(false)
        return
    end
    if session ~= s then return end
    ctx.state.throwAimHidden = aiming or nil
    ctx.state.cinemaViewActive = controlCamera
end
 
 
 
local function updateAimView()
    local nodes={ctx.ui("ThrowSequence"),ctx.ui("ThrowSequence.Meter"),ctx.ui("ThrowSequence.Meter.Bar")}
    local changed=false
    for i=1,3 do if nodes[i]~=aimNodes[i] then changed=true end end
    if changed then
        for _,connection in ipairs(aimConnections) do connection:Disconnect() end
        aimConnections={}; aimNodes=nodes
        for i=1,3 do
            local obj=nodes[i]
            if obj then
                local property=obj:IsA("ScreenGui") and "Enabled" or "Visible"
                for _,name in ipairs({property,"Parent"}) do
                    aimConnections[#aimConnections+1]=obj:GetPropertyChangedSignal(name):Connect(ctx.updateThrowAimView)
                end
            end
        end
    end
    ctx.updateCinemaView()
end
function ctx.updateThrowAimView()
    if not aimObserved or os.clock()<aimNextRetry then return end
    local ok,err=pcall(updateAimView)
    if not ok then
        aimNextRetry=os.clock()+30
        for _,connection in ipairs(aimConnections) do pcall(function() connection:Disconnect() end) end
        aimConnections={}; aimNodes={}
        pcall(ctx.releaseCinemaView,false)

    end
end
function ctx.observeThrowAimView()
    if aimObserved then return end
    aimObserved=true
    table.insert(ctx.connections,ctx.pg.DescendantAdded:Connect(function(obj)
        if obj.Name=="ThrowSequence" or obj.Name=="Meter" or obj.Name=="Bar" then ctx.updateThrowAimView() end
    end))
    local ok,added=pcall(function() return workspace.ChildAdded end)
    if ok and added then
        table.insert(ctx.connections,added:Connect(function(obj)
            if obj.Name=='ThrowSequence_'..ctx.player.Name then ctx.updateThrowAimView() end
        end))
    end
    ctx.updateThrowAimView()
end
function ctx.beginNativeCinema()
    if not ctx.state.alive or ctx.state.nativeCinemaActive then return end
    local part=root()
    if not part or not part.Parent then return end
    if ctx.state.throwSpeedMode==nil and ctx.updateCinemaSpeed then pcall(ctx.updateCinemaSpeed) end
    if ctx.state.throwSpeedMode==nil then ctx.state.throwSpeedMode=not ctx.cfg or ctx.cfg.X2ThrowSpeed~=false end
     
    if not prepared or not prepared.fixed then ctx.captureThrowView(true) end
    nativeCharacter=ctx.player.Character
    nativeObserved,nativeReturnedAt=false,nil
    ctx.state.nativeCinemaSerial=(ctx.state.nativeCinemaSerial or 0)+1
    ctx.state.nativeCompleteSeen=false; ctx.state.nativeCompletePending=false
    ctx.state.nativeThrowFailed=false; ctx.state.nativeViewCompleted=false; ctx.state.nativeReturnVerified=nil
    ctx.state.nativeGameplayReadyAt=nil
    ctx.state.nativeCinemaActive=true
    ctx.state.throwViewArmed=false
     
     
    if session then
        for _,saved in pairs(session.cameras) do saved.wantedKind=Enum.CameraType.Scriptable; saved.normalAfterReply=false end
    end
     
     
    ctx.state.nativeCinemaManual=ctx.state.throwCommitted~=true
    ctx.state.nativeReplyReturned=nil
    ctx.updateCinemaView()
    if ctx.snapshot then pcall(ctx.snapshot,'NATIVE_CINEMA_BEGIN') end
end
function ctx.updateNativeCinema()
    if ctx.state.throwViewArmed and not ctx.state.nativeCinemaActive and not ctx.state.cinemaPending then
        local part=root()
        local hud=ctx.visible(ctx.ui("HUD.RightSideButtons.AnimalsButton"))
        if not part or not part.Parent or (os.clock()-(ctx.state.throwViewArmedAt or 0)>1.5 and hud and not part.Anchored) then
            ctx.cancelThrowViewArm()
        end
    end
    if not ctx.state.nativeCinemaActive then return end
    local part=root()
    if ctx.player.Character~=nativeCharacter or not part or not part.Parent then
        ctx.state.nativeCinemaActive=false; ctx.state.nativeCompletePending=false
        ctx.state.nativeThrowFailed=true
        ctx.state.nativeReplyReturned=nil; ctx.state.nativeCinemaManual=false
        prepared=nil; nativeReturnedAt=nil
        ctx.releaseCinemaView(false)
        ctx.state.throwSpeedMode=nil
        return
    end
    local hud=ctx.ui("HUD.RightSideButtons.AnimalsButton")
    local hudVisible=ctx.visible(hud)
    local meterVisible=ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
    local prompt=ctx.cinemaPrompt()
    local camera=workspace.CurrentCamera
    local cameraRecord=session and session.cameras[camera]
     
     
     
     
    local cameraReady
    if session then
        cameraReady=cameraRecord and (ctx.state.nativeReplyReturned==true
            and cameraRecord.normalAfterReply
            or ctx.state.nativeReplyReturned~=true
                and cameraRecord.wantedKind==Enum.CameraType.Custom)
    else cameraReady=camera and camera.CameraType==Enum.CameraType.Custom end
    if (hud and not hudVisible) or ctx.state.nativeCompleteSeen then nativeObserved=true end
    if nativeObserved and cameraReady and hudVisible and not meterVisible and not prompt and not part.Anchored
        and not ctx.state.nativeCompletePending and ctx.state.nativeReplyReturned~=false then
        nativeReturnedAt=nativeReturnedAt or os.clock()
         
         
        local verified=ctx.state.nativeReplyReturned==true
        if os.clock()-nativeReturnedAt>=(verified and 0.15 or 1.2) then
            ctx.state.nativeReturnVerified=verified
            ctx.state.nativeGameplayReadyAt=nativeReturnedAt
            if ctx.clearCompletedThrowVignette then
                local ok,err=pcall(ctx.clearCompletedThrowVignette)

            end
            ctx.state.nativeCinemaActive=false; ctx.state.nativeCinemaManual=false
            ctx.state.nativeViewCompleted=true
            ctx.state.lastNativeReturnedAt=os.clock()
            if ctx.snapshot then pcall(ctx.snapshot,'NATIVE_RETURN_STABLE') end
            ctx.state.nativeReplyReturned=nil
            nativeReturnedAt=nil; prepared=nil
            ctx.releaseCinemaView(true)
            ctx.state.throwSpeedMode=nil
             
             
             
             
            if not ctx.state.throwCommitted and not ctx.state.running then
                ctx.state.cinemaPending=false; ctx.state.cinemaInterrupted=false
                ctx.state.cinemaObserved=false; ctx.state.cinemaContinueSerial=0
                if ctx.say then ctx.say('Ready. Turn On A Feature.') end
            end
        end
    else nativeReturnedAt=nil end
end
function ctx.cinemaViewDiagnostics()
    local camera=workspace.CurrentCamera
    local record=session and camera and session.cameras[camera]
    local lines={"armed="..tostring(ctx.state.throwViewArmed).." committed="..tostring(ctx.state.throwCommitted)
        .." draining="..tostring(ctx.state.throwDraining).." native="..tostring(ctx.state.nativeCinemaActive)
        .." replyPending="..tostring(ctx.state.nativeCompletePending).." replyReturned="..tostring(ctx.state.nativeReplyReturned)
        .." pointerBusy="..tostring(ctx.state.pointerBusy).." serial="..tostring(ctx.state.nativeCinemaSerial)
        .." completeSeen="..tostring(ctx.state.nativeCompleteSeen).." vignetteCleared="..tostring(ctx.state.vignetteClearedSerial),
        "view="..tostring(ctx.state.cinemaViewActive).." aimHidden="..tostring(ctx.state.throwAimHidden)
        .." camera="..tostring(camera and camera.CameraType)
        .." fov="..tostring(camera and camera.FieldOfView).." normalAfterReply="..tostring(record and record.normalAfterReply)
        .." wantedCamera="..tostring(record and record.wantedKind)}
    local part=root()
    local prompt,kind=ctx.cinemaPrompt()
    lines[#lines+1]='return hud='..tostring(ctx.visible(ctx.ui('HUD.RightSideButtons.AnimalsButton')))
        ..' meter='..tostring(ctx.visible(ctx.ui('ThrowSequence.Meter.Bar')))
        ..' prompt='..tostring(kind or (prompt and prompt.Name))..' anchored='..tostring(part and part.Anchored)
        ..' observed='..tostring(nativeObserved)..' stableSince='..tostring(nativeReturnedAt)
    lines[#lines+1]='watcher stage='..tostring(ctx.state.cinemaWatcherStage)..' age='
        ..tostring(ctx.state.cinemaWatcherAt and os.clock()-ctx.state.cinemaWatcherAt)
    local scope=ctx.pg:FindFirstChild("ScreenFX")
    if scope then
        local vignette=scope:FindFirstChild("Vignette")
        local ring=vignette and vignette:FindFirstChild("Ring26")
        local stroke=ring and ring:FindFirstChildOfClass("UIStroke")
        if stroke then lines[#lines+1]="Vignette.Ring26 alpha="..tostring(stroke.Transparency).." enabled="..tostring(stroke.Enabled) end
        local examined=0
        for _,obj in ipairs(scope:GetDescendants()) do
            examined=examined+1
            if obj:IsA("GuiObject") or obj:IsA("UIStroke") then
                local detail=obj:GetFullName().." class="..obj.ClassName
                if obj:IsA("GuiObject") then detail=detail.." visible="..tostring(obj.Visible).." background="..tostring(obj.BackgroundTransparency) end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    detail=detail.." alpha="..tostring(obj.ImageTransparency).." asset="..tostring(obj.Image)
                        .." size="..tostring(obj.AbsoluteSize)
                end
                if obj:IsA("UIStroke") then detail=detail.." stroke="..tostring(obj.Transparency) end
                lines[#lines+1]=detail
            end
            if examined>=32 or #lines>=18 then break end
        end
    end
    return lines
end
table.insert(ctx.disposers,function()
    aimObserved=false
    for _,connection in ipairs(aimConnections) do connection:Disconnect() end
    aimConnections={}; aimNodes={}
    ctx.state.nativeCinemaActive=false; ctx.state.nativeCompletePending=false
    ctx.state.throwViewArmed=false
    ctx.state.nativeReplyReturned=nil; ctx.state.nativeCinemaManual=false
    ctx.releaseCinemaView(false)
    ctx.state.throwSpeedMode=nil
end)
end


 
 
MODULES.cinema_speed = function(ctx)
 
local makeFlight = function(ctx)
    local pg,player=ctx.pg,ctx.player
    local scripts=player:FindFirstChild("PlayerScripts")
    local client=scripts and scripts:FindFirstChild("Client")
    local controllers=client and client:FindFirstChild("Controllers")
    local controller=controllers and controllers:FindFirstChild("ThrowController")
    assert(controller and controller:IsA("ModuleScript"),"Local ThrowController module not found")
    assert(type(getfenv)=="function","Caller scope unavailable; V2 not installed")
    local info=type(debug)=="table" and debug.info
    local getinfo=type(debug)=="table" and debug.getinfo
    assert(type(info)=="function" or type(getinfo)=="function","Caller function inspection unavailable")
    local shared=game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
    local function library(name)
        local module=shared and shared:FindFirstChild(name)
        assert(module and module:IsA("ModuleScript"),"Missing Shared."..name)
        local ok,value=pcall(require,module)
        assert(ok and type(value)=="table","Cannot read Shared."..name..": "..tostring(value))
        return value
    end
    local projectile=library("ProjectileMath")
    local animation=library("AnimationLibrary")
    local createArc,play,getThrowId=projectile.CreateArc,animation.Play,animation.GetThrowId
    assert(type(createArc)=="function" and type(play)=="function" and type(getThrowId)=="function",
        "Unknown client library API; V2 not installed")
    local unpackValues=table.unpack or unpack
    local function pack(...) return {n=select("#",...),...} end
    local active,installed=false,false
    local arcWrapper,playWrapper
    local changes={}
    local tracks,trackCount={},0
    local function pruneTracks()
         
         
         
        for track,c in pairs(tracks) do
            local ok,playing=pcall(function() return track.IsPlaying end)
            if not ok or not playing then
                pcall(function() if track.Speed==c.applied then track:AdjustSpeed(c.original) end end)
                tracks[track]=nil; trackCount=trackCount-1
            end
        end
    end
    local function scoped(fn)
        if not active or not ctx.enabled() or not fn then return false end
        local ok,environment=pcall(getfenv,fn)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local valid=ok and type(environment)=="table" and environment.script==controller
            and pg:FindFirstChild("ThrowSequence")~=nil and root and root.Anchored==true
        return valid
    end
    arcWrapper=function(a,b,duration,...)
        if not active or not ctx.enabled() then return createArc(a,b,duration,...) end
         
        local caller
        if type(info)=="function" then caller=info(2,"f")
        else local details=getinfo(2,"f"); caller=details and details.func end
        if not scoped(caller) or type(duration)~="number" or duration<=0 or duration~=duration or duration==math.huge then
            return createArc(a,b,duration,...)
        end
        local shortened=math.min(duration,0.01)
        local values=pack(createArc(a,b,shortened,...))

        return unpackValues(values,1,values.n)
    end
    playWrapper=function(rig,id,options,...)
        if not active or not ctx.enabled() then return play(rig,id,options,...) end
        local caller
        if type(info)=="function" then caller=info(2,"f")
        else local details=getinfo(2,"f"); caller=details and details.func end
        local match=scoped(caller)
        if match then
            local ok,throwId=pcall(getThrowId)
            match=ok and (type(throwId)=="string" or type(throwId)=="number") and id==throwId
                and type(options)=="table" and options.Looped==false
                and options.Priority==Enum.AnimationPriority.Action
        end
        local values=pack(play(rig,id,options,...))
        local track=values[1]
        if active and match then pruneTracks() end
        if active and match and typeof(track)=="Instance" and track:IsA("AnimationTrack") and (tracks[track] or trackCount<64) then
            local ok,err=pcall(function()
                if not track.IsPlaying then return end
                local original=track.Speed
                if type(original)~="number" or original~=original or original<=0 then return end
                 
                if not tracks[track] then
                    tracks[track]={original=original,applied=1000}
                    trackCount=trackCount+1
                elseif original~=tracks[track].applied then
                    tracks[track].original=original
                end
                track:AdjustSpeed(1000)

            end)

        end
        return unpackValues(values,1,values.n)
    end
    local function install()
        assert(not installed,"V2 extension already installed")
         
        changes[1]={target=projectile,key="CreateArc",original=createArc,wrapper=arcWrapper}
        changes[2]={target=animation,key="Play",original=play,wrapper=playWrapper}
        for _,c in ipairs(changes) do
            c.attempted=true
            c.target[c.key]=c.wrapper
            assert(c.target[c.key]==c.wrapper,"V2 table assignment not retained: "..c.key)
        end
        installed=true; active=true

    end
    local function releaseTracks()
        for track,c in pairs(tracks) do
            pcall(function() if track.Speed==c.applied then track:AdjustSpeed(c.original) end end)
        end
        tracks,trackCount={},0
    end
    local function restore()
        active=false
        local success=true
        for i=#changes,1,-1 do
            local c=changes[i]
            if c.attempted then
                local ok,err=pcall(function()
                    if c.target[c.key]==c.wrapper then
                        c.target[c.key]=c.original

                    end
                end)
                if not ok then success=false end
            end
        end
        releaseTracks(); installed=false
        return success
    end
    return {Install=install,Restore=restore,Disable=releaseTracks}
end

local installed, retired, retryAt = false, false, 0
local extension, changes, remotes, originalInvoke, invokeWrapper
local fx, originalFadeOut, fadeWrapper
local originalFadeIn,fadeInWrapper,revealAPI,originalRevealRun,revealWrapper,hudAPI,originalHud,hudWrapper
local originalVignette,vignetteWrapper
local originalVignetteStyle
local vignetteClearedSerial=0
local timingsActive
local function fast()
    if ctx.throwSpeedEnabled then return ctx.throwSpeedEnabled() end
    return not ctx.cfg or ctx.cfg.X2ThrowSpeed~=false
end
local function pack(...) return {n=select('#',...),...} end
local unpackValues=table.unpack or unpack
local function restore()
    installed=false
    timingsActive=nil
    if remotes and invokeWrapper then
        pcall(function() if remotes.Invoke==invokeWrapper then remotes.Invoke=originalInvoke end end)
    end
    if fx and fadeWrapper then
        pcall(function() if fx.FadeOut==fadeWrapper then fx.FadeOut=originalFadeOut end end)
    end
    for _,entry in ipairs({{fx,'FadeIn',fadeInWrapper,originalFadeIn},
        {revealAPI,'Run',revealWrapper,originalRevealRun},{hudAPI,'SetGameplayVisible',hudWrapper,originalHud}}) do
        if entry[1] and entry[3] then pcall(function() if entry[1][entry[2]]==entry[3] then entry[1][entry[2]]=entry[4] end end) end
    end
    if fx and vignetteWrapper then
        pcall(function() if fx.SetVignette==vignetteWrapper then fx.SetVignette=originalVignette end end)
    end
    originalVignette,originalVignetteStyle,vignetteWrapper=nil,nil,nil
    if extension then extension.Restore(); extension=nil end
    for i=#(changes or {}),1,-1 do
        local c=changes[i]
        pcall(function() if c.applied and c.target[c.key]==c.value then c.target[c.key]=c.original end end)
    end
    changes={}
end
local function setTimings(enabled)
    if timingsActive==enabled then return end
    if enabled then
         
        for _,c in ipairs(changes) do assert(c.target[c.key]==c.original,'Throw timings changed externally') end
        for _,c in ipairs(changes) do
            c.applied=true; c.target[c.key]=c.value
            assert(c.target[c.key]==c.value,'Timing assignment rejected')
        end
    else
        for _,c in ipairs(changes) do
            if c.applied and c.target[c.key]==c.value then c.target[c.key]=c.original end
            c.applied=false
        end
        if extension then extension.Disable() end
    end
    timingsActive=enabled
    if ctx.log then pcall(ctx.log,'SPEED_MODE',{enabled=enabled}) end
end
function ctx.clearCompletedThrowVignette()
    local serial=ctx.state.nativeCinemaSerial or 0
    local ready=(ctx.state.nativeCompleteSeen and ctx.state.nativeReplyReturned==true)
        or (ctx.state.nativeCinemaActive and ctx.state.nativeGameplayReadyAt~=nil)
    if retired or not installed or not fast() or not ctx.state.alive or not originalVignette
        or not ready or ctx.state.nativeCompletePending
        or ctx.state.nativeReplyReturned==false or serial<=vignetteClearedSerial then return false end
     
     
    originalVignette(0,0)
    if originalVignetteStyle then originalVignetteStyle(nil) end
    local scope=ctx.pg:FindFirstChild('ScreenFX')
    local vignette=scope and scope:FindFirstChild('Vignette')
    if vignette and vignette:IsA('Frame') then
        for i=1,26 do
            local ring=vignette:FindFirstChild('Ring'..i)
            local stroke=ring and ring:IsA('Frame') and ring:FindFirstChildOfClass('UIStroke')
             
             
            if stroke then stroke.Transparency=1 end
        end
    end
    vignetteClearedSerial=serial
    ctx.state.vignetteClearedSerial=serial

    return true
end
local fields={
    {'Sequence','POVDuration',5,0.01}, {'Sequence','RevealZoomNormal',0.9,0.01},
    {'Sequence','RevealZoomDramatic',2.2,0.01}, {'Sequence','ShowTimeShort',3,0.01},
    {'Sequence','ShowTimeNormal',5,0.01}, {'Sequence','SkipAfterRevealDelay',1,0},
    {'Sequence','FadeOut',0.3,0.01}, {'Sequence','FadeIn',0.35,0.01},
    {'LuckyCatch','Pause',0.9,0}, {'LuckyCatch','ExtraZoom',3,0},
    {'LuckyCatch','ShowTimeBonus',2,0}, {'LuckyCatch','ContinueDelay',2.5,0},
}
local function setup()
    local rs=game:GetService('ReplicatedStorage')
    local folder=rs:FindFirstChild('Config')
    local module=folder and folder:FindFirstChild('GameConfig')
    assert(module and module:IsA('ModuleScript'),'GameConfig unavailable')
    local config=require(module)
    assert(type(config)=='table','GameConfig table unavailable')
    local shared=rs:FindFirstChild('Shared')
    local remoteModule=shared and shared:FindFirstChild('Remotes')
    assert(remoteModule and remoteModule:IsA('ModuleScript'),'Shared.Remotes unavailable')
    remotes=require(remoteModule); originalInvoke=remotes.Invoke
    assert(type(originalInvoke)=='function','Shared.Remotes.Invoke unavailable')
    local invoke=originalInvoke
    local scripts=ctx.player:FindFirstChild('PlayerScripts')
    local client=scripts and scripts:FindFirstChild('Client')
    local controllers=client and client:FindFirstChild('Controllers')
    local controller=controllers and controllers:FindFirstChild('ThrowController')
    local reveal=controllers and controllers:FindFirstChild('RevealSequence')
    local fxModule=controllers and controllers:FindFirstChild('ScreenFX')
    local hudModule=controllers and controllers:FindFirstChild('HUDController')
    assert(fxModule and fxModule:IsA('ModuleScript'),'ScreenFX unavailable')
    fx=require(fxModule)
    assert(type(fx)=='table' and type(fx.FadeOut)=='function' and type(fx.FadeIn)=='function','Unknown ScreenFX API')
    originalFadeOut=fx.FadeOut
    local fadeOut=originalFadeOut
    extension=makeFlight({player=ctx.player,pg=ctx.pg,config=config,env=ctx.env,enabled=fast})
    changes={}
    for _,f in ipairs(fields) do
        local target=config[f[1]]
        assert(type(target)=='table' and type(target[f[2]])=='number'
            and math.abs(target[f[2]]-f[3])<0.00001,'Unknown timing '..f[1]..'.'..f[2])
        changes[#changes+1]={target=target,key=f[2],original=target[f[2]],value=f[4]}
    end
    local info=type(debug)=='table' and debug.info
    local getinfo=type(debug)=='table' and debug.getinfo
    assert(reveal and reveal:IsA('ModuleScript') and hudModule and hudModule:IsA('ModuleScript'),'Cinema presentation modules unavailable')
    revealAPI=require(reveal); hudAPI=require(hudModule)
    assert(type(revealAPI)=='table' and type(revealAPI.Run)=='function'
        and type(hudAPI)=='table' and type(hudAPI.SetGameplayVisible)=='function','Unknown cinema presentation API')
    originalRevealRun,originalHud,originalFadeIn=revealAPI.Run,hudAPI.SetGameplayVisible,fx.FadeIn
    local runReveal,setHud,fadeIn=originalRevealRun,originalHud,originalFadeIn
     
     
    local hubName
    pcall(function() local hub=ctx.view.gui; if hub and hub.Parent==ctx.pg then hubName=hub.Name end end)
    revealWrapper=function(options,...)
        if installed and not retired and fast() and ctx.state.alive and ctx.state.nativeCinemaActive
            and not ctx.state.nativeThrowFailed and ctx.state.nativeReplyReturned==false and type(options)=='table' then
            local caller
            if type(info)=='function' then caller=info(2,'f') else local details=getinfo(2,'f'); caller=details and details.func end
            local ok,environment=pcall(getfenv,caller)
            local folder=options.Folder
            if ok and type(environment)=='table' and environment.script==controller
                and options.Gui==ctx.pg:FindFirstChild('ThrowSequence') and options.Gui~=nil
                and typeof(folder)=='Instance' and folder:IsA('Folder') and folder.Parent==workspace
                and folder.Name=='ThrowSequence_'..ctx.player.Name and type(options.Result)=='table' and options.Result.Ok==true then
                 
                 
                 
                 
                ctx.state.nativeRevealSkippedSerial=ctx.state.nativeCinemaSerial
                return nil
            end
        end
        return runReveal(options,...)
    end
    hudWrapper=function(show,keep,...)
        if installed and not retired and fast() and ctx.state.alive and show==false then
            local caller
            if type(info)=='function' then caller=info(2,'f') else local details=getinfo(2,'f'); caller=details and details.func end
            local ok,environment=pcall(getfenv,caller)
            if ok and type(environment)=='table' and environment.script==controller and ctx.pg:FindFirstChild('ThrowSequence') then
                 
                 
                local preserved={HUD=true,StatsGui=true}
                 
                 
                 
                for _,gui in ipairs(ctx.pg:GetChildren()) do
                    local readable,name=pcall(function()
                        if gui:IsA('ScreenGui') and gui.Enabled then return gui.Name end
                    end)
                    if readable and name then preserved[name]=true end
                end
                if type(keep)=='table' then for name,value in pairs(keep) do preserved[name]=value end end
                if hubName then preserved[hubName]=true end
                return setHud(show,preserved,...)
            end
        end
        return setHud(show,keep,...)
    end
    fadeInWrapper=function(duration,...)
        if installed and not retired and fast() and ctx.state.alive and ctx.state.nativeCinemaActive
            and ctx.state.nativeCompleteSeen and ctx.state.nativeReplyReturned==true and duration==0.6 then
            local caller
            if type(info)=='function' then caller=info(2,'f') else local details=getinfo(2,'f'); caller=details and details.func end
            local ok,environment=pcall(getfenv,caller)
            if ok and type(environment)=='table' and environment.script==controller then return fadeIn(0.01,...) end
        end
        return fadeIn(duration,...)
    end
    if type(fx.SetVignette)=='function' and reveal and reveal:IsA('ModuleScript') then
        originalVignette=fx.SetVignette
        originalVignetteStyle=type(fx.SetVignetteStyle)=='function' and fx.SetVignetteStyle or nil
        local setVignette=originalVignette
        vignetteWrapper=function(level,duration,color,...)
            if not installed or retired or not fast() or not ctx.state.alive or not (ctx.state.nativeCompleteSeen or ctx.state.nativeViewCompleted)
                or type(level)~='number' or level<=0 then return setVignette(level,duration,color,...) end
            local caller
            if type(info)=='function' then caller=info(2,'f')
            else local details=getinfo(2,'f'); caller=details and details.func end
            local ok,environment=pcall(getfenv,caller)
            local owner=ok and type(environment)=='table' and environment.script
             
             
             
            local lateReveal=owner==reveal
            local latePulse=owner==fxModule and ctx.state.nativeCinemaActive
            if lateReveal or latePulse then return setVignette(0,0,color,...) end
            return setVignette(level,duration,color,...)
        end
    end
    fadeWrapper=function(color,duration,...)
        if not installed or retired or not fast() or not ctx.state.alive then return fadeOut(color,duration,...) end
        local caller
        if type(info)=='function' then caller=info(2,'f')
        else local details=getinfo(2,'f'); caller=details and details.func end
        local ok,environment=pcall(getfenv,caller)
        local root=ctx.player.Character and ctx.player.Character:FindFirstChild('HumanoidRootPart')
        if not ok or type(environment)~='table' or environment.script~=controller
            or not ctx.pg:FindFirstChild('ThrowSequence') or not root or not root.Anchored
            or typeof(color)~='Color3' or color.R<0.99 or color.G<0.99 or color.B<0.99
            or type(duration)~='number' or math.abs(duration-0.35)>0.00001 then
             
             
            if ok and type(environment)=='table' and environment.script==controller and ctx.state.nativeCinemaActive
                and ctx.pg:FindFirstChild('ThrowSequence') and root and root.Anchored
                and typeof(color)=='Color3' and color.R==0 and color.G==0 and color.B==0 and duration==0.3 then
                return fadeOut(color,0.01,...)
            end
            return fadeOut(color,duration,...)
        end
         
         
         
        return fadeOut(color,0.01,...)
    end
    invokeWrapper=function(name,...)
        if not installed or retired or not ctx.state.alive then return invoke(name,...) end
        local caller
        if type(info)=='function' then caller=info(2,'f')
        else local details=getinfo(2,'f'); caller=details and details.func end
        local ok,environment=pcall(getfenv,caller)
        if not ok or type(environment)~='table' or environment.script~=controller
            or not ctx.pg:FindFirstChild('ThrowSequence')
            or (name~='Throw_Resolve' and name~='Throw_Complete') then return invoke(name,...) end
        local character=ctx.player.Character
        if name=='Throw_Resolve' then
            local observed,err=pcall(function()
                if ctx.noteNativeThrowReceipt then ctx.noteNativeThrowReceipt() end
                ctx.beginNativeCinema()
            end)

            ctx.state.nativeReplyReturned=false
        else
            ctx.state.nativeCompletePending=true
            ctx.state.nativeCompleteSeen=true
        end
        local serial=ctx.state.nativeCinemaSerial
         
        if ctx.snapshot then pcall(ctx.snapshot,name..'_BEGIN') end
        local began=os.clock()
        local values=pack(pcall(invoke,name,...))
        local finished=os.clock()
        if not retired and ctx.state.alive and ctx.player.Character==character and ctx.state.nativeCinemaSerial==serial then
            if name=='Throw_Resolve' and values[1] and ctx.noteDreamlandResolve then pcall(ctx.noteDreamlandResolve,values[2]) end
            if not values[1] or (type(values[2])=='table' and values[2].Ok==false) then ctx.state.nativeThrowFailed=true end
            if name=='Throw_Complete' then
                ctx.state.nativeCompletePending=false
                ctx.state.nativeReplyReturned=true
                 
                 
                 
                 
                if values[1] and not ctx.state.nativeThrowFailed and fast() and ctx.resolvePetReceipt then
                    local shown,why=pcall(ctx.resolvePetReceipt,false,true)
                    if not shown and ctx.snapshot then pcall(ctx.snapshot,'RECEIPT_ERROR',{reason=why}) end
                end
            elseif not values[1] or (type(values[2])=='table' and values[2].Ok==false) then
                ctx.state.nativeReplyReturned=true
            end
        end
        if ctx.traceReply then pcall(ctx.traceReply,name,began,values,finished) end
        if not values[1] then error(values[2],0) end
        return unpackValues(values,2,values.n)
    end
     
    assert(ctx.state.alive and not ctx.pg:FindFirstChild('ThrowSequence'),'Throw started during setup')
    setTimings(fast())
    extension.Install()
    fx.FadeOut=fadeWrapper
    assert(fx.FadeOut==fadeWrapper,'Final fade assignment rejected')
    fx.FadeIn=fadeInWrapper; revealAPI.Run=revealWrapper; hudAPI.SetGameplayVisible=hudWrapper
    assert(fx.FadeIn==fadeInWrapper and revealAPI.Run==revealWrapper and hudAPI.SetGameplayVisible==hudWrapper,'Cinema presentation assignment rejected')
    if vignetteWrapper then
        fx.SetVignette=vignetteWrapper
        assert(fx.SetVignette==vignetteWrapper,'Vignette assignment rejected')
    end
    remotes.Invoke=invokeWrapper
    assert(remotes.Invoke==invokeWrapper,'Completion observer assignment rejected')
    installed=true
    if ctx.snapshot then pcall(ctx.snapshot,'SPEED_READY') end
end
function ctx.updateCinemaSpeed()
    if retired or not ctx.state.alive then return end
    if installed then
         
         
        if ctx.state.cinemaPending or ctx.state.nativeCinemaActive or ctx.state.throwViewArmed then return end
        local ok,err=pcall(setTimings,fast())
        if not ok then
            restore(); retryAt=os.clock()+30
            if ctx.snapshot then pcall(ctx.snapshot,'SPEED_ERROR',{reason=err}) end
        end
        return
    end
    if os.clock()<retryAt then return end
    if ctx.state.cinemaPending or ctx.state.nativeCinemaActive or ctx.pg:FindFirstChild('ThrowSequence') then return end
    if ctx.env and type(ctx.env.ClipperHubCinemaSpeedTestStop)=='function' then return end
    retryAt=os.clock()+30
    local ok,err=pcall(setup)
    if not ok then
        restore()
        if ctx.snapshot then pcall(ctx.snapshot,'SPEED_ERROR',{reason=err}) end
         
    end
end
table.insert(ctx.disposers,function() retired=true; restore() end)
ctx.updateCinemaSpeed()
end


 
 
MODULES.presentation = function(ctx)
local baseline, expiresAt, preview
local receiptReported=false
local TweenService=ctx.services.TweenService
local receiptSerial,tweens,tweenConnections=0,{},{}
local exiting=false
local receiptSeconds,exitSeconds=5,0.2
local receiptScale=0.45
local gui = Instance.new("ScreenGui")
local cleanupPresentation
table.insert(ctx.disposers,function()
    if cleanupPresentation then cleanupPresentation() else gui:Destroy() end
end)
gui.Name,gui.ResetOnSpawn,gui.IgnoreGuiInset = "ClipperHub_PetReceipt",false,true
gui.DisplayOrder = 99999  
 
 
gui.Parent = ctx.pg
local function label(parent,text,x,y,w,h)
    local obj = Instance.new("TextLabel",parent)
    obj.Position,obj.Size = UDim2.fromOffset(x,y),UDim2.fromOffset(w,h)
    obj.BackgroundTransparency,obj.TextColor3,obj.TextSize = 1,Color3.fromRGB(230,235,245),20
    obj.Text,obj.TextWrapped,obj.Active = text,true,false
    obj.Font = Enum.Font.BuilderSans
    obj.TextStrokeTransparency=1
    return obj
end
local function round(obj,radius)
    Instance.new("UICorner",obj).CornerRadius=UDim.new(0,radius)
end
local restPosition=UDim2.new(1,-20,1,-24)
local toast = Instance.new("CanvasGroup",gui)
toast.Name,toast.Size = "PetReceipt",UDim2.fromOffset(480,248)
toast.AnchorPoint,toast.Position = Vector2.new(1,1),restPosition
toast.BackgroundTransparency,toast.Visible,toast.Active = 1,false,false
toast.GroupTransparency=1
local scale=Instance.new("UIScale",toast); scale.Scale=1
local shadow=Instance.new("Frame",toast)
shadow.Name,shadow.Position,shadow.Size="Shadow",UDim2.fromOffset(4,8),UDim2.fromOffset(472,236)
shadow.BackgroundColor3,shadow.BackgroundTransparency=Color3.fromRGB(0,0,0),0.72
shadow.BorderSizePixel,shadow.Active=0,false; round(shadow,14)
local body=Instance.new("Frame",toast)
body.Name,body.Position,body.Size="Surface",UDim2.fromOffset(4,0),UDim2.fromOffset(472,236)
body.BackgroundColor3,body.BackgroundTransparency=Color3.fromRGB(7,17,30),0.08
body.BorderSizePixel,body.Active=0,false; round(body,12)
local border=Instance.new("UIStroke",body)
border.Color,border.Transparency,border.Thickness=Color3.fromRGB(57,169,255),0.4,1
local surfaceGradient=Instance.new("UIGradient",body)
surfaceGradient.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(205,215,235))
surfaceGradient.Rotation=90
local caption=label(body,"ANIMAL RECEIVED",18,10,250,28)
caption.Font,caption.TextXAlignment=Enum.Font.BuilderSansMedium,Enum.TextXAlignment.Left
caption.TextColor3=Color3.fromRGB(87,185,255)
local brand=label(body,"CLIPPERHUB",282,10,172,28)
brand.TextColor3,brand.TextXAlignment=Color3.fromRGB(148,168,192),Enum.TextXAlignment.Right
local tile=Instance.new("Frame",body)
tile.Name,tile.Position,tile.Size="PetVisual",UDim2.fromOffset(16,54),UDim2.fromOffset(120,152)
tile.BackgroundColor3,tile.BackgroundTransparency=Color3.fromRGB(26,61,91),0.4
tile.BorderSizePixel,tile.Active=0,false; round(tile,9)
local image = Instance.new("ImageLabel",tile)
image.Position,image.Size = UDim2.fromOffset(4,4),UDim2.fromOffset(112,144)
image.BackgroundTransparency,image.Visible = 1,false
image.ScaleType=Enum.ScaleType.Fit
local fallback = label(tile,"PET",4,4,112,144)
fallback.TextColor3=Color3.fromRGB(139,151,176)
local name = label(body,"",156,50,298,30)
name.Name,name.Font="AnimalName",Enum.Font.BuilderSansBold
name.TextWrapped,name.TextTruncate=false,Enum.TextTruncate.AtEnd
local mutationCaption=label(body,"Mutation",156,88,92,30)
mutationCaption.TextColor3,mutationCaption.TextXAlignment=Color3.fromRGB(156,166,187),Enum.TextXAlignment.Left
local mutation = label(body,"",252,88,202,30)
mutation.Name,mutation.Font="Mutation",Enum.Font.BuilderSansBold
local mutationGradient=Instance.new("UIGradient",mutation)
mutationGradient.Enabled=false
mutationGradient.Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(255,119,138)),
    ColorSequenceKeypoint.new(0.2,Color3.fromRGB(255,219,108)),
    ColorSequenceKeypoint.new(0.4,Color3.fromRGB(104,239,161)),
    ColorSequenceKeypoint.new(0.6,Color3.fromRGB(98,208,255)),
    ColorSequenceKeypoint.new(0.8,Color3.fromRGB(186,147,255)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(255,119,194))})
local income = label(body,"",156,124,298,30)
income.Name,income.Font="Income",Enum.Font.BuilderSansBold
income.TextColor3=Color3.fromRGB(140,246,109)
local details = label(body,"",156,160,298,64)
details.Name,details.TextColor3="Details",Color3.fromRGB(160,171,192)
for _,obj in ipairs({name,mutation,income,details}) do obj.TextXAlignment = Enum.TextXAlignment.Left end
local track=Instance.new("Frame",body)
track.Name,track.Position,track.Size="LifetimeTrack",UDim2.fromOffset(18,228),UDim2.fromOffset(436,2)
track.BackgroundColor3,track.BackgroundTransparency,track.BorderSizePixel=Color3.fromRGB(255,255,255),0.94,0
local progress=Instance.new("Frame",track)
progress.Name,progress.Size,progress.BorderSizePixel="Lifetime",UDim2.new(1,0,1,0),0
progress.Active=false
local colors={normal=Color3.fromRGB(221,229,245),gold=Color3.fromRGB(255,211,84),
    diamond=Color3.fromRGB(91,182,255),emerald=Color3.fromRGB(77,226,146),
    ruby=Color3.fromRGB(255,100,120),rainbow=Color3.fromRGB(190,156,255)}
ctx.view.petReceipt = toast
ctx.view.petReceiptVisual,ctx.view.petReceiptProgress=tile,progress
ctx.view.petReceiptMutation,ctx.view.petReceiptIncome=mutation,income
local enabledConnection=gui:GetPropertyChangedSignal("Enabled"):Connect(function()
    if ctx.state.alive and toast.Visible and not gui.Enabled then gui.Enabled=true end
end)

local function tools()
    local out = {}
    for _,host in pairs({ctx.player:FindFirstChild("Backpack"),ctx.player.Character}) do
        if host then
            for _,obj in ipairs(host:GetChildren()) do
                if obj:IsA("Tool") then
                    local id = obj:GetAttribute("AnimalId")
                    if id ~= nil then out[tostring(id)] = obj end
                end
            end
        end
    end
    return out
end
local function clearPreview()
    if preview then preview:Destroy(); preview = nil end
    image.Visible,fallback.Visible = false,true
end
local function cancelAnimations()
    receiptSerial=receiptSerial+1
     
    for _,connection in ipairs(tweenConnections) do connection:Disconnect() end
    tweenConnections={}
    for _,animation in ipairs(tweens) do animation:Cancel(); animation:Destroy() end
    tweens={}
end
local function animate(object,seconds,style,direction,goals,completed,repeats)
    local animation=TweenService:Create(object,TweenInfo.new(seconds,style,direction,repeats or 0),goals)
    table.insert(tweens,animation)
    if completed then
        local serial=receiptSerial
        table.insert(tweenConnections,animation.Completed:Connect(function(playback)
            if playback==Enum.PlaybackState.Completed and serial==receiptSerial and ctx.state.alive then completed() end
        end))
    end
    animation:Play()
end
local function hideReceipt()
    cancelAnimations()
    toast.Visible,exiting,expiresAt=false,false,nil
    clearPreview()
end
local function dismissReceipt()
    if not toast.Visible or exiting then return end
    cancelAnimations(); exiting=true
    animate(scale,exitSeconds,Enum.EasingStyle.Quad,Enum.EasingDirection.In,{Scale=receiptScale*0.98})
    animate(toast,exitSeconds,Enum.EasingStyle.Quad,Enum.EasingDirection.In,
        {Position=UDim2.new(1,8,1,-24),GroupTransparency=1},hideReceipt)
end
local function revealReceipt(system)
    exiting=false
    toast.Position,toast.GroupTransparency,toast.Visible=UDim2.new(1,24,1,-24),1,true
    gui.Enabled=true
    local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    receiptScale=viewport and math.clamp(math.min(0.45,(viewport.X-40)/480,(viewport.Y-48)/248),0.25,0.45) or 0.45
    scale.Scale=receiptScale*0.97
    progress.Size=UDim2.new(1,0,1,0)
    mutationGradient.Rotation=0
    mutationGradient.Enabled=system:lower()=="rainbow"
    if mutationGradient.Enabled then
        mutation.TextColor3=Color3.fromRGB(255,255,255)
        animate(mutationGradient,3.6,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,{Rotation=360},nil,-1)
    end
    animate(toast,0.32,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,{Position=restPosition,GroupTransparency=0})
    animate(scale,0.32,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,{Scale=receiptScale})
     
    local holdSeconds=receiptSeconds-exitSeconds
    animate(progress,holdSeconds,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,{Size=UDim2.new(0,0,1,0)},dismissReceipt)
    expiresAt=os.clock()+holdSeconds
end
local function petImage(tool)
    clearPreview()
     
    if type(tool.TextureId) == "string" and tool.TextureId ~= "" then
        image.Image,image.Visible,fallback.Visible = tool.TextureId,true,false
        return "tool_icon"
    end
     
    local descendants = tool:GetDescendants()
    if #descendants > 400 then return "model_too_large" end
    local clone
    local ok,err = pcall(function()
        preview = Instance.new("ViewportFrame",tile)
        preview.Position,preview.Size = image.Position,image.Size
        preview.BackgroundTransparency = 1
        local world = Instance.new("WorldModel",preview)
        local model = Instance.new("Model",world)
        clone = assert(tool:Clone(),"Pet Tool cannot be cloned")
        local parts = 0
        for _,obj in ipairs(clone:GetDescendants()) do
            if obj:IsA("LuaSourceContainer") or obj:IsA("Sound") or obj:IsA("ParticleEmitter")
                or obj:IsA("Trail") or obj:IsA("Beam") then obj:Destroy()
            elseif obj:IsA("BasePart") then
                parts = parts+1
                obj.Anchored,obj.CanCollide = true,false
            end
        end
        if parts == 0 then clone:Destroy(); error("No pet geometry") end
        clone.Parent = model
        local cf,size = model:GetBoundingBox()
        local camera = Instance.new("Camera",preview)
        camera.FieldOfView = 35
        local distance = math.max(size.X,size.Y,size.Z,0.1)/math.tan(math.rad(17.5))
        camera.CFrame = CFrame.new(cf.Position+Vector3.new(distance*0.7,distance*0.4,distance),cf.Position)
        preview.CurrentCamera = camera
        fallback.Visible = false
    end)
    if not ok then
        if clone then clone:Destroy() end
        clearPreview(); return "unavailable: " .. tostring(err)
    end
    return "tool_model"
end
local function compact(n)
    if type(n) ~= "number" then return "?" end
    local units = {"","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc",
        "Ud","Dd","Td","Qad","Qid","Sxd","Spd","Ocd","Nod","Vg"}
    local i = 1
    while n >= 1000 and i < #units do n,i = n/1000,i+1 end
    return string.format("%.3g",n) .. units[i]
end
function ctx.showPetReceipt(tool)
    local data = tool:GetAttributes()
    if data.AnimalId == nil then return end
    cancelAnimations()
    name.Text = tool.Name ~= "" and tool.Name or tostring(data.AnimalName or "Animal")
    local system = data.Mutation
     
    if system == nil or system == "" then system = "Normal" end
    if tostring(system):lower() == "emeral" then system = "Emerald" end
    system=tostring(system)
    mutation.Text = system
    mutation.TextColor3=colors[system:lower()] or colors.normal
    progress.BackgroundColor3=colors[system:lower()] or colors.normal
    income.Text = "Income: $" .. compact(data.Income) .. "/s"
    details.Text = "Rarity: " .. tostring(data.Rarity or "?")
        .. "\nWeight: " .. tostring(data.Weight or "?")
        .. " | Size: x" .. tostring(data.SizeMult or "?")
    local visual = petImage(tool)
    revealReceipt(system)
    ctx.state.lastPetReceipt = {id=tostring(data.AnimalId),name=name.Text,mutation=tostring(system),
        income=data.Income,visual=visual}
end
function ctx.capturePetReceiptBaseline(reset)
    if baseline and not reset then return end
    baseline = {}
    receiptReported=false
    for id in pairs(tools()) do baseline[id] = true end
end
function ctx.hasPetReceiptBaseline() return baseline~=nil end
function ctx.discardPetReceiptBaseline() baseline=nil; receiptReported=false end
function ctx.beginThrowPresentation() ctx.capturePetReceiptBaseline(false) end
function ctx.updateThrowPresentation()
    if ctx.updateCinemaView then ctx.updateCinemaView() end
    if toast.Visible then
        if not ctx.state.alive then hideReceipt()
        elseif expiresAt and os.clock()>=expiresAt then dismissReceipt() end
    end
end
function ctx.resolvePetReceipt(final,allowStopped)
    if not baseline or not ctx.state.alive or (not ctx.state.running and not allowStopped) then return false end
    if receiptReported then
        if final then baseline=nil; receiptReported=false end
        return true
    end
    local reward,count = nil,0
    for id,obj in pairs(tools()) do
        if not baseline[id] then reward,count = obj,count+1 end
    end
     
    local income=reward and reward:GetAttribute("Income")
    local ready=count==1 and type(income)=="number" and income==income and income>=0 and income<math.huge
    if ready then ctx.showPetReceipt(reward); receiptReported=true
        if ctx.snapshot then pcall(ctx.snapshot,'PET_RECEIVED') end
    end
    if final then baseline=nil; receiptReported=false end
    return ready
end
function ctx.finishThrowPresentation()
    if ctx.releaseCinemaView and not ctx.state.nativeCinemaActive then ctx.releaseCinemaView(true) end
    if not ctx.state.nativeCinemaActive then ctx.state.throwSpeedMode=nil end
    ctx.resolvePetReceipt(true,ctx.state.throwCommitted==true or ctx.state.throwDraining==true)
end
function ctx.stopThrowPresentation()
    if ctx.releaseCinemaView and not ctx.state.nativeCinemaActive then ctx.releaseCinemaView(false) end
    hideReceipt()
     
end
cleanupPresentation=function()
    enabledConnection:Disconnect()
    hideReceipt(); gui:Destroy()
end
end


 
 
MODULES.pet_observer = function(ctx)
local session
if ctx.observeThrowAimView then ctx.observeThrowAimView() end
local containers,attributes={},{}
local function markChanged()
    if session then session.dirty=true; session.changedAt=os.clock() end
end
local function clearAttributes()
    for _,list in pairs(attributes) do for _,connection in ipairs(list) do connection:Disconnect() end end
    attributes={}
end
local function added(tool)
    if not session or not tool:IsA("Tool") then return end
    markChanged()
    if attributes[tool] then return end
    local count=0; for _ in pairs(attributes) do count=count+1 end
    if count>=8 then return end  
    local list={}
    for _,name in ipairs({"AnimalId","AnimalName","Income","Mutation","Rarity","Weight","SizeMult"}) do
        table.insert(list,tool:GetAttributeChangedSignal(name):Connect(markChanged))
    end
    attributes[tool]=list
end
local function removed(tool)
    if tool:IsA("Tool") then markChanged() end
    local list=attributes[tool]
    if list then
        for _,connection in ipairs(list) do connection:Disconnect() end
        attributes[tool]=nil
    end
end
local function bind(key,host)
    local old=containers[key]
    if old and old.host==host then return end
    if old then for _,connection in ipairs(old.connections) do connection:Disconnect() end end
    containers[key]=nil
    if host then
        containers[key]={host=host,connections={host.ChildAdded:Connect(added),host.ChildRemoved:Connect(removed)}}
    end
end
local function start(reset,via)
    clearAttributes()
    ctx.capturePetReceiptBaseline(reset)
    session={startedAt=os.clock(),dirty=true,changedAt=os.clock(),via=via}
end
local function close(final)
    if final then ctx.resolvePetReceipt(true,true) else ctx.discardPetReceiptBaseline() end
    clearAttributes(); session=nil
end
function ctx.noteNativeThrowReceipt()
    if not ctx.state.alive then return end
    if not session then start(false,"native Resolve") end
    session.cinema=true
end
function ctx.cancelUnacceptedThrowObservation()
    if session then close(false) end
end
bind("bag",ctx.player:FindFirstChild("Backpack"))
bind("character",ctx.player.Character)
table.insert(ctx.connections,ctx.player.ChildAdded:Connect(function(obj)
    if obj:IsA("Backpack") then bind("bag",obj); markChanged() end
end))
table.insert(ctx.connections,ctx.player.ChildRemoved:Connect(function(obj)
    if containers.bag and containers.bag.host==obj then bind("bag",nil); markChanged() end
end))
table.insert(ctx.connections,ctx.player.CharacterAdded:Connect(function(character)
    if session then close(false) end  
    bind("character",character); markChanged()
end))
 
 
table.insert(ctx.connections,ctx.services.UIS.InputBegan:Connect(function(input,processed)
     
     
     
    if not ctx.state.alive or processed then return end
    if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
    if ctx.state.cinemaPending or ctx.cinemaPrompt() or (session and session.cinema) then return end
    if ctx.visible(ctx.ui("ThrowSequence.Meter.Bar")) then
        if ctx.captureThrowView then ctx.captureThrowView(true) end
        if not processed and input.Position and ctx.armThrowView then ctx.armThrowView() end
        if not session then start(true,"meter input") else ctx.capturePetReceiptBaseline(true) end
         
         
        session.cinema=true; session.sawMeter=true
    end
end))
function ctx.observePetReceipt()
    if not ctx.state.alive then return end
    if ctx.updateThrowAimView then ctx.updateThrowAimView() end
    local now=os.clock()
    local meter=ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
    local prompt=ctx.cinemaPrompt()
    local hud=ctx.visible(ctx.ui("HUD.RightSideButtons.AnimalsButton"))
    if meter and not prompt and not ctx.state.cinemaPending and not (session and session.cinema) then
        if ctx.captureThrowView then ctx.captureThrowView(true) end
        if not session then start(true,"meter") end
        session.sawMeter=true; session.hudAt=nil
         
        if session.dirty then ctx.capturePetReceiptBaseline(true); session.dirty=false end
        return
    end
    if not session and ctx.state.cinemaPending and ctx.hasPetReceiptBaseline() then
        start(false,"existing automatic throw")
    end
    if not session then return end
    if prompt or ctx.state.cinemaPending or not hud then session.cinema=true end
     
     
     
     
    if session.cinema and not hud and session.sawMeter and (not meter or prompt)
        and ctx.beginNativeCinema then ctx.beginNativeCinema() end
    if session.cinema and session.dirty and now-session.changedAt>=0 then  
        session.dirty=false
        if ctx.resolvePetReceipt(false,true) then clearAttributes() end
    end
     
     
    if hud and not meter and not prompt and not ctx.state.nativeCinemaActive and not ctx.state.throwViewArmed
        and not ctx.state.throwCommitted and not ctx.state.nativeCompletePending and ctx.state.nativeReplyReturned~=false then
        session.hudAt=session.hudAt or now
        if now-session.hudAt>=1 and (not session.dirty or now-session.changedAt>=0.35) then
            if session.cinema then close(true)
            else close(false) end  
        end
    else session.hudAt=nil end
    if session and now-session.startedAt>180 then

         
        close(false)
    end
end
function ctx.petReceiptCinemaActive() return session and session.cinema==true or false end
table.insert(ctx.disposers,function()
    clearAttributes()
    for _,record in pairs(containers) do for _,connection in ipairs(record.connections) do connection:Disconnect() end end
    containers={}; session=nil
end)
end


 
 
MODULES.throw = function(ctx)
local RunService = ctx.services.RunService
local cfg = ctx.cfg
local function cinemaPrompt(...) return ctx.cinemaPrompt(...) end
local function doThrow(...) return ctx.doThrow(...) end
local function enterThrowArea(...) return ctx.enterThrowArea(...) end
local function find(...) return ctx.find(...) end
local function finishThrowCinema(...) return ctx.finishThrowCinema(...) end
local function move(...) return ctx.move(...) end
local function rootPart(...) return ctx.rootPart(...) end
local function say(...) return ctx.say(...) end
local function stopTraining(...) return ctx.stopTraining(...) end
local function ui(...) return ctx.ui(...) end
local function visible(...) return ctx.visible(...) end
local function waitFor(...) return ctx.waitFor(...) end

local walking
local function meterObject()
    local bar = ui("ThrowSequence.Meter.Bar")
    return visible(bar) and bar or nil
end
function ctx.cancelThrowApproach()
    local own = walking
    walking = nil
     
    if own and own.root.Parent==ctx.player.Character and not own.root.Anchored
        and not ctx.state.cinemaPending and not ctx.state.nativeCinemaActive and not ctx.state.throwViewArmed
        and not meterObject() and not cinemaPrompt() then
        pcall(function() own.humanoid:MoveTo(own.root.Position) end)
    end
end
function ctx.throwEntryDiagnostics()
    local s = ctx.state.throwEntryStats
    if not s then return {"No throw approach recorded"} end
    return {"phase=" .. s.phase .. " attempts=" .. s.attempts .. " commands=" .. s.commands
        .. " rebounds=" .. s.rebounds .. " meterDrops=" .. s.meterDrops .. " staged=" .. tostring(s.staged),
        "position=" .. tostring(s.position) .. " readyWait="..string.format("%.2f",s.readyWait or 0)
            .." elapsed=" .. string.format("%.2f",(s.finished or os.clock())-s.started)}
end
function ctx.enterThrowArea(overallDeadline)
    local stats = {phase="prepare",attempts=0,commands=0,rebounds=0,meterDrops=0,
        staged=false,started=os.clock()}
    ctx.state.throwEntryStats = stats
    local deadline = math.min(overallDeadline or math.huge,os.clock()+40)
    local originalCharacter = ctx.player.Character
    local function guard()
        if ctx.state.nativeCinemaActive or ctx.state.throwViewArmed then
            walking=nil
            error('Game throw owns the character; defer approach',0)
        end
        if not ctx.actionActive("Throw") then error("Throw stopped",0) end
        if ctx.player.Character ~= originalCharacter then error("Character changed during throw approach",0) end
        local root = rootPart()
        local humanoid = assert(root.Parent:FindFirstChildOfClass("Humanoid"),"Humanoid unavailable")
        stats.position = root.Position
        return root,humanoid
    end
    local function distance(a,b)
        local d = a-b
        return Vector2.new(d.X,d.Z).Magnitude
    end
    local function locked(part,humanoid)
        return part.Anchored or humanoid.PlatformStand or humanoid.Sit
            or (type(humanoid.WalkSpeed)=="number" and humanoid.WalkSpeed<=0)
    end
    local meterAt,meterBar
    local function presentation()
        if cinemaPrompt() or ctx.state.cinemaPending then walking=nil; return "cinema" end
        local bar=meterObject()
        if bar then
            walking=nil
            if meterBar~=bar then meterBar,meterAt=bar,os.clock() end
            stats.phase="confirm_meter"
            if os.clock()-meterAt>=0.2 then return "meter" end
            return "waiting_meter"
        end
        if meterAt then
            stats.meterDrops=stats.meterDrops+1

            meterBar,meterAt=nil,nil
            return "lost_meter"
        end
    end
     
     
     
     
    local function settle(readyAt,phase)
        ctx.cancelThrowApproach()
        local previous,stableAt
        while os.clock()<deadline do
            local part,humanoid=guard()
            local state=presentation()
            if state=="meter" or state=="cinema" then return state end
            if not state and not locked(part,humanoid) then
                if not previous or distance(part.Position,previous)>0.15 or math.abs(part.Position.Y-previous.Y)>0.2 then
                    stableAt=os.clock()
                end
                stableAt=stableAt or os.clock()
                stats.phase=phase
                if os.clock()>=readyAt and os.clock()-stableAt>=0.25 then return "ready" end
            else stableAt=nil end
            previous=part.Position
            task.wait(0.05)
        end
        return "timeout"
    end
    local function run()
        local readyAt=math.max(ctx.state.lastThrowCompletedAt or -math.huge,
            ctx.state.lastNativeReturnedAt or -math.huge)+0  
        stats.readyWait=math.max(0,readyAt-os.clock())
        if stats.readyWait>0 then
            say("Waiting for the next throw...")

        end
        local result=settle(readyAt,"waiting_character")
        if result=="meter" or result=="cinema" then return result end
        assert(result=="ready","Throw character did not settle before entry deadline")
        local root = guard()
        local line = find(workspace,"StarterArea.CrossLine")
        local lineZ = -40
        if line then
            local part = line:IsA("BasePart") and line or line:FindFirstChildWhichIsA("BasePart",true)
            if part then lineZ = part.Position.Z end
        end
         
        local target = Vector3.new(cfg.ThrowX,cfg.ThrowY,math.min(cfg.ThrowZ,lineZ-3))
        local approach = Vector3.new(target.X,target.Y,math.max(lineZ+7,target.Z+7))
        if (distance(root.Position,approach)>20 and distance(root.Position,target)>20)
            or math.abs(root.Position.Y-approach.Y)>10 then
            say("Teleporting outside throw line...")
            move(approach,0)
            stats.staged = true
            result=settle(os.clock(),"settling_teleport")
            if result=="meter" or result=="cinema" then return result end
            assert(result=="ready","Throw staging position did not settle")
        end
         
         
        local function walk(goal,outside,seconds)
            local untilAt = math.min(deadline,os.clock()+seconds)
            local lastCommand,lastDistance,arrivedAt,progressAt = -math.huge,nil,nil,os.clock()
            while os.clock()<untilAt do
                local part,humanoid = guard()
                local state=presentation()
                if state=="meter" or state=="cinema" then return state end
                if state=="lost_meter" then return "rebound" end
                if state=="waiting_meter" then
                     
                     
                else
                    if locked(part,humanoid) then
                        stats.phase = "waiting_character"
                    else
                        stats.phase = outside and "walk_outside" or "walk_inside"
                        local d = distance(part.Position,goal)
                        if lastDistance and d>lastDistance+2 then
                            stats.rebounds = stats.rebounds+1

                            ctx.cancelThrowApproach()
                            return "rebound"
                        end
                        if not lastDistance or d<lastDistance-0.05 then progressAt=os.clock() end
                         
                         
                         
                        local arrived=d<=(outside and 2 or 0.9)
                        if arrived then
                            arrivedAt = arrivedAt or os.clock()
                            ctx.cancelThrowApproach()
                            if outside and part.Position.Z>=lineZ+2 and os.clock()-arrivedAt>=0.25 then
                                return "outside"
                            end
                            if not outside and os.clock()-arrivedAt>=1.25 then return "retry" end
                        else arrivedAt=nil end
                        if not arrived and (os.clock()-lastCommand>=0.75
                            or (os.clock()-progressAt>=0.35 and os.clock()-lastCommand>=0.35)) then
                            walking = {root=part,humanoid=humanoid}
                            humanoid:MoveTo(goal)
                            lastCommand = os.clock(); stats.commands=stats.commands+1
                        end
                        lastDistance = d
                    end
                end
                task.wait(0.05)
            end
            ctx.cancelThrowApproach()
            return "retry"
        end
        local needsOutside = root.Position.Z<lineZ+1.5
        for attempt=1,5 do
            guard()
            if os.clock()>=deadline then break end
            stats.attempts = attempt
            if needsOutside or attempt>1 then

                result=settle(os.clock()+(attempt>1 and math.min(2.4,0.6*2^(attempt-2)) or 0),"waiting_reentry")
                if result=="meter" or result=="cinema" then return result end
                if result=="ready" then result=walk(approach,true,3.5) end
                if result=="meter" or result=="cinema" then return result end
            else result="outside" end
             
             
            if result=="outside" then
                say(attempt==1 and "Walking to throw area..." or "Re-entering throw area (" .. attempt .. "/5)...")
                result = walk(target,false,4.5)
                if result=="meter" or result=="cinema" then return result end
            end
        end
        stats.phase = "timeout"

        error("Throw area did not accept entry after bounded walking retries",0)
    end
    local ok,result = xpcall(run,debug.traceback)
    stats.finished = os.clock()
    if not ok then ctx.cancelThrowApproach(); error(result,0) end
    walking = nil
    stats.phase = result

    return result
end
table.insert(ctx.disposers,ctx.cancelThrowApproach)
local function runThrow()
     
    if cinemaPrompt() then finishThrowCinema(); return end
    ctx.state.cinemaContinueSerial = 0
    ctx.state.cinemaInterrupted = false
    ctx.state.cinemaObserved = false
    stopTraining()
    if ctx.prepareNativeThrow then ctx.prepareNativeThrow() end
    if ctx.updateCinemaSpeed then ctx.updateCinemaSpeed() end
    if ctx.captureThrowView then ctx.captureThrowView() end
    if ctx.beginThrowApproachView then ctx.beginThrowApproachView() end
    local entryDeadline,tapped = os.clock()+45,false
    for timingAttempt=1,3 do
        local phase = enterThrowArea(entryDeadline)
        if ctx.snapshot then pcall(ctx.snapshot,'THROW_ENTRY',{phase=phase,attempt=timingAttempt}) end
        if phase=="cinema" then finishThrowCinema(); return end
         
        if phase=="meter" and ctx.onThrowMeterOpen then pcall(ctx.onThrowMeterOpen) end
        local bar = ui("ThrowSequence.Meter.Bar")
        say("Timing throw: waiting for +20...")
        local deadline = os.clock()+12
        local blockedReason,lastBlocked
        while ctx.actionActive("Throw") and os.clock()<deadline do
            if ctx.state.cinemaPending or cinemaPrompt() then finishThrowCinema(); return end
             
             
            bar=meterObject()
            if not bar then break end
            local marker = bar:FindFirstChild("Marker")
            local value = marker and marker:FindFirstChild("Text")
             
            local powerText=value and value.Text:gsub("<[^>]*>","")
            local bonus=powerText and tonumber(powerText:match("[+%-]?%d+"))
            if bonus and bonus>=20 then
                local available,reason=true,nil
                if ctx.cinemaPointerAvailable then available,reason=ctx.cinemaPointerAvailable() end
                if available then
                    assert(ctx.actionActive("Throw") and meterObject()==bar,"Throw changed before input")
                    if ctx.snapshot then pcall(ctx.snapshot,'METER_READY',{power=bonus}) end
                    if ctx.beginThrowPresentation then ctx.beginThrowPresentation() end
                    if ctx.captureThrowView then ctx.captureThrowView(true) end
                    if ctx.armThrowView then ctx.armThrowView() end
                    ctx.state.throwCommitted=true
                    local clicked,clickError=pcall(ctx.confirmNativeThrow,'meter')
                    if not clicked then
                        if not ctx.state.nativeCinemaActive then
                            ctx.completeCommittedThrow()
                            if ctx.cancelThrowViewArm then ctx.cancelThrowViewArm() end
                            error(clickError,0)
                        end
                    end
                    tapped = true
                    break
                elseif not lastBlocked or os.clock()-lastBlocked>=2 then
                    blockedReason=reason or 'pointer input in progress'
                    if ctx.snapshot then pcall(ctx.snapshot,'INPUT_BLOCKED',{reason=blockedReason}) end
                    say('Throw waiting: '..blockedReason);lastBlocked=os.clock()
                end
            end
            RunService.RenderStepped:Wait()
        end
        if tapped then break end
        if not ctx.actionActive("Throw") then error("Throw stopped",0) end
        assert(not meterObject(),blockedReason and ('Throw input blocked: '..blockedReason)
            or "No +20 detected; stop and finish throw manually")

        assert(os.clock()<entryDeadline,"Throw entry recovery timed out")
    end
    assert(tapped,"Throw meter kept closing before input; will retry next cycle")
    ctx.state.cinemaPending = true
    ctx.state.throwViewArmed=false
    if not ctx.state.running then ctx.state.cinemaInterrupted = true end
    if ctx.updateThrowPresentation then
        local ok,err=pcall(ctx.updateThrowPresentation)

    end
     
     
    finishThrowCinema()
end
function ctx.doThrow()
    local began=os.clock()
    if ctx.snapshot then pcall(ctx.snapshot,'THROW_BEGIN') end
    local ok,err=xpcall(runThrow,debug.traceback)
    ctx.state.throwPreparing=false
    if ctx.updateCinemaView then pcall(ctx.updateCinemaView) end
    if ctx.snapshot then pcall(ctx.snapshot,ok and 'THROW_END' or 'THROW_ERROR',{elapsed_ms=(os.clock()-began)*1000,reason=not ok and err or nil}) end
    if not ok then error(err,0) end
end
end


 
 
MODULES.equipment = function(ctx)
local buttonPath = "AnimalsPanelGui.AnimalsPanel.Body.Content.EquipBest"
local handledThrow = -1  
local lastUnavailable
local stats = {dispatches=0,lastThrow=0,outcome="waiting_initial_equip"}
ctx.state.equipStats = stats
function ctx.equipmentPending() return ctx.state.completedThrows>handledThrow end

function ctx.equipmentDiagnostics()
    return {
        "mode=initial_then_once_per_completed_throw completedThrows=" .. ctx.state.completedThrows
            .. " handledThrough=" .. handledThrow,
        "dispatches=" .. stats.dispatches .. " lastThrow=" .. stats.lastThrow .. " outcome=" .. stats.outcome,
        "enabled=" .. tostring(ctx.cfg.Equip) .. " running=" .. tostring(ctx.state.running)
            .. " cinemaPending=" .. tostring(ctx.state.cinemaPending),
    }
end

function ctx.doEquip()
    if not ctx.actionActive("Equip")
        or ctx.state.cinemaPending or ctx.cinemaPrompt() then return end
    local throwId = ctx.state.completedThrows
    if throwId <= handledThrow then return end
    local button = ctx.ui(buttonPath)
    local signal, reason = ctx.buttonSignal(button)
    if not signal then
        stats.outcome = "input_unavailable"
        if reason ~= lastUnavailable then lastUnavailable = reason end
        return
    end
     
    handledThrow = throwId
    ctx.state.equippedThroughThrow = throwId
    stats.dispatches,stats.lastThrow = stats.dispatches+1,throwId
    local ok, err = pcall(ctx.clickHidden,button)
    stats.outcome = ok and "input_sent" or "input_error"
end
end


 
 
MODULES.sell_api = function(ctx)
local api,retryAt,calling=nil,0,false
local restoreQuiet
local function readModule(root,name)
    local obj=root and root:FindFirstChild(name)
    assert(obj and obj:IsA("ModuleScript"),"Sell module unavailable")
    local value=require(obj)
    assert(type(value)=="table","Unknown Sell module")
    return value
end
local function libraries()
    if not ctx.state.alive or os.clock()<retryAt then return end
    if api then return api end
    local ok,result=pcall(function()
        local rs=game:GetService("ReplicatedStorage")
        local scripts=ctx.player:FindFirstChild("PlayerScripts")
        local client=scripts and scripts:FindFirstChild("Client")
        local controllers=client and client:FindFirstChild("Controllers")
        local remotes=readModule(rs:FindFirstChild("Shared"),"Remotes")
        local state=readModule(controllers,"ClientState")
        local data=readModule(controllers,"DataController")
        local shop=readModule(controllers,"SellShop")
        assert(type(remotes.Invoke)=="function" and type(data.Get)=="function"
            and type(shop.Open)=="function" and type(shop.IsOpen)=="function","Unknown Sell API")
         
        local economy
        pcall(function()
            local value=readModule(rs:FindFirstChild("Config"),"AnimalEconomy")
            if type(value.Get)=="function" then economy=value end
        end)
        return {remotes=remotes,state=state,data=data,shop=shop,economy=economy}
    end)
    if not ok then retryAt=os.clock()+30; return end
    api=result
    return api
end
function ctx.backgroundSellAvailable() return libraries()~=nil end
function ctx.backgroundSellIdle()
    if not ctx.actionActive("Sell") or ctx.state.throwSessionActive or ctx.state.throwViewArmed
        or ctx.state.throwCommitted or ctx.state.throwDraining or ctx.state.nativeCinemaActive
        or ctx.state.nativeCompletePending or ctx.state.cinemaPending or ctx.cinemaPrompt()
        or ctx.visible(ctx.ui("ThrowSequence.Meter.Bar")) then return false end
    local turn=ctx.cfg.AllInOne and ctx.state.allInOneTurn
    if turn and turn.phase=="throw" and turn.completed<turn.target then return false end
    local lib=libraries()
    if not lib or lib.state.Busy or lib.state.OfflineOpen or lib.state.ProtectedSellOpen
        or lib.state.ShopOpen or lib.state.IndexOpen or lib.state.ExclusiveShopOpen or lib.state.AnimalsOpen then return false end
    local ok,root=pcall(ctx.rootPart)
    return ok and root and not root.Anchored or false
end
function ctx.nativeSellAnimals()
    local lib=libraries()
    if not lib then return end
    local ok,animals=pcall(lib.data.Get,lib.data,"Animals")
    if ok and type(animals)=="table" then return animals end
end
function ctx.invokeSellAll(allowed,before)
    local lib=libraries()
    if not lib or calling or not ctx.backgroundSellIdle() or not allowed() then return nil,"Sale no longer ready" end
     
    local invoke=lib.remotes.Invoke
    if type(invoke)~="function" or not allowed() or not ctx.backgroundSellIdle() then return nil,"Sale changed" end
    calling=true
    local ok,reply=pcall(function()
        if before then before() end
        return invoke("Plot_SellAll")
    end)
    calling=false
    if not ok then return nil,"Sale reply unavailable" end
    if type(reply)~="table" or type(reply.Ok)~="boolean" then return nil,"Unknown sale reply" end
    return reply
end
 
function ctx.nativeAnimalRarity(entry)
    local lib=libraries()
    if not lib or not lib.economy or type(entry)~="table" or entry.ModelName==nil then return end
    local ok,info=pcall(lib.economy.Get,entry.ModelName)
    if ok and type(info)=="table" and type(info.Rarity)=="string" then return info.Rarity end
end
 
function ctx.invokeSellOne(id,allowed,before)
    local lib=libraries()
    if not lib or calling or not ctx.backgroundSellIdle() or not allowed() then return nil,"Sale no longer ready" end
    local invoke=lib.remotes.Invoke
    if type(invoke)~="function" then return nil,"Sale changed" end
    calling=true
    local ok,reply=pcall(function()
        if before then before() end
        return invoke("Plot_SellAnimal",id)
    end)
    calling=false
    if not ok then return nil,"Sale reply unavailable" end
    if type(reply)~="table" or type(reply.Ok)~="boolean" then return nil,"Unknown sale reply" end
    return reply
end
function ctx.withQuietSellShop(action)
    local lib=libraries()
    if not lib or restoreQuiet then return false,"Background Sell unavailable" end
    local ok,wasOpen=pcall(lib.shop.IsOpen)
    if not ok or type(wasOpen)~="boolean" then return false,"Sell shop state unavailable" end
     
     
    if not wasOpen then
        local original=lib.shop.Open
        local wrapper=function() return false end
        restoreQuiet=function()
            pcall(function() if lib.shop.Open==wrapper then lib.shop.Open=original end end)
            restoreQuiet=nil
        end
        local installed=pcall(function() lib.shop.Open=wrapper;assert(lib.shop.Open==wrapper) end)
        if not installed then restoreQuiet();return false,"Background Sell unavailable" end
    end
    local success,err=xpcall(action,debug.traceback)
    if restoreQuiet then restoreQuiet() end
    return success,err
end
table.insert(ctx.disposers,function()
    if restoreQuiet then restoreQuiet() end
    api=nil
end)
end


 
 
MODULES.selling = function(ctx)
local bodyPath="SellShop.SellPanel.Body"
local busy,lastSkip,lastSkipAt=false,nil,-math.huge
local nextAttemptAt,pending=0,nil
local allButton,allLabel,padCache=nil,nil,nil
local lastConfirmPressed,watchedConfirm,confirmConnection
local stats={inputs=0,leftBackpack=0,outcome="idle"}
local nativePlan,nativePending
local nativeReadyAt,nativeReady=0,false
ctx.state.sellStats=stats
 
 
ctx.sellRarities={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret",
    "Divine","Celestial","Eternal","Cosmic","Supreme","Sovereign"}
ctx.sellMutations={"Normal","Gold","Diamond","Emerald","Ruby","Rainbow","Champion","Lucid","Dream"}
local knownRarity,knownMutation={},{}
for _,n in ipairs(ctx.sellRarities) do knownRarity[n]=true end
for _,n in ipairs(ctx.sellMutations) do knownMutation[n]=true end
local function filterOn() return ctx.cfg.SellFilter==true end
 
local bagRarity  
local function passesFilter(entry,id)
    if not filterOn() then return true end
     
     
    local rarity=type(entry.Rarity)=="string" and entry.Rarity or nil
    if not rarity and ctx.nativeAnimalRarity then rarity=ctx.nativeAnimalRarity(entry) end
    if not rarity and id~=nil and bagRarity then rarity=bagRarity(tostring(id)) end
    if not rarity or not knownRarity[rarity] or ctx.cfg["SellR_"..rarity]~=true then return false end
    local mutation=entry.Mutation
    if mutation==nil or mutation=="" then mutation="Normal" end
    if type(mutation)~="string" or not knownMutation[mutation] or mutation=="Dream" then return false end
    if ctx.cfg["SellM_"..mutation]~=true then return false end
    if entry.Dream and ctx.cfg.SellM_Dream~=true then return false end
    return true
end
ctx.sellPassesFilter=passesFilter
local function active()
    return ctx.actionActive("Sell")
        and not ctx.state.cinemaPending and not ctx.cinemaPrompt()
        and not ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
end
local function skip(reason)
    stats.outcome=reason
    if lastSkip~=reason or os.clock()-lastSkipAt>=60 then
        lastSkip,lastSkipAt=reason,os.clock()
        ctx.say("Auto Sell: "..reason)
    end
end
local function text(obj)
    if not obj or not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return "" end
    return ctx.plainText(obj.Text):upper():gsub("%s+"," "):match("^%s*(.-)%s*$")
end
local function isAll(label)
    local value=text(label)
    return value=="SELL ALL" or value:match("^SELL ALL%s*%(")~=nil
end
local function inScope(obj,root)
    while obj do if obj==root then return true end; obj=obj.Parent end
    return false
end
local function resolveAll()
     
    local button=ctx.ui(bodyPath..".Content.Summary.SellAll")
    if not button or not button:IsA("GuiButton") then return end
    if button~=allButton or not inScope(allLabel,button) or not isAll(allLabel) then
        allButton,allLabel=button,nil
        local nodes={button}
        local descendants=button:GetDescendants()
        for i=1,math.min(30,#descendants) do table.insert(nodes,descendants[i]) end
        for _,label in ipairs(nodes) do if isAll(label) then allLabel=label; break end end
    end
    return button,allLabel and tonumber(text(allLabel):match("%(%s*(%d+)%s*%)"))
end
local function confirmButton()
    local control=ctx.ui(bodyPath..".Content.SellAllConfirm")
    if control~=watchedConfirm then
        if confirmConnection then confirmConnection:Disconnect(); confirmConnection=nil end
        watchedConfirm,lastConfirmPressed=control,nil
        if control and control:IsA("GuiObject") then
             
             
            confirmConnection=control:GetPropertyChangedSignal("Visible"):Connect(function()
                if not control.Visible then lastConfirmPressed=nil end
            end)
        end
    end
    if not ctx.visible(control) then lastConfirmPressed=nil; return end
     
     
    local found,hasCancel,displayed
    local nodes={control}
    local descendants=control:GetDescendants()
    for i=1,math.min(96,#descendants) do table.insert(nodes,descendants[i]) end
    for _,node in ipairs(nodes) do
        local value=text(node)
        if ctx.visible(node) then
            local count=tonumber(value:match("^SELL%s+(%d+)%s+ANIMALS?%s+FOR"))
            if count then displayed=(displayed and displayed~=count) and -1 or count end
        end
        if ctx.visible(node) and (value=="CANCEL" or value=="NO") then hasCancel=true end
        if value=="SELL" or value=="CONFIRM" or value=="YES" or isAll(node) then
            local button=node
            while button and button~=control and not button:IsA("GuiButton") do button=button.Parent end
            if button and button:IsA("GuiButton") and ctx.visible(button) and ctx.visible(node) then
                if found and found~=button then return nil,control,displayed end
                found=button
            end
        end
    end
     
     
    if found==control and hasCancel then found=nil end
    return found,control,displayed
end
table.insert(ctx.disposers,function()
    if confirmConnection then confirmConnection:Disconnect(); confirmConnection=nil end
    watchedConfirm,lastConfirmPressed=nil,nil
end)
local function inventory()
    local ids,count,duplicate={},0,false
    local bag=ctx.player:FindFirstChild("Backpack")
    if bag then
        for _,tool in ipairs(bag:GetChildren()) do
            if tool:IsA("Tool") then
                local id=tool:GetAttribute("AnimalId")
                if (type(id)=="string" and id~="") or type(id)=="number" then
                    id=tostring(id)
                    if ids[id] then duplicate=true else count=count+1 end
                    ids[id]=true
                end
            end
        end
    end
    return ids,count,duplicate
end
local function threshold() return ctx.cfg.SellAtCount or 50 end
 
 
local watchedBag,bagConnections,toolConnections,toolIds,idCounts=nil,{},{},{},{}
local bagCount,petToolCount=0,0
 
 
 
bagRarity=function(id)
    local bag=ctx.player:FindFirstChildOfClass("Backpack")
    if not bag then return end
    for _,tool in ipairs(bag:GetChildren()) do
        if tool:IsA("Tool") and tostring(tool:GetAttribute("AnimalId"))==id then
            local r=tool:GetAttribute("Rarity")
            return type(r)=="string" and r or nil
        end
    end
end
 
local function nativeSellable()
    local animals=ctx.nativeSellAnimals and ctx.nativeSellAnimals()
    if not animals then return end
    local n,all=0,0
    for key,entry in pairs(animals) do
        if type(entry)=="table" and not entry.Placed and not entry.Bought then
            all=all+1
            if passesFilter(entry,key) then n=n+1 end
        end
    end
    return n,all
end
function ctx.sellableCount() return nativeSellable() or bagCount end
function ctx.refreshSellCount()
    nativeReadyAt=0
    local label=ctx.view.sellCount
    if not label then return end
    local n,all=nativeSellable()
     
     
    local text="Backpack Pets: "..(all or bagCount).." / "..threshold()
    if filterOn() then text=text.."  •  To Sell: "..(n or 0) end
    label.Text=text
end
function ctx.sellBackpackCount() return bagCount end
local function forget(tool)
    local connection=toolConnections[tool]
    if connection then connection:Disconnect(); toolConnections[tool]=nil end
    local id=toolIds[tool]; toolIds[tool]=nil
    if id then
        petToolCount=petToolCount-1
        idCounts[id]=idCounts[id]-1
        if idCounts[id]==0 then idCounts[id]=nil; bagCount=bagCount-1 end
    end
end
local function readId(tool)
    local id=tool:GetAttribute("AnimalId")
    if (type(id)=="string" and id~="") or type(id)=="number" then return tostring(id) end
end
local function updateTool(tool)
    local old=toolIds[tool]
    local id=tool.Parent==watchedBag and readId(tool) or nil
    if old==id then return end
    if old then
        petToolCount=petToolCount-1
        idCounts[old]=idCounts[old]-1
        if idCounts[old]==0 then idCounts[old]=nil; bagCount=bagCount-1 end
    end
    toolIds[tool]=id
    if id then
        petToolCount=petToolCount+1
        if not idCounts[id] then idCounts[id]=0; bagCount=bagCount+1 end
        idCounts[id]=idCounts[id]+1
    end
    ctx.refreshSellCount()
end
local function watchTool(tool)
    if not tool:IsA("Tool") or toolConnections[tool] then return end
    toolConnections[tool]=tool:GetAttributeChangedSignal("AnimalId"):Connect(function() updateTool(tool) end)
    updateTool(tool)
end
local function releaseBag()
    for _,connection in ipairs(bagConnections) do connection:Disconnect() end
    for _,connection in pairs(toolConnections) do connection:Disconnect() end
    watchedBag,bagConnections,toolConnections,toolIds,idCounts=nil,{},{},{},{}
    bagCount,petToolCount=0,0
end
local function bindBag(bag)
    if watchedBag==bag then return end
    releaseBag(); watchedBag=bag
    if bag then
        bagConnections[1]=bag.ChildAdded:Connect(watchTool)
        bagConnections[2]=bag.ChildRemoved:Connect(function(tool) forget(tool); ctx.refreshSellCount() end)
        for _,tool in ipairs(bag:GetChildren()) do watchTool(tool) end
    end
    ctx.refreshSellCount()
end
table.insert(ctx.connections,ctx.player.ChildAdded:Connect(function(child)
    if child:IsA("Backpack") then bindBag(child) end
end))
table.insert(ctx.connections,ctx.player.ChildRemoved:Connect(function(child)
    if child==watchedBag then bindBag(ctx.player:FindFirstChildOfClass("Backpack")) end
end))
table.insert(ctx.disposers,releaseBag)
bindBag(ctx.player:FindFirstChildOfClass("Backpack"))
function ctx.sellReady()
    if not active() then return false end
    if ctx.backgroundSellAvailable then
        if os.clock()<nextAttemptAt then return false end
        if os.clock()<nativeReadyAt then return nativeReady end
        nativeReadyAt=os.clock()+0.25
        nativeReady=ctx.backgroundSellAvailable() and nativePlan()~=nil or false
        return nativeReady
    end
    if bagCount<threshold() or petToolCount~=bagCount then return false end
    if os.clock()>=nextAttemptAt then return true end
    local confirm=confirmButton()
    return confirm~=nil and confirm~=lastConfirmPressed
end
local function reconcile(ids)
    if not pending then return end
    local left,remaining=0,false
    for id in pairs(pending) do
        if ids[id] then remaining=true else left=left+1 end
    end
    if left>0 then
        stats.leftBackpack=stats.leftBackpack+left

         
        for id in pairs(pending) do if not ids[id] then pending[id]=nil end end
    end
    if not remaining then pending=nil end
end
local function shopPad()
    local found=ctx.find(workspace,"SellPlace.ActivationCircle")
    if not (found and found:IsA("BasePart")) then padCache=nil; return end

    padCache=found
    return found
end
local function sameIds(a,b)
    for id in pairs(a) do if not b[id] then return false end end
    for id in pairs(b) do if not a[id] then return false end end
    return true
end
nativePlan=function()
    local ids=inventory()
    local animals=ctx.nativeSellAnimals()
    if not animals then return nil,"Waiting for native animal data" end
    local known,eligible,total,all,allCount,raw={},{},0,{},0,{}
    for key,entry in pairs(animals) do
        if type(key)~="string" and type(key)~="number" then return nil,"Unknown animal identity" end
        local id=tostring(key)
        if known[id] or type(entry)~="table" then return nil,"Ambiguous native animal data" end
        known[id]=entry
         
        if not entry.Placed and not entry.Bought then
            all[id]=true;allCount=allCount+1
             
            if passesFilter(entry,key) then eligible[id]=true;raw[id]=key;total=total+1 end
        end
    end
    for id in pairs(ids) do
        if not known[id] or known[id].Placed then return nil,"Backpack/native animal data mismatch" end
    end
    if total==0 then
        return nil,filterOn() and "No pets match the sell filter" or "No Sell All eligible pets; bought animals are kept"
    end
    if allCount<threshold() then return nil,"Waiting for "..threshold().." Backpack pets ("..allCount..")" end
    if ctx.visible(ctx.ui(bodyPath)) then
        local _,displayed=resolveAll()
        local _,modal,quoted=confirmButton()
        if (displayed and displayed~=allCount) or (modal and quoted and quoted~=allCount) then
            return nil,"Shop/native Backpack count mismatch; waiting for replication"
        end
    end
     
     
    if nativePending and nativePending.confirmed then
        for id in pairs(nativePending.ids) do
            if eligible[id] then return nil,"Waiting for confirmed sale replication" end
        end
        nativePending=nil
    end
     
    return {ids=eligible,count=total,eligible=eligible,sellCount=total,keys=raw,single=total~=allCount}
end
local function doNativeSell()
    if not ctx.backgroundSellAvailable() then skip("Background Sell unavailable; waiting"); return end
    if os.clock()<nextAttemptAt then return end
    local plan,why=nativePlan()
    if not plan then skip(why); return end
    local pad=shopPad()
    if not pad then skip("Sell shop pad unavailable");return end
    ctx.closeAnimals();ctx.stopTraining()
    if not active() or not ctx.backgroundSellIdle() then return end
    local fresh=nativePlan()
    if not fresh or not sameIds(fresh.ids,plan.ids) or not sameIds(fresh.eligible,plan.eligible) then
        skip("Backpack changed before sell travel");return
    end
    local root=ctx.rootPart()
    local origin=root.Position
    local destination=pad.Position+Vector3.new(0,2.4,0)
    local moved=false
    local function atShop()
        return ctx.player.Character and ctx.rootPart()==root and shopPad()==pad
            and (root.Position-(pad.Position+Vector3.new(0,2.4,0))).Magnitude<=1
    end
    local function allowed()
        if not active() or not atShop() then return false end
        local current=nativePlan()
        return current and current.count==plan.count and current.sellCount==plan.sellCount
            and sameIds(current.ids,plan.ids) and sameIds(current.eligible,plan.eligible)
    end
    ctx.say("Selling Backpack in background...")
    local ok,err=ctx.withQuietSellShop(function()
        local success,failure=xpcall(function()
            if (root.Position-destination).Magnitude>1 then moved=true;ctx.move(destination) end
            if plan.single then
                 
                 
                nextAttemptAt=os.clock()+30;nativeReadyAt=0
                local soldIds,soldCount,failed={},0,nil
                for id in pairs(plan.eligible) do
                    local function petAllowed()
                        if not active() or not atShop() then return false end
                        local animals=ctx.nativeSellAnimals()
                        local entry=animals and animals[plan.keys[id]]
                        return type(entry)=="table" and not entry.Placed and not entry.Bought and passesFilter(entry,plan.keys[id])
                    end
                    if petAllowed() then
                        local reply,reason=ctx.invokeSellOne(plan.keys[id],petAllowed,function() stats.inputs=stats.inputs+1 end)
                        if not active() then break end
                        if reply and reply.Ok then
                            soldIds[id]=true;soldCount=soldCount+1
                        else
                            failed=reason or tostring(reply and reply.Reason or "Sale not accepted")
                            break
                        end
                        ctx.pause(os.clock()+0.12)
                    end
                end
                if soldCount>0 then
                    stats.serverSold=(stats.serverSold or 0)+soldCount
                    nativePending={ids=soldIds,confirmed=true}
                    stats.outcome="server_confirmed_filtered"
                    ctx.say("Auto Sell: sold "..soldCount.." filtered pets")
                    if not failed then nextAttemptAt=0 end
                end
                if failed then skip(failed) end
                return
            end
            local reply,reason=ctx.invokeSellAll(allowed,function()
                nextAttemptAt=os.clock()+30
                nativeReadyAt=0
                pending={}
                for id in pairs(plan.eligible) do pending[id]=true end
                nativePending={ids=plan.eligible,confirmed=false}
                stats.inputs=stats.inputs+1
            end)
            if not active() then return end
            if not reply or not reply.Ok then
                skip(reason or tostring(reply and reply.Reason or "Sale not accepted"));return
            end
            local sold=reply.Count
            if type(sold)~="number" or sold~=sold or sold%1~=0 or sold<1 or sold>plan.sellCount then
                skip("Sale reply has no matching sold count; waiting for confirmation");return
            end
            stats.serverSold=(stats.serverSold or 0)+sold
            nativePending.confirmed=sold==plan.sellCount
            stats.outcome="server_confirmed"
            ctx.say("Auto Sell: sold "..sold.." pets")
             
             
            for sample=1,40 do
                if not active() or not ctx.backgroundSellIdle() then return end
                local current=inventory();reconcile(current)
                local animals=ctx.nativeSellAnimals()
                local remaining=animals==nil
                local present={}
                if animals then for key in pairs(animals) do present[tostring(key)]=true end end
                for id in pairs(plan.eligible) do
                    if current[id] or present[id] then remaining=true end
                end
                if not remaining then
                    nativePending=nil;nextAttemptAt=0;stats.outcome="sale_confirmed_and_synced";return
                end
                ctx.pause(os.clock()+0.1)
            end
        end,debug.traceback)
         
         
        if moved and active() and ctx.backgroundSellIdle() and ctx.rootPart()==root then ctx.move(origin) end
        if not success then error(failure,0) end
    end)
    if not ok and active() then skip((tostring(err):match("^[^\r\n]+") or "Sale interrupted"):sub(1,160)) end
end
function ctx.sellDiagnostics()
    local button,count=resolveAll()
    local confirm,modal,confirmCount=confirmButton()
    local _,bagCount=inventory()
    local lines={"enabled="..tostring(ctx.cfg.Sell).." mode=ShopSellAll bag="..bagCount.." threshold="..threshold().." displayed="..tostring(count),
        "button="..(button and button:GetFullName() or "missing").." pad="..(padCache and padCache:GetFullName() or "unknown"),
        "inputs="..stats.inputs.." leftBackpack="..stats.leftBackpack.." pending="..tostring(pending~=nil)
            .." retryIn="..math.max(0,nextAttemptAt-os.clock()).." outcome="..stats.outcome,
        "confirmation="..(confirm and confirm:GetFullName() or "no affirmative control")
            .." modal="..tostring(modal~=nil).." displayed="..tostring(confirmCount)
            .." pressed="..tostring(confirm~=nil and confirm==lastConfirmPressed)}
    for _,path in ipairs({".Content.Summary",".Content.SellAllConfirm"}) do
        for _,line in ipairs(ctx.dataSample(ctx.ui(bodyPath..path),5)) do table.insert(lines,line) end
    end
    return lines
end
function ctx.doSell()
    if not active() or busy then return end
    busy=true
    if ctx.backgroundSellAvailable then
        local ok,err=xpcall(doNativeSell,debug.traceback)
        busy=false
        if not ok then error(err,0) end
        return
    end
    local opened,completed=false,false
    local ok,err=xpcall(function()
        local ids,count,duplicate=inventory()
        reconcile(ids)
        if count==0 then nextAttemptAt=0; skip("Backpack has no pets"); return end
        if duplicate then skip("Duplicate Backpack AnimalId; waiting for inventory"); return end
        if count<threshold() then skip("Waiting for "..threshold().." Backpack pets"); return end
        local visibleConfirm=confirmButton()
         
         
        local resumeConfirm=visibleConfirm and visibleConfirm~=lastConfirmPressed
        if os.clock()<nextAttemptAt and not resumeConfirm then skip("Waiting before the next shop attempt"); return end
         
         
        nextAttemptAt=os.clock()+30
        local panel=ctx.ui(bodyPath)
        if not ctx.visible(panel) then
            local pad=shopPad()
            if not pad then skip("Sell shop pad unavailable; open Sell Animals"); return end
            ctx.closeAnimals()
            if not active() then return end
            local _,travelCount,travelDuplicate=inventory()
            if travelDuplicate or travelCount<threshold() then
                skip("Backpack changed before the sell trip"); return
            end
            ctx.say("Going to Sell Animals...")
            ctx.move(pad.Position+Vector3.new(0,2.4,0))
            opened=true
            local deadline=os.clock()+8
            repeat
                if not active() then return end
                panel=ctx.ui(bodyPath)
                if ctx.visible(panel) then break end
                ctx.pause(os.clock()+0.1)
            until os.clock()>=deadline
            if not ctx.visible(panel) then skip("Sell Animals did not open; retrying when ready"); return end
        end
        ctx.pause(os.clock()+0.6)
        if not active() then return end
        local button,displayed=resolveAll()
        local confirm,modal,confirmCount=confirmButton()
        local alreadyConfirm=modal~=nil
        if modal then
            if not confirm then skip("Confirmation is visible but its SELL button is unavailable"); return end
            button=confirm
        end
        ids,count,duplicate=inventory()
        if count<threshold() then skip("Backpack is below the sell limit"); return end
        if not ctx.visible(button) or duplicate or count==0 then skip("SELL ALL button not ready; waiting for the shop"); return end
        local quoted=alreadyConfirm and confirmCount or displayed
        if quoted and quoted~=count then skip("Shop/Backpack count mismatch; waiting for replication"); return end
        local function guard(target,expectedModal)
            return function()
                if not active() or not ctx.visible(ctx.ui(bodyPath)) then return false end
                local current,total,dup=inventory()
                if dup or total~=count or total<threshold() then return false end
                for id in pairs(ids) do if not current[id] then return false end end
                 
                 
                 
                local yes,scope,quote=confirmButton()
                if expectedModal then
                    if scope~=expectedModal or yes~=target then return false end
                    if quote and quote~=total then return false end
                elseif scope then return false end
                local all,fallback=resolveAll()
                if not expectedModal and all~=target then return false end
                if (not expectedModal or not quote) and fallback and fallback~=total then return false end
                return true
            end
        end
        local allowed=guard(button,modal)
        if not allowed() then return end
        pending=ids

        ctx.clickScreenButton(button,allowed,function()
            nextAttemptAt=os.clock()+30
            if alreadyConfirm then lastConfirmPressed=button end
        end)

        stats.inputs=stats.inputs+1; lastSkip=nil

        local confirmed=alreadyConfirm
        local deadline=os.clock()+4
        repeat
            if not active() then return end
            local current,total=inventory()
            if total==0 then
                reconcile(current); completed=true; nextAttemptAt=0
                stats.outcome="backpack_empty_after_sell_all"
                ctx.say("Auto Sell: Backpack is empty.")
                break
            end
            local nextConfirm,nextModal=confirmButton()
             
             
            if not confirmed and nextConfirm and nextConfirm~=button then
                local confirmAllowed=guard(nextConfirm,nextModal)
                if not confirmAllowed() then skip("Confirmation changed or Backpack is below the sell limit"); return end

                ctx.clickScreenButton(nextConfirm,confirmAllowed,function()
                    nextAttemptAt=os.clock()+30; lastConfirmPressed=nextConfirm
                end)
                stats.inputs=stats.inputs+1; confirmed=true
            end
            ctx.pause(os.clock()+0.15)
        until os.clock()>=deadline
        if not completed then
            local current=inventory(); reconcile(current)
            skip("SELL ALL input sent but Backpack is not empty; retry after cooldown")
        end
    end,debug.traceback)
     
    if opened and completed and active() then
        local close=ctx.ui(bodyPath..".Header.CloseButton")
        if ctx.visible(close) then
            local closed,why=pcall(ctx.clickScreenButton,close,active)

        end
    end
    busy=false
    if not ok then error(err,0) end
end
end


 
 
MODULES.purchase_api = function(ctx)
local cache,retryAt,foodRetryAt,calling=nil,0,0,false
local quietRestore
local function finite(n) return type(n)=="number" and n==n and n>=0 and n<math.huge end
local function module(root,name)
    local obj=root and root:FindFirstChild(name)
    assert(obj and obj:IsA("ModuleScript"),"Purchase module unavailable: "..name)
    local value=require(obj)
    assert(type(value)=="table","Unknown purchase module: "..name)
    return value
end
local function libraries(food)
    if not ctx.state.alive or os.clock()<retryAt or (food and os.clock()<foodRetryAt) then return end
    local ok,result=pcall(function()
        if not cache then
            local rs=game:GetService("ReplicatedStorage")
            local scripts=ctx.player:FindFirstChild("PlayerScripts")
            local client=scripts and scripts:FindFirstChild("Client")
            local controllers=client and client:FindFirstChild("Controllers")
            local shared=rs:FindFirstChild("Shared")
            local remotes=module(shared,"Remotes")
            local state=module(controllers,"ClientState")
            assert(type(remotes.Invoke)=="function","Purchase Invoke unavailable")
            cache={rs=rs,controllers=controllers,shared=shared,remotes=remotes,state=state}
        end
        if food and not cache.foods then
            local data=module(cache.controllers,"DataController")
            local shop=module(cache.controllers,"ShopController")
            local foods=module(cache.rs:FindFirstChild("Config"),"FoodsConfig")
            local curve=module(cache.shared,"BalanceCurve")
            assert(type(data.Get)=="function" and type(data.GetPath)=="function"
                and type(shop.Open)=="function" and type(shop.IsOpen)=="function"
                and type(foods.GetAny)=="function" and type(foods.IsLocked)=="function"
                and type(curve.GetItemPrice)=="function","Unknown Food purchase API")
            cache.data,cache.shop,cache.foods,cache.curve=data,shop,foods,curve
        end
        return cache
    end)
    if not ok then
        if cache and food then foodRetryAt=os.clock()+30 else retryAt=os.clock()+30 end
        return
    end
    return result
end
function ctx.backgroundPurchaseAvailable(name) return libraries(name=="Food")~=nil end
function ctx.backgroundPurchaseIdle(name)
    if not ctx.actionActive(name) or ctx.state.throwSessionActive or ctx.state.nativeCinemaActive
        or ctx.state.throwViewArmed or ctx.state.throwCommitted or ctx.state.throwDraining
        or ctx.state.cinemaPending or ctx.cinemaPrompt() or ctx.visible(ctx.ui("ThrowSequence.Meter.Bar")) then return false end
    local turn=ctx.cfg.AllInOne and ctx.state.allInOneTurn
    if turn and turn.phase=="throw" and turn.completed<turn.target then return false end
    local api=libraries(name=="Food")
    if not api or api.state.Busy or api.state.OfflineOpen then return false end
    if name=="Food" and (api.state.IndexOpen or api.state.ExclusiveShopOpen) then return false end
    local ok,root=pcall(ctx.rootPart)
    return ok and root and not root.Anchored or false
end
function ctx.purchaseInRange(position,limit)
    if not position or not finite(limit) or limit<=0 then return false end
    return (ctx.rootPart().Position-position).Magnitude<=limit
end
function ctx.purchaseApproach(position,limit)
    if not finite(limit) or limit<=0 then return end
    local root=ctx.rootPart().Position
    local vertical=root.Y-position.Y
    if math.abs(vertical)>=limit then return end
    local delta=root-position
    local length=math.sqrt(delta.X*delta.X+delta.Z*delta.Z)
    local radius=math.min(5,math.sqrt(limit*limit-vertical*vertical)*0.8)
    local x,z=0,radius
    if length>0.1 then x,z=delta.X/length*radius,delta.Z/length*radius end
    return Vector3.new(position.X+x,root.Y,position.Z+z)
end
local signatures={Plot_UpgradeFence="PlotUpgrade",Stand_Upgrade="Upgrade",Shop_Buy="Food",Shop_Equip="Food"}
function ctx.invokePurchase(name,method,index,allowed,before)
    if signatures[method]~=name or (name~="Food" and index~=nil)
        or (name=="Food" and (not finite(index) or index<1 or index%1~=0)) then return nil,"Unknown purchase signature" end
    local api=libraries(name=="Food")
    if not api or calling or not ctx.backgroundPurchaseIdle(name) or not allowed() then return nil,"Purchase no longer ready" end
     
     
    local invoke=api.remotes.Invoke
    if type(invoke)~="function" or not ctx.backgroundPurchaseIdle(name) or not allowed()
        or not ctx.backgroundPurchaseIdle(name) then return nil,"Purchase changed" end
    calling=true
    local ok,result=pcall(function()
        if before then before() end
        if name=="Food" then return invoke(method,index) end
        return invoke(method)
    end)
    calling=false
    if not ok then return nil,"Purchase reply unavailable" end
    if type(result)~="table" or type(result.Ok)~="boolean" then return nil,"Unknown purchase reply" end
    return result
end
function ctx.nativeFoodPlan()
    if ctx.state.indexFoodOverride then return nil,"Auto Collect Index is using a lower Food" end
    local api=libraries(true)
    if not api then return nil,"Food background API unavailable" end
    local ok,plan,reason=pcall(function()
        local current=api.data:Get("EquippedFood")
        if not finite(current) or current<1 or current%1~=0 then return nil,"Current food data unavailable" end
        local index=current+1
        local item=api.foods.GetAny(index)
        if not item then return nil,"No next Food in catalog" end
        if item.Index~=index or api.foods.IsLocked(index) then return nil,"Next Food is locked or unknown" end
        local owned=api.data:GetPath("OwnedFoods."..index)==true
        local price=owned and 0 or api.curve.GetItemPrice(ctx.player,item)
        local cash=api.data:Get("Money")
        if not finite(price) or (not owned and not finite(cash)) then return nil,"Food price/money unavailable" end
        if not owned and cash<price then return nil,"Insufficient money for next Food" end
        local cards=ctx.ui("FoodShop.Main.Panel.Body.CardsScroll")
        return {current=current,index=index,owned=owned,price=price,cash=cash,budget=cash or 0,
            card=cards and cards:FindFirstChild("Food"..index),cards=cards,native=true}
    end)
    if not ok then return nil,"Food data unavailable" end
    return plan,reason
end
function ctx.nativeFoodState(index)
    local api=libraries(true)
    if not api then return end
    local ok,current,owned=pcall(function()
        return api.data:Get("EquippedFood"),api.data:GetPath("OwnedFoods."..index)==true
    end)
    if ok then return current,owned end
end
function ctx.withQuietFoodShop(action)
    local api=libraries(true)
    if not api or quietRestore then return false,"Food background UI unavailable" end
    local original,wrapper=api.shop.Open
    local ok,wasOpen=pcall(api.shop.IsOpen)
    if not ok or type(wasOpen)~="boolean" then return false,"Food shop state unavailable" end
     
     
    if not wasOpen then
        wrapper=function() return false end
        quietRestore=function()
            pcall(function() if api.shop.Open==wrapper then api.shop.Open=original end end)
            quietRestore=nil
        end
        local installed=pcall(function() api.shop.Open=wrapper;assert(api.shop.Open==wrapper) end)
        if not installed then quietRestore(); return false,"Food background UI unavailable" end
    end
    local success,err=xpcall(action,debug.traceback)
    if quietRestore then quietRestore() end
    return success,err
end
table.insert(ctx.disposers,function()
    if quietRestore then quietRestore() end
    cache=nil
end)
end


 
 
MODULES.upgrade = function(ctx)
local lastSkip
local lastSkipAt = -math.huge
local attemptedPart,attemptedPrice,attemptedUntil
local function skip(reason)
    if reason ~= lastSkip or os.clock()-lastSkipAt >= 60 then
        lastSkip,lastSkipAt = reason,os.clock()
    end
end
local function active()
    return ctx.actionActive("Upgrade")
        and not ctx.state.cinemaPending and not ctx.cinemaPrompt()
        and not ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
end
 
 
function ctx.upgradeDiagnostics()
    local lines = {}
    local area = ctx.find(workspace,"LocalPlotProps.TrainingArea")
    for _, line in ipairs(ctx.dataSample(area,6)) do table.insert(lines,line) end
    for _, gui in ipairs(ctx.attachedGuis(area)) do
        for _, line in ipairs(ctx.dataSample(gui,6)) do
            table.insert(lines,line)
            if #lines >= 12 then break end
        end
        if #lines >= 12 then break end
    end
    for _, line in ipairs(ctx.worldGuiSample(4)) do table.insert(lines,line) end
    return lines
end
function ctx.trainingUpgradeQuote()
    local area = ctx.find(workspace, "LocalPlotProps.TrainingArea")
    local spot = area and area:FindFirstChild("TrainingSpot")
    local part = spot and spot:FindFirstChild("UpgradeButton")
    local prompt = part and part:FindFirstChildOfClass("ProximityPrompt")
    if not (part and part:IsA("BasePart") and prompt and prompt.Enabled) then
        return nil, "Training upgrade prompt unavailable or disabled"
    end
    local function priceIn(scopes)
        local price, source, ambiguous
        for _, scope in ipairs(scopes) do
            for _, obj in ipairs(scope:GetDescendants()) do
                 
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    local value = ctx.currencyAmount(obj.Text)
                    if value and value >= 0 and value < math.huge then
                        if price and value ~= price then ambiguous = true end
                        price, source = value, obj:GetFullName()
                    end
                end
            end
        end
        return price,source,ambiguous
    end
    for _, scope in ipairs({part, spot, area}) do
        local price, source, ambiguous = priceIn({scope})
        if ambiguous then return nil, "Multiple different training prices; cannot select a reliable upgrade cost" end
        if price then return {part=part, prompt=prompt, price=price, source=source} end
    end
     
     
    local price, source, ambiguous = priceIn(ctx.attachedGuis(area))
    if ambiguous then return nil,"Multiple attached training prices; cannot choose a cost" end
    if price then return {part=part,prompt=prompt,price=price,source=source} end
    for _, key in ipairs({"ActionText","ObjectText"}) do
        local value = ctx.currencyAmount(prompt[key] or "")
        if value then return {part=part,prompt=prompt,price=value,source=prompt:GetFullName() .. "." .. key} end
    end
    return nil, "No readable dollar price on the local training sign"
end
local function affordable()
    local quote, reason = ctx.trainingUpgradeQuote()
    if not quote then return nil, reason, "quote" end
    local cash = ctx.money()
    if not cash then return nil, "Cannot read money; no teleport", "money" end
    if cash < quote.price then
        return nil, "Not enough money: cash=" .. cash .. " price=" .. quote.price, "funds"
    end
    return quote
end
function ctx.trainingUpgradeReady()
    local quote=affordable()
    return quote and not (quote.part==attemptedPart and quote.price==attemptedPrice
        and os.clock()<(attemptedUntil or 0)) or false
end
function ctx.doUpgrade()
    if not active() then return end
    local quote, reason, issue = affordable()
    if not quote then
        skip(reason)
        if issue ~= "funds" then ctx.dataIssue("upgrade",reason,ctx.upgradeDiagnostics) end
        return
    end
    if not ctx.trainingUpgradeReady() then return end
    ctx.say("Training upgrade affordable; approaching...")
    ctx.closeAnimals()
    ctx.stopTraining()
    if not active() then return end
     
    quote, reason = affordable()
    if not quote then skip(reason); return end

    if ctx.backgroundPurchaseAvailable and ctx.backgroundPurchaseAvailable("Upgrade") then
        if not ctx.backgroundPurchaseIdle("Upgrade") then return end
        local radius=quote.prompt.MaxActivationDistance
        if type(radius)~="number" or radius<=0 or radius~=radius or radius==math.huge then return end
        local limit=radius*0.9
        if not ctx.purchaseInRange(quote.part.Position,limit) then
            local target=ctx.purchaseApproach(quote.part.Position,limit)
            if not target then return end
            ctx.move(target)
        end
        local function allowed()
            if not active() then return false end
            local fresh=affordable()
            return fresh and fresh.part==quote.part and fresh.prompt==quote.prompt
                and fresh.price==quote.price and fresh.prompt.MaxActivationDistance==radius
                and ctx.purchaseInRange(fresh.part.Position,limit)
        end
        local reply,why=ctx.invokePurchase("Upgrade","Stand_Upgrade",nil,allowed,function()
            attemptedPart,attemptedPrice,attemptedUntil=quote.part,quote.price,os.clock()+30
        end)
        if not active() then return end
        ctx.say(reply and (reply.Ok and "Training upgrade accepted; waiting for updated bar"
            or "Training upgrade: "..tostring(reply.Reason or "not accepted")) or (why or "Waiting for training upgrade"))
        if reply then ctx.pause(os.clock()+0.6) end
        return
    end

    ctx.move(quote.part.Position+Vector3.new(0, 2.4, 3))
    if not active() then return end
    local current
    current, reason = affordable()
    if not current or current.part ~= quote.part then skip(reason or "Upgrade location changed"); return end
    lastSkip = nil
     

    attemptedPart,attemptedPrice,attemptedUntil=current.part,current.price,os.clock()+30
    ctx.tapKey(Enum.KeyCode.E)
    ctx.pause(os.clock()+0.6)
end
end


 
 
MODULES.plot_upgrade = function(ctx)
local nextAttempt=0
local nextPreparation=0
local lastReason
local pending,settlingPrice
local postThrowGate,lastQueuedThrow=nil,0
local maxSign,maxAnchor
local function active()
    return ctx.actionActive("PlotUpgrade")
        and not ctx.state.cinemaPending and not ctx.cinemaPrompt()
        and not ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
end
local function texts(root,hidden)
    local result,queue,head={},{root},1
    while head<=#queue and head<=64 do
        local obj=queue[head]; head=head+1
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if obj.Text~="" and (hidden or ctx.visible(obj)) then result[#result+1]=obj.Text end
        end
        for _,child in ipairs(obj:GetChildren()) do queue[#queue+1]=child end
    end
    return result
end
local function onScreen(button)
    return (ctx.worldButtonOnScreen or ctx.onScreen)(button)
end
local function interactionRange(quote)
    if not quote.sign:IsA("SurfaceGui") then return true end
    local anchor=quote.anchor
    local spot=anchor and anchor:FindFirstChild("UpgradePromptSpot")
    local prompt=spot and spot:FindFirstChild("UpgradePrompt")
    if not anchor or not anchor:IsA("BasePart") or not spot or not spot:IsA("Attachment")
        or not prompt or not prompt:IsA("ProximityPrompt") then return nil,"Plot interaction range unavailable" end
     
     
    local radius=prompt.MaxActivationDistance
    local position=spot.WorldPosition
    if type(radius)~="number" or radius~=radius or radius<=0 or radius==math.huge
        or not position then return nil,"Plot interaction range unavailable" end
    return {position=position,limit=radius*0.9,spot=spot,prompt=prompt}
end
local function inRange(quote)
    local range,why=interactionRange(quote)
    if not range then return false,why end
    if range==true then return true end
    return (ctx.rootPart().Position-range.position).Magnitude<=range.limit,nil,range
end
local function capacity()
    local slots=ctx.ui("PlotUpgradeSign.Root.Slots")
    if not slots or not ctx.visible(slots) then return end
    for _,text in ipairs(texts(slots)) do
        local plain=ctx.plainText(text):gsub("→",">")
        local current,target=plain:match("^%s*(%d+)%s*>%s*(%d+)%s*$")
        current,target=tonumber(current),tonumber(target)
        if current and target and target>current then return current,target end
    end
end
local function readQuote(hidden)
    local sign=ctx.ui("PlotUpgradeSign")
    local button=ctx.ui("PlotUpgradeSign.Root.Upgrade")
    if not sign or not button or not button:IsA("GuiButton") then return nil,"Upgrade button missing" end
     
     
    local max=ctx.ui("PlotUpgradeSign.Root.Max")
    if max and ctx.visible(max) then
        for _,text in ipairs(texts(max)) do
            if ctx.plainText(text):upper():match("^%s*(.-)%s*$")=="MAX" then return nil,"MAX" end
        end
    end
    local buttonTexts=texts(button,hidden)
    for _,text in ipairs(buttonTexts) do
        local plain=ctx.plainText(text):upper():match("^%s*(.-)%s*$")
        if plain=="MAX" or plain=="MAXED" or plain=="MAX LEVEL" then return nil,"MAX" end
    end
    local price
    local function prices(list)
        for _,text in ipairs(list) do
            local plain=ctx.plainText(text):lower()
            if plain:find("robux",1,true) or plain:find("r$",1,true) then return false,"Robux price is not supported" end
            if text:find("$",1,true) then
                local n=ctx.currencyAmount(text)
                if not n then return false,"Unknown plot price" end
                if price and price~=n then return false,"Ambiguous plot prices" end
                price=n
            end
        end
        return true
    end
    local ok,reason=prices(buttonTexts)
    if not ok then return nil,reason end
    if price==nil then
        ok,reason=prices(texts(ctx.ui("PlotUpgradeSign.Root"),hidden))
        if not ok then return nil,reason end
    end
    if price==nil then return nil,"Plot price not readable" end
    local worldCanvas=sign:IsA("SurfaceGui") or sign:IsA("BillboardGui")
    local current,target=capacity()
    return {button=button,sign=sign,price=price,anchor=worldCanvas and sign.Adornee or nil,
        capacity=current,targetCapacity=target}
end
function ctx.plotUpgradeQuote()
    local quote,reason=readQuote(false)
    if reason=="MAX" then
        maxSign=ctx.ui("PlotUpgradeSign")
        maxAnchor=maxSign and (maxSign:IsA("SurfaceGui") or maxSign:IsA("BillboardGui")) and maxSign.Adornee or nil
    elseif quote then maxSign,maxAnchor=nil,nil end
    return quote,reason
end
local function trainingHint()
    if not ctx.training or not ctx.training() then return end
    local sign=ctx.ui("PlotUpgradeSign")
    local button=ctx.ui("PlotUpgradeSign.Root.Upgrade")
    if not sign or not sign:IsA("SurfaceGui") or not button or ctx.visible(button) then return end
    if sign==maxSign and sign.Adornee==maxAnchor then return end
     
     
    return readQuote(true)
end
local function skip(reason)
    if reason~=lastReason then
        lastReason=reason
        ctx.say("Plot upgrade: "..reason)
    end
end
local function reconcile()
    if not pending or not active() then return end
    local sign=ctx.ui("PlotUpgradeSign")
    if not sign then return end
    local current=capacity()
    local sameSign=sign==pending.sign and (not pending.anchor or sign.Adornee==pending.anchor)
     
     
     
    if not sameSign and (not current or current~=pending.targetCapacity) then return end
    local quote,reason=ctx.plotUpgradeQuote()
    if (current and pending.capacity and current>pending.capacity) or reason=="MAX" then
         
         
        settlingPrice=pending.price
        pending=nil; nextAttempt=0; nextPreparation=0
        ctx.state.plotUpgradeOutcome="confirmed"
        skip(reason=="MAX" and "MAX" or "completed")
    elseif os.clock()-pending.sentAt>=5 and not pending.notified then
        pending.notified=true
        ctx.state.plotUpgradeOutcome="unconfirmed"
        skip("awaiting result; automatic recheck after cooldown")
    end
end
local function waiting()
    reconcile()
    if not pending then return false end
    if os.clock()>=nextAttempt then
        pending=nil
        return false
    end
    return true
end
function ctx.requestPlotUpgrade()
     
     
    lastReason=nil
end
local function clearPostThrowGate()
    postThrowGate=nil
    ctx.state.plotUpgradeWaiting=false
end
function ctx.plotUpgradeGateActive()
    if postThrowGate and (not ctx.state.alive or not ctx.state.running or not ctx.cfg.PlotUpgrade) then
        clearPostThrowGate()
    end
    return postThrowGate~=nil
end
function ctx.queuePostThrowPlotUpgrade()
    local serial=ctx.state.completedThrows or 0
    if not ctx.cfg.PlotUpgrade or not ctx.state.alive or not ctx.state.running or serial<=lastQueuedThrow then return end
    lastQueuedThrow=serial
     
     
    if not postThrowGate then postThrowGate={serial=serial}; ctx.state.plotUpgradeWaiting=true end
end
function ctx.awaitPostThrowPlotUpgrade()
    while ctx.plotUpgradeGateActive() do
        if not active() then return false end
        if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then return false end
         
         
        if ctx.training and ctx.training() then ctx.stopTraining() end
        local quote,reason=ctx.plotUpgradeQuote()
        local gate=postThrowGate
        if not gate.price then
            if reason=="MAX" then clearPostThrowGate(); skip("MAX"); return true end
            local cash=quote and ctx.money()
            if quote and cash and cash<quote.price then
                clearPostThrowGate(); skip("Insufficient money"); return true
            end
            if quote and cash and cash>=quote.price and quote.capacity and quote.targetCapacity then
                gate.price,gate.capacity,gate.targetCapacity=quote.price,quote.capacity,quote.targetCapacity
                gate.sign,gate.anchor=quote.sign,quote.anchor
            else
                skip("waiting for readable plot price, capacity and money")
            end
        end
        if gate.price then
            local sign=ctx.ui("PlotUpgradeSign")
            local current=capacity()
            local sameSign=sign==gate.sign and (not gate.anchor or sign.Adornee==gate.anchor)
            if ((sameSign and current and current>gate.capacity) or current==gate.targetCapacity)
                or (sameSign and reason=="MAX") then
                reconcile()
                clearPostThrowGate()
                ctx.state.plotUpgradeOutcome="confirmed"
                skip(reason=="MAX" and "MAX" or "completed; resuming enabled features")
                return true
            end
             
             
            if ctx.plotUpgradeReady() then ctx.doPlotUpgrade() end
            if not ctx.plotUpgradeGateActive() then return true end
        end
        task.wait(0.25)
    end
    return true
end
table.insert(ctx.disposers,clearPostThrowGate)
function ctx.plotUpgradeDiagnostics()
    local quote,reason=ctx.plotUpgradeQuote()
    local result={"quote="..tostring(quote and quote.price).." reason="..tostring(reason)}
    local cash=ctx.money()
    result[#result+1]="enabled="..tostring(ctx.cfg.PlotUpgrade).." cash="..tostring(cash)
        .." inputCooldown="..math.max(0,nextAttempt-os.clock()).." prepareCooldown="..math.max(0,nextPreparation-os.clock())
        .." shortage="..tostring(quote and cash and math.max(0,quote.price-cash))
    local sign=ctx.ui("PlotUpgradeSign")
    if sign then
        local worldCanvas=sign:IsA("SurfaceGui") or sign:IsA("BillboardGui")
        result[#result+1]="class="..sign.ClassName.." enabled="..tostring(sign.Enabled)
            .." canvas="..tostring(sign.AbsoluteSize)
            ..(worldCanvas and (" active="..tostring(sign.Active).." adornee="..tostring(sign.Adornee)) or "")
        if quote and ctx.worldButtonPoint and sign:IsA("SurfaceGui") then
            local point,why=ctx.worldButtonPoint(quote.button)
            result[#result+1]="projection="..(point and (point.x..","..point.y) or tostring(why))
        end
    end
    local root=ctx.ui("PlotUpgradeSign.Root")
    if root then for _,line in ipairs(ctx.dataSample(root,8)) do result[#result+1]=line end end
    return result
end
function ctx.plotUpgradeReady()
    if waiting() then return false end
    if os.clock()<nextAttempt or os.clock()<nextPreparation then return false end
    local quote=ctx.plotUpgradeQuote()
    quote=quote or trainingHint()
    if quote and quote.price==settlingPrice then return false end
    if quote then settlingPrice=nil end
    local cash=quote and ctx.money()
    return quote and cash and cash>=quote.price or false
end
function ctx.doPlotUpgrade()
    if not active() then return end
    local background=ctx.backgroundPurchaseAvailable and ctx.backgroundPurchaseAvailable("PlotUpgrade")
    if waiting() then return end
    local quote,reason=ctx.plotUpgradeQuote()
    local stoppedForQuote=false
    if not quote and reason~="MAX" then
        local hint=trainingHint()
        local cash=hint and ctx.money()
        if hint and cash and cash>=hint.price and os.clock()>=nextPreparation and os.clock()>=nextAttempt then
            nextPreparation=os.clock()+3
            ctx.say("Leaving training to check plot upgrade...")
            ctx.stopTraining(); stoppedForQuote=true
            for sample=1,12 do
                if not active() then return end
                quote,reason=ctx.plotUpgradeQuote()
                if quote or reason=="MAX" then break end
                task.wait(0.05)
            end
        end
    end
    if not quote then skip(reason); return end
     
     
    background=background and quote.sign:IsA("SurfaceGui")
    if quote.price==settlingPrice then return end
    settlingPrice=nil
    local cash=ctx.money()
    if not cash or cash<quote.price then skip(cash and "Insufficient money" or "Money unreadable"); return end
    if os.clock()<nextAttempt or (not stoppedForQuote and os.clock()<nextPreparation) then
        skip("Waiting for previous plot input/preparation"); return
    end
    if quote.sign:IsA("BillboardGui") then skip("Billboard sign projection unavailable"); return end
    ctx.closeAnimals()
    if not stoppedForQuote then ctx.stopTraining() end
    if not active() then return end
    if background and not ctx.backgroundPurchaseIdle("PlotUpgrade") then skip("waiting for native idle state"); return end
    local prepared
    prepared,reason=ctx.plotUpgradeQuote()
    cash=ctx.money()
    if not prepared or prepared.button~=quote.button or prepared.price~=quote.price
        or not cash or cash<prepared.price then skip(reason or "Quote/money changed before approach"); return end
     
     
    local nearby,rangeReason,range=inRange(prepared)
    if rangeReason then skip(rangeReason); return end
    if not nearby or (not background and not onScreen(quote.button)) then
        local anchor=quote.anchor
        if not anchor or not anchor:IsA("BasePart") then skip("Local plot sign anchor unavailable"); return end
        local target,why
        if background and range and range~=true then target=ctx.purchaseApproach(range.position,range.limit)
        elseif ctx.worldSignApproach and quote.sign:IsA("SurfaceGui") then target,why=ctx.worldSignApproach(quote.button,range)
        else
            local root=ctx.rootPart()
            local delta=root.Position-anchor.Position
            local length=math.sqrt(delta.X*delta.X+delta.Z*delta.Z)
            local x,z=0,5
            if length>0.1 then x,z=delta.X/length*5,delta.Z/length*5 end
            target=Vector3.new(anchor.Position.X+x,root.Position.Y,anchor.Position.Z+z)
        end
        if not target then skip(why or "Sign approach unavailable"); nextPreparation=os.clock()+3; return end
         
         
        nextPreparation=os.clock()+3
        ctx.move(target)
    end
    if not active() then return end
    local current
    current,reason=ctx.plotUpgradeQuote()
    cash=ctx.money()
    if not current or current.button~=quote.button or current.price~=quote.price
        or not cash or cash<current.price then skip(reason or "Quote/money changed"); return end
    if not inRange(current) then skip("Waiting to reach plot interaction range"); return end
    if not background and not onScreen(current.button) then skip("Plot button is off screen or its canvas cannot be projected"); return end
    nextPreparation=os.clock()+3
    ctx.say("Preparing plot upgrade...")
    local function allowed()
        if not active() then return false end
        local fresh=ctx.plotUpgradeQuote()
        local money=ctx.money()
        return fresh and fresh.button==current.button and fresh.price==current.price
            and fresh.capacity==current.capacity and fresh.targetCapacity==current.targetCapacity
            and fresh.anchor==current.anchor and inRange(fresh)
            and money and money>=fresh.price
    end
    local function before()
        nextAttempt=os.clock()+30
        pending={sign=current.sign,anchor=current.anchor,price=current.price,
            capacity=current.capacity,targetCapacity=current.targetCapacity,sentAt=os.clock()}
        ctx.state.plotUpgradeOutcome="waiting"
    end
    local ok,err
    if background then
        ok,err=pcall(function()
            local reply,why=ctx.invokePurchase("PlotUpgrade","Plot_UpgradeFence",nil,allowed,before)
            if not reply then error(why,0) end
             
             
            if not reply.Ok then ctx.say("Plot upgrade: "..tostring(reply.Reason or "not accepted")) end
        end)
    else ok,err=pcall(ctx.clickScreenButton,current.button,allowed,before,{preparePlot=true}) end
    if not active() then return end
    if pending then
        skip(ok and "input sent; waiting for game confirmation" or "input interrupted; checking game result")
         
         
         
        for sample=1,50 do
            reconcile()
            if not pending or not active() then break end
            task.wait(0.05)
        end
    elseif not ok then
        local why=tostring(err):match("^[^\r\n]+") or "Input unavailable"
        skip(why:gsub("^.-:%d+:%s*",""):sub(1,130))
    end
end
end


 
 
MODULES.food = function(ctx)
local cfg = ctx.cfg
local lastSkip
local lastSkipAt = -math.huge
local catalogAttempts, lastCatalogAt = 0,-math.huge
local attemptedCard,attemptedUntil
local nativeAttemptIndex,nativeAttemptUntil
local function active()
    return ctx.actionActive("Food")
        and not ctx.state.cinemaPending and not ctx.cinemaPrompt()
        and not ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
end
function ctx.foodDiagnostics()
    local plan, reason = ctx.foodPlan()
    local lines = {plan and ("plan=" .. (plan.card and plan.card.Name or ("Food"..plan.index)) .. " price=" .. plan.price
        .. " current=Food" .. plan.current .. " cash=" .. tostring(plan.cash) .. " budget=" .. plan.budget)
        or ("blocked=" .. tostring(reason))}
    for _, line in ipairs(ctx.dataSample(ctx.ui("FoodShop.Main.Panel.Body.CardsScroll"),10)) do
        table.insert(lines,line)
    end
    local money = ctx.ui("StatsGui.Container.MoneyDisplay.ValueLabel")
    if money then table.insert(lines,money:GetFullName() .. " text=" .. string.format("%q",money.Text)) end
    return lines
end
local function skip(reason, dataFailure)
    if reason ~= lastSkip or os.clock()-lastSkipAt >= 60 then
        lastSkip,lastSkipAt = reason,os.clock()
        ctx.say("Food waiting: " .. reason)
    end
    if dataFailure then ctx.dataIssue("food",reason,ctx.foodDiagnostics) end
end
local function action(label)
    return label and ctx.plainText(label.Text):upper():match("^%s*(.-)%s*$")
end
local function canInitialize()
    return catalogAttempts < 3 and os.clock()-lastCatalogAt >= 60
end
function ctx.foodPlan()
    if ctx.backgroundPurchaseAvailable and ctx.backgroundPurchaseAvailable("Food") then return ctx.nativeFoodPlan() end
    local cards = ctx.ui("FoodShop.Main.Panel.Body.CardsScroll")
    if not cards then return nil, "Food cards not initialized", true, true end
    local current
    for _, card in ipairs(cards:GetChildren()) do
        local index = tonumber(card.Name:match("^Food(%d+)$"))
        local label = ctx.find(card, "ActionButton.Label")
        if index and action(label) == "EQUIPPED" then
            if current then return nil, "Multiple equipped food cards; cannot determine current food", false, true end
            current = index
        end
    end
    if not current then return nil, "Current equipped food unknown; no purchase", true, true end
     
     
    local index = current+1
    local card = cards:FindFirstChild("Food" .. index)
    if not card then return nil,"Next food Food" .. index .. " is not in the loaded catalog" end
    local label = ctx.find(card,"ActionButton.Label")
    if not label then return nil,"Next food action unavailable: " .. card.Name,false,true end
    local owned = action(label) == "EQUIP"
    local price = owned and 0 or ctx.currencyAmount(label.Text)
    if not price then
        return nil,"Unreadable next food action: " .. label:GetFullName()
            .. " text=" .. string.format("%q",label.Text),false,true
    end
    local cash = ctx.money()
     
     
    if not owned and not cash then return nil,"Cannot read money for food",false,true end
    if not owned and cash < price then
        return nil,"Next food " .. card.Name .. " needs=" .. price .. " cash=" .. cash
    end
    return {cards=cards,card=card,current=current,index=index,price=price,owned=owned,
        cash=cash,budget=cash or 0}
end
function ctx.foodReady()
    local plan=ctx.foodPlan()
    if plan and plan.native then
        return not (nativeAttemptIndex==plan.index and os.clock()<(nativeAttemptUntil or 0))
    end
    return plan and not (attemptedCard==plan.card and os.clock()<(attemptedUntil or 0)) or false
end
local function doNativeFood()
    local plan,why=ctx.nativeFoodPlan()
    if not plan then skip(why); return end
    if nativeAttemptIndex==plan.index and os.clock()<(nativeAttemptUntil or 0) then return end
    local pad=ctx.find(workspace,"LocalPlotProps.FoodShop.ActivationCircle")
    if not pad or not pad:IsA("BasePart") then skip("Food shop location unavailable"); return end
    ctx.closeAnimals(); ctx.stopTraining()
    if not active() or not ctx.backgroundPurchaseIdle("Food") then return end
    local fresh=ctx.nativeFoodPlan()
    if not fresh or fresh.current~=plan.current or fresh.index~=plan.index then return end
    plan=fresh
    local origin=ctx.rootPart().Position
    local destination=pad.Position+Vector3.new(0,2.4,0)
    local moved=false
    local function sameLocation()
        return ctx.find(workspace,"LocalPlotProps.FoodShop.ActivationCircle")==pad
            and ctx.purchaseInRange(pad.Position+Vector3.new(0,2.4,0),1)
    end
    local function allowed(owned)
        if not active() or not sameLocation() then return false end
        local current=ctx.nativeFoodPlan()
        return current and current.current==plan.current and current.index==plan.index
            and current.owned==owned and (owned or current.price==plan.price)
    end
    local serialClaimed=false
    local function before()
        nativeAttemptIndex,nativeAttemptUntil=plan.index,os.clock()+30
        if not serialClaimed then
            serialClaimed=true
            ctx.state.foodPurchaseSerial=(ctx.state.foodPurchaseSerial or 0)+1
        end
    end
    ctx.say("Buying next Food in background...")
    local ok,err=ctx.withQuietFoodShop(function()
        local success,failure=xpcall(function()
            if not ctx.purchaseInRange(destination,1) then
                moved=true; ctx.move(destination)
            end
            if not ctx.backgroundPurchaseIdle("Food") then return end
            if not plan.owned then
                local reply,reason=ctx.invokePurchase("Food","Shop_Buy",plan.index,function() return allowed(false) end,before)
                if not reply or not reply.Ok then skip(reason or tostring(reply and reply.Reason or "Purchase not accepted")); return end
                 
                 
                for sample=1,30 do
                    if not active() or not ctx.backgroundPurchaseIdle("Food") or not sameLocation() then return end
                    local current,owned=ctx.nativeFoodState(plan.index)
                    if current==plan.index then ctx.say("Next Food equipped"); return end
                    if current~=plan.current then return end
                    if owned then break end
                    task.wait(0.05)
                end
            end
            local current,owned=ctx.nativeFoodState(plan.index)
            if current==plan.index then ctx.say("Next Food equipped"); return end
            if current~=plan.current or not owned then skip("Waiting for Food ownership confirmation"); return end
            local reply,reason=ctx.invokePurchase("Food","Shop_Equip",plan.index,function() return allowed(true) end,before)
            if not reply or not reply.Ok then skip(reason or tostring(reply and reply.Reason or "Equip not accepted")); return end
            for sample=1,30 do
                if not active() or not ctx.backgroundPurchaseIdle("Food") then return end
                local equipped=ctx.nativeFoodState(plan.index)
                if equipped==plan.index then ctx.say("Next Food equipped"); return end
                if equipped~=plan.current then return end
                task.wait(0.05)
            end
            skip("Waiting for equipped Food confirmation")
        end,debug.traceback)
         
         
        if moved and active() and ctx.backgroundPurchaseIdle("Food") then ctx.move(origin) end
        if not success then error(failure,0) end
    end)
    if not ok and active() then skip(tostring(err):match("^[^\r\n]+") or "Food purchase interrupted") end
end
function ctx.doFood()
    if not active() then return end
    if ctx.backgroundPurchaseAvailable and ctx.backgroundPurchaseAvailable("Food") then return doNativeFood() end
     
    local plan, reason, needsCatalog, issue = ctx.foodPlan()
    if plan and attemptedCard==plan.card and os.clock()<(attemptedUntil or 0) then return end
    if not plan and (not needsCatalog or not canInitialize()) then skip(reason,issue); return end
    local pad = ctx.find(workspace, "LocalPlotProps.FoodShop.ActivationCircle")
    if not (pad and pad:IsA("BasePart")) then skip("Food shop location unavailable"); return end
    ctx.say("Checking the next food upgrade...")
    ctx.closeAnimals()
    if not active() then return end
    plan, reason, needsCatalog, issue = ctx.foodPlan()
    if not plan and (not needsCatalog or not canInitialize()) then skip(reason,issue); return end
    if not plan then
        catalogAttempts,lastCatalogAt = catalogAttempts+1,os.clock()

    end
    ctx.stopTraining()
    if not active() then return end
    ctx.move(pad.Position+Vector3.new(0, 2.4, 0))
    local cards = ctx.waitFor(function()
        local c = ctx.ui("FoodShop.Main.Panel.Body.CardsScroll")
        return ctx.visible(c) and c
    end, 8)
    ctx.pause(os.clock()+0.4)
    local ok, err = xpcall(function()
        if not active() then return end
        plan, reason, needsCatalog, issue = ctx.foodPlan()
        if not plan then skip(reason,issue); return end
        local x = cards.CanvasPosition.X+plan.card.AbsolutePosition.X-cards.AbsolutePosition.X
        cards.CanvasPosition = Vector2.new(math.max(0, x), cards.CanvasPosition.Y)
        ctx.pause(os.clock()+0.3)
        if not active() then return end
         
        local fresh
        fresh, reason, needsCatalog, issue = ctx.foodPlan()
        if not fresh then skip(reason,issue); return end
        if fresh.card ~= plan.card then skip("Food selection changed; retry next cycle"); return end
        lastSkip = nil

        attemptedCard,attemptedUntil=fresh.card,os.clock()+30
        ctx.state.foodPurchaseSerial=(ctx.state.foodPurchaseSerial or 0)+1
        ctx.click(fresh.card:FindFirstChild("ActionButton"))
        ctx.pause(os.clock()+0.8)
        local label = ctx.find(fresh.card, "ActionButton.Label")
        if active() and action(label) == "EQUIP" then
            ctx.click(fresh.card:FindFirstChild("ActionButton"))
        end
        ctx.pause(os.clock()+0.5)

    end, debug.traceback)
    if active() then
        local close = ctx.ui("FoodShop.Main.Panel.Header.CloseButton")
        if ctx.visible(close) then
            ctx.click(close)
            ctx.waitFor(function() return not ctx.visible(cards) end, 5)
        end
    end
    if not ok then error(err, 0) end
end
end


 
 
MODULES.boost_fps = function(ctx)
local session
local nextRetry=0
local process,ensureDrain,onFailure
local seedPlot,seedPlots,watchRoot
local ownerKeys={OwnerUserId=true,OwnerId=true,Owner=true,PlayerUserId=true}
local invisibleParticles=NumberSequence.new(1)
local function sameValue(a,b)
    if a==b then return true end
    if typeof(a)~="NumberSequence" or typeof(b)~="NumberSequence" then return false end
    local ak,bk=a.Keypoints,b.Keypoints
    if #ak~=#bk then return false end
    for i,key in ipairs(ak) do
        local other=bk[i]
        if key.Time~=other.Time or key.Value~=other.Value or key.Envelope~=other.Envelope then return false end
    end
    return true
end
local function inWorld(obj)
    local p=obj
    while p do if p==workspace then return true end; p=p.Parent end
    return false
end
local function ownership(obj)
    local pet,owner,conflict,localScope=false,nil,false,false
    local plot,plotPet
    local ancestors={}
    local p=obj
    while p and p~=workspace do
        ancestors[#ancestors+1]=p
        if p.Name=="Animals" and p.Parent and p.Parent.Parent
            and p.Parent.Parent.Parent==workspace and p.Parent.Parent.Name=="Plots" then
            plot,plotPet=p.Parent,true
        end
        if p==ctx.player.Character or (p.Parent==workspace and p.Name=="LocalPlotProps") then localScope=true end
        p=p.Parent
    end
    if plot and ctx.plotOwner then
        local record=session.plotOwners[plot]
        if not record then record={ctx.plotOwner(plot,session.roster)}; session.plotOwners[plot]=record end
        local id=record[1]
        if id==ctx.player.UserId then return false end
        if plotPet and id and session.players[id] and not localScope then return true end
         
        return false
    end
     
    for _,ancestor in ipairs(ancestors) do
        if ancestor:IsA("Model") and (ancestor:GetAttribute("AnimalId")~=nil or ancestor:GetAttribute("AnimalName")~=nil) then pet=true end
        for key in pairs(ownerKeys) do
            local value=ancestor:GetAttribute(key)
            if value~=nil then
                local id=tonumber(value)
                if not id and type(value)=="string" then id=session.names[value] end
                if not id or (owner and owner~=id) then conflict=true else owner=id end
            end
        end
    end
     
    return pet and not localScope and not conflict and owner~=nil
        and session.players[owner] and owner~=ctx.player.UserId
end
local function restore(obj,properties)
    for property,record in pairs(properties) do
        if record.connection then record.connection:Disconnect() end
        pcall(function() if sameValue(obj[property],record.forced) then obj[property]=record.original end end)
    end
end
local function disconnectAll(list)
    for _,connection in pairs(list) do connection:Disconnect() end
end
local function release()
    local s=session; session=nil
    if not s then return end
    if s.drain then s.drain:Disconnect(); s.drain=nil end
    for _,connection in ipairs(s.connections) do connection:Disconnect() end
    for _,connection in pairs(s.models) do connection:Disconnect() end
    for _,map in ipairs({s.scopes,s.plotChildren,s.rootNames,s.rootSlots,s.playerWatches}) do
        for _,connections in pairs(map) do disconnectAll(connections) end
    end
    for obj,properties in pairs(s.records) do restore(obj,properties) end
end
local function enqueue(s,obj,urgent)
    if obj and session==s then
        local queue=urgent and s.priority or s.normal
        local existing=s.queued[obj]
        if existing==queue or existing==s.priority then return end
        queue.tail=queue.tail+1; queue.items[queue.tail]=obj; s.queued[obj]=queue
        if urgent then
            s.petStartedAt=s.petStartedAt or os.clock()
            if ensureDrain then ensureDrain(s) end
        end
    end
end
local function queue() return {items={},head=1,tail=0} end
local function pop(s)
    local q=s.priority.head<=s.priority.tail and s.priority or s.normal
    if q.head>q.tail then return nil,false end
    local obj=q.items[q.head]; q.items[q.head]=nil; q.head=q.head+1
    if q.head>q.tail then q.items={}; q.head=1; q.tail=0 end
    if s.queued[obj]~=q then return nil,true end  
    s.queued[obj]=nil
    return obj,true,q==s.priority
end
local function watchContainer(s,obj)
    if not obj or s.scopes[obj] then return end
    local function refresh()
        enqueue(s,obj,true)
        if s.shallow[obj] then seedPlot(s,obj) end
    end
    local function changed(child) enqueue(s,child,true) end
    s.scopes[obj]={obj.DescendantAdded:Connect(changed),obj.DescendantRemoving:Connect(changed),
        obj:GetPropertyChangedSignal("Parent"):Connect(refresh),obj:GetPropertyChangedSignal("Name"):Connect(refresh)}
end
local function watchPlotChildren(s,plot)
    if s.plotChildren[plot] then return end
    local list={}; s.plotChildren[plot]=list
    local childNames={}
    local function added(child)
        if not childNames[child] then
            childNames[child]=child:GetPropertyChangedSignal("Name"):Connect(function()
                enqueue(s,child,true); seedPlot(s,plot)
            end)
        end
        enqueue(s,child,true); seedPlot(s,plot)
    end
    list[1]=plot.ChildAdded:Connect(added)
    list[2]=plot.ChildRemoved:Connect(function(child)
        if childNames[child] then childNames[child]:Disconnect(); childNames[child]=nil end
        enqueue(s,child,true); seedPlot(s,plot)
    end)
    list[3]={Disconnect=function() disconnectAll(childNames) end}
    for _,child in ipairs(plot:GetChildren()) do added(child) end
end
seedPlot=function(s,plot)
    if not plot then return end
    s.plotOwners[plot]=nil
    s.shallow[plot]=true
    watchContainer(s,plot)
    watchPlotChildren(s,plot)
    local animals=plot:FindFirstChild("Animals")
    watchContainer(s,animals)
    enqueue(s,plot,true)
    enqueue(s,plot:FindFirstChild("OwnerTag"),true)
    enqueue(s,animals,true)
end
seedPlots=function(s,plots)
    if not plots then return end
    s.seededRoots[plots]=true
    s.shallow[plots]=true
    watchRoot(s,plots)
    if not s.rootSlots[plots] then
        s.rootSlots[plots]={plots.ChildAdded:Connect(function(plot) seedPlot(s,plot) end),
            plots.ChildRemoved:Connect(function(plot) enqueue(s,plot,true) end)}
    end
    for _,plot in ipairs(plots:GetChildren()) do seedPlot(s,plot) end
end
watchRoot=function(s,obj)
    if s.rootNames[obj] or not (obj:IsA("Model") or obj:IsA("Folder")) then return end
    local function changed()
        if obj.Parent==workspace and obj.Name=="Plots" then seedPlots(s,obj)
        elseif s.seededRoots[obj] then
            s.seededRoots[obj],s.shallow[obj]=nil,nil
            for _,plot in ipairs(obj:GetChildren()) do seedPlot(s,plot) end
            enqueue(s,obj,true)
        end
    end
    s.rootNames[obj]={obj:GetPropertyChangedSignal("Name"):Connect(changed),obj:GetPropertyChangedSignal("Parent"):Connect(changed)}
end
local function plotAncestor(obj)
    local p=obj
    while p and p.Parent do
        if p.Parent.Name=="Plots" and p.Parent.Parent==workspace then return p end
        p=p.Parent
    end
end
local function targets(obj)
    local hidden=inWorld(obj) and ownership(obj)
    local result={}
    if obj==ctx.services.Lighting then result.GlobalShadows=false end
    if obj:IsA("BasePart") then result.CastShadow=false end
    if obj:IsA("Light") or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then result.Shadows=false end
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")
        or obj:IsA("BlurEffect") or obj:IsA("BloomEffect") or obj:IsA("SunRaysEffect")
        or obj:IsA("DepthOfFieldEffect") then result.Enabled=false end
    if obj:IsA("Explosion") then result.Visible=false end
     
     
    if obj:IsA("ParticleEmitter") then result.Transparency=invisibleParticles; result.Rate=0 end
    if obj:IsA("Smoke") then result.Opacity=0 end
    if hidden then
        if obj:IsA("BasePart") then result.LocalTransparencyModifier=1 end
        if obj:IsA("Decal") or obj:IsA("Texture") then result.Transparency=1 end
        if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then result.Enabled=false end
        if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then result.Enabled=false end
    end
    return result
end
local function apply(s,obj,desired)
    local properties=s.records[obj] or {}
     
     
    s.records[obj]=properties
    for property,record in pairs(properties) do
        if desired[property]==nil then restore(obj,{[property]=record}); properties[property]=nil end
    end
    for property,value in pairs(desired) do
        if not properties[property] then
            local ok,original=pcall(function() return obj[property] end)
            if ok then
                local record={original=original,forced=value,writing=false}
                properties[property]=record
                record.connection=obj:GetPropertyChangedSignal(property):Connect(function()
                    if session~=s or record.writing then return end
                    local current=obj[property]
                    if sameValue(current,record.forced) then return end
                    record.original=current; record.writing=true
                    obj[property]=record.forced; record.writing=false
                end)
                record.writing=true; obj[property]=value; record.writing=false
            end
        end
    end
    s.records[obj]=next(properties) and properties or nil
end
local function begin()
    local s={normal=queue(),priority=queue(),queued={},shallow={},seededRoots={},records={},models={},connections={},
        plotOwners={},scopes={},plotChildren={},rootNames={},rootSlots={},playerWatches={},identities={},departing={}}
    session=s
     
    seedPlots(s,workspace:FindFirstChild("Plots"))
    for _,obj in ipairs(workspace:GetChildren()) do watchRoot(s,obj) end
    apply(s,ctx.services.Lighting,{GlobalShadows=false})
    enqueue(s,workspace); enqueue(s,ctx.services.Lighting)
    local function added(obj)
        if obj.Parent==workspace then watchRoot(s,obj) end
        local plot=plotAncestor(obj)
        if plot then
            enqueue(s,obj,true)
            if obj==plot or obj.Name=="OwnerTag" or obj.Name=="Animals" then seedPlot(s,plot) end
        elseif obj.Name=="Plots" and obj.Parent==workspace then seedPlots(s,obj)
        else enqueue(s,obj) end
    end
    table.insert(s.connections,workspace.DescendantAdded:Connect(added))
    table.insert(s.connections,workspace.DescendantRemoving:Connect(added))
    table.insert(s.connections,ctx.services.Lighting.DescendantAdded:Connect(added))
    table.insert(s.connections,ctx.services.Lighting.DescendantRemoving:Connect(added))
    local function rosterChanged()
        for plot in pairs(s.plotChildren) do seedPlot(s,plot) end
        for model in pairs(s.identities) do enqueue(s,model,true) end
    end
    local function watchPlayer(player)
        if s.playerWatches[player] or type(player.GetPropertyChangedSignal)~="function" then return end
        s.playerWatches[player]={player:GetPropertyChangedSignal("Name"):Connect(rosterChanged),
            player:GetPropertyChangedSignal("DisplayName"):Connect(rosterChanged)}
    end
    local players=ctx.services.Players
    if players.PlayerAdded then
        s.connections[#s.connections+1]=players.PlayerAdded:Connect(function(player)
            s.departing[player.UserId]=nil; watchPlayer(player); rosterChanged()
        end)
    end
    if players.PlayerRemoving then
        s.connections[#s.connections+1]=players.PlayerRemoving:Connect(function(player)
            s.departing[player.UserId]=true
            if s.playerWatches[player] then disconnectAll(s.playerWatches[player]); s.playerWatches[player]=nil end
            rosterChanged()
        end)
    end
    for _,player in ipairs(players:GetPlayers()) do watchPlayer(player) end
end
process=function(s,priorityOnly,seconds,limit)
    local deadline=os.clock()+seconds
    s.plotOwners={}
    s.players,s.names,s.roster={},{},{}
    for _,player in ipairs(ctx.services.Players:GetPlayers()) do
        if not s.departing[player.UserId] then
            s.players[player.UserId]=true; s.names[player.Name]=player.UserId
            s.roster[#s.roster+1]=player
        end
    end
    if not priorityOnly and workspace.CurrentCamera~=s.camera then s.camera=workspace.CurrentCamera; enqueue(s,s.camera) end
     
     
    local normalWork=0
    for i=1,limit do
        if os.clock()>=deadline then break end
        if priorityOnly and s.priority.head>s.priority.tail then break end
        if s.priority.head>s.priority.tail then
            if normalWork>=32 then break end
            normalWork=normalWork+1
        end
        local obj,more,urgent=pop(s)
        if not more then break end
        if obj then
            if urgent then s.petJobs=(s.petJobs or 0)+1 end
            local present=inWorld(obj) or obj==ctx.services.Lighting or obj.Parent==ctx.services.Lighting
                or obj==s.camera or obj.Parent==s.camera
            if present then
                if obj:IsA("Model") then
                    s.identities[obj]=(obj:GetAttribute("AnimalId")~=nil or obj:GetAttribute("AnimalName")~=nil) and not plotAncestor(obj) or nil
                end
                if obj.Name=="OwnerTag" and obj.Parent and obj.Parent.Parent
                    and obj.Parent.Parent.Name=="Plots" and not s.models[obj]
                    and ctx.watchPlotTag then
                    s.models[obj]=ctx.watchPlotTag(obj,function() seedPlot(s,obj.Parent) end)
                    seedPlot(s,obj.Parent)
                end
                if (obj:IsA("Model") or obj:IsA("Folder") or s.shallow[obj]) and not s.models[obj] then
                    s.models[obj]=obj.AttributeChanged:Connect(function(key)
                        if ownerKeys[key] or key=="AnimalId" or key=="AnimalName" then
                            if s.shallow[obj] then seedPlot(s,obj) else enqueue(s,obj,urgent) end
                        end
                    end)
                end
                apply(s,obj,targets(obj))
            else
                if s.records[obj] then restore(obj,s.records[obj]); s.records[obj]=nil end
                if s.models[obj] then s.models[obj]:Disconnect(); s.models[obj]=nil end
                for _,map in ipairs({s.scopes,s.plotChildren,s.rootNames,s.rootSlots}) do
                    if map[obj] then disconnectAll(map[obj]); map[obj]=nil end
                end
                s.identities[obj]=nil
            end
            if not s.shallow[obj] or not present then
                for _,child in ipairs(obj:GetChildren()) do
                    if child.Name=="Plots" and child.Parent==workspace then
                        if not s.seededRoots[child] then seedPlots(s,child) end
                    else enqueue(s,child,urgent) end
                end
            end
        end
    end
end
local function finishDrain(s)
    if session~=s or s.priority.head<=s.priority.tail then return end
    if s.drain then s.drain:Disconnect(); s.drain=nil end
    if s.petStartedAt then s.petFinishedAt=os.clock() end
end
 
 
ensureDrain=function(s)
    if s.drain or session~=s then return end
    local run=ctx.services.RunService
    if not run then return end
    s.drain=run.Heartbeat:Connect(function()
        if session~=s then return end
        if not ctx.state.alive or not ctx.cfg.BoostFPS then release(); return end
        local ok,err=pcall(process,s,true,0.0015,256)
        if not ok then onFailure(err); return end
        finishDrain(s)
    end)
end
onFailure=function(err)
    release(); nextRetry=os.clock()+30
end
local function update()
    if not ctx.state.alive or not ctx.cfg.BoostFPS then release(); return end
    if os.clock()<nextRetry then return end
    if not session then begin() end
    local s=session
    process(s,false,0.004,256)
    finishDrain(s)
    if s.petFinishedAt and s.priority.head>s.priority.tail then
         

        s.petStartedAt,s.petFinishedAt,s.petJobs=nil,nil,0
    end
end
function ctx.updateBoostFPS()
    local ok,err=pcall(update)
    if not ok then onFailure(err) end
end
function ctx.boostDiagnostics()
    local s=session
    local hidden=0
    if s then
        for _,properties in pairs(s.records) do if properties.LocalTransparencyModifier then hidden=hidden+1 end end
    end
    return {"enabled="..tostring(ctx.cfg.BoostFPS).." active="..tostring(s~=nil)
        .." queued="..tostring(s and (s.normal.tail-s.normal.head+1+s.priority.tail-s.priority.head+1) or 0)
        .." petPriority="..tostring(s and s.priority.tail-s.priority.head+1 or 0)
        .." fastDrain="..tostring(s and s.drain~=nil or false)
        .." hiddenPetParts="..hidden
        .."; Plots.Animals uses explicit OwnerTag/Name; unknown/conflicting owners stay visible"}
end
table.insert(ctx.disposers,release)
end


 
 
 
MODULES.dreamland = function(ctx)
local cfg,s=ctx.cfg,ctx.state
local cache,retryAPI,readAt,snapshot=nil,0,0,nil
local owner,pendingPower,receipt,claimPending=nil,nil,nil,{}
local retryThrow,nextWrite,restoring=0,0,false
local manualOverride,mismatchRun,mismatchCount=false,nil,0
local function finite(v) return type(v)=='number' and v==v and v>=0 and v<math.huge end
local function readModule(root,name)
    local node=root and root:FindFirstChild(name)
    assert(node and node:IsA('ModuleScript'),'Missing Dreamland API: '..name)
    local value=require(node); assert(type(value)=='table','Unknown Dreamland API: '..name)
    return value
end
local function libraries()
    if cache then return cache end
    if os.clock()<retryAPI then return end
    local ok,result=pcall(function()
        local rs=game:GetService('ReplicatedStorage')
        local scripts=ctx.player:FindFirstChild('PlayerScripts')
        local client=scripts and scripts:FindFirstChild('Client')
        local controllers=client and client:FindFirstChild('Controllers')
        local shared,config=rs:FindFirstChild('Shared'),rs:FindFirstChild('Config')
        local api={data=readModule(controllers,'DataController'),native=readModule(controllers,'ClientState'),slider=readModule(controllers,'PowerSlider'),
            remote=readModule(shared,'Remotes'),area=readModule(shared,'AreaUtil'),
            areas=readModule(config,'AreasConfig'),level=readModule(config,'LevelConfig'),
            game=readModule(config,'GameConfig')}
        assert(type(api.data.Get)=='function' and type(api.remote.Invoke)=='function'
            and type(api.area.Get)=='function' and type(api.area.ComputeLanding)=='function'
            and type(api.area.DepthInArea)=='function' and type(api.area.GetLaunchPosition)=='function'
            and type(api.level.ThrowPowerForLevel)=='function' and type(api.areas.IndexByKey)=='table',
            'Unsupported native throw API')
         
        local okD,dream=pcall(readModule,shared,'Dreamland')
        local okZ,zones=pcall(readModule,config,'DreamlandConfig')
        if okD and okZ and type(dream.State)=='function' and type(dream.IsEligible)=='function'
            and type(zones.Zones)=='table' and type(zones.Milestones)=='table' then
            api.dream,api.zones=dream,zones
        end
        return api
    end)
    if ok then cache=result;return cache end
    retryAPI=os.clock()+30
end
function ctx.dreamlandForeignEvent()
     
    local ok,name=pcall(function()
        for _,event in ipairs({'BensDream','RingRush','IceMonster','SandwichStack'}) do
            local stage=workspace:GetAttribute('LiveEventStage_'..event)
            if workspace:GetAttribute('LiveEvent_'..event)~=nil and type(stage)=='string' and stage~='' then return event end
        end
        if cache and cache.native.Busy=='BensDream' then return 'BensDream' end
    end)
    return ok and name or nil
end
local function status(text)
    s.dreamlandStatus=text
    if cfg.DreamlandAuto or cfg.DreamlandClaim then pcall(ctx.say,'Dreamland: '..text) end
end
local function locked()
    return s.cinemaPending or s.nativeCinemaActive or s.throwCommitted or s.throwViewArmed
        or ctx.cinemaPrompt() or ctx.visible(ctx.ui('ThrowSequence.Meter.Bar'))
end
local windowFlags={'ShopOpen','SellOpen','AnimalsOpen','InventoryOpen','IndexOpen',
    'ExclusiveShopOpen','DreamlandOpen','OfflineOpen'}
local function idle(api,allowTraining,cleanup)
    if not cleanup and (not s.alive or not s.running) then return false end
    if locked() or ctx.dreamlandForeignEvent() then return false end
    if type(api.slider.IsOpen)=='function' and api.slider.IsOpen() then return false end
    if not cleanup and ctx.cinemaPointerAvailable and not ctx.cinemaPointerAvailable() then return false end
    if api.native.Busy and not (allowTraining and api.native.Busy=='Training') then return false end
    for _,key in ipairs(windowFlags) do if api.native[key] then return false end end
    local ok,root=pcall(ctx.rootPart)
    return ok and root and (allowTraining or not root.Anchored) or false
end
function ctx.dreamlandIdle(allowTraining)
    local api=libraries()
    return api and idle(api,allowTraining) or false
end
function ctx.dreamlandApi() return libraries() end
function ctx.readDreamland(force)
    if not force and snapshot and os.clock()<readAt then return snapshot end
    local api=libraries()
    if not api then snapshot={reason='Native Dreamland API unavailable'};return snapshot end
    local ok,value=pcall(function()
        if type(api.data.IsReady)=='function' then assert(api.data:IsReady(),'Data is loading') end
        if not api.dream then
            local level=api.data:Get('Level')
            assert(finite(level) and level>=1,'Player data is loading')
            return {api=api,event={Open=false,Active=false},data={},level=level,counts={},caught=0,total=0,
                eligible=false,dreamlandMissing=true}
        end
        local state=api.dream.State()
        local data=api.data:Get('Dreamland')
        local level=api.data:Get('Level')
        assert(type(state)=='table' and type(data)=='table' and finite(level) and level>=1,'Dreamland data is loading')
        assert(data.Caught==nil or type(data.Caught)=='table','Unknown Collection data')
        local counts,total,all={},0,0
        for _,zone in ipairs(api.zones.Zones) do
            assert(type(zone.Area)=='string' and type(zone.Animals)=='table' and #zone.Animals>0,'Unknown Dreamland zone')
            local count,last=0,0
            for i,name in ipairs(zone.Animals) do
                if data.Caught and data.Caught[name]==true then count=count+1 else last=i end
            end
            counts[zone.Area]={caught=count,total=#zone.Animals,lastMissing=last}
            total=total+count;all=all+#zone.Animals
        end
        assert(all>0,'Collection config empty')
        return {api=api,event=state,data=data,level=level,counts=counts,caught=total,total=all,
            eligible=api.dream.IsEligible(ctx.player)==true}
    end)
    snapshot=ok and value or {reason='Dreamland data is loading or unsupported'}
    readAt=os.clock()+0.5
    return snapshot
end
local function targetFor(v)
    local api=v.api
    local maximum=api.level.ThrowPowerForLevel(v.level)
    local minimum=math.min(api.level.MinThrowPower or maximum,maximum)
    local bonus=api.game.Throw and api.game.Throw.MeterBonusStuds
    assert(finite(maximum) and finite(minimum) and finite(bonus),'Unknown power bounds')
    local launch=api.area.GetLaunchPosition()
    local best
    for _,zone in ipairs(api.zones.Zones) do
        local count=v.counts[zone.Area]
        if (cfg.DreamlandTarget=='Auto' or cfg.DreamlandTarget==zone.Area)
            and (count.lastMissing>0 or not cfg.DreamlandStop24) then
            local index=api.areas.IndexByKey[zone.Area]
            local info=index and api.areas.Get(index)
            local geometry=info and api.area.Get(index)
            if info and geometry and (not api.areas.IsPlayable or api.areas.IsPlayable(info)) then
                local length=geometry.ZStart-geometry.ZEnd
                local required=count.lastMissing>0 and (count.lastMissing-1)/count.total or 0
                if finite(length) and length>0 then
                     
                     
                     
                    local distance=launch.Z-geometry.ZStart+length*0.96
                    local power=math.clamp(math.floor(distance-bonus+0.5),minimum,maximum)
                    local position,landed=api.area.ComputeLanding(power+bonus,0)
                    local depth=landed==index and api.area.DepthInArea(index,position.Z)
                    if finite(depth) and depth>required+0.005 then
                        local candidate={area=zone.Area,index=index,power=power>=maximum and 0 or power,
                            effective=power,depth=depth,level=v.level,selection=cfg.DreamlandTarget}
                        if not best or index<best.index then best=candidate end
                    end
                end
            end
        end
    end
    return best
end
function ctx.dreamlandTarget(force)
    local v=ctx.readDreamland(force)
    if not v.api then return nil,v.reason end
    if v.dreamlandMissing then return nil,'Dreamland event has ended' end
    if not v.eligible then return nil,'Dreamland participation is not unlocked' end
    if not v.event.Open then return nil,'Waiting for Dreamland to open' end
    if manualOverride then return nil,'Throw Power changed manually; toggle Auto Dreamland to resume' end
    if mismatchRun~=v.event.RunStart then mismatchRun=v.event.RunStart;mismatchCount=0 end
    if mismatchCount>=3 then return nil,'Landing mismatch; paused until next event or Auto reset' end
    if cfg.DreamlandStop24 and v.caught>=v.total then return nil,'Collection complete '..v.caught..'/'..v.total end
    if v.event.Active~=true then return nil,'Waiting for the next Dreamland event' end
    if v.data.Talked~=true then return nil,'Talk to Mr. Hush once to unlock Collection' end
    if cfg.DreamlandTarget~='Auto' and cfg.DreamlandStop24
        and v.counts[cfg.DreamlandTarget] and v.counts[cfg.DreamlandTarget].lastMissing==0 then
        return nil,'Selected map Collection complete'
    end
    local ok,target=pcall(targetFor,v)
    return ok and target or nil,ok and 'No reachable missing map; more throw power needed' or 'Map/power data unavailable'
end
 
 
 
 
local indexLib,indexRetry,indexCache,indexCacheAt,indexReason=nil,0,nil,0,nil
local indexMismatch=0
local foodOwner,foodRetryAt=nil,0  
local INDEX_MIN_CHANCE=0.01
local function indexLibraries()
    if indexLib then return indexLib end
    if os.clock()<indexRetry then return end
    local ok,result=pcall(function()
        local rs=game:GetService('ReplicatedStorage')
        local roll=readModule(rs:FindFirstChild('Shared'),'AnimalRoll')
        local foods=readModule(rs:FindFirstChild('Config'),'FoodsConfig')
        local node=rs:FindFirstChild('AnimalsData')
        assert(node and node:IsA('ModuleScript'),'Missing AnimalsData')
        local animals=require(node)
        assert(type(roll.Weights)=='function' and type(foods.Get)=='function' and type(animals)=='table','Unsupported roll API')
         
         
        local world
        pcall(function()
            local rewards=readModule(rs:FindFirstChild('Config'),'IndexRewardsConfig')
            if type(rewards.Collections)=='table' then
                world={}
                for _,collection in ipairs(rewards.Collections) do
                    if type(collection)=='table' and collection.Tab=='World' and type(collection.Area)=='string' then world[collection.Area]=true end
                end
            end
        end)
        return {roll=roll,foods=foods,animals=animals,world=world}
    end)
    if ok then indexLib=result;return result end
    indexRetry=os.clock()+30
end
local function indexTargetFor(v)
    local api,lib=v.api,indexLibraries()
    if not lib then return nil,'Native Index roll data unavailable' end
    if type(api.areas.All)~='table' or type(api.areas.Get)~='function' then return nil,'Native map list unavailable' end
    local owned=api.data:Get('Index')
    if type(owned)~='table' then return nil,'Waiting for Index data' end
    local foodId=api.data:Get('EquippedFood') or 1
    local food=lib.foods.Get(foodId)
    if type(food)~='table' or not finite(food.Bait) then return nil,'Unknown equipped food' end
     
     
    local foods={{id=foodId,bait=food.Bait}}
    local ownedFoods=api.data:Get('OwnedFoods')
    if type(ownedFoods)=='table' then
        for key,value in pairs(ownedFoods) do
            local id=tonumber(key)
            if value==true and id and id~=foodId and id>=1 and id%1==0 then
                local item=lib.foods.Get(id)
                if type(item)=='table' and finite(item.Bait) then foods[#foods+1]={id=id,bait=item.Bait} end
            end
        end
        table.sort(foods,function(a,b)
            if a.id==foodId then return b.id~=foodId end
            if b.id==foodId then return false end
            return a.id<b.id
        end)
    end
    local maximum=api.level.ThrowPowerForLevel(v.level)
    local minimum=math.min(api.level.MinThrowPower or maximum,maximum)
    local bonus=api.game.Throw and api.game.Throw.MeterBonusStuds
    assert(finite(maximum) and finite(minimum) and finite(bonus),'Unknown power bounds')
    local launch=api.area.GetLaunchPosition()
    local missingTotal,blocked=0,nil
    for index,info in ipairs(api.areas.All) do
        local list=type(info)=='table' and (not lib.world or lib.world[info.Key]) and lib.animals[info.Key]
        if type(list)=='table' then
            local missing={}
            for rank,entry in ipairs(list) do
                if type(entry)=='table' and type(entry.ModelName)=='string' and owned[entry.ModelName]~=true then missing[#missing+1]=rank end
            end
            missingTotal=missingTotal+#missing
            if #missing>0 and (not api.areas.IsPlayable or api.areas.IsPlayable(info)) then
                local geometry=api.area.Get(index)
                local length=geometry and geometry.ZStart-geometry.ZEnd
                local samples,tried={},{}
                if finite(length) and length>0 then
                    for step=0,23 do
                        local distance=launch.Z-geometry.ZStart+length*(0.02+0.94*step/23)
                        local power=math.clamp(math.floor(distance-bonus+0.5),minimum,maximum)
                        if not tried[power] then
                            tried[power]=true
                            local position,landed=api.area.ComputeLanding(power+bonus,0)
                            local depth=landed==index and api.area.DepthInArea(index,position.Z)
                            if finite(depth) then samples[#samples+1]={power=power,depth=depth} end
                        end
                    end
                end
                local best,current,original
                local originalId=foodOwner and foodOwner.original
                for _,choice in ipairs(foods) do
                    local top
                    for _,sample in ipairs(samples) do
                        local okW,weights=pcall(lib.roll.Weights,choice.bait,index,sample.depth)
                        if okW and type(weights)=='table' then
                            local chance=0
                            for _,rank in ipairs(missing) do chance=chance+(finite(weights[rank]) and weights[rank] or 0) end
                            if not top or chance>top.chance then
                                top={mode='index',area=info.Key,index=index,power=sample.power>=maximum and 0 or sample.power,
                                    effective=sample.power,depth=sample.depth,level=v.level,selection='Index',chance=chance,
                                    missing=#missing,food=choice.id}
                            end
                        end
                    end
                    if top and choice.id==foodId then current=top end
                    if top and choice.id==originalId then original=top end
                    if top and (not best or top.chance>best.chance) then best=top end
                end
                 
                 
                if original and best and original.chance>=best.chance*0.9 then best=original
                elseif current and best and current.chance>=best.chance*0.9 then best=current end
                if best and best.chance>=INDEX_MIN_CHANCE then return best end
                blocked=blocked or info.Key
            end
        end
    end
    if missingTotal==0 then return nil,'Index complete' end
    return nil,blocked and ('Missing pets in '..blocked..' need more power or a food you own') or 'No playable map with missing pets'
end
function ctx.indexCollectTarget(force)
    if not cfg.IndexCollect then return nil,'Off' end
    if not force and os.clock()<indexCacheAt then return indexCache,indexReason end
    local v=ctx.readDreamland(force)
    local target,reason
    if not v.api then reason=v.reason
    elseif manualOverride then reason='Throw Power changed manually; toggle Auto Collect Index to resume'
    elseif indexMismatch>=3 then reason='Landing mismatch; toggle Auto Collect Index to retry'
    else
        local ok,a,b=pcall(indexTargetFor,v)
        if ok then target,reason=a,b else reason='Map/power data unavailable' end
    end
    indexCache,indexReason,indexCacheAt=target,reason,os.clock()+1
    return target,reason
end
local function indexStatus(text)
    if s.indexCollectStatus==text then return end
    s.indexCollectStatus=text
    pcall(function()
        local button=ctx.view.controls.IndexCollect
        local visual=button and ctx.view.toggleVisuals[button]
        if visual and visual.description then visual.description.Text=text end
    end)
    if cfg.IndexCollect then pcall(ctx.say,'Index: '..text) end
end
 
 
local function foodNow(api)
    local ok,value=pcall(api.data.Get,api.data,'EquippedFood')
    return ok and value or nil
end
local function equipFood(api,foodIndex,label)
    if foodNow(api)==foodIndex then return true end
    if os.clock()<foodRetryAt then return false end
    foodRetryAt=os.clock()+30
    local function confirmed()
        for _=1,30 do
            if foodNow(api)==foodIndex then return true end
            task.wait(0.05)
        end
        return foodNow(api)==foodIndex
    end
    local ok,reply=pcall(api.remote.Invoke,'Shop_Equip',foodIndex)
    if ok and type(reply)=='table' and reply.Ok==true and confirmed() then foodRetryAt=0;return true end
    local pad=ctx.find(workspace,'LocalPlotProps.FoodShop.ActivationCircle')
    if not pad or not pad:IsA('BasePart') then indexStatus('Food shop location unavailable; cannot switch Food');return false end
    indexStatus('Switching to Food '..foodIndex..(label and (' for '..label) or ''))
    local origin=ctx.rootPart().Position
    local done,ran=false,false
    local function trip()
        ran=true
        ctx.move(pad.Position+Vector3.new(0,2.4,0))
        local okAt,replyAt=pcall(api.remote.Invoke,'Shop_Equip',foodIndex)
        done=okAt and type(replyAt)=='table' and replyAt.Ok==true and confirmed()
        if s.alive and s.running then pcall(ctx.move,origin) end
    end
     
    if ctx.withQuietFoodShop then pcall(ctx.withQuietFoodShop,trip) end
    if not ran then xpcall(trip,debug.traceback) end
    if done then foodRetryAt=0 else indexStatus('Food '..foodIndex..' not confirmed; retrying in 30s') end
    return done
end
local function useFood(api,target)
    local now=foodNow(api)
    if now==nil then return false end
    if now==target.food then
        if foodOwner and foodOwner.original==now then foodOwner=nil end
        return true
    end
    if not foodOwner then foodOwner={original=now} end
    s.indexFoodOverride=true
    local ok=equipFood(api,target.food,target.area)
    if ok and foodOwner and foodOwner.original==target.food then foodOwner=nil end
    s.indexFoodOverride=foodOwner~=nil
    return ok
end
local function restoreFood(api)
    if not foodOwner then s.indexFoodOverride=false;return true end
    if foodNow(api)==foodOwner.original or equipFood(api,foodOwner.original,'restore') then
        foodOwner=nil;s.indexFoodOverride=false;indexStatus(cfg.IndexCollect and 'Original Food restored' or 'Off')
        return true
    end
    return false
end
 
 
 
 
local feastLib,feastRetry=nil,0
local feastSnap,feastAt=nil,0
local feastCache,feastReason,feastCacheAt=nil,nil,0
local feastMismatch,armed,armRetryAt=0,nil,0
local GOBBLER_DEPTH=0.04
local function feastStatus(text)
    if s.feastThrowStatus==text then return end
    s.feastThrowStatus=text
    if cfg.FeastGobbler or cfg.FeastIndex then pcall(ctx.say,'Feast: '..text) end
end
function ctx.feastLibraries()
    if feastLib then return feastLib end
    if os.clock()<feastRetry then return end
    local ok,result=pcall(function()
        local rs=game:GetService('ReplicatedStorage')
        local shared=readModule(rs:FindFirstChild('Shared'),'Thanksgiving')
        local config=readModule(rs:FindFirstChild('Config'),'ThanksgivingConfig')
        assert(type(shared.State)=='function' and type(shared.IsEligible)=='function'
            and type(config.Animals)=='table' and type(config.Orders)=='table'
            and type(config.Gobbler)=='table','Unsupported Thanksgiving API')
        return {shared=shared,config=config}
    end)
    if ok then feastLib=result;return result end
    feastRetry=os.clock()+30
end
function ctx.readFeast(force)
    if not force and feastSnap and os.clock()<feastAt then return feastSnap end
    local v=ctx.readDreamland(force)
    local lib=v.api and ctx.feastLibraries()
    local snap
    if not v.api then snap={reason=v.reason}
    elseif not lib then snap={reason='Thanksgiving data unavailable'}
    else
        local ok,value=pcall(function()
            local state=lib.shared.State()
            assert(type(state)=='table','Feast state loading')
            local data=v.api.data:Get('Thanksgiving')
            return {api=v.api,lib=lib,level=v.level,state=state,data=type(data)=='table' and data or {},
                eligible=lib.shared.IsEligible(ctx.player)==true}
        end)
        snap=ok and value or {reason='Thanksgiving data loading'}
    end
    feastSnap,feastAt=snap,os.clock()+0.5
    return snap
end
local function feastCount(f,name,...)
    local fn=f.lib.shared[name]
    if type(fn)~='function' then return 0 end
    local ok,value=pcall(fn,...)
    return ok and tonumber(value) or 0
end
ctx.feastCount=feastCount
 
 
 
 
 
local function megaRule(f)
    if not cfg.FeastMega or not f.lib or f.data.GobblerCaught==true then return nil end
    local goal=f.lib.config.Gobbler.Goal or 100
    return {ready=feastCount(f,'GobblerProgress',f.data)>=goal,mega=feastCount(f,'SandwichCount',f.data,'Mega'),goal=goal}
end
ctx.feastMegaRule=megaRule
local function megaWaitReason(f)
    local rule=megaRule(f)
    local have=feastCount(f,'TotalIngredients',f.data)
    local text='Gobbler '..rule.goal..'/'..rule.goal..' — waiting for a Mega (ingredients '..have..'/9'
    local nextStart=f.state.NextStart
    if type(nextStart)=='number' and not f.state.Active then
        text=text..', next Feast in '..math.max(0,math.floor((nextStart-workspace:GetServerTimeNow())/60))..'m'
    end
    return text..')'
end
ctx.feastMegaWaitReason=megaWaitReason
local function pickSandwich(f,biggest,reserveMega)
    local keys={}
    for _,order in ipairs(f.lib.config.Orders) do if type(order)=='table' and type(order.Key)=='string' then keys[#keys+1]=order.Key end end
    local first,last,step=1,#keys,1
    if biggest then first,last,step=#keys,1,-1 end
    for i=first,last,step do
        local n=feastCount(f,'SandwichCount',f.data,keys[i])
        if keys[i]=='Mega' and reserveMega then n=n-1 end
        if n>0 then return keys[i] end
    end
end
local function landing(api,power,bonus)
    local position,landed=api.area.ComputeLanding(power+bonus,0)
    local depth=type(landed)=='number' and position and api.area.DepthInArea(landed,position.Z) or nil
    return landed,depth
end
 
 
 
local function minimumPower(v,index,goal)
    local api=v.api
    local maximum=api.level.ThrowPowerForLevel(v.level)
    local minimum=math.min(api.level.MinThrowPower or maximum,maximum)
    local bonus=api.game.Throw and api.game.Throw.MeterBonusStuds
    assert(finite(maximum) and finite(minimum) and finite(bonus),'Unknown power bounds')
    local geometry=api.area.Get(index)
    local launch=api.area.GetLaunchPosition()
    local estimate=geometry and math.max(minimum,math.floor(launch.Z-geometry.ZStart+(geometry.ZStart-geometry.ZEnd)*goal-bonus+0.5))
    local function past(power)
        local landed,depth=landing(api,power,bonus)
        if type(landed)~='number' then return false end
        return landed>index or (landed==index and finite(depth) and depth>=goal)
    end
    if not past(maximum) then return nil,estimate,maximum end
    local lo,hi=minimum,maximum
    if past(lo) then hi=lo end
    while hi-lo>1 do
        local mid=math.floor((lo+hi)/2)
        if past(mid) then hi=mid else lo=mid end
    end
    local landed,depth=landing(api,hi,bonus)
    return {power=hi,landed=landed,depth=depth,maximum=maximum},hi,maximum
end
local function playableArea(api,key)
    local index=api.areas.IndexByKey[key]
    local info=index and api.areas.Get(index)
    if not info then return nil end
    if api.areas.IsPlayable and not api.areas.IsPlayable(info) then return nil end
    return index
end
 
function ctx.feastStarfallPower()
    local f=ctx.readFeast()
    if not f.lib then return nil end
    local ok,found,need,maximum=pcall(function()
        local zone=f.lib.config.Gobbler.Zone
        local index=f.api.areas.IndexByKey[zone]
        if not index then return nil end
        return minimumPower(f,index,GOBBLER_DEPTH)
    end)
    if not ok then return nil end
    return {need=found and found.power or need,maximum=maximum,reachable=found~=nil and found.landed==f.api.areas.IndexByKey[f.lib.config.Gobbler.Zone]}
end
local function gobblerTargetFor(f)
    if f.data.GobblerCaught==true then return nil,'Grand Gobbler caught!' end
    local zone=f.lib.config.Gobbler.Zone
    local index=playableArea(f.api,zone)
    if not index then return nil,'Starfall Heights is locked or unavailable' end
    local found,need,maximum=minimumPower(f,index,GOBBLER_DEPTH)
    if not found or found.landed~=index then
        return nil,'Need '..tostring(need)..' power for Starfall Heights (yours '..tostring(maximum)..')'
    end
    local rule=megaRule(f)
    local key
    if rule and rule.ready then
         
        if rule.mega<1 then return nil,megaWaitReason(f) end
        key='Mega'
    else
        key=pickSandwich(f,true,rule~=nil)
        if not key then
            if rule and rule.mega>=1 then return nil,'Keeping 1 Mega for the Gobbler catch; cook more sandwiches' end
            return nil,'No sandwiches; cook more at the Picnic Table'
        end
    end
    return {mode='gobbler',area=zone,index=index,power=found.power>=found.maximum and 0 or found.power,
        effective=found.power,depth=found.depth,level=f.level,selection='Gobbler',sandwich=key}
end
local function feastIndexTargetFor(f)
    local owned=f.api.data:Get('Index')
    if type(owned)~='table' then return nil,'Waiting for Index data' end
    local byZone,order={},{}
    for _,animal in ipairs(f.lib.config.Animals) do
        if type(animal)=='table' and type(animal.Zone)=='string' and type(animal.ModelName)=='string' then
            if not byZone[animal.Zone] then byZone[animal.Zone]={};order[#order+1]=animal.Zone end
            table.insert(byZone[animal.Zone],animal)
        end
    end
    local keys=f.api.areas.IndexByKey
    table.sort(order,function(a,b) return (keys[a] or math.huge)<(keys[b] or math.huge) end)
    local missingTotal,blocked=0,nil
    for _,zone in ipairs(order) do
        local list=byZone[zone]
        local sectioned=false
        for _,animal in ipairs(list) do if finite(animal.Section) then sectioned=true end end
        for _,animal in ipairs(list) do
            if owned[animal.ModelName]~=true then
                missingTotal=missingTotal+1
                local index=playableArea(f.api,zone)
                if index then
                     
                     
                    local lo,hi=0.03,0.93
                    if finite(animal.Section) then lo=(animal.Section-1)/3+0.03
                    elseif sectioned then hi=2/3-0.03 end
                    local goal=lo+math.min(0.1,(hi-lo)/2)
                    local found=minimumPower(f,index,goal)
                    if found and found.landed==index and finite(found.depth) and found.depth>=lo and found.depth<=hi then
                        local key=pickSandwich(f,false,megaRule(f)~=nil)
                        if not key then return nil,'No sandwiches; cook more at the Picnic Table' end
                        return {mode='feast',area=zone,index=index,power=found.power>=found.maximum and 0 or found.power,
                            effective=found.power,depth=found.depth,level=f.level,selection='Feast',sandwich=key,
                            pet=animal.Name or animal.ModelName}
                    end
                    blocked=blocked or (animal.Name or animal.ModelName)
                end
            end
        end
    end
    if missingTotal==0 then return nil,'Feast Index complete' end
    return nil,blocked and (blocked..' needs more throw power') or 'No unlocked map with missing Feast pets'
end
function ctx.feastTarget(force)
    if not (cfg.FeastGobbler or cfg.FeastIndex) then return nil,'Off' end
    if not force and os.clock()<feastCacheAt then return feastCache,feastReason end
    local f=ctx.readFeast(force)
    local target,reason
     
     
    local feastOn=cfg.FeastFarm and f.lib and f.state.Active==true
    if not f.lib then reason=f.reason
    elseif not f.eligible or f.state.Open~=true then reason='Waiting for the Thanksgiving picnic to open'
    elseif f.data.Talked~=true then reason='Talk to the Turkey Chef once to start'
    elseif feastOn then reason='Feast running: farming ingredients; sandwiches are thrown after the Feast'
    elseif manualOverride then reason='Throw Power changed manually; toggle the Feast switch to resume'
    elseif feastMismatch>=3 then reason='Landing mismatch; toggle the Feast switch to retry'
    else
        if cfg.FeastGobbler then
            local ok,a,b=pcall(gobblerTargetFor,f)
            if ok then target,reason=a,b else reason='Map/power data unavailable' end
        end
        if not target and cfg.FeastIndex then
            local ok,a,b=pcall(feastIndexTargetFor,f)
            if ok then target=a;reason=cfg.FeastGobbler and reason or b
                if not a and cfg.FeastGobbler then reason=(reason or '')..' | Index: '..tostring(b) end
            else reason='Map/power data unavailable' end
        end
    end
    feastCache,feastReason,feastCacheAt=target,reason,os.clock()+1
    return target,reason
end
 
 
 
 
 
 
local freezeLib,freezeRetry=nil,0
local freezeSnap,freezeAt=nil,0
local freezeCache,freezeReason,freezeCacheAt=nil,nil,0
local freezeMismatch,freezeMismatchRun=0,nil
 
 
 
local FREEZE_DEPTHS={0.5,0.3,0.15}
 
local freezeTurn,freezeFoodBlockedUntil='Pieces',0
local function freezeStatus(text)
    if s.freezeThrowStatus==text then return end
    s.freezeThrowStatus=text
    if cfg.FreezePieces or cfg.FreezeIndex then pcall(ctx.say,'Deep Freeze: '..text) end
end
function ctx.freezeLibraries()
    if freezeLib then return freezeLib end
    if os.clock()<freezeRetry then return end
    local ok,result=pcall(function()
        local rs=game:GetService('ReplicatedStorage')
        local shared=readModule(rs:FindFirstChild('Shared'),'DeepFreeze')
        local config=readModule(rs:FindFirstChild('Config'),'DeepFreezeConfig')
        assert(type(shared.State)=='function' and type(shared.IsEligible)=='function'
            and type(shared.FrozenZones)=='function' and type(shared.PieceState)=='function'
            and shared.HELD~=nil and type(config.Zones)=='table' and type(config.Animals)=='table',
            'Unsupported Deep Freeze API')
        return {shared=shared,config=config}
    end)
    if ok then freezeLib=result;return result end
    freezeRetry=os.clock()+30
end
function ctx.readFreeze(force)
    if not force and freezeSnap and os.clock()<freezeAt then return freezeSnap end
    local v=ctx.readDreamland(force)
    local lib=v.api and ctx.freezeLibraries()
    local snap
    if not v.api then snap={reason=v.reason}
    elseif not lib then snap={reason='Deep Freeze data unavailable'}
    else
        local ok,value=pcall(function()
            local state=lib.shared.State()
            assert(type(state)=='table','Deep Freeze state loading')
            local data=v.api.data:Get('DeepFreeze')
            data=type(data)=='table' and data or {}
            local frozen={}
            if state.Active==true then
                local okF,list=pcall(lib.shared.FrozenZones,state)
                for _,zone in ipairs(okF and type(list)=='table' and list or {}) do
                    if type(zone)=='string' then frozen[#frozen+1]=zone end
                end
            end
            local pieces={}
            for _,zone in ipairs(lib.config.Zones) do
                local okP,piece=pcall(lib.shared.PieceState,data,zone)
                pieces[zone]=okP and (piece==lib.shared.HELD and 'held' or piece==lib.shared.PLACED and 'placed') or 'missing'
            end
            return {api=v.api,lib=lib,level=v.level,state=state,data=data,frozen=frozen,pieces=pieces,
                eligible=lib.shared.IsEligible(ctx.player)==true}
        end)
        snap=ok and value or {reason='Deep Freeze data loading'}
    end
    freezeSnap,freezeAt=snap,os.clock()+0.5
    return snap
end
local function freezeByArea(f)
    local keys=f.api.areas.IndexByKey
    local list={}
    for _,zone in ipairs(f.frozen) do
        local index=playableArea(f.api,zone)
        if index then list[#list+1]={zone=zone,index=index} end
    end
    table.sort(list,function(a,b) return (keys[a.zone] or math.huge)<(keys[b.zone] or math.huge) end)
    return list
end
 
 
local function freezePieceTargetFor(f,only)
    local blocked
    for _,entry in ipairs(freezeByArea(f)) do
        if f.pieces[entry.zone]=='missing' and (not only or only==entry.zone) then
            local need
            for _,goal in ipairs(FREEZE_DEPTHS) do
                local found,estimate=minimumPower(f,entry.index,goal)
                need=need or estimate
                if found and found.landed==entry.index and finite(found.depth) and found.depth<0.9 then
                    return {mode='freeze',area=entry.zone,index=entry.index,power=found.power>=found.maximum and 0 or found.power,
                        effective=found.power,depth=found.depth,level=f.level,selection='Pieces'}
                end
            end
            blocked=blocked or (entry.zone..' needs more power')
        end
    end
    return nil,blocked or 'Every frozen map piece is already collected'
end
 
 
local function freezeIndexTargetFor(f,onlyZone)
    local lib=indexLibraries()
    if not lib then return nil,'Native Index roll data unavailable' end
    local owned=f.api.data:Get('Index')
    if type(owned)~='table' then return nil,'Waiting for Index data' end
    local current=f.api.data:Get('EquippedFood') or 1
    local food=lib.foods.Get(current)
    if type(food)~='table' or not finite(food.Bait) then return nil,'Unknown equipped food' end
    local original=foodOwner and foodOwner.original or current
    local foods={{id=current,bait=food.Bait}}
    local ownedFoods=f.api.data:Get('OwnedFoods')
    if type(ownedFoods)=='table' and os.clock()>=freezeFoodBlockedUntil then
        for key,value in pairs(ownedFoods) do
            local id=tonumber(key)
            local item=value==true and id and id~=current and id>=1 and id%1==0 and lib.foods.Get(id)
            if type(item)=='table' and finite(item.Bait) then foods[#foods+1]={id=id,bait=item.Bait} end
        end
        table.sort(foods,function(a,b) return a.id<b.id end)
    end
    local api=f.api
    local maximum=api.level.ThrowPowerForLevel(f.level)
    local minimum=math.min(api.level.MinThrowPower or maximum,maximum)
    local bonus=api.game.Throw and api.game.Throw.MeterBonusStuds
    assert(finite(maximum) and finite(minimum) and finite(bonus),'Unknown power bounds')
    local launch=api.area.GetLaunchPosition()
    local missingTotal,best,blocked=0,nil,nil
    for _,animal in ipairs(f.lib.config.Animals) do
        if type(animal)=='table' and type(animal.ModelName)=='string' and owned[animal.ModelName]~=true then missingTotal=missingTotal+1 end
    end
    if missingTotal==0 then return nil,'Deep Freeze Index complete' end
    for _,entry in ipairs(freezeByArea(f)) do
      if not onlyZone or entry.zone==onlyZone then
        local ranks={}
        for _,animal in ipairs(f.lib.config.Animals) do
            if type(animal)=='table' and animal.Zone==entry.zone and owned[animal.ModelName]~=true
                and type(animal.Ranks)=='table' and finite(animal.Ranks[1]) and finite(animal.Ranks[2]) then
                for r=animal.Ranks[1],animal.Ranks[2] do ranks[#ranks+1]=r end
            end
        end
        if #ranks>0 then
            local geometry=api.area.Get(entry.index)
            local length=geometry and geometry.ZStart-geometry.ZEnd
            local tried,samples={},{}
            local top,own,now
            if finite(length) and length>0 then
                for step=0,23 do
                     
                    local distance=launch.Z-geometry.ZStart+length*(0.12+0.76*step/23)
                    local power=math.clamp(math.floor(distance-bonus+0.5),minimum,maximum)
                    if not tried[power] then
                        tried[power]=true
                        local position,landed=api.area.ComputeLanding(power+bonus,0)
                        local depth=landed==entry.index and api.area.DepthInArea(entry.index,position.Z)
                        if finite(depth) then samples[#samples+1]={power=power,depth=depth} end
                    end
                end
            end
            for _,choice in ipairs(foods) do
                local pick
                for _,sample in ipairs(samples) do
                    local okW,weights=pcall(lib.roll.Weights,choice.bait,entry.index,sample.depth)
                    if okW and type(weights)=='table' then
                        local chance=0
                        for _,r in ipairs(ranks) do chance=chance+(finite(weights[r]) and weights[r] or 0) end
                        if not pick or chance>pick.chance then
                            pick={mode='freeze',area=entry.zone,index=entry.index,power=sample.power>=maximum and 0 or sample.power,
                                effective=sample.power,depth=sample.depth,level=f.level,selection='Index',chance=chance,food=choice.id}
                        end
                    end
                end
                if pick and choice.id==original then own=pick end
                if pick and choice.id==current then now=pick end
                if pick and (not top or pick.chance>top.chance) then top=pick end
            end
             
             
            if top and own and own.chance>=top.chance*0.9 then top=own
            elseif top and now and now.chance>=top.chance*0.9 then top=now end
            if top and top.chance>=INDEX_MIN_CHANCE then
                if not best or top.chance>best.chance then best=top end
            else blocked=blocked or entry.zone end
        end
      end
    end
    if best then return best end
    return nil,blocked and ('Missing frozen pets in '..blocked..' need more power or a food you own') or 'No missing frozen pets in the frozen maps'
end
function ctx.freezeTarget(force)
    if not (cfg.FreezePieces or cfg.FreezeIndex) then return nil,'Off' end
    if not force and os.clock()<freezeCacheAt then return freezeCache,freezeReason end
    local f=ctx.readFreeze(force)
    local target,reason
    if not f.lib then reason=f.reason
    elseif not f.eligible or f.state.Open~=true then reason='Waiting for Deep Freeze to open'
    elseif f.data.Talked~=true then reason='Talk to Captain Skip once to start'
    elseif f.state.Active~=true then reason='Waiting for the next freeze'
    elseif freezeMismatchRun~=f.state.RunStart and (function() freezeMismatchRun=f.state.RunStart;freezeMismatch=0 end)() then
    elseif #f.frozen==0 then reason='No frozen maps right now'
    elseif manualOverride then reason='Throw Power changed manually; toggle a Deep Freeze switch to resume'
    elseif freezeMismatch>=3 then reason='Landing mismatch; toggle a Deep Freeze switch to retry'
    else
        local ok,a,b=pcall(function()
            local piece,pieceReason,index,indexReason
            if cfg.FreezePieces then piece,pieceReason=freezePieceTargetFor(f) end
            if cfg.FreezeIndex then index,indexReason=freezeIndexTargetFor(f) end
            if not (piece and index) then
                if piece or index then return piece or index end
                if cfg.FreezePieces and cfg.FreezeIndex then return nil,tostring(pieceReason)..' | Index: '..tostring(indexReason) end
                return nil,pieceReason or indexReason
            end
             
            local function both(zone)
                local aimed=freezePieceTargetFor(f,zone) and freezeIndexTargetFor(f,zone)
                if aimed then aimed.selection='Both' end
                return aimed
            end
             
             
            local always={}
            for _,zone in ipairs(type(f.lib.config.AlwaysFrozen)=='table' and f.lib.config.AlwaysFrozen or {}) do always[zone]=true end
            for _,entry in ipairs(freezeByArea(f)) do
                local aimed=f.pieces[entry.zone]=='missing' and not always[entry.zone] and both(entry.zone)
                if aimed then return aimed end
            end
            if freezeTurn=='Index' then return index end
            return both(piece.area) or piece
        end)
        if ok then target,reason=a,b else reason='Map/power data unavailable' end
    end
    freezeCache,freezeReason,freezeCacheAt=target,reason,os.clock()+1
    return target,reason
end
local function freezeSignature(api)
    local ok,data=pcall(api.data.Get,api.data,'DeepFreeze')
    data=ok and type(data)=='table' and data or {}
    local parts={tostring(data.Cubes)}
    local lib=freezeLib
    if lib then
        for _,zone in ipairs(lib.config.Zones) do
            local okP,piece=pcall(lib.shared.PieceState,data,zone)
            parts[#parts+1]=okP and tostring(piece) or '?'
        end
    end
    return table.concat(parts,'|')
end
local function gobblerSignature(api)
    local ok,data=pcall(api.data.Get,api.data,'Thanksgiving')
    data=ok and type(data)=='table' and data or {}
    local parts={tostring(data.Gobbler),tostring(data.GobblerCaught)}
    if type(data.Sandwiches)=='table' then
        for _,key in ipairs({'Regular','Big','Mega'}) do parts[#parts+1]=tostring(data.Sandwiches[key]) end
    end
    return table.concat(parts,'|')
end
 
 
 
 
function ctx.onThrowMeterOpen()
    local target=s.dreamlandTarget
    if not s.dreamlandThrowActive or not target or not target.sandwich or not cache then return end
    if armed==target.sandwich then return end
    local ok,reply=pcall(cache.remote.Invoke,'Throw_UseSandwich',target.sandwich)
    if ok and type(reply)=='table' and reply.Ok==true then
        armed=target.sandwich
        if receipt then receipt.armed=true end
        return true
    end
    armRetryAt=os.clock()+30
    local reason=type(reply)=='table' and reply.Reason or (not ok and 'error' or nil)
    if receipt then receipt.armError=tostring(reason or 'refused') end
    feastStatus('Sandwich not armed'..(reason and (' ('..tostring(reason)..')') or '')..'; this throw used food, retrying in 30s')
    return false
end
local function disarmSandwich(api)
    if not armed then return true end
     
     
    pcall(api.remote.Invoke,'Throw_UseSandwich',nil)
    armed=nil
    return true
end
 
local function pickTarget(force)
    local target,reason
    if cfg.DreamlandAuto then target,reason=ctx.dreamlandTarget(force) end
    if target then return target end
     
    if cfg.FreezePieces or cfg.FreezeIndex then
        local t2,r2=ctx.freezeTarget(force)
        if t2 then return t2 end
        freezeStatus(r2 or 'Waiting')
    end
    if cfg.FeastGobbler or cfg.FeastIndex then
        local t2,r2=ctx.feastTarget(force)
        if t2 then return t2 end
        feastStatus(r2 or 'Waiting')
        if not cfg.IndexCollect and not cfg.DreamlandAuto then return nil,r2 end
    end
    if cfg.IndexCollect then
        local t2,r2=ctx.indexCollectTarget(force)
        if not t2 then indexStatus(r2 or 'Waiting') end
        if t2 or not cfg.DreamlandAuto then return t2,r2 end
    end
    return nil,reason
end
function ctx.dreamlandClaimReady()
    if not cfg.DreamlandClaim then return false end
    local v=ctx.readDreamland()
    if not v.api or not v.api.zones or not v.eligible or not v.event.Open or v.data.Talked~=true then return false end
    for i,m in ipairs(v.api.zones.Milestones) do
        local claimed=v.data.Claimed
        local done=type(claimed)=='table' and (claimed[i]==true or claimed[tostring(i)]==true)
        local pending=claimPending[i]
        if not done and finite(m.Unique) and v.caught>=m.Unique then
            return not pending or (not pending.accepted and os.clock()>=pending.retryAt)
        end
    end
    return false
end
function ctx.dreamlandPriorityReady()
    if not s.alive or not s.running or ctx.dreamlandForeignEvent() then return false end
    return (cfg.DreamlandAuto and ctx.dreamlandTarget()~=nil) or ctx.dreamlandClaimReady()
        or (cfg.IndexCollect==true and ctx.indexCollectTarget()~=nil)
        or ((cfg.FeastGobbler or cfg.FeastIndex) and ctx.feastTarget()~=nil)
        or ((cfg.FreezePieces or cfg.FreezeIndex) and ctx.freezeTarget()~=nil)
end
function ctx.dreamlandThrowAllowed()
    if not s.dreamlandThrowActive or ctx.dreamlandForeignEvent() then return false end
    local target=s.dreamlandTarget
    if target and (target.mode=='gobbler' or target.mode=='feast' or target.mode=='freeze') then
        if not (target.mode=='gobbler' and cfg.FeastGobbler or target.mode=='feast' and cfg.FeastIndex
            or target.mode=='freeze' and (cfg.FreezePieces or cfg.FreezeIndex)) then return false end
        if target.mode=='freeze' then
            local f=ctx.readFreeze(true)
            if not f.lib or f.state.Active~=true then return false end
            if target.food and foodNow(f.api)~=target.food then return false end
        end
        local v=ctx.readDreamland(true)
        if not v.api or v.level~=target.level then return false end
        local ok,value=pcall(v.api.data.Get,v.api.data,'ThrowPower')
        return ok and (value or 0)==target.power
    end
    if target and target.mode=='index' then
        if not cfg.IndexCollect then return false end
        local v=ctx.readDreamland(true)
        if not v.api or v.level~=target.level or foodNow(v.api)~=target.food then return false end
        local ok,value=pcall(v.api.data.Get,v.api.data,'ThrowPower')
        return ok and (value or 0)==target.power
    end
    if not cfg.DreamlandAuto then return false end
    if not target or target.selection~=cfg.DreamlandTarget then return false end
    local v=ctx.readDreamland(true)
    if not v.api or v.event.Active~=true or not v.eligible or v.level~=target.level then return false end
    local ok,value=pcall(v.api.data.Get,v.api.data,'ThrowPower')
    return ok and (value or 0)==target.power
end
local function powerValue(api)
    local value=api.data:Get('ThrowPower')
    if value==nil then return 0 end
    return finite(value) and value or nil
end
local function updatePending(api)
    if not pendingPower then return true end
    local value=powerValue(api)
    if value==pendingPower.applied then
        owner=pendingPower;pendingPower=nil;return true
    end
    if value~=nil and value~=pendingPower.previous then
        pendingPower=nil;owner=nil;manualOverride=true;status('Throw Power changed manually; Auto paused')
    end
    if pendingPower and pendingPower.failed and value==pendingPower.previous and os.clock()-pendingPower.started>=30 then
        pendingPower=nil
    end
    return false
end
function ctx.dreamlandCleanupPending() return owner~=nil or pendingPower~=nil or receipt~=nil or foodOwner~=nil or armed~=nil end
local function restorePower(cleanup)
    local api=cache
    if not api or not idle(api,false,cleanup) then return false end
    if not updatePending(api) then return false end
    if not owner then return true end
    local value=powerValue(api)
    if value==nil then return false end
    if value~=owner.applied then
        if cfg.DreamlandAuto and value~=owner.original then manualOverride=true end
        owner=nil;return true
    end
    if restoring or owner.restoreAccepted or os.clock()<(owner.restoreRetryAt or 0)
        or (not cleanup and os.clock()<nextWrite) then return false end
    local original=owner.original
    owner.restoreRetryAt=os.clock()+30
    nextWrite=os.clock()+30;restoring=true
    local ok,reply=pcall(api.remote.Invoke,'Player_SetThrowPower',original)
    restoring=false
    if ok and type(reply)=='table' and reply.Ok==true then
         
         
        owner.restoreAccepted=true
    end
    if powerValue(api)==original then owner=nil;return true end
    return false
end
local function applyPower(v,target)
    local api=v.api
    if not idle(api,false) or os.clock()<nextWrite then return false end
    if not updatePending(api) then status('Waiting for Throw Power confirmation');return false end
    if owner and owner.restoreAccepted then return false end
    local value=powerValue(api)
    if value==nil then status('Throw Power data unavailable');return false end
    if owner and value~=owner.applied then owner=nil;manualOverride=true;status('Throw Power changed manually; Auto paused');return false end
    if value==target.power then return true end
    local original=owner and owner.original or value
    pendingPower={original=original,previous=value,applied=target.power,started=os.clock()}
     
     
    nextWrite=os.clock()+2
    local ok,reply=pcall(api.remote.Invoke,'Player_SetThrowPower',target.power)
    if not ok or type(reply)~='table' or reply.Ok~=true then
        pendingPower.failed=true;nextWrite=os.clock()+30
        status('Throw Power not confirmed; waiting');return false
    end
    updatePending(api)
    if not s.alive then pcall(restorePower,true);return false end
    if pendingPower then status('Waiting for Throw Power confirmation') end
    return not pendingPower and powerValue(api)==target.power
end
local function settleReceipt()
    if not receipt then return true end
    if locked() then return false end
    local v=ctx.readDreamland(true)
    if not v.api then return false end
    local before=receipt.before
    local gained=false
    local mode=receipt.mode
    local source=v.data.Caught
    if mode=='index' or mode=='feast' or mode=='freeze' then local ok,index=pcall(v.api.data.Get,v.api.data,'Index');source=ok and index or nil end
    local newPet=false
    if mode=='freeze' then
        for name,value in pairs(type(source)=='table' and source or {}) do if value==true and not before[name] then newPet=true end end
        gained=newPet or freezeSignature(v.api)~=receipt.signature
    elseif mode=='gobbler' then gained=gobblerSignature(v.api)~=receipt.signature
    else for name,value in pairs(type(source)=='table' and source or {}) do if value==true and not before[name] then gained=true end end end
    local say=(mode=='index' and indexStatus) or ((mode=='feast' or mode=='gobbler') and feastStatus)
        or (mode=='freeze' and freezeStatus) or status
    if receipt.resolvedArea and receipt.resolvedArea~=receipt.area then
        if mode=='index' then indexMismatch=indexMismatch+1
        elseif mode=='feast' or mode=='gobbler' then feastMismatch=feastMismatch+1
        elseif mode=='freeze' then freezeMismatch=freezeMismatch+1
        else mismatchCount=mismatchCount+1 end
        say('Landed in '..tostring(receipt.resolvedArea)..' instead of '..tostring(receipt.area)..'; retrying')
        retryThrow=os.clock()+30
    elseif gained then
        if mode=='index' then indexCacheAt=0;say('New Index pet in '..receipt.area)
        elseif mode=='feast' then feastCacheAt=0;say('New Feast pet in '..receipt.area)
        elseif mode=='freeze' then
            freezeCacheAt=0;freezeAt=0
            local f=ctx.readFreeze(true)
            local held=f.pieces and f.pieces[receipt.area]=='held'
            say((held and ('Ice Monster piece from '..receipt.area..'!') or newPet and ('New frozen pet in '..receipt.area))
                or ('Ice cube in '..receipt.area))
        elseif mode=='gobbler' then
            feastCacheAt=0;feastAt=0
            local f=ctx.readFeast(true)
            local progress=f.lib and feastCount(f,'GobblerProgress',f.data) or 0
            say(f.data and f.data.GobblerCaught==true and 'Grand Gobbler caught!'
                or ('Gobbler '..progress..' / '..tostring(f.lib and f.lib.config.Gobbler.Goal or 100)))
        else say('Collection '..v.caught..'/'..v.total..' — new pet') end
    elseif os.clock()<receipt.waitUntil then
        say((mode=='index' or mode=='feast') and 'Waiting for Index data' or mode=='gobbler' and 'Waiting for Feast data'
            or mode=='freeze' and 'Waiting for Deep Freeze data'
            or 'Waiting for Collection data');return false
    elseif mode=='index' then say('No new Index pet this throw; retrying '..receipt.area)
    elseif mode=='feast' then say('No new Feast pet this throw; retrying '..receipt.area)
    elseif mode=='freeze' then say('No ice cube this throw; retrying '..receipt.area)
    elseif receipt.armError then say('Sandwich not armed ('..receipt.armError..'); retrying in 30s')
    elseif mode=='gobbler' then say('Gobbler progress not confirmed; retrying')
    else say('Collection '..v.caught..'/'..v.total..' — no new entry confirmed') end
    receipt=nil;s.dreamlandThrowActive=false;s.dreamlandTarget=nil
    return true
end
function ctx.noteDreamlandResolve(result)
    if not s.alive or not s.throwCommitted or not receipt or not s.dreamlandThrowActive
        or type(result)~='table' or result.Ok~=true then return end
    local index=result.AreaIndex
    if finite(index) and cache then
        local area=cache.areas.Get(index)
        if area then receipt.resolvedArea=area.Key end
    end
end
function ctx.dreamlandCinemaReturned()
    if receipt then receipt.waitUntil=os.clock()+3 end
end
local function claim(v)
    if not cfg.DreamlandClaim or not v.api.zones or not v.eligible or not v.event.Open or v.data.Talked~=true then return false end
    local api=v.api
    if not idle(api,false) then return false end
    for i,milestone in ipairs(api.zones.Milestones) do
        local claimed=v.data.Claimed
        if type(claimed)=='table' and (claimed[i]==true or claimed[tostring(i)]==true) then
            claimPending[i]=nil
        elseif finite(milestone.Unique) and v.caught>=milestone.Unique then
            local pending=claimPending[i]
            if pending and (pending.accepted or os.clock()<pending.retryAt) then return false end
            if not cfg.DreamlandClaim or not idle(api,false) then return false end
            pending={retryAt=os.clock()+30};claimPending[i]=pending
            local ok,reply=pcall(api.remote.Invoke,'Dreamland_Action','Claim',i)
            pending.accepted=ok and type(reply)=='table' and reply.Ok==true
            readAt=0
            status(pending.accepted and ('Reward '..milestone.Unique..': waiting for confirmation') or 'Reward not confirmed; waiting')
            return true
        end
    end
    return false
end
function ctx.serviceDreamland()
    if not s.alive or not s.running then return false end
    if ctx.dreamlandForeignEvent() then status('Waiting for '..ctx.dreamlandForeignEvent());return true end
    if locked() then return false end
    if receipt and not settleReceipt() then return true end
    local v=ctx.readDreamland(true)
    if not v.api then
        if cfg.DreamlandAuto or cfg.DreamlandClaim then status(v.reason) end
        if cfg.IndexCollect then indexStatus(v.reason) end
        if cfg.FeastGobbler or cfg.FeastIndex then feastStatus(v.reason) end
        if cfg.FreezePieces or cfg.FreezeIndex then freezeStatus(v.reason) end
        return false
    end
     
    if armed and not receipt and idle(v.api,false) then disarmSandwich(v.api) end
    if owner and owner.restoreAccepted then
        if powerValue(v.api)==owner.original then owner=nil
        elseif powerValue(v.api)~=owner.applied then owner=nil;manualOverride=true
        else status('Waiting for power restore');return true end
    end
    if ctx.dreamlandClaimReady() and ctx.training() then
        if not idle(v.api,true) then return true end
        local ok=pcall(ctx.stopTraining)
        if not ok then status('Waiting for training before reward');return true end
    end
    if cfg.DreamlandClaim and claim(v) then return true end
    local target,reason=pickTarget(true)
    if not target then
        if foodOwner and idle(v.api,false) then restoreFood(v.api);return true end
        if owner or pendingPower then restorePower();return true end
        if cfg.DreamlandAuto then status(reason) end
        return false
    end
    if os.clock()<retryThrow then return true end
    if ctx.training() then
        if not idle(v.api,true) then return true end
        local ok=pcall(ctx.stopTraining)
        if not ok then status('Waiting for training to stop');return true end
    end
    if not idle(v.api,false) then status('Waiting for native idle state');return true end
    if target.mode=='index' then
        if not useFood(v.api,target) then return true end
    elseif target.mode=='freeze' and target.food then
        if not useFood(v.api,target) then
             
            freezeFoodBlockedUntil=os.clock()+60;freezeCacheAt=0
            freezeStatus('Food switch refused; using the equipped food');return true
        end
    elseif target.mode=='freeze' and foodOwner and cfg.FreezeIndex then
         
    elseif foodOwner then
         
        if not restoreFood(v.api) then return true end
    end
    if not applyPower(v,target) then return true end
    if not ctx.dreamlandPriorityReady() or not idle(v.api,false) then return true end
    local current=pickTarget(true)
    if not current or current.power~=target.power or current.area~=target.area then return true end
     
    if target.sandwich and os.clock()<armRetryAt then return true end
    local source=v.data.Caught
    if target.mode=='index' or target.mode=='feast' or target.mode=='freeze' then source=v.api.data:Get('Index') end
    local before={};for name,value in pairs(type(source)=='table' and source or {}) do before[name]=value==true end
    local oldCount=s.completedThrows or 0
    receipt={before=before,waitUntil=os.clock()+6,area=target.area,mode=target.mode,
        signature=target.mode=='gobbler' and gobblerSignature(v.api) or target.mode=='freeze' and freezeSignature(v.api) or nil}
    s.dreamlandThrowActive=true;s.dreamlandTarget=target
    s.throwSessionActive=true
    if target.mode=='index' then
        indexStatus(string.format('Target %s — power %d — %d missing, %.0f%% chance',target.area,target.effective,target.missing,target.chance*100))
    elseif target.mode=='gobbler' then feastStatus(target.sandwich..' sandwich -> '..target.area..' — power '..target.effective)
    elseif target.mode=='feast' then feastStatus(target.sandwich..' sandwich -> '..tostring(target.pet)..' ('..target.area..') — power '..target.effective)
    elseif target.mode=='freeze' then
        freezeStatus(target.selection=='Both' and string.format('Frozen %s for its piece + %.0f%% missing-pet chance — power %d',target.area,(target.chance or 0)*100,target.effective)
            or target.selection=='Index' and string.format('Frozen %s — power %d — %.0f%% missing-pet chance',target.area,target.effective,(target.chance or 0)*100)
            or ('Frozen '..target.area..' for its Ice Monster piece — power '..target.effective))
    else status('Target '..target.area..' — power '..target.effective) end
    local ok=ctx.runOptional('Throw',ctx.doThrow)
    s.throwSessionActive=false
    if (s.completedThrows or 0)>oldCount then armed=nil end  
    if not locked() then
        if not ok or (s.completedThrows or 0)<=oldCount then
            receipt=nil;s.dreamlandThrowActive=false;s.dreamlandTarget=nil;retryThrow=os.clock()+3
            if armed then disarmSandwich(v.api) end
        else
            if target.mode=='freeze' then freezeTurn=freezeTurn=='Pieces' and 'Index' or 'Pieces';freezeCacheAt=0 end
            receipt.waitUntil=os.clock()+3
            settleReceipt()
            if ctx.actionActive('Equip') then ctx.runOptional('Equip',ctx.doEquip) end
        end
    end
    return true
end
function ctx.dreamlandSettingsChanged(key)
    readAt=0;retryThrow=0
    if key=='DreamlandAuto' or key=='DreamlandTarget' then manualOverride=false;mismatchCount=0 end
    if key=='FeastGobbler' or key=='FeastIndex' or key=='FeastFarm' or key=='FeastMega' then
        manualOverride=false;feastMismatch=0;feastCacheAt=0;armRetryAt=0
        if not (cfg.FeastGobbler or cfg.FeastIndex) then s.feastThrowStatus=nil end
    end
    if key=='FreezePieces' or key=='FreezeIndex' then
        manualOverride=false;freezeMismatch=0;freezeCacheAt=0;freezeAt=0;freezeFoodBlockedUntil=0;freezeTurn='Pieces'
        if not (cfg.FreezePieces or cfg.FreezeIndex) then s.freezeThrowStatus=nil end
    end
    if key=='IndexCollect' then manualOverride=false;indexMismatch=0;indexCacheAt=0;foodRetryAt=0
        if not cfg.IndexCollect then s.indexCollectStatus=nil end end
     
end
function ctx.restoreDreamlandWhenStopped()
    if s.running or s.busy then return end
    if receipt and not locked() then settleReceipt() end
    if owner or pendingPower then restorePower(true) end
end
function ctx.refreshDreamlandView()
    if not ctx.view.dreamlandTitle or not ctx.state.alive then return end
    if ctx.view.activeTab~='Dreamland' and not cfg.DreamlandAuto and not cfg.DreamlandClaim
        and not ctx.dreamlandCleanupPending() then return end
    local v=ctx.readDreamland()
    local body=v.reason or ''
    local message=s.dreamlandStatus or 'Ready'
    if v.api then
        local now=workspace:GetServerTimeNow()
        local deadline=v.event.Active and v.event.RunEnd or v.event.NextStart
        local seconds=finite(deadline) and math.max(0,math.floor(deadline-now))
        body=(v.event.Active and 'Ends in ' or 'Next event in ')
            ..(seconds and string.format('%d:%02d',math.floor(seconds/60),seconds%60) or '--:--')
        if not v.event.Active then message='Waiting for the next Dreamland event'
        elseif not cfg.DreamlandAuto then message='Auto Dreamland is OFF' end
    end
    ctx.paintDreamlandCollection(v,body,message)
end
table.insert(ctx.disposers,function()
     
     
    if cache and (owner or pendingPower) then pcall(restorePower,true) end
    if cache and armed then pcall(cache.remote.Invoke,'Throw_UseSandwich',nil);armed=nil end
     
    if cache and foodOwner then
        local original=foodOwner.original
        foodOwner=nil;s.indexFoodOverride=false
        pcall(cache.remote.Invoke,'Shop_Equip',original)
    end
end)
end


 
 
 
 
 
 
 
 
MODULES.feast_event = function(ctx)
local cfg,s=ctx.cfg,ctx.state
local nextService,needTrip,backoffUntil=0,false,0
local lastSaid
local REASONS={NotEnough='Not enough ingredients',NothingToClaim='Nothing to claim yet',
    Closed='The picnic is closed right now',TooFast='Slowing down',TooFar='Too far from the Turkey Chef'}
local function finite(v) return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
local function anyFeast() return cfg.FeastFarm or cfg.FeastCook or cfg.FeastClaim or cfg.FeastGobbler or cfg.FeastIndex end
local function cookEnabled() return cfg.FeastCook==true end
function ctx.feastServiceEnabled() return cookEnabled() or cfg.FeastClaim or cfg.FeastMega==true end
local function say(text)
    s.feastStatus=text
    if text~=lastSaid then
        lastSaid=text
        if ctx.log then pcall(ctx.log,'FEAST_STATE',{text=text}) end
        if cookEnabled() or cfg.FeastClaim then pcall(ctx.say,'Feast: '..text) end
    end
end
function ctx.feastFarmActive()
    if not cfg.FeastFarm or not ctx.readFeast then return false end
    local f=ctx.readFeast()
    return f.lib~=nil and f.eligible==true and f.state.Active==true
end
local function count(f,name,...) return ctx.feastCount and ctx.feastCount(f,name,...) or 0 end
local function orderCost(f,key)
    for _,order in ipairs(f.lib.config.Orders) do
        if type(order)=='table' and order.Key==key and finite(order.Ingredients) then return order.Ingredients end
    end
end
local function nextJob(f)
    if cfg.FeastClaim and count(f,'RewardsPending',f.data)>=1 then return {action='Claim',feature='FeastClaim'} end
     
     
    local rule=ctx.feastMegaRule and ctx.feastMegaRule(f)
    if rule and rule.ready and rule.mega<1 then
        local cost=orderCost(f,'Mega')
        if cost and count(f,'TotalIngredients',f.data)>=cost then
            return {action='Cook',key='Mega',feature=cfg.FeastCook and 'FeastCook' or 'FeastMega',cost=cost}
        end
        return nil,'mega'
    end
    if cookEnabled() then
        local cost=orderCost(f,cfg.FeastCookSize)
        if cost and count(f,'TotalIngredients',f.data)>=cost then
            return {action='Cook',key=cfg.FeastCookSize,feature='FeastCook',cost=cost}
        end
    end
end
local function signature(f)
    return count(f,'TotalIngredients',f.data)..'|'..count(f,'TotalSandwiches',f.data)..'|'..tostring(f.data.RewardsClaimed)
end
 
local function invoke(f,job)
    local before=signature(f)
    local ok,reply
    if job.action=='Cook' then ok,reply=pcall(f.api.remote.Invoke,'Thanksgiving_Action','Cook',job.key)
    else ok,reply=pcall(f.api.remote.Invoke,'Thanksgiving_Action','Claim') end
    local accepted=ok and type(reply)=='table' and reply.Ok==true
    local reason=type(reply)=='table' and reply.Reason or (not ok and 'error' or nil)
    if ctx.log then pcall(ctx.log,'FEAST_REPLY',{action=job.action,key=job.key,accepted=accepted,reason=reason}) end
    if accepted then
        for _=1,30 do
            local fresh=ctx.readFeast(true)
            if fresh.lib and signature(fresh)~=before then break end
            task.wait(0.05)
        end
        if job.action=='Cook' then say('Cooked a '..job.key..' sandwich')
        else
            local names={}
            for _,reward in ipairs(type(reply.Rewards)=='table' and reply.Rewards or {}) do
                if type(reward)=='table' and reward.Name then names[#names+1]=tostring(reward.Name) end
            end
            say('Chef reward claimed'..(#names>0 and (': '..table.concat(names,', ')) or ''))
        end
    end
    return accepted,reason
end
 
local function runJobs(atTable)
    local done=0
    for _=1,40 do
        if not s.alive or not s.running then break end
        local f=ctx.readFeast(true)
        if not f.lib then break end
        local job=nextJob(f)
        if not job then break end
        local accepted,reason=invoke(f,job)
        if accepted then done=done+1
        elseif reason=='TooFar' and not atTable then needTrip=true;return done,'TooFar'
        elseif reason=='TooFast' then task.wait(1.2)
        else
            say((REASONS[reason] or ('Request refused'..(reason and (' ('..tostring(reason)..')') or '')))..'; retrying in 30s')
            backoffUntil=os.clock()+30
            break
        end
        task.wait(0.25)
    end
    return done
end
local function tableSpot()
    local picnic=workspace:FindFirstChild('ThanksgivingPicnic')
    if not picnic then return nil end
    local function at(path)
        local node=ctx.find(picnic,path)
        if node and node:IsA('Attachment') then return node.WorldPosition end
        if node and node:IsA('BasePart') then return node.Position end
        if node and node:IsA('Model') then
            local ok,pivot=pcall(node.GetPivot,node)
            if ok then return pivot.Position end
        end
    end
    local tablePos=at('OpenPromptAnchor')
    local chefPos=at('TurkeyChef.TalkPromptAnchor') or at('TurkeyChef')
    if tablePos and chefPos then
        return Vector3.new((tablePos.X+chefPos.X)/2,math.max(tablePos.Y,chefPos.Y),(tablePos.Z+chefPos.Z)/2)
    end
    return tablePos or chefPos
end
local function trip(job)
    local spot=tableSpot()
    if not spot then say('Picnic Table not found in the world');backoffUntil=os.clock()+30;return end
    local origin=ctx.rootPart().Position
    say('Going to the Picnic Table')
    ctx.move(spot+Vector3.new(0,1,0),0.4)
    runJobs(true)
    if s.alive and s.running then pcall(ctx.move,origin) end
end
function ctx.serviceFeast()
    if not s.alive or not s.running or not ctx.feastServiceEnabled() then return false end
    if os.clock()<nextService or os.clock()<backoffUntil then return false end
    nextService=os.clock()+2
    if not ctx.readFeast or not ctx.dreamlandIdle then return false end
    local f=ctx.readFeast(true)
    if not f.lib then say(f.reason or 'Thanksgiving data unavailable');return false end
    if not f.eligible or f.state.Open~=true then say('Waiting for the Thanksgiving picnic to open');return false end
    if f.data.Talked~=true then say('Talk to the Turkey Chef once to start');return false end
    local job,why=nextJob(f)
    if not job then
        if why=='mega' then
            say('Gobbler 100/100: saving ingredients for a Mega '..count(f,'TotalIngredients',f.data)..' / 9')
        elseif cookEnabled() then
            local cost=orderCost(f,cfg.FeastCookSize) or 0
            say('Ingredients '..count(f,'TotalIngredients',f.data)..' / '..cost..' for a '..tostring(cfg.FeastCookSize)..' sandwich')
        else say('Waiting for a Chef reward') end
        return false
    end
    if ctx.training() then
        if not ctx.dreamlandIdle(true) then return true end
        if not pcall(ctx.stopTraining) then return true end
    end
    if not ctx.dreamlandIdle(false) then return true end
    if not needTrip then
        local _,reason=runJobs(false)
        if reason~='TooFar' then return true end
    end
    ctx.runOptional(job.feature,function() trip(job) end)
    nextService=os.clock()+1
    return true
end
function ctx.feastSettingsChanged(key)
    nextService,backoffUntil=0,0
    if key=='FeastCook' or key=='FeastClaim' then needTrip=false end
    if not (cookEnabled() or cfg.FeastClaim) then s.feastStatus=nil end
end
 
local function clock(seconds)
    if not finite(seconds) then return '--:--' end
    seconds=math.max(0,math.floor(seconds))
    return string.format('%d:%02d',math.floor(seconds/60),seconds%60)
end
function ctx.refreshFeastView()
    if not ctx.view.feastPanel or not s.alive then return end
    if ctx.view.activeTab~='Feast Event' and not anyFeast() then return end
    local f=ctx.readFeast and ctx.readFeast() or {reason='Feast module unavailable'}
    local t={}
    if not f.lib then
        t.timer='Thanksgiving Feast';t.status=f.reason or 'Reading event data…'
    else
        local now=workspace:GetServerTimeNow()
        local st=f.state
        if st.Ended then t.timer='Thanksgiving event has ended'
        elseif not st.Open then t.timer='Picnic opens in '..clock((st.OpensAt or now)-now)
        elseif st.Active then t.timer='FEAST ON — ends in '..clock((st.RunEnd or now)-now)
        else t.timer='Next Feast in '..clock((st.NextStart or now)-now) end
        local d=f.data
        local ing=type(d.Ingredients)=='table' and d.Ingredients or {}
        local parts={}
        for _,item in ipairs(f.lib.config.Ingredients or {}) do
            if type(item)=='table' and item.Key then parts[#parts+1]=tostring(item.Name or item.Key)..' '..tostring(tonumber(ing[item.Key]) or 0) end
        end
        t.ingredients='Ingredients  '..count(f,'TotalIngredients',d)..'   ('..table.concat(parts,' · ')..')'
        local sw={}
        for _,order in ipairs(f.lib.config.Orders) do
            if type(order)=='table' and order.Key then sw[#sw+1]=order.Key..' '..count(f,'SandwichCount',d,order.Key) end
        end
        t.sandwiches='Sandwiches  '..table.concat(sw,' · ')
        local goal=f.lib.config.Gobbler.Goal or 100
        local rule=ctx.feastMegaRule and ctx.feastMegaRule(f)
        if d.GobblerCaught==true then t.gobbler='Grand Gobbler  CAUGHT'
        elseif rule and rule.ready and rule.mega<1 and ctx.feastMegaWaitReason then t.gobbler=ctx.feastMegaWaitReason(f)
        elseif rule and rule.ready then t.gobbler='Grand Gobbler  '..goal..' / '..goal..'  — next throw: Mega catch'
        else t.gobbler='Grand Gobbler  '..count(f,'GobblerProgress',d)..' / '..goal..'  (Regular +1 · Big +2 · Mega +3)'
            ..(rule and '  · 1 Mega kept' or '') end
        t.chef='Chef Rewards  ready '..count(f,'RewardsPending',d)..' · next in '..count(f,'UntilReward',d)..' sandwich(es)'
        local power=ctx.feastStarfallPower and ctx.feastStarfallPower()
        if power and power.need then
            t.power='Starfall Heights needs power '..tostring(power.need)..'  (your max '..tostring(power.maximum)..')'
                ..(power.reachable and '' or '  — not reachable yet')
        else t.power='Starfall Heights power: --' end
        t.status=s.feastThrowStatus or s.feastStatus or (anyFeast() and 'Working…' or 'Turn on a Feast feature')
    end
    if ctx.paintFeast then pcall(ctx.paintFeast,t) end
end
end


 
 
 
 
 
 
 
 
 
 
 
MODULES.deep_freeze = function(ctx)
local cfg,s=ctx.cfg,ctx.state
local nextService,needTrip,backoffUntil=0,false,0
local lastSaid,finalPending=nil,false
local REASONS={TooFast='Slowing down',TooFar='Too far from the Cryo Chamber',Closed='Deep Freeze is closed right now',
    NothingToPlace='No pieces to place'}
local function finite(v) return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
local function anyFreeze() return cfg.FreezePieces or cfg.FreezeIndex or cfg.FreezePlace or cfg.FreezeCube end
local function talkWanted() return cfg.FreezePieces or cfg.FreezeIndex or cfg.FreezePlace end
function ctx.freezeServiceEnabled() return talkWanted()==true end
local function say(text)
    s.freezeStatus=text
    if text~=lastSaid then
        lastSaid=text
        if ctx.log then pcall(ctx.log,'FREEZE_STATE',{text=text}) end
        if cfg.FreezePlace then pcall(ctx.say,'Deep Freeze: '..text) end
    end
end
local function heldZones(f)
    local list={}
    for _,zone in ipairs(f.lib.config.Zones) do if f.pieces[zone]=='held' then list[#list+1]=zone end end
    return list
end
local function nextJob(f)
    if f.data.Talked~=true then return {action='Talked',anchor='Skip'} end
    if finalPending and f.data.MonsterSeen~=true then return {action='MonsterSeen',anchor='Skip'} end
    if cfg.FreezePlace then
        local held=heldZones(f)
        if held[1] then return {action='Place',zone=held[1],anchor='Chamber'} end
    end
end
local function invoke(f,job)
    local ok,reply
    if job.action=='Place' then ok,reply=pcall(f.api.remote.Invoke,'DeepFreeze_Action','Place',job.zone)
    else ok,reply=pcall(f.api.remote.Invoke,'DeepFreeze_Action',job.action) end
    local accepted=ok and type(reply)=='table' and reply.Ok==true
    local reason=type(reply)=='table' and reply.Reason or (not ok and 'error' or nil)
    if job.action=='MonsterSeen' then accepted=ok;finalPending=false end
    if ctx.log then pcall(ctx.log,'FREEZE_REPLY',{action=job.action,zone=job.zone,accepted=accepted,reason=reason}) end
    if accepted then
        if job.action=='Talked' then say('Talked to Captain Skip')
        elseif job.action=='Place' then
            if reply.Final==true then finalPending=true end
            local names={}
            for _,reward in ipairs(type(reply.Rewards)=='table' and reply.Rewards or {}) do
                if type(reward)=='table' and (reward.Text or reward.Name) then names[#names+1]=tostring(reward.Text or reward.Name) end
            end
            say('Placed the '..job.zone..' piece'..(#names>0 and (' — reward: '..table.concat(names,', ')) or ''))
        end
        for _=1,20 do
            local fresh=ctx.readFreeze(true)
            if fresh.lib and (job.action~='Place' or fresh.pieces[job.zone]~='held') then break end
            task.wait(0.05)
        end
    end
    return accepted,reason
end
local function runJobs(atStand)
    local done=0
    for _=1,24 do
        if not s.alive or not s.running then break end
        local f=ctx.readFreeze(true)
        if not f.lib then break end
        local job=nextJob(f)
        if not job then break end
        local accepted,reason=invoke(f,job)
        if accepted then done=done+1
        elseif reason=='TooFar' and not atStand then needTrip=true;return done,'TooFar'
        elseif reason=='TooFast' then task.wait(0.4)
        elseif reason=='NothingToPlace' then break
        else
            say((REASONS[reason] or ('Request refused'..(reason and (' ('..tostring(reason)..')') or '')))..'; retrying in 30s')
            backoffUntil=os.clock()+30
            break
        end
        task.wait(0.25)
    end
    return done
end
local function anchor(kind)
    local stand=workspace:FindFirstChild('DeepFreezeStand')
    if not stand then return nil end
    local node=kind=='Skip' and (ctx.find(stand,'CaptainSkip.TalkPromptAnchor') or ctx.find(stand,'CaptainSkip'))
        or ctx.find(stand,'CryoChamber') or ctx.find(stand,'CaptainSkip')
    if node and node:IsA('Attachment') then return node.WorldPosition end
    if node and node:IsA('BasePart') then return node.Position end
    if node and node:IsA('Model') then
        local ok,pivot=pcall(node.GetPivot,node)
        if ok then return pivot.Position end
    end
end
local function trip(job)
    local spot=anchor(job.anchor)
    if not spot then say('Deep Freeze stand not found in the world');backoffUntil=os.clock()+30;return end
    local origin=ctx.rootPart().Position
    say(job.anchor=='Skip' and 'Going to Captain Skip' or 'Going to the Cryo Chamber')
    ctx.move(spot+Vector3.new(0,1,4),0.4)
    runJobs(true)
    if s.alive and s.running then pcall(ctx.move,origin) end
end
function ctx.serviceFreeze()
    if not s.alive or not s.running or not ctx.freezeServiceEnabled() then return false end
    if os.clock()<nextService or os.clock()<backoffUntil then return false end
    nextService=os.clock()+2
    if not ctx.readFreeze or not ctx.dreamlandIdle then return false end
    local f=ctx.readFreeze(true)
    if not f.lib then say(f.reason or 'Deep Freeze data unavailable');return false end
    if not f.eligible or f.state.Open~=true then say('Waiting for Deep Freeze to open');return false end
    local job=nextJob(f)
    if not job then
        if cfg.FreezePlace then say('No pieces to place') end
        return false
    end
    if ctx.training() then
        if not ctx.dreamlandIdle(true) then return true end
        if not pcall(ctx.stopTraining) then return true end
    end
    if not ctx.dreamlandIdle(false) then return true end
    if not needTrip then
        local _,reason=runJobs(false)
        if reason~='TooFar' then return true end
    end
     
    local feature=(job.action=='Place' or cfg.FreezePlace) and 'FreezePlace' or cfg.FreezePieces and 'FreezePieces' or 'FreezeIndex'
    ctx.runOptional(feature,function() trip(job) end)
    nextService=os.clock()+1
    return true
end
function ctx.freezeSettingsChanged(key)
    nextService,backoffUntil=0,0
    if key=='FreezePlace' then needTrip=false end
    if not anyFreeze() then s.freezeStatus=nil end
end
 
 
 
 
local function cubeVisible()
    local gui=ctx.pg:FindFirstChild('DeepFreezeCube')
    if not gui or not gui.Enabled then return false end
    local prompt=gui:FindFirstChild('Prompt')
    return prompt~=nil and prompt.Visible
end
function ctx.serviceFreezeCube()
    if not s.alive or not cfg.FreezeCube or not cubeVisible() then return false end
    if s.backgroundInputBusy or not ctx.prepareNativeThrow then return false end
    local ok,input=pcall(ctx.prepareNativeThrow)
    if not ok then s.freezeCubeStatus='Auto Break unavailable: '..tostring(input);return false end
    local okA,action=pcall(function() return input.api.GetAction('Confirm') end)
    if not okA or not action then return false end
    s.backgroundInputBusy=true
    local fired=pcall(input.fire,action.Pressed)
    s.backgroundInputBusy=false
    s.freezeCubeStatus=fired and 'Breaking ice cube' or 'Ice cube tap failed'
    return fired
end
 
local function clock(seconds)
    if not finite(seconds) then return '--:--' end
    seconds=math.max(0,math.floor(seconds))
    if seconds>=86400 then return string.format('%dd %dh',math.floor(seconds/86400),math.floor(seconds/3600)%24) end
    if seconds>=3600 then return string.format('%dh %02dm',math.floor(seconds/3600),math.floor(seconds/60)%60) end
    return string.format('%d:%02d',math.floor(seconds/60),seconds%60)
end
local function animalCounts(f)
    local owned=f.api.data:Get('Index')
    local have,total=0,0
    for _,animal in ipairs(f.lib.config.Animals) do
        if type(animal)=='table' and animal.ModelName then
            total=total+1
            if type(owned)=='table' and owned[animal.ModelName]==true then have=have+1 end
        end
    end
    return have,total
end
function ctx.refreshFreezeView()
    if not ctx.view.freezePanel or not s.alive then return end
    if ctx.view.activeTab~='Deep Freeze Event' and not anyFreeze() then return end
    local f=ctx.readFreeze and ctx.readFreeze() or {reason='Deep Freeze module unavailable'}
    local t={}
    if not f.lib then
        t.timer='Deep Freeze';t.status=f.reason or 'Reading event data…'
    else
        local now=workspace:GetServerTimeNow()
        local st=f.state
        local endsAt=f.lib.config.EndsAt
        if st.Ended or (finite(endsAt) and now>=endsAt) then t.timer='Deep Freeze has ended'
        elseif not st.Open then t.timer='Deep Freeze opens in '..clock((st.OpensAt or now)-now)
        elseif st.Active then t.timer='FREEZE ON — ends in '..clock((st.RunEnd or now)-now)
        else t.timer='Next freeze in '..clock((st.NextStart or now)-now) end
        if finite(endsAt) and now<endsAt then t.timer=t.timer..'   ·   event ends in '..clock(endsAt-now) end
        t.frozen=#f.frozen>0 and ('Frozen now  '..table.concat(f.frozen,' · ')) or 'Frozen now  -- (maps freeze for 5 min every 30 min)'
        local placed,held,total=0,0,0
        for _,zone in ipairs(f.lib.config.Zones) do
            total=total+1
            if f.pieces[zone]=='placed' then placed=placed+1 elseif f.pieces[zone]=='held' then held=held+1 end
        end
        t.pieces='Ice Monster pieces  placed '..placed..' / '..total..'  ·  holding '..held
        local nextReward
        for _,m in ipairs(type(f.lib.config.Milestones)=='table' and f.lib.config.Milestones or {}) do
            if type(m)=='table' and finite(m.Pieces) and m.Pieces>placed then nextReward=m;break end
        end
        t.milestone=nextReward and ('Next reward at '..nextReward.Pieces..' pieces: '..tostring(nextReward.Text or nextReward.Name))
            or (placed>=total and 'Ice Monster rebuilt!' or 'Rewards: --')
        local have,count=animalCounts(f)
        t.index='Deep Freeze Index  '..have..' / '..count..'   ·   ice cubes '..tostring(tonumber(f.data.Cubes) or 0)
        t.status=s.freezeThrowStatus or s.freezeStatus or s.freezeCubeStatus
            or (anyFreeze() and 'Working…' or 'Turn on a Deep Freeze feature')
        if f.data.Talked~=true then t.status='Talk to Captain Skip once to start (auto with any feature on)' end
    end
    if ctx.paintFreeze then pcall(ctx.paintFreeze,t) end
end
end


 
 
MODULES.dreamland_shop = function(ctx)
local cfg,s=ctx.cfg,ctx.state
local selections={
    {setting='DreamlandCash',key='CashBoost',kind='Boost'},
    {setting='DreamlandTraining',key='TrainingBoost',kind='Boost'},
    {setting='DreamlandPotion',key='DreamPotion',kind='Potion'},
}
local pending,busy,nextCheck,faultRetryAt=nil,false,0,0
local lastStatus
local function integer(value) return type(value)=='number' and value==value and value>=0 and value<math.huge and value==math.floor(value) end
local function log(event,data) if ctx.log then pcall(ctx.log,event,data) end end
local function status(text)
    s.dreamlandShopStatus=text
    if text~=lastStatus then lastStatus=text;log('DREAMLAND_SHOP_STATE',{text=text}) end
end
function ctx.dreamlandShopEnabled()
    return cfg.DreamlandCash or cfg.DreamlandTraining or cfg.DreamlandPotion
end
local function batchLocked()
    local turn=cfg.AllInOne and s.allInOneTurn
    return turn and turn.phase=='throw' and turn.completed<turn.target
end
local function locked()
    return not s.alive or not s.running or busy or s.purchaseServicing or batchLocked() or s.throwSessionActive
        or s.throwPreparing or s.throwViewArmed or s.throwCommitted or s.throwDraining
        or s.cinemaPending or s.nativeCinemaActive or s.nativeCompletePending
        or ctx.cinemaPrompt() or ctx.visible(ctx.ui('ThrowSequence.Meter.Bar'))
        or (ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent())
end
local function read(force)
    local v=ctx.readDreamland(force==true)
    if not v.api then return nil,'Native Dreamland data unavailable' end
    local api,data=v.api,v.data
    if not v.eligible or not v.event.Open or data.Talked~=true then return nil,'Talk to Mr. Hush / wait for shop to open' end
    if type(api.zones.Shop)~='table' or type(api.dream.StockLeft)~='function' or type(api.dream.StockDay)~='function' then
        return nil,'Native shop API unavailable'
    end
    if not integer(data.Tokens) or not integer(data.Potions) then return nil,'Waiting for token / potion data' end
    local now=workspace:GetServerTimeNow()
    local day=api.dream.StockDay(now)
    if not integer(day) then return nil,'Waiting for stock data' end
    return {v=v,api=api,data=data,tokens=data.Tokens,potions=data.Potions,now=now,day=day}
end
local function idle(v,training)
    if locked() then return false end
    local api=v.api
    if api.native.Busy and not (training and api.native.Busy=='Training') then return false end
    for _,key in ipairs({'ShopOpen','SellOpen','AnimalsOpen','InventoryOpen','IndexOpen','ExclusiveShopOpen',
        'DreamlandOpen','OfflineOpen','ReleaseShow','SettingsOpen'}) do if api.native[key] then return false end end
    if type(api.slider.IsOpen)=='function' and api.slider.IsOpen() then return false end
    if ctx.cinemaPointerAvailable and not ctx.cinemaPointerAvailable() then return false end
    local ok,root=pcall(ctx.rootPart)
    return ok and root and (training or not root.Anchored)
end
local function bought(v,key)
    local stock=v.data.Stock
    if stock==nil then return 0 end
    if type(stock)~='table' or not integer(stock.Day) or type(stock.Bought)~='table' then return end
    if stock.Day~=v.day then return 0 end
    local value=stock.Bought[key]
    if value==nil then return 0 end
    return integer(value) and value or nil
end
local function reconcile(v)
    if not pending then return true end
     
     
    if busy then return false end
    local confirmed
    if pending.key=='DreamPotion' then confirmed=v.potions>=pending.potions+pending.count
    else
        local count=bought(v,pending.key)
        confirmed=count and v.day==pending.day and count>=pending.bought+1
         
        if pending.accepted and v.day>pending.day then confirmed=true end
    end
    if confirmed then
        log('DREAMLAND_SHOP_CONFIRMED',{item=pending.key,accepted=pending.accepted,tokens=v.tokens,potions=v.potions})
        pending=nil;status('Purchase confirmed');return true
    end
    if pending.accepted then status('Waiting for purchased item / stock confirmation');return false end
    if os.clock()<pending.retryAt then status('Purchase unconfirmed; waiting before retry');return false end
    pending=nil;return true
end
local function catalog(v,selection)
    local item
    for _,entry in ipairs(v.api.zones.Shop) do
        if type(entry)=='table' and entry.Key==selection.key then
            if item then return end
            item=entry
        end
    end
    if not item or item.Kind~=selection.kind or not integer(item.Price) or item.Price<=0 then return end
    if selection.kind=='Potion' and (not integer(item.Count) or item.Count~=1) then return end
    local ok,stock=pcall(v.api.dream.StockLeft,v.data,item,v.now)
    if not ok then return end
    if item.DailyLimit~=nil then
        if not integer(item.DailyLimit) or not integer(stock) or stock>item.DailyLimit then return end
    elseif stock~=nil then return end
    return item,stock
end
local function candidate(v)
    for _,selection in ipairs(selections) do
        if cfg[selection.setting] then
            local item,stock=catalog(v,selection)
            local count=bought(v,selection.key)
            if item and count and (stock==nil or stock>0) and v.tokens>=item.Price
                and (selection.kind~='Potion' or v.potions<cfg.DreamlandPotionTarget) then
                return {selection=selection,item=item,stock=stock,bought=count}
            end
        end
    end
end
function ctx.dreamlandShopReady()
    if not ctx.dreamlandShopEnabled() or locked() then return false end
    if os.clock()<nextCheck then return false end
    local v=read()
    return v and reconcile(v) and idle(v,true) and candidate(v)~=nil or false
end
function ctx.serviceDreamlandShop()
    if not ctx.dreamlandShopEnabled() or locked() or os.clock()<nextCheck then return false end
    nextCheck=os.clock()+1
    local v,reason=read(true)
    if not v then status(reason);return false end
    if not reconcile(v) then return false end
    local choice=candidate(v)
    if not choice then status('Waiting for tokens, stock or Potion Target');return false end
    if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then return false end
    if not idle(v,true) then status('Waiting for native idle state');return false end
    local character=ctx.player.Character
    if ctx.training() then
        ctx.stopTraining()
        if locked() then return false end
    end
     
     
    v=read(true)
    if not v or not idle(v,false) then return false end
    if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then return false end
    local fresh=candidate(v)
    if not fresh or fresh.selection.setting~=choice.selection.setting or fresh.item.Price~=choice.item.Price then return false end
    local feature=fresh.selection.setting
    if not ctx.actionActive(feature) or ctx.player.Character~=character then return false end
    return ctx.runOptional(feature,function()
        if not ctx.actionActive(feature) or locked() or not idle(v,false) or ctx.player.Character~=character then return end
        pending={key=fresh.selection.key,potions=v.potions,count=fresh.item.Count or 1,
            bought=fresh.bought,day=v.day,retryAt=os.clock()+30,accepted=false}
        busy=true;s.dreamlandShopBusy=true
        status('Buying '..fresh.selection.key)
        log('DREAMLAND_SHOP_BEGIN',{item=fresh.selection.key,price=fresh.item.Price,tokens=v.tokens,potions=v.potions})
        local began=os.clock()
        local ok,reply=pcall(v.api.remote.Invoke,'Dreamland_Action','Buy',fresh.selection.key)
        busy=false;s.dreamlandShopBusy=false
        pending.accepted=ok and type(reply)=='table' and reply.Ok==true
        log('DREAMLAND_SHOP_REPLY',{item=fresh.selection.key,call_ok=ok,accepted=pending.accepted,
            reason=type(reply)=='table' and reply.Reason or (not ok and tostring(reply) or nil),elapsed_ms=(os.clock()-began)*1000})
        if s.alive then
            local latest=read(true)
            if latest then reconcile(latest) end
            if pending then status(pending.accepted and 'Waiting for purchased item / stock confirmation' or 'Purchase unconfirmed; waiting before retry') end
        end
    end)
end
function ctx.refreshDreamlandShop()
    if not ctx.view.dreamlandShopInfo or not s.alive or (ctx.view.activeTab~='Dreamland' and not ctx.dreamlandShopEnabled()) then return end
    local v,reason=read()
    if v then reconcile(v) end
    local parts={}
    if v then
        parts[1]='Tokens: '..v.tokens..'   •   Dream Potions: '..v.potions
        for _,selection in ipairs(selections) do
            local item,stock=catalog(v,selection)
            parts[#parts+1]=item and (selection.key..': '..item.Price..' tokens'..(stock and (' • '..stock..' left') or '')) or (selection.key..': unavailable')
        end
    end
    ctx.view.dreamlandShopInfo.Text=v and table.concat(parts,'\n') or reason
    ctx.view.dreamlandShopStatus.Text=s.dreamlandShopStatus or 'Choose which items to buy automatically.'
end
 
 
for _,method in ipairs({'dreamlandShopReady','serviceDreamlandShop','refreshDreamlandShop'}) do
    local original=ctx[method]
    ctx[method]=function(...)
        if os.clock()<faultRetryAt then return false end
        local ok,result=pcall(original,...)
        if ok then return result end
        faultRetryAt=os.clock()+5
        log('DREAMLAND_SHOP_ERROR',{method=method,reason=tostring(result)})
        s.dreamlandShopStatus='Shop unavailable; other features continue'
        pcall(function()ctx.view.dreamlandShopStatus.Text=s.dreamlandShopStatus end)
        return false
    end
end
end


 
 
 
MODULES.anti_afk = function(ctx)
local s,cfg=ctx.state,ctx.cfg
local owned,guardProblem
local probeAt,idleAt,pulseAt=0,0,os.clock()+60
local pending,dispatching,retired,maintaining=false,false,false,false
local idleProblem
local function log(event,fields) if ctx.log then pcall(ctx.log,event,fields) end end
local function status(text)
    if s.antiAfkStatus~=text then s.antiAfkStatus=text;log('ANTI_AFK_STATE',{text=text}) end
    pcall(function()
        local button=ctx.view.controls.AntiAFK
        local visual=button and ctx.view.toggleVisuals[button]
        if visual and visual.description then visual.description.Text=text end
    end)
end
local function eligible() return not retired and s.alive and cfg.AntiAFK==true end
local function releaseGuard()
    if not owned then return true end
    local record=owned
    local ok=pcall(function()
         
        if record.config.IdleSeconds==math.huge then
            record.config.IdleSeconds=record.original
            assert(record.config.IdleSeconds==record.original,'AFK guard restore not confirmed')
        end
    end)
    if ok and owned==record then owned=nil end
    return ok
end
local function guard()
    if owned then
        if owned.config.IdleSeconds==math.huge then return true end
        owned=nil;guardProblem='Game AFK guard changed externally'
    end
    if guardProblem then return false end
    if os.clock()<probeAt then return false end
    probeAt=os.clock()+30
    local ok=pcall(function()
        local folder=game:GetService('ReplicatedStorage'):FindFirstChild('Config')
        local target=folder and folder:FindFirstChild('GameConfig')
        assert(target and target:IsA('ModuleScript'),'Native GameConfig unavailable')
        local api=require(target)
        if not eligible() then return end
        local config=type(api)=='table' and api.AFKRejoin
        assert(type(config)=='table','Unknown AFKRejoin config')
        local original,retry=config.IdleSeconds,config.RetrySeconds
        assert(type(original)=='number' and original>0 and original<math.huge
            and type(retry)=='number' and retry>0 and retry<math.huge,'Unknown AFKRejoin timers')
         
         
        owned={config=config,original=original}
        config.IdleSeconds=math.huge
        assert(config.IdleSeconds==math.huge,'AFK guard write not confirmed')
        if not eligible() then releaseGuard() end
    end)
    if not ok then releaseGuard();return false end
    return eligible() and owned~=nil
end
local function safeIdleInput()
    if not eligible() or s.actionFeature or s.purchaseServicing or s.dreamlandShopBusy or s.backgroundInputBusy
        or s.throwSessionActive or s.throwPreparing or s.throwViewArmed or s.throwCommitted or s.throwDraining
        or s.cinemaPending or s.nativeCinemaActive or s.nativeCompletePending then return false end
    if ctx.cinemaPrompt and ctx.cinemaPrompt() then return false end
    if ctx.visible(ctx.ui('ThrowSequence.Meter.Bar')) then return false end
    if ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent() then return false end
    if not ctx.cinemaPointerAvailable or not ctx.cinemaPointerAvailable() then return false end
    local UIS=ctx.services.UIS
    if type(UIS.IsMouseButtonPressed)~='function' or type(UIS.GetMouseLocation)~='function' then return false end
    for _,key in ipairs({Enum.UserInputType.MouseButton1,Enum.UserInputType.MouseButton2,Enum.UserInputType.MouseButton3}) do
        if UIS:IsMouseButtonPressed(key) then return false end
    end
    return true
end
function ctx.updateAntiAFK()
    if not eligible() then
        pending=false
        local released=releaseGuard()
        status(released and (cfg.AntiAFK and 'Inactive' or 'Off') or 'AFK guard restore unavailable')
        return
    end
    if dispatching then return end
    local ready=guard()
    if not eligible() then releaseGuard();pending=false;status(cfg.AntiAFK and 'Inactive' or 'Off');return end
    local function paint()
        status(ready and (idleProblem and 'Game AFK guarded; idle input unavailable' or 'Game AFK guard active')
            or (guardProblem or 'Game AFK guard unavailable'))
    end
    paint()
     
     
    if os.clock()>=pulseAt then pending=true end
    if not pending or os.clock()<idleAt then return end
    local safe,allowed=pcall(safeIdleInput)
    if not safe or not allowed then return end
    idleAt=os.clock()+60;dispatching=true
    local ok,err=pcall(function()
        local user=game:GetService('VirtualUser')
        assert(type(user.ClickButton2)=='function','Roblox idle input unavailable')
        local point=ctx.services.UIS:GetMouseLocation()
        local camera=workspace.CurrentCamera
        assert(camera and point and point.X==point.X and point.Y==point.Y,'Idle input position unavailable')
        if not safeIdleInput() then return end
         
         
        user:ClickButton2(point,camera.CFrame)
        pending=false;pulseAt=os.clock()+60;idleProblem=nil;log('ANTI_AFK_IDLE_INPUT')
    end)
    dispatching=false
    if not eligible() then
        pending=false
        local released=releaseGuard()
        status(released and (cfg.AntiAFK and 'Inactive' or 'Off') or 'AFK guard restore unavailable')
        return
    end
    if not ok then idleProblem=true;log('ANTI_AFK_ERROR',{method='roblox_idle',reason=tostring(err)}) end
    paint()
end
local update=ctx.updateAntiAFK
function ctx.updateAntiAFK()
    if maintaining then return end
    maintaining=true
    local ok,err=pcall(update)
    maintaining=false
    if not ok then status('Anti AFK unavailable');log('ANTI_AFK_ERROR',{method='maintenance',reason=tostring(err)}) end
end
function ctx.antiAFKChanged()
    probeAt,idleAt,pulseAt=0,0,os.clock()+60
    guardProblem=nil
    if not cfg.AntiAFK then pending=false;idleProblem=nil;releaseGuard() end
    ctx.updateAntiAFK()
    if ctx.say then pcall(ctx.say,'Anti AFK: '..tostring(s.antiAfkStatus)) end
end
 
pcall(function()
    table.insert(ctx.connections,ctx.player.Idled:Connect(function()
        if eligible() then pending=true end
    end))
end)
table.insert(ctx.disposers,function()retired=true;pending=false;releaseGuard() end)
end


 
 
 
 
MODULES.index_rewards = function(ctx)
local s,cfg=ctx.state,ctx.cfg
local api,apiProblem,probeAt=nil,nil,0
local busy,nextAt,retired=false,0,false
local refused={}
local lastStatus
local function log(event,data) if ctx.log then pcall(ctx.log,event,data) end end
local function status(text)
    s.indexClaimStatus=text
    if text~=lastStatus then lastStatus=text;log('INDEX_CLAIM_STATE',{text=text}) end
    pcall(function()
        local button=ctx.view.controls.IndexClaim
        local visual=button and ctx.view.toggleVisuals[button]
        if visual and visual.description then visual.description.Text=text end
    end)
end
local function controller()
    if api then return api end
    if os.clock()<probeAt then return nil,apiProblem end
    probeAt=os.clock()+30
    local ok,result=pcall(function()
        local scripts=ctx.player:FindFirstChild('PlayerScripts')
        local client=scripts and scripts:FindFirstChild('Client')
        local folder=client and client:FindFirstChild('Controllers')
        local module=folder and folder:FindFirstChild('IndexRewardsController')
        assert(module and module:IsA('ModuleScript'),'Native IndexRewardsController unavailable')
        local value=require(module)
        assert(type(value)=='table' and type(value.Claimable)=='function' and type(value.Claim)=='function',
            'Unknown IndexRewardsController API')
        return value
    end)
    if ok then api,apiProblem=result,nil;return api end
    apiProblem=(tostring(result):gsub('^.-:%d+: ',''))
    return nil,apiProblem
end
 
 
local shared,sharedProbeAt=nil,0
local function sharedClaimable()
    if not shared and os.clock()>=sharedProbeAt then
        sharedProbeAt=os.clock()+30
        pcall(function()
            local rs=game:GetService('ReplicatedStorage')
            local folder=rs:FindFirstChild('Shared')
            local mod=folder and folder:FindFirstChild('IndexRewards')
            local scripts=ctx.player:FindFirstChild('PlayerScripts')
            local client=scripts and scripts:FindFirstChild('Client')
            local controllers=client and client:FindFirstChild('Controllers')
            local dc=controllers and controllers:FindFirstChild('DataController')
            if not (mod and mod:IsA('ModuleScript') and dc and dc:IsA('ModuleScript')) then return end
            local rewards,data=require(mod),require(dc)
            if type(rewards)=='table' and type(rewards.Claimable)=='function'
                and type(data)=='table' and type(data.GetPlayerData)=='function' then
                shared={rewards=rewards,data=data}
            end
        end)
    end
    if not shared then return nil end
    local ok,list=pcall(function() return shared.rewards.Claimable(shared.data:GetPlayerData()) end)
    return ok and type(list)=='table' and list or nil
end
local function eligible() return not retired and s.alive and cfg.IndexClaim==true end
 
local function candidates(index)
    local ok,list=pcall(index.Claimable)
    if not ok or type(list)~='table' then list=nil end
    local extra=sharedClaimable()
    if not list and not extra then return nil end
    local out,seen={},{}
    local merged={}
    for _,src in ipairs({list or {},extra or {}}) do for _,k in ipairs(src) do merged[#merged+1]=k end end
    for _,key in ipairs(merged) do
        if type(key)=='string' and not seen[key] and os.clock()>=(refused[key] or 0) then
            seen[key]=true
            local state='Claim'
            if type(index.State)=='function' then
                local okState,value=pcall(index.State,key)
                state=okState and value or nil
            end
            if state=='Claim' then out[#out+1]=key end
        end
    end
    return out
end
local function claimAll(index,keys)
    local claimed=0
    for _,key in ipairs(keys) do
        if not eligible() then break end
        status('Claiming '..key)
        local ok,reply=pcall(index.Claim,key)
        local accepted=ok and type(reply)=='table' and reply.Ok==true
        local reason=type(reply)=='table' and reply.Reason or (not ok and tostring(reply) or nil)
        log('INDEX_CLAIM_REPLY',{key=key,call_ok=ok,accepted=accepted,reason=reason})
        if accepted then
            claimed=claimed+1;refused[key]=nil
            if ctx.say then pcall(ctx.say,'Index reward claimed: '..key) end
        else
             
            refused[key]=os.clock()+60
        end
        task.wait(0.5)
    end
    return claimed
end
function ctx.serviceIndexClaim()
    if not eligible() then
        if not cfg.IndexClaim then status('Off') end
        return false
    end
    if busy or os.clock()<nextAt then return false end
    nextAt=os.clock()+3
    local index,problem=controller()
    if not index then status(problem or 'Native Index data unavailable');return false end
    local keys=candidates(index)
    if not keys then status('Waiting for Index data');return false end
    if #keys==0 then status('Waiting for a completed collection');return false end
    busy=true
    task.spawn(function()
        local ok,result=pcall(claimAll,index,keys)
        busy=false
        if not ok then
            log('INDEX_CLAIM_ERROR',{reason=tostring(result)})
            status('Index claim failed; retrying later');nextAt=os.clock()+30
        elseif eligible() then
            status(result>0 and ('Claimed '..result..' reward(s)') or 'Claim refused; retrying later')
        end
    end)
    return true
end
function ctx.indexClaimChanged()
    nextAt,probeAt=0,0;refused={}
    if not cfg.IndexClaim then status('Off') else status('Checking Index rewards...');ctx.serviceIndexClaim() end
end
table.insert(ctx.disposers,function()retired=true end)
end


 
 
MODULES.controller = function(ctx)
local cfg=ctx.cfg
local actionKeys={"AllInOne","Train","X2","Throw","Equip","Sell","Upgrade","PlotUpgrade","Food","DreamlandAuto","DreamlandClaim","DreamlandCash","DreamlandTraining","DreamlandPotion","IndexCollect",
    "FeastFarm","FeastCook","FeastClaim","FeastGobbler","FeastIndex","FeastMega",
    "FreezePieces","FreezeIndex","FreezePlace","FreezeCube"}
 
 
for _,key in ipairs({"DreamlandAuto","DreamlandClaim","DreamlandCash","DreamlandTraining","DreamlandPotion"}) do cfg[key]=false end
 
 
for _,key in ipairs({"FeastFarm","FeastCook","FeastClaim","FeastGobbler","FeastIndex","FeastMega"}) do cfg[key]=false end
ctx.state.controlRevision=0
local function present(method,...)
    if not ctx[method] then return true end
    local ok=pcall(ctx[method],...)
    if not ok and method~='snapshot' and method~='log' and ctx.log then
        pcall(ctx.log,'PRESENTATION_ERROR',{method=method})
    end
    return ok
end
local function hasActions()
    for _,key in ipairs(actionKeys) do if cfg[key] then return true end end
    if ctx.dreamlandCleanupPending and ctx.dreamlandCleanupPending() then return true end
    return false
end
local function refreshControls()
    for _,key in ipairs(actionKeys) do
        local b=ctx.view.controls[key]
        if b then present("refreshToggle",b,cfg[key]) end
    end
end
local function releaseTraining()
    if ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent() then return end
    if ctx.state.alive and ctx.state.hubTraining and not ctx.state.cinemaPending and not ctx.state.nativeCinemaActive
        and not ctx.state.throwViewArmed
        and not ctx.cinemaPrompt() and not ctx.visible(ctx.ui("ThrowSequence.Meter.Bar")) then
        pcall(ctx.stopTraining)
        ctx.state.hubTraining=false
    end
end
function ctx.runOptional(name,action)
    if not ctx.actionActive(name) then return false end
    if name=="Equip" and ctx.equipmentPending and not ctx.equipmentPending() then return true end
    local previous,previousRevision=ctx.state.actionFeature,ctx.state.actionRevision
    ctx.state.actionFeature,ctx.state.actionRevision=name,ctx.state.controlRevision
    present('snapshot','ACTION_BEGIN',{feature=name})
    local began=os.clock()
    local ok,err=xpcall(action,debug.traceback)
    present('snapshot',ok and 'ACTION_END' or 'ACTION_ERROR',{feature=name,reason=not ok and err or nil,elapsed_ms=(os.clock()-began)*1000})
    if name=="Throw" and not ok and ctx.state.throwCommitted then
        if ctx.state.nativeCinemaActive then ctx.state.cinemaPending=true
        elseif not ctx.state.cinemaPending then ctx.completeCommittedThrow() end
    end
    local cancelled=not ctx.actionActive(name)
    ctx.state.actionFeature,ctx.state.actionRevision=previous,previousRevision
    if not ok and not cancelled and ctx.state.running then
        if name=="Throw" then
            local reason=tostring(err):match("^[^\r\n]+") or "unknown error"
            reason=reason:gsub("^.-:%d+:%s*",""):sub(1,170)
            present("say","Throw: "..reason)
        else present("say",name.." interrupted; retrying enabled features") end
    end
    return ok
end
function ctx.flushDeferredEquip()
    if ctx.state.equipDeferred and not ctx.state.purchaseServicing and not ctx.state.dreamlandShopBusy
        and ctx.actionActive('Equip') then
        ctx.state.equipDeferred=nil
        ctx.runOptional('Equip',ctx.doEquip)
    end
end
local purchaseNames={"Upgrade","PlotUpgrade","Food"}
local readyMethods={Upgrade="trainingUpgradeReady",PlotUpgrade="plotUpgradeReady",Food="foodReady"}
local purchaseActions={Upgrade="doUpgrade",PlotUpgrade="doPlotUpgrade",Food="doFood"}
local nextPurchaseCheck=0
local nextInterruptCheck,interruptReady=0,false
function ctx.requestPurchase(name)
    if name=="PlotUpgrade" and ctx.requestPlotUpgrade then ctx.requestPlotUpgrade() end
    ctx.state.purchaseUrgent=true
    nextInterruptCheck=0
    if name=="Food" and ctx.state.allInOneTurn then ctx.state.allInOneTurn.foodBought=false end
end
function ctx.purchaseInterruptReady()
    if not ctx.state.purchaseUrgent or ctx.state.purchaseServicing or ctx.state.throwSessionActive
        or ctx.state.cinemaPending or ctx.cinemaPrompt() then return false end
    if os.clock()<nextInterruptCheck then return interruptReady end
    nextInterruptCheck=os.clock()+0.25; interruptReady=false
    for _,name in ipairs(purchaseNames) do
        if cfg[name] and ctx[readyMethods[name]] then
            local ok,ready=pcall(ctx[readyMethods[name]])
            if ok and ready then interruptReady=true; break end
        end
    end
    return interruptReady
end
function ctx.servicePurchases(force)
    if not ctx.state.alive or not ctx.state.running or ctx.state.purchaseServicing
        or ctx.state.throwSessionActive or ctx.state.cinemaPending or ctx.cinemaPrompt()
        or ctx.visible(ctx.ui("ThrowSequence.Meter.Bar")) then return false end
    local batch=cfg.AllInOne and ctx.state.allInOneTurn
    if batch and batch.phase=="throw" and batch.completed<batch.target then return false end
    if not force and not ctx.state.purchaseUrgent and os.clock()<nextPurchaseCheck then return false end
    ctx.state.purchaseUrgent=false
    nextPurchaseCheck=os.clock()+1
    ctx.state.purchaseServicing=true
    local serviced=false
    for _,name in ipairs(purchaseNames) do
        if not ctx.state.alive or not ctx.state.running or ctx.state.cinemaPending or ctx.cinemaPrompt() then break end
        local ready=ctx[readyMethods[name]]
        local turn=cfg.AllInOne and ctx.state.allInOneTurn
        local plotGate=name=="PlotUpgrade" and ctx.plotUpgradeGateActive()
        if cfg[name] and ready and not (name=="Food" and turn and turn.foodBought) then
            local ok,affordable=pcall(ready)
            if plotGate or (ok and affordable) then
                serviced=true
                local before=ctx.state.foodPurchaseSerial or 0
                ctx.runOptional(name,plotGate and ctx.awaitPostThrowPlotUpgrade or ctx[purchaseActions[name]])
                if name=="PlotUpgrade" and ctx.plotUpgradeGateActive() then break end
                if name=="Food" and turn and (ctx.state.foodPurchaseSerial or 0)>before then turn.foodBought=true end
            end
        end
    end
    ctx.state.purchaseServicing=false
    ctx.flushDeferredEquip()
    return serviced
end
function ctx.serviceSell()
    if not ctx.actionActive("Sell") or not ctx.sellReady then return end
    if ctx.state.throwSessionActive or ctx.state.cinemaPending or ctx.cinemaPrompt() then return end
    local turn=cfg.AllInOne and ctx.state.allInOneTurn
    if turn and turn.phase=="throw" and turn.completed<turn.target then return end
    if ctx.sellReady() then
        ctx.runOptional("Equip",ctx.doEquip)
        ctx.stopTraining()
        ctx.runOptional("Sell",ctx.doSell)
    end
end
function ctx.halt(message)
    present('snapshot','STOP',{reason=message})
    for _,key in ipairs(actionKeys) do cfg[key]=false end
    ctx.state.allInOneTurn=nil
    ctx.state.purchaseUrgent=false
    ctx.state.controlRevision=ctx.state.controlRevision+1
    ctx.state.running=false
    if ctx.dreamlandSettingsChanged then ctx.dreamlandSettingsChanged() end
    ctx.state.throwCommitted=false; ctx.state.throwDraining=false
    if ctx.releasePointer then ctx.releasePointer() end
    if ctx.releaseKeyInputs then ctx.releaseKeyInputs() end
    ctx.state.nativeInputStoppedSerial=ctx.state.nativeCinemaSerial
    if ctx.cancelThrowViewArm then ctx.cancelThrowViewArm() end
    present("refreshMenuState")
    if ctx.state.cinemaPending then ctx.state.cinemaInterrupted=true end
    if ctx.cancelThrowApproach then ctx.cancelThrowApproach() end
    present("stopThrowPresentation")
    refreshControls(); ctx.save()

    if message then present("say",message) end
end
local function cycle()
     
    if ctx.state.throwViewArmed or (ctx.state.nativeCinemaManual and ctx.state.nativeCinemaActive) then return end
    if ctx.dreamlandForeignEvent and ctx.dreamlandForeignEvent()
        and not ctx.state.cinemaPending then return end
    if not ctx.state.cinemaPending and not ctx.cinemaPrompt() and ctx.serviceFeast and ctx.feastServiceEnabled() then
        if ctx.serviceFeast() then return end
    end
    if not ctx.state.cinemaPending and not ctx.cinemaPrompt() and ctx.serviceFreeze and ctx.freezeServiceEnabled() then
        if ctx.serviceFreeze() then return end
    end
    if not ctx.state.cinemaPending and not ctx.cinemaPrompt() and ctx.serviceDreamland
        and (cfg.DreamlandAuto or cfg.DreamlandClaim or cfg.IndexCollect or cfg.FeastGobbler or cfg.FeastIndex
            or cfg.FreezePieces or cfg.FreezeIndex
            or ctx.dreamlandCleanupPending()) then
        if ctx.serviceDreamland() then return end
    end
    local revision=ctx.state.controlRevision
    local function current() return ctx.state.running and revision==ctx.state.controlRevision end
    if cfg.AllInOne and not ctx.state.allInOneTurn then
        ctx.state.allInOneTurn={phase="train",completed=0,target=cfg.ThrowsPerTurn,seconds=cfg.TrainSeconds}
    end
    local turn=cfg.AllInOne and ctx.state.allInOneTurn or nil
    local completedAtStart=ctx.state.completedThrows
    local function queuePlotCheckpoint()
        if (not turn or turn.completed>=turn.target) and ctx.state.completedThrows>0 then
            ctx.queuePostThrowPlotUpgrade()
        end
    end
    local function countThrow()
        if ctx.state.dreamlandThrowActive then return end
        if turn and turn.beforeThrow and ctx.state.completedThrows>turn.beforeThrow then
            turn.completed=turn.completed+1; turn.beforeThrow=nil
        end
    end
    if ctx.state.cinemaPending or ctx.cinemaPrompt() then
        ctx.finishThrowCinema()
        countThrow()
        if ctx.state.dreamlandThrowActive and ctx.dreamlandCinemaReturned then ctx.dreamlandCinemaReturned() end
        if current() then ctx.runOptional("Equip",ctx.doEquip) end
        if current() and ctx.state.completedThrows>completedAtStart then queuePlotCheckpoint() end
        return
    end
     
     
     
    local existingMeter=ctx.featureEnabled("Throw") and ctx.visible(ctx.ui("ThrowSequence.Meter.Bar"))
    if existingMeter and turn and turn.phase=="train" then
        turn.phase="throw"

    end
    if not existingMeter and ctx.plotUpgradeGateActive() then
        ctx.servicePurchases(true)
        if ctx.plotUpgradeGateActive() or not current() then return end
    end
    ctx.runOptional("Equip",ctx.doEquip)
    ctx.serviceSell()
    if ctx.featureEnabled("Train") or ctx.state.purchaseUrgent then ctx.servicePurchases() end
    if not current() then return end
     
     
    if ctx.serviceDreamlandShop then
        local ok,err=pcall(ctx.serviceDreamlandShop)
        if not ok then present('snapshot','DREAMLAND_SHOP_ERROR',{reason=err}) end
    end
    ctx.flushDeferredEquip()
    if not current() then return end
    if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then return end
    if not existingMeter and ctx.featureEnabled("Train") and (not turn or turn.phase=="train") then
        local other=cfg.AllInOne or cfg.Throw
        local ok=ctx.runOptional("Train",function() ctx.doTrain(turn and turn.seconds or (other and cfg.TrainSeconds or math.huge)) end)
        if not ok or not current() then releaseTraining(); return end
        if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then return end
    end
    if turn and turn.phase=="train" then turn.phase="throw" end
    releaseTraining()
    if not current() then return end
    local turns=turn and math.max(0,turn.target-turn.completed) or 1
    ctx.state.throwSessionActive=ctx.featureEnabled("Throw")
    for i=1,turns do
        if not current() then return end
        if ctx.dreamlandPriorityReady and ctx.dreamlandPriorityReady() then return end
        if ctx.featureEnabled("Throw") then
            local before=ctx.state.completedThrows
            if turn then turn.beforeThrow=before end
            local ok=ctx.runOptional("Throw",ctx.doThrow)
            countThrow()
            if not ok or ctx.state.completedThrows<=before then
                ctx.state.throwSessionActive=false
                if current() and ctx.state.completedThrows>before then queuePlotCheckpoint() end
                return
            end
        end
        if current() then ctx.runOptional("Equip",ctx.doEquip) end
    end
    if not current() then return end
    ctx.state.throwSessionActive=false
    if ctx.state.completedThrows>completedAtStart or (turn and turn.completed>=turn.target) then queuePlotCheckpoint() end
    if ctx.state.purchaseUrgent then ctx.servicePurchases(true) end
    if ctx.plotUpgradeGateActive() then return end
    if not current() then return end
    ctx.runOptional("Sell",ctx.doSell)
    if not current() then return end
    ctx.state.throwSessionActive=false
    ctx.servicePurchases(true)
    if ctx.plotUpgradeGateActive() then return end
    if turn and current() then ctx.state.allInOneTurn=nil end
end
function ctx.syncAutomation()
    if not ctx.state.alive then return end
    ctx.state.running=hasActions()
    ctx.state.throwDraining=ctx.state.throwCommitted==true and not ctx.featureEnabled("Throw")
    present("refreshMenuState")
    if not ctx.state.running and not ctx.state.throwDraining then
        if ctx.state.cinemaPending then ctx.state.cinemaInterrupted=true end
        if ctx.cancelThrowApproach then ctx.cancelThrowApproach() end
        present("stopThrowPresentation")
        present("say","Ready. Turn On A Feature.")
        return
    end
    if ctx.state.throwDraining then present("say","Finishing the current throw before stopping...") end
    if ctx.state.busy then return end
    ctx.state.busy=true
    task.spawn(function()
        while ctx.state.alive and (ctx.state.running or ctx.state.throwDraining) do
            ctx.state.throwSessionActive=false
            local ok,err=xpcall(cycle,debug.traceback)
            if not ok then present('snapshot','WORKER_ERROR',{reason=err}) end
            ctx.state.throwSessionActive=false
            ctx.state.purchaseServicing=false
            ctx.state.actionFeature,ctx.state.actionRevision=nil,nil
            pcall(releaseTraining)
            if not hasActions() then ctx.state.running=false;present("refreshMenuState") end
            if not ok and ctx.state.alive and ctx.state.running then
                present("say","Retrying Enabled Features...")
            end
            local revision=ctx.state.controlRevision
            local deadline=os.clock()+(ok and 1 or 3)
            local batch=cfg.AllInOne and ctx.state.allInOneTurn
            local urgentDeferred=ctx.state.throwViewArmed or ctx.state.nativeCinemaActive or ctx.state.cinemaPending
                or ctx.state.throwCommitted or (batch and batch.phase=="throw" and batch.completed<batch.target)
             
             
             
            if ctx.state.alive and (ctx.state.running or ctx.state.throwDraining) then task.wait(0.05) end
            while ctx.state.alive and ctx.state.running and revision==ctx.state.controlRevision
                and (not ctx.state.purchaseUrgent or urgentDeferred) and os.clock()<deadline do
                task.wait(0.1)
            end
        end
        pcall(releaseTraining)
        if ctx.serviceDreamland and ctx.dreamlandCleanupPending() then pcall(ctx.serviceDreamland) end
        ctx.state.busy=false
    end)
end
local description="Auto Trainning -> Throw Food 🔁"
local pages=ctx.view.pages
local function toggleCallback(key,label)
    local b
    return function()
        b=ctx.view.controls[key]
        cfg[key]=not cfg[key]
        present('snapshot','SETTING_CHANGED',{key=key,value=cfg[key]})
        if key=="AllInOne" then ctx.state.allInOneTurn=nil end
        if key=="AutoSaveConfig" then
            local ok,reason=ctx.setAutoSaveConfig(cfg.AutoSaveConfig)
            present("say",ok and ("Auto Save Config "..(cfg.AutoSaveConfig and "On" or "Off"))
                or ("Config Could Not Be Saved: "..tostring(reason)))
        else ctx.save() end
        present("refreshToggle",b,cfg[key])
        if key=="BoostFPS" then ctx.updateBoostFPS() end
        if key=="AntiAFK" then present('antiAFKChanged') end
        if key=="X2ThrowSpeed" then
            present("updateCinemaSpeed")
            present("updateThrowPresentation")
            present("say","X2 Throw Speed: "..(cfg.X2ThrowSpeed and "On" or "Off")
                ..(ctx.state.throwSpeedMode~=nil and " (next throw)" or ""))
        end
        if key=="DreamlandAuto" or key=="DreamlandClaim" or key=="DreamlandStop24" or key=="IndexCollect"
            or key=="FeastGobbler" or key=="FeastIndex" or key=="FeastFarm" or key=="FeastMega"
            or key=="FreezePieces" or key=="FreezeIndex" then
            ctx.dreamlandSettingsChanged(key)
        end
        if (key=="FeastCook" or key=="FeastClaim" or key=="FeastFarm" or key=="FeastGobbler" or key=="FeastMega") and ctx.feastSettingsChanged then ctx.feastSettingsChanged(key) end
        if (key=="FreezePieces" or key=="FreezeIndex" or key=="FreezePlace" or key=="FreezeCube") and ctx.freezeSettingsChanged then ctx.freezeSettingsChanged(key) end
        if key=="SellFilter" then ctx.refreshSellCount() end
        if key=="IndexClaim" and ctx.indexClaimChanged then present("indexClaimChanged") end
        if key~="BoostFPS" and key~="AutoSaveConfig" and key~="AntiAFK" and key~="X2ThrowSpeed" and key~="DreamlandStop24"
            and key~="SellFilter" and key~="IndexClaim" then
            if key=="Upgrade" or key=="PlotUpgrade" or key=="Food" then
                if cfg[key] then ctx.requestPurchase(key) end
            elseif key~="X2" and key~="Equip" and key~="Sell" and key~="DreamlandAuto" and key~="DreamlandClaim" and key~="IndexCollect"
                and key~="DreamlandCash" and key~="DreamlandTraining" and key~="DreamlandPotion"
                and key~="FeastCook" and key~="FeastClaim" and key~="FeastGobbler" and key~="FeastIndex" and key~="FeastMega"
                and key~="FreezePieces" and key~="FreezeIndex" and key~="FreezePlace" and key~="FreezeCube" then ctx.state.controlRevision=ctx.state.controlRevision+1 end
            ctx.syncAutomation()
            if key=="Equip" and cfg.Equip and ctx.state.running then
                if ctx.state.purchaseServicing or ctx.state.dreamlandShopBusy then ctx.state.equipDeferred=true
                else pcall(ctx.doEquip) end
            end
        end
        if (key=="Throw" or key=="AllInOne") and ctx.updateThrowPresentation then
            present("updateThrowPresentation")
        end
    end
end
local function toggle(key,label,desc,page)
    local b=ctx.addToggle(label,desc,pages[page],nil,toggleCallback(key,label))
    ctx.view.controls[key]=b
    ctx.refreshToggle(b,cfg[key],true)
    return b
end
 
local function number(key,title,min,max,page,softMax)
    local box
    local function commit(value)
        if value and value==value and value~=math.huge and value~=-math.huge then
            cfg[key]=math.floor(math.clamp(value,min,max))
            present('snapshot','SETTING_CHANGED',{key=key,value=cfg[key]})
            ctx.save()
        end
        box.Text=tostring(cfg[key])
        if key=="SellAtCount" then ctx.refreshSellCount() end
    end
    box=ctx.addNumber(title,nil,pages[page],nil,cfg[key],{min=min,max=max,softMax=softMax,commit=commit})
    ctx.view.controls[key]=box
    table.insert(ctx.connections,box.FocusLost:Connect(function() commit(tonumber(box.Text)) end))
    return box
end
 
ctx.addSection('Loop',pages['Main Farm'])
toggle("AllInOne","Auto Trainning and Throwing With Loop",description,'Main Farm')
number("TrainSeconds","Training Time (Seconds)",5,3600,'Main Farm',600)
number("ThrowsPerTurn","Throws Per Turn",1,100,'Main Farm',100)
ctx.addSection('Farming',pages['Main Farm'])
toggle("Train","Auto Train","Auto Trainning Power On Bar",'Main Farm')
toggle("X2","Auto Tap X2","Automatically target the x2 bonus when it appears during training",'Main Farm')
toggle("Throw","Auto Throw Food ( Full Power )","Automatic throw and power bar alignment +20 power",'Main Farm')
toggle("X2ThrowSpeed","X2 Throw Speed",nil,'Main Farm')
toggle("Equip","Equip Best","Equip your best pet in backpack",'Main Farm')
 
local freezePage=pages['Deep Freeze Event']
ctx.addSection('Deep Freeze',freezePage)
ctx.addFreezePanel(freezePage)
toggle("FreezePieces","Auto Ice Monster Pieces","During each freeze, throws into frozen maps whose piece you still need",'Deep Freeze Event')
toggle("FreezeIndex","Auto Collect Deep Freeze Index","During each freeze, throws where a missing frozen pet is most likely",'Deep Freeze Event')
ctx.addSection('Cryo Chamber',freezePage)
toggle("FreezePlace","Auto Place Pieces","Puts every piece you hold into Captain Skip's Cryo Chamber",'Deep Freeze Event')
toggle("FreezeCube","Auto Break Ice Cubes","Taps the ice cube for you so throws don't wait",'Deep Freeze Event')
ctx.view.freezeNote=ctx.textLabel('Maps freeze for 5 minutes every 30 minutes (Starfall Heights every time). Between freezes the normal farm keeps running. Captain Skip is talked to automatically. The 42-pet Index reward (Frozen trail) is claimed by Auto Claim Index.',nil,54,freezePage)
 
ctx.addSection('Upgrades',pages.Upgrade)
toggle("Upgrade","Upgrade Training Bar","Automatically upgrade the training bar to the next level",'Upgrade')
toggle("PlotUpgrade","Auto Upgrade Plot","Automatic plot upgrade",'Upgrade')
toggle("Food","Buy Next Food","Auto buy next food",'Upgrade')
ctx.addSection('Index',pages.Upgrade)
toggle("IndexClaim","Auto Claim Index","Claim Index collection rewards as soon as they are complete",'Upgrade')
toggle("IndexCollect","Auto Collect Index","Catch missing World Index pets, lowest map first; sets power and borrows an owned lower Food when needed",'Upgrade')
 
ctx.addSection('Selling',pages['Auto Sell'])
toggle("Sell","Auto Sell All Backpack",nil,'Auto Sell')
number("SellAtCount","Sell When Backpack Reaches",1,1000000,'Auto Sell',500)
local _,countLabel,note=ctx.addInfo("Backpack Pets","Sell when the Backpack count reaches or exceeds your number. The count is every Backpack pet (same as the game's SELL ALL); with Sell Filter on, only matching pets are sold. Placed and bought pets are kept.",
    pages['Auto Sell'],nil,104)
note.TextWrapped,note.TextTruncate=true,Enum.TextTruncate.None
ctx.view.sellCount=countLabel
ctx.addSection('Sell Filter',pages['Auto Sell'])
toggle("SellFilter","Sell By Rarity And Mutation","Only sell pets whose rarity AND mutation are both selected. Unknown values are kept.",'Auto Sell')
local function chips(title,names,prefix)
    return ctx.addChips(title,pages['Auto Sell'],names,function(name) return cfg[prefix..name]==true end,function(name)
        cfg[prefix..name]=not cfg[prefix..name]
        present('snapshot','SETTING_CHANGED',{key=prefix..name,value=cfg[prefix..name]})
        ctx.save(); ctx.refreshSellCount()
    end)
end
if ctx.sellRarities then chips("Rarity",ctx.sellRarities,"SellR_") end
if ctx.sellMutations then chips("Mutation",ctx.sellMutations,"SellM_") end
ctx.refreshSellCount()
 
ctx.addSection('Performance',pages.Setting)
toggle("BoostFPS","Boost FPS",nil,'Setting')
toggle("AntiAFK","Anti AFK","Waiting for protection...",'Setting')
ctx.addSection('System',pages.Setting)
local menuKeys={"RightControl","RightShift","LeftControl","Insert","F1","F2"}
ctx.view.controls.MenuKey=ctx.addKey("Toggle Menu",pages.Setting,cfg.MenuKey,function()
    local index=1
    for i,k in ipairs(menuKeys) do if k==cfg.MenuKey then index=i end end
    cfg.MenuKey=menuKeys[index%#menuKeys+1]
    present('snapshot','SETTING_CHANGED',{key='MenuKey',value=cfg.MenuKey})
    ctx.save()
    return cfg.MenuKey
end)
toggle("AutoSaveConfig","Auto Save Config",nil,'Setting')
ctx.view.controls.SaveConfig=ctx.addRun("Save Config",pages.Setting,function()
    local ok,reason=ctx.saveConfigNow()
    present("say",ok and "Config saved." or ("Config Could Not Be Saved: "..tostring(reason)))
end)
end


 
 
MODULES.diagnostics = function(ctx)
local UIS=ctx.services.UIS
local connections=ctx.connections
local drag={active=false}
local launcherDrag={active=false,suppressClick=false}
ctx.view.dragState=drag
ctx.view.launcherDrag=launcherDrag
 
 
function ctx.menuOwnsPointer(input)
    if not ctx.state.alive then return false end
    local ok,hit=pcall(function()
        local gui=ctx.view.gui
        if not gui.Parent or not gui.Enabled then return false end
        local kind=input and input.UserInputType
        if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.MouseButton2
            and kind~=Enum.UserInputType.MouseWheel and kind~=Enum.UserInputType.MouseMovement
            and kind~=Enum.UserInputType.Touch then return false end
        if drag.active or launcherDrag.active then return true end
        local point=input.Position
        if not point then return false end
        for _,root in ipairs({ctx.view.panel,ctx.view.reopen}) do
            if root.Parent==gui and root.Visible then
                local p,s=root.AbsolutePosition,root.AbsoluteSize
                if point.X>=p.X and point.X<p.X+s.X and point.Y>=p.Y and point.Y<p.Y+s.Y then return true end
            end
        end
        return false
    end)
    return ok and hit==true
end
 
 
 
 
pcall(function()
    local scripts=ctx.player:FindFirstChild('PlayerScripts')
    local client=scripts and scripts:FindFirstChild('Client')
    local controllers=client and client:FindFirstChild('Controllers')
    local module=controllers and controllers:FindFirstChild('TapBlockers')
    if not module or not module:IsA('ModuleScript') then return end
    local api=require(module)
    if not ctx.state.alive or type(api)~='table' or type(api.Hit)~='function' then return end
    local original=api.Hit
    local function owned(input,...)
        local kind=input and input.UserInputType
        if (kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.Touch)
            and ctx.menuOwnsPointer(input) then return true end
        return original(input,...)
    end
     
    table.insert(ctx.disposers,function() if api.Hit==owned then api.Hit=original end end)
    api.Hit=owned
end)
 
 
 
local cameraRight,cameraTouches=false,{}
function ctx.releaseMenuPointerCapture() cameraRight=false;cameraTouches={} end
pcall(function()
    local service=game:GetService('ContextActionService')
    local name='ClipperHubMenuPointer:'..tostring({})
    local function cameraInput(_,state,input)
        if not ctx.state.alive then return Enum.ContextActionResult.Pass end
        local kind=input.UserInputType
        local ending=state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel
        local owned=false
        if kind==Enum.UserInputType.MouseWheel then owned=ctx.menuOwnsPointer(input)
        elseif kind==Enum.UserInputType.MouseButton2 then
            if state==Enum.UserInputState.Begin then cameraRight=ctx.menuOwnsPointer(input) end
            owned=cameraRight
            if ending then cameraRight=false end
        elseif kind==Enum.UserInputType.Touch then
            if state==Enum.UserInputState.Begin and ctx.menuOwnsPointer(input) then cameraTouches[input]=true end
            owned=cameraTouches[input]==true
            if ending then cameraTouches[input]=nil end
        end
        return owned and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
    end
    table.insert(ctx.disposers,function() service:UnbindAction(name);ctx.releaseMenuPointerCapture() end)
    service:BindActionAtPriority(name,cameraInput,false,3001,
        Enum.UserInputType.MouseWheel,Enum.UserInputType.MouseButton2,Enum.UserInputType.Touch)
end)
table.insert(connections, ctx.view.dragHeader.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if not ctx.view.menuOpen then return end
        if ctx.finishMenuDragMotion then ctx.finishMenuDragMotion()
        elseif ctx.finishMenuMotion then ctx.finishMenuMotion() end
        drag.active,drag.input,drag.origin,drag.position=true,input,input.Position,ctx.view.panel.Position
    end
end))
table.insert(connections, (ctx.view.launcherInput or ctx.view.reopen).InputBegan:Connect(function(input)
    if not ctx.view.menuOpen and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then
        if ctx.finishLauncherMotion then ctx.finishLauncherMotion() end
        drag.active=false
        launcherDrag.active,launcherDrag.suppressClick=true,false
        launcherDrag.input,launcherDrag.origin,launcherDrag.position=input,input.Position,ctx.view.reopen.Position
    end
end))
table.insert(connections, UIS.InputChanged:Connect(function(input)
    if drag.active and ctx.view.menuOpen and (input.UserInputType == Enum.UserInputType.MouseMovement or input==drag.input) then
        local d = input.Position-drag.origin
        local p=drag.position
        ctx.view.panel.Position = UDim2.new(p.X.Scale,math.floor(p.X.Offset+d.X+0.5),p.Y.Scale,math.floor(p.Y.Offset+d.Y+0.5))
    end
    if launcherDrag.active and not ctx.view.menuOpen
        and (input==launcherDrag.input or (launcherDrag.input.UserInputType==Enum.UserInputType.MouseButton1
            and input.UserInputType==Enum.UserInputType.MouseMovement)) then
        local d=input.Position-launcherDrag.origin
        if d.Magnitude>=6 then launcherDrag.suppressClick=true end
        if launcherDrag.suppressClick then
            local p=launcherDrag.position
            local camera=workspace.CurrentCamera
            if camera then
                local size=camera.ViewportSize
                ctx.positionLauncher(p.X.Scale*size.X+p.X.Offset+d.X,p.Y.Scale*size.Y+p.Y.Offset+d.Y)
            end
        end
    end
end))
table.insert(connections, UIS.InputEnded:Connect(function(input)
    if input==drag.input then drag.active=false; drag.input=nil end
    if input==launcherDrag.input then launcherDrag.active=false; launcherDrag.input=nil end
end))
table.insert(ctx.disposers,function() drag.active=false; launcherDrag.active=false end)
table.insert(connections, UIS.InputBegan:Connect(function(input, processed)
    if input.KeyCode == Enum.KeyCode.End then ctx.halt("Emergency stop. Finish game action manually.") end
    local menuKey=Enum.KeyCode[(ctx.cfg and ctx.cfg.MenuKey) or 'RightControl'] or Enum.KeyCode.RightControl
    if not processed and input.KeyCode == menuKey then ctx.toggleMenu() end
end))
table.insert(connections, ctx.view.gui:GetPropertyChangedSignal("Enabled"):Connect(function()
    if ctx.state.alive and not ctx.view.gui.Enabled then ctx.view.gui.Enabled = true end
end))
 
local function refresh(method)
    if ctx[method] then
        local ok,err=pcall(ctx[method])
        if not ok and ctx.log then pcall(ctx.log,'DEFERRED_ERROR',{method=method,reason=err}) end
    end
end
task.spawn(function()
    while ctx.state.alive do
        refresh('updateAntiAFK')
        refresh('flushMenuState')
        refresh('updateMenuStats')
        refresh('refreshSellCount')
        refresh('serviceIndexClaim')
        refresh('refreshDreamlandView')
        refresh('refreshFeastView')
        refresh('refreshFreezeView')
        refresh('serviceFreezeCube')
        refresh('refreshDreamlandShop')
        refresh('restoreDreamlandWhenStopped')
        task.wait(1)
    end
end)
ctx.say("Ready. Turn On A Feature.")
end



local FEATURE_ORDER = {
  "logging", "config", "utilities", "input", "training", "plots", "cinema",
  "cinema_view", "cinema_speed", "presentation", "pet_observer", "throw",
  "equipment", "sell_api", "selling", "purchase_api", "upgrade", "plot_upgrade",
  "food", "boost_fps", "dreamland", "feast_event", "deep_freeze", "dreamland_shop",
  "anti_afk", "index_rewards", "controller", "diagnostics",
}

local hubEnv = (type(getgenv) == "function" and getgenv()) or _G
local ctx = {
  services = {
    Players = Players, RunService = game:GetService("RunService"),
    UIS = UserInputService, Http = game:GetService("HttpService"),
    Lighting = game:GetService("Lighting"), TweenService = TweenService,
  },
  player = player,
  pg = playerGui,
  env = hubEnv,
  state = {
    alive = true, running = false, busy = false,
    completedThrows = 0, equippedThroughThrow = 0,
    cinemaPending = false, cinemaContinueSerial = 0, cinemaInterrupted = false,
    cinemaObserved = false,
    nativeCinemaActive = false, nativeCinemaManual = false, nativeCompletePending = false,
    nativeCinemaSerial = 0, nativeViewCompleted = false, nativeThrowFailed = false,
    throwCommitted = false, throwDraining = false, throwViewArmed = false,
    statusText = "Ready. Turn On A Feature.",
  },
  connections = {},
  disposers = {},
}
ctx.view = {
  controls = {}, toggleVisuals = {}, numberVisuals = {},
  navigation = {}, activeTab = window.ActiveTab and window.ActiveTab.Name or "Home",
  gui = window.Gui, panel = window.Main, body = window.Content,
  dragHeader = window.Topbar,
  reopen = window.FloatButton, launcherInput = window.FloatButton,
  status = window.StatusLabel, menuOpen = window.Visible,
  menuAnimating = false,
}

 
ctx.view.pages = { Home = home }
ctx.view.pages["Main Farm"] = window:AddTab("Main Farm", TAB_ICONS.MainFarm)
ctx.view.pages["Deep Freeze Event"] = window:AddTab("Deep Freeze Event", TAB_ICONS.DeepFreeze)
ctx.view.pages.Upgrade = window:AddTab("Upgrade", TAB_ICONS.Upgrade)
ctx.view.pages["Auto Sell"] = window:AddTab("Auto Sell", TAB_ICONS.AutoSell)
 
ctx.view.pages.Setting = settings

 
for key, shortLabel in pairs({
  ["Main Farm"] = "Main Farm",
  ["Deep Freeze Event"] = "Deep Freeze",
  Upgrade = "Upgrade",
  ["Auto Sell"] = "Auto Sell",
}) do
  local page = ctx.view.pages[key]
  if page and page.Label then page.Label.Text = shortLabel end
end

 
for tab, order in pairs({
  [home] = 1,
  [ctx.view.pages["Main Farm"]] = 2,
  [ctx.view.pages["Deep Freeze Event"]] = 3,
  [ctx.view.pages.Upgrade] = 4,
  [ctx.view.pages["Auto Sell"]] = 5,
  [controls] = 6,
  [visual] = 7,
  [settings] = 8,
}) do
  if tab and tab.Button then tab.Button.LayoutOrder = order end
end
window:RefreshSidebar()

local function setButtonLabel(button, text)
  if not button then return end
  for _, child in ipairs(button:GetChildren()) do
    if child:IsA("TextLabel") then child.Text = tostring(text) return end
  end
  if button:IsA("TextButton") or button:IsA("TextLabel") then button.Text = tostring(text) end
end

local function paintToggle(handle, instant)
  local on = handle.on == true
  if handle.Button then tween(handle.Button, { BackgroundColor3 = on and C.blue or C.bg }, instant and 0 or nil) end
  if handle.Knob then tween(handle.Knob, {
    Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
    BackgroundColor3 = on and Color3.new(1, 1, 1) or C.dim,
  }, instant and 0 or nil) end
  local visual = ctx.view.toggleVisuals[handle]
  if visual then visual.on = on end
end

function ctx.addSection(text, parent)
  if type(parent) ~= "table" or type(parent.AddSection) ~= "function" then return nil end
  return parent:AddSection(text)
end

function ctx.textLabel(text, y, height, parent)
  parent = parent or home
  if type(parent) ~= "table" or type(parent.AddLabel) ~= "function" then return nil end
  return parent:AddLabel(text, height)
end

function ctx.addToggle(text, description, parent, y, callback, layout)
  if type(parent) ~= "table" or type(parent.AddToggle) ~= "function" then return nil end
  local height = description and 58 or 44
  local frame = addCard(parent, height)
  local label = make("TextLabel", {
    Size = UDim2.new(1, -70, 0, description and 20 or 44),
    Position = UDim2.fromOffset(12, description and 6 or 0),
    BackgroundTransparency = 1,
    Text = tostring(text), Font = Enum.Font.GothamMedium, TextSize = 13,
    TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
  }, frame)
  local desc
  if description then
    desc = make("TextLabel", {
      Size = UDim2.new(1, -70, 0, 18),
      Position = UDim2.fromOffset(12, 32),
      BackgroundTransparency = 1,
      Text = tostring(description), Font = Enum.Font.Gotham, TextSize = 10,
      TextColor3 = C.dim, TextWrapped = true,
      TextXAlignment = Enum.TextXAlignment.Left,
    }, frame)
  end
  local box = make("TextButton", {
    Size = UDim2.fromOffset(44, 24),
    Position = UDim2.new(1, -56, 0.5, -12),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, AutoButtonColor = false, Text = "",
  }, frame)
  round(box, 12)
  local knob = make("Frame", {
    Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3),
    BackgroundColor3 = C.dim, BorderSizePixel = 0,
  }, box)
  round(knob, 9)
  local handle = { Button = box, Knob = knob, Label = label, Description = desc, on = false }
  box.MouseButton1Click:Connect(function()
    handle.on = not handle.on
    paintToggle(handle, true)
    safeCall(callback, handle.on)
  end)
  ctx.view.toggleVisuals[handle] = { description = desc, label = label, on = false }
  return handle
end

function ctx.refreshToggle(handle, on, instant)
  if not handle then return end
  handle.on = on == true
  paintToggle(handle, instant)
end

function ctx.addNumber(text, description, parent, y, value, layout)
  if type(parent) ~= "table" or type(parent.AddTextBox) ~= "function" then return nil end
  local o = layout or {}
  local box = parent:AddTextBox(text, function(input)
    local number = tonumber(input)
    if number and o.commit then safeCall(o.commit, number) end
  end)
  box.Text = tostring(value)
  ctx.view.numberVisuals[box] = { min = o.min, max = o.max, softMax = o.softMax }
  if o.min and (o.softMax or o.max) then
    parent:AddSlider(text .. " (Slider)", o.min, o.softMax or o.max, value, function(v)
      box.Text = tostring(v)
      if o.commit then safeCall(o.commit, v) end
    end)
  end
  return box
end

function ctx.addInfo(titleText, text, parent, y, height)
  height = height or 96
  local card = addCard(parent, height)
  local heading = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 8),
    BackgroundTransparency = 1, Text = tostring(titleText), Font = Enum.Font.GothamBold,
    TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
  }, card)
  local body = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, height - 32), Position = UDim2.fromOffset(12, 30),
    BackgroundTransparency = 1, Text = tostring(text), Font = Enum.Font.Gotham,
    TextSize = 11, TextColor3 = C.dim, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
  }, card)
  return card, heading, body
end

function ctx.addKey(text, parent, current, callback)
  local frame = addCard(parent, 44)
  make("TextLabel", {
    Size = UDim2.new(1, -130, 1, 0), Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1, Text = tostring(text), Font = Enum.Font.GothamMedium,
    TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
  }, frame)
  local button = make("TextButton", {
    Size = UDim2.fromOffset(100, 26), Position = UDim2.new(1, -112, 0.5, -13),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, AutoButtonColor = false,
    Text = tostring(current), Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.blueSoft,
  }, frame)
  round(button, 8)
  outline(button, C.line, 1, 0.35)
  button.MouseButton1Click:Connect(function()
    local ok, nextKey = pcall(callback)
    if ok and nextKey then button.Text = tostring(nextKey) end
    safeCall(ctx.refreshMenuKeyLabel)
  end)
  return button
end

function ctx.addRun(text, parent, callback, caption)
  local frame = addCard(parent, 44)
  make("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1, Text = tostring(text), Font = Enum.Font.GothamMedium,
    TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
  }, frame)
  local button = make("TextButton", {
    Size = UDim2.fromOffset(64, 26), Position = UDim2.new(1, -76, 0.5, -13),
    BackgroundColor3 = C.blueDeep, BorderSizePixel = 0, AutoButtonColor = false,
    Text = caption or "Run", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
  }, frame)
  round(button, 8)
  button.MouseButton1Click:Connect(function() safeCall(callback) end)
  return button
end

function ctx.addChips(title, parent, names, isOn, onToggle)
  if type(parent) ~= "table" then return nil, {} end
  parent:AddSection(title)
  local chips, labels = {}, {}
  local x = 0
  for _, name in ipairs(names) do
    local button = parent:AddButton(name, function()
      safeCall(onToggle, name)
      setButtonLabel(button, (isOn(name) == true and "[X] " or "[ ] ") .. name)
    end)
    labels[name] = button
    chips[name] = button
    x = x + 1
    if x >= 4 then x = 0 end
  end
  local function refresh()
    for _, name in ipairs(names) do
      setButtonLabel(labels[name], (isOn(name) == true and "[X] " or "[ ] ") .. name)
    end
  end
  refresh()
  return refresh, chips
end

local function makeStatusPanel(parent, height, keys)
  local card = addCard(parent, height)
  local values = {}
  local timer = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 22), Position = UDim2.fromOffset(12, 6),
    BackgroundTransparency = 1, Text = "Reading event data...", Font = Enum.Font.GothamBold,
    TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
  }, card)
  local status = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 28),
    BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham,
    TextSize = 11, TextColor3 = C.blueSoft, TextXAlignment = Enum.TextXAlignment.Left,
  }, card)
  values.timer, values.status = timer, status
  for i, key in ipairs(keys) do
    values[key] = make("TextLabel", {
      Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 54 + (i - 1) * 24),
      BackgroundTransparency = 1, Text = "--", Font = Enum.Font.GothamMedium,
      TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
  end
  return card, values
end

function ctx.addFreezePanel(parent)
  local card, values = makeStatusPanel(parent, 160, { "frozen", "pieces", "milestone", "index" })
  ctx.view.freezePanel = values
  return card
end

function ctx.paintFreeze(t)
  local v = ctx.view.freezePanel
  if not v or type(t) ~= "table" then return end
  v.timer.Text = t.timer or "--"
  v.status.Text = t.status or ""
  for _, key in ipairs({ "frozen", "pieces", "milestone", "index" }) do
    v[key].Text = t[key] or "--"
  end
end

function ctx.addFeastPanel(parent)
  local card, values = makeStatusPanel(parent, 160, { "ingredients", "sandwiches", "gobbler", "chef", "power" })
  ctx.view.feastPanel = values
  return card
end

function ctx.paintFeast(t)
  local v = ctx.view.feastPanel
  if not v or type(t) ~= "table" then return end
  v.timer.Text = t.timer or "--"
  v.status.Text = t.status or ""
  for _, key in ipairs({ "ingredients", "sandwiches", "gobbler", "chef", "power" }) do
    v[key].Text = t[key] or "--"
  end
end

function ctx.addDreamlandStatus(parent)
  ctx.view.dreamlandTitle = ctx.view.dreamlandTitle or true
  return nil
end
function ctx.addDreamlandCollection(parent)
  ctx.view.dreamlandTitle = ctx.view.dreamlandTitle or true
  return nil
end
function ctx.paintDreamlandCollection(snapshot, eventText, statusText)
  if type(snapshot) ~= "table" then return end
end

function ctx.addChoice(text, parent, y, choices, current, callback, reflow)
  local frame = addCard(parent, 44)
  local label = make("TextLabel", {
    Size = UDim2.new(1, -170, 1, 0), Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1, Text = tostring(text), Font = Enum.Font.GothamMedium,
    TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
  }, frame)
  local index = 1
  for i, choice in ipairs(choices) do if choice[1] == current then index = i end end
  local button = make("TextButton", {
    Size = UDim2.fromOffset(140, 26), Position = UDim2.new(1, -152, 0.5, -13),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, AutoButtonColor = false,
    Text = tostring(choices[index] and choices[index][2] or current),
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.blueSoft,
  }, frame)
  round(button, 8)
  button.MouseButton1Click:Connect(function()
    index = index % #choices + 1
    button.Text = tostring(choices[index][2])
    safeCall(callback, choices[index][1])
  end)
  return button, nil
end

function ctx.button(text, x, y, width, callback, parent, composite)
  local button = make("TextButton", {
    Size = UDim2.fromOffset(width or 100, 30), Position = UDim2.fromOffset(x or 0, y or 0),
    BackgroundColor3 = C.card, BorderSizePixel = 0, AutoButtonColor = false,
    Text = tostring(text), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
  }, parent or window.Main)
  round(button, 8)
  button.MouseButton1Click:Connect(function() safeCall(callback) end)
  return button
end

function ctx.say(text)
  ctx.state.statusText = tostring(text)
  pcall(function() window:SetStatus(text) end)
  safeCall(ctx.refreshMenuState)
end

function ctx.refreshMenuState()
  ctx.view.menuOpen = window.Visible
  ctx.view.activeTab = window.ActiveTab and window.ActiveTab.Name or ctx.view.activeTab
  pcall(function() window:SetStatus(ctx.state.statusText) end)
  return true
end

function ctx.flushMenuState()
  return ctx.refreshMenuState()
end

function ctx.updateMenuStats()
   
end

function ctx.refreshMenuKeyLabel()
  local button = ctx.view.controls and ctx.view.controls.MenuKey
  if button then setButtonLabel(button, tostring(ctx.cfg and ctx.cfg.MenuKey or "RightControl")) end
end

function ctx.setMenuVisible(open)
  window:Toggle(open == true)
  ctx.view.menuOpen = window.Visible
end

function ctx.toggleMenu()
  ctx.setMenuVisible(not window.Visible)
end

function ctx.selectMenuTab(name)
  local tab = window:GetTab(name)
  if tab then window:SelectTab(tab) end
end

function ctx.positionLauncher(x, y)
  local button = window.FloatButton
  local camera = workspace.CurrentCamera
  if not button or not camera then return end
  local size = camera.ViewportSize
  button.Position = UDim2.fromOffset(
    math.floor(math.clamp(x, 4, math.max(4, size.X - 56))),
    math.floor(math.clamp(y, 4, math.max(4, size.Y - 56)))
  )
end

function ctx.finishMenuMotion() end
function ctx.finishMenuDragMotion() end
function ctx.finishLauncherMotion() end

local hubHandle
local function unloadHub()
  if not ctx.state.alive then return end
  ctx.state.alive, ctx.state.running = false, false
  for _, connection in ipairs(ctx.connections) do pcall(function() connection:Disconnect() end) end
  for _, dispose in ipairs(ctx.disposers) do pcall(dispose) end
  if hubEnv.ClipperHubRuntime == hubHandle then hubEnv.ClipperHubRuntime = nil end
end

hubHandle = { Unload = unloadHub, Version = "clipperhub-tffa" }
pcall(function()
  local previous = hubEnv.ClipperHubRuntime
  if previous and type(previous.Unload) == "function" then pcall(previous.Unload) end
end)
hubEnv.ClipperHubRuntime = hubHandle
window._onDestroy = window._onDestroy or {}
table.insert(window._onDestroy, unloadHub)

local hubOK, hubError = pcall(function()
  for _, name in ipairs(FEATURE_ORDER) do
    local init = MODULES[name]
    if type(init) ~= "function" then
      addLog("[ClipperHub] skip " .. name .. ": module missing")
    else
      local ok, err = pcall(init, ctx)
      if not ok then addLog("[ClipperHub] error " .. name .. ": " .. tostring(err)) end
    end
  end

  if type(ctx.syncAutomation) == "function" then pcall(ctx.syncAutomation) end
  local controlCount = 0
  for _ in pairs(ctx.view.controls) do controlCount = controlCount + 1 end
  addLog("[ClipperHub] " .. tostring(#FEATURE_ORDER) .. " module siap, " .. controlCount .. " kontrol")
end)

if not hubOK then
  addLog("[ClipperHub] init error: " .. tostring(hubError))
end

pcall(function()
  if hubEnv then hubEnv.ClipperHubRuntime = hubHandle end
end)

	return window
end

pcall(function()
	local old = getgenv and getgenv().ClipperHubWindow
	if old then
		old:Destroy()
	end
	local hosts = { playerGui }
	pcall(function()
		local h
		if type(gethui) == "function" then
			h = gethui()
		elseif type(get_hui) == "function" then
			h = get_hui()
		elseif type(syn) == "table" and type(syn.protect_gui) == "function" then
			h = game:GetService("CoreGui")
		end
		if h then table.insert(hosts, h) end
	end)
	for _, host in ipairs(hosts) do
		for _, gui in ipairs(host:GetChildren()) do
			if gui.Name == "ClipperHub_TempeteUI" or gui.Name == "ClipperHub_Float" or gui.Name == "ClipperHub_Error" then
				gui:Destroy()
			end
		end
	end
end)

local created = Tempete:CreateWindow()

pcall(function()
	if getgenv then
		getgenv().ClipperHub = Tempete
		getgenv().ClipperHubWindow = created
		getgenv().ClipperHubBuild = "clipperhub-tffa-v10"
	end
end)

addLog("[ClipperHub] UI siap dalam " .. tostring(math.floor((os.clock() - startedAt) * 1000)) .. " ms")
return created
end)

if not loaded then
	local message = "[ClipperHub] ERROR: " .. tostring(loadError)
	addLog(message)
	if debugFrame then debugFrame.Visible = true end
	pcall(function()
		local plr = game:GetService("Players").LocalPlayer
		local pg = plr and plr:FindFirstChild("PlayerGui")
		if not pg then return end
		local g = Instance.new("ScreenGui")
		g.Name = "ClipperHub_Error"
		g.IgnoreGuiInset = true
		g.Parent = pg
		local f = Instance.new("Frame", g)
		f.Size = UDim2.fromOffset(440, 140)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BackgroundColor3 = Color3.fromRGB(35, 12, 18)
		local t = Instance.new("TextLabel", f)
		t.Size = UDim2.new(1, -20, 1, -20)
		t.Position = UDim2.fromOffset(10, 10)
		t.BackgroundTransparency = 1
		t.Text = message
		t.TextColor3 = Color3.fromRGB(255, 220, 220)
		t.TextWrapped = true
		t.Font = Enum.Font.Code
		t.TextSize = 13
		task.delay(15, function()
			g:Destroy()
		end)
	end)
end
