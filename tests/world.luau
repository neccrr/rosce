-- Builds the hospital and checks its props, its pictures and everything the game looks for.

local fs = require("@lune/fs")

local harness = require("./harness")
local roblox = harness.roblox
local Instance, Vector3, CFrame = roblox.Instance, roblox.Vector3, roblox.CFrame

return function(test, equal)
	harness.reset()
	local World = harness.Server.World
	local ReplicatedStorage = harness.game:GetService("ReplicatedStorage")
	local BOX = Vector3.new(3.4, 5, 3.4)
	local PLANT = "rbxassetid://13432853314"

	-- A fresh loader each time, because it remembers which meshes it has.
	local function loader()
		return harness.context().require(World.AssetLoader)
	end
	local function buildPot(model, frame)
		local pot = Instance.new("Part")
		pot.Name = "Pot"
		pot.CFrame = frame
		pot.Parent = model
	end
	local function hasFolder(callback)
		local assets = Instance.new("Folder")
		assets.Name = "Assets"
		local hospital = Instance.new("Folder")
		hospital.Name = "Hospital"
		hospital.Parent = assets
		assets.Parent = ReplicatedStorage
		local ok, problem = pcall(callback, hospital)
		assets:Destroy()
		assert(ok, problem)
	end

	test("the built prop stands there first, and the mesh takes its place", function()
		local parent = Instance.new("Folder")
		local model = loader().place(parent, "Plant", CFrame.new(10, 0, 5), buildPot)
		assert(model:FindFirstChild("Pot"), "the built version comes at once")
		harness.settle(0.05)
		assert(not model:FindFirstChild("Pot"), "the built version is gone")
		local mesh = model.Mesh
		equal(mesh.Size, Vector3.new(2.5, 5, 1.25))
		equal(mesh.CFrame.Position, Vector3.new(10, 2.5, 5))
		equal(mesh.CanCollide, false)
		equal(mesh.Anchored, true)
	end)

	test("many props of one kind ask for their mesh once", function()
		harness.askedMeshes = {}
		local AssetLoader = loader()
		local parent = Instance.new("Folder")
		for index = 1, 5 do
			AssetLoader.place(parent, "Plant", CFrame.new(index * 5, 0, 0), buildPot)
		end
		harness.settle(0.05)
		AssetLoader.place(parent, "Plant", CFrame.new(0, 0, 20), buildPot)
		equal(harness.askedMeshes[PLANT], 1)
		for _, model in parent:GetChildren() do
			assert(model:FindFirstChild("Mesh"), "every plant has the mesh")
		end
	end)

	test("a model from Studio comes first, scaled to its box and without scripts", function()
		hasFolder(function(hospital)
			local source = Instance.new("Model")
			source.Name = "Plant"
			local part = Instance.new("Part")
			part.Size = Vector3.new(10, 20, 10)
			part.CFrame = CFrame.new(100, 50, 100)
			part.CanCollide = true
			part.Parent = source
			Instance.new("Script").Parent = part
			source.Parent = hospital
			harness.askedMeshes = {}
			local model = loader().place(Instance.new("Folder"), "Plant", CFrame.new(4, 0, 6), buildPot)
			harness.settle(0.05)
			equal(next(harness.askedMeshes), nil, "meshes asked for")
			assert(not model:FindFirstChild("Pot"), "nothing is built")
			local copy = model.Plant:FindFirstChildOfClass("Part")
			equal(copy.Size, Vector3.new(2.5, 5, 2.5))
			equal(copy.CFrame.Position, Vector3.new(4, 2.5, 6), "on the floor")
			equal(copy.CanCollide, false)
			equal(#copy:GetChildren(), 0)
			equal(part.Size, Vector3.new(10, 20, 10), "the model in Studio stays as it is")
		end)
	end)

	test("solid props have one plain box to bump into", function()
		local model = loader().place(Instance.new("Folder"), "WaitingBench", CFrame.new(), buildPot)
		equal(model.Bounds.CanCollide, true)
		equal(model.Bounds.Transparency, 1)
		equal(model.Pot.CanCollide, false)
		equal(
			loader()
				.place(Instance.new("Folder"), "Plant", CFrame.new(), buildPot, BOX)
				:FindFirstChild("Bounds"),
			nil
		)
	end)

	test("every asset in the registry is a full asset address", function()
		local AssetRegistry = harness.context().require(World.AssetRegistry)
		local function check(value, label)
			assert(string.match(value, "^rbxassetid://%d+$"), `{label}: {value}`)
		end
		for name, id in AssetRegistry.sky do
			check(id, name)
		end
		for name, id in AssetRegistry.pictures do
			check(id, name)
		end
		for name, prop in AssetRegistry.props do
			if prop.mesh then
				check(prop.mesh, name)
			end
			if prop.texture then
				check(prop.texture, name)
			end
		end
	end)

	test(
		"every material picture used by the building kit is in src/materials, on the same material",
		function()
			local Build = harness.context().require(harness.Shared.Body.Build)
			local parent = Instance.new("Folder")
			local count = 0
			for name, color in Build.colors do
				local part = Build.part(parent, name, Vector3.one, CFrame.new(), color)
				if part.MaterialVariant ~= "" then
					local text = fs.readFile(`src/materials/{part.MaterialVariant}.model.json`)
					local material = string.match(text, '"BaseMaterial": "(%w+)"')
					equal(part.Material.Name, material, name)
					count += 1
				end
			end
			equal(count, 5)
		end
	)

	test("every room keeps what the game looks for", function()
		local context = harness.context()
		local Choices = context.require(harness.Shared.Content.Clinic.Choices)
		local ClinicLayout = context.require(harness.Shared.Clinic.ClinicLayout)
		local Clinic = context.require(World.Clinic)
		local parent = Instance.new("Folder")
		local _, rooms = context.require(World.Hospital).build(parent, {}, Choices.rooms)
		for _, name in { "EntranceLeft", "EntranceRight", "ClinicReceptionSpot" } do
			assert(parent.Building:FindFirstChild(name), name)
		end
		local spots = 0
		for index, room in Choices.rooms do
			Clinic.furnish(rooms[index], room.id, ClinicLayout.room(index))
			for _, part in rooms[index].Furniture:GetChildren() do
				if part:GetAttribute("Place") then
					spots += 1
				end
			end
			if room.id == "Radiology" then
				assert(rooms[index].Furniture:FindFirstChild("Lightbox"), "Lightbox")
				assert(rooms[index].Furniture:FindFirstChild("TubeLamp"), "TubeLamp")
			end
		end
		equal(spots > 0, true, "places to use")
	end)
end
