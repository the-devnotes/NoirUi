--[[
	NoirUI v3 — custom UI library (black & white, modern, soft)
	================================================================
	Fitur:
	  - Splash screen loading
	  - Sidebar ber-ikon + section terpisah per tab
	  - Activity monitor FLOATING (FPS + Ping) dengan ikon
	  - Single-instance guard: kalau script di-run 2x, instance LAMA
	    otomatis di-destroy, yang jalan cuma yang PALING BARU.
	  - Ikon pakai rbxasset:// (texture built-in client Roblox) —
	    ini BUKAN asset yang diupload, jadi PASTI ADA di semua client,
	    tidak akan pernah blank/404 seperti rbxassetid sembarangan.

	Cara pakai singkat (lihat juga "Template" di bagian paling bawah file):
		local NoirUI = loadstring(game:HttpGet("URL_RAW_KAMU"))()
		NoirUI:Splash({ Title = "ClipperHub", SubTitle = "Memuat...", Duration = 1.2 })
		local Window = NoirUI:CreateWindow({ Title = "ClipperHub", Icon = "home" })
		local Tab = Window:CreateTab({ Name = "Main", Icon = "home" })
		local Section = Tab:AddSection("Aksi Utama")
		Section:AddButton({ Title = "Jalankan", Icon = "play", Callback = function() end })
		NoirUI:CreateActivityMonitor()
]]

-- ================================================================
-- SINGLE-INSTANCE GUARD
-- Taruh ini paling atas: kalau sebelumnya sudah ada NoirUI yang
-- jalan (dari run sebelumnya), matikan dulu semua GUI & koneksinya
-- sebelum yang baru dibuat. Disimpan di _G supaya tetap "ingat"
-- walau script di-loadstring ulang.
-- ================================================================
if _G.__NoirUI_ActiveInstance then
	pcall(function()
		for _, gui in ipairs(_G.__NoirUI_ActiveInstance.Guis or {}) do
			if gui and gui.Parent then
				gui:Destroy()
			end
		end
		for _, conn in ipairs(_G.__NoirUI_ActiveInstance.Connections or {}) do
			if conn and conn.Connected then
				conn:Disconnect()
			end
		end
	end)
end
_G.__NoirUI_ActiveInstance = { Guis = {}, Connections = {} }

local InstanceRegistry = _G.__NoirUI_ActiveInstance

local function registerGui(gui)
	table.insert(InstanceRegistry.Guis, gui)
	return gui
end

local function registerConn(conn)
	table.insert(InstanceRegistry.Connections, conn)
	return conn
end

-- ================================================================
-- SERVICES
-- ================================================================
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Stats            = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local NoirUI = {}
NoirUI.__index = NoirUI

-- ================================================================
-- THEME — satu-satunya sumber warna/ukuran. Jangan hardcode di luar sini.
-- Soft modern: hitam gak pekat-pekat amat, kontras lembut, radius besar.
-- ================================================================
local Theme = {
	Background      = Color3.fromRGB(14, 14, 15),
	Surface         = Color3.fromRGB(20, 20, 22),
	SurfaceAlt      = Color3.fromRGB(28, 28, 30),
	SurfaceRaised   = Color3.fromRGB(34, 34, 37),
	Stroke          = Color3.fromRGB(42, 42, 45),
	Accent          = Color3.fromRGB(240, 240, 242),
	AccentDim       = Color3.fromRGB(170, 170, 173),
	BorderLight     = Color3.fromRGB(255, 255, 255),
	TextPrimary     = Color3.fromRGB(245, 245, 248),
	TextSecondary   = Color3.fromRGB(168, 168, 178),
	TextDisabled    = Color3.fromRGB(100, 100, 108),
	Good            = Color3.fromRGB(225, 225, 225),
	Warn            = Color3.fromRGB(255, 200, 90),
	Bad             = Color3.fromRGB(235, 110, 110),

	Font            = Enum.Font.Gotham,
	FontMedium      = Enum.Font.GothamMedium,
	FontBold        = Enum.Font.GothamBold,
	FontSemibold    = Enum.Font.GothamSemibold,

	CornerRadius    = UDim.new(0, 14),
	CornerRadiusSm  = UDim.new(0, 9),
	CornerRadiusLg  = UDim.new(0, 18),
	StrokeThickness = 1,
	CardTransparency   = 0.28,
	StrokeTransparency = 0.86,

	TweenFast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	TweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	TweenSlow = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

	SidebarWidth = 168,
	WindowSize   = UDim2.new(0, 580, 0, 380),
}

