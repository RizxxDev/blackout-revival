-- Blackout: Revival (Nightbound PvE) — Single-File Deep Navy Automation & Utility
-- Dual-compatible with Roblox Luau and Lua 5.4 (`luac -p` + offline mock harness).

-- ============================================================================
-- 1. Services
-- ============================================================================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local VirtualInputManager = nil
do
	local okVim, vim = pcall(function()
		return game:GetService("VirtualInputManager")
	end)
	if okVim then
		VirtualInputManager = vim
	end
end

local Lighting = nil
do
	local okLight, lightSvc = pcall(function()
		return game:GetService("Lighting")
	end)
	if okLight then
		Lighting = lightSvc
	end
end

local TweenService = nil
do
	local okTween, tweenSvc = pcall(function()
		return game:GetService("TweenService")
	end)
	if okTween then
		TweenService = tweenSvc
	end
end

local HttpService = nil
do
	local okHttp, httpSvc = pcall(function()
		return game:GetService("HttpService")
	end)
	if okHttp then
		HttpService = httpSvc
	end
end

local LocalPlayer = Players.LocalPlayer

-- ============================================================================
-- 2. Constants & Configuration
-- ============================================================================
local CONFIG_FOLDER = "BlackoutRevivalAuto"
local CONFIG_FILE = CONFIG_FOLDER .. "/MainConfig.json"
local MAX_HIGHLIGHTS = 25
local MAX_MELEE_HITS_PER_SWING = 12
local MAX_NOTIFICATIONS = 5

-- MenuUI_v3 Biru Laut Flat Design System Tokens (design.md)
local THEME = {
	Background = Color3.fromRGB(10, 22, 34),
	Sidebar = Color3.fromRGB(8, 18, 28),
	Card = Color3.fromRGB(15, 34, 52),
	Stroke = Color3.fromRGB(30, 64, 92),
	Field = Color3.fromRGB(8, 18, 28),
	Hover = Color3.fromRGB(22, 50, 72),
	Text = Color3.fromRGB(232, 245, 255),
	SubText = Color3.fromRGB(125, 160, 188),
	Accent = Color3.fromRGB(0, 150, 220),
	Danger = Color3.fromRGB(235, 80, 90),
}

local NOTIF_TYPES = {
	info = { Color = Color3.fromRGB(0, 150, 220), Symbol = "i" },
	sukses = { Color = Color3.fromRGB(46, 196, 140), Symbol = "OK" },
	peringatan = { Color = Color3.fromRGB(245, 176, 65), Symbol = "!" },
	error = { Color = Color3.fromRGB(235, 80, 90), Symbol = "X" },
}

local ESP_COLORS = {
	Zombie = Color3.fromRGB(255, 70, 70),
	BossZombie = Color3.fromRGB(200, 60, 255),
	HealLoot = Color3.fromRGB(70, 235, 110),
	HighTierLoot = Color3.fromRGB(70, 210, 255),
	StandardLoot = Color3.fromRGB(255, 215, 70),
	Objective = Color3.fromRGB(255, 155, 55),
}

local AimSuite = {
	FOV_COLORS = {
		["Ocean Blue"] = THEME.Accent,
		["Purple"] = Color3.fromRGB(145, 95, 255),
		["Red"] = THEME.Danger,
		["Green"] = Color3.fromRGB(46, 196, 140),
		["Yellow"] = Color3.fromRGB(245, 196, 65),
		["White"] = Color3.fromRGB(255, 255, 255),
		["Cyan"] = Color3.fromRGB(0, 220, 240),
	},
	Silent = {
		IncludeAI = true,
		AlwaysHit = false,
		MaxDistance = 200,
		HitChance = 100,
		HookedBulletHandler = nil,
		OrigFire = nil,
		LockedTargetPart = nil,
		LockedTargetModel = nil,
		LockedTargetInFov = false,
	},
	Fov = {
		Enabled = true,
		Outline = true,
		AutoAdjust = false,
		LockCenter = false,
		Filled = true,
		Effects = true,
		ColorName = "Ocean Blue",
		Transparency = 20,
		Thickness = 2,
		Size = 150,
		Gui = nil,
		Circle = nil,
		Stroke = nil,
	},
	Whitelist = {
		Enabled = true,
		AutoFriends = false,
		Entries = {},
		FriendCache = {},
		Dropdown = nil,
		StatusLabel = nil,
	},
}

local BUSY_TASK_LOCKS = {
	Reloading = true,
	Healing = true,
	Reviving = true,
	Interacting = true,
	Cutscene = true,
	Lockpicking = true,
}

-- Never auto-fired by Auto Loot (paid traps/vending/shops/doors/keycard readers)
local BLACKLISTED_PROMPTS = {
	ActivateTrap = true,
	BuyActionPrompt = true,
	VendingStore = true,
	AmmoStation = true,
	AmmoBox = true,
	OpenShop = true,
	SafeRoom = true,
	Custom = true,
	ReadKeycard = true,
	StartGenerator = true,
	LockDoor = true,
	Lockpick = true,
}

local STRAIGHT_BULLET_ALLOW_KEYS = {
	"spread", "recoil", "bloom", "kick", "sway", "inaccuracy",
	"deviation", "bulletdrop", "drop", "gravity", "shake",
	"camerashake", "camshake", "bob", "dispersion", "aimpunch",
	"punch", "climb",
}

local STRAIGHT_BULLET_PROTECT_KEYS = {
	"damage", "dmg", "ammo", "mag", "clip", "firerate", "rpm",
	"reload", "range", "velocity", "cost", "price", "health",
	"pellet", "burst", "penetration", "headshot", "weight",
	"equip", "prepare", "chamber", "cooldown", "delay", "distance",
	"speed",
}

local HEAL_KEYWORDS = {
	"medbox", "medkit", "med", "bandage", "first aid", "firstaid",
	"heal", "stim", "painkiller", "syringe", "health", "adrenaline",
}

local HIGH_TIER_CONTAINERS = {
	SpecialCrate = true,
	BunkerCrate = true,
	Safe = true,
	["Keycard Crate"] = true,
	LootCrate = true,
}

local DEFAULT_ZOMBIE_FOLDERS = {
	"NPCs", "Zombies", "Enemies", "Mobs", "Infected", "Hostiles",
}

local FRIENDLY_NPC_KEYWORDS = {
	"shop", "merchant", "vendor", "trader", "ally", "survivor",
	"medic", "guard", "civilian", "quest",
}

local BOSS_KEYWORDS = {
	"boss", "brute", "tank", "juggernaut", "warden",
}

local FPS_DISABLE_EFFECT_CLASSES = {
	ParticleEmitter = true,
	Trail = true,
	Beam = true,
	Smoke = true,
	Fire = true,
	Sparkles = true,
	PointLight = true,
	SpotLight = true,
	SurfaceLight = true,
}

local FPS_POST_EFFECT_CLASSES = {
	BloomEffect = true,
	BlurEffect = true,
	SunRaysEffect = true,
	DepthOfFieldEffect = true,
}

-- ============================================================================
-- 3. State, Lifecycle & trackConnection
-- ============================================================================
local Running = true
local AutoFarmPaused = false
local Connections = {}

