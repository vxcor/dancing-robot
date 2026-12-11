-- HUDLayout: scales the HUD groups to the screen, lifts the action bar above the phone
-- controls in portrait, and hides extras on short phone landscape.
local hud = script.Parent
local cam = workspace.CurrentCamera
while not cam do
	task.wait()
	cam = workspace.CurrentCamera
end

local SCALED = { "LeftStack", "RightStack", "MenuColumn", "ActionBar", "EventBanner", "Quests" }
local EXTRAS = { "Quests", "EventBanner" }

-- default offsets (landscape); portrait lifts the bar above the thumbstick and jump button
local BAR_LANDSCAPE = UDim2.new(0.5, 0, 1, -16)
local BAR_PORTRAIT = UDim2.new(0.5, 0, 1, -130)
local EVENTS_LANDSCAPE = UDim2.new(0.5, 0, 1, -126)
local EVENTS_PORTRAIT = UDim2.new(0.5, 0, 1, -220)

local function scaleObject(group)
	local s = group:FindFirstChildOfClass("UIScale")
	if not s then
		s = Instance.new("UIScale")
		s.Parent = group
	end
	return s
end

local function apply()
	local v = cam.ViewportSize
	local factor = math.clamp(math.min(v.X / 960, v.Y / 720), 0.7, 1.1)
	for _, name in ipairs(SCALED) do
		local group = hud:FindFirstChild(name)
		if group then
			scaleObject(group).Scale = factor
		end
	end

	local portrait = v.Y > v.X
	local bar = hud:FindFirstChild("ActionBar")
	local events = hud:FindFirstChild("EventBanner")
	if bar then
		bar.Position = portrait and BAR_PORTRAIT or BAR_LANDSCAPE
	end
	if events then
		events.Position = portrait and EVENTS_PORTRAIT or EVENTS_LANDSCAPE
	end

	local shortPhone = v.Y < 450
	for _, name in ipairs(EXTRAS) do
		local group = hud:FindFirstChild(name)
		if group then
			group.Visible = not shortPhone
		end
	end
end

apply()
cam:GetPropertyChangedSignal("ViewportSize"):Connect(apply)