NoirUI.Theme = Theme

-- ================================================================
-- ICONS — HANYA rbxasset:// (built-in client Roblox, PASTI ADA).
-- Ini path texture resmi yang dipakai Roblox sendiri di CoreGui-nya,
-- jadi dijamin ter-load di semua platform/executor, tanpa perlu
-- upload apapun. Kalau mau ganti ke icon pack sendiri (misal Lucide
-- yang sudah di-upload ke akun Robloxmu sendiri), cukup timpa value
-- di tabel ini dengan "rbxassetid://ID_KAMU".
-- ================================================================
local Icons = {
	home        = "rbxasset://textures/ui/TopBar/homeIcon.png",
	settings    = "rbxasset://textures/ui/Settings/menuBarIcons/gearIconWhite.png",
	close       = "rbxasset://textures/ui/TopBar/closeButton.png",
	search      = "rbxasset://textures/ui/TopBar/searchIcon.png",
	chat        = "rbxasset://textures/ui/TopBar/chatOnIcon.png",
	backpack    = "rbxasset://textures/ui/TopBar/inventoryIcon.png",
	report      = "rbxasset://textures/ui/TopBar/reportIcon.png",
	friends     = "rbxasset://textures/ui/TopBar/friendsIcon.png",
	leaderboard = "rbxasset://textures/ui/TopBar/leaderboardIcon.png",
}

-- Ikon berbasis GLYPH (teks unicode) untuk kebutuhan yang tidak punya
-- padanan asset Roblox resmi (activity, gauge FPS, wifi ping, dsb).
-- Glyph TIDAK PERNAH blank karena dirender sebagai teks biasa, bukan image.
local Glyphs = {
	activity    = "◆",
	gauge       = "▲",
	wifi        = "▮▮▮",
	bolt        = "⚡",
	shield      = "◈",
	info        = "ℹ",
	dot         = "●",
	menu        = "≡",
	play        = "▶",
	minus       = "−",
	chevronDown = "▾",
}

NoirUI.Icons = Icons
NoirUI.Glyphs = Glyphs

-- ================================================================
-- HELPERS
-- ================================================================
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

local function stroke(parent, color, thickness, transparency)
	return new("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or Theme.StrokeThickness,
		Transparency = transparency or 0,
		Parent = parent,
	})
end

local function tween(inst, props, info)
	local t = TweenService:Create(inst, info or Theme.TweenInfo, props)
	t:Play()
	return t
end

-- Render ikon: kalau ada di tabel Icons (asset nyata) pakai ImageLabel,
-- kalau tidak ada / dipanggil pakai key Glyphs, pakai TextLabel unicode.
-- Dua-duanya "dijamin tampil" karena bukan rbxassetid acak.
local function renderIcon(parent, key, size, color, position)
	size = size or UDim2.new(0, 16, 0, 16)
	position = position or UDim2.new(0, 0, 0, 0)
	color = color or Theme.TextPrimary

	if Icons[key] then
		return new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = Icons[key],
			ImageColor3 = color,
			Size = size,
			Position = position,
			Parent = parent,
		})
	elseif type(key) == "string" and (key:sub(1, 13) == "rbxassetid://" or key:sub(1, 11) == "rbxasset://") then
		return new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = key,
			Size = size,
			Position = position,
			ScaleType = Enum.ScaleType.Fit,
			Parent = parent,
		})
	elseif Glyphs[key] then
		return new("TextLabel", {
			BackgroundTransparency = 1,
			Size = size,
			Position = position,
			Font = Theme.FontBold,
			Text = Glyphs[key],
			TextColor3 = color,
			TextScaled = true,
			Parent = parent,
		})
	else
		-- fallback terakhir: titik bulat kecil, tetap tidak pernah blank
		local dot = new("Frame", {
			BackgroundColor3 = color,
			Size = UDim2.new(0, 6, 0, 6),
			Position = position,
			Parent = parent,
		})
		corner(dot, UDim.new(1, 0))
		return dot
	end
end

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging, dragInput, dragStart, startPos

	registerConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			local changedConn
			changedConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if changedConn then changedConn:Disconnect() end
				end
			end)
		end
	end))

	registerConn(handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	registerConn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))
end

local function getScreenGuiParent()
	return (gethui and gethui()) or game:GetService("CoreGui")
