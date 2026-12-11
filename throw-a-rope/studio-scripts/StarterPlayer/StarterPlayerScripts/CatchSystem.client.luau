-- CatchSystem: spawns placeholder units on the track, runs the osu-style catch and reports each catch to the server.
-- The catch runs on the client. GameServer validates each claim and owns the backpack and cash.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Config = require(RS:WaitForChild("Config"))
local template = RS:WaitForChild("CreatureTemplate")
local req = RS:WaitForChild("CatchRequest")
local tapBind = RS:WaitForChild("CatchTap")
local claim = RS:WaitForChild("Remotes"):WaitForChild("CatchClaim")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local panels = gui:WaitForChild("Panels")
local catchGui = gui:WaitForChild("CatchMinigame")
local eventBanner = gui:WaitForChild("HUD"):WaitForChild("EventBanner")
local root = catchGui:WaitForChild("Root")
local ring = root:WaitForChild("ApproachRing")
local prompt = root:WaitForChild("Prompt")
local progress = root:WaitForChild("Progress")
local result = root:WaitForChild("Result")

local trackFolder = Workspace:WaitForChild("ThrowARope_Map"):WaitForChild("Track")

local SPAWN_EVERY = 5 -- seconds between spawns
local MAX_ALIVE = 8
local DESPAWN_AFTER = 45
local RING_TIME = 1.1 -- seconds for the ring to close onto the target
local GOOD_WIN = 0.2 -- +-seconds around the perfect moment
local PERFECT_WIN = 0.09
local ROUNDS = 4
local HITS_NEEDED = 3

local GOLD = Color3.fromRGB(255, 215, 80)
local GREEN = Color3.fromRGB(120, 255, 120)
local RED = Color3.fromRGB(255, 90, 90)
local PINK = Color3.fromRGB(255, 120, 200)
local WHITE = Color3.new(1, 1, 1)

local alive = {}
local busy = false

local function rollRarity()
	local r = math.random() * 100
	local acc = 0
	for _, rar in ipairs(Config.Rarities) do
		acc += rar.Chance
		if r <= acc then
			return rar
		end
	end
	return Config.Rarities[1]
end

local function removeCreature(c)
	for i, v in ipairs(alive) do
		if v == c then
			table.remove(alive, i)
			break
		end
	end
	if c.Parent then
		c:Destroy()
	end
end

local function nearbySpawns()
	local out = {}
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return out
	end
	for _, sp in ipairs(trackFolder:GetDescendants()) do
		if sp.Name == "CatchSpawn" and sp:IsA("BasePart") then
			if math.abs(sp.Position.Z - hrp.Position.Z) < 260 then
				table.insert(out, sp)
			end
		end
	end
	return out
end

local function spawnCreature()
	if #alive >= MAX_ALIVE then
		return
	end
	local spawns = nearbySpawns()
	if #spawns == 0 then
		return
	end
	local sp = spawns[math.random(#spawns)]
	local rar = rollRarity()

	local c = template:Clone()
	c.Name = "Creature"
	c:SetAttribute("Rarity", rar.Name)
	c.Body.Color = rar.Color
	c.Head.NameTag.Text.Text = rar.Name
	c.Head.NameTag.Text.TextColor3 = rar.Color
	c:PivotTo(CFrame.new(sp.Position.X, 3.92, sp.Position.Z)) -- feet on road top (0.5) + 0.02
	c.Parent = Workspace

	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = "Catch"
	pp.ObjectText = rar.Name
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 14
	pp.RequiresLineOfSight = false
	pp.Parent = c.Head
	pp.Triggered:Connect(function()
		req:Fire(c)
	end)

	table.insert(alive, c)
	task.delay(DESPAWN_AFTER, function()
		if c.Parent and c:GetAttribute("Caught") ~= true then
			removeCreature(c)
		end
	end)
end

local function pop(obj)
	local s = obj:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", obj)
	s.Scale = 0.6
	TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- one osu-style session: ROUNDS rings close onto the target, tap as the ring meets it
local function runMinigame()
	root.Visible = true
	result.Visible = true
	result.Text = ""
	local hits = 0
	for round = 1, ROUNDS do
		prompt.Text = "TAP!"
		prompt.TextColor3 = WHITE
		progress.Text = round .. " / " .. ROUNDS .. "   HITS " .. hits
		ring.Size = UDim2.fromScale(0.8, 0.8)

		local tStart = os.clock()
		local tapAt = nil
		local conn = UIS.InputBegan:Connect(function(input, gp)
			if gp or tapAt then
				return
			end
			local ut = input.UserInputType
			if
				ut == Enum.UserInputType.MouseButton1
				or ut == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.Space
				or input.KeyCode == Enum.KeyCode.ButtonA
			then
				tapAt = os.clock()
			end
		end)

		local tapConn = tapBind.Event:Connect(function()
			if not tapAt then
				tapAt = os.clock()
			end
		end)
		local tw = TweenService:Create(
			ring,
			TweenInfo.new(RING_TIME, Enum.EasingStyle.Linear),
			{ Size = UDim2.fromScale(0.36, 0.36) }
		)
		tw:Play()
		task.wait(RING_TIME + GOOD_WIN + 0.1)
		conn:Disconnect()
		tapConn:Disconnect()
		tw:Cancel()

		local grade, color = "MISS", RED
		if tapAt then
			local dt = math.abs((tapAt - tStart) - RING_TIME)
			if dt <= PERFECT_WIN then
				grade, color = "PERFECT", PINK
			elseif dt <= GOOD_WIN then
				grade, color = "GOOD", GREEN
			end
		end
		if grade ~= "MISS" then
			hits += 1
		end
		prompt.Text = grade
		prompt.TextColor3 = color
		pop(prompt)
		task.wait(0.5)
	end

	local success = hits >= HITS_NEEDED
	result.Text = success and "CAUGHT!" or "ESCAPED"
	result.TextColor3 = success and GOLD or RED
	pop(result)
	task.wait(0.9)
	result.TextColor3 = GOLD
	root.Visible = false
	result.Visible = false
	return success
end

local function startCatch(c)
	if busy or not c or not c.Parent then
		return
	end
	busy = true
	-- the event strip would sit under the minigame's progress bar, so hide it while playing
	local bannerWas = eventBanner.Visible
	eventBanner.Visible = false
	local ok, success = pcall(runMinigame)
	eventBanner.Visible = bannerWas
	busy = false
	if not c.Parent then
		return
	end

	local start = c:GetPivot()
	local t0 = os.clock()
	if ok and success then
		c:SetAttribute("Caught", true)
		claim:FireServer()

		-- caught: rise up and fade (stand-in for the trip into the backpack)
		local goal = start * CFrame.new(0, 14, 0)
		while os.clock() - t0 < 0.8 do
			local a = (os.clock() - t0) / 0.8
			c:PivotTo(start:Lerp(goal, a))
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Transparency = a
				end
			end
			task.wait()
		end
	else
		-- escaped: run off to the side and fade
		while os.clock() - t0 < 1.0 do
			local a = os.clock() - t0
			c:PivotTo(start * CFrame.new(-a * 15, 0, 0))
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Transparency = a
				end
			end
			task.wait()
		end
	end
	removeCreature(c)
end

req.Event:Connect(startCatch)

task.spawn(function()
	for _ = 1, 3 do
		spawnCreature()
	end
	while true do
		task.wait(SPAWN_EVERY)
		spawnCreature()
	end
end)
