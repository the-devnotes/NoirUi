local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/14bc1ee/NoirUI.luau"))()

local Window = NoirUI:CreateWindow({
	Title = "Clipper Hub",
	SubTitle = "Component Preview",
	ToggleKey = Enum.KeyCode.RightShift,
	StatsHUD = true,
})

local Preview = Window:CreateTab("Components", "misc")

Preview:AddLabel("Cards & Layout")
Preview:AddHeaderCard({
	Title = "Header Card",
	SubTitle = "Brand icon, title & subtitle row",
})
Preview:AddSocialCard({
	Title = "Social Card",
	SubTitle = "Copy-to-clipboard action with feedback",
	Icon = "link",
	Link = "https://discord.gg/qvbU2m8Bvk",
	ButtonText = "Copy",
})
local sampleStats = Preview:AddStatRow({
	{ Title = "STAT A", Value = "128", Icon = "activity" },
	{ Title = "STAT B", Value = "99%", Icon = "gauge" },
}, 62)
Preview:AddActionRow({
	{
		Title = "Action One",
		Icon = "refresh",
		Callback = function()
			sampleStats[1].Set(tostring(math.random(100, 999)))
			Window:Notify("ActionRow", "Updated STAT A.", 2)
		end,
	},
	{
		Title = "Action Two",
		Icon = "server",
		Callback = function()
			Window:Notify("ActionRow", "Action Two triggered.", 2)
		end,
	},
})

Preview:AddLabel("Buttons & Toggles")
Preview:AddButton("Standard Button", function()
	Window:Notify("Button", "Standard button clicked.", 2)
end)
Preview:AddToggle("Standard Toggle", false, function(state)
	Window:Notify("Toggle", "State: " .. tostring(state), 2)
end, "PreviewToggle")
Preview:AddSettingToggle({
	Title = "Setting Toggle Card",
	Desc = "Card row with icon, title, subtitle & switch",
	Icon = "shield",
	Default = true,
	Flag = "PreviewSettingToggle",
	Callback = function(state)
		Window:Notify("SettingToggle", "State: " .. tostring(state), 2)
	end,
})

Preview:AddLabel("Sliders & Selection")
Preview:AddSlider("Speed Slider", 0, 100, 50, function(val)
	print("[Preview] Slider:", val)
end, "PreviewSlider")
Preview:AddDropdown("Mode Dropdown", { "Balanced", "Performance", "Minimal" }, "Balanced", function(val)
	Window:Notify("Dropdown", "Selected: " .. tostring(val), 2)
end, "PreviewDropdown")

Preview:AddLabel("Inputs & Keybinds")
Preview:AddInput("Text Input", "Type something...", function(text, enter)
	if enter and text ~= "" then
		Window:Notify("Input", text, 2.5)
	end
end, "PreviewInput")
Preview:AddKeybind("Sample Keybind", Enum.KeyCode.F, function()
	Window:Notify("Keybind", "Pressed sample keybind.", 2)
end, "PreviewKeybind")
Preview:AddColorPicker("Accent Picker", Color3.fromRGB(255, 255, 255), function(col)
	print("[Preview] Color:", col)
end, "PreviewColor")

Preview:AddLabel("Utilities")
Preview:AddButton("Print Flags to Console", function()
	local count = 0
	for k, v in pairs(NoirUI.Flags) do
		count = count + 1
		print("[Flag]", k, "=", v)
	end
	Window:Notify("Flags", "Printed " .. tostring(count) .. " flag(s).", 2.5)
end)