end

-- ================================================================
-- SPLASH SCREEN
-- ================================================================
function NoirUI:Splash(opts)
	opts = opts or {}
	local duration = opts.Duration or 1.5

	local screenGui = registerGui(new("ScreenGui", {
		Name = "NoirUI_Splash",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		Parent = getScreenGuiParent(),
	}))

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
	corner(card, Theme.CornerRadiusLg)
	local cardStroke = stroke(card)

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
	cardStroke.Transparency = 1
	titleLabel.TextTransparency = 1

	tween(card, { BackgroundTransparency = 0 }, Theme.TweenSlow)
	tween(cardStroke, { Transparency = 0 }, Theme.TweenSlow)
	tween(titleLabel, { TextTransparency = 0 }, Theme.TweenSlow)
	tween(barFill, { Size = UDim2.new(1, 0, 1, 0) }, TweenInfo.new(duration, Enum.EasingStyle.Quad))

	task.delay(duration + 0.2, function()
		tween(bg, { BackgroundTransparency = 1 }, Theme.TweenSlow)
		tween(card, { BackgroundTransparency = 1 }, Theme.TweenSlow)
		task.wait(0.4)
		if screenGui.Parent then screenGui:Destroy() end
		if opts.OnComplete then
			task.spawn(opts.OnComplete)
		end
	end)
end

-- ================================================================
-- NOTIFICATION
-- ================================================================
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

	local xOffset = 0
	if opts.Icon then
		renderIcon(card, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextPrimary, UDim2.new(0, 0, 0, 1))
		xOffset = 22
	end

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, xOffset, 0, 0),
		Size = UDim2.new(1, -xOffset, 0, 18),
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

