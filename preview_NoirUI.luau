local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/4b2d39c/NoirUI.luau"))()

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
	Desc = "Icon box, title, subtitle & switch",
	Icon = "shield",
	Default = true,
	Flag = "PreviewSettingToggle",
	Callback = function(state)
		Window:Notify("SettingToggle", "State: " .. tostring(state), 2)
	end,
})
Preview:AddButton({
	Title = "Action Button Card",
	Desc = "Click to trigger callback action",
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

Preview:AddLabel("Controls")
Preview:AddDropdown({
	Title = "Mode Dropdown",
	Desc = "Smooth inline expanding selector",
	Icon = "misc",
	Options = { "Balanced", "Performance", "Minimal" },
	Default = "Balanced",
	Flag = "PreviewDropdown",
	Callback = function(val)
		Window:Notify("Dropdown", "Selected: " .. tostring(val), 2)
	end,
})
Preview:AddMultiDropdown({
	Title = "Filters MultiDropdown",
	Desc = "Select multiple options inline",
	Icon = "script",
	Options = { "Common", "Rare", "Epic", "Legendary" },
	Default = { "Rare", "Legendary" },
	Flag = "PreviewMultiDropdown",
	Callback = function(vals)
		Window:Notify("MultiDropdown", tostring(#vals) .. " selected", 2)
	end,
})
local AdvSec = Preview:AddSection({
	Title = "Collapsible Section",
	Desc = "Standard 56px card with expand toggle",
	Icon = "settings",
	DefaultOpen = false,
})
AdvSec:Add(function(s)
	s:AddButton({
		Title = "Open Confirm Dialog",
		Desc = "Test monochrome confirmation modal",
		Icon = "shield",
		Callback = function()
			Window:Dialog({
				Title = "Confirm Action",
				Desc = "Are you sure you want to continue with this demo action?",
				ConfirmText = "Continue",
				CancelText = "Cancel",
				OnConfirm = function()
					Window:Notify("Dialog", "Confirmed!", 2)
				end,
			})
		end,
	})
end)
Preview:AddSlider("Speed Slider", 0, 100, 50, function(val)
	print("[Preview] Slider:", val)
end, "PreviewSlider")

Preview:AddLabel("Inputs")
Preview:AddInput({
	Title = "Text Input",
	Desc = "Custom string or command value",
	Icon = "script",
	Placeholder = "Type here...",
	Flag = "PreviewInput",
	Callback = function(text, enter)
		if enter and text ~= "" then
			Window:Notify("Input", text, 2.5)
		end
	end,
})
Preview:AddKeybind({
	Title = "Sample Keybind",
	Desc = "Click keycap to rebind hotkey",
	Icon = "settings",
	Default = Enum.KeyCode.F,
	Flag = "PreviewKeybind",
	Callback = function()
		Window:Notify("Keybind", "Pressed sample keybind.", 2)
	end,
})
Preview:AddColorPicker({
	Title = "Accent Color",
	Desc = "Adjust RGB color channels",
	Icon = "visual",
	Default = Color3.fromRGB(255, 255, 255),
	Flag = "PreviewColor",
	Callback = function(col)
		print("[Preview] Color:", col)
	end,
})
