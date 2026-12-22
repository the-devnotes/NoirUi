local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local EXISTING_NAME = "NoirUI"
local GuiParent = (gethui and gethui()) or PlayerGui

if GuiParent:FindFirstChild(EXISTING_NAME) then
	local existing = GuiParent:FindFirstChild(EXISTING_NAME)
	if existing:GetAttribute("Running") then
		warn("[NoirUI] Sudah berjalan, instance lama diganti.")
	end
	existing:Destroy()
end

local Theme = {
	Background    = Color3.fromRGB(13, 13, 14),
	Surface       = Color3.fromRGB(19, 19, 21),
	SurfaceLight  = Color3.fromRGB(26, 26, 29),
	SurfaceHover  = Color3.fromRGB(34, 34, 38),
	Sidebar       = Color3.fromRGB(10, 10, 11),
	Border        = Color3.fromRGB(255, 255, 255),
	BorderStrong  = 0.85,
	BorderSoft    = 0.94,
	TextPrimary   = Color3.fromRGB(250, 250, 251),
	TextSecondary = Color3.fromRGB(142, 142, 150),
	TextTertiary  = Color3.fromRGB(90, 90, 96),
	Accent        = Color3.fromRGB(255, 255, 255),
	AccentMuted   = Color3.fromRGB(200, 200, 204),
	Success       = Color3.fromRGB(100, 220, 145),
	Danger        = Color3.fromRGB(235, 100, 100),
	Track         = Color3.fromRGB(40, 40, 44),
	Font          = Enum.Font.Gotham,
	FontMedium    = Enum.Font.GothamMedium,
	FontSemibold  = Enum.Font.GothamSemibold,
	FontBold      = Enum.Font.GothamBold,
}

local DEFAULT_LOGO = "rbxassetid://102269948329032"
local DEFAULT_DISCORD = "https://discord.gg/qvbU2m8Bvk"
local DEFAULT_YOUTUBE = "https://youtube.com/@lang-clipper"
local DEFAULT_BG_URL = "https://raw.githubusercontent.com/the-devnotes/NoirUi/master/bg_v1.jpg"
local DEFAULT_PRESENCE_URL = "https://clipperhub-loader.vercel.app/api/presence"
local CARD_TRANSPARENCY = 0.28
local CARD_HEIGHT = 56
local CARD_RADIUS = 10

local function resolveImageAsset(source, imgLabel)
	if not source or source == "" or source == false then
		imgLabel.Image = ""
		imgLabel.Visible = false
		return
	end
	if type(source) == "string" and (source:sub(1, 7) == "http://" or source:sub(1, 8) == "https://") then
		if getcustomasset and writefile then
			task.spawn(function()
				local ok, data = pcall(function()
					return game:HttpGet(source)
				end)
				if ok and type(data) == "string" and #data > 0 then
					local fname = "noir_bg_cache.jpg"
					local ext = source:match("%.([%a%d]+)$")
					if ext then fname = "noir_bg_cache." .. ext:lower() end
					if pcall(writefile, fname, data) then
						local assetOk, assetId = pcall(getcustomasset, fname)
						if assetOk and assetId and imgLabel.Parent then
							imgLabel.Image = assetId
							imgLabel.Visible = true
						end
					end
				end
			end)
		end
		return
	end
	imgLabel.Image = source
	imgLabel.Visible = true
end

local function copyToClipboard(text)
	local ok = pcall(function()
		if setclipboard then
			setclipboard(text)
		elseif toclipboard then
			toclipboard(text)
		elseif writeclipboard then
			writeclipboard(text)
		else
			error("clipboard unavailable")
		end
	end)
	return ok
end

local function getDeviceScale()
	local camera = workspace.CurrentCamera
	local w, h = 1920, 1080
	if camera then
		local ok, vp = pcall(function() return camera.ViewportSize end)
		if ok and vp then
			w, h = vp.X, vp.Y
		end
	end
	local scale = 1.0
	local device = "desktop"
	if w <= 500 then
		scale, device = 0.74, "mobile"
	elseif w <= 1100 then
		scale, device = 0.89, "tablet"
	end
	local fitW = (w - 28) / 640
	local fitH = (h - 56) / 440
	scale = math.clamp(math.min(scale, fitW, fitH), 0.55, 1.0)
	return scale, device
end

local function create(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do inst[k] = v end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	return inst
end

local function corner(radius, parent)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function stroke(parent, transparency, thickness, color)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Border
	s.Transparency = transparency or Theme.BorderSoft
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function createCard(parent, isButton, height)
	local props = {
		Size = UDim2.new(1, 0, 0, height or CARD_HEIGHT),
		BackgroundColor3 = Theme.SurfaceLight,
		BackgroundTransparency = CARD_TRANSPARENCY,
		Parent = parent,
	}
	if isButton then
		props.Text = ""
		props.AutoButtonColor = false
	end
	local card = create(isButton and "TextButton" or "Frame", props)
	corner(CARD_RADIUS, card)
	stroke(card, Theme.BorderSoft)
	return card
end

local function padding(parent, all, left, right, top, bottom)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or all)
	p.PaddingBottom = UDim.new(0, bottom or all)
	p.PaddingLeft = UDim.new(0, left or all)
	p.PaddingRight = UDim.new(0, right or all)
	p.Parent = parent
	return p
end

local function tween(obj, props, time, style, dir)
	return TweenService:Create(
		obj,
		TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
end

local Icons = {
	home      = "rbxassetid://10723407389",
	community = "rbxassetid://10747373426",
	users     = "rbxassetid://10747373426",
	player    = "rbxassetid://10747373176",
	visual   = "rbxassetid://10723346959",
	settings = "rbxassetid://10734950309",
	script   = "rbxassetid://10723367380",
	misc     = "rbxassetid://10723424505",
	combat   = "rbxassetid://10734975692",
	world    = "rbxassetid://10723404337",
	close    = "rbxassetid://10747384394",
	minimize = "rbxassetid://10734896206",
	search   = "rbxassetid://10734943674",
	collapse = "rbxassetid://10709791281",
	expand   = "rbxassetid://10709791437",
	down      = "rbxassetid://10709790948",
	check     = "rbxassetid://10709790644",
	copy      = "rbxassetid://10709812159",
	link      = "rbxassetid://10723426722",
	discord   = "rbxassetid://10734888228",
	youtube   = "rbxassetid://10734923549",
	external  = "rbxassetid://10723346684",
	activity  = "rbxassetid://10709752035",
	gauge     = "rbxassetid://10723395708",
	refresh   = "rbxassetid://10734933222",
	server    = "rbxassetid://10734949856",
	wifi      = "rbxassetid://10747382504",
	clock     = "rbxassetid://10709805144",
	lock      = "rbxassetid://10723434711",
	shield    = "rbxassetid://10734951847",
	cpu       = "rbxassetid://10709813383",
	flame     = "rbxassetid://10723376114",
	egg       = "rbxassetid://10723345518",
	gift      = "rbxassetid://10723396402",
	save      = "rbxassetid://10734941499",
	folder    = "rbxassetid://10723386277",
	rotate    = "rbxassetid://10734940376",
	package       = "rbxassetid://10734909540",
	star          = "rbxassetid://10734966248",
	trophy        = "rbxassetid://10747363809",
	alertTriangle = "rbxassetid://10709753149",
	anchor        = "rbxassetid://10709761530",
	archive       = "rbxassetid://10709762233",
	award         = "rbxassetid://10709769406",
	axe           = "rbxassetid://10709769508",
	barChart      = "rbxassetid://10709770317",
	bell          = "rbxassetid://10709775704",
	bomb          = "rbxassetid://10709781460",
	bookmark      = "rbxassetid://10709782154",
	bot           = "rbxassetid://10709782230",
	box           = "rbxassetid://10709782497",
	bug           = "rbxassetid://10709782845",
	calendar      = "rbxassetid://10709789505",
	camera        = "rbxassetid://10709789686",
	car           = "rbxassetid://10709789810",
	cloud         = "rbxassetid://10709806740",
	code          = "rbxassetid://10709810463",
	coins         = "rbxassetid://10709811110",
	compass       = "rbxassetid://10709811445",
	crosshair     = "rbxassetid://10709818534",
	crown         = "rbxassetid://10709818626",
	database      = "rbxassetid://10709818996",
	dollar        = "rbxassetid://10723343958",
	download      = "rbxassetid://10723344270",
	filter        = "rbxassetid://10723375128",
	flag          = "rbxassetid://10723375890",
	gamepad       = "rbxassetid://10723395215",
	gem           = "rbxassetid://10723396000",
	ghost         = "rbxassetid://10723396107",
	grid          = "rbxassetid://10723404936",
	hammer        = "rbxassetid://10723405360",
	heart         = "rbxassetid://10723406885",
	help          = "rbxassetid://10723406988",
	hourglass     = "rbxassetid://10723407498",
	image         = "rbxassetid://10723415040",
	info          = "rbxassetid://10723415903",
	key           = "rbxassetid://10723416652",
	list          = "rbxassetid://10723433811",
	logOut        = "rbxassetid://10723434906",
	magnet        = "rbxassetid://10723435069",
	mail          = "rbxassetid://10734885430",
	map           = "rbxassetid://10734886202",
	mapPin        = "rbxassetid://10734886004",
	menu          = "rbxassetid://10734887784",
	moon          = "rbxassetid://10734897102",
	mountain      = "rbxassetid://10734897956",
	music         = "rbxassetid://10734905958",
	navigation    = "rbxassetid://10734906744",
	pieChart      = "rbxassetid://10734921727",
	plane         = "rbxassetid://10734922971",
	plus          = "rbxassetid://10734924532",
	power         = "rbxassetid://10734930466",
	rocket        = "rbxassetid://10734934585",
	send          = "rbxassetid://10734943902",
	share         = "rbxassetid://10734950553",
	shoppingBag   = "rbxassetid://10734952273",
	shoppingCart  = "rbxassetid://10734952479",
	skull         = "rbxassetid://10734962068",
	sliders       = "rbxassetid://10734963400",
	snowflake     = "rbxassetid://10734964600",
	sun           = "rbxassetid://10734974297",
	target        = "rbxassetid://10734977012",
	terminal      = "rbxassetid://10734982144",
	timer         = "rbxassetid://10734984606",
	trash         = "rbxassetid://10747362241",
	trees         = "rbxassetid://10747363016",
	trendingUp    = "rbxassetid://10747363465",
	unlock        = "rbxassetid://10747366027",
	upload        = "rbxassetid://10747366434",
	volume        = "rbxassetid://10747375679",
	wallet        = "rbxassetid://10747376205",
	wind          = "rbxassetid://10747382750",
	wrench        = "rbxassetid://10747383470",
}

local function makeIcon(parent, iconKey, sizePx, color, pos, anchor, zIndex)
	local img = iconKey
	if Icons[iconKey] then
		img = Icons[iconKey]
	end
	return create("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Image = img or Icons.misc,
		ImageColor3 = color or Theme.TextSecondary,
		AnchorPoint = anchor or Vector2.new(0, 0.5),
		Position = pos or UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(sizePx or 15, sizePx or 15),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = zIndex or 4,
		Parent = parent,
	})
