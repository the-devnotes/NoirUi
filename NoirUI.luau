--[[
	NoirUI v2 — custom UI library (black & white minimal, modern)
	Fitur: splash screen loading, sidebar ber-ikon, section terpisah per tab,
	       activity monitor (FPS + Ping) dengan ikon.

	Pemakaian dasar:
		local NoirUI = loadstring(game:HttpGet("URL_RAW_KAMU"))()

		NoirUI:Splash({
			Title = "ClipperHub",
			SubTitle = "Memuat script...",
			Duration = 1.6,
		})

		local Window = NoirUI:CreateWindow({
			Title = "ClipperHub",
			SubTitle = "Noir Theme",
		})

		local Tab = Window:CreateTab({ Name = "Main", Icon = "home" })
		local Section = Tab:AddSection("Aksi Utama")
		Section:AddButton({ Title = "Jalankan", Callback = function() end })

	Catatan konsistensi (selaras dengan agent.md ClipperHub kamu):
		- Semua warna HARUS diambil dari tabel Theme, jangan hardcode warna baru.
		- Semua ikon HARUS diambil dari tabel Icons (lucide icon pack, rbxassetid).
]]

local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local Stats          = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local NoirUI = {}
NoirUI.__index = NoirUI

-- ============================================================
-- THEME — satu-satunya sumber warna/ukuran. Jangan hardcode di luar sini.
-- ============================================================
local Theme = {
	Background      = Color3.fromRGB(8, 8, 8),
	Surface         = Color3.fromRGB(16, 16, 16),
	SurfaceAlt      = Color3.fromRGB(24, 24, 24),
	SurfaceRaised   = Color3.fromRGB(30, 30, 30),
	Stroke          = Color3.fromRGB(38, 38, 38),
	Accent          = Color3.fromRGB(245, 245, 245),
	AccentDim       = Color3.fromRGB(165, 165, 165),
	TextPrimary     = Color3.fromRGB(240, 240, 240),
	TextSecondary   = Color3.fromRGB(145, 145, 145),
	TextDisabled    = Color3.fromRGB(75, 75, 75),
	Good            = Color3.fromRGB(230, 230, 230),
	Warn            = Color3.fromRGB(255, 196, 0),
	Bad             = Color3.fromRGB(235, 90, 90),

	Font            = Enum.Font.Gotham,
	FontMedium      = Enum.Font.GothamMedium,
	FontBold        = Enum.Font.GothamBold,
	FontSemibold    = Enum.Font.GothamSemibold,

	CornerRadius    = UDim.new(0, 10),
	CornerRadiusSm  = UDim.new(0, 7),
	StrokeThickness = 1,

	TweenFast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	TweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	TweenSlow = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

	SidebarWidth = 170,
	WindowSize   = UDim2.new(0, 580, 0, 380),
}

NoirUI.Theme = Theme

-- ============================================================
-- ICONS — lucide icon pack (rbxassetid), satu-satunya sumber ikon.
-- Pakai paket Lucide yang sudah umum dipakai library UI Roblox (0xSim/evoker pack).
-- ============================================================
local ICON_SHEET = "rbxassetid://10709791437" -- base lucide pack, dioverride per-icon di bawah
local Icons = {
	home        = "rbxassetid://10734950309",
	settings    = "rbxassetid://10734953931",
	bolt        = "rbxassetid://10734898355",
	user        = "rbxassetid://10734943449",
	shield      = "rbxassetid://10734983858",
	activity    = "rbxassetid://10734896835",
	wifi        = "rbxassetid://10734998585",
	gauge       = "rbxassetid://10734904888",
	close       = "rbxassetid://10734896655",
	minus       = "rbxassetid://10734967390",
	chevronDown = "rbxassetid://10709790644",
	list        = "rbxassetid://10734923993",
	script      = "rbxassetid://10734986633",
	database    = "rbxassetid://10734901420",
	info        = "rbxassetid://10734911654",
}

NoirUI.Icons = Icons

-- ============================================================
-- HELPERS
-- ============================================================
local function new(class, props)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = radius or Theme.CornerRadius, Parent = parent })
end

local function stroke(parent, color, thickness)
	return new("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or Theme.StrokeThickness,
		Parent = parent,
	})
end

local function tween(inst, props, info)
	local t = TweenService:Create(inst, info or Theme.TweenInfo, props)
	t:Play()
	return t
