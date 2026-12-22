--[[
	NoirUI — custom UI library (black & white minimal theme)
	Dibuat sebagai alternatif WindUI, API style mirip tapi tema sendiri.

	Pemakaian dasar:
		local NoirUI = loadstring(game:HttpGet("URL_RAW_KAMU"))()
		local Window = NoirUI:CreateWindow({ Title = "ClipperHub" })
		local Tab = Window:CreateTab("Main")
		Tab:AddButton({ Title = "Klik Aku", Callback = function() end })

	Catatan konsistensi (selaras dengan agent.md ClipperHub kamu):
		- Tanpa komentar inline berlebihan di kode yang di-generate untuk user akhir
		  (file ini sendiri boleh ada komentar karena ini library, bukan output script).
		- Semua warna HARUS diambil dari tabel Theme, jangan hardcode warna baru.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local NoirUI = {}
NoirUI.__index = NoirUI

-- ============================================================
-- THEME — satu-satunya sumber warna. Jangan hardcode di luar sini.
-- ============================================================
local Theme = {
	Background      = Color3.fromRGB(10, 10, 10),   -- hitam utama
	Surface         = Color3.fromRGB(18, 18, 18),   -- panel/card
	SurfaceAlt      = Color3.fromRGB(26, 26, 26),   -- hover/alt panel
	Stroke          = Color3.fromRGB(40, 40, 40),   -- border tipis
	Accent          = Color3.fromRGB(235, 235, 235),-- putih untuk aksen (toggle aktif, dll)
	AccentDim       = Color3.fromRGB(160, 160, 160),
	TextPrimary     = Color3.fromRGB(240, 240, 240),
	TextSecondary   = Color3.fromRGB(150, 150, 150),
	TextDisabled    = Color3.fromRGB(80, 80, 80),
	Error           = Color3.fromRGB(220, 90, 90),
	Success         = Color3.fromRGB(230, 230, 230), -- tetap monokrom, bedakan via ikon/teks

	Font            = Enum.Font.Gotham,
	FontBold        = Enum.Font.GothamBold,
	FontSemibold    = Enum.Font.GothamSemibold,

	CornerRadius    = UDim.new(0, 8),
	CornerRadiusSm  = UDim.new(0, 6),
	StrokeThickness = 1,

	TweenInfo       = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

NoirUI.Theme = Theme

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

	local pad = new("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
		Parent = card,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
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
-- WINDOW
-- ============================================================
function NoirUI:CreateWindow(opts)
	opts = opts or {}

	local screenGui = new("ScreenGui", {
		Name = "NoirUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = (gethui and gethui()) or game:GetService("CoreGui"),
	})

	local main = new("Frame", {
		Name = "Main",
		BackgroundColor3 = Theme.Background,
		Position = UDim2.new(0.5, -260, 0.5, -170),
		Size = UDim2.new(0, 520, 0, 340),
		Parent = screenGui,
	})
	corner(main)
	stroke(main)

	local topbar = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 44),
		Parent = main,
	})
	corner(topbar)

	new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 0, 1, -8),
		Size = UDim2.new(1, 0, 0, 8),
		Parent = topbar,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -90, 1, 0),
		Font = Theme.FontBold,
		Text = opts.Title or "NoirUI",
		TextColor3 = Theme.TextPrimary,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	if opts.SubTitle then
		new("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 16, 0, 20),
			Size = UDim2.new(1, -90, 0, 16),
			Font = Theme.Font,
			Text = opts.SubTitle,
			TextColor3 = Theme.TextSecondary,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = topbar,
		})
	end

	local closeBtn = new("TextButton", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Position = UDim2.new(1, -40, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		Font = Theme.FontBold,
		Text = "×",
		TextColor3 = Theme.TextPrimary,
		TextSize = 16,
		Parent = topbar,
	})
	corner(closeBtn, Theme.CornerRadiusSm)

	local minimizeBtn = new("TextButton", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Position = UDim2.new(1, -72, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		Font = Theme.FontBold,
		Text = "—",
		TextColor3 = Theme.TextPrimary,
		TextSize = 14,
		Parent = topbar,
	})
	corner(minimizeBtn, Theme.CornerRadiusSm)

	makeDraggable(main, topbar)

	local tabBar = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Position = UDim2.new(0, 0, 0, 44),
		Size = UDim2.new(0, 130, 1, -44),
		Parent = main,
	})

	local tabList = new("UIListLayout", {
		Parent = tabBar,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	new("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
		Parent = tabBar,
	})

	local body = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 130, 0, 44),
		Size = UDim2.new(1, -130, 1, -44),
		Parent = main,
	})

	local window = setmetatable({
		ScreenGui = screenGui,
		Main = main,
		TabBar = tabBar,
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
		tween(main, { Size = minimized and UDim2.new(0, 520, 0, 44) or UDim2.new(0, 520, 0, 340) })
		tabBar.Visible = not minimized
		body.Visible = not minimized
	end)

	return window
end

-- ============================================================
-- TAB
-- ============================================================
function NoirUI:CreateTab(name, iconText)
	local btn = new("TextButton", {
		BackgroundColor3 = Theme.SurfaceAlt,
		Size = UDim2.new(1, 0, 0, 34),
		Font = Theme.FontSemibold,
		Text = (iconText and (iconText .. "  ") or "") .. name,
		TextColor3 = Theme.TextSecondary,
		TextSize = 13,
		AutoButtonColor = false,
		Parent = self.TabBar,
	})
	corner(btn, Theme.CornerRadiusSm)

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
		PaddingTop = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
		Parent = page,
	})
	new("UIListLayout", {
		Parent = page,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local tab = setmetatable({ Button = btn, Page = page, Window = self }, { __index = NoirUI })

	local function selectThisTab()
		for _, t in pairs(self.Tabs) do
			t.Page.Visible = false
			t.Button.BackgroundColor3 = Theme.SurfaceAlt
			t.Button.TextColor3 = Theme.TextSecondary
		end
		page.Visible = true
		btn.BackgroundColor3 = Theme.Accent
		btn.TextColor3 = Theme.Background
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
-- COMPONENTS (dipanggil dari Tab)
-- ============================================================
local function sectionLabel(parent, title)
	if not title then return end
	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Font = Theme.FontSemibold,
		Text = title,
		TextColor3 = Theme.TextSecondary,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

function NoirUI:AddButton(opts)
	opts = opts or {}
	local card = new("TextButton", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 40),
		AutoButtonColor = false,
		Text = "",
		Parent = self.Page,
	})
	corner(card)
	stroke(card)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -28, 1, 0),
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
		tween(card, { BackgroundColor3 = Theme.Accent }, TweenInfo.new(0.08))
		task.delay(0.1, function()
			if card.Parent then tween(card, { BackgroundColor3 = Theme.SurfaceAlt }) end
		end)
		if opts.Callback then
			task.spawn(opts.Callback)
		end
	end)

	return card