-- ================================================================
-- ACTIVITY MONITOR — FLOATING, draggable bebas ke mana saja,
-- menampilkan FPS + Ping real-time dengan ikon.
-- ================================================================
function NoirUI:CreateActivityMonitor(opts)
	opts = opts or {}

	local screenGui = registerGui(new("ScreenGui", {
		Name = "NoirUI_Activity",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = getScreenGuiParent(),
	}))

	-- "floating": shadow halus pakai UIStroke tipis + background semi gelap,
	-- posisi bebas drag ke mana saja, tidak terkunci ke sisi window utama.
	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		BackgroundTransparency = 0.05,
		Position = opts.Position or UDim2.new(0, 16, 0, 16),
		Size = UDim2.new(0, 136, 0, 70),
		Parent = screenGui,
	})
	corner(card, Theme.CornerRadiusLg)
	stroke(card)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
		Parent = card,
	})

	local header = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Parent = card,
	})
	renderIcon(header, "activity", UDim2.new(0, 12, 0, 12), Theme.TextSecondary, UDim2.new(0, 0, 0.5, -6))
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -32, 1, 0),
		Font = Theme.FontSemibold,
		Text = "Activity",
		TextColor3 = Theme.TextSecondary,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})

	local closeBtn = new("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -14, 0, -1),
		Size = UDim2.new(0, 14, 0, 14),
		Text = "×",
		Font = Theme.FontBold,
		TextColor3 = Theme.TextDisabled,
		TextSize = 14,
		Parent = header,
	})

	local row = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 24),
		Size = UDim2.new(1, 0, 0, 30),
		Parent = card,
	})

	local fpsBox = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -4, 1, 0), Parent = row })
	renderIcon(fpsBox, "gauge", UDim2.new(0, 12, 0, 12), Theme.TextPrimary, UDim2.new(0, 0, 0, 1))
	local fpsLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, -3),
		Size = UDim2.new(1, -16, 0, 16),
		Font = Theme.FontBold,
		Text = "0",
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = fpsBox,
	})
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 13),
		Size = UDim2.new(1, -16, 0, 12),
		Font = Theme.Font,
		Text = "FPS",
		TextColor3 = Theme.TextDisabled,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = fpsBox,
	})

	local pingBox = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Parent = row })
	renderIcon(pingBox, "wifi", UDim2.new(0, 12, 0, 12), Theme.TextPrimary, UDim2.new(0, 0, 0, 1))
	local pingLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, -3),
		Size = UDim2.new(1, -16, 0, 16),
		Font = Theme.FontBold,
		Text = "0ms",
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pingBox,
	})
	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 13),
		Size = UDim2.new(1, -16, 0, 12),
		Font = Theme.Font,
		Text = "PING",
		TextColor3 = Theme.TextDisabled,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pingBox,
	})

	makeDraggable(card)

	local frameCount, lastClock = 0, os.clock()
	local fpsConn = registerConn(RunService.RenderStepped:Connect(function()
		frameCount += 1
		local now = os.clock()
		if now - lastClock >= 1 then
			local fps = math.floor(frameCount / (now - lastClock) + 0.5)
			fpsLabel.Text = tostring(fps)
			fpsLabel.TextColor3 = fps >= 45 and Theme.Good or (fps >= 25 and Theme.Warn or Theme.Bad)
			frameCount = 0
			lastClock = now
		end
	end))

	task.spawn(function()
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

-- ================================================================
-- WINDOW
-- ================================================================
local DEFAULT_BG_URL = "https://raw.githubusercontent.com/the-devnotes/NoirUi/master/bg_v1.jpg"

local function resolveImageAsset(source, imgLabel)
	if not source or source == "" then
		imgLabel.Image = ""
		imgLabel.Visible = false
		return
	end
	if source:sub(1, 7) == "http://" or source:sub(1, 8) == "https://" then
		if getcustomasset and writefile then
			task.spawn(function()
				local ok, data = pcall(function()
					return game:HttpGet(source)
				end)
				if ok and type(data) == "string" and #data > 0 then
					local fname = "noir_bg_cache.jpg"
					local ext = source:match("%.([%a%d]+)$")
					if ext then fname = "noir_bg_cache." .. ext:lower() end
					local wrote = pcall(writefile, fname, data)
					if wrote then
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

local function getResponsiveWindowSize()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	if isMobile then
		local w = math.clamp(math.floor(vp.X * 0.88), 320, 560)
		local h = math.clamp(math.floor(vp.Y * 0.82), 260, 420)
		return UDim2.new(0, w, 0, h), math.clamp(math.floor(w * 0.30), 116, 152)
	end
	local w = math.min(Theme.WindowSize.X.Offset, math.floor(vp.X * 0.9))
	local h = math.min(Theme.WindowSize.Y.Offset, math.floor(vp.Y * 0.85))
	return UDim2.new(0, w, 0, h), Theme.SidebarWidth
end

function NoirUI:CreateWindow(opts)
	opts = opts or {}

	local initialSize, sidebarWidth = getResponsiveWindowSize()
	if opts.Size then
		initialSize = opts.Size
	end

	local screenGui = registerGui(new("ScreenGui", {
		Name = "NoirUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = getScreenGuiParent(),
	}))

	local main = new("Frame", {
		Name = "Main",
		BackgroundColor3 = Theme.Background,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = initialSize,
		ClipsDescendants = true,
		Parent = screenGui,
	})
	corner(main, Theme.CornerRadiusLg)
	stroke(main, Theme.BorderLight, 1, 0.82)

	local topbar = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 48),
		ZIndex = 4,
		Parent = main,
	})
	corner(topbar, Theme.CornerRadiusLg)
	new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 0, 1, -14),
		Size = UDim2.new(1, 0, 0, 14),
		ZIndex = 4,
		Parent = topbar,
	})
	new("Frame", {
		BackgroundColor3 = Theme.Stroke,
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 5,
		Parent = topbar,
	})

	local sidebarBtn = new("TextButton", {
		Name = "SidebarToggle",
		BackgroundColor3 = Theme.BorderLight,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0.5, -14),
		Size = UDim2.new(0, 28, 0, 28),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = topbar,
	})
	corner(sidebarBtn, Theme.CornerRadiusSm)
	renderIcon(sidebarBtn, "menu", UDim2.new(0, 14, 0, 14), Theme.TextPrimary, UDim2.new(0.5, -7, 0.5, -7)).ZIndex = 6

	local defaultLogo = "rbxassetid://102269948329032"
	local windowIcon = opts.Icon or defaultLogo
	local titleX = 48
	if windowIcon then
		local logoInst = renderIcon(topbar, windowIcon, UDim2.new(0, 20, 0, 20), Theme.TextPrimary, UDim2.new(0, 48, 0.5, -10))
		logoInst.ZIndex = 5
		titleX = 76
	end

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, titleX, 0, 6),
		Size = UDim2.new(1, -(titleX + 86), 0, 18),
		Font = Theme.FontBold,
		Text = opts.Title or "NoirUI",
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = topbar,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, titleX, 0, 24),
		Size = UDim2.new(1, -(titleX + 86), 0, 14),
		Font = Theme.Font,
		Text = opts.SubTitle or "",
		TextColor3 = Theme.TextSecondary,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = topbar,
	})

	local closeBtn = new("TextButton", {
		BackgroundColor3 = Theme.BorderLight,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -40, 0.5, -14),
		Size = UDim2.new(0, 28, 0, 28),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = topbar,
	})
	corner(closeBtn, Theme.CornerRadiusSm)
	renderIcon(closeBtn, "close", UDim2.new(0, 11, 0, 11), Theme.TextPrimary, UDim2.new(0.5, -5.5, 0.5, -5.5)).ZIndex = 6

	local minimizeBtn = new("TextButton", {
		BackgroundColor3 = Theme.BorderLight,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -74, 0.5, -14),
		Size = UDim2.new(0, 28, 0, 28),
		Text = "−",
		Font = Theme.FontBold,
		TextColor3 = Theme.TextPrimary,
		TextSize = 15,
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = topbar,
	})
	corner(minimizeBtn, Theme.CornerRadiusSm)

	for _, tb in ipairs({ closeBtn, minimizeBtn }) do
		registerConn(tb.MouseEnter:Connect(function()
			tween(tb, { BackgroundTransparency = 0.88 }, Theme.TweenFast)
		end))
		registerConn(tb.MouseLeave:Connect(function()
			tween(tb, { BackgroundTransparency = 1 }, Theme.TweenFast)
		end))
	end

	makeDraggable(main, topbar)

	local sidebar = new("Frame", {
		Name = "Sidebar",
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 0, 0, 48),
		Size = UDim2.new(0, sidebarWidth, 1, -48),
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = main,
	})
	new("Frame", {
		BackgroundColor3 = Theme.Stroke,
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		ZIndex = 4,
		Parent = sidebar,
	})

	local tabList = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 10),
		Size = UDim2.new(1, 0, 1, -10),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ZIndex = 4,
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

	local body = new("Frame", {
		Name = "Body",
		BackgroundColor3 = Theme.Background,
		Position = UDim2.new(0, sidebarWidth, 0, 48),
		Size = UDim2.new(1, -sidebarWidth, 1, -48),
		ClipsDescendants = true,
		ZIndex = 1,
		Parent = main,
	})

	local bgSource = opts.BackgroundImage
	if bgSource == nil then
		bgSource = DEFAULT_BG_URL
	elseif bgSource == false then
		bgSource = ""
	end

	local bgImage = new("ImageLabel", {
		Name = "BodyBackground",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Image = "",
		ImageTransparency = opts.BackgroundImageTransparency or 0.42,
		Visible = false,
		ZIndex = 1,
		Parent = body,
	})
	resolveImageAsset(bgSource, bgImage)

	local sidebarOpen = opts.SidebarOpen ~= false
	local function applyLayout(animate)
		local targetSidebarW = sidebarOpen and sidebarWidth or 0
		local sSize = UDim2.new(0, targetSidebarW, 1, -48)
		local bPos = UDim2.new(0, targetSidebarW, 0, 48)
		local bSize = UDim2.new(1, -targetSidebarW, 1, -48)
		if animate then
			tween(sidebar, { Size = sSize })
			tween(body, { Position = bPos, Size = bSize })
		else
			sidebar.Size = sSize
			body.Position = bPos
			body.Size = bSize
		end
	end
	if not sidebarOpen then
		applyLayout(false)
	end

	local cam = workspace.CurrentCamera
	if cam then
		registerConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if not opts.Size then
				local newSize, newSidebarW = getResponsiveWindowSize()
				sidebarWidth = newSidebarW
				main.Size = newSize
				applyLayout(false)
			end
		end))
	end

	local window = setmetatable({
		ScreenGui = screenGui,
		Main = main,
		Sidebar = sidebar,
		TabBar = tabList,
		Body = body,
		BackgroundImage = bgImage,
		Tabs = {},
		_firstTab = true,
	}, NoirUI)

	function window:SetSidebarOpen(state)
		sidebarOpen = state and true or false
		applyLayout(true)
	end

	function window:ToggleSidebar()
		sidebarOpen = not sidebarOpen
		applyLayout(true)
	end

	function window:SetBackgroundImage(assetId, transparency)
		if transparency ~= nil then
			bgImage.ImageTransparency = transparency
		end
		if assetId and assetId ~= "" and assetId ~= false then
			resolveImageAsset(assetId, bgImage)
		else
			bgImage.Image = ""
			bgImage.Visible = false
		end
	end

	registerConn(sidebarBtn.Activated:Connect(function()
		sidebarOpen = not sidebarOpen
		applyLayout(true)
	end))
	registerConn(sidebarBtn.MouseEnter:Connect(function()
		tween(sidebarBtn, { BackgroundTransparency = 0.88 }, Theme.TweenFast)
	end))
	registerConn(sidebarBtn.MouseLeave:Connect(function()
		tween(sidebarBtn, { BackgroundTransparency = 1 }, Theme.TweenFast)
	end))

	local openBtn = new("TextButton", {
		Name = "NoirOpenButton",
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 18, 0.5, -23),
		Size = UDim2.new(0, 46, 0, 46),
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = screenGui,
	})
	local openCorner = corner(openBtn, UDim.new(1, 0))
	local openStroke = stroke(openBtn, Theme.Stroke, 1, 0.25)
	local openIcon = renderIcon(
		openBtn,
		windowIcon,
		UDim2.new(0, 34, 0, 34),
		Theme.TextPrimary,
		UDim2.new(0.5, -17, 0.5, -17)
	)
	if openIcon and openIcon:IsA("ImageLabel") then
		corner(openIcon, UDim.new(1, 0))
	end
	local openEnabled = true
	local openDraggable = true
	local minimized = false

	local function setMinimized(state)
		minimized = state and true or false
		main.Visible = not minimized
		openBtn.Visible = minimized and openEnabled
	end

	function window:SetVisible(v)
		setMinimized(not v)
	end

	function window:Toggle()
		setMinimized(not minimized)
	end

	function window:EditOpenButton(cfg)
		cfg = cfg or {}
		if cfg.Enabled ~= nil then
			openEnabled = cfg.Enabled and true or false
			openBtn.Visible = minimized and openEnabled
		end
		if cfg.Draggable ~= nil then
			openDraggable = cfg.Draggable and true or false
		end
		if cfg.Size then
			openBtn.Size = cfg.Size
		end
		if cfg.Position then
			openBtn.Position = cfg.Position
		end
		if cfg.CornerRadius then
			openCorner.CornerRadius = cfg.CornerRadius
		end
		if cfg.StrokeThickness then
			openStroke.Thickness = cfg.StrokeThickness
		end
		if cfg.Icon then
			if openIcon then openIcon:Destroy() end
			openIcon = renderIcon(
				openBtn,
				cfg.Icon,
				UDim2.new(0, 24, 0, 24),
				Theme.TextPrimary,
				UDim2.new(0.5, -12, 0.5, -12)
			)
		end
	end

	window.OpenButton = openBtn

	registerConn(openBtn.MouseEnter:Connect(function()
		tween(openBtn, { BackgroundColor3 = Theme.SurfaceAlt }, Theme.TweenFast)
	end))
	registerConn(openBtn.MouseLeave:Connect(function()
		tween(openBtn, { BackgroundColor3 = Theme.Surface }, Theme.TweenFast)
	end))

	local dragThreshold = 10
	local dragging, moved, dragInput, dragStart, startPos = false, false, nil, nil, nil
	registerConn(openBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = openBtn.Position
			local changedConn
			changedConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if dragging and not moved then
						setMinimized(false)
					end
					dragging = false
					if changedConn then changedConn:Disconnect() end
				end
			end)
		end
	end))
	registerConn(openBtn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))
	registerConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and openDraggable and input == dragInput then
			local delta = input.Position - dragStart
			if not moved and delta.Magnitude >= dragThreshold then
				moved = true
			end
			if moved then
				openBtn.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end
	end))

	if opts.ToggleKey then
		registerConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed and input.KeyCode == opts.ToggleKey then
				setMinimized(not minimized)
			end
		end))
	end

	registerConn(closeBtn.Activated:Connect(function()
		screenGui:Destroy()
	end))

	registerConn(minimizeBtn.Activated:Connect(function()
		setMinimized(true)
	end))

	return window