end

local function icon(parent, iconKey, size, color, position)
	return new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Icons[iconKey] or Icons.info,
		ImageColor3 = color or Theme.TextPrimary,
		Size = size or UDim2.new(0, 18, 0, 18),
		Position = position or UDim2.new(0, 0, 0, 0),
		Parent = parent,
	})
end

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging, dragInput, dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local function getScreenGuiParent()
	return (gethui and gethui()) or game:GetService("CoreGui")
end

-- ============================================================
-- SPLASH SCREEN
-- ============================================================
function NoirUI:Splash(opts)
	opts = opts or {}
	local duration = opts.Duration or 1.5

	local screenGui = new("ScreenGui", {
		Name = "NoirUI_Splash",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		Parent = getScreenGuiParent(),
	})

	local bg = new("Frame", {
		BackgroundColor3 = Theme.Background,
		Size = UDim2.new(1, 0, 1, 0),
		Parent = screenGui,
	})

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 280, 0, 140),
		Parent = bg,
	})
	corner(card)
	stroke(card)

	local titleLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 34),
		Size = UDim2.new(1, 0, 0, 28),
		Font = Theme.FontBold,
		Text = opts.Title or "NoirUI",
		TextColor3 = Theme.TextPrimary,
		TextSize = 20,
		Parent = card,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 62),
		Size = UDim2.new(1, 0, 0, 18),
		Font = Theme.Font,
		Text = opts.SubTitle or "Loading...",
		TextColor3 = Theme.TextSecondary,
		TextSize = 13,
		Parent = card,
	})

	local barBg = new("Frame", {
		BackgroundColor3 = Theme.SurfaceAlt,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 96),
		Size = UDim2.new(0, 200, 0, 4),
		Parent = card,
	})
	corner(barBg, UDim.new(1, 0))

	local barFill = new("Frame", {
		BackgroundColor3 = Theme.Accent,
		Size = UDim2.new(0, 0, 1, 0),
		Parent = barBg,
	})
	corner(barFill, UDim.new(1, 0))

	card.BackgroundTransparency = 1
	stroke(card).Transparency = 1
	titleLabel.TextTransparency = 1

	tween(card, { BackgroundTransparency = 0 }, Theme.TweenSlow)
	tween(titleLabel, { TextTransparency = 0 }, Theme.TweenSlow)
	tween(barFill, { Size = UDim2.new(1, 0, 1, 0) }, TweenInfo.new(duration, Enum.EasingStyle.Quad))

	task.delay(duration + 0.2, function()
		tween(bg, { BackgroundTransparency = 1 }, Theme.TweenSlow)
		tween(card, { BackgroundTransparency = 1 }, Theme.TweenSlow)
		task.wait(0.4)
		screenGui:Destroy()
		if opts.OnComplete then
			task.spawn(opts.OnComplete)
		end
	end)
end

-- ============================================================
-- NOTIFICATION
-- ============================================================
local NotifHolder

local function ensureNotifHolder(screenGui)
	if NotifHolder and NotifHolder.Parent then
		return NotifHolder
	end
	NotifHolder = new("Frame", {
		Name = "NoirNotifications",
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -20, 1, -20),
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.new(0, 300, 1, -40),
		Parent = screenGui,
	})
	new("UIListLayout", {
		Parent = NotifHolder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	return NotifHolder
end

function NoirUI:Notify(opts)
	opts = opts or {}
	local holder = ensureNotifHolder(self.ScreenGui)

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = holder,
	})
	corner(card)
	stroke(card)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
		Parent = card,
	})

	if opts.Icon then
		icon(card, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextPrimary, UDim2.new(0, 0, 0, 1))
	end

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, opts.Icon and 22 or 0, 0, 0),
		Size = UDim2.new(1, opts.Icon and -22 or 0, 0, 18),
		Font = Theme.FontBold,
		Text = opts.Title or "Notifikasi",
		TextColor3 = Theme.TextPrimary,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 20),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = Theme.Font,
		Text = opts.Content or "",
		TextColor3 = Theme.TextSecondary,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	card.BackgroundTransparency = 1
	tween(card, { BackgroundTransparency = 0 })

	task.delay(opts.Duration or 4, function()
		if card and card.Parent then
			tween(card, { BackgroundTransparency = 1 })
			task.wait(0.2)
			card:Destroy()
		end
	end)
