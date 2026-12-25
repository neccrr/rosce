--!strict
-- Where each clickable body region sits on the figure, in studs from its feet.
-- +X is the patient's right side; -Z is the front.

return {
	LowestRib = Vector3.new(0.55, 3.8, -0.45),
	WaistMidpoint = Vector3.new(0.55, 3.47, -0.45),
	IliacCrest = Vector3.new(0.55, 3.14, -0.45),
	Navel = Vector3.new(0, 3.3, -0.45),
	HipWidest = Vector3.new(0.6, 2.62, -0.48),
	UpperThigh = Vector3.new(0.45, 2.05, -0.4),
	ArmNearShoulder = Vector3.new(1.2, 4.35, -0.24),
	ArmMidpoint = Vector3.new(1.2, 3.98, -0.24),
	ArmNearElbow = Vector3.new(1.2, 3.61, -0.24),
} :: { [string]: Vector3 }