local function trackConnection(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

-- Combat state
local KillAuraEnabled = false
local KillAuraMode = "Auto (Melee Remote + Gun Click)"
local KillAuraMultiTarget = true
local KillAuraRange = 25
local KillAuraDelay = 0.15
local LastKillAuraAt = 0
local MeleeSwingRemote = nil
local MeleeHitRemote = nil
local MeleeSwingInFlight = false
local MeleeBackoffUntil = 0

local AutoAimEnabled = false
local AutoAimMode = "Silent Aim"
local AimTargetPart = "Head"
local TargetPriority = "Nearest"
local WallCheckEnabled = false
local RespectBlockAimTag = true
local AimFov = 150
local AimSmoothness = 3

local StraightBulletEnabled = false

-- Loot state (Instant Interactions, Instant Lockpick & Auto Take Loot)
local PromptEnabled = false
local InstantLockpickEnabled = false
local AutoTakeLootEnabled = false
local LootMinigameResultRemote = nil
local LootObjectRemote = nil
local LootObjectBound = false
local CurrentLootTable = nil
local CachedItemDatabase = nil
local CachedItemShared = nil
local HookedMinigameTable = nil
local OriginalMinigameFns = {}
local ZombieFolderOverride = ""

-- Movement, Player & ESP state
local FlyEnabled = false
local FlySpeed = 60
local NoclipEnabled = false
local WalkSpeedValue = 16
local AntiAfkEnabled = true
local InfiniteStaminaEnabled = false
local HookedPlayerStorage = nil

local EspEnabled = false
local EspZombies = true
local EspLoot = true
local EspObjectives = false

-- FPS Booster state & restore caches
local FpsBoostEnabled = false
local FpsHideClutterEnabled = false
local OriginalLightingGlobalShadows = nil
local OriginalLightingEffects = {}
local OriginalFpsEffects = {}
local OriginalCastShadow = {}
local OriginalClutterTransparency = {}
local OriginalTerrainWater = nil
local OriginalQualityLevel = nil

-- Incremental caches & restore maps
local TrackedPrompts = {}
local OriginalPrompts = {}

local TrackedHumanoids = {}

local OriginalModuleFields = {}
local ModifiedModuleTables = {}
local OriginalToolAttributes = {}
local OriginalValueBases = {}

local OriginalCanCollide = {}
local FlyVelocity = nil
local FlyGyro = nil
local ActiveHighlights = {}

-- Input & camera tracking
local RmbHeld = false
local LmbHeld = false
local LastCameraPitch = nil
local MoveKeys = {
	W = false,
	A = false,
	S = false,
	D = false,
	Up = false,
	Down = false,
}

-- Stats & forward UI refs
local Stats = {
	KillAuraHits = 0,
	MinigamesWon = 0,
	LootTaken = 0,
}
local CurrentStatus = "Standby"
local LastStatusRender = ""

local UIState = {
	ScreenGui = nil,
	NotifGui = nil,
	FovGui = nil,
	WindowAPI = nil,
	Notifikasi = nil,
	CapturingKeybind = false,
	MenuToggleKey = (Enum and Enum.KeyCode and Enum.KeyCode.RightShift) or "RightShift",
	MenuVisible = true,
	ConfigControls = {},
	IsLoadingConfig = false,
	StepNotifExpiry = nil,
}

local StatusParagraph = nil
local LastScanParagraph = nil
local KillAuraToggle = nil
local FlyToggle = nil

-- ============================================================================
-- 4. Character, Transition & Busy Guards
-- ============================================================================
local function getCharacterParts()
	local character = LocalPlayer and LocalPlayer.Character
	if not character then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart or humanoid.Health <= 0 then
		return nil, nil, nil
	end
	return character, humanoid, rootPart
end

local function isInsidePlayerCharacter(inst)
	if not inst or not Players then
		return false
	end
	local curr = inst
	while curr do
		if curr:IsA("Model") then
			local okPlr, plr = pcall(function()
				if Players.GetPlayerFromCharacter then
					return Players:GetPlayerFromCharacter(curr)
				end
				return nil
			end)
			if okPlr and plr ~= nil then
				return true
			end
			local parentObj = curr.Parent
			if parentObj and parentObj.Name == "Chars" then
				return true
			end
		end
		curr = curr.Parent
	end
	return false
end

local function isWorldTransitioning()
	if Workspace and Workspace.GetAttribute then
		if Workspace:GetAttribute("StaticTransitioning") == true then
			return true
		end
	end
	return false
end

local function isPlayerBusy(rootPart)
	if isWorldTransitioning() then
		return true, "Transitioning"
	end
	if rootPart and rootPart.Anchored == true then
		return true, "Anchored"
	end
	if ProximityPromptService and ProximityPromptService.Enabled == false then
		return true, "PromptLocked"
	end
	local character = LocalPlayer and LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Sit == true then
		return true, "Sitting"
	end
	if LocalPlayer and LocalPlayer.GetAttribute then
		local lock = LocalPlayer:GetAttribute("TaskLock")
		if lock and BUSY_TASK_LOCKS[lock] then
			return true, lock
		end
		if LocalPlayer:GetAttribute("Downed") == true then
			return true, "Downed"
		end
	end
	if character and character.GetAttribute then
		if character:GetAttribute("Downed") == true then
			return true, "Downed"
		end
		if character:GetAttribute("Carrying") == true then
			return true, "Carrying"
		end
		if character:GetAttribute("ZL") == true then
			return true, "Ziplining"
		end
		if character:GetAttribute("Stunned") == true then
			return true, "Stunned"
		end
	end
	return false, nil
end

-- ============================================================================
-- 5. Incremental Caches & Prompt Helpers
-- ============================================================================
local applyFpsToInstance = nil
local applyClutterHideToInstance = nil

local function registerWorkspaceDescendant(inst)
	if not inst then
		return
	end
	if inst:IsA("ProximityPrompt") then
		TrackedPrompts[inst] = true
		if PromptEnabled then
			if OriginalPrompts[inst] == nil then
				OriginalPrompts[inst] = inst.HoldDuration
			end
			inst.HoldDuration = 0
		end
	elseif inst:IsA("Humanoid") then
		TrackedHumanoids[inst] = true
	end
	if FpsBoostEnabled and applyFpsToInstance then
		applyFpsToInstance(inst)
	end
	if FpsHideClutterEnabled and applyClutterHideToInstance then
		applyClutterHideToInstance(inst)
	end
end

local function unregisterWorkspaceDescendant(inst)
	if not inst then
		return
	end
	if inst:IsA("ProximityPrompt") then
		TrackedPrompts[inst] = nil
		OriginalPrompts[inst] = nil
	elseif inst:IsA("Humanoid") then
		TrackedHumanoids[inst] = nil
	end
	OriginalFpsEffects[inst] = nil
	OriginalCastShadow[inst] = nil
	OriginalClutterTransparency[inst] = nil
end

for _, desc in ipairs(Workspace:GetDescendants()) do
	registerWorkspaceDescendant(desc)
end
trackConnection(Workspace.DescendantAdded:Connect(registerWorkspaceDescendant))
trackConnection(Workspace.DescendantRemoving:Connect(unregisterWorkspaceDescendant))

local function applyInstantPrompts()
	for prompt, _ in pairs(TrackedPrompts) do
		if prompt and prompt.Parent then
			if OriginalPrompts[prompt] == nil then
				OriginalPrompts[prompt] = prompt.HoldDuration
			end
			prompt.HoldDuration = 0
		end
	end
end

local function restoreAllPrompts()
	for prompt, origDuration in pairs(OriginalPrompts) do
		if prompt and prompt.Parent and origDuration ~= nil then
			pcall(function()
				prompt.HoldDuration = origDuration
			end)
		end
	end
	OriginalPrompts = {}
end

local function getPositionOf(inst)
	if not inst then
		return nil
	end
	if inst:IsA("Attachment") then
		return inst.WorldPosition
	elseif inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		local hrp = inst:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			return hrp.Position
		end
		if inst.PrimaryPart then
			return inst.PrimaryPart.Position
		end
		local okPivot, pivot = pcall(function()
			if inst.GetPivot then
				return inst:GetPivot()
			end
			return nil
		end)
		if okPivot and pivot and pivot.Position then
			return pivot.Position
		end
		for _, ch in ipairs(inst:GetChildren()) do
			if ch:IsA("BasePart") then
				return ch.Position
			end
		end
	elseif inst:IsA("ProximityPrompt") then
		local parentObj = inst.Parent
		if parentObj then
			return getPositionOf(parentObj)
		end
	else
		local parentObj = inst.Parent
		if parentObj then
			return getPositionOf(parentObj)
		end
	end
	return nil
end

-- ============================================================================
-- 6. UI Status & Helpers
-- ============================================================================
local function countActiveHighlights()
	local count = 0
	for _, hl in pairs(ActiveHighlights) do
		if hl and hl.Parent ~= nil then
			count = count + 1
		end
	end
	return count
end

local function updateStatusUI(statusText)
	if statusText then
		CurrentStatus = statusText
	end
	local activeEsp = countActiveHighlights()
	local rendered = string.format(
		"Status: %s\nKill Aura Hits: %d | Instant Lockpicks: %d | Loot Taken: %d\nActive ESP: %d / %d",
		CurrentStatus,
		Stats.KillAuraHits,
		Stats.MinigamesWon,
		Stats.LootTaken,
		activeEsp,
		MAX_HIGHLIGHTS
	)
	if rendered ~= LastStatusRender then
		LastStatusRender = rendered
		if StatusParagraph and StatusParagraph.Set then
			pcall(function()
				StatusParagraph:Set(rendered)
			end)
		end
	end
end

local function hasTagSafe(inst, tag)
	if not inst or not CollectionService then
		return false
	end
	if CollectionService.HasTag then
		local ok, res = pcall(function()
			return CollectionService:HasTag(inst, tag)
		end)
		if ok then
			return res == true
		end
	end
	if CollectionService.GetTags then
		local ok, tags = pcall(function()
			return CollectionService:GetTags(inst)
		end)
		if ok and type(tags) == "table" then
			for _, t in ipairs(tags) do
				if t == tag then
					return true
				end
			end
		end
	end
	return false
end

local function getTaggedSafe(tag)
	if not CollectionService or not CollectionService.GetTagged then
		return {}
	end
	local ok, list = pcall(function()
		return CollectionService:GetTagged(tag)
	end)
	if ok and type(list) == "table" then
		return list
	end
	return {}
end

local function parseCsvKeywords(str)
	local out = {}
	if type(str) ~= "string" or str == "" then
		return out
	end
	for token in string.gmatch(str, "[^,]+") do
		local trimmed = string.match(token, "^%s*(.-)%s*$")
		if trimmed and trimmed ~= "" then
			table.insert(out, string.lower(trimmed))
		end
	end
	return out
end

local function containsAnyKeyword(text, keywords)
	if type(text) ~= "string" or text == "" then
		return false
	end
	local lower = string.lower(text)
	for _, kw in ipairs(keywords) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function findAncestorModel(inst)
	if not inst then
		return nil
	end
	local curr = inst.Parent
	while curr do
		if curr:IsA("Model") then
			return curr
		end
		curr = curr.Parent
	end
	return nil
end

local function isDescendantOfNamedFolder(inst, folderNames)
	local curr = inst and inst.Parent
	while curr do
		for _, fn in ipairs(folderNames) do
			if curr.Name == fn then
				return true
			end
		end
		curr = curr.Parent
	end
	return false
end

-- ============================================================================
-- 7. Combat Systems (Zombie Finder, Auto Aim, Straight Bullet, Kill Aura)
-- ============================================================================
local function isBossZombie(model, hum)
	if hasTagSafe(model, "BossHealthBar") then
		return true
	end
	if hum and hum.MaxHealth and hum.MaxHealth >= 300 then
		return true
	end
	if model and containsAnyKeyword(model.Name, BOSS_KEYWORDS) then
		return true
	end
	return false
end

local function isValidZombieModel(model, hum)
	if not model or not model.Parent or not model:IsA("Model") then
		return false
	end
	local humanoid = hum or model:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	if isInsidePlayerCharacter(model) then
		return false
	end
	if hasTagSafe(model, "Merchants") or isDescendantOfNamedFolder(model, { "Shops" }) then
		return false
	end
	local targetPart = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head") or model:FindFirstChild("Torso")
	if not targetPart then
		return false
	end

	local overrideTokens = parseCsvKeywords(ZombieFolderOverride)
	if #overrideTokens > 0 then
		for _, tok in ipairs(overrideTokens) do
			local curr = model.Parent
			while curr do
				if string.lower(curr.Name) == tok then
					return true
				end
				curr = curr.Parent
			end
			if CollectionService and CollectionService.GetTags then
				local okTags, tags = pcall(function()
					return CollectionService:GetTags(model)
				end)
				if okTags and type(tags) == "table" then
					for _, t in ipairs(tags) do
						if string.lower(t) == tok then
							return true
						end
					end
				end
			end
		end
		return false
	end

	if hasTagSafe(model, "NPC") or hasTagSafe(model, "ActiveCharacter") then
		return true
	end
	if isDescendantOfNamedFolder(model, DEFAULT_ZOMBIE_FOLDERS) then
		return true
	end
	if containsAnyKeyword(model.Name, FRIENDLY_NPC_KEYWORDS) then
		return false
	end
	return true
end

local function getZombieCandidates(rootPart)
	local candidates = {}
	local seen = {}
	for hum, _ in pairs(TrackedHumanoids) do
		if hum and hum.Parent then
			local model = hum.Parent
			if not seen[model] and isValidZombieModel(model, hum) then
				seen[model] = true
				local pos = getPositionOf(model)
				local dist = math.huge
				if pos and rootPart then
					dist = (rootPart.Position - pos).Magnitude
				end
				table.insert(candidates, {
					model = model,
					hum = hum,
					dist = dist,
					isBoss = isBossZombie(model, hum),
				})
			end
		end
	end
	return candidates
end

local function getAimPartForModel(model, preferredPartName)
	if not model then
		return nil
	end
	if preferredPartName == "Random" then
		local pool = {}
		for _, pName in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart" }) do
			local candidate = model:FindFirstChild(pName)
			if candidate and candidate:IsA("BasePart") then
				table.insert(pool, candidate)
			end
		end
		if #pool > 0 then
			return pool[math.random(1, #pool)]
		end
	elseif preferredPartName == "Torso" then
		local torsoPart = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
		if torsoPart and torsoPart:IsA("BasePart") then
			return torsoPart
		end
	end
	local preferred = model:FindFirstChild(preferredPartName)
	if preferred and preferred:IsA("BasePart") then
		return preferred
	end
	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	local torso = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
	if torso and torso:IsA("BasePart") then
		return torso
	end
	return nil
end

local function hasLineOfSight(origin, targetPos, character, targetModel)
	if not Workspace or not Workspace.Raycast then
		return true
	end
	local direction = targetPos - origin
	local rayParams = nil
	pcall(function()
		if RaycastParams and RaycastParams.new then
			local p = RaycastParams.new()
			local ignore = { targetModel }
			if character then
				table.insert(ignore, character)
			end
			local debris = Workspace:FindFirstChild("Debris")
			if debris then
				table.insert(ignore, debris)
			end
			local snow = Workspace:FindFirstChild("Snow")
			if snow then
				table.insert(ignore, snow)
			end
			p.FilterDescendantsInstances = ignore
			if Enum and Enum.RaycastFilterType and Enum.RaycastFilterType.Exclude then
				p.FilterType = Enum.RaycastFilterType.Exclude
			end
			rayParams = p
		end
	end)
	local okRay, result = pcall(function()
		return Workspace:Raycast(origin, direction, rayParams)
	end)
	if not okRay then
		return true
	end
	if result == nil then
		return true
	end
	local hitInst = result.Instance
	if hitInst and targetModel then
		local okDesc, isTargetPart = pcall(function()
			return hitInst:IsDescendantOf(targetModel)
		end)
		if okDesc and isTargetPart then
			return true
		end
	end
	return false
end

local function orientCameraToward(cam, targetPos, smoothness)
	if not cam or not targetPos then
		return
	end
	local camCF = cam.CFrame
	local camPos = camCF and camCF.Position or Vector3.new(0, 0, 0)
	local targetCF = nil
	if CFrame and CFrame.lookAt then
		targetCF = CFrame.lookAt(camPos, targetPos)
	else
		targetCF = CFrame.new(camPos)
	end
	if smoothness and smoothness < 1 and camCF and camCF.Lerp then
		cam.CFrame = camCF:Lerp(targetCF, smoothness)
	else
		cam.CFrame = targetCF
	end
end

function AimSuite.clamp(val, lo, hi)
	if val < lo then
		return lo
	elseif val > hi then
		return hi
	end
	return val
end

function AimSuite.getPlayerKey(plr)
	if not plr then
		return ""
	end
	if type(plr.UserId) == "number" and plr.UserId > 0 then
		return tostring(plr.UserId)
	end
	return tostring(plr.Name or "")
end

function AimSuite.isPlayerFriendCached(plr)
	if not plr or plr == LocalPlayer then
		return false
	end
	local uid = plr.UserId
	if type(uid) ~= "number" or uid <= 0 then
		return false
	end
	local cached = AimSuite.Whitelist.FriendCache[uid]
	if cached ~= nil then
		return cached
	end
	local isFriend = false
	if LocalPlayer and LocalPlayer.IsFriendsWith then
		local okF, resF = pcall(function()
			return LocalPlayer:IsFriendsWith(uid)
		end)
		if okF and resF == true then
			isFriend = true
		end
	end
	AimSuite.Whitelist.FriendCache[uid] = isFriend
	return isFriend
end

function AimSuite.isPlayerWhitelisted(plr)
	if not AimSuite.Whitelist.Enabled or not plr then
		return false
	end
	local key = AimSuite.getPlayerKey(plr)
	if key ~= "" and AimSuite.Whitelist.Entries[key] ~= nil then
		return true
	end
	if plr.Name and AimSuite.Whitelist.Entries[tostring(plr.Name)] ~= nil then
		return true
	end
	if AimSuite.Whitelist.AutoFriends and AimSuite.isPlayerFriendCached(plr) then
		return true
	end
	return false
end

function AimSuite.isTeammateOrCoop(plr)
	if not plr then
		return false
	end
	if LocalPlayer and plr == LocalPlayer then
		return true
	end
	if LocalPlayer and LocalPlayer.Team ~= nil and plr.Team == LocalPlayer.Team then
		return true
	end
	local myParty = nil
	local theirParty = nil
	if LocalPlayer and LocalPlayer.GetAttribute then
		pcall(function()
			myParty = LocalPlayer:GetAttribute("PartyId")
		end)
	end
	if plr.GetAttribute then
		pcall(function()
			theirParty = plr:GetAttribute("PartyId")
		end)
	end
	if myParty ~= nil and myParty ~= "" and myParty == theirParty then
		return true
	end
	local rushCoop = false
	if Workspace and Workspace.GetAttribute then
		pcall(function()
			if Workspace:GetAttribute("RushPVE") == true then
				rushCoop = true
			end
		end)
	end
	if not rushCoop and ReplicatedStorage and ReplicatedStorage.GetAttribute then
		pcall(function()
			if ReplicatedStorage:GetAttribute("RushPVE") == true then
				rushCoop = true
			end
		end)
	end
	if not rushCoop and LocalPlayer and LocalPlayer.GetAttribute then
		pcall(function()
			if LocalPlayer:GetAttribute("RushPVE") == true then
				rushCoop = true
			end
		end)
	end
	if rushCoop then
		return true
	end
	return false
end

function AimSuite.getWhitelistPlayersList()
	local names = {}
	if Players and Players.GetPlayers then
		local okList, list = pcall(function()
			return Players:GetPlayers()
		end)
		if okList and type(list) == "table" then
			for _, plr in ipairs(list) do
				if plr and plr ~= LocalPlayer and plr.Name then
					table.insert(names, tostring(plr.Name))
				end
			end
		end
	end
	table.sort(names)
	local opts = { "None" }
	for _, n in ipairs(names) do
		table.insert(opts, n)
	end
	return opts
end

function AimSuite.toggleWhitelistByName(playerName)
	local targetName = tostring(playerName or "")
	if targetName == "" or targetName == "None" then
		return
	end
	local matchedPlr = nil
	if Players and Players.GetPlayers then
		local okList, list = pcall(function()
			return Players:GetPlayers()
		end)
		if okList and type(list) == "table" then
			for _, plr in ipairs(list) do
				if plr and plr.Name == targetName then
					matchedPlr = plr
					break
				end
			end
		end
	end
	local key = matchedPlr and AimSuite.getPlayerKey(matchedPlr) or targetName
	if AimSuite.Whitelist.Entries[key] ~= nil then
		AimSuite.Whitelist.Entries[key] = nil
	elseif AimSuite.Whitelist.Entries[targetName] ~= nil then
		AimSuite.Whitelist.Entries[targetName] = nil
	else
		AimSuite.Whitelist.Entries[key] = targetName
	end
end

function AimSuite.refreshWhitelistUI()
	local dd = AimSuite.Whitelist.Dropdown
	if dd and dd.SetOptions then
		dd:SetOptions(AimSuite.getWhitelistPlayersList())
	end
	local lbl = AimSuite.Whitelist.StatusLabel
	if not lbl or not lbl.Set then
		return
	end
	local names = {}
	local seen = {}
	for _, displayName in pairs(AimSuite.Whitelist.Entries) do
		local dn = tostring(displayName)
		if dn ~= "" and not seen[dn] then
			seen[dn] = true
			table.insert(names, dn)
		end
	end
	if AimSuite.Whitelist.Enabled and AimSuite.Whitelist.AutoFriends and Players and Players.GetPlayers then
		local okList, list = pcall(function()
			return Players:GetPlayers()
		end)
		if okList and type(list) == "table" then
			for _, plr in ipairs(list) do
				if plr and plr ~= LocalPlayer and plr.Name and AimSuite.isPlayerFriendCached(plr) then
					local dn = tostring(plr.Name)
					if not seen[dn] then
						seen[dn] = true
						table.insert(names, dn)
					end
				end
			end
		end
	end
	table.sort(names)
	if #names == 0 then
		lbl:Set("Whitelisted: None")
	else
		lbl:Set("Whitelisted: " .. table.concat(names, ", "))
	end
end

function AimSuite.getAimCandidates(rootPart)
	local candidates = {}
	local seen = {}
	local myChar = LocalPlayer and LocalPlayer.Character

	local function tryAddPlayerModel(model, knownPlr)
		if not model or seen[model] or model == myChar or not model.Parent or not model:IsA("Model") then
			return
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			return
		end
		local part = model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChild("Head")
			or model:FindFirstChild("Torso")
			or model:FindFirstChild("UpperTorso")
		if not part then
			return
		end
		local plr = knownPlr
		if not plr and Players and Players.GetPlayerFromCharacter then
			local okPlr, p = pcall(function()
				return Players:GetPlayerFromCharacter(model)
			end)
			if okPlr then
				plr = p
			end
		end
		if plr then
			if AimSuite.isTeammateOrCoop(plr) or AimSuite.isPlayerWhitelisted(plr) then
				seen[model] = true
				return
			end
		end
		seen[model] = true
		local pos = getPositionOf(model) or part.Position
		local dist = math.huge
		if pos and rootPart then
			dist = (rootPart.Position - pos).Magnitude
		end
		table.insert(candidates, {
			model = model,
			hum = hum,
			dist = dist,
			isPlayer = true,
		})
	end

	local charsFolder = Workspace and Workspace:FindFirstChild("Chars")
	if charsFolder then
		for _, ch in ipairs(charsFolder:GetChildren()) do
			tryAddPlayerModel(ch, nil)
		end
	end
	if Players and Players.GetPlayers then
		local okList, list = pcall(function()
			return Players:GetPlayers()
		end)
		if okList and type(list) == "table" then
			for _, plr in ipairs(list) do
				if plr and plr ~= LocalPlayer and plr.Character then
					tryAddPlayerModel(plr.Character, plr)
				end
			end
		end
	end

	if AimSuite.Silent.IncludeAI then
		for _, cand in ipairs(getZombieCandidates(rootPart)) do
			if cand and cand.model and not seen[cand.model] then
				seen[cand.model] = true
				table.insert(candidates, cand)
			end
		end
	end

	return candidates
end

function AimSuite.getFovCenter(cam)
	local vpSize = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
	local cx = vpSize.X * 0.5
	local cy = vpSize.Y * 0.5
	if AimSuite.Fov.LockCenter then
		return cx, cy
	end
	if UserInputService and UserInputService.GetMouseLocation then
		local okLoc, loc = pcall(function()
			return UserInputService:GetMouseLocation()
		end)
		if okLoc and loc and type(loc.X) == "number" and type(loc.Y) == "number" then
			return loc.X, loc.Y
		end
	end
	return cx, cy
end

function AimSuite.getEffectiveFovRadius(cam)
	local base = AimFov
	if AimSuite.Fov.AutoAdjust and cam and type(cam.FieldOfView) == "number" and cam.FieldOfView > 0 then
		local scale = AimSuite.clamp(90 / cam.FieldOfView, 0.4, 3.0)
		return base * scale
	end
	return base
end

function AimSuite.findBestAimTarget(checkFov)
	local character, _, rootPart = getCharacterParts()
	if not character or not rootPart then
		return nil, nil, false
	end
	local cam = Workspace and Workspace.CurrentCamera
	if not cam then
		return nil, nil, false
	end
	local camCF = cam.CFrame
	local camPos = camCF and camCF.Position or rootPart.Position
	local centerX, centerY = AimSuite.getFovCenter(cam)
	local effRadius = AimSuite.getEffectiveFovRadius(cam)

	local bestTargetPart = nil
	local bestModel = nil
	local bestScore = math.huge
	local bestDist = math.huge

	for _, cand in ipairs(AimSuite.getAimCandidates(rootPart)) do
		if cand.dist <= AimSuite.Silent.MaxDistance then
			local model = cand.model
			local skipAim = RespectBlockAimTag and hasTagSafe(model, "BlockAimAssist")
			if not skipAim then
				local part = getAimPartForModel(model, AimTargetPart)
				if part then
					local targetPos = part.Position
					local okProj, screenPos, onScreen = pcall(function()
						if cam.WorldToViewportPoint then
							return cam:WorldToViewportPoint(targetPos)
						end
						return Vector3.new(centerX, centerY, 10), true
					end)
					if okProj and screenPos and onScreen and screenPos.Z > 0 then
						local dx = screenPos.X - centerX
						local dy = screenPos.Y - centerY
						local fovDist = math.sqrt(dx * dx + dy * dy)
						if (not checkFov) or fovDist <= effRadius then
							local losOk = true
							if WallCheckEnabled then
								losOk = hasLineOfSight(camPos, targetPos, character, model)
							end
							if losOk then
								local score = cand.dist
								if TargetPriority == "Lowest HP" then
									score = cand.hum.Health
								end
								if score < bestScore or (score == bestScore and cand.dist < bestDist) then
									bestScore = score
									bestDist = cand.dist
									bestTargetPart = part
									bestModel = model
								end
							end
						end
					end
				end
			end
		end
	end

	return bestTargetPart, bestModel, (bestTargetPart ~= nil)
end

function AimSuite.updateFovOverlay(targetLocked)
	local circle = AimSuite.Fov.Circle
	if not circle then
		return
	end
	local cam = Workspace and Workspace.CurrentCamera
	local centerX, centerY = AimSuite.getFovCenter(cam)
	local radius = AimSuite.getEffectiveFovRadius(cam)
	local diameter = math.floor(radius * 2 + 0.5)
	circle.Size = UDim2.new(0, diameter, 0, diameter)
	circle.Position = UDim2.new(0, math.floor(centerX + 0.5), 0, math.floor(centerY + 0.5))

	local activeColor = AimSuite.FOV_COLORS[AimSuite.Fov.ColorName] or THEME.Accent
	if AimSuite.Fov.Effects and targetLocked then
		activeColor = THEME.Danger
	end
	local show = Running and AimSuite.Fov.Enabled
	circle.Visible = show
	if AimSuite.Fov.Filled then
		circle.BackgroundColor3 = activeColor
		circle.BackgroundTransparency = AimSuite.clamp(1 - (AimSuite.Fov.Transparency / 100), 0, 1)
	else
		circle.BackgroundTransparency = 1
	end
	local stroke = AimSuite.Fov.Stroke
	if stroke then
		stroke.Enabled = show and AimSuite.Fov.Outline
		stroke.Color = activeColor
		stroke.Thickness = AimSuite.Fov.Thickness
	end
end

function AimSuite.enableSilentAimHook()
	if AimSuite.Silent.HookedBulletHandler and AimSuite.Silent.OrigFire then
		return true
	end
	if not ReplicatedStorage then
		return false
	end
	local gunStorage = ReplicatedStorage:FindFirstChild("GunStorage")
	local modsFolder = gunStorage and gunStorage:FindFirstChild("Mods")
	local bhMod = modsFolder and modsFolder:FindFirstChild("BulletHandler")
	if not bhMod or not bhMod:IsA("ModuleScript") then
		return false
	end
	local okReq, bh = pcall(function()
		return require(bhMod)
	end)
	if not okReq or type(bh) ~= "table" or type(bh.Fire) ~= "function" then
		return false
	end
	local origFire = bh.Fire
	AimSuite.Silent.HookedBulletHandler = bh
	AimSuite.Silent.OrigFire = origFire

	bh.Fire = function(selfArg, origin, direction, shootId, bulletId, config, ...)
		if Running and AutoAimEnabled and not AutoFarmPaused and AutoAimMode == "Silent Aim" then
			local isLocalShot = true
			if type(config) == "table" and config.Player ~= nil and LocalPlayer and config.Player ~= LocalPlayer then
				isLocalShot = false
			end
			if isLocalShot then
				local targetPart = AimSuite.Silent.LockedTargetPart
				if not targetPart or not targetPart.Parent then
					local foundPart = AimSuite.findBestAimTarget(true)
					targetPart = foundPart
				end
				if targetPart and targetPart.Parent and origin then
					local hitRoll = true
					if AimSuite.Silent.HitChance < 100 then
						if AimSuite.Silent.HitChance <= 0 then
							hitRoll = false
						else
							hitRoll = (math.random(1, 100) <= AimSuite.Silent.HitChance)
						end
					end
					if hitRoll then
						local delta = targetPart.Position - origin
						local newDir = direction
						if delta.Magnitude > 1e-6 then
							newDir = delta.Unit
						end
						local clonedConfig = {}
						if type(config) == "table" then
							for k, v in pairs(config) do
								clonedConfig[k] = v
							end
						end
						local clonedSettings = {}
						if type(clonedConfig.Settings) == "table" then
							for k, v in pairs(clonedConfig.Settings) do
								clonedSettings[k] = v
							end
						end
						local clonedFiring = {}
						if type(clonedSettings.Firing) == "table" then
							for k, v in pairs(clonedSettings.Firing) do
								clonedFiring[k] = v
							end
						end
						clonedFiring.Gravity = 0
						clonedSettings.Firing = clonedFiring
						clonedConfig.Settings = clonedSettings
						clonedConfig.TargetInformation = {
							Object = targetPart,
							Lerp = (NumberRange and NumberRange.new and NumberRange.new(1, 1)) or { Min = 1, Max = 1 },
							Distance = AimSuite.Silent.MaxDistance,
						}
						if AimSuite.Silent.AlwaysHit then
							local origEvents = type(config) == "table" and config.Events or nil
							if type(origEvents) == "table" and type(origEvents.OnHit) == "function" then
								local normDelta = origin - targetPart.Position
								local hitNorm = normDelta.Magnitude > 1e-6 and normDelta.Unit or Vector3.new(0, 1, 0)
								local hitRes = {
									Instance = targetPart,
									Position = targetPart.Position,
									Normal = hitNorm,
								}
								pcall(origEvents.OnHit, targetPart, hitRes, {
									BulletID = bulletId,
									ShootID = shootId,
									Settings = clonedSettings,
								}, Vector3.new(0, 0, 0))
							end
							clonedConfig.Events = {}
						end
						return origFire(selfArg, origin, newDir, shootId, bulletId, clonedConfig, ...)
					end
				end
			end
		end
		return origFire(selfArg, origin, direction, shootId, bulletId, config, ...)
	end
	return true
end

function AimSuite.restoreSilentAimHook()
	if AimSuite.Silent.HookedBulletHandler and AimSuite.Silent.OrigFire then
		AimSuite.Silent.HookedBulletHandler.Fire = AimSuite.Silent.OrigFire
	end
	AimSuite.Silent.HookedBulletHandler = nil
	AimSuite.Silent.OrigFire = nil
end

local function stepAutoAim()
	if not Running or AutoFarmPaused then
		AimSuite.Silent.LockedTargetPart = nil
		AimSuite.Silent.LockedTargetModel = nil
		AimSuite.Silent.LockedTargetInFov = false
		AimSuite.updateFovOverlay(false)
		return false
	end

	if AutoAimEnabled or (AimSuite.Fov.Enabled and AimSuite.Fov.Effects) then
		local bestPart, bestModel, inFov = AimSuite.findBestAimTarget(true)
		AimSuite.Silent.LockedTargetPart = bestPart
		AimSuite.Silent.LockedTargetModel = bestModel
		AimSuite.Silent.LockedTargetInFov = inFov
	else
		AimSuite.Silent.LockedTargetPart = nil
		AimSuite.Silent.LockedTargetModel = nil
		AimSuite.Silent.LockedTargetInFov = false
	end

	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)

	if not AutoAimEnabled then
		return false
	end
	if AutoAimMode == "Silent Aim" then
		return false
	end
	if (AutoAimMode == "Aimbot (Hold RMB)" or AutoAimMode == "Hold RMB") and not RmbHeld then
		return false
	end
	local cam = Workspace and Workspace.CurrentCamera
	if not cam then
		return false
	end
	if AimSuite.Silent.LockedTargetPart then
		local alpha = 1 / AimSuite.clamp(AimSmoothness, 1, 20)
		orientCameraToward(cam, AimSuite.Silent.LockedTargetPart.Position, alpha)
		return true
	end
	return false
end

-- Straight Bullet (GunCache / MeleeCache ModuleScripts + Standard Tool Fallback)
local function isStraightBulletKey(keyName, inheritedAllow)
	if type(keyName) ~= "string" then
		return false
	end
	local lower = string.lower(keyName)
	for _, prot in ipairs(STRAIGHT_BULLET_PROTECT_KEYS) do
		if string.find(lower, prot, 1, true) then
			return false
		end
	end
	for _, allow in ipairs(STRAIGHT_BULLET_ALLOW_KEYS) do
		if string.find(lower, allow, 1, true) then
			return true
		end
	end
	if inheritedAllow then
		return true
	end
	return false
end

local function sanitizeSettingsTable(tbl, visited, inheritedAllow)
	if type(tbl) ~= "table" or visited[tbl] then
		return
	end
	visited[tbl] = true
	for k, v in pairs(tbl) do
		local keyAllow = isStraightBulletKey(k, inheritedAllow)
		if type(v) == "number" then
			if keyAllow then
				if OriginalModuleFields[tbl] == nil then
					OriginalModuleFields[tbl] = {}
					table.insert(ModifiedModuleTables, tbl)
				end
				if OriginalModuleFields[tbl][k] == nil then
					OriginalModuleFields[tbl][k] = v
				end
				tbl[k] = 0
			end
		elseif type(v) == "table" then
			local nextInherited = false
			if type(k) == "string" and isStraightBulletKey(k, false) then
				nextInherited = true
			end
			sanitizeSettingsTable(v, visited, nextInherited)
		end
	end
end

local function applyStraightBulletToModule(mod)
	if not mod or not mod:IsA("ModuleScript") then
		return
	end
	local okReq, tbl = pcall(function()
		return require(mod)
	end)
	if okReq and type(tbl) == "table" then
		sanitizeSettingsTable(tbl, {}, false)
	end
end

local function applyStraightBulletToTool(tool)
	if not tool or not tool:IsA("Tool") then
		return
	end
	if tool.GetAttributes then
		local okAttrs, attrs = pcall(function()
			return tool:GetAttributes()
		end)
		if okAttrs and type(attrs) == "table" then
			for k, v in pairs(attrs) do
				if type(v) == "number" and isStraightBulletKey(k, false) then
					if OriginalToolAttributes[tool] == nil then
						OriginalToolAttributes[tool] = {}
					end
					if OriginalToolAttributes[tool][k] == nil then
						OriginalToolAttributes[tool][k] = v
					end
					pcall(function()
						tool:SetAttribute(k, 0)
					end)
				end
			end
		end
	end
	for _, desc in ipairs(tool:GetDescendants()) do
		if desc:IsA("NumberValue") or desc:IsA("IntValue") then
			if isStraightBulletKey(desc.Name, false) then
				if OriginalValueBases[desc] == nil then
					OriginalValueBases[desc] = desc.Value
				end
				desc.Value = 0
			end
		end
	end
end

local function applyStraightBulletAll()
	local function scanCacheRoot(root)
		if not root then
			return
		end
		for _, cacheName in ipairs({ "GunCache", "MeleeCache" }) do
			local cacheFolder = root:FindFirstChild(cacheName)
			if cacheFolder then
				for _, desc in ipairs(cacheFolder:GetDescendants()) do
					if desc:IsA("ModuleScript") then
						applyStraightBulletToModule(desc)
					end
				end
			end
		end
	end
	local playerGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	scanCacheRoot(playerGui)
	local storageName = Players and Players.GetAttribute and Players:GetAttribute("PLAYER_STORAGE")
	if type(storageName) == "string" and storageName ~= "" and LocalPlayer then
		scanCacheRoot(LocalPlayer:FindFirstChild(storageName))
	end
	local character = LocalPlayer and LocalPlayer.Character
	if character then
		for _, ch in ipairs(character:GetChildren()) do
			if ch:IsA("Tool") then
				applyStraightBulletToTool(ch)
			end
		end
	end
	local backpack = LocalPlayer and LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, ch in ipairs(backpack:GetChildren()) do
			if ch:IsA("Tool") then
				applyStraightBulletToTool(ch)
			end
		end
	end
end

local function restoreAllWeaponStats()
	for _, tbl in ipairs(ModifiedModuleTables) do
		local saved = OriginalModuleFields[tbl]
		if saved then
			for k, origVal in pairs(saved) do
				tbl[k] = origVal
			end
		end
	end
	OriginalModuleFields = {}
	ModifiedModuleTables = {}

	for tool, attrs in pairs(OriginalToolAttributes) do
		if tool and tool.Parent and tool.SetAttribute then
			for k, origVal in pairs(attrs) do
				pcall(function()
					tool:SetAttribute(k, origVal)
				end)
			end
		end
	end
	OriginalToolAttributes = {}

	for valObj, origVal in pairs(OriginalValueBases) do
		if valObj and valObj.Parent then
			pcall(function()
				valObj.Value = origVal
			end)
		end
	end
	OriginalValueBases = {}
end

local function getCameraPitch(cam)
	if not cam or not cam.CFrame then
		return nil
	end
	local cf = cam.CFrame
	if cf.ToOrientation then
		local okOri, rx = pcall(function()
			local pitch = cf:ToOrientation()
			return pitch
		end)
		if okOri and type(rx) == "number" then
			return rx
		end
	end
	if cf.LookVector then
		return math.asin(math.max(-1, math.min(1, cf.LookVector.Y)))
	end
	return nil
end

local function stepRecoilStabilizer(autoAimActive)
	if not Running or not StraightBulletEnabled or AutoFarmPaused or autoAimActive then
		LastCameraPitch = nil
		return
	end
	local cam = Workspace and Workspace.CurrentCamera
	if not cam then
		LastCameraPitch = nil
		return
	end
	local pitch = getCameraPitch(cam)
	if not pitch then
		return
	end
	if LmbHeld and LastCameraPitch ~= nil then
		local delta = pitch - LastCameraPitch
		if delta > 0.015 and delta < 0.35 then
			local camPos = cam.CFrame.Position
			local look = cam.CFrame.LookVector
			if look and CFrame and CFrame.lookAt then
				local flatTarget = camPos + Vector3.new(look.X, math.tan(LastCameraPitch), look.Z)
				cam.CFrame = CFrame.lookAt(camPos, flatTarget)
				pitch = LastCameraPitch
			end
		end
	end
	LastCameraPitch = pitch
end

local function triggerAttackPulse(character, targetPart)
	local firedTool = false
	if character then
		for _, ch in ipairs(character:GetChildren()) do
			if ch:IsA("Tool") then
				firedTool = true
				pcall(function()
					if ch.Activate then
						ch:Activate()
					end
				end)
				if type(firetouchinterest) == "function" and targetPart then
					for _, desc in ipairs(ch:GetDescendants()) do
						if desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
							local handle = desc.Parent
							pcall(function()
								firetouchinterest(handle, targetPart, 0)
								firetouchinterest(handle, targetPart, 1)
							end)
						end
					end
				end
			end
		end
	end
	if firedTool then
		return true
	end

	if type(mouse1click) == "function" then
		local ok = pcall(mouse1click)
		if ok then
			return true
		end
	end
	if type(mouse1press) == "function" and type(mouse1release) == "function" then
		local ok = pcall(function()
			mouse1press()
			mouse1release()
		end)
		if ok then
			return true
		end
	end
	if VirtualInputManager and VirtualInputManager.SendMouseButtonEvent then
		local cam = Workspace and Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
		local cx = vp.X * 0.5
		local cy = vp.Y * 0.5
		local ok = pcall(function()
			VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
			VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
		end)
		if ok then
			return true
		end
	end
	if VirtualUser and VirtualUser.Button1Down and VirtualUser.Button1Up then
		local ok = pcall(function()
			VirtualUser:Button1Down(Vector2.new(0, 0))
			VirtualUser:Button1Up(Vector2.new(0, 0))
		end)
		if ok then
			return true
		end
	end
	return false
end

local function ensureMeleeRemotesBound()
	if MeleeSwingRemote and MeleeSwingRemote.Parent and MeleeHitRemote and MeleeHitRemote.Parent then
		return true
	end
	if not ReplicatedStorage then
		return false
	end
	local ms = ReplicatedStorage:FindFirstChild("MeleeStorage")
	local events = ms and ms:FindFirstChild("Events")
	if not events then
		return false
	end
	MeleeSwingRemote = events:FindFirstChild("Swing")
	MeleeHitRemote = events:FindFirstChild("Hit")
	return MeleeSwingRemote ~= nil and MeleeHitRemote ~= nil
end

local function isMeleeEquipped(character)
	if not character then
		return false
	end
	if character:FindFirstChild("ServerMeleeModel") or character:FindFirstChild("LocalMeleeModel") then
		return true
	end
	for _, ch in ipairs(character:GetChildren()) do
		if ch and ch:FindFirstChild("MeleeStatus") then
			return true
		end
	end
	return false
end

local function canRunMeleeKillAura(character)
	if not character then
		return false
	end
	if MeleeSwingInFlight then
		return false
	end
	if os.clock() < MeleeBackoffUntil then
		return false
	end
	if character.GetAttribute then
		if character:GetAttribute("Sliding") == true then
			return false
		end
		if character:GetAttribute("ZL") == true then
			return false
		end
		if character:GetAttribute("Stunned") == true then
			return false
		end
		if character:GetAttribute("Blocking") == true then
			return false
		end
	end
	return true
end

local function runMeleeRemoteKillAura(character, rootPart, targetsInRange)
	if not ensureMeleeRemotesBound() or not isMeleeEquipped(character) or not canRunMeleeKillAura(character) then
		return false
	end
	if not targetsInRange or #targetsInRange == 0 then
		return false
	end

	local primaryTarget = targetsInRange[1]
	MeleeSwingInFlight = true
	local okSwing, swingData = pcall(function()
		return MeleeSwingRemote:InvokeServer(nil, nil, primaryTarget.model)
	end)
	MeleeSwingInFlight = false

	if not okSwing or not swingData then
		MeleeBackoffUntil = os.clock() + 0.25
		return false
	end

	local hitHumanoids = {}
	local maxHits = 1
	if KillAuraMultiTarget then
		maxHits = math.min(#targetsInRange, MAX_MELEE_HITS_PER_SWING)
	end

	local hitsThisSwing = 0
	for i = 1, maxHits do
		local target = targetsInRange[i]
		if target and target.hum and target.hum.Health > 0 and not hitHumanoids[target.hum] then
			local hitPart = getAimPartForModel(target.model, AimTargetPart)
			if hitPart then
				hitHumanoids[target.hum] = true
				pcall(function()
					MeleeHitRemote:FireServer(hitPart, hitPart.Position)
				end)
				hitsThisSwing = hitsThisSwing + 1
			end
		end
	end

	if hitsThisSwing > 0 then
		LastKillAuraAt = os.clock()
		Stats.KillAuraHits = Stats.KillAuraHits + hitsThisSwing
		updateStatusUI(string.format("Melee Aura: %s (x%d, %.1fm)", primaryTarget.model.Name, hitsThisSwing, primaryTarget.dist))
		return true
	end
	return false
end

local function stepKillAura(character, rootPart)
	if not KillAuraEnabled then
		return false
	end
	local now = os.clock()
	if now - LastKillAuraAt < KillAuraDelay then
		return false
	end

	local targetsInRange = {}
	for _, cand in ipairs(getZombieCandidates(rootPart)) do
		if cand.dist <= KillAuraRange then
			table.insert(targetsInRange, cand)
		end
	end
	if #targetsInRange == 0 then
		return false
	end

	table.sort(targetsInRange, function(a, b)
		return a.dist < b.dist
	end)

	if KillAuraMode == "Melee Remote Only" then
		return runMeleeRemoteKillAura(character, rootPart, targetsInRange)
	end

	if KillAuraMode == "Auto (Melee Remote + Gun Click)" then
		if isMeleeEquipped(character) and ensureMeleeRemotesBound() then
			return runMeleeRemoteKillAura(character, rootPart, targetsInRange)
		end
	end

	local bestCand = targetsInRange[1]
	local targetPart = getAimPartForModel(bestCand.model, AimTargetPart)
	if not targetPart then
		return false
	end

	local cam = Workspace and Workspace.CurrentCamera
	if cam then
		orientCameraToward(cam, targetPart.Position, 1)
	end

	triggerAttackPulse(character, targetPart)
	LastKillAuraAt = now
	Stats.KillAuraHits = Stats.KillAuraHits + 1
	updateStatusUI(string.format("Kill Aura: %s (%.1fm)", bestCand.model.Name, bestCand.dist))
	return true
end

-- ============================================================================
-- 8. Loot Helpers & Instant Lockpick (Lockpick + SafeUnlock)
-- ============================================================================
local function classifyLootPrompt(prompt)
	if not prompt or not prompt.Parent then
		return "UNMATCHED"
	end
	if isInsidePlayerCharacter(prompt) then
		return "IGNORE_PLAYER"
	end
	if BLACKLISTED_PROMPTS[prompt.Name] then
		return "BLACKLISTED"
	end
	if prompt.GetAttribute then
		if prompt:GetAttribute("Cost") ~= nil or prompt:GetAttribute("Disabled") == true then
			return "BLACKLISTED"
		end
	end

	local model = findAncestorModel(prompt)
	local modelName = model and model.Name or ""

	if prompt.Name == "OpenLootTable" then
		if containsAnyKeyword(modelName, HEAL_KEYWORDS) then
			return "HEAL_CONTAINER"
		end
		return "LOOT_CONTAINER"
	end

	if prompt.Name == "LockMinigame" then
		local unlocked = prompt.GetAttribute and prompt:GetAttribute("Unlocked") == true
		local actionUpper = string.upper(prompt.ActionText or "")
		if unlocked or actionUpper == "OPEN" then
			return "UNLOCKED_CONTAINER"
		end
		return "LOCKED_CONTAINER"
	end

	if prompt.Name == "PickUpObject" or prompt.Name == "GetEntry" then
		return "WORLD_MISC"
	end

	return "UNMATCHED"
end

local function ensureLootMinigameResultRemote()
	if LootMinigameResultRemote and LootMinigameResultRemote.Parent then
		return LootMinigameResultRemote
	end
	if not ReplicatedStorage then
		return nil
	end
	local events = ReplicatedStorage:FindFirstChild("Events")
	local loot = events and events:FindFirstChild("Loot")
	local resultRemote = loot and loot:FindFirstChild("MinigameResult")
	LootMinigameResultRemote = resultRemote
	return LootMinigameResultRemote
end

local function findMinigamesModule()
	local playerGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	local minigamesFolder = playerGui and playerGui:FindFirstChild("Minigames")
	local handler = minigamesFolder and minigamesFolder:FindFirstChild("MinigameHandler")
	local mod = handler and handler:FindFirstChild("Minigames")
	if mod and mod:IsA("ModuleScript") then
		return mod
	end
	return nil
end

local function restoreInstantLockpick()
	if HookedMinigameTable then
		if OriginalMinigameFns.SafeUnlock ~= nil then
			HookedMinigameTable.SafeUnlock = OriginalMinigameFns.SafeUnlock
		end
		if OriginalMinigameFns.Lockpick ~= nil then
			HookedMinigameTable.Lockpick = OriginalMinigameFns.Lockpick
		end
	end
	HookedMinigameTable = nil
	OriginalMinigameFns = {}
end

local function enableInstantLockpick()
	local mod = findMinigamesModule()
	if not mod then
		return false
	end
	local okReq, tbl = pcall(function()
		return require(mod)
	end)
	if not okReq or type(tbl) ~= "table" then
		return false
	end
	if HookedMinigameTable == tbl then
		return true
	end
	if HookedMinigameTable ~= nil and HookedMinigameTable ~= tbl then
		restoreInstantLockpick()
	end

	OriginalMinigameFns = {
		SafeUnlock = tbl.SafeUnlock,
		Lockpick = tbl.Lockpick,
	}
	HookedMinigameTable = tbl

	if type(OriginalMinigameFns.SafeUnlock) == "function" then
		local origSafe = OriginalMinigameFns.SafeUnlock
		tbl.SafeUnlock = function(arg4, arg5)
			if not Running or not InstantLockpickEnabled or AutoFarmPaused then
				return origSafe(arg4, arg5)
			end
			local ev = ensureLootMinigameResultRemote()
			if ev then
				pcall(function()
					ev:FireServer(arg5, true)
				end)
			end
			Stats.MinigamesWon = Stats.MinigamesWon + 1
			updateStatusUI("Instant Lockpick: SafeUnlock")
			return true
		end
	end

	if type(OriginalMinigameFns.Lockpick) == "function" then
		local origLock = OriginalMinigameFns.Lockpick
		tbl.Lockpick = function(arg18, arg19)
			if not Running or not InstantLockpickEnabled or AutoFarmPaused then
				return origLock(arg18, arg19)
			end
			local ev = ensureLootMinigameResultRemote()
			if ev then
				pcall(function()
					ev:FireServer(arg19, true)
				end)
			end
			Stats.MinigamesWon = Stats.MinigamesWon + 1
			updateStatusUI("Instant Lockpick: Lockpick")
			return true
		end
	end

	return true
end

local function getItemDatabases()
	if CachedItemDatabase and CachedItemShared then
		return CachedItemDatabase, CachedItemShared
	end
	if not ReplicatedStorage then
		return nil, nil
	end
	local mods = ReplicatedStorage:FindFirstChild("Mods")
	local itemDbMod = mods and mods:FindFirstChild("ItemDatabase")
	if itemDbMod then
		if not CachedItemDatabase then
			local okDb, dbTbl = pcall(function()
				return require(itemDbMod)
			end)
			if okDb and type(dbTbl) == "table" then
				CachedItemDatabase = dbTbl
			end
		end
		local sharedMod = itemDbMod:FindFirstChild("Shared")
		if sharedMod and not CachedItemShared then
			local okSh, shTbl = pcall(function()
				return require(sharedMod)
			end)
			if okSh and type(shTbl) == "table" then
				CachedItemShared = shTbl
			end
		end
	end
	return CachedItemDatabase, CachedItemShared
end

local function canTakeLootItem(itemObj, itemDb, sharedMod)
	if not itemObj or not itemObj.Parent then
		return false
	end
	if type(itemDb) == "table" and type(sharedMod) == "table" and type(sharedMod.CheckRequirements) == "function" then
		local def = itemDb[itemObj.Name]
		if def and def.Requirements ~= nil then
			local storageAttr = nil
			if Players and Players.GetAttribute then
				local okAttr, val = pcall(function()
					return Players:GetAttribute("PLAYER_STORAGE")
				end)
				if okAttr then
					storageAttr = val
				end
			end
			local playerStorage = (type(storageAttr) == "string" and LocalPlayer and LocalPlayer:FindFirstChild(storageAttr)) or nil
			local okReq, meets = pcall(function()
				return sharedMod.CheckRequirements(LocalPlayer, playerStorage, def.Requirements, itemObj.Name)
			end)
			if okReq and meets == false then
				return false
			end
		end
	end
	return true
end

local ensureLootObjectRemoteBound = nil

local function takeAllFromLootTable(lootTable)
	if not Running or not AutoTakeLootEnabled or AutoFarmPaused then
		return 0
	end
	if not lootTable or not lootTable.Parent then
		return 0
	end
	local remote = LootObjectRemote
	if (not remote or not remote.Parent) and ensureLootObjectRemoteBound then
		remote = ensureLootObjectRemoteBound()
	end
	if not remote then
		return 0
	end

	local character, _, rootPart = getCharacterParts()
	local refPart = (character and character:FindFirstChild("Torso")) or rootPart
	local containerPart = lootTable.Parent
	if refPart and containerPart then
		local cPos = getPositionOf(containerPart)
		if cPos and (refPart.Position - cPos).Magnitude > 10 then
			return 0
		end
	end

	local taken = 0
	local cashVal = (lootTable.GetAttribute and tonumber(lootTable:GetAttribute("Cash"))) or 0
	if cashVal > 0 then
		pcall(function()
			remote:FireServer(lootTable, "Cash")
		end)
		taken = taken + 1
	end

	local valVal = (lootTable.GetAttribute and tonumber(lootTable:GetAttribute("Valuables"))) or 0
	if valVal > 0 then
		pcall(function()
			remote:FireServer(lootTable, "Valuables")
		end)
		taken = taken + 1
	end

	local children = lootTable:GetChildren()
	table.sort(children, function(a, b)
		local la = (a.GetAttribute and tonumber(a:GetAttribute("LayoutOrder"))) or 0
		local lb = (b.GetAttribute and tonumber(b:GetAttribute("LayoutOrder"))) or 0
		return la < lb
	end)

	local itemDb, sharedMod = getItemDatabases()
	local seenStackable = {}
	for _, itemObj in ipairs(children) do
		if not Running or not AutoTakeLootEnabled or AutoFarmPaused or not lootTable.Parent then
			break
		end
		if itemObj and itemObj.Parent == lootTable and canTakeLootItem(itemObj, itemDb, sharedMod) then
			local def = (type(itemDb) == "table") and itemDb[itemObj.Name] or nil
			if def and def.Stackable then
				if not seenStackable[itemObj.Name] then
					seenStackable[itemObj.Name] = true
					local stackTarget = lootTable:FindFirstChild(itemObj.Name) or itemObj
					pcall(function()
						remote:FireServer(lootTable, stackTarget, true)
					end)
					taken = taken + 1
				end
			else
				pcall(function()
					remote:FireServer(lootTable, itemObj)
				end)
				taken = taken + 1
			end
		end
	end

	if taken > 0 then
		Stats.LootTaken = Stats.LootTaken + taken
		local lootName = (lootTable.GetAttribute and lootTable:GetAttribute("LootName")) or lootTable.Name
		updateStatusUI("Auto Took Loot: " .. tostring(lootName))
	end
	return taken
end

ensureLootObjectRemoteBound = function()
	if LootObjectBound and LootObjectRemote and LootObjectRemote.Parent then
		return LootObjectRemote
	end
	if not ReplicatedStorage then
		return nil
	end
	local events = ReplicatedStorage:FindFirstChild("Events")
	local loot = events and events:FindFirstChild("Loot")
	local ev = loot and loot:FindFirstChild("LootObject")
	if ev then
		LootObjectRemote = ev
		if not LootObjectBound then
			LootObjectBound = true
			if ev.OnClientEvent then
				trackConnection(ev.OnClientEvent:Connect(function(arg8)
					if not Running then
						return
					end
					CurrentLootTable = arg8
					if AutoTakeLootEnabled and not AutoFarmPaused and arg8 then
						takeAllFromLootTable(arg8)
					end
				end))
			end
		end
	end
	return LootObjectRemote
end

-- ============================================================================
-- 9. Movement Systems (Fly, Noclip, WalkSpeed)
-- ============================================================================
local function disableFly()
	if FlyVelocity then
		pcall(function()
			FlyVelocity:Destroy()
		end)
		FlyVelocity = nil
	end
	if FlyGyro then
		pcall(function()
			FlyGyro:Destroy()
		end)
		FlyGyro = nil
	end
	local character = LocalPlayer and LocalPlayer.Character
	if character then
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.PlatformStand = false
			end)
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp then
			pcall(function()
				if hrp.AssemblyLinearVelocity ~= nil then
					hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				end
			end)
		end
	end
end

local function ensureFlyMovers(humanoid, rootPart)
	if not humanoid or not rootPart then
		return
	end
	pcall(function()
		humanoid.PlatformStand = true
	end)
	if not FlyVelocity or not FlyVelocity.Parent or FlyVelocity.Parent ~= rootPart then
		if FlyVelocity then
			pcall(function() FlyVelocity:Destroy() end)
		end
		local bv = Instance.new("BodyVelocity")
		bv.Name = "BR_FlyVelocity"
		bv.MaxForce = Vector3.new(100000, 100000, 100000)
		bv.Velocity = Vector3.new(0, 0, 0)
		bv.Parent = rootPart
		FlyVelocity = bv
	end
	if not FlyGyro or not FlyGyro.Parent or FlyGyro.Parent ~= rootPart then
		if FlyGyro then
			pcall(function() FlyGyro:Destroy() end)
		end
		local bg = Instance.new("BodyGyro")
		bg.Name = "BR_FlyGyro"
		bg.MaxTorque = Vector3.new(100000, 100000, 100000)
		bg.CFrame = rootPart.CFrame
		bg.Parent = rootPart
		FlyGyro = bg
	end
end

local function stepFly()
	if not Running or not FlyEnabled then
		return
	end
	local _, humanoid, rootPart = getCharacterParts()
	if not humanoid or not rootPart then
		return
	end
	ensureFlyMovers(humanoid, rootPart)

	local cam = Workspace and Workspace.CurrentCamera
	local camCF = cam and cam.CFrame or rootPart.CFrame
	local lookVec = camCF.LookVector or Vector3.new(0, 0, -1)
	local rightVec = camCF.RightVector or Vector3.new(1, 0, 0)
	local moveDir = Vector3.new(0, 0, 0)

	if MoveKeys.W then
		moveDir = moveDir + lookVec
	end
	if MoveKeys.S then
		moveDir = moveDir - lookVec
	end
	if MoveKeys.D then
		moveDir = moveDir + rightVec
	end
	if MoveKeys.A then
		moveDir = moveDir - rightVec
	end
	if MoveKeys.Up then
		moveDir = moveDir + Vector3.new(0, 1, 0)
	end
	if MoveKeys.Down then
		moveDir = moveDir - Vector3.new(0, 1, 0)
	end

	local mag = moveDir.Magnitude
	if mag > 0.001 then
		local unitVec = moveDir.Unit
		if not unitVec then
			unitVec = Vector3.new(moveDir.X / mag, moveDir.Y / mag, moveDir.Z / mag)
		end
		FlyVelocity.Velocity = Vector3.new(unitVec.X * FlySpeed, unitVec.Y * FlySpeed, unitVec.Z * FlySpeed)
	else
		FlyVelocity.Velocity = Vector3.new(0, 0, 0)
	end

	if FlyGyro then
		FlyGyro.CFrame = camCF
	end
end

local function restoreNoclip()
	for part, origCollide in pairs(OriginalCanCollide) do
		if part and part.Parent and origCollide ~= nil then
			pcall(function()
				part.CanCollide = origCollide
			end)
		end
	end
	OriginalCanCollide = {}
end

local function stepNoclip()
	if not Running or not NoclipEnabled then
		return
	end
	local character = LocalPlayer and LocalPlayer.Character
	if not character then
		return
	end
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			if OriginalCanCollide[desc] == nil then
				OriginalCanCollide[desc] = desc.CanCollide
			end
			if desc.CanCollide ~= false then
				desc.CanCollide = false
			end
		end
	end
end

local function applyWalkSpeed(humanoid)
	if not humanoid then
		return
	end
	pcall(function()
		humanoid.WalkSpeed = WalkSpeedValue
	end)
end

local function getPlayerStorage()
	if not LocalPlayer or not Players or not Players.GetAttribute then
		return nil
	end
	local okAttr, storageName = pcall(function()
		return Players:GetAttribute("PLAYER_STORAGE")
	end)
	if not okAttr or type(storageName) ~= "string" or storageName == "" then
		return nil
	end
	return LocalPlayer:FindFirstChild(storageName)
end

local function applyInfiniteStamina()
	if not Running or not InfiniteStaminaEnabled then
		return
	end
	local storage = getPlayerStorage()
	if not storage then
		return
	end
	if HookedPlayerStorage ~= storage then
		HookedPlayerStorage = storage
		if storage.GetAttributeChangedSignal then
			local okSig, sig = pcall(function()
				return storage:GetAttributeChangedSignal("Stamina")
			end)
			if okSig and sig then
				trackConnection(sig:Connect(function()
					if not Running or not InfiniteStaminaEnabled then
						return
					end
					local cur = tonumber(storage:GetAttribute("Stamina"))
					if cur == nil or cur < 100 then
						pcall(function()
							storage:SetAttribute("Stamina", 100)
						end)
					end
				end))
			end
		end
	end
	local cur = storage.GetAttribute and tonumber(storage:GetAttribute("Stamina")) or nil
	if cur == nil or cur < 100 then
		pcall(function()
			storage:SetAttribute("Stamina", 100)
		end)
	end
end

-- FPS Booster (Reversible Safe Mode + Optional Snow/Leaves/ExtraDecals Hider)
applyFpsToInstance = function(inst)
	if not inst or not inst.Parent then
		return
	end
	local cls = inst.ClassName
	if cls and FPS_DISABLE_EFFECT_CLASSES[cls] then
		if OriginalFpsEffects[inst] == nil then
			local okEn, en = pcall(function()
				return inst.Enabled
			end)
			if okEn and en ~= nil then
				OriginalFpsEffects[inst] = en
			end
		end
		pcall(function()
			inst.Enabled = false
		end)
	elseif inst:IsA("BasePart") then
		if OriginalCastShadow[inst] == nil then
			local okCs, cs = pcall(function()
				return inst.CastShadow
			end)
			if okCs and cs ~= nil then
				OriginalCastShadow[inst] = cs
			end
		end
		pcall(function()
			inst.CastShadow = false
		end)
	end
end

local function enableFpsBooster()
	if Lighting then
		if OriginalLightingGlobalShadows == nil then
			local okGs, gs = pcall(function()
				return Lighting.GlobalShadows
			end)
			if okGs and gs ~= nil then
				OriginalLightingGlobalShadows = gs
			end
		end
		pcall(function()
			Lighting.GlobalShadows = false
		end)
		local okCh, children = pcall(function()
			return Lighting:GetChildren()
		end)
		if okCh and type(children) == "table" then
			for _, ch in ipairs(children) do
				if ch and ch.ClassName and FPS_POST_EFFECT_CLASSES[ch.ClassName] then
					if OriginalLightingEffects[ch] == nil then
						local okEn, en = pcall(function()
							return ch.Enabled
						end)
						if okEn and en ~= nil then
							OriginalLightingEffects[ch] = en
						end
					end
					pcall(function()
						ch.Enabled = false
					end)
				end
			end
		end
	end

	if Workspace then
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			if OriginalTerrainWater == nil then
				pcall(function()
					OriginalTerrainWater = {
						WaterWaveSize = terrain.WaterWaveSize,
						WaterWaveSpeed = terrain.WaterWaveSpeed,
						WaterReflectance = terrain.WaterReflectance,
					}
				end)
			end
			pcall(function()
				terrain.WaterWaveSize = 0
				terrain.WaterWaveSpeed = 0
				terrain.WaterReflectance = 0
			end)
		end
		for _, desc in ipairs(Workspace:GetDescendants()) do
			applyFpsToInstance(desc)
		end
	end

	pcall(function()
		if type(settings) == "function" and Enum and Enum.QualityLevel then
			local renderSettings = settings():FindFirstChild("Rendering") or settings().Rendering
			if renderSettings then
				if OriginalQualityLevel == nil then
					OriginalQualityLevel = renderSettings.QualityLevel
				end
				renderSettings.QualityLevel = Enum.QualityLevel.Level01
			end
		end
	end)
end

local function restoreFpsBooster()
	if Lighting and OriginalLightingGlobalShadows ~= nil then
		pcall(function()
			Lighting.GlobalShadows = OriginalLightingGlobalShadows
		end)
	end
	OriginalLightingGlobalShadows = nil

	for inst, origEn in pairs(OriginalLightingEffects) do
		if inst and inst.Parent and origEn ~= nil then
			pcall(function()
				inst.Enabled = origEn
			end)
		end
	end
	OriginalLightingEffects = {}

	for inst, origEn in pairs(OriginalFpsEffects) do
		if inst and inst.Parent and origEn ~= nil then
			pcall(function()
				inst.Enabled = origEn
			end)
		end
	end
	OriginalFpsEffects = {}

	for part, origCs in pairs(OriginalCastShadow) do
		if part and part.Parent and origCs ~= nil then
			pcall(function()
				part.CastShadow = origCs
			end)
		end
	end
	OriginalCastShadow = {}

	if Workspace and OriginalTerrainWater ~= nil then
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			pcall(function()
				terrain.WaterWaveSize = OriginalTerrainWater.WaterWaveSize
				terrain.WaterWaveSpeed = OriginalTerrainWater.WaterWaveSpeed
				terrain.WaterReflectance = OriginalTerrainWater.WaterReflectance
			end)
		end
	end
	OriginalTerrainWater = nil

	if OriginalQualityLevel ~= nil then
		pcall(function()
			if type(settings) == "function" then
				local renderSettings = settings():FindFirstChild("Rendering") or settings().Rendering
				if renderSettings then
					renderSettings.QualityLevel = OriginalQualityLevel
				end
			end
		end)
	end
	OriginalQualityLevel = nil
end

applyClutterHideToInstance = function(inst)
	if not inst or not inst.Parent then
		return
	end
	local isVisualObj = inst:IsA("BasePart") or inst:IsA("Decal") or inst:IsA("Texture")
	if not isVisualObj then
		return
	end
	local shouldHide = false
	if hasTagSafe(inst, "Snow") or hasTagSafe(inst, "Leaves") or isDescendantOfNamedFolder(inst, { "Snow" }) then
		shouldHide = true
	elseif hasTagSafe(inst, "ExtraMapDetails") and (inst:IsA("Decal") or inst:IsA("Texture")) then
		shouldHide = true
	end
	if not shouldHide then
		return
	end
	if OriginalClutterTransparency[inst] == nil then
		local okTr, tr = pcall(function()
			return inst.Transparency
		end)
		if okTr and tr ~= nil then
			OriginalClutterTransparency[inst] = tr
		end
	end
	pcall(function()
		inst.Transparency = 1
	end)
end

local function enableClutterHider()
	for _, tagName in ipairs({ "Snow", "Leaves", "ExtraMapDetails" }) do
		for _, obj in ipairs(getTaggedSafe(tagName)) do
			applyClutterHideToInstance(obj)
		end
	end
	if Workspace then
		local snowFolder = Workspace:FindFirstChild("Snow")
		if snowFolder then
			for _, desc in ipairs(snowFolder:GetDescendants()) do
				applyClutterHideToInstance(desc)
			end
		end
	end
end

local function restoreClutterHider()
	for inst, origTr in pairs(OriginalClutterTransparency) do
		if inst and inst.Parent and origTr ~= nil then
			pcall(function()
				inst.Transparency = origTr
			end)
		end
	end
	OriginalClutterTransparency = {}
end

-- ============================================================================
-- 10. ESP / Highlight Manager (<= 25)
-- ============================================================================
local function clearHighlights()
	for adornee, hl in pairs(ActiveHighlights) do
		if hl then
			pcall(function()
				hl:Destroy()
			end)
		end
		ActiveHighlights[adornee] = nil
	end
end

local function hasEnabledContainerPrompt(container)
	if not container then
		return false
	end
	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			if (desc.Name == "OpenLootTable" or desc.Name == "LockMinigame") and desc.Enabled == true then
				return true
			end
		end
	end
	return false
end

local function refreshHighlights(rootPart)
	if not EspEnabled or not rootPart then
		clearHighlights()
		return
	end

	local candidates = {}
	local seenAdornee = {}
	local function addCandidate(adornee, category, dist)
		if not adornee or not adornee.Parent or seenAdornee[adornee] then
			return
		end
		seenAdornee[adornee] = true
		table.insert(candidates, {
			adornee = adornee,
			category = category,
			dist = dist,
		})
	end

	if EspZombies then
		for _, cand in ipairs(getZombieCandidates(rootPart)) do
			local cat = cand.isBoss and "BossZombie" or "Zombie"
			addCandidate(cand.model, cat, cand.dist)
		end
	end

	if EspLoot then
		for _, tagName in ipairs({ "Loot", "KeycardLoot" }) do
			for _, obj in ipairs(getTaggedSafe(tagName)) do
				if obj and obj.Parent and hasEnabledContainerPrompt(obj) then
					local pos = getPositionOf(obj)
					if pos then
						local dist = (rootPart.Position - pos).Magnitude
						local cat = "StandardLoot"
						if containsAnyKeyword(obj.Name, HEAL_KEYWORDS) then
							cat = "HealLoot"
						elseif HIGH_TIER_CONTAINERS[obj.Name] or tagName == "KeycardLoot" then
							cat = "HighTierLoot"
						end
						addCandidate(obj, cat, dist)
					end
				end
			end
		end
	end

	if EspObjectives then
		for _, tagName in ipairs({ "Fuel", "Generator", "VendingStore", "Waypoint" }) do
			for _, obj in ipairs(getTaggedSafe(tagName)) do
				if obj and obj.Parent then
					local pos = getPositionOf(obj)
					if pos then
						local dist = (rootPart.Position - pos).Magnitude
						addCandidate(obj, "Objective", dist)
					end
				end
			end
		end
	end

	table.sort(candidates, function(a, b)
		return a.dist < b.dist
	end)

	local desired = {}
	local limit = math.min(#candidates, MAX_HIGHLIGHTS)
	for i = 1, limit do
		local c = candidates[i]
		desired[c.adornee] = c.category
	end

	for adornee, hl in pairs(ActiveHighlights) do
		if not desired[adornee] or not adornee.Parent then
			if hl then
				pcall(function()
					hl:Destroy()
				end)
			end
			ActiveHighlights[adornee] = nil
		end
	end

	for adornee, cat in pairs(desired) do
		local color = ESP_COLORS[cat] or ESP_COLORS.StandardLoot
		local existing = ActiveHighlights[adornee]
		if existing and existing.Parent == adornee then
			existing.FillColor = color
			existing.OutlineColor = color
		else
			if existing then
				pcall(function() existing:Destroy() end)
			end
			local hl = Instance.new("Highlight")
			hl.Name = "BR_Highlight"
			hl.FillColor = color
			hl.OutlineColor = color
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0
			hl.Parent = adornee
			ActiveHighlights[adornee] = hl
		end
	end
end

-- ============================================================================
-- 11. Loops, Input, Character Events, Anti-AFK, Scanners & fullCleanup
-- ============================================================================
local function handleInputState(input, isDown)
	if not input then
		return
	end
	local uType = input.UserInputType
	if Enum and Enum.UserInputType then
		if uType == Enum.UserInputType.MouseButton2 then
			RmbHeld = isDown
			return
		elseif uType == Enum.UserInputType.MouseButton1 then
			LmbHeld = isDown
			return
		end
	end
	local kc = input.KeyCode
	if Enum and Enum.KeyCode and kc then
		if kc == Enum.KeyCode.W then
			MoveKeys.W = isDown
		elseif kc == Enum.KeyCode.S then
			MoveKeys.S = isDown
		elseif kc == Enum.KeyCode.A then
			MoveKeys.A = isDown
		elseif kc == Enum.KeyCode.D then
			MoveKeys.D = isDown
		elseif kc == Enum.KeyCode.Space then
			MoveKeys.Up = isDown
		elseif kc == Enum.KeyCode.LeftControl then
			MoveKeys.Down = isDown
		end
	end
end

if UserInputService then
	if UserInputService.InputBegan then
		trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed then
				handleInputState(input, true)
			end
		end))
	end
	if UserInputService.InputEnded then
		trackConnection(UserInputService.InputEnded:Connect(function(input)
			handleInputState(input, false)
		end))
	end
end

local renderSignal = (RunService and RunService.RenderStepped) or (RunService and RunService.Heartbeat)
if renderSignal then
	trackConnection(renderSignal:Connect(function()
		if not Running then
			return
		end
		local aimLocked = stepAutoAim()
		stepRecoilStabilizer(aimLocked)
		stepFly()
	end))
end

local steppedSignal = (RunService and RunService.Stepped) or (RunService and RunService.Heartbeat)
if steppedSignal then
	trackConnection(steppedSignal:Connect(function()
		if not Running then
			return
		end
		stepNoclip()
		if WalkSpeedValue ~= 16 then
			local _, hum = getCharacterParts()
			if hum and hum.WalkSpeed ~= WalkSpeedValue then
				applyWalkSpeed(hum)
			end
		end
		if InfiniteStaminaEnabled then
			applyInfiniteStamina()
		end
	end))
end

-- Main Priority Scheduler Loop
task.spawn(function()
	while Running do
		if not AutoFarmPaused and KillAuraEnabled then
			local character, humanoid, rootPart = getCharacterParts()
			if not character or not humanoid or not rootPart then
				updateStatusUI("Waiting for character...")
			else
				local busy, reason = isPlayerBusy(rootPart)
				if busy then
					updateStatusUI("Busy (" .. tostring(reason) .. ")")
				else
					local hit = stepKillAura(character, rootPart)
					if not hit then
						updateStatusUI("Active (Scanning)")
					end
				end
			end
		elseif AutoFarmPaused then
			updateStatusUI("Paused")
		end
		task.wait(0.08)
	end
end)

-- ESP & Notification Expiry Loop
task.spawn(function()
	while Running do
		if not LootObjectBound then
			ensureLootObjectRemoteBound()
		end
		if AutoAimEnabled and not AimSuite.Silent.OrigFire then
			AimSuite.enableSilentAimHook()
		end
		if EspEnabled then
			local _, _, rootPart = getCharacterParts()
			refreshHighlights(rootPart)
		end
		if UIState.StepNotifExpiry then
			UIState.StepNotifExpiry()
		end
		task.wait(0.4)
	end
end)

-- CharacterAdded & GunCache Hooks
local function hookCharacter(character)
	if not character then
		return
	end
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum and WalkSpeedValue ~= 16 then
		applyWalkSpeed(hum)
	end
	trackConnection(character.ChildAdded:Connect(function(child)
		if Running and StraightBulletEnabled and child and child:IsA("Tool") then
			applyStraightBulletToTool(child)
		end
	end))
end

local function hookPlayerGuiCaches(playerGui)
	if not playerGui then
		return
	end
	for _, cacheName in ipairs({ "GunCache", "MeleeCache" }) do
		local cacheFolder = playerGui:FindFirstChild(cacheName)
		if cacheFolder then
			trackConnection(cacheFolder.DescendantAdded:Connect(function(desc)
				if Running and StraightBulletEnabled and desc and desc:IsA("ModuleScript") then
					applyStraightBulletToModule(desc)
				end
			end))
		end
	end
	trackConnection(playerGui.ChildAdded:Connect(function(ch)
		if ch and (ch.Name == "GunCache" or ch.Name == "MeleeCache") then
			trackConnection(ch.DescendantAdded:Connect(function(desc)
				if Running and StraightBulletEnabled and desc and desc:IsA("ModuleScript") then
					applyStraightBulletToModule(desc)
				end
			end))
			if Running and StraightBulletEnabled then
				applyStraightBulletAll()
			end
		end
	end))
	trackConnection(playerGui.DescendantAdded:Connect(function(desc)
		if Running and InstantLockpickEnabled and desc and desc:IsA("ModuleScript") and desc.Name == "Minigames" then
			enableInstantLockpick()
		end
	end))
end

if LocalPlayer then
	if LocalPlayer.Character then
		hookCharacter(LocalPlayer.Character)
	end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		hookPlayerGuiCaches(pg)
	end
	local storage = getPlayerStorage()
	if storage then
		hookPlayerGuiCaches(storage)
	end
	ensureLootObjectRemoteBound()
	if LocalPlayer.CharacterAdded then
		trackConnection(LocalPlayer.CharacterAdded:Connect(function(newChar)
			if not Running then
				return
			end
			OriginalCanCollide = {}
			FlyVelocity = nil
			FlyGyro = nil
			hookCharacter(newChar)
		end))
	end
	if LocalPlayer.Idled then
		trackConnection(LocalPlayer.Idled:Connect(function()
			if not Running or not AntiAfkEnabled then
				return
			end
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0, 0))
			end)
		end))
	end