end

-- ============================================================
-- ACTIVITY MONITOR (FPS + Ping), draggable, ikon aktivitas
-- ============================================================
function NoirUI:CreateActivityMonitor(opts)
	opts = opts or {}

	local screenGui = new("ScreenGui", {
		Name = "NoirUI_Activity",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = getScreenGuiParent(),
	})

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Position = opts.Position or UDim2.new(0, 16, 0, 16),
		Size = UDim2.new(0, 132, 0, 66),
		Parent = screenGui,
	})
	corner(card)
	stroke(card)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		Parent = card,
	})

	local header = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Parent = card,
	})
	icon(header, "activity", UDim2.new(0, 14, 0, 14), Theme.TextSecondary)
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 0),
		Size = UDim2.new(1, -18, 1, 0),
		Font = Theme.FontSemibold,
		Text = "Activity",
		TextColor3 = Theme.TextSecondary,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})

	local row = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 0, 30),
		Parent = card,
	})

	-- FPS
	local fpsBox = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -4, 1, 0), Parent = row })
	icon(fpsBox, "gauge", UDim2.new(0, 14, 0, 14), Theme.TextPrimary)
	local fpsLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, -3),
		Size = UDim2.new(1, -18, 0, 16),
		Font = Theme.FontBold,
		Text = "0",
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = fpsBox,
	})
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 13),
		Size = UDim2.new(1, -18, 0, 12),
		Font = Theme.Font,
		Text = "FPS",
		TextColor3 = Theme.TextDisabled,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = fpsBox,
	})

	-- PING
	local pingBox = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Parent = row })
	icon(pingBox, "wifi", UDim2.new(0, 14, 0, 14), Theme.TextPrimary)
	local pingLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, -3),
		Size = UDim2.new(1, -18, 0, 16),
		Font = Theme.FontBold,
		Text = "0ms",
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pingBox,
	})
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 13),
		Size = UDim2.new(1, -18, 0, 12),
		Font = Theme.Font,
		Text = "PING",
		TextColor3 = Theme.TextDisabled,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pingBox,
	})

	makeDraggable(card)

	-- loop update fps
	local frameCount, lastClock = 0, os.clock()
	local fpsConn
	fpsConn = RunService.RenderStepped:Connect(function()
		frameCount += 1
		local now = os.clock()
		if now - lastClock >= 1 then
			local fps = math.floor(frameCount / (now - lastClock) + 0.5)
			fpsLabel.Text = tostring(fps)
			fpsLabel.TextColor3 = fps >= 45 and Theme.Good or (fps >= 25 and Theme.Warn or Theme.Bad)
			frameCount = 0
			lastClock = now
		end
	end)

	-- loop update ping
	local pingConn
	pingConn = task.spawn(function()
		while card.Parent do
			local ok, ping = pcall(function()
				return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			end)
			if ok and ping then
				local p = math.floor(ping)
				pingLabel.Text = p .. "ms"
				pingLabel.TextColor3 = p <= 80 and Theme.Good or (p <= 150 and Theme.Warn or Theme.Bad)
			end
			task.wait(1)
		end
	end)

	local closeBtn = new("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -16, 0, -2),
		Size = UDim2.new(0, 16, 0, 16),
		Text = "",
		Parent = header,
	})
	icon(closeBtn, "close", UDim2.new(0, 12, 0, 12), Theme.TextDisabled)
	closeBtn.MouseButton1Click:Connect(function()
		if fpsConn then fpsConn:Disconnect() end
		screenGui:Destroy()
	end)

	return {
		Gui = screenGui,
		Destroy = function()
			if fpsConn then fpsConn:Disconnect() end
			screenGui:Destroy()
		end,
	}
end

