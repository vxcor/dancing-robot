-- JuicyButtons: every button tagged "Juicy" sinks 4 px on press and springs back on release.
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local PRESS = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local RELEASE = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function bind(button)
	if not button:IsA("GuiButton") or button:GetAttribute("JuicyBound") then
		return
	end
	button:SetAttribute("JuicyBound", true)
	local base = button.Position
	local function press()
		TweenService:Create(button, PRESS, { Position = base + UDim2.fromOffset(0, 4) }):Play()
	end
	local function release()
		TweenService:Create(button, RELEASE, { Position = base }):Play()
	end
	button.MouseButton1Down:Connect(press)
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
end

for _, button in ipairs(CollectionService:GetTagged("Juicy")) do
	bind(button)
end
CollectionService:GetInstanceAddedSignal("Juicy"):Connect(bind)