end

if Players then
	if Players.PlayerAdded then
		trackConnection(Players.PlayerAdded:Connect(function()
			if Running then
				AimSuite.refreshWhitelistUI()
			end
		end))
	end
	if Players.PlayerRemoving then
		trackConnection(Players.PlayerRemoving:Connect(function(plr)
			if plr and plr.UserId then
				AimSuite.Whitelist.FriendCache[plr.UserId] = nil
			end
			if Running then
				AimSuite.refreshWhitelistUI()
			end
		end))
	end
end

-- Discovery Scanners
local function setLastScanText(summary)
	if LastScanParagraph and LastScanParagraph.Set then
		pcall(function()
			LastScanParagraph:Set(summary)
		end)
	end
end

local function runDebugPromptScanner()
	local _, _, rootPart = getCharacterParts()
	local counts = {}
	local outLines = { "=== Blackout Revival Debug Prompt Scanner ===" }
	local unmatchedSamples = {}

	for prompt, _ in pairs(TrackedPrompts) do
		if prompt and prompt.Parent then
			local cat = classifyLootPrompt(prompt)
			counts[cat] = (counts[cat] or 0) + 1
			local pPos = getPositionOf(prompt)
			local distStr = "N/A"
			if rootPart and pPos then
				distStr = string.format("%.1f", (rootPart.Position - pPos).Magnitude)
			end
			local okPath, pathStr = pcall(function() return prompt:GetFullName() end)
			local fullPath = okPath and pathStr or prompt.Name
			local line = string.format(
				"[%s] Enabled=%s | Dist=%s | MaxDist=%s | Action=%q | Object=%q | Path=%s",
				cat,
				tostring(prompt.Enabled),
				distStr,
				tostring(prompt.MaxActivationDistance),
				tostring(prompt.ActionText or ""),
				tostring(prompt.ObjectText or ""),
				fullPath
			)
			print(line)
			table.insert(outLines, line)
			if cat == "UNMATCHED" and prompt.Enabled == true and #unmatchedSamples < 5 then
				table.insert(unmatchedSamples, string.format("%s (%s)", prompt.Name, fullPath))
			end
		end
	end

	local summaryParts = {}
	for k, v in pairs(counts) do
		table.insert(summaryParts, k .. "=" .. tostring(v))
	end
	table.sort(summaryParts)
	local summary = table.concat(summaryParts, ", ")
	if summary == "" then
		summary = "No prompts tracked"
	end
	if #unmatchedSamples > 0 then
		summary = summary .. "\nUnmatched Samples:\n- " .. table.concat(unmatchedSamples, "\n- ")
	end

	setLastScanText(summary)
	if type(setclipboard) == "function" then
		pcall(function()
			setclipboard(table.concat(outLines, "\n"))
		end)
	end
	return summary
