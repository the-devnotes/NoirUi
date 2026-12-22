--[[
	TEMPLATE SIAP PAKAI — NoirUI
	================================================================
	Copy-paste file ini, ganti URL loadstring, lalu edit bagian
	"ISI SCRIPT KAMU DI SINI" sesuai kebutuhan.

	Supaya Icon di bawah betulan tampil, HANYA pakai key yang ada di
	daftar ini (sudah dijamin ada, lihat NoirUI_v3.luau -> Icons/Glyphs):

		Asset Roblox asli (ImageLabel):
			"home", "settings", "play", "close", "minus",
			"chevronDown", "search", "chat", "backpack",
			"report", "friends", "leaderboard"

		Glyph unicode (selalu tampil, fallback aman):
			"activity", "gauge", "wifi", "bolt", "shield", "info", "dot"
]]

-- ============================================================
-- 1. LOAD LIBRARY
-- ============================================================
local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()

-- ============================================================
-- 2. SPLASH SCREEN (opsional, tampil dulu sebelum window utama)
-- ============================================================
NoirUI:Splash({
	Title = "Clipper Hub",
	SubTitle = "Memuat script...",
	Duration = 1.2,
	OnComplete = function()
		local Window = NoirUI:CreateWindow({
			Title = "Clipper Hub",
			SubTitle = "Noir Theme",
			Icon = "rbxassetid://102269948329032",
			ToggleKey = Enum.KeyCode.RightShift,
		})

		Window:EditOpenButton({
			Icon = "rbxassetid://102269948329032",
			CornerRadius = UDim.new(1, 0),
			Draggable = true,
		})

		-- ========================================================
		-- 3. TAB + SECTION
		-- ========================================================
		local MainTab = Window:CreateTab({ Name = "Main", Icon = "home" })
		local SettingsTab = Window:CreateTab({ Name = "Settings", Icon = "settings" })

		local ActionSection = MainTab:AddSection("Aksi Utama")
		local InfoSection = MainTab:AddSection("Informasi")

		-- ---------------- ISI SCRIPT KAMU DI SINI ----------------

		ActionSection:AddButton({
			Title = "Jalankan Script",
			Icon = "play",
			Callback = function()
				NoirUI:Notify({
					Title = "Berhasil",
					Content = "Script sudah dijalankan.",
					Icon = "bolt",
					Duration = 3,
				})
			end,
		})

		ActionSection:AddToggle({
			Title = "Auto Farm",
			Icon = "bolt",
			Default = false,
			Callback = function(state)
				print("Auto Farm:", state)
			end,
		})

		ActionSection:AddSlider({
			Title = "Kecepatan",
			Min = 1,
			Max = 100,
			Default = 20,
			Callback = function(value)
				print("Kecepatan:", value)
			end,
		})

		ActionSection:AddDropdown({
			Title = "Mode",
			Items = { "Easy", "Normal", "Hard" },
			Default = "Normal",
			Callback = function(value)
				print("Mode dipilih:", value)
			end,
		})

		InfoSection:AddLabel("Dibuat dengan NoirUI — tema hitam-putih minimal.")

		local SettingsSection = SettingsTab:AddSection("Preferensi")
		SettingsSection:AddToggle({
			Title = "Tampilkan Activity Monitor",
			Default = true,
			Callback = function(state)
				if state then
					_G.NoirActivityMonitor = NoirUI:CreateActivityMonitor()
				elseif _G.NoirActivityMonitor then
					_G.NoirActivityMonitor.Destroy()
					_G.NoirActivityMonitor = nil
				end
			end,
		})

		-- ---------------- AKHIR BAGIAN SCRIPT KAMU ----------------

		-- ========================================================
		-- 4. ACTIVITY MONITOR (floating, FPS + Ping) — opsional default ON
		-- ========================================================
		_G.NoirActivityMonitor = NoirUI:CreateActivityMonitor()
	end,
})
