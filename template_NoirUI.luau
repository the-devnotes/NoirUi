local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()

local Window = NoirUI:CreateWindow({
	Title = "Clipper Hub",
	SubTitle = "v2.0",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:CreateTab("Home", "home")
Home:AddLabel("Welcome")
Home:AddButton("Say Hello", function()
	Window:Notify("Hai!", "Button berhasil ditekan.", 3)
end)

local PlayerTab = Window:CreateTab("Player", "player")
PlayerTab:AddLabel("Movement")
PlayerTab:AddSlider("WalkSpeed", 16, 200, 16, function(value)
	local char = game.Players.LocalPlayer.Character
	if char and char:FindFirstChild("Humanoid") then
		char.Humanoid.WalkSpeed = value
	end
end, "WalkSpeedFlag")

PlayerTab:AddToggle("Infinite Jump", false, function(state)
	print("Infinite Jump:", state)
end, "InfJumpFlag")

local Visual = Window:CreateTab("Visual", "visual")
Visual:AddLabel("ESP")
Visual:AddColorPicker("ESP Color", Color3.fromRGB(255, 255, 255), function(color)
	print("ESP Color:", color)
end, "ESPColorFlag")

Visual:AddDropdown("ESP Mode", { "Box", "Highlight", "Skeleton" }, "Box", function(selected)
	print("ESP Mode:", selected)
end, "ESPModeFlag")

local Misc = Window:CreateTab("Misc", "misc")
Misc:AddInput("Custom Command", "Ketik sesuatu...", function(text, enterPressed)
	print("Input:", text, enterPressed)
end, "CustomCmdFlag")

Misc:AddKeybind("Toggle Hub", Enum.KeyCode.RightShift, function()
	Window:Toggle()
end, "ToggleKeyFlag")

local Settings = Window:CreateTab("Settings", "settings")
Settings:AddLabel("Config")
Settings:AddButton("Print All Flags", function()
	for k, v in pairs(NoirUI.Flags) do
		print(k, "=", v)
	end
end)
