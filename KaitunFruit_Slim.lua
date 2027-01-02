--[[
	Kaitun Fruit for Blox Fruits
	UI: RealKid UINIU (load tu CDN)
	Chay bang executor, mo tab Kaitun de bat.
--]]

-- ===== RealKid UI (load tu CDN, giong loader cua RealKid) =====
local RealKidUI
for _ = 1, 6 do
	local ok, lib = pcall(function()
		return loadstring(game:HttpGet("https://cdnrealkidhub.pages.dev/UINIU.LUA"))()
	end)
	if ok and lib then
		RealKidUI = lib
		break
	end
	task.wait(2)
end
assert(RealKidUI, "[Kaitun Fruit] Không tải được RealKid UI (kiểm tra mạng / CDN)")

-- ===== Kaitun Fruit logic =====
-- ============================================================
--  Kaitun Fruit for Blox Fruits
--  UI: RealKid UINIU (load tu CDN)
--  Logic tham khao: 01_RealKidHub_BloxFruits.lua / 02_AnhDoMixi / 09_RealKidHop
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer

local HOP_FRUIT = "Fruit (tìm trái)"
local HOP_CHANCE = "Server khả năng cao có trái"
local HOP_PIRATE = "Pirate Raid (Castle)"
local HOP_FACTORY = "Factory Raid"
local HOP_RANDOM = "Server ngẫu nhiên"
local HOP_OPTIONS = { HOP_FRUIT, HOP_CHANCE, HOP_PIRATE, HOP_FACTORY, HOP_RANDOM }
local REZHUB_API = "https://rezhub.tech/api/v1/data/recent"
local DEFAULT_SCRIPT_URL = "https://raw.githubusercontent.com/baoxzqvii/BloxFruit/refs/heads/main/KaitunFruit_Slim.lua"
local HARVEST_NATURAL = "Fruit spawn tự nhiên"
local HARVEST_DROPPED = "Fruit không tự nhiên"
local HARVEST_BOTH = "Cả hai"
local HARVEST_OPTIONS = { HARVEST_BOTH, HARVEST_NATURAL, HARVEST_DROPPED }
local OLD_HOP_4H = "Server gần 4 hour"
local TEAM_OPTIONS = { "Pirates", "Marines" }
local WEAPON_OPTIONS = { "Melee", "Blox Fruit", "Sword", "Gun" }
local PIRATE_RAID_CENTER = Vector3.new(-5077.81, 314.8, -2982.93)
local FACTORY_POINT = Vector3.new(448.46756, 204.356781, -441.389252)
local PIRATE_RAID_MOBS = {
	["Galley Pirate"] = true, ["Swan Pirate"] = true, ["Galley Captain"] = true,
	["Raider"] = true, ["Mercenary"] = true, ["Vampire"] = true, ["Zombie"] = true,
	["Snow Trooper"] = true, ["Winter Warrior"] = true, ["Lab Subordinate"] = true,
	["Horned Warrior"] = true, ["Magma Ninja"] = true, ["Lava Pirate"] = true,
	["Ship Deckhand"] = true, ["Ship Engineer"] = true, ["Ship Steward"] = true,
	["Ship Officer"] = true, ["Arctic Warrior"] = true, ["Snow Lurker"] = true,
	["Sea Soldier"] = true, ["Water Fighter"] = true,
}
local RARITY_ORDER = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
-- giữ server thêm 15s sau lần cuối thấy raid (trước đây 30s)
local RAID_HOLD = 15
local FRUIT_NAMES = {
	"Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Spike",
	"Flame", "Ice", "Sand", "Dark", "Eagle", "Diamond",
	"Light", "Rubber", "Ghost", "Magma",
	"Quake", "Buddha", "Love", "Creation", "Spider", "Sound", "Phoenix", "Portal",
	"Lightning", "Pain", "Blizzard",
	"Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", "Gas", "Spirit", "Tiger",
	"Yeti", "Magnet", "Venom", "Kitsune", "Control", "Dragon",
	-- unavailable nhung van co the xuat hien / bi drop
	"Kilo", "Chop", "Falcon", "Revive", "Barrier", "Door", "String", "Rumble",
	"Paw", "Soul", "Leopard", "Meme",
}
local RARITY_COLOR = {
	Common = 0x9AA0A6,
	Uncommon = 0x4CAF50,
	Rare = 0x2196F3,
	Legendary = 0xFFB300,
	Mythical = 0xB39DDB,
	Unknown = 0x607D8B,
}

-- Mau chu hien thi theo game (giong anh status cua nighthub):
-- Legendary tim, Mythical do
local RARITY_UI_COLOR = {
	Common = 0x9AA0A6,
	Uncommon = 0x4CAF50,
	Rare = 0x2196F3,
	Legendary = 0xC77DFF,
	Mythical = 0xFF4747,
	Unknown = 0x607D8B,
}

local function toColor(hex)
	return Color3.fromRGB(
		bit32.band(bit32.rshift(hex, 16), 255),
		bit32.band(bit32.rshift(hex, 8), 255),
		bit32.band(hex, 255)
	)
end

-- Gia Beli tung trai (fallback khi FruitInfo khong co field gia).
-- So khop bang status cua game/nighthub.
local FRUIT_PRICE = {
	Rocket = 5000, Spin = 7500, Blade = 30000, Spring = 60000, Bomb = 80000,
	Smoke = 100000, Spike = 180000, Kilo = 12000, Chop = 70000,
	Flame = 250000, Ice = 350000, Sand = 420000, Dark = 500000, Eagle = 550000,
	Diamond = 600000, Falcon = 300000, Revive = 400000,
	Light = 650000, Rubber = 750000, Ghost = 940000, Magma = 960000,
	Barrier = 800000, Door = 950000,
	Quake = 1000000, Buddha = 1200000, Love = 1300000, Creation = 1400000,
	Spider = 1500000, Sound = 1700000, Phoenix = 1800000, Portal = 1900000,
	Lightning = 2100000, Pain = 2300000, Blizzard = 2400000,
	String = 2000000, Rumble = 2100000, Paw = 2300000,
	Gravity = 2500000, Mammoth = 2700000, ["T-Rex"] = 2700000, Dough = 2800000,
	Shadow = 2900000, Gas = 3200000, Spirit = 3400000, Tiger = 2800000,
	Yeti = 3000000, Magnet = 2600000, Venom = 3000000, Kitsune = 8000000,
	Control = 3200000, Dragon = 3500000, Soul = 2600000, Leopard = 5000000,
	Meme = 150000,
}

-- Dung khi khong require duoc module FruitInfo cua game (chi la fallback)
-- Theo wiki Blox Fruits (42 trai hien tai + trai unavailable van co the drop)
local FALLBACK_RARITY = {
	-- Common
	Rocket = "Common", Spin = "Common", Blade = "Common", Spring = "Common",
	Bomb = "Common", Smoke = "Common", Spike = "Common", Kilo = "Common", Chop = "Common",
	-- Uncommon
	Flame = "Uncommon", Ice = "Uncommon", Sand = "Uncommon", Dark = "Uncommon",
	Eagle = "Uncommon", Diamond = "Uncommon", Falcon = "Uncommon", Revive = "Uncommon",
	-- Rare
	Light = "Rare", Rubber = "Rare", Ghost = "Rare", Magma = "Rare",
	Barrier = "Rare", Door = "Rare",
	-- Legendary
	Quake = "Legendary", Buddha = "Legendary", Love = "Legendary", Creation = "Legendary",
	Spider = "Legendary", Sound = "Legendary", Phoenix = "Legendary", Portal = "Legendary",
	Lightning = "Legendary", Pain = "Legendary", Blizzard = "Legendary",
	String = "Legendary", Rumble = "Legendary", Paw = "Legendary",
	-- Mythical
	Gravity = "Mythical", Mammoth = "Mythical", ["T-Rex"] = "Mythical", Dough = "Mythical",
	Shadow = "Mythical", Gas = "Mythical", Spirit = "Mythical", Tiger = "Mythical",
	Yeti = "Mythical", Magnet = "Mythical", Venom = "Mythical", Kitsune = "Mythical",
	Control = "Mythical", Dragon = "Mythical", Soul = "Mythical", Leopard = "Mythical",
	Meme = "Mythical",
}

local CFG_FILE = "KaitunFruit_Config.json"
local AVATAR = "https://tr.rbxcdn.com/180DAY-d5470ba3b1b29648c7ac8e16fb89ce36/150/150/Image/Png/noFilter"

local DEFAULTS = {
	ConfigVersion = 4,
	Kaitun = false,
	AutoFind = true,
	TweenSpeed = 200,
	AutoStore = true,
	AutoRandom = false,
	RandomInterval = 300,
	AutoTeam = false,
	Team = "Pirates",
	StopOnFruit = false,
	StopFruits = { "Dragon", "Leopard", "Kitsune" },
	AutoHop = true,
	HopMode = HOP_FRUIT,
	HarvestType = HARVEST_BOTH,
	DropRarities = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" },
	HopAfterNoFruit = 3,
	ApiInterval = 8,
	LoadWait = 12,
	AutoLoad = false,
	ScriptUrl = "",
	Icon = "",
	AutoPirateRaid = false,
	AutoFactoryRaid = false,
	AutoBuso = true,
	AutoKen = false,
	WeaponType = "Melee",
	FastAttack = true,
	FruitEsp = false,
	Servers = 0,
	NotifyRaid = true,
	AttackDelay = 0.1,
	WebhookUrl = "",
	NotifyFruit = true,
	NotifyStore = true,
	NotifyHop = true,
	Rarities = { "Legendary", "Mythical" },
	NotifyUI = true,
	AntiAfk = true,
	RecentServers = {},
}

local state = {}
for k, v in pairs(DEFAULTS) do
	if type(v) == "table" then
		state[k] = table.clone(v)
	else
		state[k] = v
	end
end