-- ============================================================
-- WINDOW
-- ============================================================
function NoirUI:CreateWindow(opts)
	opts = opts or {}

	local screenGui = new("ScreenGui", {
		Name = "NoirUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = getScreenGuiParent(),
	})

	local main = new("Frame", {
		Name = "Main",
		BackgroundColor3 = Theme.Background,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = Theme.WindowSize,
		Parent = screenGui,
	})
	corner(main)
	stroke(main)
	new("UIPadding", { PaddingTop = UDim.new(0,0) }) -- no-op placeholder kept minimal

	-- TOPBAR
	local topbar = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 48),
		Parent = main,
	})
	corner(topbar)
	new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 10),
		Parent = topbar,
	})

	if opts.Icon then
		icon(topbar, opts.Icon, UDim2.new(0, 20, 0, 20), Theme.TextPrimary, UDim2.new(0, 16, 0.5, -10))
	end

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, opts.Icon and 44 or 16, 0, 6),
		Size = UDim2.new(1, -120, 0, 18),
		Font = Theme.FontBold,
		Text = opts.Title or "NoirUI",
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, opts.Icon and 44 or 16, 0, 24),
		Size = UDim2.new(1, -120, 0, 14),
		Font = Theme.Font,
		Text = opts.SubTitle or "",
		TextColor3 = Theme.TextSecondary,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	local closeBtn = new("TextButton", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Position = UDim2.new(1, -40, 0.5, -13),
		Size = UDim2.new(0, 26, 0, 26),
		Text = "",
		AutoButtonColor = false,
		Parent = topbar,
	})
	corner(closeBtn, Theme.CornerRadiusSm)
	icon(closeBtn, "close", UDim2.new(0, 13, 0, 13), Theme.TextPrimary, UDim2.new(0.5, -6.5, 0.5, -6.5))

	local minimizeBtn = new("TextButton", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Position = UDim2.new(1, -74, 0.5, -13),
		Size = UDim2.new(0, 26, 0, 26),
		Text = "",
		AutoButtonColor = false,
		Parent = topbar,
	})
	corner(minimizeBtn, Theme.CornerRadiusSm)
	icon(minimizeBtn, "minus", UDim2.new(0, 13, 0, 13), Theme.TextPrimary, UDim2.new(0.5, -6.5, 0.5, -6.5))

	makeDraggable(main, topbar)

	-- SIDEBAR
	local sidebar = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 0, 0, 48),
		Size = UDim2.new(0, Theme.SidebarWidth, 1, -48),
		Parent = main,
	})
	new("Frame", {
		BackgroundColor3 = Theme.Stroke,
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Parent = sidebar,
	})

	local tabList = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 10),
		Size = UDim2.new(1, 0, 1, -10),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		Parent = sidebar,
	})
	new("UIListLayout", {
		Parent = tabList,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		Parent = tabList,
	})

	-- BODY
	local body = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, Theme.SidebarWidth, 0, 48),
		Size = UDim2.new(1, -Theme.SidebarWidth, 1, -48),
		Parent = main,
	})

	local window = setmetatable({
		ScreenGui = screenGui,
		Main = main,
		TabBar = tabList,
		Body = body,
		Tabs = {},
		_firstTab = true,
	}, NoirUI)

	closeBtn.MouseButton1Click:Connect(function()
		screenGui:Destroy()
	end)

	local minimized = false
	minimizeBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		tween(main, { Size = minimized and UDim2.new(0, Theme.WindowSize.X.Offset, 0, 48) or Theme.WindowSize })
		sidebar.Visible = not minimized
		body.Visible = not minimized
	end)

	return window
end

