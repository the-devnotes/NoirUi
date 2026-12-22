local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/de04fcf/NoirUI.luau"))()

local Window = NoirUI:CreateWindow({
	Title = "Clipper Hub",
	SubTitle = "Component Preview",
	ToggleKey = Enum.KeyCode.RightShift,
	StatsHUD = true,
})

local Preview = Window:CreateTab("Components", "misc")

Preview:AddLabel("Cards")
Preview:AddSettingToggle({
	Title = "Setting Toggle Card",
	Desc = "Icon box, title, description & switch",
	Icon = "shield",
	Default = true,
	Flag = "PreviewSettingToggle",
	Callback = function(state)
		Window:Notify("SettingToggle", "State: " .. tostring(state), 2)
	end,
})
Preview:AddButton({
	Title = "Action Button Card",
	Desc = "Consistent Settings-style button with icon",
	Icon = "cpu",
	Callback = function()
		Window:Notify("Button", "Action button clicked.", 2)
	end,
})
Preview:AddSocialCard({
	Title = "Social Card",
	SubTitle = "Copy-to-clipboard with feedback",
	Icon = "link",
	Link = "https://discord.gg/qvbU2m8Bvk",
	ButtonText = "Copy",
})
local sampleStats = Preview:AddStatRow({
	{ Title = "STAT A", Value = "128", Icon = "activity" },
	{ Title = "STAT B", Value = "99%", Icon = "gauge" },
}, 62)

Preview:AddLabel("Controls")
Preview:AddButton("Standard Button", function()
	sampleStats[1].Set(tostring(math.random(100, 999)))
	Window:Notify("Button", "Updated STAT A.", 2)
end)
Preview:AddToggle("Standard Toggle", false, function(state)
	Window:Notify("Toggle", "State: " .. tostring(state), 2)
end, "PreviewToggle")
Preview:AddSlider("Speed Slider", 0, 100, 50, function(val)
	print("[Preview] Slider:", val)
end, "PreviewSlider")
Preview:AddDropdown("Mode Dropdown", { "Balanced", "Performance", "Minimal" }, "Balanced", function(val)
	Window:Notify("Dropdown", "Selected: " .. tostring(val), 2)
end, "PreviewDropdown")

Preview:AddLabel("Inputs")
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