local function loadConfig()
	if not (isfile and readfile) then
		return
	end
	local ok, raw = pcall(function()
		return readfile(CFG_FILE)
	end)
	if not ok or type(raw) ~= "string" or raw == "" then
		return
	end
	local ok2, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok2 or type(data) ~= "table" then
		return
	end
	for k, def in pairs(DEFAULTS) do
		local val = data[k]
		if type(def) == "table" then
			if type(val) == "table" then
				if k == "Rarities" or k == "RecentServers" or k == "StopFruits" or k == "DropRarities" then
					local clean = {}
					for _, item in ipairs(val) do
						if type(item) == "string" then
							clean[#clean + 1] = item
						end
					end
					state[k] = clean
				end
			end
		elseif type(val) == type(def) then
			state[k] = val
		end
	end
	local loadedVersion = tonumber(data.ConfigVersion) or 0
	state.ConfigVersion = 4
	-- migrate config cu: tween 200, cho hop 5s
	if loadedVersion < 2 then
		state.TweenSpeed = 200
		state.HopAfterNoFruit = 5
	end
	if loadedVersion < 3 and data.NaturalFruitOnly == true then
		state.HarvestType = HARVEST_NATURAL
	end
	-- v4: hop theo muc tieu kieu RealKid (vang mat 3s) + khoang quet API 8s
	if loadedVersion < 4 then
		state.HopAfterNoFruit = 3
		state.ApiInterval = 8
	end
	if state.HopMode == OLD_HOP_4H then
		state.HopMode = HOP_CHANCE
	end
	if not table.find(HOP_OPTIONS, state.HopMode) then
		state.HopMode = HOP_FRUIT
	end
	if not table.find(HARVEST_OPTIONS, state.HarvestType) then
		state.HarvestType = HARVEST_BOTH
	end
	if not table.find(TEAM_OPTIONS, state.Team) then
		state.Team = "Pirates"
	end
	if not table.find(WEAPON_OPTIONS, state.WeaponType) then
		state.WeaponType = "Melee"
	end
	local cleanRarities = {}
	for _, r in ipairs(state.Rarities or {}) do
		if table.find(RARITY_ORDER, r) then
			table.insert(cleanRarities, r)
		end
	end
	state.Rarities = cleanRarities
	local cleanDrop = {}
	for _, r in ipairs(state.DropRarities or {}) do
		if table.find(RARITY_ORDER, r) then
			table.insert(cleanDrop, r)
		end
	end
	state.DropRarities = cleanDrop
	local cleanStops = {}
	for _, name in ipairs(state.StopFruits or {}) do
		if type(name) == "string" and name ~= "" then
			cleanStops[#cleanStops + 1] = name
		end
	end
	state.StopFruits = cleanStops
	-- giong RealKid: team luu o getgenv().Team
	local env = type(getgenv) == "function" and getgenv() or nil
	if type(env) == "table" then
		env.Team = state.Team
	end
end

loadConfig()
do
	local env = type(getgenv) == "function" and getgenv() or nil
	if type(env) == "table" then
		env.Team = state.Team
	end
end

local saveToken = 0
local function saveNow()
	saveToken = saveToken + 1
	if not writefile then
		return
	end
	pcall(function()
		writefile(CFG_FILE, HttpService:JSONEncode(state))
	end)
end

local function save()
	saveToken = saveToken + 1
	local mine = saveToken
	task.delay(1, function()
		if mine == saveToken then
			saveNow()
		end
	end)
end

local Window
local webhookStatus
local lastStatusText
local lock = false
local lastFruitSeen = os.clock()
local sessionStart = os.clock()
local collected = 0
local hopping = false
local lastHopAttempt = 0
local lastHopWarn = 0
local randomNext = 0
local lastErrorNotify = 0
local raidNotifyAt = { ["Pirate Raid"] = 0, ["Factory Raid"] = 0 }
local recentSet = {}
local fruitList = nil
local fruitListAt = 0
local uptimeWarned = false
local ignoredFruits = {}
local targetAbsentSince = nil
local raidHoldUntil = 0
local raidActive = false

for _, id in ipairs(state.RecentServers or {}) do
	recentSet[id] = true
end

-- ============================================================
-- Helpers
-- ============================================================

local function formatUptime(sec)
	if type(sec) ~= "number" then
		return "?"
	end
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	if h > 0 then
		return h .. "h " .. m .. "m"
	end
	return m .. "m"
end

local function seaName()
	local id = game.PlaceId
	if id == 2753915549 or id == 85211729168715 then
		return "Sea 1"
	elseif id == 4442272183 or id == 79091703265657 then
		return "Sea 2"
	elseif id == 7449423635 or id == 100117331123089 then
		return "Sea 3"
	end
	return "Sea ?"
end

local function notifyUI(title, content, kind)
	if not state.NotifyUI or not Window or not Window.Alive then
		return
	end
	pcall(function()
		Window:Notify({
			Title = title,
			Content = tostring(content),
			Type = kind or "Info",
			Duration = 3.5,
		})
	end)
end

local function setStatus(text)
	if text == lastStatusText then
		return
	end
	lastStatusText = text
	if Window and Window.Alive then
		pcall(function()
			Window:SetStatus("kaitun", text)
		end)
	end
end

local function mutedError(msg)
	local now = os.clock()
	if now - lastErrorNotify > 20 then
		lastErrorNotify = now
		notifyUI("Lỗi Kaitun", tostring(msg), "Error")
	end
end

local function resolveRequest()
	if type(request) == "function" then
		return request
	end
	if type(http_request) == "function" then
		return http_request
	end
	if type(syn) == "table" and type(syn.request) == "function" then
		return syn.request
	end
	if type(http) == "table" and type(http.request) == "function" then
		return http.request
	end
	return nil
end
local requestFn = resolveRequest()

local function sendEmbed(title, desc, color, fields)
	if state.WebhookUrl == "" then
		return false, "Chưa nhập webhook URL"
	end
	if not requestFn then
		return false, "Executor không hỗ trợ request"
	end
	local payload = {
		username = "Kaitun Fruit",
		avatar_url = AVATAR,
		embeds = { {
			title = title,
			description = desc or "",
			color = color or 0x7C60F6,
			fields = fields or {},
			footer = { text = "Kaitun Fruit • Blox Fruits" },
			timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
			thumbnail = { url = AVATAR },
		} },
		allowed_mentions = { parse = {} },
	}
	local body = HttpService:JSONEncode(payload)
	local ok, res = pcall(function()
		return requestFn({
			Url = state.WebhookUrl,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = body,
		})
	end)
	if not ok then
		return false, tostring(res)
	end
	local code = type(res) == "table" and tonumber(res.StatusCode) or nil
	if code == 204 or code == 200 then
		return true, code
	end
	return false, code and ("HTTP " .. tostring(code)) or "Không có phản hồi"
end

local function getFruitList()
	if fruitList and next(fruitList) ~= nil then
		return fruitList
	end
	if fruitList and os.clock() - fruitListAt < 30 then
		return fruitList
	end
	fruitListAt = os.clock()
	local ok, mod = pcall(function()
		local m = ReplicatedStorage:FindFirstChild("FruitInfo")
		if not m then
			local modules = ReplicatedStorage:FindFirstChild("Modules")
			m = modules and modules:FindFirstChild("FruitInfo")
		end
		return m and require(m)
	end)
	if ok and type(mod) == "table" and type(mod.List) == "table" then
		fruitList = mod.List
	else
		fruitList = fruitList or {}
	end
	return fruitList
end

local function baseName(name)
	if type(name) ~= "string" or name == "" then
		return "?"
	end
	local n = name:gsub("%s*Fruit%s*$", "")
	if n == "" then
		return "Fruit"
	end
	local list = getFruitList()
	local bestKey
	for key in pairs(list) do
		if type(key) == "string" and #key > 1 and n:sub(1, #key) == key then
			if bestKey == nil or #key > #bestKey then
				bestKey = key
			end
		end
	end
	if bestKey then
		return bestKey
	end
	local dup = n:match("^(.-)%-%1$")
	if dup then
		return dup
	end
	local first = n:match("^([^%-]+)")
	if first and #first > 1 then
		return first
	end
	return n
end

local function getRarity(name)
	local list = getFruitList()
	local base = baseName(name)
	local data = list[name] or list[base]
	if not data then
		for key, val in pairs(list) do
			if type(key) == "string" and base:sub(1, #key) == key then
				data = val
				break
			end
		end
	end
	local r
	if type(data) == "table" then
		r = data.Rarity
		if type(r) == "table" then
			r = r.Name
		end
		if r == nil then
			r = data.RarityValue
		end
	end
	if type(r) == "number" then
		r = RARITY_ORDER[r]
	end
	if type(r) ~= "string" then
		r = FALLBACK_RARITY[base]
	end
	if type(r) ~= "string" then
		r = "Unknown"
	end
	return r
end

local function rarityPasses(rarity)
	local list = type(state.Rarities) == "table" and state.Rarities or {}
	if #list == 0 then
		return false
	end
	if rarity == "Unknown" then
		return true
	end
	return table.find(list, rarity) ~= nil
end

-- ============================================================
-- Danh sach trai da nhat (cho tab Status)
-- ============================================================
local function formatNumber(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- Gia Beli: uu tien field cua game, khong co thi lay bang fallback
local function fruitPrice(name)
	local base = baseName(name)
	local list = getFruitList()
	local data = list[name] or list[base]
	if type(data) == "table" then
		for _, key in ipairs({ "Price", "Beli", "Cost", "Value", "ShopPrice" }) do
			local v = tonumber(data[key])
			if v and v > 0 then
				return v
			end
		end
	end
	return FRUIT_PRICE[base] or 0
end

-- Anh trai: lay tu tool dang cam (luc nhat), hoac tu FruitInfo
local function toolTexture(tool)
	if not tool then
		return nil
	end
	local handle = tool:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		local decal = handle:FindFirstChildWhichIsA("Decal")
		if decal and decal.Texture ~= "" then
			return decal.Texture
		end
		if handle.TextureID and handle.TextureID ~= "" then
			return handle.TextureID
		end
	end
	local decal = tool:FindFirstChildWhichIsA("Decal", true)
	return decal and decal.Texture ~= "" and decal.Texture or nil
end

local collectedList = {}
local collectedIndex = {}
local collectedVersion = 0

-- Rarity / giá Beli / sprite lấy từ chính game (giống Night Hub):
-- ItemConfig + IdMap.PhysicalMoveset -> Quality (Rarity, MoneyPrice)
-- SpriteMap.PhysicalMovesets -> Image + ImageRect*
local fruitInfoCache = {}
local function gameFruitInfo(name)
	local base = baseName(name)
	local cached = fruitInfoCache[base]
	if cached then
		return cached
	end
	local rarity, price, sprite
	local ok, q = pcall(function()
		return require(ReplicatedStorage.ItemConfig).match(
			require(ReplicatedStorage.IdMap).PhysicalMoveset[base]
		):unwrap().Quality
	end)
	if ok and type(q) == "table" then
		rarity = q.Rarity
		price = tonumber(q.MoneyPrice)
	end
	local okSprite, sp = pcall(function()
		return require(ReplicatedStorage.SpriteMap).PhysicalMovesets[base .. "1"]
	end)
	if okSprite and type(sp) == "table" then
		sprite = sp
	end
	local info = {
		rarity = type(rarity) == "string" and rarity or getRarity(base),
		price = (price and price > 0) and price or fruitPrice(base),
		sprite = sprite,
	}
	-- chỉ cache khi có sprite; chưa có thì lần sau thử lại
	if sprite then
		fruitInfoCache[base] = info
	end
	return info
end

local function recordFruit(name, tool)
	local base = baseName(name)
	local entry = collectedIndex[base]
	if not entry then
		local info = gameFruitInfo(base)
		entry = {
			name = base,
			count = 0,
			price = info.price,
			rarity = info.rarity,
			sprite = info.sprite,
			icon = toolTexture(tool),
		}
		collectedIndex[base] = entry
		collectedList[#collectedList + 1] = entry
	end
	entry.count = entry.count + 1
	if not entry.icon then
		entry.icon = toolTexture(tool)
	end
	collectedVersion = collectedVersion + 1
end

local function getFruitOptions()
	local names = {}
	local seen = {}
	local function add(n)
		if type(n) == "string" and n ~= "" and not seen[n] then
			seen[n] = true
			names[#names + 1] = n
		end
	end
	for _, n in ipairs(FRUIT_NAMES) do
		add(n)
	end
	local ok, list = pcall(getFruitList)
	if ok and type(list) == "table" then
		for key in pairs(list) do
			add(key)
		end
	end
	table.sort(names)
	return names
end

local function webhookFruit(name, action)
	if state.WebhookUrl == "" then
		return
	end
	if action == "found" and not state.NotifyFruit then
		return
	end
	if action == "store" and not state.NotifyStore then
		return
	end
	local rarity = getRarity(name)
	if not rarityPasses(rarity) then
		return
	end
	local display = baseName(name)
	local title
	if action == "store" then
		title = "📦 Đã cất trái: " .. display
	else
		title = "🍎 Đã nhặt trái: " .. display
	end
	sendEmbed(title, "**Tài khoản:** ||" .. plr.Name .. "||", RARITY_COLOR[rarity] or RARITY_COLOR.Unknown, {
		{ name = "Độ hiếm", value = "```" .. rarity .. "```", inline = true },
		{ name = "Sea / Place", value = seaName() .. " / `" .. tostring(game.PlaceId) .. "`", inline = true },
		{ name = "Server", value = "`" .. tostring(game.JobId) .. "`", inline = false },
	})
end

local function webhookHop(reason, server)
	if not state.NotifyHop or state.WebhookUrl == "" then
		return
	end
	sendEmbed("🔄 Đang hop server", "**Tài khoản:** ||" .. plr.Name .. "||\n**Lý do:** " .. tostring(reason), 0x7C60F6, {
		{ name = "Server mới", value = "`" .. tostring(server.id) .. "`", inline = false },
		{ name = "Người chơi", value = tostring(server.playing or 0) .. "/" .. tostring(server.maxPlayers or 0), inline = true },
		{ name = "Sea / Place", value = seaName() .. " / `" .. tostring(game.PlaceId) .. "`", inline = true },
	})
end

local function webhookRaid(kind, targetName)
	if not state.NotifyRaid or state.WebhookUrl == "" then
		return
	end
	sendEmbed("⚔️ Phát hiện " .. kind, "**Tài khoản:** ||" .. plr.Name .. "||", 0xD32F2F, {
		{ name = "Mục tiêu", value = tostring(targetName), inline = true },
		{ name = "Server", value = "`" .. tostring(game.JobId) .. "`", inline = false },
	})
end

local function invokeServer(...)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local comm = remotes and remotes:FindFirstChild("CommF_")
	if not comm then
		return false
	end
	local args = table.pack(...)
	local ok, res = pcall(function()
		return comm:InvokeServer(table.unpack(args, 1, args.n))
	end)
	return ok, res
end

local function getTeam()
	local env = type(getgenv) == "function" and getgenv() or nil
	local team = type(env) == "table" and env.Team or nil
	return type(team) == "string" and team or state.Team or "Pirates"
end

-- Team hien tai cua nhan vat: nil khi con trung lap (chua chon team)
local function currentTeam()
	local team = plr.Team
	if team and type(team.Name) == "string" and team.Name ~= "" then
		return team.Name
	end
	return nil
end

local function applyTeam(force)
	if not force and not state.AutoTeam then
		return
	end
	-- giong Util_Fn_7373 cua hub: SetTeam(getgenv().Team)
	local team = getTeam()
	local now = currentTeam()
	if now == team then
		-- da dung team trong setting thi khong doi nua
		setStatus("Team đã đúng: " .. tostring(team))
		return
	end
	local ok = invokeServer("SetTeam", team)
	if ok then
		setStatus("Team: " .. tostring(team))
	end
end

local function characterParts()
	local char = plr.Character
	if not char then
		return nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not hrp then
		return nil, nil
	end
	return hum, hrp
end

-- Di chuyen kieu RealKid Hop: tween tren 1 part trung gian + giu nhan vat
-- (BodyVelocity + noclip) moi Heartbeat, xong thi snap CFrame nhu 09.
local travelPoint = Instance.new("Part")
travelPoint.Name = "KaitunTravelPoint"
travelPoint.Size = Vector3.new(1, 1, 1)
travelPoint.Anchored = true
travelPoint.CanCollide = false
travelPoint.CanTouch = false
travelPoint.CanQuery = false
travelPoint.Transparency = 1
travelPoint.Parent = workspace

local activeMoveTween
local moveTargetPos
local moveHoldConn
local moveHoldVelocity
local moveSavedCollide = {}

local function stopMove()
	local tween = activeMoveTween
	activeMoveTween = nil
	moveTargetPos = nil
	if tween then
		pcall(function()
			tween:Cancel()
		end)
	end
	if moveHoldConn then
		moveHoldConn:Disconnect()
		moveHoldConn = nil
	end
	if moveHoldVelocity then
		pcall(function()
			moveHoldVelocity:Destroy()
		end)
		moveHoldVelocity = nil
	end
	for part, value in pairs(moveSavedCollide) do
		if part.Parent then
			part.CanCollide = value
		end
	end
	table.clear(moveSavedCollide)
end

local function applyMoveHold()
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not (char and hrp) then
		return false
	end
	if not moveHoldVelocity or moveHoldVelocity.Parent ~= hrp then
		if moveHoldVelocity then
			pcall(function()
				moveHoldVelocity:Destroy()
			end)
		end
		moveHoldVelocity = Instance.new("BodyVelocity")
		moveHoldVelocity.Name = "KaitunHold"
		moveHoldVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		moveHoldVelocity.Velocity = Vector3.new(0, 0, 0)
		moveHoldVelocity.Parent = hrp
	end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if moveSavedCollide[part] == nil then
				moveSavedCollide[part] = part.CanCollide
			end
			part.CanCollide = false
		end
	end
	if moveTargetPos then
		hrp.CFrame = CFrame.new(travelPoint.Position) * hrp.CFrame.Rotation
	end
	return true
end

local function moveToCF(targetCF, speed)
	local _, hrp = characterParts()
	if not hrp then
		return false
	end
	local dist = (targetCF.Position - hrp.Position).Magnitude
	stopMove()
	if dist <= 100 then
		hrp.CFrame = targetCF
		travelPoint.CFrame = targetCF
		return true
	end
	travelPoint.CFrame = hrp.CFrame
	moveTargetPos = targetCF.Position
	applyMoveHold()
	moveHoldConn = RunService.Heartbeat:Connect(function()
		if not moveTargetPos then
			return
		end
		if not applyMoveHold() then
			stopMove()
		end
	end)
	local tween = TweenService:Create(
		travelPoint,
		TweenInfo.new(dist / math.max(tonumber(speed) or 350, 1), Enum.EasingStyle.Linear),
		{ Position = targetCF.Position }
	)
	activeMoveTween = tween
	tween.Completed:Connect(function(state)
		if activeMoveTween ~= tween then
			return
		end
		activeMoveTween = nil
		if state == Enum.PlaybackState.Completed then
			local char = plr.Character
			local r = char and char:FindFirstChild("HumanoidRootPart")
			if r and r == hrp and r.Parent then
				r.CFrame = targetCF
			end
		end
		stopMove()
	end)
	tween:Play()
	local deadline = os.clock() + dist / math.max(tonumber(speed) or 350, 1) + 2
	while activeMoveTween and os.clock() < deadline do
		task.wait(0.05)
	end
	if activeMoveTween then
		stopMove()
	end
	return true
end

local function tweenToPos(target, speed)
	if typeof(target) == "CFrame" then
		return moveToCF(target, speed)
	end
	if typeof(target) == "Vector3" then
		return moveToCF(CFrame.new(target), speed)
	end
	return false
end

local function fruitPart(obj)
	if not obj or not obj.Parent then
		return nil
	end
	local handle = obj:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		return handle
	end
	return obj:FindFirstChildWhichIsA("BasePart", true)
end

-- Trai spawn tu nhien cua game chi ten "Fruit" (khong ghi ten trai);
-- trai nguoi choi vut ra ten "... Fruit".
local function isNaturalFruitName(name)
	return type(name) == "string" and name:lower():match("^fruit%s*$") ~= nil
end

-- Kiem tra 1 object co thuoc loai trai dang chon de nhat hay khong
local function harvestsObject(obj)
	if not obj or not obj.Parent then
		return false
	end
	local n = tostring(obj.Name)
	local mode = state.HarvestType or HARVEST_BOTH
	if isNaturalFruitName(n) then
		return mode ~= HARVEST_DROPPED
	end
	if n:sub(-6) ~= " Fruit" then
		return false
	end
	if mode == HARVEST_NATURAL then
		return false
	end
	local rarity = getRarity(n)
	local list = type(state.DropRarities) == "table" and state.DropRarities or {}
	return table.find(list, rarity) ~= nil
end

local function hasHarvestFruit()
	for _, obj in ipairs(workspace:GetChildren()) do
		-- bỏ qua fruit đã bỏ cuộc (không nhặt được) để không kẹt server
		if (obj:IsA("Tool") or obj:IsA("Model")) and not ignoredFruits[obj]
			and harvestsObject(obj) and fruitPart(obj) then
			return true
		end
	end
	return false
end

-- ============================================================
-- ESP trái (kiểu RealKid): Highlight + BillboardGui xuyên tường
-- ============================================================
local espObjects = {}

local function isFruitObject(obj)
	if not (obj and obj.Parent) then
		return false
	end
	if not (obj:IsA("Tool") or obj:IsA("Model")) then
		return false
	end
	local n = tostring(obj.Name)
	return isNaturalFruitName(n) or n:sub(-6) == " Fruit"
end

local function clearFruitEsp()
	for obj, data in pairs(espObjects) do
		if data.highlight then
			data.highlight:Destroy()
		end
		if data.billboard then
			data.billboard:Destroy()
		end
		espObjects[obj] = nil
	end
end

local function fruitEspStep()
	local _, hrp = characterParts()
	local seen = {}
	for _, obj in ipairs(workspace:GetChildren()) do
		local part = isFruitObject(obj) and fruitPart(obj)
		if part then
			seen[obj] = true
			local natural = isNaturalFruitName(obj.Name)
			local display = baseName(obj.Name)
			local rarity = natural and "Unknown" or getRarity(obj.Name)
			local data = espObjects[obj]
			if not data then
				data = {}
				local hl = Instance.new("Highlight")
				hl.Name = "KaitunFruitEsp"
				hl.FillTransparency = 0.45
				hl.OutlineTransparency = 0
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.Adornee = obj
				hl.Parent = obj
				data.highlight = hl

				local bb = Instance.new("BillboardGui")
				bb.Name = "KaitunFruitEsp"
				bb.Adornee = obj
				bb.AlwaysOnTop = true
				bb.MaxDistance = 5000
				bb.Size = UDim2.fromOffset(160, 30)
				bb.StudsOffset = Vector3.new(0, 1.5, 0)
				bb.Parent = obj
				local txt = Instance.new("TextLabel")
				txt.Size = UDim2.fromScale(1, 1)
				txt.BackgroundTransparency = 1
				txt.Font = Enum.Font.GothamBold
				txt.TextSize = 11
				txt.TextStrokeTransparency = 0.35
				txt.Parent = bb
				data.text = txt
				data.billboard = bb
				espObjects[obj] = data
			end
			local color = toColor(RARITY_UI_COLOR[rarity] or RARITY_UI_COLOR.Unknown)
			data.highlight.FillColor = color
			data.highlight.OutlineColor = color
			local dist = hrp and math.floor((part.Position - hrp.Position).Magnitude) or 0
			data.text.TextColor3 = color
			data.text.Text = display .. "\n" .. rarity .. " • " .. dist .. "s"
		end
	end
	for obj, data in pairs(espObjects) do
		if not seen[obj] then
			if data.highlight then
				data.highlight:Destroy()
			end
			if data.billboard then
				data.billboard:Destroy()
			end
			espObjects[obj] = nil
		end
	end
end

-- Rezhub API bao ten trai (Blade Fruit, Ice Fruit...) nhung khong noi ro
-- natural hay do nguoi choi vut ra -> chi loc do hiem, loai trai check sau khi join.
local function rezhubMatches(s)
	local mode = state.HarvestType or HARVEST_BOTH
	if mode == HARVEST_NATURAL then
		return true
	end
	local rarities = type(state.DropRarities) == "table" and state.DropRarities or {}
	for _, fruitName in ipairs(s.fruitNames or {}) do
		if isNaturalFruitName(fruitName) then
			if mode ~= HARVEST_DROPPED then
				return true
			end
		elseif table.find(rarities, getRarity(fruitName)) then
			return true
		end
	end
	return false
end

local function findNearestFruit()
	local _, hrp = characterParts()
	if not hrp then
		return nil, nil
	end
	local now = os.clock()
	for obj, untilTime in pairs(ignoredFruits) do
		if untilTime <= now then
			ignoredFruits[obj] = nil
		end
	end
	local best, bestPart, bestDist
	local naturalObj, naturalPart, naturalDist
	for _, obj in ipairs(workspace:GetChildren()) do
		if (obj:IsA("Tool") or obj:IsA("Model"))
			and not ignoredFruits[obj]
			and harvestsObject(obj) then
			local part = fruitPart(obj)
			if part then
				local d = (part.Position - hrp.Position).Magnitude
				if isNaturalFruitName(obj.Name) then
					if naturalDist == nil or d < naturalDist then
						naturalObj, naturalPart, naturalDist = obj, part, d
					end
				elseif bestDist == nil or d < bestDist then
					best, bestPart, bestDist = obj, part, d
				end
			end
		end
	end
	-- Ưu tiên fruit tự nhiên trước fruit người chơi vứt ra
	if naturalObj then
		return naturalObj, naturalPart
	end
	return best, bestPart
end

local function findFruitTool(name)
	local base = baseName(name)
	local containers = { plr.Character, plr:FindFirstChild("Backpack") }
	for _, container in ipairs(containers) do
		if container then
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") then
					local tn = tool:GetAttribute("OriginalName") or tool.Name
					if tn == name or baseName(tn) == base then
						return tool
					end
				end
			end
		end
	end
	return nil
end

local function snapshotFruitTools()
	local set = {}
	for _, container in ipairs({ plr.Character, plr:FindFirstChild("Backpack") }) do
		if container then
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") then
					set[tool] = true
				end
			end
		end
	end
	return set
end

local function findNewFruitTool(before)
	for _, container in ipairs({ plr.Character, plr:FindFirstChild("Backpack") }) do
		if container then
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") and not before[tool] then
					return tool
				end
			end
		end
	end
end

local function storeTool(tool)
	if not tool or not tool.Parent then
		return false
	end
	local name = tool:GetAttribute("OriginalName") or tool.Name
	invokeServer("StoreFruit", name, tool)
	task.wait(0.45)
	return tool.Parent == nil
end

local function countFruitTools()
	local n = 0
	local containers = { plr.Character, plr:FindFirstChild("Backpack") }
	for _, container in ipairs(containers) do
		if container then
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") then
					n = n + 1
				end
			end
		end
	end
	return n
end

local function storeAllFruits()
	local stored = 0
	local held = plr.Character and plr.Character:FindFirstChildWhichIsA("Tool")
	local raiding = state.AutoPirateRaid or state.AutoFactoryRaid
	local function handle(container)
		if not container then
			return
		end
		for _, tool in ipairs(container:GetChildren()) do
			if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") then
				-- giữ trái đang cầm làm vũ khí khi đang đánh raid
				if not (raiding and tool == held) then
					local name = tool:GetAttribute("OriginalName") or tool.Name
					invokeServer("StoreFruit", name, tool)
					task.wait(0.45)
					if not tool.Parent then
						stored = stored + 1
						webhookFruit(name, "store")
					end
				end
			end
		end
	end
	handle(plr.Character)
	handle(plr:FindFirstChild("Backpack"))
	return stored
end

local GACHA_NPC_NAMES = { "Blox Fruit Gacha", "Zioles" }

local function findNpcPart(name)
	local folders = { workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs"), workspace }
	for _, folder in ipairs(folders) do
		if folder then
			local npc = folder:FindFirstChild(name) or folder:FindFirstChild(name .. " ")
			if npc then
				local hrp = npc:FindFirstChild("HumanoidRootPart")
				if hrp then
					return npc, hrp
				end
				local part = npc:FindFirstChildWhichIsA("BasePart", true)
				if part then
					return npc, part
				end
			end
		end
	end
	return nil, nil
end

local function serverTimeNow()
	local ok, t = pcall(function()
		return workspace:GetServerTimeNow()
	end)
	if ok and type(t) == "number" then
		return t
	end
	return os.time()
end

-- Gacha theo farmfruit: NPC tu NPCManager + GachaClient cua game
local function gachaWalkTarget()
	local ok, npc = pcall(function()
		local manager = require(ReplicatedStorage:WaitForChild("NPCManager", 5))
		local list = manager.getNPCsByName("Blox Fruit Gacha")
		local entry = list and list[1]
		return entry and entry._modelState and entry._modelState._instance
	end)
	if ok and npc then
		local okPivot, pivot = pcall(function()
			return npc:GetPivot()
		end)
		if okPivot and pivot then
			return pivot * CFrame.new(0, 0, -4)
		end
		local hrp = npc:FindFirstChild("HumanoidRootPart")
		if hrp then
			return hrp.CFrame * CFrame.new(0, 0, -4)
		end
	end
	for _, name in ipairs(GACHA_NPC_NAMES) do
		local found, part = findNpcPart(name)
		if found and part then
			return part.CFrame * CFrame.new(0, 0, -4)
		end
	end
	return nil
end

local function callGacha(method, ...)
	local okReq, client = pcall(function()
		return require(ReplicatedStorage:WaitForChild("Controllers", 5):WaitForChild("GachaClient", 5))
	end)
	if not okReq or type(client) ~= "table" or type(client[method]) ~= "function" then
		return false, "không tìm thấy GachaClient"
	end
	local args = table.pack(...)
	local result
	local done = false
	task.spawn(function()
		local okCall, value = pcall(function()
			-- farmfruit goi GachaClient.Method(...) khong co self
			return client[method](table.unpack(args, 1, args.n))
		end)
		result = { ok = okCall, value = value }
		done = true
	end)
	local deadline = os.clock() + 10
	while not done and os.clock() < deadline do
		task.wait(0.1)
	end
	if not result then
		return false, "timeout " .. method
	end
	if not result.ok then
		return false, result.value
	end
	return true, result.value
end

local function fruitToolSet()
	local set = {}
	for _, container in ipairs({ plr.Character, plr:FindFirstChild("Backpack") }) do
		if container then
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") then
					set[tool] = true
				end
			end
		end
	end
	return set
end

local function waitNewFruit(before, timeout)
	local deadline = os.clock() + timeout
	while os.clock() < deadline do
		for _, container in ipairs({ plr.Character, plr:FindFirstChild("Backpack") }) do
			if container then
				for _, tool in ipairs(container:GetChildren()) do
					if tool:IsA("Tool") and tool:FindFirstChild("EatRemote") and not before[tool] then
						return tool
					end
				end
			end
		end
		task.wait(0.5)
	end
	return nil
end

local function doRandomFruit()
	local targetCF = gachaWalkTarget()
	if not targetCF then
		return false, "không tìm thấy NPC Blox Fruit Gacha"
	end
	local _, hrp = characterParts()
	if not hrp then
		return false, "chưa có nhân vật"
	end
	if (targetCF.Position - hrp.Position).Magnitude > 6 then
		tweenToPos(targetCF, state.TweenSpeed)
		return true, "moving"
	end
	local okCheck, info = callGacha("CheckGachaAsync", "ZiolesGacha", "Blox Fruit Gacha")
	if not okCheck then
		return false, tostring(info)
	end
	if type(info) ~= "table" then
		return false, "CheckGachaAsync trả dữ liệu không hợp lệ"
	end
	if info.RequirementsMet ~= true then
		local endsAt = tonumber(info.TimeEnds)
		if endsAt and endsAt > serverTimeNow() then
			local left = endsAt - serverTimeNow()
			return false, "cooldown " .. formatUptime(left), left + 5
		end
		if type(info.ErrorMessage) == "string" and info.ErrorMessage ~= "" then
			return false, info.ErrorMessage
		end
		return false, "chưa đủ điều kiện roll"
	end
	local before = fruitToolSet()
	local okBuy, buyErr = callGacha("PurchaseGachaAsync", "ZiolesGacha")
	if not okBuy then
		return false, tostring(buyErr)
	end
	local newTool = waitNewFruit(before, 15)
	if newTool then
		local name = newTool:GetAttribute("OriginalName") or newTool.Name
		return true, "đã roll " .. baseName(name)
	end
	return false, "roll xong nhưng không thấy trái mới"
end

local function randomFruitNow()
	task.spawn(function()
		for _ = 1, 8 do
			local ok, msg = doRandomFruit()
			if ok and msg == "moving" then
				task.wait(1)
			else
				if ok then
					notifyUI("Random fruit", "Đã roll: " .. tostring(msg), "Success")
				else
					notifyUI("Random fruit", tostring(msg), "Error")
				end
				return
			end
		end
		notifyUI("Random fruit", "Không tới được NPC gacha", "Warn")
	end)
end

local function getServerUptime()
	local ok, elapsed = pcall(function()
		local origin = workspace:FindFirstChild("_WorldOrigin")
		local locations = origin and origin:FindFirstChild("Locations")
		if not locations then
			return nil
		end
		for _, loc in ipairs(locations:GetChildren()) do
			local t = loc:GetAttribute("TimeIn")
			if type(t) == "number" then
				local e = os.time() - t
				if e > 0 then
					return e
				end
			end
		end
		return nil
	end)
	if ok and type(elapsed) == "number" then
		return elapsed
	end
	return nil
end

-- Theo wiki: trai spawn ~1h (ngay thuong) / 45p (cuoi tuan), ton tai 20-25p.
-- Uptime server co the vai chuc gio -> chi dung phan du (rem) trong chu ky.
local function fruitInterval()
	local wday = tonumber(os.date("!%w")) or 1
	return (wday == 0 or wday == 6) and 2700 or 3600
end

local function fruitCycleInfo(uptime)
	if type(uptime) ~= "number" or uptime < 0 then
		return nil, nil
	end
	local interval = fruitInterval()
	return uptime % interval, interval
end

-- Kha nang cao co trai: 0-25 phut dau moi gio uptime (1h, 2h, 3h... + vai phut)
local function isFruitChanceWindow(uptime)
	local rem = fruitCycleInfo(uptime)
	return rem ~= nil and rem <= 1500
end

local function fruitCycleText(uptime)
	local rem, interval = fruitCycleInfo(uptime)
	if rem == nil then
		return "?"
	end
	local remM = math.floor(rem / 60)
	local intM = math.floor(interval / 60)
	if rem <= 1500 then
		return string.format("%dm/%dm (trong khung)", remM, intM)
	end
	local toNext = math.max(0, math.floor((interval - rem) / 60))
	return string.format("%dm/%dm (còn %dm tới mốc spawn)", remM, intM, toNext)
end

local function addServer(dst, id, info)
	if type(id) ~= "string" or #id < 10 then
		return
	end
	if type(info) ~= "table" then
		info = {}
	end
	dst[#dst + 1] = {
		id = id,
		placeId = game.PlaceId,
		playing = tonumber(info.Count) or tonumber(info.Playing) or tonumber(info.PlayerCount) or 0,
		maxPlayers = tonumber(info.MaxPlayers) or tonumber(info.Capacity) or 12,
		region = info.Region,
	}
end

local function harvestServers(dst, data)
	if type(data) ~= "table" then
		return
	end
	for key, value in pairs(data) do
		if type(key) == "string" then
			addServer(dst, key, value)
		elseif type(value) == "table" then
			local id = value.jobId or value.JobId or value.id
			if type(id) == "string" then
				addServer(dst, id, value)
			end
		end
	end
end

local function fetchServers()
	local list = {}

	-- uu tien __ServerBrowser cua game (cach RealKid Hop dung)
	local okBrowser, browser = pcall(function()
		return ReplicatedStorage:FindFirstChild("__ServerBrowser")
			or ReplicatedStorage:WaitForChild("__ServerBrowser", 15)
	end)
	if okBrowser and browser then
		-- RealKid cung doc danh sach bang InvokeServer("list")
		for _ = 1, 3 do
			local okList, data = pcall(function()
				return browser:InvokeServer("list")
			end)
			if okList then
				harvestServers(list, data)
			end
			if #list > 0 then
				break
			end
			task.wait(1)
		end
		if #list == 0 then
			for page = 1, 4 do
				local okPage, pageData = pcall(function()
					return browser:InvokeServer(page)
				end)
				if okPage then
					harvestServers(list, pageData)
				end
				task.wait(0.1)
			end
		end
	end
	if #list > 0 then
		return list
	end

	-- fallback: API cong khai cua Roblox
	if not requestFn then
		return list
	end
	local cursor = ""
	for _ = 1, 3 do
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
			.. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
		if cursor ~= "" then
			url = url .. "&cursor=" .. cursor
		end
		local ok, res = pcall(function()
			return requestFn({
				Url = url,
				Method = "GET",
				Headers = { ["Accept"] = "application/json" },
			})
		end)
		if not ok or type(res) ~= "table" or (type(res.Body) ~= "string" and type(res.Body) ~= "table") then
			break
		end
		local ok2, data
		if type(res.Body) == "table" then
			ok2, data = true, res.Body
		else
			ok2, data = pcall(function()
				return HttpService:JSONDecode(res.Body)
			end)
		end
		if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then
			break
		end
		for _, s in ipairs(data.data) do
			if type(s) == "table" and type(s.id) == "string" then
				list[#list + 1] = {
					id = s.id,
					playing = tonumber(s.playing) or 0,
					maxPlayers = tonumber(s.maxPlayers) or 12,
					region = nil,
				}
			end
		end
		cursor = data.nextPageCursor
		if type(cursor) ~= "string" or cursor == "" then
			break
		end
		task.wait(0.15)
	end
	return list
end

local function noteRecent(id)
	if type(id) ~= "string" or id == "" then
		return
	end
	table.insert(state.RecentServers, id)
	while #state.RecentServers > 40 do
		table.remove(state.RecentServers, 1)
	end
	recentSet = {}
	for _, v in ipairs(state.RecentServers) do
		recentSet[v] = true
	end
end

-- Rezhub API: server dang co trai + ten trai (jobId that, teleport qua __ServerBrowser)
local function splitFruitNames(name)
	local out = {}
	if type(name) ~= "string" then
		return out
	end
	for part in string.gmatch(name, "([^,]+)") do
		local n = part:match("^%s*(.-)%s*$")
		if n ~= "" then
			out[#out + 1] = n
		end
	end
	return out
end

local function fetchRezhub(category)
	if not requestFn then
		return nil
	end
	local url = REZHUB_API .. "?category=" .. tostring(category) .. "&limit=500"
	local ok, res = pcall(function()
		return requestFn({
			Url = url,
			Method = "GET",
			Headers = { ["Accept"] = "application/json" },
		})
	end)
	if not ok or type(res) ~= "table" or (type(res.Body) ~= "string" and type(res.Body) ~= "table") then
		return nil
	end
	local data
	if type(res.Body) == "table" then
		data = res.Body
	else
		local ok2, decoded = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if not ok2 then
			return nil
		end
		data = decoded
	end
	if type(data) ~= "table" or type(data.data) ~= "table" then
		return nil
	end
	local list = {}
	for _, e in ipairs(data.data) do
		if type(e) == "table"
			and e.category == category
			and type(e.jobId) == "string" then
			local createdAt = type(e.createdAt) == "string" and e.createdAt or ""
			local playing, maxPlayers = 0, 12
			local a, b = tostring(e.players or ""):match("(%d+)%s*/%s*(%d+)")
			if a then
				playing, maxPlayers = tonumber(a), tonumber(b)
			end
			list[#list + 1] = {
				id = e.jobId,
				placeId = tonumber(e.placeId) or game.PlaceId,
				playing = playing,
				maxPlayers = maxPlayers,
				createdAt = createdAt,
				fruitNames = splitFruitNames(e.name),
			}
		end
	end
	table.sort(list, function(a, b)
		return a.createdAt > b.createdAt
	end)
	return list
end

-- Cache theo "Khoảng quét API (giây)": không gọi lại API trước interval
local apiCache = {}
local function fetchRezhubCached(category)
	local interval = math.max(1, tonumber(state.ApiInterval) or 8)
	local entry = apiCache[category]
	if entry and os.clock() - entry.at < interval then
		return entry.list
	end
	local list = fetchRezhub(category)
	apiCache[category] = { at = os.clock(), list = list }
	return list
end

local API_TARGET_CATEGORY = {
	[HOP_FRUIT] = "blox-fruit",
	[HOP_PIRATE] = "raid-castle",
	[HOP_FACTORY] = "factory",
}

-- Server mới nhất trước; bỏ server hiện tại và server đã vào (tránh lặp)
local function newestServers(list, skipVisited)
	local out = {}
	for _, s in ipairs(list or {}) do
		if type(s) == "table" and type(s.id) == "string" and s.id ~= game.JobId
			and not (skipVisited and recentSet[s.id]) then
			out[#out + 1] = s
		end
	end
	table.sort(out, function(a, b)
		return (a.createdAt or "") > (b.createdAt or "")
	end)
	return out
end

-- 3 chế độ mục tiêu (Fruit / Castle / Factory): chỉ lấy từ API, join server mới nhất.
-- Không lọc số người, không random, không fallback sang danh sách server của game.
local function pickTargetServer()
	local category = API_TARGET_CATEGORY[state.HopMode]
	local list = fetchRezhubCached(category)
	if type(list) ~= "table" or #list == 0 then
		return nil, "API không có server " .. tostring(category)
	end
	if state.HopMode == HOP_FRUIT then
		-- chỉ giữ server có trái thuộc độ hiếm đã chọn
		local matched = {}
		for _, s in ipairs(list) do
			if rezhubMatches(s) then
				matched[#matched + 1] = s
			end
		end
		list = matched
	end
	local pool = newestServers(list, true)
	if #pool == 0 then
		pool = newestServers(list, false)
	end
	if #pool == 0 then
		return nil, "API không có server phù hợp"
	end
	return pool[1]
end

local function pickServer()
	if API_TARGET_CATEGORY[state.HopMode] then
		return pickTargetServer()
	end
	-- Server bất kỳ (khả năng cao có trái / ngẫu nhiên): danh sách server còn chỗ
	local list = fetchServers()
	if #list == 0 then
		return nil, "không lấy được danh sách server (API + __ServerBrowser)"
	end
	local pool = newestServers(list, true)
	if #pool == 0 then
		pool = newestServers(list, false)
	end
	if #pool == 0 then
		return nil, "hết server phù hợp"
	end
	return pool[math.random(1, #pool)]
end

local function queueReload()
	if not state.AutoLoad then
		return
	end
	local url = state.ScriptUrl
	if url == "" then
		url = DEFAULT_SCRIPT_URL
	end
	local fn
	if type(queue_on_teleport) == "function" then
		fn = queue_on_teleport
	elseif type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
		fn = syn.queue_on_teleport
	elseif type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" then
		fn = fluxus.queue_on_teleport
	end
	if not fn then
		return
	end
	local code = table.concat({
		"repeat task.wait() until game:IsLoaded()",
		"task.wait(2)",
		"if getgenv().KaitunFruitAutoLoaded then return end",
		"getgenv().KaitunFruitAutoLoaded = true",
		"for _ = 1, 6 do",
		"	local ok, src = pcall(function() return game:HttpGet(" .. string.format("%q", url) .. ") end)",
		"	if ok and type(src) == \"string\" and #src > 100 then",
		"		local chunk = loadstring(src)",
		"		if chunk then chunk() return end",
		"	end",
		"	task.wait(2)",
		"end",
		"getgenv().KaitunFruitAutoLoaded = nil",
	}, "\n")
	pcall(function()
		fn(code)
	end)
end

-- Server browser cua game: dung de teleport
local function teleportServer(jobId)
	local ok, browser = pcall(function()
		return ReplicatedStorage:FindFirstChild("__ServerBrowser")
	end)
	if not (ok and browser) then
		local ok2, b2 = pcall(function()
			return ReplicatedStorage:WaitForChild("__ServerBrowser", 10)
		end)
		browser = ok2 and b2 or nil
	end
	if not browser then
		return false, "không tìm thấy __ServerBrowser"
	end
	local ok3, err = pcall(function()
		browser:InvokeServer("teleport", jobId)
	end)
	if ok3 then
		return true
	end
	return false, err
end

-- Join server thất bại -> thử server kế tiếp ngay, không chờ 10s.
-- (kasumi/realkid đều chuyển server liền khi teleport fail)
local hopFailStreak = 0
local hopToken = 0
local lastJoinWarn = 0

local function hopFailed(msg)
	hopFailStreak = hopFailStreak + 1
	hopping = false
	-- 3 lần liên tiếp mới nghỉ 8s, tránh spam vô hạn khi executor chặn teleport
	lastHopAttempt = hopFailStreak >= 3 and os.clock() or -1e9
	if os.clock() - lastJoinWarn > 3 then
		lastJoinWarn = os.clock()
		notifyUI("Join thất bại", tostring(msg) .. " — thử server khác", "Warn")
	end
end

pcall(function()
	TeleportService.TeleportInitFailed:Connect(function(player, result, message)
		-- chỉ xử lý teleport do script này phát ra
		if player ~= plr or not hopping then
			return
		end
		hopFailed("teleport lỗi (" .. tostring(result) .. "): " .. tostring(message))
	end)
end)

local function doHop(reason)
	if hopping then
		return
	end
	if os.clock() - lastHopAttempt < 8 then
		return
	end
	hopping = true
	lastHopAttempt = os.clock()
	setStatus("Đang tìm server...")
	local server, err = pickServer()
	if not server then
		hopping = false
		if os.clock() - lastHopWarn > 30 then
			lastHopWarn = os.clock()
			notifyUI("Hop thất bại", tostring(err), "Warn")
		end
		return
	end
	noteRecent(server.id)
	saveNow()
	webhookHop(reason, server)
	queueReload()
	notifyUI("Đang hop", tostring(reason), "Info")
	setStatus("Đang chuyển server...")
	local targetPlace = tonumber(server.placeId) or game.PlaceId
	local okTeleport, teleportErr
	if targetPlace == game.PlaceId then
		okTeleport, teleportErr = teleportServer(server.id)
	end
	if not okTeleport then
		-- Server Rezhub co the o Sea khac: browser chi teleport trong place hien tai,
		-- nen goi thang TeleportToPlaceInstance voi placeId cua server do.
		local okDirect, directErr = pcall(function()
			TeleportService:TeleportToPlaceInstance(targetPlace, server.id, plr)
		end)
		if okDirect then
			okTeleport = true
		else
			teleportErr = directErr
		end
	end
	if not okTeleport and targetPlace ~= game.PlaceId then
		-- Du phong: mot so executor/UI chi cho phep join qua __ServerBrowser
		okTeleport, teleportErr = teleportServer(server.id)
	end
	if not okTeleport then
		hopFailed(tostring(teleportErr))
		return
	end
	hopFailStreak = 0
	state.Servers = (tonumber(state.Servers) or 0) + 1
	save()
	-- server điều hướng bằng remote của game không bắn TeleportInitFailed:
	-- 8s sau vẫn còn ở server cũ thì coi như join thất bại và đổi server luôn
	hopToken = hopToken + 1
	local token = hopToken
	local startJob = game.JobId
	task.delay(8, function()
		if token == hopToken and hopping and game.JobId == startJob then
			hopFailed("không chuyển được server")
		end
	end)
end

-- Raid so (castle boat / Factory Core) khong phai luc nao cung co Humanoid class:
-- co cai chi co child "Humanoid"/"Health"/"HealthBBG" dang ValueBase (giong
-- Fn_CheckPirateGrandBrigade cua RealKid). Khong co thong tin mau = con song.
local function raidAlive(target)
	local hum = target:FindFirstChildOfClass("Humanoid")
	if hum then
		return hum.Health > 0
	end
	for _, name in ipairs({ "Humanoid", "Health", "HealthBBG" }) do
		local v = target:FindFirstChild(name)
		if v and type(v.Value) == "number" then
			return v.Value > 0
		end
	end
	return true
end

-- ============================================================
-- Thông báo chữ từ server (chat) — xác nhận raid chuẩn hơn quét workspace:
--  Pirate Raid : "Pirates have been spotted approaching the castle!" (~20s trước)
--                "The pirates are raiding Castle on the Sea!"
--                "The pirates have stopped raiding."
--  Factory     : "We are breaching the factory in 30 seconds!"
--                "ALERT: THE FACTORY HAS BEEN BREACHED. POISON CONTROL ..."
--                "ALERT: FACTORY POISON CONTROL ACTIVATED ..."
--                "101 FACTorY MALffffUNCtion. END."
-- ============================================================
local RAID_MSG_TTL = 600
local raidMsg = { castle = false, castleAt = 0, factory = false, factoryAt = 0 }

local function onGameMessage(text)
	if type(text) ~= "string" or text == "" then
		return
	end
	local t = text:lower()
	local now = os.clock()
	local kind, on
	if t:find("pirates have stopped raiding", 1, true) then
		kind, on = "castle", false
	elseif t:find("pirates have been spotted", 1, true)
		or t:find("pirates are raiding", 1, true)
		or t:find("raiding castle on the sea", 1, true) then
		kind, on = "castle", true
	elseif t:find("breaching the factory", 1, true)
		or t:find("the factory has been breached", 1, true) then
		kind, on = "factory", true
	elseif t:find("factory poison control activated", 1, true)
		or t:find("factory malf", 1, true) then
		kind, on = "factory", false
	end
	if not kind then
		return
	end
	raidMsg[kind] = on
	raidMsg[kind .. "At"] = now
	if on then
		notifyUI("⚔️ Server báo raid", text, "Warn")
		if state.NotifyRaid then
			webhookRaid(kind == "castle" and "Pirate Raid" or "Factory Raid", text)
		end
	else
		notifyUI("⚔️ Raid kết thúc", text, "Info")
	end
end

-- Cờ thông báo còn hiệu lực (dự phòng trường hợp sót tin kết thúc)
local function raidMsgOn(kind)
	if not raidMsg[kind] then
		return false
	end
	if os.clock() - (raidMsg[kind .. "At"] or 0) > RAID_MSG_TTL then
		raidMsg[kind] = false
		return false
	end
	return true
end

-- Gắn nhiều nguồn: TextChatService, chat cũ, Notifier của game, console
do
	pcall(function()
		game:GetService("TextChatService").MessageReceived:Connect(function(msg)
			onGameMessage(msg and (msg.Text or msg.PrefixText))
		end)
	end)
	pcall(function()
		local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local say = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if say then
			say.OnClientEvent:Connect(function(message)
				onGameMessage(message)
			end)
		end
	end)
	for _, name in ipairs({ "Notifier", "Notify", "Message" }) do
		local ev = ReplicatedStorage:FindFirstChild(name)
		if ev and (ev:IsA("RemoteEvent") or ev:IsA("BindableEvent")) then
			pcall(function()
				ev.OnClientEvent:Connect(function(a)
					onGameMessage(a)
				end)
			end)
			pcall(function()
				ev.Event:Connect(function(a)
					onGameMessage(a)
				end)
			end)
		end
	end
	pcall(function()
		game:GetService("LogService").MessageOut:Connect(function(m)
			onGameMessage(m)
		end)
	end)
end

-- ============================================================
-- Quét raid (theo wiki):
--  - Pirate Raid: Sea 3, Castle on the Sea. Mobs ten trong PIRATE_RAID_MOBS
--    + 1 con tanky ten khac -> bat them bang rule "enemy con song quanh castle".
--  - Factory Raid: Sea 2, Kingdom of Rose. Phai pha object ten "Core".
-- ============================================================
local RAID_CORE_NAMES = { Core = true, ["Factory Core"] = true }
-- Kasumi: 2000 studs quanh -5543,313,-2964 (castle point cua no)
local RAID_CASTLE_RADIUS = 2000

-- Phan co the danh cua raid: boat thi danh Engine, core thi than core
local function raidRoot(obj)
	if not obj then
		return nil
	end
	return obj:FindFirstChild("HumanoidRootPart")
		or obj:FindFirstChild("Engine")
		or obj:FindFirstChildWhichIsA("BasePart", true)
end

local combatCache = { tried = false }

local function getCombatRemotes()
	if combatCache.tried then
		return combatCache
	end
	combatCache.tried = true
	local ok, net, netMod = pcall(function()
		local modules = ReplicatedStorage:FindFirstChild("Modules")
		local net = modules and modules:FindFirstChild("Net")
		if not net then
			return nil, nil
		end
		return net, require(net)
	end)
	if ok and net then
		combatCache.registerAttack = net:FindFirstChild("RE/RegisterAttack")
		if netMod then
			local okHit, hit = pcall(function()
				return netMod:RemoteEvent("RegisterHit", true)
			end)
			if okHit then
				combatCache.registerHit = hit
			end
		end
	end
	if not (combatCache.registerAttack and combatCache.registerHit) then
		notifyUI("Fast Attack", "Không tìm thấy remote RegisterHit, chỉ dùng M1 thường", "Warn")
	end
	return combatCache
end

-- Giong Plain_Combat_FastAttackMeleeSword cua RealKid Hop (09, dong 12810):
-- chi Melee/Sword, gate 0.05s, gom toi da 2 rig trong 55 studs, moi rig 1 part,
-- roi ban RegisterAttack(0) + RegisterHit(part dau, danh sach hit).
local FAST_ATTACK_GATE = 0.05
local FAST_ATTACK_RANGE = 55
local lastFastAttack = 0

local function fastMeleeSword(target, centerPos)
	local combat = getCombatRemotes()
	if not (combat.registerAttack and combat.registerHit) then
		return false
	end
	local now = os.clock()
	if now - lastFastAttack < FAST_ATTACK_GATE then
		return false
	end
	local hits = {}
	local function addHit(obj)
		if not (obj and obj.Parent and raidAlive(obj)) then
			return
		end
		local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart", true)
		if not root then
			return
		end
		if (root.Position - centerPos).Magnitude >= FAST_ATTACK_RANGE + root.Size.X / 2 then
			return
		end
		hits[#hits + 1] = { obj, obj:FindFirstChild("UpperTorso") or obj:FindFirstChild("Head") or root }
	end
	-- mục tiêu chính trước, rồi tới enemy gần đó (RealKid gom 2 rig)
	addHit(target)
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then
		for _, obj in ipairs(enemies:GetChildren()) do
			if #hits >= 2 then
				break
			end
			if obj ~= target then
				addHit(obj)
			end
		end
	end
	if #hits == 0 then
		return false
	end
	lastFastAttack = now
	return pcall(function()
		combat.registerAttack:FireServer(0)
		combat.registerHit:FireServer(hits[1][2], hits)
	end)
end

local function fruitM1(tool)
	local click = tool and tool:FindFirstChild("LeftClickRemote")
	if click then
		pcall(function()
			click:FireServer(Vector3.new(0.01, -0.8, 0.01), 1)
		end)
	end
end

local function toolMatches(tool, category)
	if not (tool and tool:IsA("Tool")) then
		return false
	end
	if tool.ToolTip == category then
		return true
	end
	if category == "Blox Fruit" and tool:FindFirstChild("EatRemote") then
		return true
	end
	return false
end

local function ensureAttackTool()
	local char = plr.Character
	if not char then
		return nil
	end
	local category = state.WeaponType or "Melee"
	local equipped = char:FindFirstChildWhichIsA("Tool")
	if toolMatches(equipped, category) then
		return equipped
	end
	local bag = plr:FindFirstChild("Backpack")
	local pick
	if bag then
		for _, tool in ipairs(bag:GetChildren()) do
			if toolMatches(tool, category) then
				pick = tool
				break
			end
		end
	end
	if not pick then
		pick = equipped
		if not pick and bag then
			for _, tool in ipairs(bag:GetChildren()) do
				if tool:IsA("Tool") then
					pick = tool
					break
				end
			end
		end
	end
	if pick and pick ~= equipped then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum:EquipTool(pick)
			end)
			task.wait(0.1)
		end
	end
	return pick
end

local function attackOnce(target, tool)
	if not tool then
		return
	end
	local tip = tool.ToolTip
	if tip == nil and tool:FindFirstChild("EatRemote") then
		tip = "Blox Fruit"
	end
	-- Fast attack RealKid: ban thẳng remote, không Activate (tránh cooldown/animation)
	if state.FastAttack and (tip == "Melee" or tip == "Sword") then
		local root = raidRoot(target)
		if root and fastMeleeSword(target, root.Position) then
			return
		end
	end
	pcall(function()
		tool:Activate()
	end)
	if state.FastAttack and tip == "Blox Fruit" then
		fruitM1(tool)
	end
end


-- Gom object trong cac container co the chua raid: workspace, Enemies (ke ca
-- folder con), Boats. RealKid doc workspace.Boats, Kasumi doc workspace.Enemies.
local function raidChildren()
	local out = {}
	local function addFrom(inst)
		if not inst then
			return
		end
		for _, obj in ipairs(inst:GetChildren()) do
			out[#out + 1] = obj
		end
	end
	addFrom(workspace)
	for _, name in ipairs({ "Enemies", "Boats" }) do
		local container = workspace:FindFirstChild(name)
		addFrom(container)
		if container then
			for _, sub in ipairs(container:GetChildren()) do
				if sub:IsA("Folder") then
					addFrom(sub)
				end
			end
		end
	end
	return out
end

-- Raid chỉ chạy đúng sea của nó: Pirate Raid = Sea 3, Factory Raid = Sea 2.
-- ("Sea ?" = PlaceId lạ -> cho chạy để không chết tính năng)
local function inRaidSea(want)
	local sea = seaName()
	return sea == want or sea == "Sea ?"
end

-- Castle on the Sea (Sea 3) / Pirate Raid
local function castleRaidObject(obj)
	if not inRaidSea("Sea 3") then
		return false
	end
	if not (obj and obj.Parent) or not obj:IsA("Model") or not raidAlive(obj) then
		return false
	end
	-- mob cua raid (danh sach theo wiki), phai o quanh castle
	if PIRATE_RAID_MOBS[obj.Name] then
		local root = raidRoot(obj)
		return root ~= nil and (root.Position - PIRATE_RAID_CENTER).Magnitude <= RAID_CASTLE_RADIUS
	end
	-- con tanky (nhan trai) ten khac: bat ky enemy con song quanh castle, tru Wraith
	if obj.Name:find("Wraith") then
		return false
	end
	local root = obj:FindFirstChild("HumanoidRootPart")
	local hum = obj:FindFirstChildOfClass("Humanoid")
	return root ~= nil and hum ~= nil and hum.Health > 0
		and (root.Position - PIRATE_RAID_CENTER).Magnitude <= RAID_CASTLE_RADIUS
end

-- Factory Raid (Sea 2, Kingdom of Rose): Core / Factory Core
local function factoryRaidObject(obj)
	if not inRaidSea("Sea 2") then
		return false
	end
	if not (obj and obj.Parent) or not obj:IsA("Model") then
		return false
	end
	return RAID_CORE_NAMES[obj.Name] == true and raidAlive(obj)
end

local function findRaidTarget()
	local _, hrp = characterParts()
	if not hrp then
		return nil, nil
	end
	local best, bestKind, bestDist
	local function consider(obj, kind)
		local root = raidRoot(obj)
		if not root then
			return
		end
		local d = (root.Position - hrp.Position).Magnitude
		if bestDist == nil or d < bestDist then
			best, bestKind, bestDist = obj, kind, d
		end
	end
	for _, obj in ipairs(raidChildren()) do
		if state.AutoFactoryRaid and factoryRaidObject(obj) then
			consider(obj, "Factory Raid")
		elseif state.AutoPirateRaid and castleRaidObject(obj) then
			consider(obj, "Pirate Raid")
		end
	end
	return best, bestKind
end

-- Kiem tra raid ton tai (khong phu thuoc toggle auto danh)
local function hasPirateRaid()
	if raidMsgOn("castle") then
		return true
	end
	for _, obj in ipairs(raidChildren()) do
		if castleRaidObject(obj) then
			return true
		end
	end
	return false
end

local function hasFactoryRaid()
	if raidMsgOn("factory") then
		return true
	end
	for _, obj in ipairs(raidChildren()) do
		if factoryRaidObject(obj) then
			return true
		end
	end
	return false
end

-- Chỉ Blox Fruit dùng chiêu; Melee/Sword/Gun đánh thường (M1 / fast attack)
local SKILL_KEYS = {
	["Blox Fruit"] = { "Z", "X", "C", "V", "F" },
}

-- Giong Useskills cua hub: bam skill bang VirtualInputManager
local function useSkill(key)
	local code = Enum.KeyCode[key]
	if not code then
		return
	end
	task.spawn(function()
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, code, false, game)
			task.wait(0.05)
			VirtualInputManager:SendKeyEvent(false, code, false, game)
		end)
	end)
end

local function attackRaid(target, kind)
	if not raidAlive(target) then
		return
	end
	setStatus("Đánh " .. tostring(kind))
	if kind == "Factory Raid" and seaName() == "Sea 2" then
		local _, hrp = characterParts()
		if hrp and (FACTORY_POINT - hrp.Position).Magnitude > 80 then
			moveToCF(CFrame.new(FACTORY_POINT), state.TweenSpeed)
		end
	end
	-- Kill() cua hub: dung quanh muc tieu o do cao, doi goc moi vong
	local orbit = {
		Vector3.new(0, 20, 15),
		Vector3.new(15, 20, 0),
		Vector3.new(0, 20, -15),
		Vector3.new(-15, 20, 0),
	}
	local deadline = os.clock() + 30
	local index = 0
	while target.Parent and os.clock() < deadline do
		if not state.Kaitun or not raidAlive(target) then
			break
		end
		local part = raidRoot(target)
		if not part then
			break
		end
		index = index % #orbit + 1
		moveToCF(CFrame.new(part.Position + orbit[index]), state.TweenSpeed)
		local tool = ensureAttackTool()
		if tool then
			local category = tool.ToolTip
			if not category and tool:FindFirstChild("EatRemote") then
				category = "Blox Fruit"
			end
			local keys = category and SKILL_KEYS[category]
			if keys then
				useSkill(keys[math.random(1, #keys)])
			end
			attackOnce(target, tool)
		end
		task.wait(math.clamp(tonumber(state.AttackDelay) or 0.1, 0.05, 2))
	end
end

local function testWebhook()
	if state.WebhookUrl == "" then
		if webhookStatus then
			webhookStatus:Set("❌ Chưa nhập webhook URL")
		end
		notifyUI("Webhook", "Chưa nhập webhook URL", "Warn")
		return
	end
	local ok, code = sendEmbed("🧪 Test Webhook", "Webhook đang hoạt động tốt.\n**Tài khoản:** ||" .. plr.Name .. "||", 0x4CAF50, {
		{ name = "Sea / Place", value = seaName() .. " / `" .. tostring(game.PlaceId) .. "`", inline = true },
		{ name = "Server", value = "`" .. tostring(game.JobId) .. "`", inline = false },
	})
	if ok then
		if webhookStatus then
			webhookStatus:Set("✅ Hoạt động (HTTP " .. tostring(code) .. ")")
		end
		notifyUI("Webhook", "Test thành công (HTTP " .. tostring(code) .. ")", "Success")
	else
		if webhookStatus then
			webhookStatus:Set("❌ Lỗi: " .. tostring(code))
		end
		notifyUI("Webhook", "Test thất bại: " .. tostring(code), "Error")
	end
end

-- ============================================================
-- UI
-- ============================================================

Window = RealKidUI:CreateWindow({
	Name = "Kaitun Fruit",
	Subtitle = "Blox Fruits",
	Theme = "Violet",
	ToggleKey = Enum.KeyCode.RightShift,
	AutoOpen = true,
	Effects = false,
})

-- Doi icon logo + nut mo menu (FAB)
local DEFAULT_ICON = "rbxassetid://96220014754961"
local iconLabels = {}
local function collectIconLabels()
	iconLabels = {}
	if not (Window and Window.Gui) then
		return
	end
	for _, inst in ipairs(Window.Gui:GetDescendants()) do
		if inst:IsA("ImageLabel") and inst.Image == DEFAULT_ICON then
			table.insert(iconLabels, inst)
		end
	end
end
local function resolveIcon(asset)
	if type(asset) ~= "string" or asset == "" then
		return DEFAULT_ICON
	end
	if asset:match("^rbxassetid://") or asset:match("^rbxasset://") or asset:match("^rbxthumb://") then
		return asset
	end
	-- Cho phep dung file local neu executor ho tro getcustomasset
	if type(getcustomasset) == "function" then
		local ok, res = pcall(getcustomasset, asset)
		if ok and type(res) == "string" and res ~= "" then
			return res
		end
	end
	return asset
end

local function applyIcon(asset)
	local target = resolveIcon(asset)
	for _, inst in ipairs(iconLabels) do
		if inst.Parent then
			inst.Image = target
		end
	end
end

-- ---------- Tab Status (đứng đầu) ----------
local statusTab = Window:AddTab({ Name = "Status", Icon = "◉" })

local function mkText(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.Font = Enum.Font.Gotham
	t.TextColor3 = Color3.fromRGB(248, 249, 252)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.RichText = true
	t.AutoLocalize = false
	for k, v in pairs(props) do
		t[k] = v
	end
	t.Parent = parent
	return t
end

local statusCard = Instance.new("Frame")
statusCard.Name = "StatusCard"
statusCard.Size = UDim2.new(1, 0, 0, 0)
statusCard.AutomaticSize = Enum.AutomaticSize.Y
statusCard.BackgroundTransparency = 1
statusCard.LayoutOrder = 1
statusCard.Parent = statusTab.Page
local statusLayout = Instance.new("UIListLayout")
statusLayout.Padding = UDim.new(0, 3)
statusLayout.SortOrder = Enum.SortOrder.LayoutOrder
statusLayout.Parent = statusCard

local beliLabel = mkText(statusCard, {
	LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 34),
	Text = "0",
	Font = Enum.Font.GothamBold,
	TextSize = 26,
})
local beliSub = mkText(statusCard, {
	LayoutOrder = 2,
	Size = UDim2.new(1, 0, 0, 16),
	Text = "Beli",
	TextSize = 12,
	TextColor3 = Color3.fromRGB(205, 210, 222),
	TextTransparency = 0.4,
})
local infoLine = mkText(statusCard, {
	LayoutOrder = 3,
	Size = UDim2.new(1, 0, 0, 16),
	Text = "",
	TextSize = 12,
	TextColor3 = Color3.fromRGB(205, 210, 222),
	TextTransparency = 0.45,
})
local fruitHeader = mkText(statusCard, {
	LayoutOrder = 4,
	Size = UDim2.new(1, 0, 0, 18),
	Text = "TRÁI ĐÃ NHẶT",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = Color3.fromRGB(205, 210, 222),
	TextTransparency = 0.35,
})
local emptyLabel = mkText(statusCard, {
	LayoutOrder = 5,
	Size = UDim2.new(1, 0, 0, 20),
	Text = "Chưa nhặt được trái nào",
	TextSize = 12,
	TextColor3 = Color3.fromRGB(205, 210, 222),
	TextTransparency = 0.45,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local statusRows = Instance.new("Frame")
statusRows.Name = "Rows"
statusRows.Size = UDim2.new(1, 0, 0, 0)
statusRows.AutomaticSize = Enum.AutomaticSize.Y
statusRows.BackgroundTransparency = 1
statusRows.LayoutOrder = 6
statusRows.Parent = statusCard
local statusRowLayout = Instance.new("UIListLayout")
statusRowLayout.Padding = UDim.new(0, 2)
statusRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
statusRowLayout.Parent = statusRows

local statusRowCache = {}
local statusRendered = -1

local function buildStatusRows()
	for _, r in ipairs(statusRowCache) do
		if r.Parent then
			r:Destroy()
		end
	end
	statusRowCache = {}
	if #collectedList == 0 then
		emptyLabel.Visible = true
		return
	end
	emptyLabel.Visible = false
	local sorted = table.clone(collectedList)
	table.sort(sorted, function(a, b)
		local ra = table.find(RARITY_ORDER, a.rarity) or 0
		local rb = table.find(RARITY_ORDER, b.rarity) or 0
		if ra == rb then
			return (a.price or 0) > (b.price or 0)
		end
		return ra > rb
	end)
	for i, e in ipairs(sorted) do
		local row = Instance.new("Frame")
		row.Name = "Row"
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundTransparency = 1
		row.LayoutOrder = i
		row.Parent = statusRows

		local icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Position = UDim2.new(0, 2, 0, 2)
		icon.Size = UDim2.fromOffset(30, 30)
		icon.ScaleType = Enum.ScaleType.Fit
		if e.sprite then
			icon.Image = e.sprite.Image or ""
			icon.ImageRectOffset = e.sprite.ImageRectOffset or Vector2.zero
			icon.ImageRectSize = e.sprite.ImageRectSize or Vector2.zero
		elseif e.icon then
			icon.Image = e.icon
		end
		icon.Parent = row

		local suffix = e.count > 1
			and string.format('  <font size="12" transparency="0.4">x%d</font>', e.count)
			or ""
		local value = (e.price or 0) > 0 and formatNumber(e.price) or e.name
		mkText(row, {
			Position = UDim2.new(0, 40, 0, 0),
			Size = UDim2.new(0, 160, 1, 0),
			Text = value .. suffix,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
		})
		mkText(row, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0, 110, 1, 0),
			Text = tostring(e.rarity),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = toColor(RARITY_UI_COLOR[e.rarity] or RARITY_UI_COLOR.Unknown),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		statusRowCache[#statusRowCache + 1] = row
	end
end

-- ---------- Tab Kaitun ----------
local kaitunTab = Window:AddTab({ Name = "Kaitun", Icon = "✦" })

local mainSec = kaitunTab:Section("Tự động tìm trái")
mainSec:Toggle({
	Name = "Bật Kaitun",
	Desc = "Bật toàn bộ: tìm trái, tween, store, hop",
	Default = state.Kaitun,
	Flag = "kaitun_master",
	Callback = function(v)
		state.Kaitun = v
		if v then
			sessionStart = os.clock()
			lastFruitSeen = os.clock()
			randomNext = 0
			setStatus("Đang chạy")
			if state.AutoTeam then
				task.spawn(applyTeam, true)
			end
			notifyUI("Kaitun", "Đã bật", "Success")
		else
			setStatus("Đã tắt")
			notifyUI("Kaitun", "Đã tắt", "Info")
		end
		save()
	end,
})
mainSec:Toggle({
	Name = "Tự động tween tới trái",
	Desc = "Tắt: chỉ phát hiện và báo webhook, không di chuyển",
	Default = state.AutoFind,
	Callback = function(v)
		state.AutoFind = v
		save()
	end,
})
mainSec:Slider({
	Name = "Tốc độ tween",
	Min = 50,
	Max = 1500,
	Increment = 10,
	Default = state.TweenSpeed,
	Suffix = " studs/s",
	Callback = function(v)
		state.TweenSpeed = v
		save()
	end,
})
mainSec:Toggle({
	Name = "Tự động store trái",
	Desc = "Store toàn bộ trái trong ba lô vào kho",
	Default = state.AutoStore,
	Callback = function(v)
		state.AutoStore = v
		save()
	end,
})
mainSec:Dropdown({
	Name = "Loại trái để nhặt",
	Desc = "Fruit spawn tự nhiên (tên Fruit) / Fruit không tự nhiên (tên trái) / cả hai",
	Options = HARVEST_OPTIONS,
	Default = state.HarvestType,
	Callback = function(v)
		state.HarvestType = v
		apiCache = {}
		targetAbsentSince = nil
		save()
	end,
})
mainSec:Dropdown({
	Name = "Độ hiếm fruit không tự nhiên",
	Desc = "Chỉ nhặt fruit người chơi vứt ra thuộc các độ hiếm này",
	Options = RARITY_ORDER,
	MultiSelect = true,
	Default = table.clone(state.DropRarities),
	Callback = function(v)
		state.DropRarities = v or {}
		apiCache = {}
		targetAbsentSince = nil
		save()
	end,
})
mainSec:Toggle({
	Name = "ESP trái",
	Desc = "Hiện khung + tên/độ hiếm/khoảng cách mọi trái trong server (xuyên tường)",
	Default = state.FruitEsp,
	Callback = function(v)
		state.FruitEsp = v
		if not v then
			clearFruitEsp()
		end
		save()
	end,
})
mainSec:Button({
	Name = "Store tất cả trái ngay",
	Callback = function()
		if lock then
			return
		end
		lock = true
		local ok, stored = pcall(storeAllFruits)
		lock = false
		if ok then
			notifyUI("Store", "Đã store " .. tostring(stored) .. " trái", "Success")
		else
			notifyUI("Store", tostring(stored), "Error")
		end
	end,
})

local hakiSec = kaitunTab:Section("Haki tự động")
hakiSec:Toggle({
	Name = "Tự bật Buso (Haki tay)",
	Desc = "Tự bật lại khi chết hoặc vào server mới, như RealKid",
	Default = state.AutoBuso,
	Callback = function(v)
		state.AutoBuso = v
		save()
	end,
})
hakiSec:Toggle({
	Name = "Tự bật Ken (Haki quan sát)",
	Desc = "Chỉ bật khi còn lượt Ken, gọi CommE như RealKid",
	Default = state.AutoKen,
	Callback = function(v)
		state.AutoKen = v
		save()
	end,
})

local randomSec = kaitunTab:Section("Random fruit & Team")
randomSec:Toggle({
	Name = "Tự random fruit",
	Desc = "Roll Zioles Gacha theo chu kỳ (tốn Beli mỗi lần)",
	Default = state.AutoRandom,
	Callback = function(v)
		state.AutoRandom = v
		randomNext = 0
		save()
	end,
})
randomSec:Slider({
	Name = "Chu kỳ random",
	Min = 60,
	Max = 1800,
	Increment = 30,
	Default = state.RandomInterval,
	Suffix = "s",
	Callback = function(v)
		state.RandomInterval = v
		save()
	end,
})
randomSec:Button({
	Name = "Random fruit ngay",
	Callback = function()
		randomFruitNow()
	end,
})
randomSec:Label({
	Name = "Gacha yêu cầu đứng cạnh Zioles (Blox Fruit Gacha), script tự tween tới NPC. Có cooldown giữa các lần roll.",
})
randomSec:Toggle({
	Name = "Tự chọn team",
	Desc = "Chỉ SetTeam khi team hiện tại khác team đã chọn",
	Default = state.AutoTeam,
	Callback = function(v)
		state.AutoTeam = v
		if v then
			task.spawn(applyTeam, true)
		end
		save()
	end,
})
randomSec:Dropdown({
	Name = "Team",
	Options = TEAM_OPTIONS,
	Default = state.Team,
	Callback = function(v)
		state.Team = v
		local env = type(getgenv) == "function" and getgenv() or nil
		if type(env) == "table" then
			env.Team = v
		end
		if state.AutoTeam then
			task.spawn(applyTeam, true)
		end
		save()
	end,
})
randomSec:Button({
	Name = "Join team ngay",
	Desc = "Gọi SetTeam như RealKid",
	Callback = function()
		applyTeam(true)
		notifyUI("Team", "Đã gửi SetTeam: " .. tostring(getTeam()), "Info")
	end,
})

local statusLabel = kaitunTab:Label({ Name = "Trạng thái: chờ bật Kaitun..." })

local stopSec = kaitunTab:Section("Dừng khi gặp trái")
stopSec:Toggle({
	Name = "Dừng khi không store được trái trong list",
	Desc = "Trái thuộc list mà store thất bại thì tắt Kaitun, không hop nữa (cần bật Tự động store trái)",
	Default = state.StopOnFruit,
	Callback = function(v)
		state.StopOnFruit = v
		save()
	end,
})
stopSec:Dropdown({
	Name = "List trái cần dừng",
	Options = getFruitOptions(),
	MultiSelect = true,
	Default = table.clone(state.StopFruits),
	Callback = function(v)
		state.StopFruits = v or {}
		save()
	end,
})

-- ---------- Tab Hop ----------
local hopTab = Window:AddTab({ Name = "Hop Server", Icon = "⇄" })

local hopSec = hopTab:Section("Mục tiêu hop")
hopSec:Dropdown({
	Name = "Mục tiêu hop / boss farm",
	Options = HOP_OPTIONS,
	Default = state.HopMode,
	Callback = function(v)
		state.HopMode = v
		targetAbsentSince = nil
		raidHoldUntil = 0
		apiCache = {}
		local raidFlag = v == HOP_PIRATE and "auto_pirate_raid"
			or (v == HOP_FACTORY and "auto_factory_raid" or nil)
		if raidFlag then
			local ctrl = RealKidUI.Controls[raidFlag]
			if ctrl then
				ctrl:Set(true)
			else
				if v == HOP_PIRATE then
					state.AutoPirateRaid = true
				else
					state.AutoFactoryRaid = true
				end
				save()
			end
		end
		save()
	end,
})
hopSec:Toggle({
	Name = "Auto Hop mục tiêu đã chọn",
	Desc = "Còn mục tiêu thì giữ server, hết mục tiêu thì hop",
	Default = state.AutoHop,
	Callback = function(v)
		state.AutoHop = v
		save()
	end,
})
hopSec:Slider({
	Name = "Khoảng quét API (giây)",
	Desc = "Giãn cách giữa 2 lần gọi API, tránh spam",
	Min = 3,
	Max = 60,
	Increment = 1,
	Default = state.ApiInterval,
	Suffix = "s",
	Callback = function(v)
		state.ApiInterval = v
		save()
	end,
})
hopSec:Slider({
	Name = "Chờ khi hết mục tiêu",
	Desc = "Mục tiêu vắng liên tục bao nhiêu giây thì hop",
	Min = 1,
	Max = 60,
	Increment = 1,
	Default = state.HopAfterNoFruit,
	Suffix = "s",
	Callback = function(v)
		state.HopAfterNoFruit = v
		targetAbsentSince = nil
		save()
	end,
})
hopSec:Slider({
	Name = "Chờ server load",
	Min = 5,
	Max = 60,
	Increment = 1,
	Default = state.LoadWait,
	Suffix = "s",
	Callback = function(v)
		state.LoadWait = v
		save()
	end,
})
hopSec:Button({
	Name = "Hop mục tiêu ngay",
	Callback = function()
		task.spawn(doHop, "hop mục tiêu ngay")
	end,
})
hopSec:Label({ Name = "Cách chạy: Còn mục tiêu thì giữ server. Hết mục tiêu liên tục " .. tostring(state.HopAfterNoFruit) .. " giây thì tìm server bằng API, lấy server mới nhất. Raid được giữ thêm " .. RAID_HOLD .. "s sau lần thấy cuối. " .. HOP_FRUIT .. ": chỉ nhận server có trái thuộc độ hiếm đã chọn. " .. HOP_PIRATE .. "/" .. HOP_FACTORY .. ": tự bật đánh raid tương ứng. " .. HOP_CHANCE .. "/" .. HOP_RANDOM .. ": không có mục tiêu, dùng danh sách server còn chỗ." })

local infoLabel = hopTab:Label({ Name = "Đang lấy thông tin server..." })

-- ---------- Tab Raid ----------
local raidTab = Window:AddTab({ Name = "Raid", Icon = "⚔" })

local raidSec = raidTab:Section("Auto raid")
raidSec:Toggle({
	Name = "Tự đánh Pirate Raid",
	Desc = "Chỉ Sea 3 (Castle on the Sea). Rớt random fruit cho hit cuối con tanky",
	Default = state.AutoPirateRaid,
	Flag = "auto_pirate_raid",
	Callback = function(v)
		state.AutoPirateRaid = v
		save()
	end,
})
raidSec:Toggle({
	Name = "Tự đánh Factory Raid",
	Desc = "Chỉ Sea 2 (Kingdom of Rose). Phá Core trong 5 phút, rớt fruit cho top damage",
	Default = state.AutoFactoryRaid,
	Flag = "auto_factory_raid",
	Callback = function(v)
		state.AutoFactoryRaid = v
		save()
	end,
})
raidSec:Dropdown({
	Name = "Loại vũ khí",
	Desc = "Chọn loại vũ khí để đánh raid",
	Options = WEAPON_OPTIONS,
	Default = state.WeaponType,
	Callback = function(v)
		state.WeaponType = v
		save()
	end,
})
raidSec:Toggle({
	Name = "Fast Attack",
	Desc = "Melee/Sword bắn RegisterHit 2 mục tiêu, gate 0.05s; Blox Fruit dùng LeftClickRemote",
	Default = state.FastAttack,
	Callback = function(v)
		state.FastAttack = v
		save()
	end,
})
raidSec:Slider({
	Name = "Tốc độ đánh",
	Min = 0.05,
	Max = 1,
	Increment = 0.05,
	Default = state.AttackDelay,
	Suffix = "s",
	Callback = function(v)
		state.AttackDelay = v
		save()
	end,
})
raidSec:Label({
	Name = "Cần trang bị đúng loại vũ khí đã chọn. Chỉ Blox Fruit dùng chiêu (Z/X/C/V/F); Melee, Sword, Gun đánh thường. Nếu chọn Blox Fruit thì trái đang cầm được giữ lại, không bị auto store.",
})

-- ---------- Tab Webhook ----------
local webhookTab = Window:AddTab({ Name = "Webhook", Icon = "▤" })

local webSec = webhookTab:Section("Discord webhook")
webSec:Textbox({
	Name = "Webhook URL",
	Default = state.WebhookUrl,
	Placeholder = "https://discord.com/api/webhooks/...",
	Callback = function(v)
		state.WebhookUrl = tostring(v or ""):match("^%s*(.-)%s*$")
		save()
	end,
})
webSec:Button({
	Name = "Test webhook",
	Callback = testWebhook,
})

webhookStatus = webhookTab:Label({ Name = "Chưa test" })

local notifySec = webhookTab:Section("Nội dung thông báo")
notifySec:Toggle({
	Name = "Báo khi nhặt trái",
	Default = state.NotifyFruit,
	Callback = function(v)
		state.NotifyFruit = v
		save()
	end,
})
notifySec:Toggle({
	Name = "Báo khi store trái",
	Default = state.NotifyStore,
	Callback = function(v)
		state.NotifyStore = v
		save()
	end,
})
notifySec:Toggle({
	Name = "Báo khi hop server",
	Default = state.NotifyHop,
	Callback = function(v)
		state.NotifyHop = v
		save()
	end,
})
notifySec:Toggle({
	Name = "Báo khi có raid",
	Default = state.NotifyRaid,
	Callback = function(v)
		state.NotifyRaid = v
		save()
	end,
})
notifySec:Dropdown({
	Name = "Độ hiếm cần báo",
	Desc = "Chỉ gửi webhook với các độ hiếm được chọn",
	Options = RARITY_ORDER,
	MultiSelect = true,
	Default = table.clone(state.Rarities),
	Callback = function(v)
		state.Rarities = v or {}
		save()
	end,
})

-- ---------- Tab Script ----------
local scriptTab = Window:AddTab({ Name = "Script", Icon = "⚙" })

local reloadSec = scriptTab:Section("Tự chạy lại sau hop")
reloadSec:Toggle({
	Name = "Auto Load Script",
	Desc = "Tự chạy lại script sau khi đổi server (queue_on_teleport)",
	Default = state.AutoLoad,
	Callback = function(v)
		state.AutoLoad = v
		if v then
			notifyUI("Auto Load Script", "Đã bật. Để trống URL sẽ dùng bản Slim mặc định", "Info")
		end
		save()
	end,
})
reloadSec:Textbox({
	Name = "Script URL",
	Default = state.ScriptUrl,
	Placeholder = DEFAULT_SCRIPT_URL,
	Callback = function(v)
		state.ScriptUrl = tostring(v or ""):match("^%s*(.-)%s*$")
		save()
	end,
})
reloadSec:Label({
	Name = "Chỉ cần bật Auto Load Script. Để trống URL = tự dùng bản Slim trên GitHub; nhập URL nếu muốn chạy bản khác.",
})

local iconSec = scriptTab:Section("Icon menu")
iconSec:Textbox({
	Name = "Icon (rbxassetid)",
	Default = state.Icon,
	Placeholder = "rbxassetid://... (trống = mặc định)",
	Callback = function(v)
		state.Icon = tostring(v or ""):match("^%s*(.-)%s*$")
		applyIcon(state.Icon)
		save()
	end,
})
iconSec:Label({
	Name = "Đổi icon logo + nút mở menu. Nhập rbxassetid://..., hoặc tên file trong workspace nếu executor có getcustomasset. Để trống = mặc định.",
})

local miscSec = scriptTab:Section("Khác")
miscSec:Toggle({
	Name = "Anti AFK",
	Default = state.AntiAfk,
	Callback = function(v)
		state.AntiAfk = v
		save()
	end,
})
miscSec:Toggle({
	Name = "Thông báo trong game",
	Desc = "Hiện thông báo góc phải khi nhặt/store/hop",
	Default = state.NotifyUI,
	Callback = function(v)
		state.NotifyUI = v
		save()
	end,
})
miscSec:Button({
	Name = "Lưu cấu hình ngay",
	Callback = function()
		saveNow()
		notifyUI("Cấu hình", "Đã lưu " .. CFG_FILE, "Success")
	end,
})

-- ---------- Tab giao diện (UI gốc của RealKid) ----------
Window:AddSettingsTab({ Name = "Giao diện" })

collectIconLabels()
if state.Icon ~= "" then
	applyIcon(state.Icon)
end

-- ============================================================
-- Runtime loops
-- ============================================================

local function collectStep(obj, part, name)
	local display = baseName(name)
	local beforeTools = snapshotFruitTools()
	setStatus("Tween tới " .. display)
	tweenToPos(part.CFrame, state.TweenSpeed)
	local _, hrp = characterParts()
	if firetouchinterest and hrp and part then
		pcall(function()
			firetouchinterest(part, hrp, 0)
			firetouchinterest(part, hrp, 1)
		end)
	end
	local tool
	local picked = false
	local t0 = os.clock()
	while os.clock() - t0 < 6 do
		tool = findFruitTool(name) or findNewFruitTool(beforeTools)
		if tool then
			picked = true
			break
		end
		if not obj.Parent then
			task.wait(0.4)
			tool = findFruitTool(name) or findNewFruitTool(beforeTools)
			picked = tool ~= nil
			break
		end
		task.wait(0.15)
	end
	if not picked then
		-- bo qua trai nay 20s de khong ket vong lap va van hop duoc
		ignoredFruits[obj] = os.clock() + 20
		setStatus("Không nhặt được " .. display .. " (người khác lấy?)")
		return
	end
	if tool then
		-- trai spawn tu nhien ten "Fruit": lay ten that tu tool vua nhat
		local realName = tool:GetAttribute("OriginalName") or tool.Name
		if type(realName) == "string" and realName ~= "" then
			name = realName
			display = baseName(name)
		end
	end
	lastFruitSeen = os.clock()
	collected = collected + 1
	recordFruit(name, tool)
	local rarity = getRarity(name)
	notifyUI("🍎 Đã nhặt trái", display .. " (" .. rarity .. ")", "Success")
	webhookFruit(name, "found")
	local listed = state.StopOnFruit
		and state.AutoStore
		and type(state.StopFruits) == "table"
		and table.find(state.StopFruits, display) ~= nil
	if listed then
		local fruitTool = findFruitTool(name)
		if fruitTool and storeTool(fruitTool) then
			notifyUI("📦 Đã store", display, "Success")
			webhookFruit(name, "store")
			setStatus("Đã nhặt và store " .. display)
			return
		end
		-- khong store duoc: dung Kaitun, khong hop nua
		local ctrl = RealKidUI and RealKidUI.Controls and RealKidUI.Controls["kaitun_master"]
		if ctrl then
			pcall(function()
				ctrl:Set(false)
			end)
		else
			state.Kaitun = false
			save()
		end
		setStatus("Không store được " .. display .. " — đã dừng")
		notifyUI("🛑 Dừng Kaitun", "Không store được " .. display .. ", đã dừng hop", "Error")
		if state.WebhookUrl ~= "" then
			sendEmbed("🛑 Dừng Kaitun", "Không store được **" .. display .. "** trong list, đã dừng hop.\n**Tài khoản:** ||" .. plr.Name .. "||", 0xE53935, {
				{ name = "Server", value = "`" .. tostring(game.JobId) .. "`", inline = false },
				{ name = "Sea / Place", value = seaName() .. " / `" .. tostring(game.PlaceId) .. "`", inline = true },
			})
		end
		return
	end
	if state.AutoStore then
		if not tool then
			tool = findFruitTool(name)
		end
		if tool then
			if storeTool(tool) then
				notifyUI("📦 Đã store", display, "Success")
				webhookFruit(name, "store")
			else
				setStatus("Store thất bại: " .. display)
			end
		end
	end
	setStatus("Đã nhặt " .. display)
end

-- Vòng lặp tìm trái
local notifiedFruits = {}
task.spawn(function()
	while Window.Alive do
		task.wait(0.25)
		for obj in pairs(notifiedFruits) do
			if not obj.Parent then
				notifiedFruits[obj] = nil
			end
		end
		-- Raid ưu tiên hơn nhặt fruit: đang có raid thì không đi nhặt trái
		local raidOn = state.AutoPirateRaid or state.AutoFactoryRaid
		local raidBusy = raidOn and (raidActive or os.clock() < raidHoldUntil)
		if state.Kaitun and not lock and plr.Character and not raidBusy then
			local obj, part = findNearestFruit()
			if obj then
				-- quét lại raid ngay trước khi đi nhặt: cờ raidActive có thể cũ 0.5s
				if raidOn then
					raidActive = findRaidTarget() ~= nil
					raidBusy = raidActive
				end
				if not raidBusy then
					lastFruitSeen = os.clock()
					local name = obj:GetAttribute("OriginalName") or obj.Name
					if state.AutoFind then
						lock = true
						local ok, err = pcall(collectStep, obj, part, name)
						lock = false
						if not ok then
							mutedError(err)
						end
					elseif not notifiedFruits[obj] then
						notifiedFruits[obj] = true
						local rarity = getRarity(name)
						setStatus("Thấy " .. baseName(name) .. " (" .. rarity .. ") — không tween")
						notifyUI("🍎 Phát hiện trái", baseName(name) .. " (" .. rarity .. ")", "Info")
						webhookFruit(name, "found")
					end
				end
			end
		end
	end
end)

-- Vòng lặp store định kỳ
task.spawn(function()
	while Window.Alive do
		task.wait(3)
		if state.Kaitun and state.AutoStore and not lock then
			lock = true
			local ok, stored = pcall(storeAllFruits)
			lock = false
			if not ok then
				mutedError(stored)
			elseif stored > 0 then
				setStatus("Đã store " .. tostring(stored) .. " trái")
			end
		end
	end
end)

-- Vòng lặp Haki (giống RealKid: Buso qua CommF_, Ken qua CommE)
task.spawn(function()
	local lastTry = 0
	while Window.Alive do
		task.wait(1)
		local now = os.clock()
		if state.Kaitun and (state.AutoBuso or state.AutoKen)
			and plr.Character and now - lastTry >= 3 then
			lastTry = now
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			if state.AutoBuso and plr.Character:GetAttribute("BusoEnabled") ~= true then
				local buso = remotes and remotes:FindFirstChild("CommF_")
				if buso then
					pcall(function()
						buso:InvokeServer("Buso")
					end)
				end
			end
			if state.AutoKen and plr:GetAttribute("KenActive") ~= true
				and (tonumber(plr:GetAttribute("KenDodgesLeft")) or 0) > 0 then
				local ken = remotes and remotes:FindFirstChild("CommE")
				if ken then
					pcall(function()
						ken:FireServer("Ken", true)
					end)
				end
			end
		end
	end
end)

-- Vòng lặp random fruit
task.spawn(function()
	while Window.Alive do
		task.wait(1)
		if state.Kaitun and state.AutoRandom and os.clock() >= randomNext
			and not lock and not hopping and os.clock() >= raidHoldUntil then
			local interval = math.max(30, tonumber(state.RandomInterval) or 300)
			local ok, msg, retry
			lock = true
			local callOk, callErr = pcall(function()
				for _ = 1, 3 do
					ok, msg, retry = doRandomFruit()
					if not (ok and msg == "moving") then
						break
					end
					task.wait(0.5)
				end
			end)
			lock = false
			local waitFor
			if not callOk then
				waitFor = 30
				mutedError(callErr)
			elseif ok and msg == "moving" then
				waitFor = 2
			elseif ok then
				waitFor = interval
				lastFruitSeen = os.clock()
				notifyUI("🎲 Random fruit", "Đã roll: " .. tostring(msg), "Info")
			else
				waitFor = tonumber(retry) or 30
				mutedError("Random fruit: " .. tostring(msg))
			end
			randomNext = os.clock() + math.max(1, waitFor)
		end
	end
end)

-- Vòng lặp raid
task.spawn(function()
	while Window.Alive do
		task.wait(0.5)
		if state.Kaitun and (state.AutoPirateRaid or state.AutoFactoryRaid) then
			local ok, err = pcall(function()
				-- quét mỗi tick kể cả khi đang giữ lock, để vòng nhặt trái biết
				-- mà nhường đường (raid ưu tiên hơn fruit)
				local target, kind = findRaidTarget()
				raidActive = target ~= nil
				if not target or lock then
					return
				end
				raidHoldUntil = os.clock() + RAID_HOLD
				if state.NotifyRaid and os.clock() - (raidNotifyAt[kind] or 0) > 120 then
					raidNotifyAt[kind] = os.clock()
					notifyUI("⚔️ Phát hiện raid", kind, "Warn")
					webhookRaid(kind, target.Name)
				end
				lock = true
				attackRaid(target, kind)
				lock = false
			end)
			if not ok then
				lock = false
				mutedError(err)
			end
		else
			raidActive = false
		end
	end
end)

-- Vòng lặp hop: giống RealKid Hop (09, dòng 17882) —
-- còn mục tiêu thì giữ server, mục tiêu vắng liên tục N giây thì tìm bằng API.
task.spawn(function()
	while Window.Alive do
		task.wait(1.5)
		if state.Kaitun and state.AutoHop and not hopping and not lock then
			local now = os.clock()
			if now - sessionStart >= state.LoadWait then
				local shouldHop = false
				local reason = ""
				local present = false
				local targeted = true
				if state.HopMode == HOP_FRUIT then
					present = hasHarvestFruit()
				elseif state.HopMode == HOP_PIRATE then
					present = hasPirateRaid()
				elseif state.HopMode == HOP_FACTORY then
					present = hasFactoryRaid()
				elseif state.HopMode == HOP_CHANCE then
					-- quyết định ngay trong nhánh này: trong khung trái thì ở lại
					targeted = false
					local uptime = getServerUptime()
					if uptime == nil then
						if now - sessionStart >= state.LoadWait + 20 then
							shouldHop = true
							reason = "không đọc được uptime server"
						elseif not uptimeWarned then
							uptimeWarned = true
							notifyUI(state.HopMode, "Không đọc được uptime, sẽ hop nếu vẫn lỗi sau 20s", "Warn")
						end
					elseif not isFruitChanceWindow(uptime) then
						shouldHop = true
						reason = "ngoài khung trái (" .. fruitCycleText(uptime) .. ")"
					end
				else
					-- Server ngẫu nhiên: không có mục tiêu, ở lại server
					targeted = false
				end
				if targeted and not shouldHop then
					if present then
						targetAbsentSince = nil
						if state.HopMode ~= HOP_FRUIT then
							-- đang có raid: giữ server thêm 15s sau lần thấy cuối
							raidHoldUntil = now + RAID_HOLD
						end
					elseif not targetAbsentSince then
						targetAbsentSince = now
					elseif now - targetAbsentSince >= math.max(1, tonumber(state.HopAfterNoFruit) or 3) then
						shouldHop = true
						reason = "hết mục tiêu " .. tostring(state.HopMode)
					end
				end
				-- đang đánh raid / vừa xong raid -> không hop
				if raidHoldUntil > now then
					shouldHop = false
				end
				if shouldHop then
					targetAbsentSince = nil
					doHop(reason)
				end
			end
		end
	end
end)

-- Cập nhật tab Status (tổng Beli + danh sách trái)
task.spawn(function()
	while Window.Alive do
		task.wait(1)
		if statusRendered ~= collectedVersion then
			statusRendered = collectedVersion
			pcall(buildStatusRows)
		end
		local totalBeli, totalFruits = 0, 0
		for _, e in ipairs(collectedList) do
			totalBeli = totalBeli + (e.price or 0) * e.count
			totalFruits = totalFruits + e.count
		end
		beliLabel.Text = formatNumber(totalBeli)
		beliSub.Text = totalFruits == 0
			and "Beli"
			or string.format("Beli trong %d trái", totalFruits)
		local secs = math.floor(os.clock() - sessionStart)
		infoLine.Text = string.format(
			"%d servers  •  %02d:%02d:%02d  •  Ba lô: %d",
			tonumber(state.Servers) or 0,
			math.floor(secs / 3600),
			math.floor((secs % 3600) / 60),
			secs % 60,
			countFruitTools()
		)
	end
	clearFruitEsp()
end)

-- ESP trái
task.spawn(function()
	while Window.Alive do
		task.wait(0.4)
		local ok, err = pcall(function()
			if state.FruitEsp then
				fruitEspStep()
			elseif next(espObjects) then
				clearFruitEsp()
			end
		end)
		if not ok then
			mutedError(err)
		end
	end
	clearFruitEsp()
end)

-- Cập nhật label trạng thái
task.spawn(function()
	while Window.Alive do
		task.wait(1)
		if statusLabel then
			statusLabel:Set(string.format(
				"Trạng thái: %s | Đã nhặt: %d | Trái trong ba lô: %d | Chu kỳ trái: %s",
				state.Kaitun and "đang chạy" or "đã tắt",
				collected,
				countFruitTools(),
				fruitCycleText(getServerUptime())
			))
		end
	end
end)

-- Cập nhật thông tin server (tab Hop)
task.spawn(function()
	while Window.Alive do
		task.wait(5)
		if infoLabel then
			local uptime = getServerUptime()
			local lines = {
				"Job ID: " .. (game.JobId ~= "" and game.JobId or "?"),
				"Chu kỳ trái: " .. fruitCycleText(uptime),
				"Người chơi: " .. tostring(#Players:GetPlayers()),
				"Loại hop: " .. tostring(state.HopMode),
			}
			infoLabel:Set(table.concat(lines, "\n"))
		end
	end
end)

-- ============================================================
-- Khởi động
-- ============================================================

plr.CharacterAdded:Connect(function()
	task.wait(2)
	if state.Kaitun and state.AutoTeam then
		applyTeam(true)
	end
end)

plr.Idled:Connect(function()
	if not state.AntiAfk then
		return
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

setStatus(state.Kaitun and "Đang chạy" or "Đã tắt")
if state.Kaitun then
	notifyUI("Kaitun Fruit", "Đã khôi phục cấu hình và đang chạy", "Info")
	task.delay(3, function()
		if state.AutoTeam then
			applyTeam(true)
		end
	end)
else
	notifyUI("Kaitun Fruit", "Vào tab Kaitun để bật", "Info")
end