end

function NoirUI:AddToggle(opts)
	opts = opts or {}
	local state = opts.Default or false

	local card = new("Frame", {
		BackgroundColor3 = Theme.Surface,
		Size = UDim2.new(1, 0, 0, 40),
		Parent = self.Page,
	})
	corner(card)
	stroke(card)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -70, 1, 0),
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
		Set = function(_, v)
			state = v
			render()
		end,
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
		Size = UDim2.new(1, 0, 0, 54),
		Parent = self.Page,
	})
	corner(card)
	stroke(card)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
		Parent = card,
	})

	local label = new("TextLabel", {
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
		Position = UDim2.new(0, 0, 0, 30),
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
		Set = function(_, v)
			setFromX((v - min) / (max - min))
		end,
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
		Size = UDim2.new(1, 0, 0, 40),
		Parent = self.Page,
	})
	corner(card)
	stroke(card)

	local head = new("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -40, 0, 40),
		Font = Theme.FontSemibold,
		Text = opts.Title or "Dropdown",
		TextColor3 = Theme.TextPrimary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	})

	local valueLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -140, 0, 0),
		Size = UDim2.new(0, 110, 0, 40),
		Font = Theme.Font,
		Text = tostring(selected or "—"),
		TextColor3 = Theme.TextSecondary,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = head,
	})

	local list = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 40),
		Size = UDim2.new(1, 0, 0, #items * 30),
		Parent = card,
	})
	new("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = list })

	local open = false
	local function setOpen(v)
		open = v
		tween(card, { Size = UDim2.new(1, 0, 0, open and (40 + #items * 30 + 6) or 40) })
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

	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)

	return {
		Set = function(_, v)
			selected = v
			valueLabel.Text = tostring(v)
		end,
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

function NoirUI:AddSection(title)
	sectionLabel(self.Page, title)
end

return NoirUI
