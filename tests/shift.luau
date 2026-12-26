-- Plays clinic shifts through the same prompts, clicks and buttons a player uses.

local fs = require("@lune/fs")
local task = require("@lune/task")

local harness = require("./harness")

local WAIT = 0.004

return function(test, equal)
	local received = harness.received
	local USER = 43
	local KEY = `player_{USER}`
	harness.stored = {}
	harness.stored[KEY] = { version = 1, xp = 990, coins = 10, patients = 7, cured = 6, shifts = 1 }
	harness.stored[KEY].settings = { ambience = 0.25 }
	harness.reset()

	local server = harness.context()
	local Config = server.require(harness.Shared.Config)
	Config.limits.actionsPerSecond = 1e6
	Config.limits.actionBurst = 1e6
	Config.dataStore.firstRetryDelay = 0.01
	local ClinicConfig = server.require(harness.Shared.Clinic.ClinicConfig)
	local Dosing = server.require(harness.Shared.Clinic.Dosing)
	local Choices = server.require(harness.Shared.Content.Clinic.Choices)
	local Icons = server.require(harness.Shared.UI.Icons)
	local Conditions = server.require(harness.Shared.Content.Clinic.Conditions)

	server.run(harness.Server.Main)
	harness.storeDelay = 0.03 -- the player's screen is ready before the progress is
	harness.played = {}
	local player = harness.join(USER)
	local character = player.Character
	local client = harness.context()
	local clientThread = task.spawn(function()
		client.run(harness.Client.Main)
	end)
	harness.settle(0.15)
	harness.storeDelay = 0
	test("saved volumes are used when the progress arrives late, without a sound of coins", function()
		equal(received.ClinicProfile[3], true)
		equal(harness.game:GetService("SoundService").Master.Ambience.Volume, 0.25)
		equal(harness.played.coins, nil)
	end)

	local building = harness.Workspace.OsceWorld.Building
	local screens = player.PlayerGui
	local remotes = harness.game:GetService("ReplicatedStorage").Remotes

	local function snapshot()
		return received.ClinicState[1]
	end
	local function press(name, layer)
		local button = screens[layer or "ShiftWindows"]:FindFirstChild(name, true)
		assert(button, `no button called "{name}"`)
		harness.signal(button, "Activated"):Fire()
		harness.settle(WAIT)
	end
	local function room(id)
		for index, entry in Choices.rooms do
			if entry.id == id then
				return building[`Clinic{index}`]
			end
		end
		error(id)
	end
	local function walkTo(place)
		local frame = if place == "Reception"
			then harness.roblox.CFrame.new(-32, 3, 0)
			else room(place):GetAttribute("Frame")
		character.HumanoidRootPart.CFrame = frame
		-- By then the patient has walked there too.
		harness.advance(20)
		harness.settle(0.3)
	end
	local function pressE(spot)
		local prompt = spot:FindFirstChildOfClass("ProximityPrompt")
		assert(prompt and prompt.Enabled, `no prompt at {spot.Name}`)
		harness.signal(prompt, "Triggered"):Fire(player)
		harness.settle(WAIT)
	end
	local function shows(text, layer)
		for _, item in screens[layer or "ShiftWindows"]:GetDescendants() do
			local isText = item:IsA("TextLabel") or item:IsA("TextButton")
			if isText and string.find(item.Text, text, 1, true) then
				return true
			end
		end
		return false
	end
	local function wears(item)
		local gear = character:FindFirstChild("ClinicGear")
		return gear ~= nil and gear:FindFirstChild(item) ~= nil
	end

	local function chooseShift(shift, department)
		press("department_" .. (department or "All"), "OsceGui")
		press(shift, "OsceGui")
		press("StartShift", "OsceGui")
	end

	-- Finds the condition from what the server sent, by the patient's complaint. The two
	-- ankle injuries look alike, but only one of them cannot walk.
	local function conditionNow()
		local walk = snapshot().answers.walk
		for _, condition in Conditions do
			if walk and condition.answers.walk and condition.answers.walk[1].EN ~= walk.EN then
				continue
			end
			for _, complaint in condition.complaints do
				if complaint.EN == snapshot().patient.complaint.EN then
					return condition
				end
			end
		end
		error("unknown patient")
	end

	local function putOnGear()
		walkTo("Decon")
		pressE(room("Decon").Furniture.DeconSpot)
		press("gear_Wash")
		for _, item in ClinicConfig.donning do
			equal(wears(item), false, item)
			press("gear_" .. item)
			equal(wears(item), true, item)
		end
	end
	local function takeOffGear()
		walkTo("Decon")
		pressE(room("Decon").Furniture.DeconSpot)
		for _, item in ClinicConfig.doffing do
			press("gear_" .. item)
			equal(wears(item), false, item)
		end
		press("gear_Wash")
	end

	local function treatPatient()
		local condition = conditionNow()
		walkTo("Reception")
		pressE(building.ClinicReceptionSpot)
		if condition.airborne then
			putOnGear()
		end
		local consult = snapshot().room
		walkTo(consult)
		pressE(room(consult).Furniture.ConsultSpot)
		for _, question in condition.key do
			press("ask_" .. question)
			assert(snapshot().answers[question], question)
		end
		condition = conditionNow()
		press("tab_orders")
		for _, order in condition.needs do
			press("order_" .. order)
		end
		press("CloseWindow")
		for _, order in condition.needs do
			local place = snapshot().orders[order].room
			walkTo(place)
			pressE(room(place).Furniture[order .. "Spot"])
			if snapshot().orders[order].status == "ordered" then
				-- The patient was at another test and is called over.
				harness.advance(20)
				pressE(room(place).Furniture[order .. "Spot"])
			end
			if order == "Xray" then
				assert(room("Radiology").Furniture.Lightbox:FindFirstChild("FilmGui"), "film on the wall")
			end
		end
		harness.advance(ClinicConfig.labSeconds)
		harness.settle(0.3)
		local vitals = snapshot().orders.Vitals
		walkTo(consult)
		press("Chart", "ShiftHud")
		local hud = screens.ShiftHud.Root
		equal(hud.Dock.Visible, false, "nothing covers the tablet")
		equal(hud.Objective.Visible, false, "nothing covers the vital signs")
		equal(hud.Pills.Visible, snapshot().endsAt ~= nil, "only a running clock stays")
		if vitals then
			assert(shows(`{vitals.readings.weight} kg`), "weight in the header")
		end
		for id, order in snapshot().orders do
			if order.film or order.rhythm then
				press("open_" .. id)
				assert(screens.ShiftWindows:FindFirstChild("LightboxView", true), id)
				press("CloseLightbox")
			end
		end
		press("tab_treatment")
		press("diagnosis_" .. condition.diagnosis)
		press("therapy_" .. condition.therapy)
		if condition.formula then
			press("formula_" .. condition.formula)
			press(`tablets_{Dosing.tablets(condition.formula, vitals.readings.weight)}`)
		elseif condition.steps then
			for _, step in condition.steps do
				press("step_" .. step)
			end
		else
			for _, therapy in Choices.therapies do
				if therapy.id == condition.therapy and therapy.plan then
					press(`dose_{Dosing.correct(therapy.plan)}`)
				end
			end
		end
		press("Treat")
		if condition.airborne then
			takeOffGear()
		end
		equal(snapshot().phase, "summary")
		equal(snapshot().card.cured, true, condition.id)
		equal(snapshot().card.accuracy, 1, condition.id)
	end

	test("players keep their own avatar and get a coat with their name and rank", function()
		assert(wears("Coat"), "coat")
		local badge = character.ClinicGear.Coat.NameBadge.SurfaceGui
		equal(badge.PlayerName.Text, "Tester")
		equal(badge.Rank.Text, "Koas")
		for _, name in { "Head", "UpperTorso", "RightHand", "LeftHand", "Humanoid" } do
			assert(character:FindFirstChild(name), name)
		end
		for _, part in character.ClinicGear:GetDescendants() do
			if part:IsA("BasePart") then
				equal(part.CanCollide or part.CanQuery or part.CanTouch or part.Anchored, false, part.Name)
				equal(part.Massless, true)
				assert(part:FindFirstChildOfClass("Weld").Part0, "welded to the avatar")
			end
		end
	end)

	test("R6 avatars get the same equipment", function()
		local GearCatalog = server.require(harness.Shared.Gear.GearCatalog)
		for name, pieces in GearCatalog.items do
			for _, piece in pieces do
				assert(piece.r6, name)
			end
		end
	end)

	test("the menu starts a shift, and the pills show where it stands", function()
		assert(shows("990 XP", "OsceGui"), "saved progress")
		assert(shows("Mulai Shift", "OsceGui"), "the main button")
		equal(screens.OsceGui:FindFirstChild("StartExam", true), nil)
		-- Not open yet at this rank, so pressing it changes nothing.
		equal(screens.OsceGui:FindFirstChild("department_Neuro", true).Active, false)
		remotes.ClinicStart:FireServer("Morning", "Neuro")
		harness.settle()
		equal(received.ClinicState, nil)
		chooseShift("Morning")
		equal(snapshot().phase, "patient")
		assert(shows("Pasien 1/5", "ShiftHud"), "patients")
		assert(shows(`1/{#snapshot().stages} Pendaftaran`, "ShiftHud"), "stage")
		equal(#harness.Workspace.ClinicPatients:GetChildren(), 1)
		assert(harness.Workspace:FindFirstChild("Guide"), "the way")
		equal(screens.OsceGui.Root:FindFirstChild("Lobby"), nil)
	end)

	test("the patient walks in on this player's screen, near or far, and then rests", function()
		local model = harness.Workspace.ClinicPatients:GetChildren()[1]
		local root = model.HumanoidRootPart
		local hip = model:FindFirstChild("RightHip", true)
		local camera = harness.Workspace.CurrentCamera
		local function frame(seconds)
			harness.advance(seconds)
			harness.signal(harness.game:GetService("RunService"), "RenderStepped"):Fire(seconds)
		end
		camera.CFrame = root.CFrame
		frame(0.1)
		local before, stride = root.CFrame.Position, hip.C0
		frame(0.05)
		assert((root.CFrame.Position - before).Magnitude > 0.1, "walks")
		assert(hip.C0 ~= stride, "moves the legs")
		-- Far from the camera not every frame counts, but the place stays right.
		camera.CFrame += harness.roblox.Vector3.new(0, 500, 0)
		frame(0.1)
		before = root.CFrame.Position
		frame(0.01)
		equal(root.CFrame.Position, before)
		frame(0.1)
		assert((root.CFrame.Position - before).Magnitude > 0.5, "keeps up")
		camera.CFrame = root.CFrame
		for _ = 1, 3 do
			frame(20)
		end
		local final = model:GetAttribute("Final").Position
		local away = root.CFrame.Position - final
		assert(harness.roblox.Vector3.new(away.X, 0, away.Z).Magnitude < 0.01, "at the seat")
		-- At rest it costs nothing: whatever moves the model is not put right.
		root.CFrame += harness.roblox.Vector3.yAxis
		before = root.CFrame.Position
		frame(0.1)
		equal(root.CFrame.Position, before)
	end)

	test("a station cannot start during a shift, and actions need the right room", function()
		received.GoToRoom = nil
		remotes.StartSession:FireServer("Practice", "Thorax")
		walkTo("Lab")
		remotes.ClinicAction:FireServer({ type = "Call" })
		harness.settle()
		equal(received.GoToRoom, nil)
		equal(received.ClinicState[2].ok, false)
		equal(snapshot().stage, "Registration")
		assert(shows("ruang yang tepat", "ShiftHud"), "explained")
	end)

	test("a whole morning shift, played perfectly, ends with an S and saves the rewards", function()
		for index = 1, 5 do
			equal(snapshot().number, index)
			treatPatient()
			assert(shows("Pelajaran"), "takeaway")
			press("GoOn")
		end
		local report = snapshot().report
		equal(report.grade, "S")
		assert(shows("Rapor shift"), "report")
		harness.settle(0.1)
		local saved = harness.stored[KEY]
		equal(saved.xp, 990 + report.xp)
		equal(saved.coins, 10 + report.coins)
		equal(saved.patients, 12)
		equal(saved.shifts, 2)
		equal(character.ClinicGear.Coat.NameBadge.SurfaceGui.Rank.Text, "Dokter Umum")
		press("GoOn")
		equal(received.ClinicState[1], nil)
		harness.advance(30)
		harness.settle(0.3)
		equal(#harness.Workspace.ClinicPatients:GetChildren(), 0)
		assert(screens.OsceGui.Root:FindFirstChild("Lobby"), "menu")
	end)

	test("a new character wears what the player had on, and leaving a shift takes it off", function()
		chooseShift("Endless", "Lung")
		-- Until someone comes who needs protection.
		for _ = 1, 40 do
			if snapshot().patient.airborne then
				break
			end
			remotes.ClinicLeave:FireServer()
			remotes.ClinicStart:FireServer("Endless", "Lung")
			harness.settle()
		end
		walkTo("Reception")
		pressE(building.ClinicReceptionSpot)
		putOnGear()
		character = harness.newCharacter()
		player.Character = character
		equal(wears("N95"), false)
		harness.signal(player, "CharacterAppearanceLoaded"):Fire(character)
		harness.settle()
		assert(wears("Coat") and wears("N95") and wears("FaceShield") and wears("Gloves"), "worn again")
		press("LeaveShift", "ShiftHud")
		assert(snapshot(), "asks first")
		press("LeaveShift", "ShiftHud")
		equal(received.ClinicState[1], nil)
		equal(wears("N95"), false)
		assert(wears("Coat"), "coat stays")
	end)

	test("in Emergency the clock runs, and a lost patient ends in a summary", function()
		chooseShift("Emergency", "Tropical")
		equal(snapshot().patient.department, "Tropical")
		harness.settle(0.3)
		assert(shows("5:00", "ShiftHud") or shows("4:5", "ShiftHud"), "clock")
		harness.advance(301)
		harness.settle(0.6)
		equal(snapshot().phase, "summary")
		equal(snapshot().card.lost, true)
		assert(shows("Ditangani dokter lain"), "lost")
	end)

	test("a search looks through every department and keeps the page as it is", function()
		press("GoOn")
		walkTo("Reception")
		pressE(building.ClinicReceptionSpot)
		walkTo(snapshot().room)
		press("Chart", "ShiftHud")
		press("tab_treatment")
		local windows = screens.ShiftWindows
		local function visible(name)
			return windows:FindFirstChild(name, true).Visible
		end
		equal(visible("diagnosis_Dengue"), true)
		equal(visible("diagnosis_Stroke"), false)
		local box = windows:FindFirstChild("Search", true)
		box.Text = "STROKE"
		harness.signal(box, "Changed:Text"):Fire()
		equal(windows:FindFirstChild("Search", true), box)
		equal(visible("diagnosis_Dengue"), false)
		equal(visible("diagnosis_Stroke"), true)
		press("filter_Neuro")
		equal(windows:FindFirstChild("Search", true).Text, "")
		equal(visible("diagnosis_BPPV"), true)
		equal(visible("diagnosis_Dengue"), false)
	end)

	test("an icon shows its text until its picture has loaded", function()
		local layer = harness.roblox.Instance.new("ScreenGui")
		local icon = Icons.new("heart", 24, harness.roblox.Color3.new(), { Parent = layer })
		equal(icon.Badge.Visible, true)
		assert(icon.Badge.Text ~= "", "badge")
		icon.Picture.IsLoaded = true
		harness.settle(0.3)
		equal(icon.Badge.Visible, false)
		for name, entry in Icons.registry do
			assert(entry.badge ~= "" and entry.id > 0, name)
		end
	end)

	test("a modelled accessory replaces the pieces built by code", function()
		local storage = harness.game:GetService("ReplicatedStorage")
		local assets = harness.roblox.Instance.new("Folder")
		assets.Name = "Assets"
		local gear = harness.roblox.Instance.new("Folder")
		gear.Name = "Gear"
		gear.Parent = assets
		local model = harness.roblox.Instance.new("Accessory")
		model.Name = "N95"
		model.Parent = gear
		assets.Parent = storage
		local GearService = server.require(harness.Server.Services.GearService)
		GearService.wear(player, { "N95" })
		assert(character:FindFirstChild("ClinicGear_N95"), "worn")
		equal(#character.ClinicGear.N95:GetChildren(), 0)
		GearService.wear(player, {})
		equal(character:FindFirstChild("ClinicGear_N95"), nil)
		assets:Destroy()
	end)

	test("no text in the game uses emoji or symbols that Roblox may not draw", function()
		local function check(folder)
			for _, item in fs.readDir(folder) do
				local path = `{folder}/{item}`
				if fs.isDir(path) then
					check(path)
				else
					for _, code in utf8.codes(fs.readFile(path)) do
						local isSymbol = (code >= 0x2080 and code <= 0x209F)
							or (code >= 0x2300 and code <= 0x2BFF)
							or code >= 0x1F000
						assert(not isSymbol, `{path}: U+{string.format("%X", code)}`)
					end
				end
			end
		end
		check("src")
	end)

	test("a friend asks to help, is let in, and both are paid 20% more", function()
		if snapshot() then
			remotes.ClinicLeave:FireServer()
			harness.settle()
		end
		local friend, act = harness.guest(77, "Sari")
		local inbox = harness.inbox[friend]
		act("ClientReady")
		act("TeamAsk", USER) -- there is no shift yet
		equal(received.TeamRequest, nil)
		chooseShift("Morning", "Lung")
		equal(#inbox.TeamList[1], 1)
		act("TeamAsk", USER)
		press("DeclineTeam", "Panels")
		equal(inbox.ClinicState, nil)
		act("TeamAsk", USER) -- too soon after a no
		equal(screens.Panels:FindFirstChild("AcceptTeam", true), nil)
		harness.advance(21)
		act("TeamAsk", USER)
		assert(shows("Sari ingin membantu", "Panels"), "the question")
		press("AcceptTeam", "Panels")
		equal(inbox.ClinicState[1].role, "Nurse")
		equal(#snapshot().team, 2)
		assert(shows("Dokter · 2", "ShiftHud"), "team size")
		equal(#harness.Workspace.ClinicPatients:GetChildren() >= 1, true)

		-- Someone who has just arrived gets the list of teams, and nobody else does.
		received.TeamList, inbox.TeamList = nil, nil
		act("ClientReady")
		assert(inbox.TeamList, "told")
		equal(received.TeamList, nil)

		-- The friend calls the patient; the action needs them to be in reception.
		friend.Character.HumanoidRootPart.CFrame = harness.roblox.CFrame.new(-32, 3, 0)
		act("ClinicAction", { type = "Call" })
		equal(snapshot().patient.called, true)
		if not snapshot().patient.airborne then
			equal(snapshot().stage, "Anamnesis")
		end
		-- A nurse does not decide the treatment.
		friend.Character.HumanoidRootPart.CFrame = room(snapshot().room):GetAttribute("Frame")
		act("ClinicAction", { type = "Treat", diagnosis = "Asthma", therapy = "Inhaler" })
		equal(inbox.ClinicState[2].ok, false)
		harness.part(friend)
		harness.settle()
		equal(#snapshot().team, 1)
		remotes.ClinicLeave:FireServer()
		harness.settle()
	end)

	test("a player's room keeps their name and decorations, and is free again later", function()
		local mine = snapshot() and nil
		for _, id in ClinicConfig.consultRooms do
			if room(id):GetAttribute("Owner") == USER then
				mine = room(id)
			end
		end
		assert(mine, "claimed by starting a shift")
		equal(mine.Furniture.OwnerPlate.SurfaceGui.TextLabel.Text, "dr. Tester")
		local coins = received.ClinicProfile[1].coins
		press("open_room", "OsceGui")
		press("slot_desk", "Panels")
		press("item_desk_cactus", "Panels")
		equal(received.ClinicProfile[1].coins, coins - 40)
		assert(#mine.Decorations:GetChildren() >= 4, "built")
		press("item_desk_cactus", "Panels") -- takes it away, but it stays owned
		equal(#mine.Decorations:GetChildren(), 0)
		press("item_desk_cactus", "Panels")
		equal(received.ClinicProfile[1].coins, coins - 40)
		remotes.RoomDecorate:FireServer("corner", "desk_cactus") -- not for that place
		harness.settle()
		equal(received.ClinicProfile[1].room.corner, nil)
		press("CloseWindow", "Panels")

		-- The building shows it: the light over the door, the queue and the top doctors.
		harness.settle(1.2)
		local colors = server.require(harness.Shared.Body.Build).colors
		equal(mine.StatusLight.Color, colors.used)
		local function boardShows(board, text)
			for _, label in building[board].SurfaceGui:GetChildren() do
				if string.find(label.Text, text, 1, true) then
					return true
				end
			end
			return false
		end
		assert(boardShows("QueueBoard", "Poli 1: dipakai"), "the queue board")
		assert(boardShows("QueueBoard", "Poli 6: kosong"), "a free room on the queue board")
		assert(boardShows("FameBoard", "1. dr. Tester"), "the wall of top doctors")

		-- Another player cannot take it, and gets another one.
		local other, act = harness.guest(78, "Budi")
		for _, id in ClinicConfig.consultRooms do
			if room(id) == mine then
				act("RoomClaim", id)
			end
		end
		equal(mine:GetAttribute("Owner"), USER)
		act("RoomClaim", "Consult6")
		equal(room("Consult6"):GetAttribute("Owner"), 78)
		act("RoomDecorate", "corner", "corner_fish")
		equal(harness.inbox[other].Notice[1].EN, "You do not have enough coins.")
		harness.part(other)
		equal(room("Consult6"):GetAttribute("Owner"), nil)
	end)

	test("on a phone every button is large enough for a finger", function()
		harness.setScreen(750, 332, true)
		harness.settle()
		local Theme = client.require(harness.Client.UI.UITheme)
		equal(Theme.compact, true)
		local function check(layer)
			for _, button in screens[layer]:GetDescendants() do
				local size = if button:IsA("GuiButton") then button.Size.Y else nil
				if size and size.Scale == 0 then
					assert(
						size.Offset * Theme.scale >= 44,
						`{button.Name} is {size.Offset * Theme.scale} high`
					)
				end
			end
		end
		check("OsceGui")
		for _, name in { "settings", "codex", "teams", "room" } do
			press("open_" .. name, "OsceGui")
			check("Panels")
			press("CloseWindow", "Panels")
		end
		harness.setScreen(1280, 720, false)
		harness.settle()
		equal(Theme.compact, false)
		equal(Theme.touch, 44)
	end)

	test("the case book, the volumes and the decorations are saved", function()
		press("open_codex", "OsceGui")
		local solved = received.ClinicProfile[1].codex
		local id = next(solved)
		assert(id, "a correct patient opened a page")
		assert(shows("/28", "Panels"), "count")
		press("codex_All", "Panels")
		press("page_" .. (if string.find(id, "ankle") then "ankle" else id), "Panels")
		assert(shows("Pertanyaan kunci", "Panels"), "page")
		press("CloseWindow", "Panels")
		press("open_settings", "OsceGui")
		local function choose(name, index)
			local row = screens.Panels:FindFirstChild("Setting_" .. name, true)
			harness.signal(row.Options[`option_{index}`], "Activated"):Fire()
			harness.settle()
		end
		choose("language", 2)
		assert(shows("Settings", "Panels"), "English")
		choose("language", 1)
		assert(shows("Pengaturan", "Panels"), "Indonesian")
		choose("path", 2)
		-- Without shadows the sun would shine through the roof at full strength.
		local Lighting = harness.game:GetService("Lighting")
		local sun = Lighting.Brightness
		choose("saver", 2)
		assert(Lighting.Brightness < sun / 4, "weaker sun")
		choose("saver", 1)
		equal(Lighting.Brightness, sun)
		-- Drag the slider: from half to a quarter, and further than its left end.
		local roblox = harness.roblox
		local Input = harness.game:GetService("UserInputService")
		local slider = screens.Panels:FindFirstChild("Setting_ambience", true).Slider
		local ambience = harness.game:GetService("SoundService").Master.Ambience
		local finger = { UserInputType = roblox.Enum.UserInputType.Touch }
		finger.Position = roblox.Vector3.new(640, 0, 0)
		harness.signal(slider, "InputBegan"):Fire(finger)
		equal(ambience.Volume, 0.5)
		finger.Position = roblox.Vector3.new(320, 0, 0)
		harness.signal(Input, "InputChanged"):Fire(finger)
		equal(ambience.Volume, 0.25)
		finger.Position = roblox.Vector3.new(-50, 0, 0)
		harness.signal(Input, "InputChanged"):Fire(finger)
		harness.signal(Input, "InputEnded"):Fire(finger)
		harness.settle()
		equal(ambience.Volume, 0)
		finger.Position = roblox.Vector3.new(640, 0, 0)
		harness.signal(Input, "InputChanged"):Fire(finger)
		equal(ambience.Volume, 0) -- let go
		press("CloseWindow", "Panels")
		local ProfileService = server.require(harness.Server.Services.ProfileService)
		ProfileService.forget(USER)
		harness.settle(0.1)
		local saved = harness.stored[KEY]
		equal(saved.version, 2)
		equal(saved.settings.ambience, 0)
		equal(saved.settings.path, 0)
		equal(saved.settings.language, 0)
		equal(saved.room.desk, "desk_cactus")
		equal(saved.owned.desk_cactus, true)
		assert(saved.codex[id] == 100, "best result")
		equal(saved.xp > 990, true)
		for _, name in
			{ "click", "coins", "music", "open", "close", "gear", "wash", "paper", "streak", "fanfare" }
		do
			assert(harness.played[name], name)
		end
	end)

	test("the server gave no warnings", function()
		equal(table.concat(harness.warnings, "\n"), "")
	end)

	task.cancel(clientThread)
end