-- ============================================================
-- TAB (sidebar item + halaman sendiri)
-- ============================================================
function NoirUI:CreateTab(opts)
	opts = opts or {}
	if type(opts) == "string" then
		opts = { Name = opts }
	end

	local btn = new("TextButton", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Size = UDim2.new(1, 0, 0, 36),
		Text = "",
		AutoButtonColor = false,
		Parent = self.TabBar,
	})
	corner(btn, Theme.CornerRadiusSm)

	if opts.Icon then
		icon(btn, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextSecondary, UDim2.new(0, 12, 0.5, -8))
	end

	local label = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, opts.Icon and 36 or 14, 0, 0),
		Size = UDim2.new(1, opts.Icon and -40 or -20, 1, 0),
		Font = Theme.FontSemibold,
		Text = opts.Name or "Tab",
		TextColor3 = Theme.TextSecondary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = btn,
	})

	local iconRef = btn:FindFirstChildOfClass("ImageLabel")

	local page = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Stroke,
		Visible = false,
		Parent = self.Body,
	})
	new("UIPadding", {
		PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
		Parent = page,
	})
	new("UIListLayout", {
		Parent = page,
		Padding = UDim.new(0, 16),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local tab = setmetatable({ Button = btn, Page = page, Window = self, Sections = {} }, { __index = NoirUI })

	local function selectThisTab()
		for _, t in pairs(self.Tabs) do
			t.Page.Visible = false
			tween(t.Button, { BackgroundColor3 = Theme.SurfaceAlt })
			local lbl = t.Button:FindFirstChildOfClass("TextLabel")
			if lbl then lbl.TextColor3 = Theme.TextSecondary end
			local ic = t.Button:FindFirstChildOfClass("ImageLabel")
			if ic then ic.ImageColor3 = Theme.TextSecondary end
		end
		page.Visible = true
		tween(btn, { BackgroundColor3 = Theme.Accent })
		label.TextColor3 = Theme.Background
		if iconRef then iconRef.ImageColor3 = Theme.Background end
	end

	btn.MouseButton1Click:Connect(selectThisTab)

	table.insert(self.Tabs, tab)
	if self._firstTab then
		self._firstTab = false
		selectThisTab()
	end

	return tab
end

-- ============================================================
-- SECTION — pemisah visual di dalam tab, punya "Page" sendiri
-- ============================================================
function NoirUI:AddSection(title)
	local container = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = #self.Sections + 1,
		Parent = self.Page,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Font = Theme.FontBold,
		Text = (title or "Section"):upper(),
		TextColor3 = Theme.TextDisabled,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = container,
	})

	local list = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = container,
	})
	new("UIListLayout", {
		Parent = list,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local section = setmetatable({ Page = list, Tab = self }, { __index = NoirUI })
	table.insert(self.Sections, section)
	return section
end

-- ============================================================
-- COMPONENTS (dipanggil dari Section atau langsung dari Tab)
-- ============================================================
function NoirUI:AddButton(opts)
	opts = opts or {}
	local card = new("TextButton", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 42),
		AutoButtonColor = false,
		Text = "",
		Parent = self.Page,
	})
	corner(card)
	stroke(card)

	local xOffset = 14
	if opts.Icon then
		icon(card, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextPrimary, UDim2.new(0, 14, 0.5, -8))
		xOffset = 38
	end

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, xOffset, 0, 0),
		Size = UDim2.new(1, -xOffset - 14, 1, 0),
		Font = Theme.FontSemibold,
		Text = opts.Title or "Button",
		TextColor3 = Theme.TextPrimary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	card.MouseEnter:Connect(function() tween(card, { BackgroundColor3 = Theme.SurfaceAlt }) end)
	card.MouseLeave:Connect(function() tween(card, { BackgroundColor3 = Theme.Surface }) end)
	card.MouseButton1Click:Connect(function()
		tween(card, { BackgroundColor3 = Theme.Accent }, Theme.TweenFast)
		task.delay(0.1, function()
			if card.Parent then tween(card, { BackgroundColor3 = Theme.SurfaceAlt }) end
		end)
		if opts.Callback then task.spawn(opts.Callback) end
	end)

	return card
end

function NoirUI:AddToggle(opts)
	opts = opts or {}
	local state = opts.Default or false

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 42),
		Parent = self.Page,
	})
	corner(card)
	stroke(card)

	local xOffset = 14
	if opts.Icon then
		icon(card, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextPrimary, UDim2.new(0, 14, 0.5, -8))
		xOffset = 38
	end

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, xOffset, 0, 0),
		Size = UDim2.new(1, -xOffset - 60, 1, 0),
		Font = Theme.FontSemibold,
		Text = opts.Title or "Toggle",
		TextColor3 = Theme.TextPrimary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local track = new("TextButton", {
		BackgroundColor3 = state and Theme.Accent or Theme.SurfaceAlt,
		Position = UDim2.new(1, -46, 0.5, -11),
		Size = UDim2.new(0, 36, 0, 22),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})
	corner(track, UDim.new(1, 0))
	stroke(track)

	local knob = new("Frame", {
		BackgroundColor3 = state and Theme.Background or Theme.TextSecondary,
		Position = state and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8),
		Size = UDim2.new(0, 16, 0, 16),
		Parent = track,
	})
	corner(knob, UDim.new(1, 0))

	local function render()
		tween(track, { BackgroundColor3 = state and Theme.Accent or Theme.SurfaceAlt })
		tween(knob, {
			Position = state and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8),
			BackgroundColor3 = state and Theme.Background or Theme.TextSecondary,
		})
	end

	track.MouseButton1Click:Connect(function()
		state = not state
		render()
		if opts.Callback then task.spawn(opts.Callback, state) end
	end)

	return {
		Set = function(_, v) state = v; render() end,
		Get = function() return state end,
	}
