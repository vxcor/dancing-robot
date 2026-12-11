-- MapPropData: biome props (BlobTree, Cactus, SnowPine, Rock) built in Blender.
-- Origin at each prop's ground center; positions and sizes in studs, Roblox Y-up.
-- Generated from the Blender scene collection MapProps; change the Blender source, not this file.
return {
	Colors = {
		[1] = { 170, 110, 80 },
		[2] = { 100, 190, 80 },
		[3] = { 130, 210, 100 },
		[4] = { 80, 160, 70 },
		[5] = { 120, 200, 110 },
		[6] = { 245, 250, 255 },
		[7] = { 190, 230, 255 },
		[8] = { 240, 140, 120 },
		[9] = { 240, 156, 140 },
		[10] = { 210, 110, 95 },
		[11] = { 255, 120, 200 },
	},
	Props = {
		BlobTree = {
			{ n = "Trunk", p = { 0, 2.6, 0 }, s = { 2, 5.2, 2 }, c = 1 },
			{ n = "CanopyA", p = { 0, 7.2, 0 }, s = { 7, 5, 7 }, c = 2 },
			{ n = "CanopyB", p = { 1.5, 8, 1 }, s = { 5, 4, 5 }, c = 3 },
			{ n = "CanopyC", p = { -1.5, 9.5, -1.5 }, s = { 4, 3.5, 3.5 }, c = 2 },
			{ n = "LeafTop", p = { 1, 10.5, 2.5 }, s = { 1, 1, 1 }, c = 3 },
			{ n = "LeafSide", p = { -3.8, 6, 1.5 }, s = { 1, 1, 1 }, c = 4 },
		},
		Cactus = {
			{ n = "Trunk", p = { 0, 4, 0 }, s = { 2, 8, 2 }, c = 5 },
			{ n = "ArmL", p = { -1.7, 3, 0 }, s = { 2.6, 1.2, 1.2 }, c = 5 },
			{ n = "ArmLUp", p = { -3.1, 4.5, 0 }, s = { 1.2, 3, 1.2 }, c = 5 },
			{ n = "ArmR", p = { 1.7, 2.5, 0 }, s = { 2.6, 1.2, 1.2 }, c = 5 },
			{ n = "ArmRUp", p = { 3.1, 4, 0 }, s = { 1.2, 2.6, 1.2 }, c = 5 },
			{ n = "Flower", p = { 0, 8.3, 0 }, s = { 1, 0.6, 1 }, c = 11 },
		},
		SnowPine = {
			{ n = "Trunk", p = { 0, 2.1, 0 }, s = { 1.6, 4.2, 1.6 }, c = 1 },
			{ n = "Tier1", p = { 0, 4.8, 0 }, s = { 7, 2, 7 }, c = 6 },
			{ n = "Tier2", p = { 0, 6.75, 0 }, s = { 5.5, 2, 5.5 }, c = 7 },
			{ n = "Tier3", p = { 0, 8.75, 0 }, s = { 4, 2, 4 }, c = 6 },
			{ n = "Tier4", p = { 0, 10.75, 0 }, s = { 2.5, 2, 2.5 }, c = 7 },
		},
		Rock = {
			{ n = "Base", p = { 0, 1.25, 0 }, s = { 5, 2.5, 4 }, c = 8 },
			{ n = "Top", p = { 0.3, 3.45, -0.2 }, s = { 3.5, 2, 3 }, c = 9 },
			{ n = "Side", p = { 2.5, 0.75, 0.5 }, s = { 2, 1.5, 2 }, c = 10 },
			{ n = "Pebble", p = { -2.6, 0.5, -1.6 }, s = { 1, 1, 1 }, c = 10 },
		},
	},
}
