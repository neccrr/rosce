--!strict
-- Every Roblox asset the building uses, with where it was found. Each ID was looked up in
-- the Creator Store on 2026-12-26; never add one that was not looked up. The floor, wall and
-- ceiling textures are material variants in src/materials, because scripts cannot set them.
--
--   HospitalTerrazzo   6549478535  "Vinyl Floor Tile" by Unarthadoxx
--   HospitalCeiling    7285195089  "ceilingtiles" by iryannw
--   HospitalOak        5154103165  "wood texture" by t6ffny
--   HospitalOakSlats   12087331714 "Wood Slats" by losoyaz
--   HospitalWallTile   13771722008 "glacier-white-daltile-ceramic-til" by Astrlsm
--
-- Those are the store pages; the numbers in the files are the pictures behind them.

local AssetRegistry = {}

-- Roblox's own daytime sky, as listed in its announcement "Copy and Paste Instances as JSON
-- in Studio": devforum.roblox.com/t/4996012
AssetRegistry.sky = {
	SkyboxBk = "rbxassetid://6444884337",
	SkyboxDn = "rbxassetid://6444884785",
	SkyboxFt = "rbxassetid://6444884337",
	SkyboxLf = "rbxassetid://6444884337",
	SkyboxRt = "rbxassetid://6444884337",
	SkyboxUp = "rbxassetid://6412503613",
	SunTextureId = "rbxassetid://6196665106",
	MoonTextureId = "rbxassetid://6444320592",
}

AssetRegistry.pictures = {
	-- Store page 81403848620082, "Poster 5 LANGKAH CUCI TANGAN" by noob_baconindo
	handWashing = "rbxassetid://76457750132391",
	-- Store page 7441723839, "Warning Sign Biohazard Danger" by RobiEnergie
	biohazard = "rbxassetid://7441723828",
}

export type Prop = {
	size: Vector3, -- the box it has to fit in, standing on the floor
	solid: boolean, -- whether players bump into it
	mesh: string?,
	texture: string?,
	color: Color3?, -- for a mesh without a texture
}

-- A model with one of these names in ReplicatedStorage/Assets/Hospital comes first, then the
-- mesh, then the version built from parts. The README lists models that suit each name.
AssetRegistry.props = {
	Plant = {
		size = Vector3.new(3.4, 5, 3.4),
		solid = false,
		-- Store page 13432854031, "Indoor Plant 2" by leheron_Valino2008
		mesh = "rbxassetid://13432853314",
		texture = "rbxassetid://13432853929",
	},
	PalmTree = {
		size = Vector3.new(11, 15, 11),
		solid = false,
		-- Store page 5139087649, "Poly Palm Tree" by Sensei_Gen
		mesh = "rbxassetid://5139087385",
		texture = "rbxassetid://5139087614",
	},
	WaterCooler = {
		size = Vector3.new(1.5, 4.7, 1.5),
		solid = true,
		-- Store page 10673816050, "watercooler" by tim17132_2acount
		mesh = "rbxassetid://10673815061",
		texture = "rbxassetid://10673815954",
	},
	WaitingBench = { size = Vector3.new(9, 3.4, 2.4), solid = true },
	ReceptionDesk = { size = Vector3.new(16, 3.8, 4.4), solid = true },
	Ambulance = { size = Vector3.new(8, 9, 19), solid = true },
	Stretcher = { size = Vector3.new(3.6, 4, 7.6), solid = true },
} :: { [string]: Prop }

return AssetRegistry
