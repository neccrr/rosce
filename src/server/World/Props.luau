--!strict
-- Equipment for each station. A part named in a checklist's `targets` becomes
-- clickable, so its name here must match.

local Build = require(script.Parent.Build)

local Props = {}

function Props.Anthropometry(parent: Instance, frame: CFrame)
	local colors = Build.colors

	-- Weighing scale, to the patient's right.
	local scale = frame * CFrame.new(2.7, 0, 0)
	Build.part(
		parent,
		"ScalePlatform",
		Vector3.new(1.7, 0.3, 1.5),
		scale * CFrame.new(0, 0.15, 0),
		colors.dark
	)
	Build.part(parent, "ScaleFront", Vector3.new(1.7, 0.4, 0.5), scale * CFrame.new(0, 0.2, -1), colors.steel)
	Build.column(parent, "ScaleColumn", 0.2, 3.6, scale * CFrame.new(0, 1.95, 0.85), colors.steel)
	Build.part(parent, "ScaleHead", Vector3.new(1.1, 0.7, 0.2), scale * CFrame.new(0, 3.9, 0.8), colors.paper)
	Build.part(
		parent,
		"ZeroKnob",
		Vector3.one * 0.42,
		scale * CFrame.new(0, 0.3, -1.25),
		colors.trim,
		{ shape = Enum.PartType.Ball }
	)

	-- Stadiometer, to the patient's left.
	local stadiometer = frame * CFrame.new(-2.6, 0, 0)
	Build.part(
		parent,
		"StadiometerBase",
		Vector3.new(1.6, 0.2, 1.6),
		stadiometer * CFrame.new(0, 0.1, 0),
		colors.steel
	)
	Build.part(
		parent,
		"StadiometerPole",
		Vector3.new(0.4, 6.6, 0.15),
		stadiometer * CFrame.new(0, 3.4, 0.6),
		colors.paper
	)
	Build.part(parent, "HeadBar", Vector3.new(1, 0.22, 1.3), stadiometer * CFrame.new(0, 6, 0), colors.trim)
end

return Props :: { [string]: (Instance, CFrame) -> () }
