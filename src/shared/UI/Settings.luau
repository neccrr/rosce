--!strict
-- What a player can set, saved as a number from 0 to 1. Without a saved number the game
-- uses its own default, which can depend on the device.

return {
	"master", -- volumes, see Sounds.groups
	"effects",
	"ambience",
	"saver", -- 1 for the lighter graphics
	"path", -- 1 for the path on the floor
	"language", -- 0 for Indonesian, 1 for English
}