end

function NoirUI:AddSlider(opts)
	opts = opts or {}
	local min, max = opts.Min or 0, opts.Max or 100
	local value = math.clamp(opts.Default or min, min, max)
	local step = opts.Step or 1

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 56),
		Parent = self.Page,
	})
	corner(card)
	stroke(card)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
		Parent = card,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Font = Theme.FontSemibold,
		Text = opts.Title or "Slider",
		TextColor3 = Theme.TextPrimary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local valueLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -60, 0, 0),
		Size = UDim2.new(0, 60, 0, 16),
		Font = Theme.FontSemibold,
		Text = tostring(value),
		TextColor3 = Theme.TextSecondary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = card,
	})

	local barBg = new("Frame", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Position = UDim2.new(0, 0, 0, 32),
		Size = UDim2.new(1, 0, 0, 6),
		Parent = card,
	})
	corner(barBg, UDim.new(1, 0))

	local fill = new("Frame", {
		BackgroundColor3 = Theme.Accent,
		Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
		Parent = barBg,
	})
	corner(fill, UDim.new(1, 0))

	local dragging = false
	local function setFromX(xScale)
		xScale = math.clamp(xScale, 0, 1)
		local raw = min + (max - min) * xScale
		raw = math.floor(raw / step + 0.5) * step
		raw = math.clamp(raw, min, max)
		value = raw
		fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		valueLabel.Text = tostring(value)
		if opts.Callback then task.spawn(opts.Callback, value) end
	end

	barBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX((Mouse.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX((Mouse.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X)
		end
	end)

	return {
		Set = function(_, v) setFromX((v - min) / (max - min)) end,
		Get = function() return value end,
	}
end

function NoirUI:AddDropdown(opts)
	opts = opts or {}
	local items = opts.Items or {}
	local selected = opts.Default

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		ClipsDescendants = true,
		Size = UDim2.new(1, 0, 0, 42),
		Parent = self.Page,
	})
	corner(card)
	stroke(card)

	local head = new("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 42),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -46, 1, 0),
		Font = Theme.FontSemibold,
		Text = opts.Title or "Dropdown",
		TextColor3 = Theme.TextPrimary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	})

	local valueLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -150, 0, 0),
		Size = UDim2.new(0, 110, 1, 0),
		Font = Theme.Font,
		Text = tostring(selected or "—"),
		TextColor3 = Theme.TextSecondary,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = head,
	})

	icon(head, "chevronDown", UDim2.new(0, 14, 0, 14), Theme.TextSecondary, UDim2.new(1, -28, 0.5, -7))

	local list = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 42),
		Size = UDim2.new(1, 0, 0, #items * 30),
		Parent = card,
	})
	new("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = list })

	local open = false
	local function setOpen(v)
		open = v
		tween(card, { Size = UDim2.new(1, 0, 0, open and (42 + #items * 30 + 6) or 42) })
	end

	for _, item in ipairs(items) do
		local itemBtn = new("TextButton", {
			BackgroundColor3 = Theme.SurfaceAlt,
			Size = UDim2.new(1, 0, 0, 26),
			Font = Theme.Font,
			Text = tostring(item),
			TextColor3 = Theme.TextSecondary,
			TextSize = 12,
			AutoButtonColor = false,
			Parent = list,
		})
		corner(itemBtn, Theme.CornerRadiusSm)
		itemBtn.MouseButton1Click:Connect(function()
			selected = item
			valueLabel.Text = tostring(item)
			setOpen(false)
			if opts.Callback then task.spawn(opts.Callback, item) end
		end)
	end

	head.MouseButton1Click:Connect(function() setOpen(not open) end)

	return {
		Set = function(_, v) selected = v; valueLabel.Text = tostring(v) end,
		Get = function() return selected end,
	}
end

function NoirUI:AddLabel(text)
	return new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Font = Theme.Font,
		Text = text or "",
		TextColor3 = Theme.TextSecondary,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = self.Page,
	})
end

return NoirUI
