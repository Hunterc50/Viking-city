--[[
	SaveService
	Saves each player's village with a DataStore, so it's still there next
	time: buildings (type and spot), resources, research, villagers (name,
	age, child or adult), happiness and the day count.

	Saves every Config.AutosaveSeconds, when the player leaves, and when the
	server shuts down. Loading happens in ColonyService:Create.

	DataStores only work in a PUBLISHED place with API access turned on
	(Studio: File > Publish to Roblox, then Game Settings > Security >
	"Enable Studio Access to API Services"). Without that, the game runs
	normally and simply tells the player that saving is off.

	If loading fails (DataStores down), saving is switched off for that
	player for the session, so a fresh village can never overwrite a good save.
]]

local DataStoreService = game:GetService("DataStoreService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)

local SaveService = {}

local services
local store = nil
local storeError = nil
local SAVE_VERSION = 1

-- The saga's goals in their first order, to place old saves in the new one.
local OLD_SAGA = {
	"Food first", "Fell your first trees", "A woodcutter's hut", "Break some stone", "The hunt",
	"Strike a bargain", "Room to grow", "Keepers of lore", "New knowledge", "A growing village",
	"Plunder Greywater", "Shipwrights", "Take to the sea", "Master of the fjord", "Hold the line",
	"A chieftain's hall", "Fishers of the fjord", "Shield wall!", "Storm the gate", "Mead for the hall",
	"The wolf winter",
}

function SaveService:Init(allServices)
	services = allServices
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("VikingCity_Villages_v1")
	end)
	if ok then
		store = result
	else
		storeError = tostring(result)
	end
end

local function keyFor(player: Player): string
	return "village_" .. player.UserId
end

-- Loads a player's saved village. Returns data or nil, and whether saving is safe.
function SaveService:Load(player: Player): (any, boolean)
	if not store then
		return nil, false
	end
	local data
	local ok, err
	for attempt = 1, 3 do
		ok, err = pcall(function()
			data = store:GetAsync(keyFor(player))
		end)
		if ok then
			break
		end
		task.wait(attempt)
	end
	if not ok then
		warn("[SaveService] couldn't load " .. player.Name .. ": " .. tostring(err))
		storeError = tostring(err)
		return nil, false
	end
	if type(data) ~= "table" or data.version ~= SAVE_VERSION then
		return nil, true
	end
	return data, true
end

-- Turns a colony into plain data a DataStore can hold.
function SaveService:Snapshot(colony)
	local buildings = {}
	for _, b in colony.buildings do
		table.insert(buildings, { t = b.type, x = b.cx, z = b.cz, r = b.rot })
	end
	local villagers = {}
	local index = {}
	for _, v in colony.villagers do
		table.insert(villagers, v)
		index[v.id] = #villagers
	end
	for i, v in villagers do
		local parents = {}
		for _, pid in v.parents or {} do
			table.insert(parents, index[pid])
		end
		villagers[i] = { n = v.name, c = v.isChild, a = v.age, p = v.partner and index[v.partner], f = parents, w = v.warrior or nil }
	end
	local resources = {}
	for name, amount in colony.resources do
		resources[name] = math.floor(amount)
	end
	local tech = {}
	for id in colony.tech do
		table.insert(tech, id)
	end
	return {
		version = SAVE_VERSION,
		savedAt = os.time(),
		resources = resources,
		tech = tech,
		buildings = buildings,
		villagers = villagers,
		happiness = colony.happiness,
		day = colony.day,
		quest = colony.quest,
		-- by title too, so adding new goals to the saga never skips or repeats one
		questTitle = Config.Quests[colony.quest or 1] and Config.Quests[colony.quest or 1].Title or nil,
		rank = colony.rank,
		stats = colony.stats,
		land = colony.land,
		relations = colony.relations,
		rites = colony.rites,
		clan = colony.clan,
		warbandMode = colony.warband and colony.warband.mode == "follow" and "follow" or nil,
	}
end