end

local function runGunCacheLootInspector()
	local outLines = { "=== Blackout Revival GunCache & LootFrame Inspector ===" }
	local gunCount = 0
	local lootBtnCount = 0
	local playerGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")

	if playerGui then
		local gunCache = playerGui:FindFirstChild("GunCache")
		if gunCache then
			for _, desc in ipairs(gunCache:GetDescendants()) do
				if desc:IsA("ModuleScript") then
					gunCount = gunCount + 1
					local okReq, tbl = pcall(function() return require(desc) end)
					local keys = {}
					if okReq and type(tbl) == "table" then
						for k, v in pairs(tbl) do
							table.insert(keys, tostring(k) .. "=" .. tostring(v))
						end
						table.sort(keys)
					end
					local line = "[GunCache] " .. desc.Name .. ": " .. table.concat(keys, ", ")
					print(line)
					table.insert(outLines, line)
				end
			end
		end

		local mainGui = playerGui:FindFirstChild("MainGui")
		local lootFrame = mainGui and mainGui:FindFirstChild("LootFrame")
		if lootFrame then
			table.insert(outLines, "[LootFrame] Visible=" .. tostring(lootFrame.Visible))
			for _, desc in ipairs(lootFrame:GetDescendants()) do
				if desc:IsA("TextButton") or desc:IsA("ImageButton") or desc:IsA("GuiButton") then
					lootBtnCount = lootBtnCount + 1
					local okTxt, txt = pcall(function() return desc.Text end)
					local line = string.format("[LootBtn] Name=%s | Visible=%s | Text=%q",
						tostring(desc.Name), tostring(desc.Visible), tostring(okTxt and txt or ""))
					print(line)
					table.insert(outLines, line)
				end
			end
		end
	end

	local summary = string.format("GunCache Modules: %d | LootFrame Buttons: %d", gunCount, lootBtnCount)
	setLastScanText(summary)
	if type(setclipboard) == "function" then
		pcall(function()
			setclipboard(table.concat(outLines, "\n"))
		end)
	end
	return summary
