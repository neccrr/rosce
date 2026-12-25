--!strict
-- A DataStore with one key per player, retries, and a wait for open saves at shutdown.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

export type Store = { store: DataStore? }

local Store = {}

local pendingSaves = 0

-- Runs `callback` until it succeeds, waiting twice as long after each failure.
local function retry(label: string, callback: () -> any): (boolean, any)
	local settings = Config.dataStore
	local delaySeconds = settings.firstRetryDelay
	local problem: any = nil
	for attempt = 1, settings.attempts do
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end
		problem = result
		if attempt < settings.attempts then
			task.wait(delaySeconds)
			delaySeconds *= 2
		end
	end
	warn(`[Store] {label} failed after {settings.attempts} attempts: {problem}`)
	return false, problem
end

local function keyFor(userId: number): string
	return `player_{userId}`
end

function Store.open(name: string): Store
	-- Fails in Studio when the place is unpublished or API access is off.
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(name)
	end)
	if not ok then
		warn(`[Store] {name} will not be saved: {result}`)
	end
	return { store = if ok then result else nil }
end

-- The saved value, or nil when there is none or it cannot be read.
function Store.load(self: Store, userId: number): any
	local store = self.store
	if not store then
		return nil
	end
	local ok, saved = retry("Loading", function()
		return store:GetAsync(keyFor(userId))
	end)
	return if ok then saved else nil
end

-- Saves in the background. `transform` gets what is stored now, so a failed load or
-- another server can never make a save wipe earlier progress.
function Store.update(self: Store, userId: number, transform: (old: any) -> any)
	local store = self.store
	if not store then
		return
	end
	pendingSaves += 1
	task.spawn(function()
		retry("Saving", function()
			return store:UpdateAsync(keyFor(userId), transform)
		end)
		pendingSaves -= 1
	end)
end

function Store.waitAtShutdown()
	game:BindToClose(function()
		local deadline = os.clock() + 25
		while pendingSaves > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return Store
