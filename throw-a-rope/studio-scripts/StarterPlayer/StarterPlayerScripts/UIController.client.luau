-- UIController: opens and closes the HUD panels with a short pop animation.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local hud = gui:WaitForChild("HUD")
local panels = gui:WaitForChild("Panels")

local OPEN = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local HIDDEN_SCALE = 0.85

local running = {}

local function scaleOf(win)
	local s = win:FindFirstChildOfClass("UIScale")
	if not s then
		s = Instance.new("UIScale")
		s.Parent = win
	end
	return s
end

local function play(win, info, goal)
	if running[win] then
		running[win]:Cancel()
	end
	local tween = TweenService:Create(scaleOf(win), info, goal)
	running[win] = tween
	tween:Play()
	return tween
end

local function close(win)
	if not win.Visible then
		return
	end
	local tween = play(win, CLOSE, { Scale = HIDDEN_SCALE })
	tween.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed then
			win.Visible = false
		end
	end)
end

local function open(win)
	for _, other in ipairs(panels:GetChildren()) do
		if other:IsA("GuiObject") and other ~= win and other.Visible then
			close(other)
		end
	end
	win.Visible = true
	scaleOf(win).Scale = HIDDEN_SCALE
	play(win, OPEN, { Scale = 1 })
end

local function toggle(name)
	local win = panels:FindFirstChild(name)
	if not win then
		return
	end
	if win.Visible then
		close(win)
	else
		open(win)
	end
end

for _, win in ipairs(panels:GetChildren()) do
	local button = win:FindFirstChild("Header") and win.Header:FindFirstChild("Close")
	if button then
		button.Activated:Connect(function()
			close(win)
		end)
	end
end

hud:FindFirstChild("IndexButton", true).Activated:Connect(function()
	toggle("Index")
end)
hud:FindFirstChild("UnitsButton", true).Activated:Connect(function()
	toggle("Units")
end)
hud:FindFirstChild("BackpackButton", true).Activated:Connect(function()
	toggle("Backpack")
end)
hud:FindFirstChild("HomeButton", true).Activated:Connect(function()
	print("[TAR] Home pressed (not wired yet)")
end)
hud:FindFirstChild("HubButton", true).Activated:Connect(function()
	print("[TAR] Hub pressed (not wired yet)")
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or input.KeyCode ~= Enum.KeyCode.Escape then
		return
	end
	for _, win in ipairs(panels:GetChildren()) do
		if win:IsA("GuiObject") and win.Visible then
			close(win)
		end
	end
end)
