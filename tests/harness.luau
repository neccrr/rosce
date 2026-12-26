-- Runs the game's real scripts outside Roblox Studio. Lune supplies genuine Roblox
-- instances and property checks; this file adds events, remotes, players and a clock.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

local Instance = roblox.Instance

local harness = {}

harness.roblox = roblox
harness.warnings = {}

-- Clock ----------------------------------------------------------------------
local offset = 0
local function clock()
	return os.clock() + offset
end
function harness.advance(seconds)
	offset += seconds
end

-- Events ---------------------------------------------------------------------
local signals = {}

local function newSignal()
	local signal = { handlers = {} }
	function signal:Connect(callback)
		local connection = {}
		function connection:Disconnect()
			signal.handlers[connection] = nil
		end
		signal.handlers[connection] = callback
		return connection
	end
	function signal:Wait()
		task.wait()
	end
	function signal:Fire(...)
		for _, callback in table.clone(signal.handlers) do
			task.spawn(callback, ...)
		end
	end
	return signal
end

function harness.signal(instance, name)
	signals[instance] = signals[instance] or {}
	signals[instance][name] = signals[instance][name] or newSignal()
	return signals[instance][name]
end

for className, names in
	{
		RemoteEvent = { "OnServerEvent", "OnClientEvent" },
		ClickDetector = { "MouseClick", "MouseHoverEnter", "MouseHoverLeave" },
		GuiButton = { "Activated", "MouseButton1Down", "MouseButton1Up" },
		GuiObject = { "MouseEnter", "MouseLeave", "InputBegan" },
		TextBox = { "FocusLost" },
		Players = { "PlayerAdded", "PlayerRemoving" },
		Player = { "CharacterAdded", "CharacterAppearanceLoaded" },
		ProximityPrompt = { "Triggered" },
		UserInputService = { "InputBegan", "InputChanged", "InputEnded" },
		Instance = { "DescendantAdded", "Destroying" },
		RunService = { "RenderStepped" },
	}
do
	for _, name in names do
		roblox.implementProperty(className, name, function(instance)
			return harness.signal(instance, name)
		end)
	end
end

-- Copies a value the way a RemoteEvent does, and refuses what cannot be sent.
local function transmit(value, path)
	if type(value) == "function" or type(value) == "thread" then
		error(`{path}: a {type(value)} cannot be sent through a RemoteEvent`)
	elseif type(value) ~= "table" then
		return value
	end
	local copy = {}
	local hasArray, hasNamed = false, false
	for key, item in value do
		if type(key) == "number" then
			hasArray = true
		else
			hasNamed = true
		end
		copy[key] = transmit(item, `{path}.{key}`)
	end
	assert(not (hasArray and hasNamed), `{path}: a table mixing a list and named keys loses data`)
	return copy
end

local game = Instance.new("DataModel")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

harness.game = game
harness.Workspace = Workspace

local function method(className, name, callback)
	roblox.implementMethod(className, name, callback)
end

-- Attributes and sounds. `harness.played` counts what was heard.
method("Instance", "GetAttributeChangedSignal", function(instance, name)
	return harness.signal(instance, `Attribute:{name}`)
end)
harness.played = {}
method("Sound", "Play", function(sound)
	harness.played[sound.Name] = (harness.played[sound.Name] or 0) + 1
end)

-- Models, enough to place a prop. The box is worked out from the parts' middles and sizes,
-- as if nothing were turned.
local function modelBox(model)
	local low, high
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local a, b = part.CFrame.Position - part.Size / 2, part.CFrame.Position + part.Size / 2
			low = if low then low:Min(a) else a
			high = if high then high:Max(b) else b
		end
	end
	return low, high
end
local scales = {}
method("Model", "GetBoundingBox", function(model)
	local low, high = modelBox(model)
	return roblox.CFrame.new((low + high) / 2), high - low
end)
method("Model", "GetPivot", function(model)
	local low, high = modelBox(model)
	return roblox.CFrame.new((low + high) / 2)
end)
method("Model", "PivotTo", function(model, target)
	local low, high = modelBox(model)
	local move = target * roblox.CFrame.new((low + high) / 2):Inverse()
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CFrame = move * part.CFrame
		end
	end
end)
method("Model", "GetScale", function(model)
	return scales[model] or 1
end)
method("Model", "ScaleTo", function(model, scale)
	local low, high = modelBox(model)
	local middle, change = (low + high) / 2, scale / (scales[model] or 1)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CFrame = roblox.CFrame.new(middle + (part.CFrame.Position - middle) * change)
			part.Size *= change
		end
	end
	scales[model] = scale
end)