end

local function fullCleanup()
	Running = false
	AutoFarmPaused = false
	KillAuraEnabled = false
	AutoAimEnabled = false
	AimSuite.Silent.AlwaysHit = false
	AimSuite.Silent.LockedTargetPart = nil
	AimSuite.Silent.LockedTargetModel = nil
	AimSuite.Silent.LockedTargetInFov = false
	StraightBulletEnabled = false
	InstantLockpickEnabled = false
	AutoTakeLootEnabled = false
	PromptEnabled = false
	FlyEnabled = false
	NoclipEnabled = false
	InfiniteStaminaEnabled = false
	HookedPlayerStorage = nil
	EspEnabled = false
	FpsBoostEnabled = false
	FpsHideClutterEnabled = false

	for _, conn in ipairs(Connections) do
		pcall(function()
			if conn and conn.Disconnect then
				conn:Disconnect()
			end
		end)
	end
	Connections = {}

	AimSuite.restoreSilentAimHook()
	restoreAllPrompts()
	restoreAllWeaponStats()
	restoreInstantLockpick()
	disableFly()
	restoreNoclip()
	clearHighlights()
	restoreFpsBooster()
	restoreClutterHider()

	local character = LocalPlayer and LocalPlayer.Character
	if character then
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.WalkSpeed = 16
			end)
		end
	end

	TrackedPrompts = {}
	TrackedHumanoids = {}
	MeleeSwingInFlight = false
	MeleeBackoffUntil = 0
	MeleeSwingRemote = nil
	MeleeHitRemote = nil
	LootMinigameResultRemote = nil
	LootObjectRemote = nil
	LootObjectBound = false
	CurrentLootTable = nil
	CachedItemDatabase = nil
	CachedItemShared = nil
	UIState.CapturingKeybind = false
	UIState.MenuVisible = false
	UIState.ConfigControls = {}
	AimSuite.Whitelist.Dropdown = nil
	AimSuite.Whitelist.StatusLabel = nil
	AimSuite.Whitelist.Entries = {}
	AimSuite.Whitelist.FriendCache = {}
	AimSuite.Fov.Gui = nil
	AimSuite.Fov.Circle = nil
	AimSuite.Fov.Stroke = nil

	if UIState.FovGui then
		pcall(function()
			UIState.FovGui:Destroy()
		end)
		UIState.FovGui = nil
	end
	if UIState.ScreenGui then
		pcall(function()
			UIState.ScreenGui:Destroy()
		end)
		UIState.ScreenGui = nil
	end
	if UIState.NotifGui then
		pcall(function()
			UIState.NotifGui:Destroy()
		end)
		UIState.NotifGui = nil
	end
	UIState.WindowAPI = nil
	UIState.Notifikasi = nil
end

-- ============================================================================
-- 12. Embedded MenuUI_v3 (design.md Biru Laut) & Notifs + Auto JSON Config
-- ============================================================================
local function initMenuUIv3()
local function clampNum(val, lo, hi)
	if val < lo then
		return lo
	elseif val > hi then
		return hi
	end
	return val
end

local function getGuiParent()
	if type(gethui) == "function" then
		local okHui, hui = pcall(gethui)
		if okHui and hui then
			return hui
		end
	end
	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		return coreGui
	end
	if LocalPlayer then
		return LocalPlayer:FindFirstChild("PlayerGui")
	end
	return nil
end

local function getFontSafe(name)
	if Enum and Enum.Font and Enum.Font[name] then
		return Enum.Font[name]
	end
	return name
end

local function getEasingStyleSafe(name)
	if Enum and Enum.EasingStyle and Enum.EasingStyle[name] then
		return Enum.EasingStyle[name]
	end
	return name
end

local function getEasingDirSafe(name)
	if Enum and Enum.EasingDirection and Enum.EasingDirection[name] then
		return Enum.EasingDirection[name]
	end
	return name
end

local function tweenProp(inst, duration, styleName, dirName, props)
	if not inst then
		return nil
	end
	if TweenService and TweenService.Create and TweenInfo and TweenInfo.new then
		local okTw, tw = pcall(function()
			local ti = TweenInfo.new(duration, getEasingStyleSafe(styleName), getEasingDirSafe(dirName))
			local obj = TweenService:Create(inst, ti, props)
			obj:Play()
			return obj
		end)
		if okTw then
			return tw
		end
	end
	for k, v in pairs(props) do
		pcall(function()
			inst[k] = v
		end)
	end
	return nil
end

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, thickness, color)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness
	stroke.Color = color
	stroke.Parent = parent
	return stroke
end

local function addPadding(parent, top, bottom, left, right)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, top)
	pad.PaddingBottom = UDim.new(0, bottom)
	pad.PaddingLeft = UDim.new(0, left)
	pad.PaddingRight = UDim.new(0, right)
	pad.Parent = parent
	return pad
end

local function setAlignLeft(lbl)
	if Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left then
		lbl.TextXAlignment = Enum.TextXAlignment.Left
	end
end

local function setAlignRight(lbl)
	if Enum and Enum.TextXAlignment and Enum.TextXAlignment.Right then
		lbl.TextXAlignment = Enum.TextXAlignment.Right
	end
end

local function keyCodeToName(kc)
	if kc == nil then
		return "None"
	end
	if type(kc) == "string" then
		return kc
	end
	local okName, nm = pcall(function()
		return kc.Name
	end)
	if okName and type(nm) == "string" and nm ~= "" then
		return nm
	end
	local s = tostring(kc)
	local stripped = string.match(s, "([^%.]+)$")
	return stripped or s
end

local function nameToKeyCode(name)
	if type(name) ~= "string" then
		return name
	end
	if Enum and Enum.KeyCode and Enum.KeyCode[name] ~= nil then
		return Enum.KeyCode[name]
	end
	return name
end

local function saveConfig()
	if UIState.IsLoadingConfig or not Running then
		return
	end
	if type(writefile) ~= "function" or not HttpService or not HttpService.JSONEncode then
		return
	end
	local data = {}
	for flag, ctrl in pairs(UIState.ConfigControls) do
		if ctrl and ctrl.Get then
			local okGet, val = pcall(function()
				return ctrl:Get()
			end)
			if okGet and val ~= nil then
				data[flag] = val
			end
		end
	end
	local okEnc, jsonStr = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if not okEnc or type(jsonStr) ~= "string" then
		return
	end
	if type(makefolder) == "function" then
		pcall(function()
			makefolder(CONFIG_FOLDER)
		end)
	end
	pcall(function()
		writefile(CONFIG_FILE, jsonStr)
	end)
end

local function loadConfig()
	if type(readfile) ~= "function" or not HttpService or not HttpService.JSONDecode then
		return
	end
	if type(isfile) == "function" then
		local okExists, exists = pcall(isfile, CONFIG_FILE)
		if not okExists or not exists then
			return
		end
	end
	local okRead, raw = pcall(readfile, CONFIG_FILE)
	if not okRead or type(raw) ~= "string" or raw == "" then
		return
	end
	local okDec, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not okDec or type(data) ~= "table" then
		return
	end
	UIState.IsLoadingConfig = true
	for flag, val in pairs(data) do
		local ctrl = UIState.ConfigControls[flag]
		if ctrl and ctrl.Set then
			pcall(function()
				ctrl:Set(val)
			end)
		end
	end
	UIState.IsLoadingConfig = false
end

-- Embedded MenuUI_v3 Notification Manager (290x66, Card/Stroke/Background symbol, max 5 stack)
local function createNotifManager(guiParent)
	local screen = Instance.new("ScreenGui")
	screen.Name = "BlackoutRevivalNotifUI"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 100
	screen.Parent = guiParent
	UIState.NotifGui = screen

	local container = Instance.new("Frame")
	container.Name = "NotifContainer"
	container.BackgroundTransparency = 1
	container.Size = UDim2.new(0, 290, 1, -32)
	container.Parent = screen

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	if Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder then
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	end
	listLayout.Parent = container

	local activeNotifs = {}
	local nextOrder = 0

	local api = {}
	function api.SetPosisi(posName)
		if posName == "KananAtas" then
			container.AnchorPoint = Vector2.new(1, 0)
			container.Position = UDim2.new(1, -16, 0, 16)
			if Enum and Enum.VerticalAlignment and Enum.VerticalAlignment.Top then
				listLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			end
		else
			container.AnchorPoint = Vector2.new(1, 1)
			container.Position = UDim2.new(1, -16, 1, -16)
			if Enum and Enum.VerticalAlignment and Enum.VerticalAlignment.Bottom then
				listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
			end
		end
	end
	api.SetPosisi("KananBawah")

	function api.Kirim(title, body, notifType, duration)
		if not Running or not container or not container.Parent then
			return nil
		end
		local info = NOTIF_TYPES[notifType] or NOTIF_TYPES.info
		local dur = tonumber(duration) or 3
		if dur < 0.5 then
			dur = 0.5
		end

		while #activeNotifs >= MAX_NOTIFICATIONS do
			local oldest = activeNotifs[1]
			if oldest and oldest.dismiss then
				oldest.dismiss(true)
			else
				table.remove(activeNotifs, 1)
			end
		end

		nextOrder = nextOrder + 1
		local card = Instance.new("Frame")
		card.Name = "NotifCard"
		card.Size = UDim2.new(0, 290, 0, 66)
		card.BackgroundColor3 = THEME.Card
		card.BorderSizePixel = 0
		card.ClipsDescendants = true
		card.LayoutOrder = nextOrder
		card.Parent = container
		addCorner(card, 8)
		addStroke(card, 1, THEME.Stroke)

		local icon = Instance.new("Frame")
		icon.Name = "TypeIcon"
		icon.Size = UDim2.new(0, 28, 0, 28)
		icon.Position = UDim2.new(0, 12, 0.5, -14)
		icon.BackgroundColor3 = info.Color
		icon.BorderSizePixel = 0
		icon.Parent = card
		addCorner(icon, 14)

		local iconLbl = Instance.new("TextLabel")
		iconLbl.Name = "IconSymbol"
		iconLbl.Size = UDim2.new(1, 0, 1, 0)
		iconLbl.BackgroundTransparency = 1
		iconLbl.Font = getFontSafe("GothamBold")
		iconLbl.TextSize = 12
		iconLbl.TextColor3 = THEME.Background
		iconLbl.Text = info.Symbol
		iconLbl.Parent = icon

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "TitleLabel"
		titleLbl.Size = UDim2.new(1, -80, 0, 18)
		titleLbl.Position = UDim2.new(0, 52, 0, 8)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = getFontSafe("GothamBold")
		titleLbl.TextSize = 13
		titleLbl.TextColor3 = THEME.Text
		titleLbl.Text = tostring(title or "Notification")
		if Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd then
			pcall(function()
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			end)
		end
		setAlignLeft(titleLbl)
		titleLbl.Parent = card

		local bodyLbl = Instance.new("TextLabel")
		bodyLbl.Name = "BodyLabel"
		bodyLbl.Size = UDim2.new(1, -64, 0, 30)
		bodyLbl.Position = UDim2.new(0, 52, 0, 28)
		bodyLbl.BackgroundTransparency = 1
		bodyLbl.Font = getFontSafe("Gotham")
		bodyLbl.TextSize = 12
		bodyLbl.TextColor3 = THEME.SubText
		bodyLbl.TextWrapped = true
		bodyLbl.Text = tostring(body or "")
		setAlignLeft(bodyLbl)
		bodyLbl.Parent = card

		local closeBtn = Instance.new("TextButton")
		closeBtn.Name = "CloseNotifButton"
		closeBtn.Size = UDim2.new(0, 22, 0, 22)
		closeBtn.Position = UDim2.new(1, -26, 0, 4)
		closeBtn.BackgroundTransparency = 1
		closeBtn.Font = getFontSafe("GothamBold")
		closeBtn.TextSize = 12
		closeBtn.TextColor3 = THEME.SubText
		closeBtn.Text = "x"
		closeBtn.Parent = card

		local progBar = Instance.new("Frame")
		progBar.Name = "ProgressBar"
		progBar.Size = UDim2.new(1, 0, 0, 3)
		progBar.Position = UDim2.new(0, 0, 1, -3)
		progBar.BackgroundColor3 = info.Color
		progBar.BorderSizePixel = 0
		progBar.Parent = card

		local entry = {
			card = card,
			expiresAt = os.clock() + dur,
			dismissed = false,
		}
		entry.dismiss = function(immediate)
			if entry.dismissed then
				return
			end
			entry.dismissed = true
			for i, item in ipairs(activeNotifs) do
				if item == entry then
					table.remove(activeNotifs, i)
					break
				end
			end
			if not immediate then
				tweenProp(card, 0.25, "Quad", "Out", { BackgroundTransparency = 1 })
			end
			pcall(function()
				card:Destroy()
			end)
		end

		table.insert(activeNotifs, entry)
		trackConnection(closeBtn.MouseButton1Click:Connect(function()
			entry.dismiss(false)
		end))

		card.Size = UDim2.new(0, 290, 0, 66)
		tweenProp(card, 0.3, "Back", "Out", { Size = UDim2.new(0, 290, 0, 66) })
		tweenProp(progBar, dur, "Linear", "Out", { Size = UDim2.new(0, 0, 0, 3) })

		return entry
	end

	UIState.StepNotifExpiry = function()
		local now = os.clock()
		for i = #activeNotifs, 1, -1 do
			local entry = activeNotifs[i]
			if entry and not entry.dismissed and now >= entry.expiresAt then
				entry.dismiss(false)
			end
		end
	end

	return api
end

