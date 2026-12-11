-- Shared settings for Throw A Rope (UI + later gameplay). Placeholder numbers, tune later.
local Config = {}

-- Rarity tiers: colour drives every card, border and reel result in the UI.
Config.Rarities = {
	{ Name = "Common", Color = Color3.fromRGB(200, 200, 205), Chance = 60 },
	{ Name = "Uncommon", Color = Color3.fromRGB(110, 220, 110), Chance = 25 },
	{ Name = "Rare", Color = Color3.fromRGB(90, 170, 255), Chance = 10 },
	{ Name = "Epic", Color = Color3.fromRGB(190, 110, 255), Chance = 4 },
	{ Name = "Legendary", Color = Color3.fromRGB(255, 200, 60), Chance = 0.9 },
	{ Name = "Mythic", Color = Color3.fromRGB(255, 110, 190), Chance = 0.09 },
	{ Name = "Secret", Color = Color3.fromRGB(90, 255, 235), Chance = 0.01 },
}

-- Rope tiers: a longer throw distance unlocks a better rope.
Config.Ropes = {
	{ Name = "Cotton Rope", MinDistance = 0 },
	{ Name = "Hemp Rope", MinDistance = 500 },
	{ Name = "Steel Cable", MinDistance = 1500 },
	{ Name = "Titan Lasso", MinDistance = 4000 },
}

-- Placeholder catchable units (names are temporary, not final art or IP).
Config.Units = {
	{ Name = "Unit A", Rarity = "Common" },
	{ Name = "Unit B", Rarity = "Common" },
	{ Name = "Unit C", Rarity = "Uncommon" },
	{ Name = "Unit D", Rarity = "Rare" },
	{ Name = "Unit E", Rarity = "Epic" },
	{ Name = "Unit F", Rarity = "Legendary" },
	{ Name = "Unit G", Rarity = "Mythic" },
	{ Name = "Unit H", Rarity = "Secret" },
}

Config.BackpackSize = 30

-- Cash paid per unit when delivered to the base. Placeholder numbers, tune later.
Config.RarityPrice = {
	Common = 1,
	Uncommon = 3,
	Rare = 10,
	Epic = 40,
	Legendary = 250,
	Mythic = 1000,
	Secret = 5000,
}

Config.MaxPlayersPerLobby = 6

return Config