-- Meshes from the internet. The ones in `harness.missingMeshes` do not load.
harness.missingMeshes = {}
harness.askedMeshes = {}
method("AssetService", "CreateMeshPartAsync", function(_, content)
	local id = content.Uri
	harness.askedMeshes[id] = (harness.askedMeshes[id] or 0) + 1
	task.wait()
	if harness.missingMeshes[id] then
		error("Asset is not approved for the requester")
	end
	local mesh = Instance.new("MeshPart")
	mesh.MeshSize = roblox.Vector3.new(2, 4, 1)
	return mesh
end)

method("Instance", "WaitForChild", function(instance, name)
	for _ = 1, 100 do
		local child = instance:FindFirstChild(name)
		if child then
			return child
		end
		task.wait()
	end
	error(`{instance.Name} never got a child called "{name}"`)
end)
method("Instance", "GetPropertyChangedSignal", function(instance, name)
	return harness.signal(instance, `Changed:{name}`)
end)
method("RemoteEvent", "FireServer", function(remote, ...)
	local arguments = transmit(table.pack(...).n > 0 and { ... } or {}, remote.Name)
	harness.signal(remote, "OnServerEvent"):Fire(harness.player, table.unpack(arguments))
end)
harness.received = {}
harness.inbox = {} -- what each guest received
method("RemoteEvent", "FireClient", function(remote, player, ...)
	local arguments = transmit({ ... }, remote.Name)
	if player ~= harness.player then
		-- Someone else in the game, who has no client here.
		harness.inbox[player][remote.Name] = arguments
		return
	end
	harness.received[remote.Name] = arguments
	harness.signal(remote, "OnClientEvent"):Fire(table.unpack(arguments))
end)

-- Tweens arrive at once.
method("TweenService", "Create", function(_, instance, _, goal)
	return {
		Play = function()
			for name, value in goal do
				instance[name] = value
				harness.signal(instance, `Changed:{name}`):Fire()
			end
		end,
		Cancel = function() end,
	}
end)
local TweenInfoLibrary = {
	new = function(time)
		return { Time = time }
	end,
}
-- The screen of the player: `height` pixels below Roblox's own bar.
function harness.setScreen(width, height, hasTouch)
	local input = game:GetService("UserInputService")
	input.TouchEnabled = hasTouch
	input.KeyboardEnabled = not hasTouch
	local camera = Workspace.CurrentCamera
	camera.ViewportSize = roblox.Vector2.new(width, height + 58)
	harness.signal(camera, "Changed:ViewportSize"):Fire()
end
harness.setScreen(1280, 720, false)
method("Workspace", "GetServerTimeNow", clock)
method("Players", "GetPlayers", function()
	local list = { harness.player }
	for guest in harness.inbox do
		table.insert(list, guest)
	end
	return list
end)
method("Players", "GetPlayerByUserId", function(players, userId)
	for _, player in players:GetPlayers() do
		if player.UserId == userId then
			return player
		end
	end
	return nil
end)
method("DataModel", "BindToClose", function(_, callback)
	harness.onClose = callback
end)
method("RunService", "IsStudio", function()
	return false
end)
method("Humanoid", "AddAccessory", function(humanoid, accessory)
	accessory.Parent = humanoid.Parent
end)
method("PhysicsService", "RegisterCollisionGroup", function() end)
method("PhysicsService", "CollisionGroupSetCollidable", function() end)
-- Nothing is laid out here, so interface elements get a fixed size.
local InstanceLibrary = {
	new = function(className)
		local instance = Instance.new(className)
		if instance:IsA("GuiBase2d") then
			instance.AbsoluteSize = roblox.Vector2.new(1280, 720)
			instance.AbsolutePosition = roblox.Vector2.zero
		end
		if className == "ImageLabel" then
			instance.IsLoaded = false
		elseif className == "Sound" then
			instance.IsLoaded = true
		end
		return instance
	end,
}

-- DataStore ------------------------------------------------------------------
harness.stored = {}
harness.storeFailures = 0 -- how many upcoming calls fail
harness.storeDelay = 0 -- seconds before a call reads or writes
local function maybeFail()
	if harness.storeDelay > 0 then
		task.wait(harness.storeDelay)
	end
	if harness.storeFailures > 0 then
		harness.storeFailures -= 1
		error("the DataStore is not answering")
	end
end
method("DataStoreService", "GetDataStore", function()
	local store = {}
	function store:GetAsync(key)
		maybeFail()
		return harness.stored[key]
	end
	function store:UpdateAsync(key, transform)
		maybeFail()
		harness.stored[key] = transmit(transform(harness.stored[key]), "stored")
		return transmit(harness.stored[key], "stored")
	end
	return store
end)