end

local NoirUI = {}
NoirUI.__index = NoirUI
NoirUI.Theme = Theme
NoirUI.Icons = Icons
NoirUI.Flags = {}

function NoirUI:CreateWindow(config)
	config = config or {}
	local WindowTitle = config.Title or "NoirUI"
	local SubTitle = config.SubTitle or "v2.0"
	local WindowIcon = config.Icon or DEFAULT_LOGO

	local self = setmetatable({}, NoirUI)
	self.Tabs = {}
	self.CurrentTab = nil
	self.SidebarCollapsed = false
	self.Minimized = false
	self._connections = {}

	local function reg(conn)
		table.insert(self._connections, conn)
		return conn
	end

	local scale = getDeviceScale()

	local ScreenGui = create("ScreenGui", {
		Name = EXISTING_NAME,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		Parent = GuiParent,
	})
	ScreenGui:SetAttribute("Running", true)
	self.ScreenGui = ScreenGui

	local winW = math.floor(640 * scale)
	local winH = math.floor(440 * scale)

	local Main = create("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(winW, winH),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = ScreenGui,
	})
	corner(12, Main)
	stroke(Main, Theme.BorderStrong, 1)
	create("UISizeConstraint", {
		MinSize = Vector2.new(340, 280),
		MaxSize = Vector2.new(780, 540),
		Parent = Main,
	})

	local TopBar = create("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = Main,
	})
	corner(12, TopBar)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 12),
		Position = UDim2.new(0, 0, 1, -12),
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = TopBar,
	})
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = Theme.Border,
		BackgroundTransparency = Theme.BorderSoft,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = TopBar,
	})

	local TopIcon = create("ImageLabel", {
		Name = "TopIcon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		Image = WindowIcon,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 4,
		Parent = TopBar,
	})
	corner(5, TopIcon)

	create("TextLabel", {
		Text = WindowTitle,
		Font = Theme.FontSemibold,
		TextSize = 14,
		TextColor3 = Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 44, 0, 0),
		Size = UDim2.new(0.55, -44, 1, 0),
		ZIndex = 4,
		Parent = TopBar,
	})

	create("TextLabel", {
		Text = SubTitle,
		Font = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.TextTertiary,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -82, 0.5, 0),
		Size = UDim2.new(0.3, 0, 0, 16),
		ZIndex = 4,
		Parent = TopBar,
	})

	local function topBarButton(iconKey, offsetX, hoverColor)
		local Btn = create("TextButton", {
			Text = "",
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, offsetX, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			AutoButtonColor = false,
			ZIndex = 4,
			Parent = TopBar,
		})
		corner(7, Btn)
		local Ic = makeIcon(Btn, iconKey, 14, Theme.TextSecondary, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 5)
		reg(Btn.MouseEnter:Connect(function()
			tween(Btn, { BackgroundTransparency = 0 }, 0.12):Play()
			tween(Ic, { ImageColor3 = hoverColor or Theme.TextPrimary }, 0.12):Play()
		end))
		reg(Btn.MouseLeave:Connect(function()
			tween(Btn, { BackgroundTransparency = 1 }, 0.12):Play()
			tween(Ic, { ImageColor3 = Theme.TextSecondary }, 0.12):Play()
		end))
		return Btn
	end

	local CloseBtn = topBarButton("close", -14, Theme.Danger)
	local MinBtn = topBarButton("minimize", -46, Theme.TextPrimary)

	local OpenBtn = create("TextButton", {
		Name = "NoirOpenButton",
		Position = UDim2.new(0, 18, 0.5, -23),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = Theme.Surface,
		Text = "",
		AutoButtonColor = false,
		Visible = true,
		ClipsDescendants = true,
		ZIndex = 20,
		Parent = ScreenGui,
	})
	corner(10, OpenBtn)
	stroke(OpenBtn, Theme.BorderStrong, 1)

	local OpenIcon = create("ImageLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		Image = WindowIcon,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 21,
		Parent = OpenBtn,
	})
	corner(8, OpenIcon)

	self.OpenButton = OpenBtn
	local openEnabled = true
	local openDraggable = true

	local function setMinimized(state)
		self.Minimized = state and true or false
		Main.Visible = not self.Minimized
		OpenBtn.Visible = openEnabled
	end

	function self:SetMinimized(state)
		setMinimized(state)
	end

	function self:Toggle(state)
		if state == nil then
			setMinimized(not self.Minimized)
		else
			setMinimized(not state)
		end
	end

	function self:EditOpenButton(cfg)
		cfg = cfg or {}
		if cfg.Enabled ~= nil then
			openEnabled = cfg.Enabled and true or false
			OpenBtn.Visible = openEnabled
		end
		if cfg.Draggable ~= nil then
			openDraggable = cfg.Draggable and true or false
		end
		if cfg.Icon then
			OpenIcon.Image = cfg.Icon
		end
		if cfg.Position then
			OpenBtn.Position = cfg.Position
		end
		if cfg.Size then
			OpenBtn.Size = cfg.Size
		end
	end

	function self:Destroy()
		for _, conn in ipairs(self._connections) do
			pcall(function() conn:Disconnect() end)
		end
		self._connections = {}
		if ScreenGui and ScreenGui.Parent then
			ScreenGui:Destroy()
		end
	end

	reg(CloseBtn.Activated:Connect(function()
		self:Destroy()
	end))

	reg(MinBtn.Activated:Connect(function()
		setMinimized(true)
	end))

	do
		local dragging, moved, dragInput, dragStart, startPos = false, false, nil, nil, nil
		reg(OpenBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				moved = false
				dragStart = input.Position
				startPos = OpenBtn.Position
				local changedConn
				changedConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						if dragging and not moved then
							setMinimized(not self.Minimized)
						end
						dragging = false
						if changedConn then changedConn:Disconnect() end
					end
				end)
			end
		end))
		reg(OpenBtn.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end))
		reg(UserInputService.InputChanged:Connect(function(input)
			if dragging and openDraggable and input == dragInput then
				local delta = input.Position - dragStart
				if not moved and delta.Magnitude >= 10 then
					moved = true
				end
				if moved then
					OpenBtn.Position = UDim2.new(
						startPos.X.Scale, startPos.X.Offset + delta.X,
						startPos.Y.Scale, startPos.Y.Offset + delta.Y
					)
				end
			end
		end))
	end

	do
		local dragging = false
		local dragStart, startPos
		reg(TopBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = Main.Position
				local changedConn
				changedConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if changedConn then changedConn:Disconnect() end
					end
				end)
			end
		end))
		reg(UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				Main.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end))
	end

	if config.ToggleKey then
		reg(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed and input.KeyCode == config.ToggleKey then
				self:Toggle()
			end
		end))
	end

	local Body = create("Frame", {
		Name = "Body",
		Position = UDim2.new(0, 0, 0, 46),
		Size = UDim2.new(1, 0, 1, -46),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = Main,
	})

	local sidebarWExpanded = math.floor(156 * scale)
	local sidebarWCollapsed = 52

	local Sidebar = create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWExpanded, 1, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = Body,
	})
	create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, -1, 0, 0),
		BackgroundColor3 = Theme.Border,
		BackgroundTransparency = Theme.BorderSoft,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = Sidebar,
	})

	local SearchHolder = create("Frame", {
		Size = UDim2.new(1, -16, 0, 30),
		Position = UDim2.new(0, 8, 0, 10),
		BackgroundColor3 = Theme.SurfaceLight,
		ZIndex = 3,
		Parent = Sidebar,
	})
	corner(7, SearchHolder)
	stroke(SearchHolder, Theme.BorderSoft)

	makeIcon(SearchHolder, "search", 13, Theme.TextTertiary, UDim2.new(0, 9, 0.5, 0), Vector2.new(0, 0.5), 4)

	local SearchBox = create("TextBox", {
		PlaceholderText = "Cari tab...",
		Text = "",
		Font = Theme.Font,
		TextSize = 12,
		TextColor3 = Theme.TextPrimary,
		PlaceholderColor3 = Theme.TextTertiary,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, 28, 0, 0),
		Size = UDim2.new(1, -34, 1, 0),
		ClearTextOnFocus = false,
		ZIndex = 3,
		Parent = SearchHolder,
	})

	local CollapseBtn = create("TextButton", {
		Text = "",
		BackgroundColor3 = Theme.SurfaceLight,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 0, 46),
		Size = UDim2.new(1, -16, 0, 26),
		AutoButtonColor = false,
		ZIndex = 3,
		Parent = Sidebar,
	})
	corner(6, CollapseBtn)

	local CollapseIcon = makeIcon(CollapseBtn, "collapse", 14, Theme.TextSecondary, UDim2.new(0, 8, 0.5, 0), Vector2.new(0, 0.5), 4)
	local CollapseLabel = create("TextLabel", {
		Text = "Sidebar",
		Font = Theme.FontMedium,
		TextSize = 11,
		TextColor3 = Theme.TextSecondary,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 28, 0, 0),
		Size = UDim2.new(1, -32, 1, 0),
		ZIndex = 4,
		Parent = CollapseBtn,
	})

	reg(CollapseBtn.MouseEnter:Connect(function()
		tween(CollapseBtn, { BackgroundTransparency = 0 }, 0.12):Play()
		tween(CollapseIcon, { ImageColor3 = Theme.TextPrimary }, 0.12):Play()
		tween(CollapseLabel, { TextColor3 = Theme.TextPrimary }, 0.12):Play()
	end))
	reg(CollapseBtn.MouseLeave:Connect(function()
		tween(CollapseBtn, { BackgroundTransparency = 1 }, 0.12):Play()
		tween(CollapseIcon, { ImageColor3 = Theme.TextSecondary }, 0.12):Play()
		tween(CollapseLabel, { TextColor3 = Theme.TextSecondary }, 0.12):Play()
	end))

	local TabListFrame = create("ScrollingFrame", {
		Name = "TabList",
		Position = UDim2.new(0, 6, 0, 76),
		Size = UDim2.new(1, -12, 1, -84),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingEnabled = true,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.TextTertiary,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 3,
		Parent = Sidebar,
	})
	local TabListLayout = create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = TabListFrame,
	})
	reg(TabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		TabListFrame.CanvasSize = UDim2.fromOffset(0, TabListLayout.AbsoluteContentSize.Y + 24)
	end))

	local Content = create("Frame", {
		Name = "Content",
		Position = UDim2.new(0, sidebarWExpanded, 0, 0),
		Size = UDim2.new(1, -sidebarWExpanded, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 1,
		Parent = Body,
	})

	local bgSource = config.BackgroundImage
	if bgSource == nil then
		bgSource = DEFAULT_BG_URL
	elseif bgSource == false then
		bgSource = ""
	end

	local BgImage = create("ImageLabel", {
		Name = "ContentBackground",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Image = "",
		ImageTransparency = config.BackgroundImageTransparency or 0.42,
		Visible = false,
		ZIndex = 1,
		Parent = Content,
	})
	resolveImageAsset(bgSource, BgImage)

	function self:SetBackgroundImage(source, transparency)
		if transparency ~= nil then
			BgImage.ImageTransparency = transparency
		end
		resolveImageAsset(source, BgImage)
	end

	self.BackgroundImage = BgImage

	self.Sidebar = Sidebar
	self.TabListFrame = TabListFrame
	self.Content = Content
	self.Main = Main
	self.Body = Body
	self.SidebarWExpanded = sidebarWExpanded
	self.SidebarWCollapsed = sidebarWCollapsed

	local function applySidebarState(animate)
		local targetW = self.SidebarCollapsed and sidebarWCollapsed or sidebarWExpanded
		if animate then
			tween(Sidebar, { Size = UDim2.new(0, targetW, 1, 0) }, 0.2):Play()
			tween(Content, {
				Size = UDim2.new(1, -targetW, 1, 0),
				Position = UDim2.new(0, targetW, 0, 0),
			}, 0.2):Play()
		else
			Sidebar.Size = UDim2.new(0, targetW, 1, 0)
			Content.Size = UDim2.new(1, -targetW, 1, 0)
			Content.Position = UDim2.new(0, targetW, 0, 0)
		end

		SearchHolder.Visible = not self.SidebarCollapsed
		if self.SidebarCollapsed then
			CollapseIcon.Image = Icons.expand
			CollapseIcon.AnchorPoint = Vector2.new(0.5, 0.5)
			CollapseIcon.Position = UDim2.fromScale(0.5, 0.5)
			CollapseLabel.Visible = false
			CollapseBtn.Position = UDim2.new(0, 8, 0, 10)
			TabListFrame.Position = UDim2.new(0, 6, 0, 44)
			TabListFrame.Size = UDim2.new(1, -12, 1, -52)
		else
			CollapseIcon.Image = Icons.collapse
			CollapseIcon.AnchorPoint = Vector2.new(0, 0.5)
			CollapseIcon.Position = UDim2.new(0, 8, 0.5, 0)
			CollapseLabel.Visible = true
			CollapseBtn.Position = UDim2.new(0, 8, 0, 46)
			TabListFrame.Position = UDim2.new(0, 6, 0, 78)
			TabListFrame.Size = UDim2.new(1, -12, 1, -86)
		end

		for _, t in ipairs(self.Tabs) do
			if t.Label then
				t.Label.Visible = not self.SidebarCollapsed
			end
			if t.Icon then
				if self.SidebarCollapsed then
					t.Icon.AnchorPoint = Vector2.new(0.5, 0.5)
					t.Icon.Position = UDim2.fromScale(0.5, 0.5)
				else
					t.Icon.AnchorPoint = Vector2.new(0, 0.5)
					t.Icon.Position = UDim2.new(0, 10, 0.5, 0)
				end
			end
		end
	end

	function self:SetSidebarCollapsed(collapsed)
		self.SidebarCollapsed = collapsed and true or false
		applySidebarState(true)
	end

	reg(CollapseBtn.Activated:Connect(function()
		self.SidebarCollapsed = not self.SidebarCollapsed
		applySidebarState(true)
	end))

	reg(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local query = SearchBox.Text:lower()
		for _, t in ipairs(self.Tabs) do
			if t.Button then
				t.Button.Visible = query == "" or t.Name:lower():find(query, 1, true) ~= nil
			end
		end
	end))

	function self:GetTab(name)
		local t = self.Tabs[name]
		return t and t.Elements or nil
	end

	function self:CreateStatsHUD(opts)
		opts = opts or {}
		local savedPos = opts.Position or UDim2.new(0.5, 0, 0, 60)
		if self._statsHUD then
			self._statsHUD.SetVisible(true)
			return self._statsHUD
		end

		local Pill = create("Frame", {
			Name = "NoirStatsHUD",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = savedPos,
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Theme.Surface,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 1,
			Parent = ScreenGui,
		})
		corner(12, Pill)
		stroke(Pill, Theme.BorderStrong, 1)
		padding(Pill, 0, 9, 12, 8, 8)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 9),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Pill,
		})

		local IconWrap = create("Frame", {
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = Theme.SurfaceLight,
			LayoutOrder = 1,
			ZIndex = 26,
			Parent = Pill,
		})
		corner(8, IconWrap)
		stroke(IconWrap, Theme.BorderSoft, 1)
		makeIcon(IconWrap, "activity", 15, Theme.Accent, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 27)

		local TextWrap = create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 2,
			ZIndex = 26,
			Parent = Pill,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 1),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = TextWrap,
		})

		local StatsLbl = create("TextLabel", {
			Text = "— FPS  •  — ms",
			Font = Theme.FontSemibold,
			TextSize = 11,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 14),
			LayoutOrder = 1,
			ZIndex = 26,
			Parent = TextWrap,
		})

		create("TextLabel", {
			Text = opts.Title or "discord.gg/LangClipper",
			Font = Theme.Font,
			TextSize = 10,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 13),
			LayoutOrder = 2,
			ZIndex = 26,
			Parent = TextWrap,
		})

		local AlertLbl = create("TextLabel", {
			Text = opts.AlertText or config.PeerAlertText or "Same script detected in server",
			Font = Theme.FontSemibold,
			TextSize = 10,
			TextColor3 = Theme.Danger,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 13),
			Visible = false,
			LayoutOrder = 3,
			ZIndex = 26,
			Parent = TextWrap,
		})

		local hudConns = {}
		local function regHud(c)
			table.insert(hudConns, c)
			reg(c)
			return c
		end

		do
			local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
			regHud(Pill.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					dragStart = input.Position
					startPos = Pill.Position
					local changedConn
					changedConn = input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							dragging = false
							if changedConn then changedConn:Disconnect() end
						end
					end)
				end
			end))
			regHud(Pill.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch then
					dragInput = input
				end
			end))
			regHud(UserInputService.InputChanged:Connect(function(input)
				if dragging and input == dragInput then
					local delta = input.Position - dragStart
					Pill.Position = UDim2.new(
						startPos.X.Scale, startPos.X.Offset + delta.X,
						startPos.Y.Scale, startPos.Y.Offset + delta.Y
					)
				end
			end))
		end

		local frames = 0
		local lastTick = os.clock()
		regHud(RunService.RenderStepped:Connect(function()
			if not Pill.Visible then return end
			frames = frames + 1
			local now = os.clock()
			local dt = now - lastTick
			if dt >= 0.5 then
				local fps = math.floor(frames / dt + 0.5)
				frames = 0
				lastTick = now
				local msText = "— ms"
				local ok, pingVal = pcall(function()
					return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
				end)
				if ok and type(pingVal) == "number" then
					msText = tostring(math.floor(pingVal + 0.5)) .. " ms"
				end
				StatsLbl.Text = tostring(fps) .. " FPS  •  " .. msText
			end
		end))

		local handle = {
			Frame = Pill,
			SetVisible = function(v)
				Pill.Visible = v and true or false
			end,
			SetPeerDetected = function(detected, customText)
				if customText and AlertLbl.Parent then
					AlertLbl.Text = tostring(customText)
				end
				if AlertLbl.Parent then
					AlertLbl.Visible = detected and true or false
				end
			end,
			Destroy = function()
				for _, c in ipairs(hudConns) do
					pcall(function() c:Disconnect() end)
				end
				hudConns = {}
				if Pill and Pill.Parent then
					Pill:Destroy()
				end
				self._statsHUD = nil
			end,
		}
		self._statsHUD = handle
		return handle
	end

	function self:SetPeerDetected(detected, customText)
		if self._statsHUD and self._statsHUD.SetPeerDetected then
			self._statsHUD.SetPeerDetected(detected, customText)
		end
	end

	function self:Dialog(opts)
		opts = opts or {}
		local existing = Main:FindFirstChild("NoirDialogOverlay")
		if existing then existing:Destroy() end

		local Overlay = create("Frame", {
			Name = "NoirDialogOverlay",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			Active = true,
			ZIndex = 40,
			Parent = Main,
		})

		local Card = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(300, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.Surface,
			BorderSizePixel = 0,
			ZIndex = 41,
			Parent = Overlay,
		})
		corner(12, Card)
		stroke(Card, Theme.BorderStrong, 1)
		padding(Card, 16)
		create("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Card,
		})

		create("TextLabel", {
			Text = opts.Title or "Confirm",
			Font = Theme.FontBold,
			TextSize = 15,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
			LayoutOrder = 1,
			ZIndex = 42,
			Parent = Card,
		})

		create("TextLabel", {
			Text = opts.Desc or "",
			Font = Theme.Font,
			TextSize = 12,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			LayoutOrder = 2,
			ZIndex = 42,
			Parent = Card,
		})

		local BtnRow = create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 32),
			LayoutOrder = 3,
			ZIndex = 42,
			Parent = Card,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = BtnRow,
		})

		local function closeDialog()
			if Overlay and Overlay.Parent then
				tween(Overlay, { BackgroundTransparency = 1 }, 0.14):Play()
				task.delay(0.15, function()
					if Overlay and Overlay.Parent then Overlay:Destroy() end
				end)
			end
		end

		local CancelBtn = create("TextButton", {
			Text = opts.CancelText or "Cancel",
			Font = Theme.FontSemibold,
			TextSize = 12,
			TextColor3 = Theme.TextSecondary,
			BackgroundColor3 = Theme.SurfaceLight,
			Size = UDim2.fromOffset(82, 30),
			AutoButtonColor = false,
			LayoutOrder = 1,
			ZIndex = 43,
			Parent = BtnRow,
		})
		corner(7, CancelBtn)
		stroke(CancelBtn, Theme.BorderSoft)
		CancelBtn.Activated:Connect(function()
			closeDialog()
			if opts.OnCancel then opts.OnCancel() end
		end)

		local ConfirmBtn = create("TextButton", {
			Text = opts.ConfirmText or "Confirm",
			Font = Theme.FontSemibold,
			TextSize = 12,
			TextColor3 = Theme.Background,
			BackgroundColor3 = Theme.Accent,
			Size = UDim2.fromOffset(88, 30),
			AutoButtonColor = false,
			LayoutOrder = 2,
			ZIndex = 43,
			Parent = BtnRow,
		})
		corner(7, ConfirmBtn)
		ConfirmBtn.Activated:Connect(function()
			closeDialog()
			if opts.OnConfirm then opts.OnConfirm() end
		end)

		tween(Overlay, { BackgroundTransparency = 0.45 }, 0.15):Play()
		return { Close = closeDialog }
	end

	local function startPresencePolling(url)
		local httpReq = (type(request) == "function" and request)
			or (type(http_request) == "function" and http_request)
			or (syn and type(syn.request) == "function" and syn.request)
		if not httpReq then return end

		task.spawn(function()
			while ScreenGui and ScreenGui.Parent do
				local ok, res = pcall(function()
					return httpReq({
						Url = url,
						Method = "POST",
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode({
							jobId = tostring(game.JobId),
							placeId = tostring(game.PlaceId),
							userId = tostring(LocalPlayer.UserId),
						}),
					})
				end)
				if ok and res and res.Body then
					local decOk, data = pcall(function()
						return HttpService:JSONDecode(res.Body)
					end)
					if decOk and type(data) == "table" then
						self:SetPeerDetected(data.detected == true)
					end
				end
				task.wait(60)
			end
		end)
	end

	function self:SetStatsHUDVisible(state)
		if state then
			if not self._statsHUD then
				self:CreateStatsHUD()
			else
				self._statsHUD.SetVisible(true)
			end
		elseif self._statsHUD then
			self._statsHUD.SetVisible(false)
		end
	end

	tween(Main, { BackgroundTransparency = 0 }, 0.25):Play()

	if config.StatsHUD ~= false then
		self:CreateStatsHUD()
	end

	local presenceUrl = config.PresenceUrl
	if presenceUrl == nil then
		presenceUrl = DEFAULT_PRESENCE_URL
	end
	if type(presenceUrl) == "string" and presenceUrl ~= "" then
		startPresencePolling(presenceUrl)
	end

	if config.DefaultTabs ~= false then
		local Community = self:CreateTab("Community", "community")
		local Home = self:CreateTab("Home", "home")
		local Settings = self:CreateTab("Settings", "settings")

		Community:AddHeaderCard({
			Title = WindowTitle,
			SubTitle = "Official community & updates — " .. SubTitle,
			Icon = WindowIcon,
		})
		Community:AddLabel("Links")
		Community:AddSocialCard({
			Title = "Discord",
			SubTitle = "Join for updates, scripts & support",
			Icon = "discord",
			Link = config.DiscordUrl or DEFAULT_DISCORD,
			ButtonText = "Copy Invite",
		})
		Community:AddSocialCard({
			Title = "YouTube",
			SubTitle = "Showcases & tutorials (@lang-clipper)",
			Icon = "youtube",
			Link = config.YouTubeUrl or DEFAULT_YOUTUBE,
			ButtonText = "Copy Link",
		})

		Home:AddProfileCard({ ShowGame = true })

		local execName = "Unknown"
		if type(identifyexecutor) == "function" then
			local ok, name = pcall(identifyexecutor)
			if ok and name and tostring(name) ~= "" then
				execName = tostring(name)
			end
		end

		Home:AddLabel("Overview")
		local row1 = Home:AddStatRow({
			{ Title = "PLAYERS", Value = #Players:GetPlayers() .. "/" .. Players.MaxPlayers, Icon = "users" },
			{ Title = "EXECUTOR", Value = execName, Icon = "script" },
		}, 62)
		local row2 = Home:AddStatRow({
			{ Title = "SESSION", Value = "00:00", Icon = "clock" },
			{ Title = "ACCOUNT", Value = tostring(LocalPlayer.AccountAge) .. "d", Icon = "player" },
		}, 62)

		local function updatePlayers()
			row1[1].Set(#Players:GetPlayers() .. "/" .. Players.MaxPlayers)
		end
		reg(Players.PlayerAdded:Connect(updatePlayers))
		reg(Players.PlayerRemoving:Connect(updatePlayers))

		local startedAt = os.clock()
		task.spawn(function()
			while ScreenGui and ScreenGui.Parent do
				task.wait(1)
				if not ScreenGui.Parent then break end
				local elapsed = math.floor(os.clock() - startedAt)
				local hrs = math.floor(elapsed / 3600)
				local mins = math.floor((elapsed % 3600) / 60)
				local secs = elapsed % 60
				if hrs > 0 then
					row2[1].Set(string.format("%02d:%02d:%02d", hrs, mins, secs))
				else
					row2[1].Set(string.format("%02d:%02d", mins, secs))
				end
			end
		end)

		Home:AddLabel("Quick Actions")
		Home:AddActionRow({
			{
				Title = "Rejoin",
				Icon = "refresh",
				Callback = function()
					local ok = pcall(function()
						TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					end)
					if not ok then
						self:Notify("Rejoin", "Failed to rejoin server.", 3)
					end
				end,
			},
			{
				Title = "Server Hop",
				Icon = "server",
				Callback = function()
					self:Notify("Server Hop", "Searching for an open server...", 2.5)
					task.spawn(function()
						local hopped = false
						local ok, err = pcall(function()
							local url = "https://games.roblox.com/v1/games/"
								.. tostring(game.PlaceId)
								.. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
							local raw = game:HttpGet(url)
							local decoded = HttpService:JSONDecode(raw)
							local list = {}
							for _, srv in ipairs(decoded.data or {}) do
								if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
									table.insert(list, srv.id)
								end
							end
							if #list > 0 then
								local pick = list[math.random(1, #list)]
								hopped = true
								TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, LocalPlayer)
							end
						end)
						if not hopped then
							local fbOk = pcall(TeleportService.Teleport, TeleportService, game.PlaceId, LocalPlayer)
							if not fbOk and not ok then
								self:Notify("Server Hop", "Error: " .. tostring(err), 3)
							end
						end
					end)
				end,
			},
		})

		Settings:AddLabel("Interface")
		Settings:AddSettingToggle({
			Title = "Show Stats HUD",
			Desc = "Display FPS, ping & discord watermark",
			Icon = "activity",
			Default = config.StatsHUD ~= false,
			Flag = "ShowStatsHUD",
			Callback = function(state)
				self:SetStatsHUDVisible(state)
			end,
		})
		Settings:AddSettingToggle({
			Title = "Lock Floating Button",
			Desc = "Prevent accidentally dragging the open button",
			Icon = "lock",
			Default = false,
			Flag = "LockFloatingBtn",
			Callback = function(state)
				self:EditOpenButton({ Draggable = not state })
			end,
		})

		Settings:AddLabel("Utilities")
		local antiAfkConn
		Settings:AddSettingToggle({
			Title = "Anti-AFK",
			Desc = "Prevent 20-minute idle disconnect",
			Icon = "shield",
			Default = false,
			Flag = "AntiAFK",
			Callback = function(state)
				if state then
					if antiAfkConn then antiAfkConn:Disconnect() end
					antiAfkConn = LocalPlayer.Idled:Connect(function()
						pcall(function()
							VirtualUser:CaptureController()
							VirtualUser:ClickButton2(Vector2.new())
						end)
					end)
					reg(antiAfkConn)
				elseif antiAfkConn then
					antiAfkConn:Disconnect()
					antiAfkConn = nil
				end
			end,
		})

		local boostActive = false
		local boostConn
		local savedLighting = {}
		local savedTerrain = {}
		local savedQuality
		local savedEffects = {}
		local savedParts = {}

		local function stripInstance(inst)
			if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
				or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then
				if savedEffects[inst] == nil then
					savedEffects[inst] = inst.Enabled
				end
				inst.Enabled = false
			elseif inst:IsA("PostEffect") then
				if savedEffects[inst] == nil then
					savedEffects[inst] = inst.Enabled
				end
				inst.Enabled = false
			elseif inst:IsA("BasePart") then
				if savedParts[inst] == nil then
					savedParts[inst] = {
						Material = inst.Material,
						Reflectance = inst.Reflectance,
						CastShadow = inst.CastShadow,
					}
				end
				inst.Material = Enum.Material.SmoothPlastic
				inst.Reflectance = 0
				inst.CastShadow = false
			end
		end

		local function setFpsBoost(enabled)
			boostActive = enabled and true or false
			if boostActive then
				savedLighting = {
					GlobalShadows = Lighting.GlobalShadows,
					FogEnd = Lighting.FogEnd,
					Brightness = Lighting.Brightness,
					EnvDiffuse = Lighting.EnvironmentDiffuseScale,
					EnvSpec = Lighting.EnvironmentSpecularScale,
				}
				pcall(function()
					Lighting.GlobalShadows = false
					Lighting.FogEnd = 9e9
					Lighting.EnvironmentDiffuseScale = 0
					Lighting.EnvironmentSpecularScale = 0
				end)
				pcall(function()
					savedQuality = settings().Rendering.QualityLevel
					settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				end)
				local terrain = workspace:FindFirstChildOfClass("Terrain")
				if terrain then
					savedTerrain = {
						WaveSize = terrain.WaterWaveSize,
						WaveSpeed = terrain.WaterWaveSpeed,
						Reflectance = terrain.WaterReflectance,
						Transparency = terrain.WaterTransparency,
					}
					pcall(function()
						terrain.WaterWaveSize = 0
						terrain.WaterWaveSpeed = 0
						terrain.WaterReflectance = 0
						terrain.WaterTransparency = 0
					end)
				end
				task.spawn(function()
					for _, inst in ipairs(Lighting:GetChildren()) do
						if not boostActive then return end
						stripInstance(inst)
					end
					local count = 0
					for _, inst in ipairs(workspace:GetDescendants()) do
						if not boostActive then return end
						stripInstance(inst)
						count = count + 1
						if count % 400 == 0 then
							task.wait()
						end
					end
				end)
				if boostConn then boostConn:Disconnect() end
				boostConn = workspace.DescendantAdded:Connect(function(inst)
					if boostActive then
						stripInstance(inst)
					end
				end)
				reg(boostConn)
			else
				if boostConn then
					boostConn:Disconnect()
					boostConn = nil
				end
				if savedLighting.GlobalShadows ~= nil then
					pcall(function()
						Lighting.GlobalShadows = savedLighting.GlobalShadows
						Lighting.FogEnd = savedLighting.FogEnd
						Lighting.Brightness = savedLighting.Brightness
						Lighting.EnvironmentDiffuseScale = savedLighting.EnvDiffuse
						Lighting.EnvironmentSpecularScale = savedLighting.EnvSpec
					end)
				end
				if savedQuality ~= nil then
					pcall(function()
						settings().Rendering.QualityLevel = savedQuality
					end)
				end
				local terrain = workspace:FindFirstChildOfClass("Terrain")
				if terrain and savedTerrain.WaveSize ~= nil then
					pcall(function()
						terrain.WaterWaveSize = savedTerrain.WaveSize
						terrain.WaterWaveSpeed = savedTerrain.WaveSpeed
						terrain.WaterReflectance = savedTerrain.Reflectance
						terrain.WaterTransparency = savedTerrain.Transparency
					end)
				end
				for inst, prev in pairs(savedEffects) do
					if inst and inst.Parent then
						pcall(function() inst.Enabled = prev end)
					end
				end
				for inst, prev in pairs(savedParts) do
					if inst and inst.Parent then
						pcall(function()
							inst.Material = prev.Material
							inst.Reflectance = prev.Reflectance
							inst.CastShadow = prev.CastShadow
						end)
					end
				end
				savedEffects = {}
				savedParts = {}
			end
		end

		Settings:AddSettingToggle({
			Title = "FPS Boost",
			Desc = "Strip shadows, water waves, particles & post-FX",
			Icon = "cpu",
			Default = false,
			Flag = "FPSBoost",
			Callback = function(state)
				setFpsBoost(state)
			end,
		})
	end

	return self
end

function NoirUI:CreateTab(name, iconKey)
	local Window = self
	if Window.Tabs[name] then
		return Window.Tabs[name].Elements
	end

	local lowerName = tostring(name):lower()
	local tabOrder = 10 + #self.Tabs
	if lowerName == "community" then
		tabOrder = 1
	elseif lowerName == "home" then
		tabOrder = 2
	elseif lowerName == "settings" then
		tabOrder = 9999
	end

	local TabButton = create("TextButton", {
		Name = name .. "_TabBtn",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Theme.SurfaceLight,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = tabOrder,
		ZIndex = 3,
		Parent = self.TabListFrame,
	})
	corner(7, TabButton)

	local IconLabel = makeIcon(
		TabButton,
		iconKey or "misc",
		15,
		Theme.TextSecondary,
		self.SidebarCollapsed and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 10, 0.5, 0),
		self.SidebarCollapsed and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
		4
	)

	local TabLabel = create("TextLabel", {
		Text = name,
		Font = Theme.FontMedium,
		TextSize = 12,
		TextColor3 = Theme.TextSecondary,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 34, 0, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Visible = not self.SidebarCollapsed,
		ZIndex = 4,
		Parent = TabButton,
	})

	local ActiveIndicator = create("Frame", {
		Size = UDim2.new(0, 2, 0, 0),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = TabButton,
	})
	corner(1, ActiveIndicator)

	local Page = create("ScrollingFrame", {
		Name = name .. "_Page",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.TextTertiary,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 2,
		Parent = self.Content,
	})
	padding(Page, 16, 16, 16, 16, 28)
	local PageLayout = create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = Page,
	})
	table.insert(Window._connections, PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		Page.CanvasSize = UDim2.fromOffset(0, PageLayout.AbsoluteContentSize.Y + 48)
	end))

	local tabObj = {
		Name = name,
		Button = TabButton,
		Label = TabLabel,
		Icon = IconLabel,
		Page = Page,
		Indicator = ActiveIndicator,
	}

	local function selectTab()
		for _, t in ipairs(self.Tabs) do
			t.Page.Visible = false
			tween(t.Button, { BackgroundTransparency = 1 }, 0.15):Play()
			tween(t.Label, { TextColor3 = Theme.TextSecondary }, 0.15):Play()
			tween(t.Icon, { ImageColor3 = Theme.TextSecondary }, 0.15):Play()
			tween(t.Indicator, { Size = UDim2.new(0, 2, 0, 0) }, 0.15):Play()
		end
		Page.Visible = true
		tween(TabButton, { BackgroundTransparency = 0 }, 0.15):Play()
		tween(TabLabel, { TextColor3 = Theme.TextPrimary }, 0.15):Play()
		tween(IconLabel, { ImageColor3 = Theme.TextPrimary }, 0.15):Play()
		tween(ActiveIndicator, { Size = UDim2.new(0, 2, 0, 18) }, 0.15):Play()
		self.CurrentTab = name
	end

	TabButton.MouseEnter:Connect(function()
		if self.CurrentTab ~= name then
			tween(TabButton, { BackgroundTransparency = 0.5 }, 0.12):Play()
		end
	end)
	TabButton.MouseLeave:Connect(function()
		if self.CurrentTab ~= name then
			tween(TabButton, { BackgroundTransparency = 1 }, 0.12):Play()
		end
	end)
	TabButton.Activated:Connect(selectTab)

	table.insert(self.Tabs, tabObj)
	self.Tabs[name] = tabObj
	if #self.Tabs == 1 then selectTab() end

	local Elements = {}

	function Elements:AddHeaderCard(opts)
		opts = opts or {}
		local Card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 64),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Parent = Page,
		})
		corner(10, Card)
		stroke(Card, Theme.BorderStrong)

		local Logo = create("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.fromOffset(38, 38),
			Image = opts.Icon or DEFAULT_LOGO,
			ScaleType = Enum.ScaleType.Fit,
			Parent = Card,
		})
		corner(8, Logo)

		create("TextLabel", {
			Text = opts.Title or "NoirUI",
			Font = Theme.FontBold,
			TextSize = 15,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 64, 0, 14),
			Size = UDim2.new(1, -78, 0, 18),
			Parent = Card,
		})

		create("TextLabel", {
			Text = opts.SubTitle or "",
			Font = Theme.Font,
			TextSize = 12,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 64, 0, 34),
			Size = UDim2.new(1, -78, 0, 16),
			Parent = Card,
		})

		return Card
	end

	function Elements:AddSocialCard(opts)
		opts = opts or {}
		local title = opts.Title or "Link"
		local subtitle = opts.SubTitle or ""
		local link = opts.Link or ""
		local btnText = opts.ButtonText or "Copy"

		local Card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 62),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Parent = Page,
		})
		corner(10, Card)
		stroke(Card, Theme.BorderSoft)

		local IconBox = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = Theme.SurfaceHover,
			Parent = Card,
		})
		corner(8, IconBox)
		stroke(IconBox, Theme.BorderSoft)
		makeIcon(IconBox, opts.Icon or "link", 18, Theme.TextPrimary, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 3)

		create("TextLabel", {
			Text = title,
			Font = Theme.FontSemibold,
			TextSize = 13,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 60, 0, 13),
			Size = UDim2.new(1, -172, 0, 18),
			Parent = Card,
		})

		create("TextLabel", {
			Text = subtitle,
			Font = Theme.Font,
			TextSize = 11,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 60, 0, 32),
			Size = UDim2.new(1, -172, 0, 16),
			Parent = Card,
		})

		local ActionBtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(96, 30),
			BackgroundColor3 = Theme.Accent,
			Text = "",
			AutoButtonColor = false,
			Parent = Card,
		})
		corner(7, ActionBtn)

		local BtnIcon = makeIcon(ActionBtn, "copy", 13, Theme.Background, UDim2.new(0, 10, 0.5, 0), Vector2.new(0, 0.5), 3)
		local BtnLbl = create("TextLabel", {
			Text = btnText,
			Font = Theme.FontSemibold,
			TextSize = 11,
			TextColor3 = Theme.Background,
			TextXAlignment = Enum.TextXAlignment.Center,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 22, 0, 0),
			Size = UDim2.new(1, -26, 1, 0),
			ZIndex = 3,
			Parent = ActionBtn,
		})

		ActionBtn.MouseEnter:Connect(function()
			tween(ActionBtn, { BackgroundColor3 = Theme.AccentMuted }, 0.12):Play()
		end)
		ActionBtn.MouseLeave:Connect(function()
			tween(ActionBtn, { BackgroundColor3 = Theme.Accent }, 0.12):Play()
		end)
		ActionBtn.Activated:Connect(function()
			local copied = copyToClipboard(link)
			if copied then
				BtnLbl.Text = "Copied"
				BtnIcon.Image = Icons.check
				Window:Notify("Clipboard", title .. " link copied.", 2.5)
				task.delay(1.2, function()
					if BtnLbl.Parent then
						BtnLbl.Text = btnText
						BtnIcon.Image = Icons.copy
					end
				end)
			else
				Window:Notify("Clipboard", "Executor does not support clipboard.", 3)
			end
		end)

		return Card
	end

	function Elements:AddProfileCard(opts)
		opts = opts or {}
		local showGame = opts.ShowGame == true
		local Card = create("Frame", {
			Size = UDim2.new(1, 0, 0, showGame and 106 or 72),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Parent = Page,
		})
		corner(10, Card)
		stroke(Card, Theme.BorderStrong)

		local Top = create("Frame", {
			Size = UDim2.new(1, 0, 0, 72),
			BackgroundTransparency = 1,
			Parent = Card,
		})

		local Avatar = create("ImageLabel", {
			BackgroundColor3 = Theme.SurfaceHover,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.fromOffset(48, 48),
			ScaleType = Enum.ScaleType.Crop,
			Parent = Top,
		})
		corner(12, Avatar)
		stroke(Avatar, Theme.BorderSoft)

		task.spawn(function()
			local ok, thumb = pcall(function()
				return Players:GetUserThumbnailAsync(
					LocalPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if ok and thumb and Avatar.Parent then
				Avatar.Image = thumb
			end
		end)

		create("TextLabel", {
			Text = LocalPlayer.DisplayName,
			Font = Theme.FontBold,
			TextSize = 15,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 74, 0, 16),
			Size = UDim2.new(1, -158, 0, 20),
			Parent = Top,
		})

		create("TextLabel", {
			Text = "@" .. LocalPlayer.Name,
			Font = Theme.Font,
			TextSize = 12,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 74, 0, 38),
			Size = UDim2.new(1, -158, 0, 16),
			Parent = Top,
		})

		local Badge = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(66, 24),
			BackgroundColor3 = Theme.SurfaceHover,
			Parent = Top,
		})
		corner(6, Badge)
		stroke(Badge, Theme.BorderSoft)

		local Dot = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = Theme.Success,
			Parent = Badge,
		})
		corner(3, Dot)

		create("TextLabel", {
			Text = "Active",
			Font = Theme.FontSemibold,
			TextSize = 11,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 22, 0, 0),
			Size = UDim2.new(1, -26, 1, 0),
			Parent = Badge,
		})

		if showGame then
			create("Frame", {
				Position = UDim2.new(0, 14, 0, 72),
				Size = UDim2.new(1, -28, 0, 1),
				BackgroundColor3 = Theme.Border,
				BackgroundTransparency = Theme.BorderSoft,
				BorderSizePixel = 0,
				Parent = Card,
			})

			local Footer = create("Frame", {
				Position = UDim2.new(0, 0, 0, 72),
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				Parent = Card,
			})
			makeIcon(Footer, "world", 13, Theme.TextTertiary, UDim2.new(0, 14, 0.5, 0), Vector2.new(0, 0.5), 3)

			local GameLbl = create("TextLabel", {
				Text = "Place " .. tostring(game.PlaceId),
				Font = Theme.FontMedium,
				TextSize = 11,
				TextColor3 = Theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 34, 0, 0),
				Size = UDim2.new(1, -48, 1, 0),
				Parent = Footer,
			})

			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(game.PlaceId)
				end)
				if ok and info and info.Name and GameLbl.Parent then
					GameLbl.Text = info.Name
				end
			end)
		end

		return Card
	end

	function Elements:AddStatRow(tiles, height)
		tiles = tiles or {}
		local count = math.max(#tiles, 1)
		local Row = create("Frame", {
			Size = UDim2.new(1, 0, 0, height or 68),
			BackgroundTransparency = 1,
			Parent = Page,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Row,
		})

		local handles = {}
		local gapTotal = (count - 1) * 8
		for i, info in ipairs(tiles) do
			local Tile = create("Frame", {
				Size = UDim2.new(1 / count, -gapTotal / count, 1, 0),
				BackgroundColor3 = Theme.SurfaceLight,
				BackgroundTransparency = CARD_TRANSPARENCY,
				LayoutOrder = i,
				Parent = Row,
			})
			corner(10, Tile)
			stroke(Tile, Theme.BorderSoft)

			makeIcon(Tile, info.Icon or "activity", 13, Theme.TextTertiary, UDim2.new(0, 12, 0, 18), Vector2.new(0, 0.5), 3)

			create("TextLabel", {
				Text = info.Title or "",
				Font = Theme.FontSemibold,
				TextSize = 10,
				TextColor3 = Theme.TextTertiary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 30, 0, 10),
				Size = UDim2.new(1, -38, 0, 16),
				Parent = Tile,
			})

			local ValLabel = create("TextLabel", {
				Text = info.Value or "—",
				Font = Theme.FontBold,
				TextSize = 16,
				TextColor3 = Theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 32),
				Size = UDim2.new(1, -24, 0, 22),
				Parent = Tile,
			})

			handles[i] = {
				Set = function(v)
					if ValLabel.Parent then
						ValLabel.Text = tostring(v)
					end
				end,
			}
		end

		return handles
	end

	function Elements:AddActionRow(actions)
		actions = actions or {}
		local count = math.max(#actions, 1)
		local Row = create("Frame", {
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			Parent = Page,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Row,
		})

		local gapTotal = (count - 1) * 8
		for i, info in ipairs(actions) do
			local Btn = create("TextButton", {
				Size = UDim2.new(1 / count, -gapTotal / count, 1, 0),
				BackgroundColor3 = Theme.SurfaceLight,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = Row,
			})
			corner(8, Btn)
			stroke(Btn, Theme.BorderSoft)

			local Holder = create("Frame", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -16, 1, 0),
				Parent = Btn,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				Parent = Holder,
			})
			local Ic = makeIcon(Holder, info.Icon or "refresh", 14, Theme.TextPrimary, UDim2.new(0, 0, 0, 0), Vector2.new(0, 0), 3)
			Ic.LayoutOrder = 1
			create("TextLabel", {
				Text = info.Title or "Action",
				Font = Theme.FontSemibold,
				TextSize = 12,
				TextColor3 = Theme.TextPrimary,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				LayoutOrder = 2,
				Parent = Holder,
			})

			Btn.MouseEnter:Connect(function()
				tween(Btn, { BackgroundColor3 = Theme.SurfaceHover }, 0.12):Play()
			end)
			Btn.MouseLeave:Connect(function()
				tween(Btn, { BackgroundColor3 = Theme.SurfaceLight }, 0.12):Play()
			end)
			Btn.Activated:Connect(function()
				if info.Callback then
					info.Callback()
				end
			end)
		end

		return Row
	end

	function Elements:AddLabel(text)
		return create("TextLabel", {
			Text = text:upper(),
			Font = Theme.FontSemibold,
			TextSize = 11,
			TextColor3 = Theme.TextTertiary,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 16),
			Parent = Page,
		})
	end

	function Elements:AddButton(text, callback)
		local opts = type(text) == "table" and text or { Title = text, Callback = callback }
		local cb = opts.Callback or function() end
		local hasDesc = opts.Desc and opts.Desc ~= ""
		local hasIcon = opts.Icon ~= nil

		local Btn = create("TextButton", {
			Text = "",
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Size = UDim2.new(1, 0, 0, 56),
			AutoButtonColor = false,
			Parent = Page,
		})
		corner(10, Btn)
		stroke(Btn, Theme.BorderSoft)

		local textX = 14
		if hasIcon then
			local IconBox = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(30, 30),
				BackgroundColor3 = Theme.SurfaceHover,
				Parent = Btn,
			})
			corner(8, IconBox)
			stroke(IconBox, Theme.BorderSoft)
			makeIcon(IconBox, opts.Icon, 15, Theme.TextPrimary, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 3)
			textX = 52
		end

		if hasDesc then
			create("TextLabel", {
				Text = opts.Title or "Button",
				Font = Theme.FontSemibold,
				TextSize = 13,
				TextColor3 = Theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, textX, 0, 11),
				Size = UDim2.new(1, -(textX + 36), 0, 17),
				Parent = Btn,
			})
			create("TextLabel", {
				Text = opts.Desc,
				Font = Theme.Font,
				TextSize = 11,
				TextColor3 = Theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, textX, 0, 29),
				Size = UDim2.new(1, -(textX + 36), 0, 15),
				Parent = Btn,
			})
		else
			create("TextLabel", {
				Text = opts.Title or "Button",
				Font = Theme.FontSemibold,
				TextSize = 13,
				TextColor3 = Theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, textX, 0, 0),
				Size = UDim2.new(1, -(textX + 36), 1, 0),
				Parent = Btn,
			})
		end

		makeIcon(Btn, "expand", 13, Theme.TextTertiary, UDim2.new(1, -14, 0.5, 0), Vector2.new(1, 0.5), 3)

		Btn.MouseEnter:Connect(function() tween(Btn, { BackgroundColor3 = Theme.SurfaceHover }, 0.12):Play() end)
		Btn.MouseLeave:Connect(function() tween(Btn, { BackgroundColor3 = Theme.SurfaceLight }, 0.12):Play() end)
		Btn.Activated:Connect(function()
			tween(Btn, { BackgroundColor3 = Theme.SurfaceHover, BackgroundTransparency = 0.05 }, 0.08):Play()
			task.delay(0.1, function()
				if Btn.Parent then
					tween(Btn, { BackgroundColor3 = Theme.SurfaceLight, BackgroundTransparency = CARD_TRANSPARENCY }, 0.15):Play()
				end
			end)
			cb()
		end)
		return Btn
	end

	function Elements:AddSettingToggle(opts)
		opts = opts or {}
		local default = opts.Default or false
		local callback = opts.Callback or function() end
		local flag = opts.Flag

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		local IconBox = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = Theme.SurfaceHover,
			Parent = Holder,
		})
		corner(8, IconBox)
		stroke(IconBox, Theme.BorderSoft)
		local Ic = makeIcon(IconBox, opts.Icon or "settings", 16, default and Theme.TextPrimary or Theme.TextSecondary, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 3)

		create("TextLabel", {
			Text = opts.Title or "Setting",
			Font = Theme.FontSemibold,
			TextSize = 13,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 54, 0, 11),
			Size = UDim2.new(1, -114, 0, 17),
			Parent = Holder,
		})

		create("TextLabel", {
			Text = opts.Desc or "",
			Font = Theme.Font,
			TextSize = 11,
			TextColor3 = Theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 54, 0, 29),
			Size = UDim2.new(1, -114, 0, 15),
			Parent = Holder,
		})

		local SwitchBg = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(38, 20),
			BackgroundColor3 = default and Theme.Accent or Theme.Track,
			Parent = Holder,
		})
		corner(10, SwitchBg)

		local Knob = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = default and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = default and Theme.Background or Color3.fromRGB(140, 140, 146),
			Parent = SwitchBg,
		})
		corner(8, Knob)

		local state = default
		local ClickDetector = create("TextButton", {
			Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = Holder,
		})

		local function setState(newState)
			state = newState and true or false
			if flag then NoirUI.Flags[flag] = state end
			tween(SwitchBg, { BackgroundColor3 = state and Theme.Accent or Theme.Track }, 0.15):Play()
			tween(Knob, {
				Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				BackgroundColor3 = state and Theme.Background or Color3.fromRGB(140, 140, 146),
			}, 0.15):Play()
			tween(Ic, { ImageColor3 = state and Theme.TextPrimary or Theme.TextSecondary }, 0.15):Play()
			callback(state)
		end

		ClickDetector.Activated:Connect(function() setState(not state) end)
		if flag then NoirUI.Flags[flag] = state end
		return { Set = setState, Get = function() return state end }
	end

	function Elements:AddToggle(text, default, callback, flag)
		default = default or false
		callback = callback or function() end

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		create("TextLabel", {
			Text = text,
			Font = Theme.FontSemibold,
			TextSize = 13,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 0),
			Size = UDim2.new(1, -66, 1, 0),
			Parent = Holder,
		})

		local SwitchBg = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(38, 20),
			BackgroundColor3 = default and Theme.Accent or Theme.Track,
			Parent = Holder,
		})
		corner(10, SwitchBg)

		local Knob = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = default and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = default and Theme.Background or Color3.fromRGB(140, 140, 146),
			Parent = SwitchBg,
		})
		corner(8, Knob)

		local state = default
		local ClickDetector = create("TextButton", {
			Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = Holder,
		})

		local function setState(newState)
			state = newState
			if flag then NoirUI.Flags[flag] = state end
			tween(SwitchBg, { BackgroundColor3 = state and Theme.Accent or Theme.Track }, 0.15):Play()
			tween(Knob, {
				Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				BackgroundColor3 = state and Theme.Background or Color3.fromRGB(140, 140, 146),
			}, 0.15):Play()
			callback(state)
		end

		ClickDetector.Activated:Connect(function() setState(not state) end)
		if flag then NoirUI.Flags[flag] = state end
		return { Set = setState, Get = function() return state end }
	end

	function Elements:AddSlider(text, min, max, default, callback, flag)
		min = min or 0
		max = max or 100
		default = default or min
		callback = callback or function() end

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		create("TextLabel", {
			Text = text, Font = Theme.FontSemibold, TextSize = 13, TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -76, 0, 17), Parent = Holder,
		})

		local ValueBadge = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 9),
			Size = UDim2.fromOffset(44, 20),
			BackgroundColor3 = Theme.SurfaceHover,
			Parent = Holder,
		})
		corner(6, ValueBadge)
		stroke(ValueBadge, Theme.BorderSoft)

		local ValueLabel = create("TextLabel", {
			Text = tostring(default), Font = Theme.FontSemibold, TextSize = 11, TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1), Parent = ValueBadge,
		})

		local Track = create("Frame", {
			Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 4),
			BackgroundColor3 = Theme.Track, Parent = Holder,
		})
		corner(2, Track)
		local Fill = create("Frame", {
			Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
			BackgroundColor3 = Theme.Accent, Parent = Track,
		})
		corner(2, Fill)
		local Dot = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = Theme.Accent,
			Parent = Track,
		})
		corner(5, Dot)

		local dragging = false
		local function updateFromX(xPos)
			local relative = math.clamp((xPos - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
			local value = math.floor(min + (max - min) * relative)
			Fill.Size = UDim2.new(relative, 0, 1, 0)
			Dot.Position = UDim2.new(relative, 0, 0.5, 0)
			ValueLabel.Text = tostring(value)
			if flag then NoirUI.Flags[flag] = value end
			callback(value)
		end

		Track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				updateFromX(input.Position.X)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)

		if flag then NoirUI.Flags[flag] = default end
		return {
			Set = function(v)
				local relative = math.clamp((v - min) / (max - min), 0, 1)
				Fill.Size = UDim2.new(relative, 0, 1, 0)
				Dot.Position = UDim2.new(relative, 0, 0.5, 0)
				ValueLabel.Text = tostring(v)
			end,
		}
	end

	local function renderCardHeader(parent, title, desc, iconKey, rightReserve, topHeight)
		topHeight = topHeight or 56
		rightReserve = rightReserve or 114
		local hasDesc = desc and desc ~= ""
		local textX = 14
		if iconKey then
			local IconBox = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0, topHeight / 2),
				Size = UDim2.fromOffset(32, 32),
				BackgroundColor3 = Theme.SurfaceHover,
				Parent = parent,
			})
			corner(8, IconBox)
			stroke(IconBox, Theme.BorderSoft)
			makeIcon(IconBox, iconKey, 16, Theme.TextPrimary, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 3)
			textX = 54
		end
		if hasDesc then
			create("TextLabel", {
				Text = title or "",
				Font = Theme.FontSemibold,
				TextSize = 13,
				TextColor3 = Theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, textX, 0, 11),
				Size = UDim2.new(1, -(textX + rightReserve), 0, 17),
				Parent = parent,
			})
			create("TextLabel", {
				Text = desc,
				Font = Theme.Font,
				TextSize = 11,
				TextColor3 = Theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, textX, 0, 29),
				Size = UDim2.new(1, -(textX + rightReserve), 0, 15),
				Parent = parent,
			})
		else
			create("TextLabel", {
				Text = title or "",
				Font = Theme.FontSemibold,
				TextSize = 13,
				TextColor3 = Theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, textX, 0, 0),
				Size = UDim2.new(1, -(textX + rightReserve), 0, topHeight),
				Parent = parent,
			})
		end
	end

	function Elements:AddDropdown(text, options, default, callback, flag)
		local opts = type(text) == "table" and text or {
			Title = text, Options = options, Default = default, Callback = callback, Flag = flag,
		}
		local title = opts.Title or "Dropdown"
		local list = opts.Options or {}
		local selected = opts.Default or list[1] or "None"
		local cb = opts.Callback or function() end
		local fl = opts.Flag

		local optH = 32
		local gap = 4
		local expandedH = 56 + 1 + 8 + (#list * optH) + (math.max(#list - 1, 0) * gap) + 10

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			ClipsDescendants = true,
			Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		renderCardHeader(Holder, title, opts.Desc, opts.Icon, 138, 56)

		local SelectBox = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0, 28),
			Size = UDim2.fromOffset(118, 30),
			BackgroundColor3 = Theme.SurfaceHover,
			Parent = Holder,
		})
		corner(7, SelectBox)
		stroke(SelectBox, Theme.BorderSoft)

		local SelectedLabel = create("TextLabel", {
			Text = tostring(selected),
			Font = Theme.FontMedium,
			TextSize = 11,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Parent = SelectBox,
		})
		local Chevron = makeIcon(SelectBox, "down", 13, Theme.TextSecondary, UDim2.new(1, -8, 0.5, 0), Vector2.new(1, 0.5), 4)

		local OpenBtn = create("TextButton", {
			Text = "",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 56),
			Parent = Holder,
		})

		create("Frame", {
			Position = UDim2.new(0, 12, 0, 56),
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundColor3 = Theme.Border,
			BackgroundTransparency = Theme.BorderSoft,
			BorderSizePixel = 0,
			Parent = Holder,
		})

		local ListHolder = create("Frame", {
			Position = UDim2.new(0, 12, 0, 65),
			Size = UDim2.new(1, -24, 0, math.max(expandedH - 75, 0)),
			BackgroundTransparency = 1,
			Parent = Holder,
		})
		create("UIListLayout", {
			Padding = UDim.new(0, gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = ListHolder,
		})

		local open = false
		local function setOpen(state)
			open = state and true or false
			tween(Holder, { Size = UDim2.new(1, 0, 0, open and expandedH or 56) }, 0.2):Play()
			tween(Chevron, { Rotation = open and 180 or 0 }, 0.2):Play()
		end
		OpenBtn.Activated:Connect(function() setOpen(not open) end)

		local optItems = {}
		local function refreshChecks()
			for val, pair in pairs(optItems) do
				local isSel = (val == selected)
				pair.Bg.BackgroundTransparency = isSel and 0 or 1
				pair.Lbl.TextColor3 = isSel and Theme.TextPrimary or Theme.TextSecondary
				pair.Check.Visible = isSel
			end
		end

		for i, opt in ipairs(list) do
			local OptBtn = create("TextButton", {
				Text = "",
				BackgroundColor3 = Theme.SurfaceHover,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, optH),
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = ListHolder,
			})
			corner(7, OptBtn)
			local OptLbl = create("TextLabel", {
				Text = tostring(opt),
				Font = Theme.FontMedium,
				TextSize = 12,
				TextColor3 = Theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -34, 1, 0),
				Parent = OptBtn,
			})
			local OptCheck = makeIcon(OptBtn, "check", 13, Theme.TextPrimary, UDim2.new(1, -10, 0.5, 0), Vector2.new(1, 0.5), 4)
			OptCheck.Visible = false
			optItems[opt] = { Bg = OptBtn, Lbl = OptLbl, Check = OptCheck }

			OptBtn.MouseEnter:Connect(function()
				if opt ~= selected then tween(OptBtn, { BackgroundTransparency = 0.5 }, 0.1):Play() end
			end)
			OptBtn.MouseLeave:Connect(function()
				if opt ~= selected then tween(OptBtn, { BackgroundTransparency = 1 }, 0.1):Play() end
			end)
			OptBtn.Activated:Connect(function()
				selected = opt
				SelectedLabel.Text = tostring(opt)
				refreshChecks()
				setOpen(false)
				if fl then NoirUI.Flags[fl] = opt end
				cb(opt)
			end)
		end

		refreshChecks()
		if fl then NoirUI.Flags[fl] = selected end
		return {
			Set = function(v)
				selected = v
				SelectedLabel.Text = tostring(v)
				refreshChecks()
			end,
			Get = function() return selected end,
		}
	end

	function Elements:AddMultiDropdown(text, options, defaultList, callback, flag)
		local opts = type(text) == "table" and text or {
			Title = text, Options = options, Default = defaultList, Callback = callback, Flag = flag,
		}
		local title = opts.Title or "Multi Dropdown"
		local list = opts.Options or {}
		local cb = opts.Callback or function() end
		local fl = opts.Flag

		local selectedMap = {}
		for _, v in ipairs(opts.Default or {}) do
			selectedMap[v] = true
		end

		local function getSelectedList()
			local out = {}
			for _, v in ipairs(list) do
				if selectedMap[v] then table.insert(out, v) end
			end
			return out
		end

		local function formatSummary()
			local sel = getSelectedList()
			if #sel == 0 then return "None"
			elseif #sel == 1 then return tostring(sel[1])
			else return tostring(#sel) .. " selected" end
		end

		local optH = 32
		local gap = 4
		local expandedH = 56 + 1 + 8 + (#list * optH) + (math.max(#list - 1, 0) * gap) + 10

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = Theme.SurfaceLight,
			BackgroundTransparency = CARD_TRANSPARENCY,
			ClipsDescendants = true,
			Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		renderCardHeader(Holder, title, opts.Desc, opts.Icon, 138, 56)

		local SelectBox = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0, 28),
			Size = UDim2.fromOffset(118, 30),
			BackgroundColor3 = Theme.SurfaceHover,
			Parent = Holder,
		})
		corner(7, SelectBox)
		stroke(SelectBox, Theme.BorderSoft)

		local SelectedLabel = create("TextLabel", {
			Text = formatSummary(),
			Font = Theme.FontMedium,
			TextSize = 11,
			TextColor3 = Theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Parent = SelectBox,
		})
		local Chevron = makeIcon(SelectBox, "down", 13, Theme.TextSecondary, UDim2.new(1, -8, 0.5, 0), Vector2.new(1, 0.5), 4)

		local OpenBtn = create("TextButton", {
			Text = "",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 56),
			Parent = Holder,
		})

		create("Frame", {
			Position = UDim2.new(0, 12, 0, 56),
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundColor3 = Theme.Border,
			BackgroundTransparency = Theme.BorderSoft,
			BorderSizePixel = 0,
			Parent = Holder,
		})

		local ListHolder = create("Frame", {
			Position = UDim2.new(0, 12, 0, 65),
			Size = UDim2.new(1, -24, 0, math.max(expandedH - 75, 0)),
			BackgroundTransparency = 1,
			Parent = Holder,
		})
		create("UIListLayout", {
			Padding = UDim.new(0, gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = ListHolder,
		})

		local open = false
		OpenBtn.Activated:Connect(function()
			open = not open
			tween(Holder, { Size = UDim2.new(1, 0, 0, open and expandedH or 56) }, 0.2):Play()
			tween(Chevron, { Rotation = open and 180 or 0 }, 0.2):Play()
		end)

		local optItems = {}
		local function refreshChecks()
			for val, pair in pairs(optItems) do
				local isSel = selectedMap[val] == true
				pair.Bg.BackgroundTransparency = isSel and 0 or 1
				pair.Lbl.TextColor3 = isSel and Theme.TextPrimary or Theme.TextSecondary
				pair.Check.Visible = isSel
			end
			SelectedLabel.Text = formatSummary()
		end

		for i, opt in ipairs(list) do
			local OptBtn = create("TextButton", {
				Text = "",
				BackgroundColor3 = Theme.SurfaceHover,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, optH),
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = ListHolder,
			})
			corner(7, OptBtn)
			local OptLbl = create("TextLabel", {
				Text = tostring(opt),
				Font = Theme.FontMedium,
				TextSize = 12,
				TextColor3 = Theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -34, 1, 0),
				Parent = OptBtn,
			})
			local OptCheck = makeIcon(OptBtn, "check", 13, Theme.TextPrimary, UDim2.new(1, -10, 0.5, 0), Vector2.new(1, 0.5), 4)
			OptCheck.Visible = false
			optItems[opt] = { Bg = OptBtn, Lbl = OptLbl, Check = OptCheck }

			OptBtn.Activated:Connect(function()
				selectedMap[opt] = not selectedMap[opt]
				refreshChecks()
				local sel = getSelectedList()
				if fl then NoirUI.Flags[fl] = sel end
				cb(sel)
			end)
		end

		refreshChecks()
		if fl then NoirUI.Flags[fl] = getSelectedList() end
		return {
			Set = function(values)
				selectedMap = {}
				for _, v in ipairs(values or {}) do selectedMap[v] = true end
				refreshChecks()
			end,
			Get = getSelectedList,
		}
	end

	function Elements:AddSection(titleOrCfg)
		local opts = type(titleOrCfg) == "table" and titleOrCfg or { Title = titleOrCfg }
		local open = opts.DefaultOpen ~= false

		local Header = createCard(Page, true, CARD_HEIGHT)
		renderCardHeader(Header, opts.Title or "Section", opts.Desc, opts.Icon, 44, CARD_HEIGHT)
		local Chevron = makeIcon(Header, "down", 13, Theme.TextSecondary, UDim2.new(1, -14, 0.5, 0), Vector2.new(1, 0.5), 3)
		Chevron.Rotation = open and 180 or 0

		local Inner = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Visible = open,
			Parent = Page,
		})
		create("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Inner,
		})

		local function setOpen(state)
			open = state and true or false
			Inner.Visible = open
			tween(Chevron, { Rotation = open and 180 or 0 }, 0.18):Play()
		end
		Header.Activated:Connect(function() setOpen(not open) end)

		return {
			Header = Header,
			Container = Inner,
			SetOpen = setOpen,
			IsOpen = function() return open end,
			Add = function(_, builderFn)
				local prevPage = Page
				Page = Inner
				pcall(builderFn, Elements)
				Page = prevPage
			end,
		}
	end

	function Elements:AddInput(text, placeholder, callback, flag)
		local opts = type(text) == "table" and text or {
			Title = text, Placeholder = placeholder, Callback = callback, Flag = flag,
		}
		local cb = opts.Callback or function() end
		local ph = opts.Placeholder or "..."
		local fl = opts.Flag

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Theme.SurfaceLight, BackgroundTransparency = CARD_TRANSPARENCY, Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		renderCardHeader(Holder, opts.Title or "Input", opts.Desc, opts.Icon, 170, 56)

		local Box = create("TextBox", {
			PlaceholderText = ph, Text = "", Font = Theme.Font, TextSize = 12,
			TextColor3 = Theme.TextPrimary, PlaceholderColor3 = Theme.TextTertiary,
			TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false,
			ClipsDescendants = true,
			BackgroundColor3 = Theme.Track, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(146, 30), ClearTextOnFocus = false, Parent = Holder,
		})
		corner(7, Box)
		stroke(Box, Theme.BorderSoft)
		padding(Box, 0, 10, 10, 0, 0)

		Box.FocusLost:Connect(function(enterPressed)
			if fl then NoirUI.Flags[fl] = Box.Text end
			cb(Box.Text, enterPressed)
		end)

		return { Set = function(v) Box.Text = v end, Get = function() return Box.Text end }
	end

	function Elements:AddKeybind(text, default, callback, flag)
		local opts = type(text) == "table" and text or {
			Title = text, Default = default, Callback = callback, Flag = flag,
		}
		local currentKey = opts.Default or Enum.KeyCode.Unknown
		local cb = opts.Callback or function() end
		local fl = opts.Flag

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Theme.SurfaceLight, BackgroundTransparency = CARD_TRANSPARENCY, Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		renderCardHeader(Holder, opts.Title or "Keybind", opts.Desc, opts.Icon, 114, 56)

		local KeyBtn = create("TextButton", {
			Text = currentKey.Name, Font = Theme.FontSemibold, TextSize = 12, TextColor3 = Theme.TextPrimary,
			BackgroundColor3 = Theme.Track, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(88, 28), Parent = Holder,
		})
		corner(7, KeyBtn)
		stroke(KeyBtn, Theme.BorderSoft)

		local listening = false
		KeyBtn.Activated:Connect(function() listening = true; KeyBtn.Text = "..." end)

		table.insert(Window._connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if listening and input.UserInputType == Enum.UserInputType.Keyboard then
				currentKey = input.KeyCode
				KeyBtn.Text = currentKey.Name
				listening = false
				if fl then NoirUI.Flags[fl] = currentKey end
			elseif not gameProcessed and input.KeyCode == currentKey then
				cb()
			end
		end))

		if fl then NoirUI.Flags[fl] = currentKey end
		return { Set = function(k) currentKey = k; KeyBtn.Text = k.Name end }
	end

	function Elements:AddColorPicker(text, default, callback, flag)
		local opts = type(text) == "table" and text or {
			Title = text, Default = default, Callback = callback, Flag = flag,
		}
		local def = opts.Default or Color3.fromRGB(255, 255, 255)
		local cb = opts.Callback or function() end
		local fl = opts.Flag

		local Holder = create("Frame", {
			Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Theme.SurfaceLight, BackgroundTransparency = CARD_TRANSPARENCY,
			ClipsDescendants = true, Parent = Page,
		})
		corner(10, Holder)
		stroke(Holder, Theme.BorderSoft)

		renderCardHeader(Holder, opts.Title or "Color", opts.Desc, opts.Icon, 66, 56)

		local Preview = create("TextButton", {
			Text = "", BackgroundColor3 = def, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0, 28), Size = UDim2.fromOffset(38, 24), Parent = Holder,
		})
		corner(7, Preview)
		stroke(Preview, Theme.BorderStrong)

		create("Frame", {
			Position = UDim2.new(0, 12, 0, 56),
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundColor3 = Theme.Border,
			BackgroundTransparency = Theme.BorderSoft,
			BorderSizePixel = 0,
			Parent = Holder,
		})

		local Popup = create("Frame", {
			Position = UDim2.new(0, 12, 0, 62), Size = UDim2.new(1, -24, 0, 96),
			BackgroundTransparency = 1, Parent = Holder,
		})
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Popup })

		local function makeChannel(labelText, order, getVal, setVal)
			local Row = create("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = order, Parent = Popup })
			create("TextLabel", {
				Text = labelText, Font = Theme.FontSemibold, TextSize = 11, TextColor3 = Theme.TextSecondary,
				BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 26), Parent = Row,
			})
			local Track = create("Frame", {
				Position = UDim2.new(0, 22, 0.5, -2), Size = UDim2.new(1, -26, 0, 4),
				BackgroundColor3 = Theme.Track, Parent = Row,
			})
			corner(2, Track)
			local Fill = create("Frame", { Size = UDim2.new(getVal() / 255, 0, 1, 0), BackgroundColor3 = Theme.Accent, Parent = Track })
			corner(2, Fill)
			local dragging = false
			local function update(xPos)
				local rel = math.clamp((xPos - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
				Fill.Size = UDim2.new(rel, 0, 1, 0)
				setVal(math.floor(rel * 255))
			end
			Track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					update(input.Position.X)
				end
			end)
			table.insert(Window._connections, UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch) then
					update(input.Position.X)
				end
			end))
			table.insert(Window._connections, UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end))
		end

		local r, g, b = def.R * 255, def.G * 255, def.B * 255
		local function applyColor()
			local col = Color3.fromRGB(r, g, b)
			Preview.BackgroundColor3 = col
			if fl then NoirUI.Flags[fl] = col end
			cb(col)
		end
		makeChannel("R", 1, function() return r end, function(v) r = v; applyColor() end)
		makeChannel("G", 2, function() return g end, function(v) g = v; applyColor() end)
		makeChannel("B", 3, function() return b end, function(v) b = v; applyColor() end)

		local open = false
		Preview.Activated:Connect(function()
			open = not open
			tween(Holder, { Size = UDim2.new(1, 0, 0, open and 164 or 56) }, 0.2):Play()
		end)

		if fl then NoirUI.Flags[fl] = def end
		return { Set = function(c) Preview.BackgroundColor3 = c end }
	end

	tabObj.Elements = Elements
	return Elements
