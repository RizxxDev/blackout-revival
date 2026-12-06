-- Offline Lua 5.4 Mock Test Harness for dump_game_info.lua

local SCRIPT_DIR = (debug.getinfo(1, "S").source or ""):match("^@(.*[/\\])") or ""
local TARGET_SCRIPT = SCRIPT_DIR .. "dump_game_info.lua"

local function assertEq(actual, expected, msg)
	if actual ~= expected then
		error(string.format("ASSERTION FAILED (%s): expected %s, got %s", msg or "?", tostring(expected), tostring(actual)))
	end
end

local function assertTrue(cond, msg)
	if not cond then
		error("ASSERTION FAILED: " .. tostring(msg or "?"))
	end
end

local function assertContains(haystack, needle, msg)
	assertTrue(type(haystack) == "string" and string.find(haystack, needle, 1, true) ~= nil,
		(msg or "missing substring") .. " (expected to find: " .. tostring(needle) .. ")")
end

-- ============================================================================
-- 1. Static Audit (No Invasive / Prohibited Functions)
-- ============================================================================
do
	local forbidden = {
		"decompile",
		"saveinstance",
		"getscriptbytecode",
		"hookmetamethod",
	}
	local f = assert(io.open(TARGET_SCRIPT, "r"), "Failed to open " .. TARGET_SCRIPT)
	local src = f:read("*a")
	f:close()
	for _, pat in ipairs(forbidden) do
		assertEq(string.find(src, pat, 1, true), nil, "Forbidden keyword present: " .. pat)
	end
end

-- ============================================================================
-- 2. Minimal Roblox Types & Instance Builder
-- ============================================================================
Vector3 = {}
local Vector3MT = {
	__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end,
	__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end,
	__index = function(t, k)
		if k == "Magnitude" then
			return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
		end
		return Vector3[k]
	end,
}
function Vector3.new(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vector3MT)
end

Color3 = {}
function Color3.fromRGB(r, g, b)
	return { R = r, G = g, B = b }
end

CFrame = {}
local CFrameMT = {
	__add = function(a, v)
		return CFrame.new(a.Position.X + v.X, a.Position.Y + v.Y, a.Position.Z + v.Z)
	end,
	__index = function(t, k)
		if k == "X" then return t.Position.X end
		if k == "Y" then return t.Position.Y end
		if k == "Z" then return t.Position.Z end
		return CFrame[k]
	end,
}
function CFrame.new(x, y, z)
	if type(x) == "table" and x.X then
		return setmetatable({ Position = x }, CFrameMT)
	end
	return setmetatable({ Position = Vector3.new(x or 0, y or 0, z or 0) }, CFrameMT)
end

