-- ThrowCutscene: letterbox slides in, the lasso twirls, the camera rides inside the loop,
-- an impact puff marks the landing, then the letterbox slides out and control returns.
-- Client-only visual for now. Server-side throw validation and distance come with gameplay.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local hud = gui:WaitForChild("HUD")
local bars = gui:WaitForChild("CutsceneBars")
local barTop = bars:WaitForChild("BarTop")
local barBottom = bars:WaitForChild("BarBottom")
local title = bars:WaitForChild("ThrowTitle")
local template = RS:WaitForChild("RopeLasso")
local cam = workspace.CurrentCamera

local SPIN_TIME = 0.6 -- lasso twirls at the hand
local FLY_TIME = 2.0 -- camera rides inside the loop
local LAND_TIME = 0.5 -- lasso drops onto the track
local FLY_STUDS = 260 -- throw distance for the visual
local ARC = 18 -- height of the arc in studs
local GROUND_Y = 1.5 -- landing height on the road
local BAR_H = 0.12
local BASE_FOV = 70
local FLY_FOV = 92

local TI_IN = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TI_OUT = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local busy = false

local function ease(t)
	return t * t * (3 - 2 * t)
end

local function slideBars(show)
	local info = show and TI_IN or TI_OUT
	TweenService:Create(barTop, info, { Position = UDim2.new(0, 0, show and 0 or -BAR_H, 0) }):Play()
	TweenService:Create(barBottom, info, { Position = UDim2.new(0, 0, show and (1 - BAR_H) or 1, 0) }):Play()
end

local function impact(pos)
	local puff = Instance.new("Part")
	puff.Name = "ImpactPuff"
	puff.Shape = Enum.PartType.Cylinder
	puff.Anchored = true
	puff.CanCollide = false
	puff.CanQuery = false
	puff.CanTouch = false
	puff.Material = Enum.Material.Plastic
	puff.Color = Color3.fromRGB(255, 250, 235)
	puff.Transparency = 0.2
	puff.Size = Vector3.new(0.3, 3, 3)
	puff.CFrame = CFrame.new(pos + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	puff.Parent = workspace
	TweenService:Create(puff, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.3, 16, 16),
		Transparency = 1,
	}):Play()
	Debris:AddItem(puff, 0.8)
end

local function playThrow()
	if busy then
		return
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then
		return
	end
	busy = true

	local oldSpeed, oldJump = hum.WalkSpeed, hum.JumpPower
	hum.WalkSpeed = 0
	hum.JumpPower = 0

	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if look.Magnitude < 0.01 then
		look = Vector3.new(0, 0, -1)
	end
	look = look.Unit

	local startPos = root.Position + Vector3.new(0, 4.5, 0) + look * 2
	local startCF = CFrame.lookAt(startPos, startPos + look)

	-- letterbox in, title pops up
	bars.Enabled = true
	barTop.Position = UDim2.new(0, 0, -BAR_H, 0)
	barBottom.Position = UDim2.new(0, 0, 1, 0)
	slideBars(true)
	title.TextTransparency = 1
	TweenService:Create(title, TI_IN, { TextTransparency = 0 }):Play()

	local oldFov = cam.FieldOfView
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = BASE_FOV

	local rope = template:Clone()
	rope.Parent = workspace
	rope:PivotTo(startCF)

	-- 1) twirl at the hand, camera shakes a little
	local t0 = os.clock()
	while true do
		local a = math.min((os.clock() - t0) / SPIN_TIME, 1)
		rope:PivotTo(startCF * CFrame.Angles(0, 0, math.rad(900) * a))
		local shake = Vector3.new(math.noise(a * 20, 1, 0), math.noise(0, a * 20, 0), 0) * 0.25 * (1 - a)
		cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 3, 9) + shake, root.Position + Vector3.new(0, 4, 0))
		if a >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end

	TweenService:Create(title, TI_OUT, { TextTransparency = 1 }):Play()

	-- 2) throw: the lasso flies down the track, camera sits inside the loop, FOV kicks
	local endPos = startPos + look * FLY_STUDS
	t0 = os.clock()
	while true do
		local a = math.min((os.clock() - t0) / FLY_TIME, 1)
		local e = ease(a)
		local pos = startPos:Lerp(endPos, e) + Vector3.new(0, ARC * 4 * e * (1 - e), 0)
		local cf = CFrame.lookAt(pos, pos + look)
		rope:PivotTo(cf * CFrame.Angles(0, 0, math.rad(720) * a))
		cam.CFrame = cf
		cam.FieldOfView = BASE_FOV + (FLY_FOV - BASE_FOV) * math.sin(math.pi * a)
		if a >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end

	-- 3) landing: drop onto the track, camera settles behind, impact puff
	local landCF =
		CFrame.lookAt(Vector3.new(endPos.X, GROUND_Y, endPos.Z), Vector3.new(endPos.X, GROUND_Y, endPos.Z) + look)
	local fromCF = rope:GetPivot()
	t0 = os.clock()
	while true do
		local a = math.min((os.clock() - t0) / LAND_TIME, 1)
		rope:PivotTo(fromCF:Lerp(landCF, ease(a)))
		cam.CFrame = rope:GetPivot() * CFrame.new(0, 2, 8) * CFrame.Angles(math.rad(-12), 0, 0)
		if a >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
	impact(landCF.Position)

	-- 4) hand control back: letterbox out, lasso fades, camera and speed restored
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = oldFov
	slideBars(false)
	hum.WalkSpeed = oldSpeed
	hum.JumpPower = oldJump
	for _, d in ipairs(rope:GetDescendants()) do
		if d:IsA("BasePart") then
			TweenService
				:Create(d, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
				:Play()
		end
	end
	task.delay(0.4, function()
		bars.Enabled = false
	end)
	Debris:AddItem(rope, 0.6)
	busy = false
end

RS:WaitForChild("ThrowRequest").Event:Connect(function()
	task.spawn(playThrow)
end)

-- the THROW button fires the same request
hud:FindFirstChild("ThrowButton", true).Activated:Connect(function()
	RS.ThrowRequest:Fire()
end)