-- Rebuilds a colony from saved data (called on a fresh, empty colony).
function SaveService:Restore(colony, data)
	for name, amount in data.resources or {} do
		if type(amount) == "number" then
			colony.resources[name] = amount
		end
	end
	for _, id in data.tech or {} do
		if Config.Tech[id] then
			colony.tech[id] = true
		end
	end
	colony.happiness = tonumber(data.happiness) or colony.happiness
	colony.day = tonumber(data.day) or colony.day
	colony.quest = tonumber(data.quest) or 1
	-- saves from before goals were saved by title used the first saga's order
	local title = data.questTitle
	if type(title) ~= "string" and data.quest then
		title = OLD_SAGA[colony.quest]
		if not title and colony.quest > #OLD_SAGA then
			title = "House of the gods" -- finished the old saga: carry on with the new goals at the end
		end
	end
	if type(title) == "string" then
		for i, q in Config.Quests do
			if q.Title == title then
				colony.quest = i
				break
			end
		end
	end
	colony.rank = tonumber(data.rank) or 1
	-- land first, so buildings out on the bought ground fit
	local land = tonumber(data.land)
	if land and Config.LandStages[math.floor(land)] then
		colony.land = math.floor(land)
		services.PlotService:ApplyLand(colony)
	end
	if type(data.relations) == "table" then
		colony.relations = {}
		for name, rel in data.relations do
			if type(name) == "string" and type(rel) == "table" then
				colony.relations[name] = {
					mood = tonumber(rel.mood) or 0,
					allied = rel.allied == true,
					deal = rel.deal == true,
					tributeDays = tonumber(rel.tributeDays) or 0,
				}
			end
		end
	end
	if type(data.rites) == "table" then
		colony.rites = {
			feastUntil = tonumber(data.rites.feastUntil) or 0,
			feastReady = tonumber(data.rites.feastReady) or 0,
		}
	end
	if type(data.stats) == "table" then
		for k, n in data.stats do
			if type(k) == "string" and type(n) == "number" then
				colony.stats[k] = n
			end
		end
	end

	local placed = 0
	for _, b in data.buildings or {} do
		if Config.Buildings[b.t] then
			local ok, err = pcall(function()
				services.BuildingService:Create(colony, b.t, b.x, b.z, b.r)
			end)
			if ok then
				placed += 1
			else
				warn("[SaveService] skipped a " .. tostring(b.t) .. ": " .. tostring(err))
			end
		end
	end
	if placed == 0 then
		services.BuildingService:PlaceStarting(colony)
	end

	local villagers = data.villagers or {}
	local made = {}
	for i, saved in villagers do
		made[i] = services.VillagerService:Add(colony, saved.c == true, nil, type(saved.n) == "string" and saved.n or nil, tonumber(saved.a) or 0)
		if saved.w == true and saved.c ~= true then
			made[i].warrior = true
			services.VillagerService:Rebuild(colony, made[i])
		end
	end
	if type(data.clan) == "string" then
		colony.clan = data.clan
		services.ClanService:ApplyAll(colony)
	end
	if data.warbandMode == "follow" then
		colony.warband = { mode = "follow" }
	end
	-- re-link families
	for i, saved in villagers do
		local v = made[i]
		local partner = saved.p and made[saved.p]
		if partner then
			v.partner = partner.id
		end
		if type(saved.f) == "table" then
			v.parents = {}
			for _, pi in saved.f do
				if made[pi] then
					table.insert(v.parents, made[pi].id)
				end
			end
		end
	end
	for _, v in made do
		services.VillagerService:RefreshLabel(colony, v)
	end
	if #villagers == 0 then
		services.VillagerService:SpawnStarting(colony)
	end
	task.defer(function()
		services.ToolService:ApplyArmor(colony.player)
	end)
end

-- Saves still being written. The server waits for these before it shuts
-- down, so the last player to leave never loses their village.
local pending = 0

local function write(key: string, data)
	pending += 1
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			store:SetAsync(key, data)
		end)
		if ok then
			break
		end
		warn("[SaveService] save failed (try " .. attempt .. "): " .. tostring(err))
		if attempt < 3 then
			task.wait(attempt * 2)
		end
	end
	pending -= 1
end

function SaveService:Save(colony)
	if not store or not colony.canSave then
		return
	end
	local ok, data = pcall(self.Snapshot, self, colony)
	if not ok then
		warn("[SaveService] couldn't pack up a village: " .. tostring(data))
		return
	end
	task.spawn(write, keyFor(colony.player), data)
end

-- Explains in the message feed why saving is off.
function SaveService:WhyOff(): string
	local e = (storeError or ""):lower()
	if e:find("403") or e:find("publish") or e:find("api") then
		return "Saving is off: publish the game and turn on API access in Game Settings > Security (see README)."
	end
	return "Saving is off right now (DataStores unavailable). Your village won't be saved this time."
end

function SaveService:Start()
	game:BindToClose(function()
		for _, colony in services.ColonyService:All() do
			self:Save(colony)
		end
		-- Roblox gives a closing server about 30 seconds.
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.25)
		end
	end)

	while true do
		task.wait(Config.AutosaveSeconds)
		for _, colony in services.ColonyService:All() do
			self:Save(colony)
		end
	end
end

return SaveService