-- Scripts --------------------------------------------------------------------
local sources = {}
local function mount(path, parent, name)
	local folder = Instance.new("Folder")
	folder.Name = name
	for _, entry in fs.readDir(path) do
		local full = `{path}/{entry}`
		if fs.isDir(full) then
			mount(full, folder, entry)
			continue
		end
		local className = "ModuleScript"
		local base = string.gsub(entry, "%.luau$", "")
		if string.find(base, "%.server$") then
			className, base = "Script", string.gsub(base, "%.server$", "")
		elseif string.find(base, "%.client$") then
			className, base = "LocalScript", string.gsub(base, "%.client$", "")
		end
		local script = Instance.new(className)
		script.Name = base
		script.Parent = folder
		sources[script] = { text = fs.readFile(full), path = full }
	end
	folder.Parent = parent
	return folder
end

harness.Shared = mount("src/shared", game:GetService("ReplicatedStorage"), "Shared")
harness.Server = mount("src/server", game:GetService("ServerScriptService"), "Server")
harness.Client = mount("src/client", game:GetService("StarterPlayer"), "Client")

local RandomLibrary = {
	new = function()
		local generator = {}
		function generator:NextNumber(min, max)
			return min + math.random() * (max - min)
		end
		function generator:NextInteger(min, max)
			return math.random(min, max)
		end
		return generator
	end,
}

-- The server and each client keep their own copy of every module, as in Roblox.
function harness.context()
	local cache = {}
	local run
	local function requireModule(module)
		local entry = cache[module]
		if not entry then
			entry = { loading = true }
			cache[module] = entry
			entry.value = run(module)
			entry.loading = false
		end
		assert(not entry.loading, `{sources[module].path} requires itself in a circle`)
		return entry.value
	end
	function run(script)
		local source = sources[script]
		assert(source, `{script.Name} is not a script`)
		local environment = {}
		for name, value in roblox do
			environment[name] = value
		end
		environment.game = game
		environment.workspace = Workspace
		environment.script = script
		environment.require = requireModule
		environment.task = task
		environment.Instance = InstanceLibrary
		environment.Random = RandomLibrary
		environment.TweenInfo = TweenInfoLibrary
		environment.os = { clock = clock, time = os.time, date = os.date }
		environment.debug = {
			traceback = debug.traceback,
			profilebegin = function() end,
			profileend = function() end,
		}
		environment.warn = function(...)
			table.insert(harness.warnings, table.concat({ ... }, " "))
		end
		return luau.load(source.text, { debugName = source.path, environment = environment })()
	end
	return { require = requireModule, run = run }
end

-- Drops everything an earlier test's scripts listen to, so that only one server runs.
function harness.reset()
	for _, named in signals do
		for _, signal in named do
			table.clear(signal.handlers)
		end
	end
	for _, name in { "OsceWorld", "ClinicPatients", "Guide" } do
		local old = harness.Workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	for _, sound in game:GetService("SoundService"):GetChildren() do
		sound:Destroy()
	end
	local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	if remotes then
		remotes:Destroy()
	end
end

-- Players --------------------------------------------------------------------
function harness.newCharacter()
	local character = Instance.new("Model")
	local parts = {
		HumanoidRootPart = "Part",
		Humanoid = "Humanoid",
		Head = "Part",
		UpperTorso = "Part",
		RightHand = "Part",
		LeftHand = "Part",
	}
	for name, className in parts do
		local child = Instance.new(className)
		child.Name = name
		child.Parent = character
	end
	return character
end

function harness.join(userId)
	local player = Instance.new("Player")
	player.Name = "Tester"
	player.DisplayName = "Tester"
	player.UserId = userId
	player.Character = harness.newCharacter()
	local playerGui = Instance.new("PlayerGui")
	playerGui.Name = "PlayerGui"
	playerGui.Parent = player
	player.Parent = Players
	harness.player = player
	Players.LocalPlayer = player
	local camera = Instance.new("Camera")
	camera.Parent = Workspace
	Workspace.CurrentCamera = camera
	harness.setScreen(1280, 720, false)
	harness.signal(Players, "PlayerAdded"):Fire(player)
	return player
end

-- Another player on the same server. `act` sends a remote in their name.
function harness.guest(userId, name)
	local guest = Instance.new("Player")
	guest.Name = name
	guest.DisplayName = name
	guest.UserId = userId
	guest.Character = harness.newCharacter()
	guest.Parent = Players
	harness.inbox[guest] = {}
	harness.signal(Players, "PlayerAdded"):Fire(guest)
	local remotes = game:GetService("ReplicatedStorage").Remotes
	local function act(remote, ...)
		harness.signal(remotes[remote], "OnServerEvent"):Fire(guest, ...)
		task.wait(0.004)
	end
	return guest, act
end

function harness.part(player)
	harness.signal(Players, "PlayerRemoving"):Fire(player)
	harness.inbox[player] = nil
	player:Destroy()
end

function harness.settle(seconds)
	task.wait(seconds or 0.05)
end

return harness