local function buildEnv(opts)
	local options = opts or {}
	local taggedMap = {}
	local instanceTags = {}

	local function addTag(inst, tag)
		taggedMap[tag] = taggedMap[tag] or {}
		table.insert(taggedMap[tag], inst)
		instanceTags[inst] = instanceTags[inst] or {}
		table.insert(instanceTags[inst], tag)
	end

	local function makeInstance(className, name, parent)
		local inst = {
			ClassName = className,
			Name = name or className,
			Parent = nil,
			Children = {},
			Attributes = {},
			Enabled = true,
			Anchored = false,
			HoldDuration = 1.5,
			MaxActivationDistance = 10,
			ActionText = "",
			ObjectText = "",
			WalkSpeed = 16,
			JumpPower = 50,
			JumpHeight = 7.2,
			Health = 100,
			MaxHealth = 100,
			Sit = false,
			PlatformStand = false,
			CFrame = CFrame.new(0, 0, 0),
			WorldCFrame = CFrame.new(0, 0, 0),
			GetAttribute = function(self, k)
				return self.Attributes[k]
			end,
			SetAttribute = function(self, k, v)
				self.Attributes[k] = v
			end,
			IsA = function(self, c)
				if c == "BasePart" and (self.ClassName == "Part" or self.ClassName == "MeshPart" or self.ClassName == "BasePart") then
					return true
				end
				if c == "ValueBase" and (
					self.ClassName == "NumberValue" or self.ClassName == "IntValue" or
					self.ClassName == "BoolValue" or self.ClassName == "StringValue" or
					self.ClassName == "Vector3Value" or self.ClassName == "ObjectValue"
				) then
					return true
				end
				return self.ClassName == c
			end,
			FindFirstChild = function(self, childName, recursive)
				for _, ch in ipairs(self.Children) do
					if ch.Name == childName then return ch end
				end
				if recursive then
					for _, ch in ipairs(self.Children) do
						local found = ch:FindFirstChild(childName, true)
						if found then return found end
					end
				end
				return nil
			end,
			FindFirstChildOfClass = function(self, cls)
				for _, ch in ipairs(self.Children) do
					if ch:IsA(cls) then return ch end
				end
				return nil
			end,
			FindFirstAncestorWhichIsA = function(self, cls)
				local curr = self.Parent
				while curr do
					if curr:IsA(cls) then return curr end
					curr = curr.Parent
				end
				return nil
			end,
			GetChildren = function(self)
				local copy = {}
				for i, v in ipairs(self.Children) do copy[i] = v end
				return copy
			end,
			GetDescendants = function(self)
				local out = {}
				local function walk(node)
					for _, ch in ipairs(node.Children) do
						table.insert(out, ch)
						walk(ch)
					end
				end
				walk(self)
				return out
			end,
			GetPivot = function(self)
				return self.CFrame
			end,
			GetFullName = function(self)
				local names = { self.Name }
				local curr = self.Parent
				while curr do
					table.insert(names, 1, curr.Name)
					curr = curr.Parent
				end
				return table.concat(names, ".")
			end,
		}

		if not options.omitGetAttributes then
			inst.GetAttributes = function(self)
				local copy = {}
				for k, v in pairs(self.Attributes) do
					copy[k] = v
				end
				return copy
			end
		end

		setmetatable(inst, {
			__index = function(t, k)
				if k == "Position" then
					return t.CFrame.Position
				elseif k == "WorldPosition" then
					return t.WorldCFrame.Position
				end
				return nil
			end,
			__newindex = function(t, k, v)
				if k == "Position" then
					rawset(t, "CFrame", CFrame.new(v))
				elseif k == "WorldPosition" then
					rawset(t, "WorldCFrame", CFrame.new(v))
				else
					rawset(t, k, v)
				end
			end,
		})

		if parent then
			inst.Parent = parent
			table.insert(parent.Children, inst)
		end
		return inst
	end

	local Workspace = makeInstance("Workspace", "Workspace", nil)
	Workspace.CurrentCamera = { CameraType = "Custom", FieldOfView = 70 }

	local char = makeInstance("Model", "PlayerChar", Workspace)
	local hrp = makeInstance("Part", "HumanoidRootPart", char)
	hrp.CFrame = CFrame.new(0, 3, 0)
	local hum = makeInstance("Humanoid", "Humanoid", char)

	local localPlayer = makeInstance("Player", "Tester", nil)
	localPlayer.Character = char
	local backpack = makeInstance("Backpack", "Backpack", localPlayer)
	local playerGui = makeInstance("PlayerGui", "PlayerGui", localPlayer)
	local playerScripts = makeInstance("PlayerScripts", "PlayerScripts", localPlayer)

	local playersSvc = {
		LocalPlayer = localPlayer,
		GetPlayerFromCharacter = function(_, m)
			if m == char then return localPlayer end
			return nil
		end,
	}

	local collectionSvc = {
		GetTagged = function(_, tag)
			return taggedMap[tag] or {}
		end,
		GetTags = function(_, inst)
			return instanceTags[inst] or {}
		end,
	}
	if not options.omitGetAllTags then
		collectionSvc.GetAllTags = function()
			local all = {}
			for tag, _ in pairs(taggedMap) do
				table.insert(all, tag)
			end
			return all
		end
	end

	local proximitySvc = { Enabled = true }
	local replicatedStorage = makeInstance("ReplicatedStorage", "ReplicatedStorage", nil)
	local starterPack = makeInstance("StarterPack", "StarterPack", nil)
	local starterPlayer = makeInstance("StarterPlayer", "StarterPlayer", nil)

	local notifications = {}
	local starterGui = {
		SetCore = function(_, coreName, cfg)
			if options.throwSetCore then
				error("SetCore unavailable")
			end
			table.insert(notifications, { coreName = coreName, cfg = cfg })
		end,
	}

	local writtenFiles = {}
	local clipboardData = nil

	if options.disableExporters then
		writefile = nil
		setclipboard = nil
		toclipboard = nil
	else
		writefile = function(path, content)
			writtenFiles[path] = content
		end
		setclipboard = function(content)
			clipboardData = content
		end
	end

	game = {
		PlaceId = 987654,
		GameId = 112233,
		GetService = function(_, name)
			if name == "Players" then return playersSvc end
			if name == "Workspace" then return Workspace end
			if name == "ReplicatedStorage" then return replicatedStorage end
			if name == "CollectionService" then return collectionSvc end
			if name == "ProximityPromptService" then return proximitySvc end
			if name == "StarterPack" then return starterPack end
			if name == "StarterGui" then return starterGui end
			if name == "StarterPlayer" then return starterPlayer end
			return nil
		end,
	}

	return {
		makeInstance = makeInstance,
		addTag = addTag,
		Workspace = Workspace,
		char = char,
		hrp = hrp,
		hum = hum,
		localPlayer = localPlayer,
		backpack = backpack,
		playerGui = playerGui,
		playerScripts = playerScripts,
		replicatedStorage = replicatedStorage,
		starterPack = starterPack,
		starterPlayer = starterPlayer,
		writtenFiles = writtenFiles,
		notifications = notifications,
		getClipboard = function() return clipboardData end,
	}
