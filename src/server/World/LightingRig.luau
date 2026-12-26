--!strict
-- The light of the whole hospital: daylight outside, warm lamps in reception, neutral
-- lamps in the rooms. Every number that decides how bright the game looks is in this file,
-- except the weaker sun of Mobile Saver, which is in GraphicsController.

local Lighting = game:GetService("Lighting")

local rgb = Color3.fromRGB

export type Zone = { color: Color3, brightness: number, range: number }

local LightingRig = {}

-- The lamps of each part of the building. Several of them reach every spot, and their
-- light adds up, so each one is weak.
LightingRig.zones = {
	Reception = { color = rgb(255, 246, 232), brightness = 0.2, range = 26 },
	Corridor = { color = rgb(255, 250, 242), brightness = 0.17, range = 22 },
	Clinical = { color = rgb(242, 250, 255), brightness = 0.2, range = 22 },
} :: { [string]: Zone }

local SETTINGS: { [string]: any } = {
	ClockTime = 10.75, -- late morning, so the sun comes in at an angle
	GeographicLatitude = 28,
	Brightness = 2, -- the sun; indoors only through the windows
	Ambient = rgb(106, 109, 114),
	OutdoorAmbient = rgb(132, 138, 146),
	ColorShift_Top = rgb(18, 12, 4),
	EnvironmentDiffuseScale = 0.4,
	EnvironmentSpecularScale = 0.4,
	ExposureCompensation = 0,
	ShadowSoftness = 0.35,
	GlobalShadows = true,
}

local EFFECTS: { [string]: { [string]: any } } = {
	Atmosphere = {
		Density = 0.26,
		Offset = 0.1,
		Color = rgb(205, 220, 232),
		Decay = rgb(168, 184, 198),
		Glare = 0.1,
		Haze = 0.6,
	},
	ColorCorrectionEffect = {
		Contrast = 0.06,
		Saturation = 0.1,
		TintColor = rgb(255, 253, 249),
	},
	-- Only what is brighter than white glows: lamps, screens and the way marker.
	BloomEffect = { Intensity = 0.3, Size = 18, Threshold = 1.5 },
}

function LightingRig.apply()
	for name, value in SETTINGS do
		(Lighting :: any)[name] = value
	end
	for className, values in EFFECTS do
		local old = Lighting:FindFirstChildOfClass(className)
		if old then
			old:Destroy()
		end
		local effect: any = Instance.new(className :: any)
		effect.Name = "Hospital" .. className
		for name, value in values do
			effect[name] = value
		end
		effect.Parent = Lighting
	end
end

-- `shadows` is for the one lamp in the middle of reception. More of them would cost too
-- much on a phone.
function LightingRig.lamp(parent: Instance, zone: Zone, shadows: boolean?)
	local lamp = Instance.new("PointLight")
	lamp.Color = zone.color
	lamp.Range = zone.range
	lamp.Brightness = zone.brightness
	lamp.Shadows = shadows == true
	lamp.Parent = parent
end

return LightingRig