end

function NoirUI:Notify(title, text, duration)
	duration = duration or 3

	local NotifHolder = self.ScreenGui:FindFirstChild("NotifHolder")
	if not NotifHolder then
		NotifHolder = create("Frame", {
			Name = "NotifHolder",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -16, 1, -16),
			Size = UDim2.fromOffset(260, 400),
			BackgroundTransparency = 1,
			Parent = self.ScreenGui,
		})
		create("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 8),
			Parent = NotifHolder,
		})
	end

	local Notif = create("Frame", {
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = Theme.Surface,
		BackgroundTransparency = 1,
		Parent = NotifHolder,
	})
	corner(9, Notif)
	stroke(Notif, Theme.BorderStrong)
	padding(Notif, 12)

	create("TextLabel", {
		Text = title, Font = Theme.FontSemibold, TextSize = 13, TextColor3 = Theme.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18), TextTransparency = 1, Parent = Notif,
	})
	create("TextLabel", {
		Text = text, Font = Theme.Font, TextSize = 12, TextColor3 = Theme.TextSecondary,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 20), Size = UDim2.new(1, 0, 0, 36), TextTransparency = 1, Parent = Notif,
	})

	tween(Notif, { BackgroundTransparency = 0 }, 0.2):Play()
	for _, child in ipairs(Notif:GetChildren()) do
		if child:IsA("TextLabel") then tween(child, { TextTransparency = 0 }, 0.2):Play() end
	end

	task.delay(duration, function()
		if not Notif.Parent then return end
		tween(Notif, { BackgroundTransparency = 1 }, 0.2):Play()
		for _, child in ipairs(Notif:GetChildren()) do
			if child:IsA("TextLabel") then tween(child, { TextTransparency = 1 }, 0.2):Play() end
		end
		task.delay(0.25, function()
			if Notif.Parent then Notif:Destroy() end
		end)
	end)
end

return NoirUI
