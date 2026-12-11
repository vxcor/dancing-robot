-- Exported from Blender (unit creature, 11 blocks). Units = studs, Blender Z-up.
-- pos  = block centre (Blender x, y, z), size = block size (Blender x, y, z)
-- dark = legs/eyes colour, tiny = stud knob (below 0.5 studs: no surface pattern)
return {
	{ name = "Body", pos = { 0, 0, 3.4 }, size = { 2.2, 1.3, 2.2 }, dark = false, tiny = false },
	{ name = "BodyKnob", pos = { 0, 0, 4.5 }, size = { 0.22, 0.22, 0.22 }, dark = false, tiny = true },
	{ name = "Head", pos = { 0, 0, 5.5 }, size = { 2, 1.8, 2 }, dark = false, tiny = false },
	{ name = "Hair", pos = { 0, 0, 6.8 }, size = { 2.1, 1.85, 0.7 }, dark = false, tiny = false },
	{ name = "HairKnob", pos = { 0, 0, 7.15 }, size = { 0.22, 0.22, 0.22 }, dark = false, tiny = true },
	{ name = "ArmL", pos = { -1.5, 0, 3.4 }, size = { 0.8, 0.9, 2.2 }, dark = false, tiny = false },
	{ name = "ArmR", pos = { 1.5, 0, 3.4 }, size = { 0.8, 0.9, 2.2 }, dark = false, tiny = false },
	{ name = "LegL", pos = { -0.5, 0, 1.3 }, size = { 0.9, 1, 2.6 }, dark = true, tiny = false },
	{ name = "LegR", pos = { 0.5, 0, 1.3 }, size = { 0.9, 1, 2.6 }, dark = true, tiny = false },
	{ name = "EyeL", pos = { -0.5, -0.92, 5.6 }, size = { 0.4, 0.14, 0.5 }, dark = true, tiny = false },
	{ name = "EyeR", pos = { 0.5, -0.92, 5.6 }, size = { 0.4, 0.14, 0.5 }, dark = true, tiny = false },
}