end

-- ================================================================
-- TAB
-- ================================================================
function NoirUI:CreateTab(opts)
	opts = opts or {}
	if type(opts) == "string" then
		opts = { Name = opts }
	end

	local btn = new("TextButton", {
		BackgroundColor3 = Theme.BorderLight,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
		Parent = self.TabBar,
	})
	corner(btn, Theme.CornerRadiusSm)

	local indicator = new("Frame", {
		Name = "ActiveIndicator",
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0.5, -8),
		Size = UDim2.new(0, 3, 0, 16),
		ZIndex = 5,
		Parent = btn,
	})
	corner(indicator, UDim.new(1, 0))

	local iconRef
	if opts.Icon then
		iconRef = renderIcon(btn, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextSecondary, UDim2.new(0, 12, 0.5, -8))
		iconRef.ZIndex = 5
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
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = btn,
	})

	local page = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Stroke,
		Visible = false,
		ZIndex = 2,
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

	local tab = setmetatable({
		Button = btn,
		Indicator = indicator,
		Label = label,
		Icon = iconRef,
		Page = page,
		Window = self,
		Sections = {},
	}, { __index = NoirUI })

	local function selectThisTab()
		for _, t in pairs(self.Tabs) do
			t.Page.Visible = false
			tween(t.Button, { BackgroundTransparency = 1 }, Theme.TweenFast)
			if t.Indicator then tween(t.Indicator, { BackgroundTransparency = 1 }, Theme.TweenFast) end
			if t.Label then t.Label.TextColor3 = Theme.TextSecondary end
			if t.Icon and t.Icon:IsA("ImageLabel") then t.Icon.ImageColor3 = Theme.TextSecondary end
		end
		page.Visible = true
		tween(btn, { BackgroundTransparency = 0.90 }, Theme.TweenFast)
		tween(indicator, { BackgroundTransparency = 0 }, Theme.TweenFast)
		label.TextColor3 = Theme.TextPrimary
		if iconRef and iconRef:IsA("ImageLabel") then
			iconRef.ImageColor3 = Theme.TextPrimary
		end
	end

	registerConn(btn.MouseEnter:Connect(function()
		if not page.Visible then
			tween(btn, { BackgroundTransparency = 0.95 }, Theme.TweenFast)
		end
	end))
	registerConn(btn.MouseLeave:Connect(function()
		if not page.Visible then
			tween(btn, { BackgroundTransparency = 1 }, Theme.TweenFast)
		end
	end))
	registerConn(btn.Activated:Connect(selectThisTab))

	table.insert(self.Tabs, tab)
	if self._firstTab then
		self._firstTab = false
		selectThisTab()
	end

	return tab
