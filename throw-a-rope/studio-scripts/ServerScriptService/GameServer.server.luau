-- GameServer: the server owns cash, the backpack and base delivery.
-- The client only asks (ClientReady, CatchClaim) and shows what the server sends (StateUpdate).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local Config = require(RS:WaitForChild("Config"))
local remotes = RS:WaitForChild("Remotes")
local clientReady = remotes:WaitForChild("ClientReady")
local catchClaim = remotes:WaitForChild("CatchClaim")
local stateUpdate = remotes:WaitForChild("StateUpdate")

local BACKPACK_SIZE = Config.BackpackSize
local CLAIM_COOLDOWN = 0.3
local PROMPT_RANGE = 12
-- spatial plausibility: a claim only counts while the player stands on the track band
local TRACK_HALF_WIDTH = 60
local TRACK_NEAR_Z = -100
local TRACK_FAR_Z = -1150

local map = workspace:WaitForChild("ThrowARope_Map")
local plots = map:WaitForChild("BasePlots")

local totalChance = 0
for _, r in ipairs(Config.Rarities) do
	totalChance += r.Chance
end

local function rollRarity()
	local roll = math.random() * totalChance
	local acc = 0
	for _, r in ipairs(Config.Rarities) do
		acc += r.Chance
		if roll <= acc then
			return r.Name
		end
	end
	return Config.Rarities[1].Name
end

local states = {}

local function push(player, lastCatch, delivered)
	local st = states[player]
	if not st then
		return
	end
	stateUpdate:FireClient(player, {
		cash = st.cash,
		backpack = #st.backpack,
		capacity = BACKPACK_SIZE,
		lastCatch = lastCatch,
		delivered = delivered,
	})
end

local function deliver(player)
	local st = states[player]
	if not st or #st.backpack == 0 then
		return
	end
	local gained = 0
	for _, name in ipairs(st.backpack) do
		gained += Config.RarityPrice[name] or 0
	end
	st.cash += gained
	st.backpack = {}
	push(player, nil, gained)
end

local function setupPlot(plot)
	local pad = plot:FindFirstChild("Pad")
	if not pad then
		return
	end
	local prompt = pad:FindFirstChild("DeliverPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "DeliverPrompt"
		prompt.ActionText = "Deliver units"
		prompt.ObjectText = "Base"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = PROMPT_RANGE
		prompt.RequiresLineOfSight = false
		prompt.Parent = pad
	end
	prompt.Triggered:Connect(function(player)
		if plot:GetAttribute("OwnerId") ~= player.UserId then
			return
		end
		deliver(player)
	end)
end

local function freePlot()
	for _, plot in ipairs(plots:GetChildren()) do
		if plot:GetAttribute("OwnerId") == nil then
			return plot
		end
	end
	return nil
end

local function onPlayerAdded(player)
	local plot = freePlot()
	states[player] = { cash = 0, backpack = {}, lastClaim = 0, plot = plot }
	if plot then
		plot:SetAttribute("OwnerId", player.UserId)
	end
end

local function onPlayerRemoving(player)
	local st = states[player]
	if st and st.plot and st.plot:GetAttribute("OwnerId") == player.UserId then
		st.plot:SetAttribute("OwnerId", nil)
	end
	states[player] = nil
end

for _, plot in ipairs(plots:GetChildren()) do
	setupPlot(plot)
end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayerAdded(p)
end

clientReady.OnServerEvent:Connect(function(player)
	push(player)
end)

catchClaim.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		return
	end
	local now = os.clock()
	if now - st.lastClaim < CLAIM_COOLDOWN then
		return
	end
	st.lastClaim = now
	if #st.backpack >= BACKPACK_SIZE then
		push(player)
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local p = root.Position
	if math.abs(p.X) > TRACK_HALF_WIDTH or p.Z > TRACK_NEAR_Z or p.Z < TRACK_FAR_Z then
		return
	end
	local rarity = rollRarity()
	table.insert(st.backpack, rarity)
	push(player, rarity)
end)