-- Embedded MenuUI_v3 Library (Responsive Biru Laut Flat, design.md 1:1)
local function createCardAPI(cardMeta, sharedCtx)
	local card = cardMeta.card
	local elems = cardMeta.elems

	local function recalcCardHeight()
		local h = 24 + 22
		for _, item in ipairs(elems) do
			h = h + 10 + item.height
		end
		card.Size = UDim2.new(1, 0, 0, h)
		cardMeta.height = h
		if cardMeta.onResize then
			cardMeta.onResize()
		end
	end

	recalcCardHeight()

	local nextElemOrder = 1
	local function addElemMeta(h)
		nextElemOrder = nextElemOrder + 1
		local meta = { height = h }
		table.insert(elems, meta)
		recalcCardHeight()
		return nextElemOrder, meta
	end

	local cardAPI = {}

	function cardAPI:AddLabel(text, statusName)
		local strText = tostring(text or "")
		local lineCount = 1
		for _ in string.gmatch(strText, "\n") do
			lineCount = lineCount + 1
		end
		local initH = math.max(20, lineCount * 16)
		local order, meta = addElemMeta(initH)

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label_" .. tostring(statusName or strText)
		lbl.Size = UDim2.new(1, 0, 0, initH)
		lbl.BackgroundTransparency = 1
		lbl.Font = getFontSafe("Gotham")
		lbl.TextSize = 12
		lbl.TextColor3 = THEME.SubText
		lbl.TextWrapped = true
		lbl.Text = strText
		lbl.LayoutOrder = order
		setAlignLeft(lbl)
		lbl.Parent = card

		local lblObj = {
			Name = tostring(statusName or strText),
			Content = strText,
			Label = lbl,
		}
		function lblObj:Set(newVal)
			local s = tostring(newVal or "")
			lblObj.Content = s
			lbl.Text = s
			local lines = 1
			for _ in string.gmatch(s, "\n") do
				lines = lines + 1
			end
			local newH = math.max(20, lines * 16)
			lbl.Size = UDim2.new(1, 0, 0, newH)
			meta.height = newH
			recalcCardHeight()
		end

		if statusName then
			sharedCtx.namedCards[statusName] = lblObj
		end
		return lblObj
	end

	function cardAPI:AddButton(text, callback)
		local order = addElemMeta(32)

		local btn = Instance.new("TextButton")
		btn.Name = "Button_" .. tostring(text)
		btn.Size = UDim2.new(1, 0, 0, 32)
		btn.BackgroundColor3 = THEME.Field
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Font = getFontSafe("GothamMedium")
		btn.TextSize = 13
		btn.TextColor3 = THEME.Text
		btn.Text = tostring(text)
		btn.LayoutOrder = order
		btn.Parent = card
		addCorner(btn, 6)
		addStroke(btn, 1, THEME.Stroke)

		if btn.MouseEnter then
			trackConnection(btn.MouseEnter:Connect(function()
				tweenProp(btn, 0.15, "Quad", "Out", { BackgroundColor3 = THEME.Hover })
			end))
		end
		if btn.MouseLeave then
			trackConnection(btn.MouseLeave:Connect(function()
				tweenProp(btn, 0.15, "Quad", "Out", { BackgroundColor3 = THEME.Field })
			end))
		end
		trackConnection(btn.MouseButton1Click:Connect(function()
			if callback then
				callback()
			end
		end))

		local btnObj = {
			Name = tostring(text),
			Button = btn,
			Callback = callback,
		}
		sharedCtx.namedButtons[text] = btnObj
		return btnObj
	end

	function cardAPI:AddToggle(text, defaultVal, callback, flag)
		local order = addElemMeta(26)

		local row = Instance.new("Frame")
		row.Name = "Toggle_" .. tostring(flag or text)
		row.Size = UDim2.new(1, 0, 0, 26)
		row.BackgroundTransparency = 1
		row.LayoutOrder = order
		row.Parent = card

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, -50, 1, 0)
		lbl.Position = UDim2.new(0, 0, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = getFontSafe("Gotham")
		lbl.TextSize = 13
		lbl.TextColor3 = THEME.Text
		lbl.Text = tostring(text)
		setAlignLeft(lbl)
		lbl.Parent = row

		local track = Instance.new("Frame")
		track.Name = "Track"
		track.Size = UDim2.new(0, 40, 0, 20)
		track.Position = UDim2.new(1, -40, 0.5, -10)
		track.BackgroundColor3 = THEME.Field
		track.BorderSizePixel = 0
		track.Parent = row
		addCorner(track, 10)

		local knob = Instance.new("Frame")
		knob.Name = "Knob"
		knob.Size = UDim2.new(0, 16, 0, 16)
		knob.Position = UDim2.new(0, 2, 0.5, -8)
		knob.BackgroundColor3 = THEME.SubText
		knob.BorderSizePixel = 0
		knob.Parent = track
		addCorner(knob, 8)

		local hitBtn = Instance.new("TextButton")
		hitBtn.Name = "HitButton"
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.Parent = row

		local toggleObj = {
			Name = tostring(text),
			Value = (defaultVal == true),
			Track = track,
			Knob = knob,
			Callback = callback,
		}

		local function renderToggle(val, animate)
			local targetTrackBg = THEME.Field
			local targetKnobColor = THEME.SubText
			local targetPos = UDim2.new(0, 2, 0.5, -8)
			if val then
				targetTrackBg = THEME.Text
				targetKnobColor = THEME.Accent
				targetPos = UDim2.new(1, -18, 0.5, -8)
			end
			if animate then
				tweenProp(track, 0.15, "Quad", "Out", { BackgroundColor3 = targetTrackBg })
				tweenProp(knob, 0.15, "Quad", "Out", { Position = targetPos, BackgroundColor3 = targetKnobColor })
			else
				track.BackgroundColor3 = targetTrackBg
				knob.Position = targetPos
				knob.BackgroundColor3 = targetKnobColor
			end
		end

		function toggleObj:Set(newVal)
			local bVal = (newVal == true)
			toggleObj.Value = bVal
			renderToggle(bVal, true)
			if callback then
				callback(bVal)
			end
			saveConfig()
		end

		function toggleObj:Get()
			return toggleObj.Value
		end

		renderToggle(toggleObj.Value, false)
		trackConnection(hitBtn.MouseButton1Click:Connect(function()
			toggleObj:Set(not toggleObj.Value)
		end))

		if flag then
			UIState.ConfigControls[flag] = toggleObj
		end
		return toggleObj
	end

	function cardAPI:AddSlider(text, minVal, maxVal, defaultVal, callback, step, suffix, flag)
		local order = addElemMeta(42)

		local container = Instance.new("Frame")
		container.Name = "Slider_" .. tostring(flag or text)
		container.Size = UDim2.new(1, 0, 0, 42)
		container.BackgroundTransparency = 1
		container.Active = true
		container.LayoutOrder = order
		container.Parent = card

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(0.65, 0, 0, 18)
		lbl.Position = UDim2.new(0, 0, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = getFontSafe("Gotham")
		lbl.TextSize = 13
		lbl.TextColor3 = THEME.Text
		lbl.Text = tostring(text)
		setAlignLeft(lbl)
		lbl.Parent = container

		local valLbl = Instance.new("TextLabel")
		valLbl.Name = "ValueLabel"
		valLbl.Size = UDim2.new(0.35, 0, 0, 18)
		valLbl.Position = UDim2.new(0.65, 0, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Font = getFontSafe("Gotham")
		valLbl.TextSize = 12
		valLbl.TextColor3 = THEME.Accent
		setAlignRight(valLbl)
		valLbl.Parent = container

		local barBg = Instance.new("Frame")
		barBg.Name = "BarBg"
		barBg.Size = UDim2.new(1, 0, 0, 4)
		barBg.Position = UDim2.new(0, 0, 0, 30)
		barBg.BackgroundColor3 = THEME.Field
		barBg.BorderSizePixel = 0
		barBg.Parent = container
		addCorner(barBg, 2)

		local barFill = Instance.new("Frame")
		barFill.Name = "BarFill"
		barFill.Size = UDim2.new(0, 0, 1, 0)
		barFill.BackgroundColor3 = THEME.Accent
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		addCorner(barFill, 2)

		local knob = Instance.new("Frame")
		knob.Name = "SliderKnob"
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.BackgroundColor3 = THEME.Text
		knob.BorderSizePixel = 0
		knob.Parent = barBg
		addCorner(knob, 6)

		local hitBtn = Instance.new("TextButton")
		hitBtn.Name = "SliderHit"
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.Position = UDim2.new(0, 0, 0, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.Parent = container

		local s = (type(step) == "number" and step > 0) and step or 1
		local suf = suffix or ""

		local function clampStepInt(n)
			local num = tonumber(n) or minVal
			local snapped = minVal + math.floor((num - minVal) / s + 0.5) * s
			local rounded = math.floor(snapped + 0.5)
			return clampNum(rounded, minVal, maxVal)
		end

		local sliderObj = {
			Name = tostring(text),
			Value = clampStepInt(defaultVal),
			Step = s,
			BarBg = barBg,
			BarFill = barFill,
			Knob = knob,
			ValueLabel = valLbl,
			Callback = callback,
		}

		local function renderSlider(intVal)
			local span = maxVal - minVal
			local pct = 0
			if span > 0 then
				pct = (intVal - minVal) / span
			end
			barFill.Size = UDim2.new(pct, 0, 1, 0)
			knob.Position = UDim2.new(pct, 0, 0.5, 0)
			if suf ~= "" then
				valLbl.Text = tostring(intVal) .. " " .. suf
			else
				valLbl.Text = tostring(intVal)
			end
		end

		function sliderObj:Set(newVal)
			local intVal = clampStepInt(newVal)
			sliderObj.Value = intVal
			renderSlider(intVal)
			if callback then
				callback(intVal)
			end
			saveConfig()
		end

		function sliderObj:Get()
			return sliderObj.Value
		end

		local function updateFromX(posX)
			local absPos = barBg.AbsolutePosition
			local absSize = barBg.AbsoluteSize
			if absPos and absSize and absSize.X and absSize.X > 0 then
				local ratio = clampNum((posX - absPos.X) / absSize.X, 0, 1)
				local raw = minVal + (maxVal - minVal) * ratio
				sliderObj:Set(raw)
			end
		end

		renderSlider(sliderObj.Value)
		trackConnection(hitBtn.InputBegan:Connect(function(input)
			if not input then
				return
			end
			local uType = input.UserInputType
			local isPointer = true
			if Enum and Enum.UserInputType then
				isPointer = (uType == Enum.UserInputType.MouseButton1 or uType == Enum.UserInputType.Touch)
			end
			if isPointer then
				sharedCtx.setActiveSliderDrag({ updateFromX = updateFromX })
				if input.Position then
					updateFromX(input.Position.X)
				end
			end
		end))

		if flag then
			UIState.ConfigControls[flag] = sliderObj
		end
		return sliderObj
	end

	function cardAPI:AddDropdown(text, options, defaultVal, callback, flag)
		local optsList = options or {}
		local initialVal = defaultVal or optsList[1] or ""
		if type(initialVal) == "table" then
			initialVal = initialVal[1] or optsList[1] or ""
		end

		local order, meta = addElemMeta(52)

		local container = Instance.new("Frame")
		container.Name = "Dropdown_" .. tostring(flag or text)
		container.Size = UDim2.new(1, 0, 0, 52)
		container.BackgroundTransparency = 1
		container.ClipsDescendants = true
		container.LayoutOrder = order
		container.Parent = card

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, 0, 0, 18)
		lbl.Position = UDim2.new(0, 0, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = getFontSafe("Gotham")
		lbl.TextSize = 13
		lbl.TextColor3 = THEME.Text
		lbl.Text = tostring(text)
		setAlignLeft(lbl)
		lbl.Parent = container

		local headerBtn = Instance.new("TextButton")
		headerBtn.Name = "HeaderButton"
		headerBtn.Size = UDim2.new(1, 0, 0, 30)
		headerBtn.Position = UDim2.new(0, 0, 0, 22)
		headerBtn.BackgroundColor3 = THEME.Field
		headerBtn.BorderSizePixel = 0
		headerBtn.AutoButtonColor = false
		headerBtn.Text = ""
		headerBtn.Parent = container
		addCorner(headerBtn, 6)
		addStroke(headerBtn, 1, THEME.Stroke)

		local valLbl = Instance.new("TextLabel")
		valLbl.Name = "ValueLabel"
		valLbl.Size = UDim2.new(1, -28, 1, 0)
		valLbl.Position = UDim2.new(0, 10, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Font = getFontSafe("Gotham")
		valLbl.TextSize = 13
		valLbl.TextColor3 = THEME.Text
		valLbl.Text = tostring(initialVal)
		setAlignLeft(valLbl)
		valLbl.Parent = headerBtn

		local arrowLbl = Instance.new("TextLabel")
		arrowLbl.Name = "ArrowLabel"
		arrowLbl.Size = UDim2.new(0, 16, 1, 0)
		arrowLbl.Position = UDim2.new(1, -22, 0, 0)
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.Font = getFontSafe("GothamMedium")
		arrowLbl.TextSize = 12
		arrowLbl.TextColor3 = THEME.SubText
		arrowLbl.Text = "v"
		setAlignRight(arrowLbl)
		arrowLbl.Parent = headerBtn

		local openListH = (#optsList * 28) + 4
		local listFrame = Instance.new("Frame")
		listFrame.Name = "OptionsList"
		listFrame.Size = UDim2.new(1, 0, 0, openListH)
		listFrame.Position = UDim2.new(0, 0, 0, 56)
		listFrame.BackgroundColor3 = THEME.Field
		listFrame.BorderSizePixel = 0
		listFrame.Parent = container
		addCorner(listFrame, 6)
		addStroke(listFrame, 1, THEME.Stroke)
		addPadding(listFrame, 2, 2, 2, 2)

		local isOpen = false
		local optButtons = {}
		local optConns = {}
		local dropObj = {
			Name = tostring(text),
			Value = tostring(initialVal),
			Options = optsList,
			Container = container,
			HeaderButton = headerBtn,
			Callback = callback,
		}

		local function setOpen(openState)
			isOpen = openState
			local targetH = 52
			if isOpen then
				targetH = 56 + openListH
			end
			tweenProp(container, 0.18, "Quad", "Out", { Size = UDim2.new(1, 0, 0, targetH) })
			meta.height = targetH
			recalcCardHeight()
		end

		function dropObj:SetLabelOnly(textVal)
			local chosen = tostring(textVal or optsList[1] or "")
			dropObj.Value = chosen
			valLbl.Text = chosen
		end

		function dropObj:Set(newVal)
			local chosen = newVal
			if type(chosen) == "table" then
				chosen = chosen[1]
			end
			chosen = tostring(chosen or optsList[1] or "")
			dropObj.Value = chosen
			valLbl.Text = chosen
			if callback then
				callback(chosen)
			end
			saveConfig()
		end

		function dropObj:Get()
			return dropObj.Value
		end

		local function rebuildOptions(newOpts)
			for _, c in ipairs(optConns) do
				pcall(function()
					if c and c.Disconnect then
						c:Disconnect()
					end
				end)
			end
			optConns = {}
			for _, oldBtn in ipairs(optButtons) do
				pcall(function()
					oldBtn:Destroy()
				end)
			end
			optButtons = {}
			optsList = newOpts or {}
			dropObj.Options = optsList
			openListH = (#optsList * 28) + 4
			listFrame.Size = UDim2.new(1, 0, 0, openListH)

			for idx, opt in ipairs(optsList) do
				local optBtn = Instance.new("TextButton")
				optBtn.Name = "Option_" .. tostring(idx)
				optBtn.Size = UDim2.new(1, 0, 0, 28)
				optBtn.Position = UDim2.new(0, 0, 0, (idx - 1) * 28)
				optBtn.BackgroundColor3 = THEME.Field
				optBtn.BorderSizePixel = 0
				optBtn.AutoButtonColor = false
				optBtn.Font = getFontSafe("Gotham")
				optBtn.TextSize = 13
				optBtn.TextColor3 = THEME.Text
				optBtn.Text = "  " .. tostring(opt)
				setAlignLeft(optBtn)
				optBtn.Parent = listFrame
				addCorner(optBtn, 4)
				table.insert(optButtons, optBtn)

				if optBtn.MouseEnter then
					local cEnter = optBtn.MouseEnter:Connect(function()
						tweenProp(optBtn, 0.15, "Quad", "Out", { BackgroundColor3 = THEME.Hover })
					end)
					trackConnection(cEnter)
					table.insert(optConns, cEnter)
				end
				if optBtn.MouseLeave then
					local cLeave = optBtn.MouseLeave:Connect(function()
						tweenProp(optBtn, 0.15, "Quad", "Out", { BackgroundColor3 = THEME.Field })
					end)
					trackConnection(cLeave)
					table.insert(optConns, cLeave)
				end
				local cClick = optBtn.MouseButton1Click:Connect(function()
					dropObj:Set(opt)
					setOpen(false)
				end)
				trackConnection(cClick)
				table.insert(optConns, cClick)
			end

			if isOpen then
				local targetH = 56 + openListH
				container.Size = UDim2.new(1, 0, 0, targetH)
				meta.height = targetH
				recalcCardHeight()
			end
		end

		function dropObj:SetOptions(newOpts)
			rebuildOptions(newOpts)
		end

		rebuildOptions(optsList)

		trackConnection(headerBtn.MouseButton1Click:Connect(function()
			setOpen(not isOpen)
		end))

		if flag then
			UIState.ConfigControls[flag] = dropObj
		end
		return dropObj
	end

	function cardAPI:AddTextbox(text, placeholder, callback, flag)
		local order = addElemMeta(52)

		local container = Instance.new("Frame")
		container.Name = "Textbox_" .. tostring(flag or text)
		container.Size = UDim2.new(1, 0, 0, 52)
		container.BackgroundTransparency = 1
		container.LayoutOrder = order
		container.Parent = card

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, 0, 0, 18)
		lbl.Position = UDim2.new(0, 0, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = getFontSafe("Gotham")
		lbl.TextSize = 13
		lbl.TextColor3 = THEME.Text
		lbl.Text = tostring(text)
		setAlignLeft(lbl)
		lbl.Parent = container

		local box = Instance.new("TextBox")
		box.Name = "InputBox"
		box.Size = UDim2.new(1, 0, 0, 30)
		box.Position = UDim2.new(0, 0, 0, 22)
		box.BackgroundColor3 = THEME.Field
		box.BorderSizePixel = 0
		box.Font = getFontSafe("Gotham")
		box.TextSize = 13
		box.TextColor3 = THEME.Text
		box.PlaceholderColor3 = THEME.SubText
		box.PlaceholderText = tostring(placeholder or "")
		box.Text = ""
		box.ClearTextOnFocus = false
		setAlignLeft(box)
		box.Parent = container
		addCorner(box, 6)
		addStroke(box, 1, THEME.Stroke)
		addPadding(box, 0, 0, 10, 10)

		local boxObj = {
			Name = tostring(text),
			Value = "",
			InputBox = box,
			Callback = callback,
		}

		function boxObj:Set(txt)
			local strVal = tostring(txt or "")
			boxObj.Value = strVal
			box.Text = strVal
			if callback then
				callback(strVal)
			end
			saveConfig()
		end

		function boxObj:Get()
			return boxObj.Value
		end

		if box.FocusLost then
			trackConnection(box.FocusLost:Connect(function()
				boxObj:Set(box.Text)
			end))
		end

		if flag then
			UIState.ConfigControls[flag] = boxObj
		end
		return boxObj
	end

	function cardAPI:AddKeybind(text, defaultKey, onChanged, onPressed, flag)
		local order = addElemMeta(28)

		local container = Instance.new("Frame")
		container.Name = "Keybind_" .. tostring(flag or text)
		container.Size = UDim2.new(1, 0, 0, 28)
		container.BackgroundTransparency = 1
		container.LayoutOrder = order
		container.Parent = card

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, -112, 1, 0)
		lbl.Position = UDim2.new(0, 0, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = getFontSafe("Gotham")
		lbl.TextSize = 13
		lbl.TextColor3 = THEME.Text
		lbl.Text = tostring(text)
		setAlignLeft(lbl)
		lbl.Parent = container

		local keyBtn = Instance.new("TextButton")
		keyBtn.Name = "KeyButton"
		keyBtn.Size = UDim2.new(0, 104, 0, 24)
		keyBtn.AnchorPoint = Vector2.new(1, 0.5)
		keyBtn.Position = UDim2.new(1, 0, 0.5, 0)
		keyBtn.BackgroundColor3 = THEME.Field
		keyBtn.BorderSizePixel = 0
		keyBtn.AutoButtonColor = false
		keyBtn.Font = getFontSafe("GothamMedium")
		keyBtn.TextSize = 12
		keyBtn.TextColor3 = THEME.Accent
		keyBtn.Text = keyCodeToName(defaultKey)
		keyBtn.Parent = container
		addCorner(keyBtn, 5)
		addStroke(keyBtn, 1, THEME.Stroke)

		local kbEntry = {
			key = nameToKeyCode(defaultKey),
			onPressed = onPressed,
		}
		table.insert(sharedCtx.registeredKeybinds, kbEntry)

		local kbObj = {
			Name = tostring(text),
			Key = keyCodeToName(defaultKey),
			Button = keyBtn,
			Callback = onPressed,
		}

		function kbObj:Set(newKey)
			local kName = keyCodeToName(newKey)
			kbObj.Key = kName
			kbEntry.key = nameToKeyCode(kName)
			keyBtn.Text = kName
			if onChanged then
				onChanged(kName)
			end
			saveConfig()
		end

		function kbObj:Get()
			return kbObj.Key
		end

		trackConnection(keyBtn.MouseButton1Click:Connect(function()
			if UIState.CapturingKeybind then
				return
			end
			UIState.CapturingKeybind = true
			keyBtn.Text = "Press a key..."
			sharedCtx.setActiveCaptureHandler(function(input)
				local kc = input and input.KeyCode
				if not kc then
					return
				end
				local kName = keyCodeToName(kc)
				if kName == "Unknown" then
					return
				end
				UIState.CapturingKeybind = false
				sharedCtx.setActiveCaptureHandler(nil)
				if kName == "Escape" then
					keyBtn.Text = kbObj.Key
					return
				end
				kbObj:Set(kName)
			end)
		end))

		if flag then
			UIState.ConfigControls[flag] = kbObj
		end
		return kbObj
	end

	return cardAPI
end

local MenuUIv3 = {}

function MenuUIv3:CreateWindow(windowTitle, guiParent, notifAPI)
	local cam = Workspace and Workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
	local winWidth = clampNum(math.floor(vp.X - 40), 340, 680)
	local winHeight = clampNum(math.floor(vp.Y - 40), 260, 420)
	local isWide = (winWidth >= 560)
	local sidebarWidth = isWide and 180 or 120
	local numCols = isWide and 2 or 1

	local screen = Instance.new("ScreenGui")
	screen.Name = "BlackoutRevivalUI"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 50
	screen.Parent = guiParent
	UIState.ScreenGui = screen

	local mainWindow = Instance.new("Frame")
	mainWindow.Name = "MainWindow"
	mainWindow.Size = UDim2.new(0, winWidth, 0, winHeight)
	mainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
	mainWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
	mainWindow.BackgroundColor3 = THEME.Background
	mainWindow.BorderSizePixel = 0
	mainWindow.ClipsDescendants = true
	mainWindow.Visible = true
	mainWindow.Parent = screen
	addCorner(mainWindow, 12)
	addStroke(mainWindow, 1, THEME.Stroke)

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)
	sidebar.Position = UDim2.new(0, 0, 0, 0)
	sidebar.BackgroundColor3 = THEME.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ClipsDescendants = true
	sidebar.Parent = mainWindow

	local sidebarRightDivider = Instance.new("Frame")
	sidebarRightDivider.Name = "SidebarRightDivider"
	sidebarRightDivider.Size = UDim2.new(0, 1, 1, 0)
	sidebarRightDivider.Position = UDim2.new(1, -1, 0, 0)
	sidebarRightDivider.BackgroundColor3 = THEME.Stroke
	sidebarRightDivider.BorderSizePixel = 0
	sidebarRightDivider.Parent = sidebar

	local sidebarHeader = Instance.new("Frame")
	sidebarHeader.Name = "SidebarHeader"
	sidebarHeader.Size = UDim2.new(1, 0, 0, 52)
	sidebarHeader.Position = UDim2.new(0, 0, 0, 0)
	sidebarHeader.BackgroundTransparency = 1
	sidebarHeader.Active = true
	sidebarHeader.Parent = sidebar

	local logoFrame = Instance.new("Frame")
	logoFrame.Name = "SidebarLogo"
	logoFrame.Size = UDim2.new(0, 28, 0, 28)
	logoFrame.Position = UDim2.new(0, 14, 0.5, -14)
	logoFrame.BackgroundColor3 = THEME.Accent
	logoFrame.BorderSizePixel = 0
	logoFrame.Parent = sidebarHeader
	addCorner(logoFrame, 8)

	local logoLetter = Instance.new("TextLabel")
	logoLetter.Name = "LogoLetter"
	logoLetter.Size = UDim2.new(1, 0, 1, 0)
	logoLetter.BackgroundTransparency = 1
	logoLetter.Font = getFontSafe("GothamBold")
	logoLetter.TextSize = 15
	logoLetter.TextColor3 = THEME.Text
	logoLetter.Text = string.upper(string.sub(tostring(windowTitle or "M"), 1, 1))
	logoLetter.Parent = logoFrame

	local menuTitleLbl = Instance.new("TextLabel")
	menuTitleLbl.Name = "MenuTitleLabel"
	menuTitleLbl.Size = UDim2.new(1, -58, 1, 0)
	menuTitleLbl.Position = UDim2.new(0, 52, 0, 0)
	menuTitleLbl.BackgroundTransparency = 1
	menuTitleLbl.Font = getFontSafe("GothamBold")
	menuTitleLbl.TextSize = 15
	menuTitleLbl.TextColor3 = THEME.Text
	menuTitleLbl.Text = tostring(windowTitle or "Menu")
	if Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd then
		pcall(function()
			menuTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		end)
	end
	setAlignLeft(menuTitleLbl)
	menuTitleLbl.Parent = sidebarHeader

	local sidebarHeaderDiv = Instance.new("Frame")
	sidebarHeaderDiv.Name = "SidebarHeaderDivider"
	sidebarHeaderDiv.Size = UDim2.new(1, 0, 0, 1)
	sidebarHeaderDiv.Position = UDim2.new(0, 0, 1, -1)
	sidebarHeaderDiv.BackgroundColor3 = THEME.Stroke
	sidebarHeaderDiv.BorderSizePixel = 0
	sidebarHeaderDiv.Parent = sidebarHeader

	local navList = Instance.new("ScrollingFrame")
	navList.Name = "NavList"
	navList.Size = UDim2.new(1, 0, 1, -60)
	navList.Position = UDim2.new(0, 0, 0, 60)
	navList.BackgroundTransparency = 1
	navList.BorderSizePixel = 0
	navList.ScrollBarThickness = 0
	navList.CanvasSize = UDim2.new(0, 0, 0, 0)
	navList.Parent = sidebar
	addPadding(navList, 0, 10, 10, 10)

	local navLayout = Instance.new("UIListLayout")
	navLayout.Padding = UDim.new(0, 4)
	if Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder then
		navLayout.SortOrder = Enum.SortOrder.LayoutOrder
	end
	navLayout.Parent = navList

	local rightPanel = Instance.new("Frame")
	rightPanel.Name = "RightPanel"
	rightPanel.Size = UDim2.new(1, -sidebarWidth, 1, 0)
	rightPanel.Position = UDim2.new(0, sidebarWidth, 0, 0)
	rightPanel.BackgroundTransparency = 1
	rightPanel.BorderSizePixel = 0
	rightPanel.ClipsDescendants = true
	rightPanel.Parent = mainWindow

	local rightHeader = Instance.new("Frame")
	rightHeader.Name = "RightHeader"
	rightHeader.Size = UDim2.new(1, 0, 0, 52)
	rightHeader.Position = UDim2.new(0, 0, 0, 0)
	rightHeader.BackgroundTransparency = 1
	rightHeader.Active = true
	rightHeader.Parent = rightPanel

	local pageTitleLbl = Instance.new("TextLabel")
	pageTitleLbl.Name = "PageTitleLabel"
	pageTitleLbl.Size = UDim2.new(1, -94, 1, 0)
	pageTitleLbl.Position = UDim2.new(0, 18, 0, 0)
	pageTitleLbl.BackgroundTransparency = 1
	pageTitleLbl.Font = getFontSafe("GothamBold")
	pageTitleLbl.TextSize = 17
	pageTitleLbl.TextColor3 = THEME.Text
	pageTitleLbl.Text = ""
	setAlignLeft(pageTitleLbl)
	pageTitleLbl.Parent = rightHeader

	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Name = "MinimizeButton"
	minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
	minimizeBtn.AnchorPoint = Vector2.new(1, 0.5)
	minimizeBtn.Position = UDim2.new(1, -46, 0.5, 0)
	minimizeBtn.BackgroundColor3 = THEME.Hover
	minimizeBtn.BorderSizePixel = 0
	minimizeBtn.AutoButtonColor = false
	minimizeBtn.Font = getFontSafe("GothamBold")
	minimizeBtn.TextSize = 15
	minimizeBtn.TextColor3 = THEME.Text
	minimizeBtn.Text = "-"
	minimizeBtn.Parent = rightHeader
	addCorner(minimizeBtn, 7)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.new(0, 28, 0, 28)
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Position = UDim2.new(1, -12, 0.5, 0)
	closeBtn.BackgroundColor3 = THEME.Danger
	closeBtn.BorderSizePixel = 0
	closeBtn.AutoButtonColor = false
	closeBtn.Font = getFontSafe("GothamBold")
	closeBtn.TextSize = 13
	closeBtn.TextColor3 = THEME.Text
	closeBtn.Text = "X"
	closeBtn.Parent = rightHeader
	addCorner(closeBtn, 7)

	local rightHeaderDiv = Instance.new("Frame")
	rightHeaderDiv.Name = "RightHeaderDivider"
	rightHeaderDiv.Size = UDim2.new(1, 0, 0, 1)
	rightHeaderDiv.Position = UDim2.new(0, 0, 1, -1)
	rightHeaderDiv.BackgroundColor3 = THEME.Stroke
	rightHeaderDiv.BorderSizePixel = 0
	rightHeaderDiv.Parent = rightHeader

	local subTabBar = Instance.new("Frame")
	subTabBar.Name = "SubTabBar"
	subTabBar.Size = UDim2.new(1, 0, 0, 38)
	subTabBar.Position = UDim2.new(0, 0, 0, 52)
	subTabBar.BackgroundTransparency = 1
	subTabBar.ClipsDescendants = true
	subTabBar.Parent = rightPanel

	local subTabDiv = Instance.new("Frame")
	subTabDiv.Name = "SubTabDivider"
	subTabDiv.Size = UDim2.new(1, 0, 0, 1)
	subTabDiv.Position = UDim2.new(0, 0, 1, -1)
	subTabDiv.BackgroundColor3 = THEME.Stroke
	subTabDiv.BorderSizePixel = 0
	subTabDiv.Parent = subTabBar

	local contentContainer = Instance.new("Frame")
	contentContainer.Name = "ContentContainer"
	contentContainer.Size = UDim2.new(1, 0, 1, -90)
	contentContainer.Position = UDim2.new(0, 0, 0, 90)
	contentContainer.BackgroundTransparency = 1
	contentContainer.BorderSizePixel = 0
	contentContainer.ClipsDescendants = true
	contentContainer.Parent = rightPanel

	local isMinimized = false
	trackConnection(minimizeBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		if isMinimized then
			navList.Visible = false
			subTabBar.Visible = false
			contentContainer.Visible = false
			tweenProp(mainWindow, 0.2, "Quad", "Out", { Size = UDim2.new(0, winWidth, 0, 52) })
		else
			tweenProp(mainWindow, 0.2, "Quad", "Out", { Size = UDim2.new(0, winWidth, 0, winHeight) })
			navList.Visible = true
			subTabBar.Visible = true
			contentContainer.Visible = true
		end
	end))

	trackConnection(closeBtn.MouseButton1Click:Connect(function()
		fullCleanup()
	end))

	local activeTitleDrag = nil
	local activeSliderDrag = nil
	local registeredKeybinds = {}
	local activeCaptureHandler = nil

	local sharedCtx = {
		namedButtons = {},
		namedCards = {},
		registeredKeybinds = registeredKeybinds,
		setActiveSliderDrag = function(d)
			activeSliderDrag = d
		end,
		setActiveCaptureHandler = function(h)
			activeCaptureHandler = h
		end,
	}

	local function bindHeaderDrag(hdrFrame)
		trackConnection(hdrFrame.InputBegan:Connect(function(input)
			if not input then
				return
			end
			local uType = input.UserInputType
			local isPointer = true
			if Enum and Enum.UserInputType then
				isPointer = (uType == Enum.UserInputType.MouseButton1 or uType == Enum.UserInputType.Touch)
			end
			if isPointer then
				activeTitleDrag = {
					startInputPos = input.Position,
					startWinPos = mainWindow.Position,
				}
			end
		end))
	end
	bindHeaderDrag(sidebarHeader)
	bindHeaderDrag(rightHeader)

	if UserInputService then
		if UserInputService.InputChanged then
			trackConnection(UserInputService.InputChanged:Connect(function(input)
				if not Running or not input then
					return
				end
				local uType = input.UserInputType
				local isMove = true
				if Enum and Enum.UserInputType then
					isMove = (uType == Enum.UserInputType.MouseMovement or uType == Enum.UserInputType.Touch)
				end
				if not isMove then
					return
				end
				if activeTitleDrag and input.Position then
					local delta = input.Position - activeTitleDrag.startInputPos
					local sp = activeTitleDrag.startWinPos
					mainWindow.Position = UDim2.new(sp.X.Scale, sp.X.Offset + delta.X, sp.Y.Scale, sp.Y.Offset + delta.Y)
				end
				if activeSliderDrag and input.Position then
					activeSliderDrag.updateFromX(input.Position.X)
				end
			end))
		end
		if UserInputService.InputEnded then
			trackConnection(UserInputService.InputEnded:Connect(function(input)
				if not input then
					return
				end
				local uType = input.UserInputType
				if Enum and Enum.UserInputType then
					if uType == Enum.UserInputType.MouseButton1 or uType == Enum.UserInputType.Touch then
						activeTitleDrag = nil
						activeSliderDrag = nil
					end
				else
					activeTitleDrag = nil
					activeSliderDrag = nil
				end
			end))
		end
		if UserInputService.InputBegan then
			trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if not Running or not input then
					return
				end
				if UIState.CapturingKeybind and activeCaptureHandler then
					activeCaptureHandler(input)
					return
				end
				if gameProcessed then
					return
				end
				local kc = input.KeyCode
				if kc == nil then
					return
				end
				if kc == UIState.MenuToggleKey or keyCodeToName(kc) == keyCodeToName(UIState.MenuToggleKey) then
					UIState.MenuVisible = not UIState.MenuVisible
					mainWindow.Visible = UIState.MenuVisible
					return
				end
				for _, kb in ipairs(registeredKeybinds) do
					if kb.key == kc or keyCodeToName(kb.key) == keyCodeToName(kc) then
						if kb.onPressed then
							kb.onPressed()
						end
					end
				end
			end))
		end
	end

	local navOrder = 0
	local sectionNames = {}
	local pageEntries = {}
	local pageNames = {}
	local pageTabNames = {}
	local pageRefs = {}
	local activePageEntry = nil

	local function selectPage(targetPage)
		activePageEntry = targetPage
		pageTitleLbl.Text = targetPage.name
		for _, p in ipairs(pageEntries) do
			local isActive = (p == targetPage)
			p.isActive = isActive
			p.subTabRow.Visible = isActive
			if isActive then
				p.label.TextColor3 = THEME.Text
				p.dotOrIconColorTarget(THEME.Text)
				tweenProp(p.button, 0.15, "Quad", "Out", { BackgroundTransparency = 0, BackgroundColor3 = THEME.Hover })
			else
				p.label.TextColor3 = THEME.SubText
				p.dotOrIconColorTarget(THEME.SubText)
				tweenProp(p.button, 0.15, "Quad", "Out", { BackgroundTransparency = 1 })
			end
			for _, tabEntry in ipairs(p.tabs) do
				tabEntry.scrollFrame.Visible = isActive and (tabEntry == p.activeTab)
			end
		end
	end

	local windowAPI = {}

	function windowAPI:Notify(title, body, notifType, duration)
		if notifAPI and notifAPI.Kirim then
			return notifAPI.Kirim(title, body, notifType or "info", duration or 3)
		end
		return nil
	end

	function windowAPI:SetToggleKey(newKey)
		UIState.MenuToggleKey = nameToKeyCode(newKey)
	end

	function windowAPI:AddSection(sectionName)
		table.insert(sectionNames, tostring(sectionName))
		navOrder = navOrder + 1

		local secLbl = Instance.new("TextLabel")
		secLbl.Name = "Section_" .. tostring(sectionName)
		secLbl.Size = UDim2.new(1, 0, 0, 28)
		secLbl.BackgroundTransparency = 1
		secLbl.Font = getFontSafe("GothamBold")
		secLbl.TextSize = 11
		secLbl.TextColor3 = THEME.SubText
		secLbl.Text = string.upper(tostring(sectionName))
		secLbl.LayoutOrder = navOrder
		setAlignLeft(secLbl)
		secLbl.Parent = navList
		addPadding(secLbl, 0, 0, 8, 0)
		return secLbl
	end

	function windowAPI:AddPage(pageName, iconAsset)
		local pName = tostring(pageName)
		table.insert(pageNames, pName)
		pageTabNames[pName] = {}
		navOrder = navOrder + 1

		local pageBtn = Instance.new("TextButton")
		pageBtn.Name = "PageBtn_" .. pName
		pageBtn.Size = UDim2.new(1, 0, 0, 34)
		pageBtn.BackgroundColor3 = THEME.Hover
		pageBtn.BackgroundTransparency = 1
		pageBtn.BorderSizePixel = 0
		pageBtn.AutoButtonColor = false
		pageBtn.Text = ""
		pageBtn.LayoutOrder = navOrder
		pageBtn.Parent = navList
		addCorner(pageBtn, 8)

		local setIndicatorColor
		if type(iconAsset) == "string" and iconAsset ~= "" then
			local ico = Instance.new("ImageLabel")
			ico.Name = "PageIcon"
			ico.Size = UDim2.new(0, 18, 0, 18)
			ico.Position = UDim2.new(0, 10, 0.5, -9)
			ico.BackgroundTransparency = 1
			ico.Image = iconAsset
			ico.ImageColor3 = THEME.SubText
			ico.Parent = pageBtn
			setIndicatorColor = function(c)
				ico.ImageColor3 = c
			end
		else
			local dot = Instance.new("Frame")
			dot.Name = "PageDot"
			dot.Size = UDim2.new(0, 6, 0, 6)
			dot.Position = UDim2.new(0, 16, 0.5, -3)
			dot.BackgroundColor3 = THEME.SubText
			dot.BorderSizePixel = 0
			dot.Parent = pageBtn
			addCorner(dot, 3)
			setIndicatorColor = function(c)
				dot.BackgroundColor3 = c
			end
		end

		local pLbl = Instance.new("TextLabel")
		pLbl.Name = "PageLabel"
		pLbl.Size = UDim2.new(1, -44, 1, 0)
		pLbl.Position = UDim2.new(0, 38, 0, 0)
		pLbl.BackgroundTransparency = 1
		pLbl.Font = getFontSafe("GothamMedium")
		pLbl.TextSize = 13
		pLbl.TextColor3 = THEME.SubText
		pLbl.Text = pName
		if Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd then
			pcall(function()
				pLbl.TextTruncate = Enum.TextTruncate.AtEnd
			end)
		end
		setAlignLeft(pLbl)
		pLbl.Parent = pageBtn

		local subTabRow = Instance.new("Frame")
		subTabRow.Name = "SubTabRow_" .. pName
		subTabRow.Size = UDim2.new(1, 0, 1, -1)
		subTabRow.BackgroundTransparency = 1
		subTabRow.Visible = false
		subTabRow.Parent = subTabBar
		addPadding(subTabRow, 0, 0, 18, 14)

		local subTabLayout = Instance.new("UIListLayout")
		subTabLayout.Padding = UDim.new(0, 20)
		if Enum and Enum.FillDirection and Enum.FillDirection.Horizontal then
			subTabLayout.FillDirection = Enum.FillDirection.Horizontal
		end
		if Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder then
			subTabLayout.SortOrder = Enum.SortOrder.LayoutOrder
		end
		subTabLayout.Parent = subTabRow

		local pageEntry = {
			name = pName,
			button = pageBtn,
			label = pLbl,
			dotOrIconColorTarget = setIndicatorColor,
			subTabRow = subTabRow,
			tabs = {},
			activeTab = nil,
			isActive = false,
		}
		table.insert(pageEntries, pageEntry)

		if pageBtn.MouseEnter then
			trackConnection(pageBtn.MouseEnter:Connect(function()
				if not pageEntry.isActive then
					tweenProp(pageBtn, 0.15, "Quad", "Out", { BackgroundTransparency = 0.6, BackgroundColor3 = THEME.Hover })
				end
			end))
		end
		if pageBtn.MouseLeave then
			trackConnection(pageBtn.MouseLeave:Connect(function()
				if not pageEntry.isActive then
					tweenProp(pageBtn, 0.15, "Quad", "Out", { BackgroundTransparency = 1 })
				end
			end))
		end
		trackConnection(pageBtn.MouseButton1Click:Connect(function()
			selectPage(pageEntry)
		end))

		local function selectSubTab(targetTab)
			pageEntry.activeTab = targetTab
			for _, t in ipairs(pageEntry.tabs) do
				local isCur = (t == targetTab)
				t.underline.Visible = isCur
				t.label.TextColor3 = isCur and THEME.Text or THEME.SubText
				t.scrollFrame.Visible = (activePageEntry == pageEntry) and isCur
			end
		end

		local pageAPI = {}

		function pageAPI:Select()
			selectPage(pageEntry)
		end

		function pageAPI:AddTab(tabName)
			local tName = tostring(tabName)
			table.insert(pageTabNames[pName], tName)
			local tabOrder = #pageEntry.tabs + 1

			local approxW = math.max(40, (#tName * 7) + 8)
			local subTabBtn = Instance.new("TextButton")
			subTabBtn.Name = "SubTab_" .. tName
			subTabBtn.Size = UDim2.new(0, approxW, 1, 0)
			pcall(function()
				if Enum and Enum.AutomaticSize and Enum.AutomaticSize.X then
					subTabBtn.AutomaticSize = Enum.AutomaticSize.X
				end
			end)
			subTabBtn.BackgroundTransparency = 1
			subTabBtn.BorderSizePixel = 0
			subTabBtn.Text = ""
			subTabBtn.LayoutOrder = tabOrder
			subTabBtn.Parent = subTabRow

			local stLbl = Instance.new("TextLabel")
			stLbl.Name = "SubTabLabel"
			stLbl.Size = UDim2.new(1, 0, 1, -2)
			stLbl.BackgroundTransparency = 1
			stLbl.Font = getFontSafe("GothamMedium")
			stLbl.TextSize = 13
			stLbl.TextColor3 = THEME.SubText
			stLbl.Text = tName
			stLbl.Parent = subTabBtn

			local underline = Instance.new("Frame")
			underline.Name = "SubTabUnderline"
			underline.Size = UDim2.new(1, 0, 0, 2)
			underline.Position = UDim2.new(0, 0, 1, -2)
			underline.BackgroundColor3 = THEME.Accent
			underline.BorderSizePixel = 0
			underline.Visible = false
			underline.Parent = subTabBtn

			local tabScroll = Instance.new("ScrollingFrame")
			tabScroll.Name = "TabScroll_" .. pName .. "_" .. tName
			tabScroll.Size = UDim2.new(1, 0, 1, 0)
			tabScroll.Position = UDim2.new(0, 0, 0, 0)
			tabScroll.BackgroundTransparency = 1
			tabScroll.BorderSizePixel = 0
			tabScroll.ScrollBarThickness = 3
			tabScroll.ScrollBarImageColor3 = THEME.Stroke
			tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			tabScroll.Visible = false
			tabScroll.Parent = contentContainer
			addPadding(tabScroll, 14, 14, 18, 14)

			local col1 = Instance.new("Frame")
			col1.Name = "Column1"
			col1.BackgroundTransparency = 1
			col1.Position = UDim2.new(0, 0, 0, 0)
			if isWide then
				col1.Size = UDim2.new(0.5, -6, 0, 0)
			else
				col1.Size = UDim2.new(1, 0, 0, 0)
			end
			col1.Parent = tabScroll

			local col1Layout = Instance.new("UIListLayout")
			col1Layout.Padding = UDim.new(0, 12)
			if Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder then
				col1Layout.SortOrder = Enum.SortOrder.LayoutOrder
			end
			col1Layout.Parent = col1

			local col2 = nil
			if isWide then
				col2 = Instance.new("Frame")
				col2.Name = "Column2"
				col2.BackgroundTransparency = 1
				col2.Position = UDim2.new(0.5, 6, 0, 0)
				col2.Size = UDim2.new(0.5, -6, 0, 0)
				col2.Parent = tabScroll

				local col2Layout = Instance.new("UIListLayout")
				col2Layout.Padding = UDim.new(0, 12)
				if Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder then
					col2Layout.SortOrder = Enum.SortOrder.LayoutOrder
				end
				col2Layout.Parent = col2
			end

			local col1Cards = {}
			local col2Cards = {}

			local function syncTabCanvas()
				local h1 = 0
				for idx, c in ipairs(col1Cards) do
					h1 = h1 + c.height
					if idx > 1 then
						h1 = h1 + 12
					end
				end
				col1.Size = UDim2.new(col1.Size.X.Scale, col1.Size.X.Offset, 0, h1)

				local h2 = 0
				if col2 then
					for idx, c in ipairs(col2Cards) do
						h2 = h2 + c.height
						if idx > 1 then
							h2 = h2 + 12
						end
					end
					col2.Size = UDim2.new(col2.Size.X.Scale, col2.Size.X.Offset, 0, h2)
				end

				local maxH = math.max(h1, h2)
				tabScroll.CanvasSize = UDim2.new(0, 0, 0, maxH + 28)
			end

			local tabEntry = {
				name = tName,
				button = subTabBtn,
				label = stLbl,
				underline = underline,
				scrollFrame = tabScroll,
				col1 = col1,
				col2 = col2,
			}
			table.insert(pageEntry.tabs, tabEntry)

			trackConnection(subTabBtn.MouseButton1Click:Connect(function()
				selectSubTab(tabEntry)
			end))

			if #pageEntry.tabs == 1 then
				selectSubTab(tabEntry)
			end

			local tabAPI = {}

			function tabAPI:Select()
				selectSubTab(tabEntry)
			end

			function tabAPI:AddCard(cardTitle, colIdx)
				local useCol2 = (isWide and col2 ~= nil and colIdx == 2)
				local targetCol = useCol2 and col2 or col1
				local targetList = useCol2 and col2Cards or col1Cards

				local card = Instance.new("Frame")
				card.Name = "Card_" .. tostring(cardTitle)
				card.Size = UDim2.new(1, 0, 0, 46)
				card.BackgroundColor3 = THEME.Card
				card.BorderSizePixel = 0
				card.LayoutOrder = #targetList + 1
				card.Parent = targetCol
				addCorner(card, 10)
				addStroke(card, 1, THEME.Stroke)
				addPadding(card, 12, 12, 12, 12)

				local cardLayout = Instance.new("UIListLayout")
				cardLayout.Padding = UDim.new(0, 10)
				if Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder then
					cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
				end
				cardLayout.Parent = card

				local cTitle = Instance.new("TextLabel")
				cTitle.Name = "CardTitle"
				cTitle.Size = UDim2.new(1, 0, 0, 22)
				cTitle.BackgroundTransparency = 1
				cTitle.Font = getFontSafe("GothamBold")
				cTitle.TextSize = 14
				cTitle.TextColor3 = THEME.Text
				cTitle.Text = tostring(cardTitle)
				cTitle.LayoutOrder = 1
				setAlignLeft(cTitle)
				cTitle.Parent = card

				local cardMeta = {
					card = card,
					elems = {},
					height = 46,
					onResize = syncTabCanvas,
				}
				table.insert(targetList, cardMeta)
				syncTabCanvas()

				return createCardAPI(cardMeta, sharedCtx)
			end

			return tabAPI
		end

		if #pageEntries == 1 then
			selectPage(pageEntry)
		end

		pageRefs[pName] = {
			entry = pageEntry,
			api = pageAPI,
		}
		return pageAPI
	end

	windowAPI._testRefs = {
		screenGui = screen,
		fovGui = UIState.FovGui,
		fovCircle = AimSuite.Fov.Circle,
		fovStroke = AimSuite.Fov.Stroke,
		mainWindow = mainWindow,
		sidebar = sidebar,
		sidebarHeader = sidebarHeader,
		navList = navList,
		rightPanel = rightPanel,
		rightHeader = rightHeader,
		pageTitleLabel = pageTitleLbl,
		minimizeBtn = minimizeBtn,
		closeBtn = closeBtn,
		subTabBar = subTabBar,
		contentContainer = contentContainer,
		controls = UIState.ConfigControls,
		buttons = sharedCtx.namedButtons,
		cards = sharedCtx.namedCards,
		sections = sectionNames,
		pages = pageNames,
		tabs = pageTabNames,
		pageRefs = pageRefs,
		layout = {
			winWidth = winWidth,
			winHeight = winHeight,
			isWide = isWide,
			sidebarWidth = sidebarWidth,
			numCols = numCols,
		},
		theme = THEME,
	}

	return windowAPI
end

-- Initialize UI & Populate Sections / Pages / Sub-Tabs / Cards
local GuiParent = getGuiParent()
do
	local fovGui = Instance.new("ScreenGui")
	fovGui.Name = "BlackoutRevivalFovUI"
	fovGui.ResetOnSpawn = false
	fovGui.IgnoreGuiInset = true
	pcall(function()
		fovGui.DisplayOrder = 999
	end)
	if Enum and Enum.ZIndexBehavior and Enum.ZIndexBehavior.Sibling then
		fovGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end
	if GuiParent then
		fovGui.Parent = GuiParent
	end

	local fovCircle = Instance.new("Frame")
	fovCircle.Name = "FovCircle"
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.BackgroundColor3 = THEME.Accent
	fovCircle.BackgroundTransparency = 0.8
	fovCircle.BorderSizePixel = 0
	fovCircle.Size = UDim2.new(0, 300, 0, 300)
	fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
	fovCircle.Parent = fovGui
	addCorner(fovCircle, 9999)

	local fovStroke = Instance.new("UIStroke")
	fovStroke.Name = "FovStroke"
	fovStroke.Color = THEME.Accent
	fovStroke.Thickness = 2
	fovStroke.Parent = fovCircle

	UIState.FovGui = fovGui
	AimSuite.Fov.Gui = fovGui
	AimSuite.Fov.Circle = fovCircle
	AimSuite.Fov.Stroke = fovStroke
end

local NotifAPI = createNotifManager(GuiParent)
UIState.Notifikasi = NotifAPI
local Window = MenuUIv3:CreateWindow("Blackout Revival", GuiParent, NotifAPI)
Window._testRefs.fovGui = UIState.FovGui
Window._testRefs.fovCircle = AimSuite.Fov.Circle
Window._testRefs.fovStroke = AimSuite.Fov.Stroke
UIState.WindowAPI = Window
Window:SetToggleKey("RightShift")

-- Section 1: MAIN
Window:AddSection("MAIN")

-- Page 1: Combat
local CombatPage = Window:AddPage("Combat")

local CombatOverviewTab = CombatPage:AddTab("Overview")
local StatusCard = CombatOverviewTab:AddCard("Live Status", 1)
StatusParagraph = StatusCard:AddLabel(
	"Status: Standby\nKill Aura Hits: 0 | Instant Lockpicks: 0 | Loot Taken: 0\nActive ESP: 0 / 25",
	"Status & Stats"
)
StatusCard:AddButton("Reset Counter", function()
	Stats.KillAuraHits = 0
	Stats.MinigamesWon = 0
	Stats.LootTaken = 0
	LastStatusRender = ""
	updateStatusUI()
end)

local KillAuraCard = CombatOverviewTab:AddCard("Kill Aura", 2)
KillAuraToggle = KillAuraCard:AddToggle("Kill Aura", false, function(Value)
	KillAuraEnabled = Value
	if not Value then
		updateStatusUI("Standby")
	end
end, "KillAuraToggle")
KillAuraCard:AddDropdown(
	"Kill Aura Mode",
	{ "Auto (Melee Remote + Gun Click)", "Melee Remote Only", "Camera Click Only" },
	"Auto (Melee Remote + Gun Click)",
	function(opt)
		KillAuraMode = opt
	end,
	"KillAuraModeDropdown"
)
KillAuraCard:AddToggle("Multi-Target Melee Aura", true, function(Value)
	KillAuraMultiTarget = Value
end, "KillAuraMultiTargetToggle")
KillAuraCard:AddSlider("Kill Aura Range", 5, 100, 25, function(Value)
	KillAuraRange = Value
end, 1, "studs", "KillAuraRangeSlider")
KillAuraCard:AddSlider("Kill Aura Delay", 50, 1500, 150, function(Value)
	KillAuraDelay = Value / 1000
end, 50, "ms", "KillAuraDelaySlider")

local CombatAimTab = CombatPage:AddTab("Aim & Weapon")
local CombatFeaturesCard = CombatAimTab:AddCard("Combat Features", 1)
CombatFeaturesCard:AddToggle("Aim Enabled", false, function(Value)
	AutoAimEnabled = Value
	if Value then
		AimSuite.enableSilentAimHook()
	else
		AimSuite.Silent.LockedTargetPart = nil
		AimSuite.Silent.LockedTargetModel = nil
		AimSuite.Silent.LockedTargetInFov = false
	end
end, "AutoAimToggle")
CombatFeaturesCard:AddDropdown(
	"Aim Modes",
	{ "Silent Aim", "Aimbot (Hold RMB)", "Aimbot (Always)" },
	"Silent Aim",
	function(opt)
		AutoAimMode = opt
	end,
	"AutoAimModeDropdown"
)
CombatFeaturesCard:AddToggle("Visible Check", false, function(Value)
	WallCheckEnabled = Value
end, "WallCheckToggle")
CombatFeaturesCard:AddToggle("Include AI", true, function(Value)
	AimSuite.Silent.IncludeAI = Value
end, "IncludeAIToggle")
CombatFeaturesCard:AddToggle("Respect BlockAimAssist Tag", true, function(Value)
	RespectBlockAimTag = Value
end, "RespectBlockAimTagToggle")

local QuickSettingsCard = CombatAimTab:AddCard("Quick Settings", 2)
QuickSettingsCard:AddDropdown(
	"Targeted Bones",
	{ "Head", "HumanoidRootPart", "Torso", "Random" },
	"Head",
	function(opt)
		AimTargetPart = opt
	end,
	"AimPartDropdown"
)
QuickSettingsCard:AddDropdown("Target Priority", { "Nearest", "Lowest HP" }, "Nearest", function(opt)
	TargetPriority = opt
end, "TargetPriorityDropdown")
QuickSettingsCard:AddToggle("Always Hit", false, function(Value)
	AimSuite.Silent.AlwaysHit = Value
end, "AlwaysHitToggle")
QuickSettingsCard:AddSlider("Aimbot Smoothing", 1, 20, 3, function(Value)
	AimSmoothness = Value
end, 1, "", "AimSmoothnessSlider")
QuickSettingsCard:AddSlider("Max Targeting Distance", 50, 1000, 200, function(Value)
	AimSuite.Silent.MaxDistance = Value
end, 25, "studs", "MaxTargetDistanceSlider")
QuickSettingsCard:AddSlider("Hit Chance", 0, 100, 100, function(Value)
	AimSuite.Silent.HitChance = Value
end, 5, "%", "HitChanceSlider")
QuickSettingsCard:AddToggle("Straight Bullet (No Recoil/Spread)", false, function(Value)
	StraightBulletEnabled = Value
	if Value then
		applyStraightBulletAll()
	else
		restoreAllWeaponStats()
		LastCameraPitch = nil
	end
end, "StraightBulletToggle")
QuickSettingsCard:AddTextbox("Zombie Folder / Tag Override", "e.g. NPCs, Nightbound", function(Text)
	ZombieFolderOverride = Text or ""
end, "ZombieFolderInput")

local CombatFovTab = CombatPage:AddTab("FOV & Whitelist")
local FovCard = CombatFovTab:AddCard("FOV", 1)
FovCard:AddToggle("FOV Enabled", true, function(Value)
	AimSuite.Fov.Enabled = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, "FovEnabledToggle")
FovCard:AddToggle("FOV Outline", true, function(Value)
	AimSuite.Fov.Outline = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, "FovOutlineToggle")
FovCard:AddToggle("FOV Auto Adjust", false, function(Value)
	AimSuite.Fov.AutoAdjust = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, "FovAutoAdjustToggle")
FovCard:AddToggle("FOV Lock Center", false, function(Value)
	AimSuite.Fov.LockCenter = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, "FovLockCenterToggle")
FovCard:AddToggle("FOV Filled", true, function(Value)
	AimSuite.Fov.Filled = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, "FovFilledToggle")
FovCard:AddToggle("FOV Effects", true, function(Value)
	AimSuite.Fov.Effects = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, "FovEffectsToggle")
FovCard:AddDropdown(
	"FOV Color",
	{ "Ocean Blue", "Purple", "Red", "Green", "Yellow", "White", "Cyan" },
	"Ocean Blue",
	function(opt)
		AimSuite.Fov.ColorName = opt
		AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
	end,
	"FovColorDropdown"
)
FovCard:AddSlider("FOV Transparency", 0, 100, 20, function(Value)
	AimSuite.Fov.Transparency = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, 5, "%", "FovTransparencySlider")
FovCard:AddSlider("FOV Thickness", 1, 6, 2, function(Value)
	AimSuite.Fov.Thickness = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, 1, "px", "FovThicknessSlider")
FovCard:AddSlider("FOV Size", 40, 600, 150, function(Value)
	AimFov = Value
	AimSuite.Fov.Size = Value
	AimSuite.updateFovOverlay(AimSuite.Silent.LockedTargetInFov)
end, 5, "px", "AimFovSlider")

local WhitelisterCard = CombatFovTab:AddCard("Whitelister", 2)
AimSuite.Whitelist.Dropdown = WhitelisterCard:AddDropdown(
	"Players",
	AimSuite.getWhitelistPlayersList(),
	"None",
	function(opt)
		if opt ~= "None" and opt ~= "" then
			AimSuite.toggleWhitelistByName(opt)
			AimSuite.refreshWhitelistUI()
		end
	end,
	"WhitelistPlayersDropdown"
)
AimSuite.Whitelist.StatusLabel = WhitelisterCard:AddLabel("Whitelisted: None", "Whitelisted Players")
WhitelisterCard:AddButton("Clear Whitelist", function()
	AimSuite.Whitelist.Entries = {}
	if AimSuite.Whitelist.Dropdown and AimSuite.Whitelist.Dropdown.SetLabelOnly then
		AimSuite.Whitelist.Dropdown:SetLabelOnly("None")
	end
	AimSuite.refreshWhitelistUI()
end)
WhitelisterCard:AddToggle("Enable Whitelist", true, function(Value)
	AimSuite.Whitelist.Enabled = Value
	AimSuite.refreshWhitelistUI()
end, "WhitelistEnabledToggle")
WhitelisterCard:AddToggle("Auto Whitelist Friends", false, function(Value)
	AimSuite.Whitelist.AutoFriends = Value
	AimSuite.refreshWhitelistUI()
end, "AutoWhitelistFriendsToggle")
AimSuite.refreshWhitelistUI()
AimSuite.updateFovOverlay(false)

-- Page 2: Loot
local LootPage = Window:AddPage("Loot")

local LootingTab = LootPage:AddTab("Looting")
local LootingCard = LootingTab:AddCard("Looting", 1)
LootingCard:AddToggle("Instant Interactions", false, function(Value)
	PromptEnabled = Value
	if Value then
		applyInstantPrompts()
	else
		restoreAllPrompts()
	end
end, "InstantInteractionsToggle")
LootingCard:AddToggle("Instant Lockpick", false, function(Value)
	InstantLockpickEnabled = Value
	if Value then
		enableInstantLockpick()
	else
		restoreInstantLockpick()
	end
end, "InstantLockpickToggle")
LootingCard:AddToggle("Auto Take Loot", false, function(Value)
	AutoTakeLootEnabled = Value
	if Value then
		ensureLootObjectRemoteBound()
		if CurrentLootTable and CurrentLootTable.Parent then
			takeAllFromLootTable(CurrentLootTable)
		end
	end
end, "AutoTakeLootToggle")

-- Section 2: UTILITY
Window:AddSection("UTILITY")

-- Page 3: Player
local PlayerPage = Window:AddPage("Player")

local MovementTab = PlayerPage:AddTab("Movement")
local FlightSpeedCard = MovementTab:AddCard("Flight & Speed", 1)
FlyToggle = FlightSpeedCard:AddToggle("Fly", false, function(Value)
	FlyEnabled = Value
	if Value then
		local _, hum, rootPart = getCharacterParts()
		if hum and rootPart then
			ensureFlyMovers(hum, rootPart)
		end
	else
		disableFly()
	end
end, "FlyToggle")
FlightSpeedCard:AddSlider("Fly Speed", 16, 200, 60, function(Value)
	FlySpeed = Value
end, 1, "stud/s", "FlySpeedSlider")
FlightSpeedCard:AddToggle("Noclip", false, function(Value)
	NoclipEnabled = Value
	if Value then
		stepNoclip()
	else
		restoreNoclip()
	end
end, "NoclipToggle")
FlightSpeedCard:AddSlider("WalkSpeed", 16, 200, 16, function(Value)
	WalkSpeedValue = Value
	local _, hum = getCharacterParts()
	if hum then
		applyWalkSpeed(hum)
	end
end, 1, "", "WalkSpeedSlider")

local SessionQoLCard = MovementTab:AddCard("Session QoL", 2)
SessionQoLCard:AddToggle("Anti-AFK", true, function(Value)
	AntiAfkEnabled = Value
end, "AntiAfkToggle")
SessionQoLCard:AddToggle("Infinite Stamina", false, function(Value)
	InfiniteStaminaEnabled = Value
	if Value then
		applyInfiniteStamina()
	end
end, "InfiniteStaminaToggle")

local VisualsTab = PlayerPage:AddTab("Visuals & FPS")
local EspCard = VisualsTab:AddCard("ESP (Max 25)", 1)
EspCard:AddToggle("ESP Master (Max 25)", false, function(Value)
	EspEnabled = Value
	if Value then
		local _, _, rootPart = getCharacterParts()
		refreshHighlights(rootPart)
	else
		clearHighlights()
	end
	updateStatusUI()
end, "EspMasterToggle")
EspCard:AddToggle("ESP: Zombies & Bosses", true, function(Value)
	EspZombies = Value
end, "EspZombieToggle")
EspCard:AddToggle("ESP: Loot & MedBoxes", true, function(Value)
	EspLoot = Value
end, "EspLootToggle")
EspCard:AddToggle("ESP: Stations & Objectives", false, function(Value)
	EspObjectives = Value
end, "EspObjectiveToggle")

local FpsCard = VisualsTab:AddCard("Performance / FPS", 2)
FpsCard:AddToggle("FPS Booster (Safe)", false, function(Value)
	FpsBoostEnabled = Value
	if Value then
		enableFpsBooster()
	else
		restoreFpsBooster()
	end
end, "FpsBoostToggle")
FpsCard:AddToggle("FPS Boost: Hide Snow & Foliage", false, function(Value)
	FpsHideClutterEnabled = Value
	if Value then
		enableClutterHider()
	else
		restoreClutterHider()
	end
end, "FpsHideClutterToggle")

-- Page 4: Settings
local SettingsPage = Window:AddPage("Settings")

local ControlsTab = SettingsPage:AddTab("Controls")
local KeybindsCard = ControlsTab:AddCard("Keybinds", 1)
KeybindsCard:AddKeybind("Menu Toggle Key", "RightShift", function(newKey)
	Window:SetToggleKey(newKey)
end, nil, "MenuToggleKeybind")
KeybindsCard:AddKeybind("Toggle Kill Aura", "F", nil, function()
	if KillAuraToggle and KillAuraToggle.Set then
		KillAuraToggle:Set(not KillAuraEnabled)
	else
		KillAuraEnabled = not KillAuraEnabled
	end
end, "KillAuraKeybind")

local HotkeysCard = ControlsTab:AddCard("Hotkeys", 2)
HotkeysCard:AddKeybind("Global Pause / Resume", "G", nil, function()
	AutoFarmPaused = not AutoFarmPaused
	if AutoFarmPaused then
		updateStatusUI("Paused")
		Window:Notify("Blackout Revival", "Automation paused.", "peringatan", 3)
	else
		updateStatusUI("Standby")
		Window:Notify("Blackout Revival", "Automation resumed.", "sukses", 3)
	end
end, "PauseKeybind")
HotkeysCard:AddKeybind("Toggle Fly", "X", nil, function()
	if FlyToggle and FlyToggle.Set then
		FlyToggle:Set(not FlyEnabled)
	else
		FlyEnabled = not FlyEnabled
	end
end, "FlyKeybind")

local DebugTab = SettingsPage:AddTab("Debug")
local InspectorCard = DebugTab:AddCard("Inspector & Scanner", 1)
InspectorCard:AddButton("Debug Prompt Scanner", function()
	local summary = runDebugPromptScanner()
	Window:Notify("Prompt Scanner", summary, "info", 4)
end)
InspectorCard:AddButton("Inspect GunCache & LootFrame", function()
	local summary = runGunCacheLootInspector()
	Window:Notify("Inspector", summary, "info", 4)
end)
LastScanParagraph = InspectorCard:AddLabel("No scan executed yet.", "Last Scan Result")

local LifecycleCard = DebugTab:AddCard("Lifecycle", 2)
LifecycleCard:AddButton("Delete GUI (Full Cleanup)", function()
	fullCleanup()
end)

if _G and _G.__BR_TEST_CAPTURE then
	_G.__BR_TEST_UI = {
		screenGui = Window._testRefs.screenGui,
		fovGui = Window._testRefs.fovGui,
		fovCircle = Window._testRefs.fovCircle,
		fovStroke = Window._testRefs.fovStroke,
		notifGui = UIState.NotifGui,
		window = Window,
		notif = UIState.Notifikasi,
		mainWindow = Window._testRefs.mainWindow,
		sidebar = Window._testRefs.sidebar,
		sidebarHeader = Window._testRefs.sidebarHeader,
		navList = Window._testRefs.navList,
		rightPanel = Window._testRefs.rightPanel,
		rightHeader = Window._testRefs.rightHeader,
		pageTitleLabel = Window._testRefs.pageTitleLabel,
		minimizeBtn = Window._testRefs.minimizeBtn,
		closeBtn = Window._testRefs.closeBtn,
		subTabBar = Window._testRefs.subTabBar,
		contentContainer = Window._testRefs.contentContainer,
		controls = Window._testRefs.controls,
		buttons = Window._testRefs.buttons,
		cards = Window._testRefs.cards,
		sections = Window._testRefs.sections,
		pages = Window._testRefs.pages,
		tabs = Window._testRefs.tabs,
		pageRefs = Window._testRefs.pageRefs,
		layout = Window._testRefs.layout,
		theme = Window._testRefs.theme,
	}
end

updateStatusUI("Standby")
loadConfig()
Window:Notify("Blackout Revival", "MenuUI v3 loaded. Press RightShift to toggle.", "info", 3)
end

initMenuUIv3()