end

-- ================================================================
-- SECTION — pemisah visual di dalam tab, punya "Page" sendiri
-- ================================================================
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
		TextColor3 = Theme.TextSecondary,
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

-- ================================================================
-- COMPONENTS
-- ================================================================
function NoirUI:AddButton(opts)
	opts = opts or {}
	local card = new("TextButton", {
		BackgroundColor3 = Theme.Surface,
		BackgroundTransparency = Theme.CardTransparency,
		Size = UDim2.new(1, 0, 0, 42),
		AutoButtonColor = false,
		Text = "",
		Parent = self.Page,
	})
	corner(card)
	stroke(card, Theme.BorderLight, 1, Theme.StrokeTransparency)

	local xOffset = 14
	if opts.Icon then
		renderIcon(card, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextPrimary, UDim2.new(0, 14, 0.5, -8))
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
		BackgroundTransparency = Theme.CardTransparency,
		Size = UDim2.new(1, 0, 0, 42),
		Parent = self.Page,
	})
	corner(card)
	stroke(card, Theme.BorderLight, 1, Theme.StrokeTransparency)

	local xOffset = 14
	if opts.Icon then
		renderIcon(card, opts.Icon, UDim2.new(0, 16, 0, 16), Theme.TextPrimary, UDim2.new(0, 14, 0.5, -8))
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
		BackgroundTransparency = Theme.CardTransparency,
		Size = UDim2.new(1, 0, 0, 56),
		Parent = self.Page,
	})
	corner(card)
	stroke(card, Theme.BorderLight, 1, Theme.StrokeTransparency)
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
		BackgroundTransparency = Theme.CardTransparency,
		ClipsDescendants = true,
		Size = UDim2.new(1, 0, 0, 42),
		Parent = self.Page,
	})
	corner(card)
	stroke(card, Theme.BorderLight, 1, Theme.StrokeTransparency)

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

	renderIcon(head, "chevronDown", UDim2.new(0, 12, 0, 12), Theme.TextSecondary, UDim2.new(1, -26, 0.5, -6))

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
