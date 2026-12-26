--!strict
-- Puts a prop in the building from the best source there is:
--   1. a model called ReplicatedStorage/Assets/Hospital/<name>, dropped in by hand in Studio
--   2. the mesh in AssetRegistry, once it has loaded
--   3. a version built from parts, which stands there from the first moment
-- Drop-in models are scaled to the prop's box and stood on the floor. Scripts in them are
-- removed. A model that faces the wrong way gets a number attribute "Turn", in degrees.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetRegistry = require(script.Parent.AssetRegistry)
local Build = require(ReplicatedStorage.Shared.Body.Build)

type Prop = AssetRegistry.Prop

local TRIES = 2
local RETRY_SECONDS = 3

local AssetLoader = {}

-- Meshes already asked for. The places wait here until the mesh is there or has failed.
type Waiting = { (mesh: MeshPart) -> () }
local waiting: { [string]: Waiting } = {}
local loaded: { [string]: MeshPart } = {}
local failed: { [string]: boolean } = {}

local function dropIn(name: string): PVInstance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Hospital") else nil
	local found = if folder then folder:FindFirstChild(name) else nil
	return if found and (found:IsA("Model") or found:IsA("BasePart")) then found else nil
end

local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
end

-- How much `size` can grow, or has to shrink, to fit in `box`.
local function fit(size: Vector3, box: Vector3): number
	return math.min(
		box.X / math.max(size.X, 0.01),
		box.Y / math.max(size.Y, 0.01),
		box.Z / math.max(size.Z, 0.01)
	)
end

local function placeDropIn(source: PVInstance, name: string, model: Model, frame: CFrame, box: Vector3)
	local copy: Model
	if source:IsA("Model") then
		copy = source:Clone()
	else
		copy = Instance.new("Model")
		source:Clone().Parent = copy
	end
	copy.Name = name
	for _, item in copy:GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			quiet(item)
		end
	end
	local _, size = copy:GetBoundingBox()
	copy:ScaleTo(copy:GetScale() * fit(size, box))
	local turn = source:GetAttribute("Turn")
	local angle = CFrame.Angles(0, math.rad(if type(turn) == "number" then turn else 0), 0)
	local middle, scaled = copy:GetBoundingBox()
	local offset = middle:ToObjectSpace(copy:GetPivot())
	copy:PivotTo(frame * angle * CFrame.new(0, scaled.Y / 2, 0) * offset)
	copy.Parent = model
end

-- Calls `use` with the mesh when it has loaded. Never calls it if Roblox refuses the mesh.
local function withMesh(id: string, use: (mesh: MeshPart) -> ())
	if loaded[id] then
		use(loaded[id])
		return
	elseif failed[id] then
		return
	elseif waiting[id] then
		table.insert(waiting[id], use)
		return
	end
	waiting[id] = { use }
	task.spawn(function()
		local problem: any
		for attempt = 1, TRIES do
			local ok, result = pcall(function()
				return AssetService:CreateMeshPartAsync(Content.fromUri(id), {
					CollisionFidelity = Enum.CollisionFidelity.Box,
					RenderFidelity = Enum.RenderFidelity.Performance,
				})
			end)
			if ok then
				loaded[id] = result
				break
			end
			problem = result
			if attempt < TRIES then
				task.wait(RETRY_SECONDS)
			end
		end
		local places = waiting[id]
		waiting[id] = nil
		if not loaded[id] then
			failed[id] = true
			warn(`[Assets] {id} did not load, so the built version stays: {problem}`)
			return
		end
		for _, place in places do
			place(loaded[id])
		end
	end)
end

-- Players bump into one plain box, whatever the prop looks like, so nobody gets stuck.
local function addBounds(model: Model, frame: CFrame, box: Vector3)
	Build.part(
		model,
		"Bounds",
		box,
		frame * CFrame.new(0, box.Y / 2, 0),
		Build.colors.glass,
		{ transparency = 1 }
	)
end

-- `frame` is on the floor, with its -Z to the front of the prop. `build` makes the version
-- from parts. `size` replaces the box in the registry.
function AssetLoader.place(
	parent: Instance,
	name: string,
	frame: CFrame,
	build: (model: Model, frame: CFrame) -> (),
	size: Vector3?
): Model
	local prop: Prop? = AssetRegistry.props[name]
	assert(prop, `"{name}" is not in AssetRegistry.props`)
	local box = size or prop.size
	local model = Instance.new("Model")
	model.Name = name

	local source = dropIn(name)
	if source then
		placeDropIn(source, name, model, frame, box)
	else
		build(model, frame)
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
	if prop.solid then
		addBounds(model, frame, box)
	end
	model.Parent = parent

	local mesh = prop.mesh
	if mesh and not source then
		withMesh(mesh, function(original)
			local part = original:Clone()
			part.Name = "Mesh"
			quiet(part)
			part.CastShadow = false
			part.Size = original.MeshSize * fit(original.MeshSize, box)
			part.CFrame = frame * CFrame.new(0, part.Size.Y / 2, 0)
			if prop.texture then
				part.TextureID = prop.texture
			elseif prop.color then
				part.Color = prop.color
			end
			for _, item in model:GetChildren() do
				if item.Name ~= "Bounds" then
					item:Destroy()
				end
			end
			part.Parent = model
		end)
	end
	return model
end

return AssetLoader
