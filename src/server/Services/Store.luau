--!strict
-- A DataStore with one key per player, retries, saves in the order they were made, and a
-- wait for open saves at shutdown.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

type Save = { transform: (old: any) -> any, onSaved: ((saved: any) -> ())? }
-- `waiting` holds the saves of each player, the one that is running first.
export type Store = { store: DataStore?, waiting: { [number]: { Save } } }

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
	return { store = if ok then result else nil, waiting = {} }
end

-- Keeps trying to read the saved value while `isWanted` says so, for example until the
-- player leaves. False when it stopped without an answer; true with nil when nothing is
-- saved. `onFailure` hears about every round that failed.
function Store.load(
	self: Store,
	userId: number,
	isWanted: () -> boolean,
	onFailure: (() -> ())?
): (boolean, any)
	local store = self.store
	if not store then
		return true, nil
	end
	while true do
		local ok, saved = retry("Loading", function()
			return store:GetAsync(keyFor(userId))
		end)
		if not isWanted() then
			return false, nil
		elseif ok then
			return true, saved
		end
		if onFailure then
			onFailure()
		end
		task.wait(Config.dataStore.reloadAfter)
		if not isWanted() then
			return false, nil
		end
	end
end

-- Saves in the background. `transform` gets what is stored now, so a failed load or
-- another server can never make a save wipe earlier progress. `onSaved` gets the result.
function Store.update(
	self: Store,
	userId: number,
	transform: (old: any) -> any,
	onSaved: ((saved: any) -> ())?
)
	local store = self.store
	if not store then
		return
	end
	pendingSaves += 1
	local waiting = self.waiting[userId]
	if waiting then
		table.insert(waiting, { transform = transform, onSaved = onSaved })
		return
	end
	local saves: { Save } = { { transform = transform, onSaved = onSaved } }
	self.waiting[userId] = saves
	task.spawn(function()
		while saves[1] do
			local save = saves[1]
			local ok, saved = retry("Saving", function()
				return store:UpdateAsync(keyFor(userId), save.transform)
			end)
			table.remove(saves, 1)
			pendingSaves -= 1
			if ok and save.onSaved then
				task.spawn(save.onSaved, saved)
			end
		end
		self.waiting[userId] = nil
	end)
end

-- `flush` starts the saves that were still being put off.
function Store.waitAtShutdown(flush: () -> ())
	game:BindToClose(function()
		flush()
		local deadline = os.clock() + 25
		while pendingSaves > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return Store