end

-- ============================================================================
-- 3. Test 1: Full Rich Mock World Test
-- ============================================================================
do
	local env = buildEnv()
	local mk = env.makeInstance

	env.Workspace:SetAttribute("Wave", 3)
	env.Workspace:SetAttribute("StaticTransitioning", false)
	env.localPlayer:SetAttribute("Downed", false)
	env.localPlayer:SetAttribute("Stamina", 85)

	local leaderstats = mk("Folder", "leaderstats", env.localPlayer)
	local cash = mk("IntValue", "Cash", leaderstats)
	cash.Value = 250

	local hud = mk("ScreenGui", "HUD", env.playerGui)
	hud.Enabled = true
	mk("LocalScript", "GunController", env.playerScripts)

	-- Equipped Tool: AK47
	local ak47 = mk("Tool", "AK47", env.char)
	ak47:SetAttribute("Spread", 2.5)
	ak47:SetAttribute("Recoil", 1.8)
	ak47:SetAttribute("Damage", 30)
	mk("Part", "Handle", ak47)
	local cfg = mk("Folder", "Config", ak47)
	local bulletDrop = mk("NumberValue", "BulletDrop", cfg)
	bulletDrop.Value = 0.4
	mk("RemoteEvent", "FireGun", ak47)

	-- Backpack Tool: Knife
	local knife = mk("Tool", "Knife", env.backpack)
	local knifeHandle = mk("Part", "Handle", knife)
	mk("TouchTransmitter", "TouchInterest", knifeHandle)

	-- Zombies & Friendly NPC
	local zombiesFolder = mk("Folder", "Zombies", env.Workspace)
	local walker = mk("Model", "Walker", zombiesFolder)
	local wHrp = mk("Part", "HumanoidRootPart", walker)
	wHrp.Position = Vector3.new(12, 3, 0)
	mk("Part", "Head", walker)
	local wHum = mk("Humanoid", "Humanoid", walker)
	wHum.Health = 100
	wHum.MaxHealth = 100
	env.addTag(walker, "Zombie")

	local brute = mk("Model", "BruteBoss", zombiesFolder)
	local bHrp = mk("Part", "HumanoidRootPart", brute)
	bHrp.Position = Vector3.new(30, 3, 0)
	mk("Part", "Head", brute)
	local bHum = mk("Humanoid", "Humanoid", brute)
	bHum.Health = 500
	bHum.MaxHealth = 500
	env.addTag(brute, "BossZombie")

	local npcsFolder = mk("Folder", "NPCs", env.Workspace)
	local shopkeeper = mk("Model", "Shopkeeper", npcsFolder)
	local sHrp = mk("Part", "HumanoidRootPart", shopkeeper)
	sHrp.Position = Vector3.new(-15, 3, 0)
	mk("Humanoid", "Humanoid", shopkeeper)

	-- Loot Crates & Drops
	local lootCrates = mk("Folder", "LootCrates", env.Workspace)
	local crate = mk("Model", "MilitaryCrate", lootCrates)
	local cratePart = mk("Part", "CrateBase", crate)
	cratePart.Position = Vector3.new(5, 3, 0)
	local workPos = mk("Attachment", "WorkPosition", cratePart)
	workPos.WorldCFrame = CFrame.new(5, 3, 0)
	local openPrompt = mk("ProximityPrompt", "OpenPrompt", cratePart)
	openPrompt.ActionText = "Open"
	openPrompt.ObjectText = "Military Crate"
	openPrompt.HoldDuration = 1.5
	openPrompt.MaxActivationDistance = 10

	local ammoPart = mk("Part", "AmmoBox", crate)
	ammoPart.Position = Vector3.new(6, 3, 0)
	local ammoPrompt = mk("ProximityPrompt", "AmmoPrompt", ammoPart)
	ammoPrompt.ActionText = "Take"
	ammoPrompt.ObjectText = "5.56 Ammo"
	ammoPrompt.HoldDuration = 0.5
	ammoPrompt.MaxActivationDistance = 10

	local dropsFolder = mk("Folder", "Drops", env.Workspace)
	local medkitPart = mk("Part", "MedkitPart", dropsFolder)
	medkitPart.Position = Vector3.new(8, 3, 0)
	mk("TouchTransmitter", "TouchInterest", medkitPart)

	-- ReplicatedStorage Remotes & Modules
	local remotes = mk("Folder", "Remotes", env.replicatedStorage)
	mk("RemoteEvent", "FireWeapon", remotes)
	mk("RemoteFunction", "LootContainer", remotes)
	local modules = mk("Folder", "Modules", env.replicatedStorage)
	mk("ModuleScript", "WeaponConfig", modules)

	local chunk, err = loadfile(TARGET_SCRIPT)
	assertTrue(chunk ~= nil, "Load failed: " .. tostring(err))
	chunk()

	local report = env.writtenFiles["game_dump_987654.txt"]
	assertTrue(type(report) == "string" and #report > 200, "writefile saved game_dump_987654.txt")
	assertEq(env.getClipboard(), report, "Clipboard matches saved file")
	assertEq(#env.notifications, 1, "StarterGui notification triggered")

	for i = 1, 11 do
		assertContains(report, "## " .. tostring(i) .. ".", "Section " .. tostring(i) .. " present")
	end

	local expectedTokens = {
		"PlaceId: 987654",
		"Cash = 250",
		"Downed=false",
		"Zombie",
		"BossZombie",
		"Walker",
		"BruteBoss",
		"AK47",
		"Spread = 2.5",
		"Recoil = 1.8",
		"BulletDrop = 0.4",
		"Knife",
		"TouchTransmitter",
		"Military Crate",
		"WorkPosition=true",
		"5.56 Ammo",
		"MedkitPart",
		"FireWeapon",
		"LootContainer",
		"WeaponConfig",
		"HUD",
	}
	for _, tok in ipairs(expectedTokens) do
		assertContains(report, tok, "Expected token in dump")
	end

	-- Verify LocalPlayer character is NOT listed under non-player zombie models
	local sec4Start = string.find(report, "## 4. ZOMBIE / NON-PLAYER HUMANOID MODELS", 1, true)
	local sec5Start = string.find(report, "## 5. EQUIPPED & BACKPACK TOOLS", 1, true)
	assertTrue(sec4Start ~= nil and sec5Start ~= nil, "Section 4 & 5 bounds found")
	local sec4Body = string.sub(report, sec4Start, sec5Start)
	assertEq(string.find(sec4Body, "PlayerChar", 1, true), nil, "PlayerChar excluded from zombie models")
	assertContains(sec4Body, "Total non-player Humanoid models: 3", "Only 3 non-player humanoids counted")
end

-- ============================================================================
-- 4. Test 2: Minimal / Degraded Environment Resilience Test
-- ============================================================================
do
	local env = buildEnv({
		omitGetAttributes = true,
		omitGetAllTags = true,
		throwSetCore = true,
		disableExporters = true,
	})
	local mk = env.makeInstance
	local cratePart = mk("Part", "LoosePart", env.Workspace)
	local p = mk("ProximityPrompt", "TestPrompt", cratePart)
	p.ActionText = "Use"

	local printedLines = {}
	local origPrint = print
	print = function(...)
		local parts = {}
		for i = 1, select("#", ...) do
			table.insert(parts, tostring(select(i, ...)))
		end
		table.insert(printedLines, table.concat(parts, "\t"))
	end

	local okRun, runErr = pcall(function()
		local chunk, err = loadfile(TARGET_SCRIPT)
		assertTrue(chunk ~= nil, "Load failed: " .. tostring(err))
		chunk()
	end)

	print = origPrint
	assertTrue(okRun, "Degraded environment run succeeded: " .. tostring(runErr))

	local joinedPrint = table.concat(printedLines, "\n")
	assertContains(joinedPrint, "[GameDump] Dump complete", "Summary printed")
	assertContains(joinedPrint, "## 1. GAME & PLAYER STATE", "Chunked report fallback printed")
	assertContains(joinedPrint, "## 11. PLAYER GUI TOP-LEVEL", "Chunked report reached end")
end

-- ============================================================================
-- 5. Test 3: Truncation / Cap Safety Test (170 Prompts -> Capped at 150)
-- ============================================================================
do
	local env = buildEnv()
	local mk = env.makeInstance
	local folder = mk("Folder", "ManyPrompts", env.Workspace)
	for i = 1, 170 do
		local part = mk("Part", "PromptPart_" .. tostring(i), folder)
		part.Position = Vector3.new(i, 3, 0)
		local prompt = mk("ProximityPrompt", "Prompt_" .. tostring(i), part)
		prompt.ActionText = "Interact"
	end

	local chunk, err = loadfile(TARGET_SCRIPT)
	assertTrue(chunk ~= nil, "Load failed: " .. tostring(err))
	chunk()

	local report = env.writtenFiles["game_dump_987654.txt"]
	assertContains(report, "Total ProximityPrompts in Workspace: 170", "Total prompt count reported")
	assertContains(report, "... truncated (20 more ProximityPrompts)", "Prompt cap truncation notice emitted")

	local sec6Start = string.find(report, "## 6. PROXIMITY PROMPTS", 1, true)
	local sec7Start = string.find(report, "## 7. TOUCH TRANSMITTER DROPS", 1, true)
	local sec6Body = string.sub(report, sec6Start, sec7Start)
	local listedCount = 0
	for _ in string.gmatch(sec6Body, "Enabled=") do
		listedCount = listedCount + 1
	end
	assertEq(listedCount, 150, "Listed prompts strictly capped at 150")
end

print("DUMP_TESTS_PASSED")
