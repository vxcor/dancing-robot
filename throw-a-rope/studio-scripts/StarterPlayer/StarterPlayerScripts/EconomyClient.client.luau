-- EconomyClient: shows the server's cash and backpack in the HUD. It keeps no money itself.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = RS:WaitForChild("Remotes")
local clientReady = remotes:WaitForChild("ClientReady")
local stateUpdate = remotes:WaitForChild("StateUpdate")

local gui = player:WaitForChild("PlayerGui")
local cashValue = gui:WaitForChild("HUD").LeftStack.CashBar.Value
local backpackTitle = gui:WaitForChild("Panels").Backpack.Header.Title

local function formatCash(n)
	if n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	end
	if n >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end

stateUpdate.OnClientEvent:Connect(function(st)
	cashValue.Text = "$" .. formatCash(st.cash)
	backpackTitle.Text = "BACKPACK  " .. st.backpack .. "/" .. st.capacity
end)

clientReady:FireServer()
