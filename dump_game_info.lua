-- Read-only Roblox DataModel structure dump script (Luau + Lua 5.4 compatible)
-- Exports game, player, zombie, weapon, prompt, drop, tag, remote, and script layout.

-- ============================================================================
-- 1. Services & Configurable Caps
-- ============================================================================
local function getServiceSafe(name)
	local ok, svc = pcall(function()
		return game:GetService(name)
	end)
	if ok then
		return svc
	end
	return nil
end

local Players = getServiceSafe("Players")
local Workspace = getServiceSafe("Workspace")
local ReplicatedStorage = getServiceSafe("ReplicatedStorage")
local CollectionService = getServiceSafe("CollectionService")
local ProximityPromptService = getServiceSafe("ProximityPromptService")
local StarterPack = getServiceSafe("StarterPack")
local StarterGui = getServiceSafe("StarterGui")
local StarterPlayer = getServiceSafe("StarterPlayer")

local MAX_WORKSPACE_DEPTH = 3
local MAX_WORKSPACE_LINES = 180
local MAX_ZOMBIE_GROUPS = 25
local MAX_ZOMBIE_DETAIL_SAMPLES = 12
local MAX_PROMPTS = 150
local MAX_TOUCH_DROPS = 80
local MAX_REMOTES = 250
local MAX_SCRIPTS = 200
local MAX_TAGS = 120
local MAX_LOOT_FOLDERS = 30
local PRINT_CHUNK_SIZE = 1200

local LOOT_FOLDER_KEYWORDS = {
	"loot", "crate", "chest", "box", "drop", "supply", "item", "ammo",
	"med", "heal", "shop", "vendor", "pickup", "container", "bag",
	"locker", "stash", "weapon", "gun", "zombie", "enem", "mob", "npc", "wave",
}

local VALUE_CLASSES = {
	NumberValue = true,
	IntValue = true,
	BoolValue = true,
	StringValue = true,
	Vector3Value = true,
	ObjectValue = true,
	Color3Value = true,
	CFrameValue = true,
}

local REMOTE_CLASSES = {
	RemoteEvent = true,
	RemoteFunction = true,
	UnreliableRemoteEvent = true,
	BindableEvent = true,
	BindableFunction = true,
}

-- ============================================================================
-- 2. Safe Utility Helpers
-- ============================================================================
local function safeCall(fn, ...)
	local ok, res = pcall(fn, ...)
	return ok, res
end

local function safeProp(inst, propName)
	if not inst then
		return nil
	end
	local ok, val = pcall(function()
		return inst[propName]
	end)
	if ok then
		return val
	end
	return nil
end

local function safeIsA(inst, className)
	if not inst then
		return false
	end
	local ok, res = pcall(function()
		return inst:IsA(className)
	end)
	if ok then
		return res == true
	end
	return false
end

local function safeFindFirstChild(inst, childName, recursive)
	if not inst then
		return nil
	end
	local ok, res = pcall(function()
		return inst:FindFirstChild(childName, recursive)
	end)
	if ok then
		return res
	end
	return nil
end

local function safeFindFirstChildOfClass(inst, className)
	if not inst then
		return nil
	end
	local ok, res = pcall(function()
		return inst:FindFirstChildOfClass(className)
	end)
	if ok then
		return res
	end
	return nil
end

local function safeGetChildren(inst)
	if not inst then
		return {}
	end
	local ok, children = pcall(function()
		return inst:GetChildren()
	end)
	if ok and type(children) == "table" then
		return children
	end
	return {}
end

local function safeGetDescendants(inst)
	if not inst then
		return {}
	end
	local ok, desc = pcall(function()
		return inst:GetDescendants()
	end)
	if ok and type(desc) == "table" then
		return desc
	end
	return {}
end

local function safeGetPath(inst)
	if not inst then
		return "nil"
	end
	local ok, fullName = pcall(function()
		return inst:GetFullName()
	end)
	if ok and type(fullName) == "string" and fullName ~= "" then
		return fullName
	end
	local nameVal = safeProp(inst, "Name")
	if nameVal ~= nil then
		return tostring(nameVal)
	end
	return tostring(inst)
end

local function safeGetAttributes(inst)
	local list = {}
	if not inst then
		return list
	end
	local ok, attrs = pcall(function()
		if inst.GetAttributes then
			return inst:GetAttributes()
		end
		return nil
	end)
	if ok and type(attrs) == "table" then
		for k, v in pairs(attrs) do
			table.insert(list, { k = tostring(k), v = v })
		end
		table.sort(list, function(a, b)
			return a.k < b.k
		end)
	end
	return list
end

local function safeGetTags(inst)
	local tags = {}
	if not inst or not CollectionService then
		return tags
	end
	local ok, res = pcall(function()
		if CollectionService.GetTags then
			return CollectionService:GetTags(inst)
		end
		return nil
	end)
	if ok and type(res) == "table" then
		for _, tag in ipairs(res) do
			table.insert(tags, tostring(tag))
		end
		table.sort(tags)
	end
	return tags
end

local function round2(n)
	if type(n) ~= "number" then
		return tostring(n)
	end
	return string.format("%.2f", n)
end

local function formatValue(v, depth)
	local currentDepth = depth or 0
	local vType = type(v)
	if v == nil then
		return "nil"
	elseif vType == "string" then
		if #v > 80 then
			return string.format("%q", string.sub(v, 1, 77) .. "...")
		end
		return string.format("%q", v)
	elseif vType == "number" then
		if math.floor(v) == v then
			return tostring(v)
		end
		return round2(v)
	elseif vType == "boolean" then
		return tostring(v)
	elseif vType == "table" then
		local x = rawget(v, "X")
		local y = rawget(v, "Y")
		local z = rawget(v, "Z")
		local pos = rawget(v, "Position")
		local r = rawget(v, "R")
		local g = rawget(v, "G")
		local b = rawget(v, "B")
		local cls = rawget(v, "ClassName")
		local nm = rawget(v, "Name")
		if cls and nm then
			return tostring(cls) .. "(" .. tostring(nm) .. ")"
		elseif pos and type(pos) == "table" and pos.X ~= nil then
			return string.format("CFrame(%s, %s, %s)", round2(pos.X), round2(pos.Y), round2(pos.Z))
		elseif x ~= nil and y ~= nil and z ~= nil then
			return string.format("(%s, %s, %s)", round2(x), round2(y), round2(z))
		elseif r ~= nil and g ~= nil and b ~= nil then
			return string.format("Color3(%s, %s, %s)", round2(r), round2(g), round2(b))
		end
		if currentDepth >= 1 then
			return "{...}"
		end
		local parts = {}
		local count = 0
		for k, val in pairs(v) do
			count = count + 1
			if count > 6 then
				table.insert(parts, "...")
				break
			end
			table.insert(parts, tostring(k) .. "=" .. formatValue(val, currentDepth + 1))
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	else
		local okType, rbxType = pcall(function()
			if typeof then
				return typeof(v)
			end
			return type(v)
		end)
		if okType then
			if rbxType == "Vector3" then
				return string.format("(%s, %s, %s)", round2(v.X), round2(v.Y), round2(v.Z))
			elseif rbxType == "CFrame" then
				local p = v.Position
				return string.format("CFrame(%s, %s, %s)", round2(p.X), round2(p.Y), round2(p.Z))
			elseif rbxType == "Color3" then
				return string.format("Color3(%s, %s, %s)", round2(v.R), round2(v.G), round2(v.B))
			elseif rbxType == "Instance" then
				return tostring(safeProp(v, "ClassName") or "Instance") .. "(" .. tostring(safeProp(v, "Name") or "?") .. ")"
			elseif rbxType == "EnumItem" then
				return tostring(v)
			end
		end
		return tostring(v)
	end
end

local function formatAttrsInline(attrs)
	if not attrs or #attrs == 0 then
		return "none"
	end
	local parts = {}
	for _, entry in ipairs(attrs) do
		table.insert(parts, entry.k .. "=" .. formatValue(entry.v, 0))
	end
	return table.concat(parts, ", ")
end

local function getPositionOf(inst)
	if not inst then
		return nil
	end
	if safeIsA(inst, "Attachment") then
		local wp = safeProp(inst, "WorldPosition")
		if wp then
			return wp
		end
		local wc = safeProp(inst, "WorldCFrame")
		if wc then
			return safeProp(wc, "Position")
		end
	elseif safeIsA(inst, "BasePart") then
		local pos = safeProp(inst, "Position")
		if pos then
			return pos
		end
		local cf = safeProp(inst, "CFrame")
		if cf then
			return safeProp(cf, "Position")
		end
	elseif safeIsA(inst, "Model") then
		local primary = safeProp(inst, "PrimaryPart")
		if primary then
			local pPos = getPositionOf(primary)
			if pPos then
				return pPos
			end
		end
		local hrp = safeFindFirstChild(inst, "HumanoidRootPart")
		if hrp then
			local hPos = getPositionOf(hrp)
			if hPos then
				return hPos
			end
		end
		local okPivot, pivot = pcall(function()
			if inst.GetPivot then
				return inst:GetPivot()
			end
			return nil
		end)
		if okPivot and pivot then
			local pivPos = safeProp(pivot, "Position")
			if pivPos then
				return pivPos
			end
		end
		for _, ch in ipairs(safeGetChildren(inst)) do
			if safeIsA(ch, "BasePart") then
				local chPos = getPositionOf(ch)
				if chPos then
					return chPos
				end
			end
		end
	elseif safeIsA(inst, "ProximityPrompt") then
		local parent = safeProp(inst, "Parent")
		if parent then
			return getPositionOf(parent)
		end
	else
		local parent = safeProp(inst, "Parent")
		if parent then
			return getPositionOf(parent)
		end
	end
	return nil
end

local function computeDistance(posA, posB)
	if not posA or not posB then
		return nil
	end
	local ok, dist = pcall(function()
		return (posA - posB).Magnitude
	end)
	if ok and type(dist) == "number" then
		return dist
	end
	return nil
end

local function getDistFromPlayer(hrpPos, inst)
	local pos = getPositionOf(inst)
	local dist = computeDistance(hrpPos, pos)
	if dist ~= nil then
		return string.format("%.1f", dist), dist
	end
	return "N/A", math.huge
end

local function isInsidePlayerCharacter(inst, playersSvc)
	if not inst or not playersSvc then
		return false
	end
	local curr = inst
	while curr do
		if safeIsA(curr, "Model") then
			local ok, plr = pcall(function()
				if playersSvc.GetPlayerFromCharacter then
					return playersSvc:GetPlayerFromCharacter(curr)
				end
				return nil
			end)
			if ok and plr ~= nil then
				return true
			end
		end
		curr = safeProp(curr, "Parent")
	end
	return false
end

local function findAncestorModel(inst)
	if not inst then
		return nil
	end
	local ok, model = pcall(function()
		if inst.FindFirstAncestorWhichIsA then
			return inst:FindFirstAncestorWhichIsA("Model")
		end
		return nil
	end)
	if ok and model then
		return model
	end
	local curr = safeProp(inst, "Parent")
	while curr do
		if safeIsA(curr, "Model") then
			return curr
		end
		curr = safeProp(curr, "Parent")
	end
	return nil
end

local function isValueBase(inst)
	local cls = safeProp(inst, "ClassName")
	if cls and VALUE_CLASSES[cls] then
		return true
	end
	return safeIsA(inst, "ValueBase")
end

local function isRemoteOrBindable(inst)
	local cls = safeProp(inst, "ClassName")
	if cls and REMOTE_CLASSES[cls] then
		return true
	end
	return false
end

local function matchesKeywordList(text, keywords)
	if type(text) ~= "string" then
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

local function getRelativePath(root, inst)
	local parts = {}
	local curr = inst
	while curr and curr ~= root do
		table.insert(parts, 1, tostring(safeProp(curr, "Name") or "?"))
		curr = safeProp(curr, "Parent")
	end
	return table.concat(parts, ".")
end

-- ============================================================================
-- 3. Single-Pass Workspace Scan & Tag Collector
-- ============================================================================
local lines = {}
local function addLine(s)
	table.insert(lines, s or "")
end

local discoveredTags = {}
local function recordInstanceTags(inst)
	local tags = safeGetTags(inst)
	for _, t in ipairs(tags) do
		discoveredTags[t] = true
	end
	return tags
end

local localPlayer = Players and safeProp(Players, "LocalPlayer") or nil
local localChar = localPlayer and safeProp(localPlayer, "Character") or nil
local localHumanoid = localChar and safeFindFirstChildOfClass(localChar, "Humanoid") or nil
local localHrp = localChar and safeFindFirstChild(localChar, "HumanoidRootPart") or nil
local hrpPos = localHrp and getPositionOf(localHrp) or nil

local workspaceDesc = safeGetDescendants(Workspace)
local allHumanoids = {}
local allPrompts = {}
local allTouchTransmitters = {}
local candidateLootFolders = {}
local seenLootFolder = {}

for _, desc in ipairs(workspaceDesc) do
	recordInstanceTags(desc)
	if safeIsA(desc, "Humanoid") then
		table.insert(allHumanoids, desc)
	elseif safeIsA(desc, "ProximityPrompt") then
		table.insert(allPrompts, desc)
	elseif safeIsA(desc, "TouchTransmitter") then
		table.insert(allTouchTransmitters, desc)
	end

	if (safeIsA(desc, "Folder") or safeIsA(desc, "Model")) and not seenLootFolder[desc] then
		local name = safeProp(desc, "Name")
		if matchesKeywordList(name, LOOT_FOLDER_KEYWORDS) and not isInsidePlayerCharacter(desc, Players) then
			seenLootFolder[desc] = true
			table.insert(candidateLootFolders, desc)
		end
	end
end

-- ============================================================================
-- 4. Report Sections
-- ============================================================================
local placeId = safeProp(game, "PlaceId") or 0
local gameId = safeProp(game, "GameId") or 0

addLine("========================================================================")
addLine("ROBLOX GAME DATA MODEL STRUCTURE DUMP")
addLine("========================================================================")

-- Section 1: GAME & PLAYER STATE
addLine("")
addLine("## 1. GAME & PLAYER STATE")
addLine("PlaceId: " .. tostring(placeId) .. " | GameId: " .. tostring(gameId))
addLine("LocalPlayer: " .. tostring(localPlayer and safeProp(localPlayer, "Name") or "nil"))
addLine("ProximityPromptService.Enabled: " .. tostring(ProximityPromptService and safeProp(ProximityPromptService, "Enabled")))

local currentCam = Workspace and safeProp(Workspace, "CurrentCamera") or nil
if currentCam then
	addLine("CurrentCamera: CameraType=" .. formatValue(safeProp(currentCam, "CameraType"))
		.. " | FieldOfView=" .. formatValue(safeProp(currentCam, "FieldOfView")))
else
	addLine("CurrentCamera: nil")
end

addLine("Workspace Attributes: " .. formatAttrsInline(safeGetAttributes(Workspace)))
addLine("LocalPlayer Attributes: " .. formatAttrsInline(safeGetAttributes(localPlayer)))
addLine("Character Attributes: " .. formatAttrsInline(safeGetAttributes(localChar)))

if localHumanoid then
	local hp = safeProp(localHumanoid, "Health")
	local maxHp = safeProp(localHumanoid, "MaxHealth")
	local ws = safeProp(localHumanoid, "WalkSpeed")
	local jp = safeProp(localHumanoid, "JumpPower")
	local jh = safeProp(localHumanoid, "JumpHeight")
	local sit = safeProp(localHumanoid, "Sit")
	local ps = safeProp(localHumanoid, "PlatformStand")
	addLine(string.format(
		"Humanoid: Health=%s/%s | WalkSpeed=%s | JumpPower=%s | JumpHeight=%s | Sit=%s | PlatformStand=%s",
		formatValue(hp), formatValue(maxHp), formatValue(ws),
		formatValue(jp), formatValue(jh), formatValue(sit), formatValue(ps)
	))
else
	addLine("Humanoid: nil")
end
addLine("HumanoidRootPart Position: " .. formatValue(hrpPos))

if localPlayer then
	local playerValueFolders = {}
	for _, ch in ipairs(safeGetChildren(localPlayer)) do
		if safeIsA(ch, "Folder") or safeIsA(ch, "Configuration") then
			local vals = {}
			for _, sub in ipairs(safeGetDescendants(ch)) do
				if isValueBase(sub) then
					table.insert(vals, getRelativePath(ch, sub) .. " = " .. formatValue(safeProp(sub, "Value")))
				end
			end
			if #vals > 0 then
				table.sort(vals)
				table.insert(playerValueFolders, tostring(safeProp(ch, "Name")) .. ": " .. table.concat(vals, ", "))
			end
		elseif isValueBase(ch) then
			table.insert(playerValueFolders, tostring(safeProp(ch, "Name")) .. " = " .. formatValue(safeProp(ch, "Value")))
		end
	end
	if #playerValueFolders > 0 then
		addLine("LocalPlayer Value Folders:")
		for _, line in ipairs(playerValueFolders) do
			addLine("  - " .. line)
		end
	else
		addLine("LocalPlayer Value Folders: none")
	end
end

-- Section 2: COLLECTION_SERVICE TAGS
addLine("")
addLine("## 2. COLLECTION_SERVICE TAGS")
if CollectionService then
	local okAllTags, allTagsList = pcall(function()
		if CollectionService.GetAllTags then
			return CollectionService:GetAllTags()
		end
		return nil
	end)
	if okAllTags and type(allTagsList) == "table" then
		for _, t in ipairs(allTagsList) do
			discoveredTags[tostring(t)] = true
		end
	end
end

local sortedTags = {}
for t, _ in pairs(discoveredTags) do
	table.insert(sortedTags, t)
end
table.sort(sortedTags)

if #sortedTags == 0 then
	addLine("No CollectionService tags discovered.")
else
	local tagCount = 0
	for _, tag in ipairs(sortedTags) do
		tagCount = tagCount + 1
		if tagCount > MAX_TAGS then
			addLine(string.format("... truncated (%d more tags)", #sortedTags - MAX_TAGS))
			break
		end
		local okTagged, taggedInsts = pcall(function()
			if CollectionService and CollectionService.GetTagged then
				return CollectionService:GetTagged(tag)
			end
			return {}
		end)
		local list = (okTagged and type(taggedInsts) == "table") and taggedInsts or {}
		local samples = {}
		local sampleLimit = math.min(#list, 3)
		for i = 1, sampleLimit do
			table.insert(samples, safeGetPath(list[i]))
		end
		addLine(string.format("[%s] count=%d | samples: %s", tag, #list, table.concat(samples, " ; ")))
	end
end

-- Section 3: WORKSPACE TOP-LEVEL STRUCTURE
addLine("")
addLine("## 3. WORKSPACE TOP-LEVEL STRUCTURE")
local wsLineCount = 0
local wsTruncated = false

local function dumpWorkspaceTree(node, depth, indent)
	if wsTruncated then
		return
	end
	local children = safeGetChildren(node)
	table.sort(children, function(a, b)
		return tostring(safeProp(a, "Name") or "") < tostring(safeProp(b, "Name") or "")
	end)
	for _, ch in ipairs(children) do
		if wsLineCount >= MAX_WORKSPACE_LINES then
			wsTruncated = true
			return
		end
		local isContainer = safeIsA(ch, "Folder") or safeIsA(ch, "Model")
		if isContainer then
			local subChildren = safeGetChildren(ch)
			local countParts = 0
			local countModels = 0
			local countPrompts = 0
			local countHums = 0
			for _, sub in ipairs(subChildren) do
				if safeIsA(sub, "BasePart") then
					countParts = countParts + 1
				elseif safeIsA(sub, "Model") then
					countModels = countModels + 1
				elseif safeIsA(sub, "ProximityPrompt") then
					countPrompts = countPrompts + 1
				elseif safeIsA(sub, "Humanoid") then
					countHums = countHums + 1
				end
			end
			local attrs = safeGetAttributes(ch)
			local tags = recordInstanceTags(ch)
			local extra = ""
			if #tags > 0 then
				extra = extra .. " | tags=[" .. table.concat(tags, ",") .. "]"
			end
			if #attrs > 0 then
				extra = extra .. " | attrs={" .. formatAttrsInline(attrs) .. "}"
			end
			wsLineCount = wsLineCount + 1
			addLine(string.format(
				"%s[%s] %s (children=%d: models=%d, parts=%d, hums=%d, prompts=%d)%s",
				indent,
				tostring(safeProp(ch, "ClassName")),
				tostring(safeProp(ch, "Name")),
				#subChildren, countModels, countParts, countHums, countPrompts,
				extra
			))
			if depth < MAX_WORKSPACE_DEPTH then
				dumpWorkspaceTree(ch, depth + 1, indent .. "  ")
			end
		end
	end
end

if Workspace then
	dumpWorkspaceTree(Workspace, 1, "")
	if wsTruncated then
		addLine("... Workspace tree truncated at " .. tostring(MAX_WORKSPACE_LINES) .. " lines")
	end
end

-- Section 4: ZOMBIE / NON-PLAYER HUMANOID MODELS
addLine("")
addLine("## 4. ZOMBIE / NON-PLAYER HUMANOID MODELS")
local zombieGroups = {}
local zombieSampleByKey = {}
local nonPlayerCount = 0

for _, hum in ipairs(allHumanoids) do
	local model = safeProp(hum, "Parent")
	if model and safeIsA(model, "Model") and not isInsidePlayerCharacter(model, Players) then
		nonPlayerCount = nonPlayerCount + 1
		local parentObj = safeProp(model, "Parent")
		local parentPath = parentObj and safeGetPath(parentObj) or "nil"
		local modelName = tostring(safeProp(model, "Name") or "Unknown")
		local groupKey = parentPath .. "::" .. modelName
		if not zombieGroups[groupKey] then
			zombieGroups[groupKey] = {
				key = groupKey,
				parentPath = parentPath,
				modelName = modelName,
				count = 0,
			}
			zombieSampleByKey[groupKey] = {
				model = model,
				hum = hum,
			}
		end
		zombieGroups[groupKey].count = zombieGroups[groupKey].count + 1
	end
end

local sortedGroups = {}
for _, g in pairs(zombieGroups) do
	table.insert(sortedGroups, g)
end
table.sort(sortedGroups, function(a, b)
	if a.count ~= b.count then
		return a.count > b.count
	end
	return a.key < b.key
end)

addLine("Total non-player Humanoid models: " .. tostring(nonPlayerCount) .. " | Distinct groups: " .. tostring(#sortedGroups))
for i, g in ipairs(sortedGroups) do
	if i > MAX_ZOMBIE_GROUPS then
		addLine(string.format("... truncated (%d more groups)", #sortedGroups - MAX_ZOMBIE_GROUPS))
		break
	end
	addLine(string.format("  Group: %s/%s | count=%d", g.parentPath, g.modelName, g.count))
end

addLine("Detailed Samples:")
local sampleShown = 0
for _, g in ipairs(sortedGroups) do
	if sampleShown >= MAX_ZOMBIE_DETAIL_SAMPLES then
		addLine(string.format("... truncated (%d more distinct samples)", #sortedGroups - MAX_ZOMBIE_DETAIL_SAMPLES))
		break
	end
	sampleShown = sampleShown + 1
	local sample = zombieSampleByKey[g.key]
	local model = sample.model
	local hum = sample.hum
	local distStr = getDistFromPlayer(hrpPos, model)
	local mTags = recordInstanceTags(model)
	local hTags = recordInstanceTags(hum)
	local mAttrs = safeGetAttributes(model)
	local hAttrs = safeGetAttributes(hum)

	local keyParts = {}
	for _, partName in ipairs({ "Head", "HumanoidRootPart", "Torso", "UpperTorso", "LowerTorso" }) do
		if safeFindFirstChild(model, partName) then
			table.insert(keyParts, partName)
		end
	end

	local nestedPrompts = {}
	local nestedValues = {}
	for _, sub in ipairs(safeGetDescendants(model)) do
		if safeIsA(sub, "ProximityPrompt") then
			table.insert(nestedPrompts, tostring(safeProp(sub, "Name")) .. "(" .. tostring(safeProp(sub, "ActionText")) .. ")")
		elseif isValueBase(sub) then
			table.insert(nestedValues, getRelativePath(model, sub) .. "=" .. formatValue(safeProp(sub, "Value")))
		end
	end

	addLine(string.format(
		"  [%d] Path=%s | HP=%s/%s | WalkSpeed=%s | Dist=%s",
		sampleShown,
		safeGetPath(model),
		formatValue(safeProp(hum, "Health")),
		formatValue(safeProp(hum, "MaxHealth")),
		formatValue(safeProp(hum, "WalkSpeed")),
		distStr
	))
	addLine("      Tags=" .. (#mTags > 0 and table.concat(mTags, ",") or "none")
		.. " | HumTags=" .. (#hTags > 0 and table.concat(hTags, ",") or "none"))
	addLine("      ModelAttrs={" .. formatAttrsInline(mAttrs) .. "} | HumAttrs={" .. formatAttrsInline(hAttrs) .. "}")
	addLine("      Parts=[" .. table.concat(keyParts, ", ") .. "]"
		.. (#nestedPrompts > 0 and (" | Prompts=[" .. table.concat(nestedPrompts, ", ") .. "]") or "")
		.. (#nestedValues > 0 and (" | Values=[" .. table.concat(nestedValues, ", ") .. "]") or ""))
end

-- Section 5: EQUIPPED & BACKPACK TOOLS (WEAPON CONFIGS)
addLine("")
addLine("## 5. EQUIPPED & BACKPACK TOOLS (WEAPON CONFIGS)")
local toolEntries = {}

local function collectToolsFrom(container, sourceLabel)
	if not container then
		return
	end
	for _, ch in ipairs(safeGetChildren(container)) do
		if safeIsA(ch, "Tool") then
			table.insert(toolEntries, { tool = ch, source = sourceLabel })
		end
	end
end

collectToolsFrom(localChar, "EQUIPPED")
if localPlayer then
	collectToolsFrom(safeFindFirstChild(localPlayer, "Backpack"), "BACKPACK")
end
collectToolsFrom(StarterPack, "STARTERPACK")

if #toolEntries == 0 then
	addLine("No Tools found in Character, Backpack, or StarterPack.")
else
	for _, entry in ipairs(toolEntries) do
		local tool = entry.tool
		local tTags = recordInstanceTags(tool)
		local tAttrs = safeGetAttributes(tool)
		local hasHandle = safeFindFirstChild(tool, "Handle") ~= nil
		local hasTouch = false
		local toolValues = {}
		local toolRemotesAndScripts = {}

		for _, sub in ipairs(safeGetDescendants(tool)) do
			if safeIsA(sub, "TouchTransmitter") then
				hasTouch = true
			elseif isValueBase(sub) then
				table.insert(toolValues, getRelativePath(tool, sub) .. " = " .. formatValue(safeProp(sub, "Value")))
			elseif isRemoteOrBindable(sub) or safeIsA(sub, "ModuleScript") or safeIsA(sub, "LocalScript") then
				table.insert(toolRemotesAndScripts, tostring(safeProp(sub, "ClassName")) .. ":" .. getRelativePath(tool, sub))
			end
		end

		table.sort(toolValues)
		table.sort(toolRemotesAndScripts)

		addLine(string.format("[%s] %s | Path=%s | Handle=%s | TouchTransmitter=%s",
			entry.source,
			tostring(safeProp(tool, "Name")),
			safeGetPath(tool),
			tostring(hasHandle),
			tostring(hasTouch)
		))
		addLine("  Tags: " .. (#tTags > 0 and table.concat(tTags, ",") or "none"))
		if #tAttrs > 0 then
			local attrParts = {}
			for _, a in ipairs(tAttrs) do
				table.insert(attrParts, a.k .. " = " .. formatValue(a.v) .. " (" .. type(a.v) .. ")")
			end
			addLine("  Attributes: " .. table.concat(attrParts, " | "))
		else
			addLine("  Attributes: none")
		end
		addLine("  ValueBases: " .. (#toolValues > 0 and table.concat(toolValues, " | ") or "none"))
		addLine("  Remotes/Scripts: " .. (#toolRemotesAndScripts > 0 and table.concat(toolRemotesAndScripts, " | ") or "none"))
	end
end

-- Section 6: PROXIMITY PROMPTS
addLine("")
addLine("## 6. PROXIMITY PROMPTS")
local promptRecords = {}
for _, prompt in ipairs(allPrompts) do
	local distStr, distNum = getDistFromPlayer(hrpPos, prompt)
	table.insert(promptRecords, {
		prompt = prompt,
		distStr = distStr,
		distNum = distNum,
	})
end
table.sort(promptRecords, function(a, b)
	if a.distNum ~= b.distNum then
		return a.distNum < b.distNum
	end
	return safeGetPath(a.prompt) < safeGetPath(b.prompt)
end)

addLine("Total ProximityPrompts in Workspace: " .. tostring(#promptRecords))
for i, rec in ipairs(promptRecords) do
	if i > MAX_PROMPTS then
		addLine(string.format("... truncated (%d more ProximityPrompts)", #promptRecords - MAX_PROMPTS))
		break
	end
	local p = rec.prompt
	local parentObj = safeProp(p, "Parent")
	local hasWorkPos = false
	if parentObj then
		if safeFindFirstChild(parentObj, "WorkPosition") then
			hasWorkPos = true
		else
			local grandParent = safeProp(parentObj, "Parent")
			if grandParent and safeFindFirstChild(grandParent, "WorkPosition") then
				hasWorkPos = true
			end
		end
	end
	local pTags = recordInstanceTags(p)
	local pAttrs = safeGetAttributes(p)
	local playerTag = isInsidePlayerCharacter(p, Players) and "[PLAYER_CHAR] " or ""

	addLine(string.format(
		"  %sEnabled=%s | Hold=%s | MaxDist=%s | Dist=%s | Action=%q | Object=%q | Name=%s | WorkPosition=%s | Tags=[%s] | Attrs={%s} | Path=%s",
		playerTag,
		tostring(safeProp(p, "Enabled")),
		formatValue(safeProp(p, "HoldDuration")),
		formatValue(safeProp(p, "MaxActivationDistance")),
		rec.distStr,
		tostring(safeProp(p, "ActionText") or ""),
		tostring(safeProp(p, "ObjectText") or ""),
		tostring(safeProp(p, "Name") or ""),
		tostring(hasWorkPos),
		table.concat(pTags, ","),
		formatAttrsInline(pAttrs),
		safeGetPath(p)
	))
end

-- Section 7: TOUCH TRANSMITTER DROPS / PICKUPS
addLine("")
addLine("## 7. TOUCH TRANSMITTER DROPS / PICKUPS")
local dropRecords = {}
for _, tt in ipairs(allTouchTransmitters) do
	if not isInsidePlayerCharacter(tt, Players) then
		local ancestorTool = nil
		local curr = safeProp(tt, "Parent")
		while curr do
			if safeIsA(curr, "Tool") then
				ancestorTool = curr
				break
			end
			curr = safeProp(curr, "Parent")
		end
		local skipEquippedTool = false
		if ancestorTool and localChar and safeProp(ancestorTool, "Parent") == localChar then
			skipEquippedTool = true
		end
		if not skipEquippedTool then
			local parentPart = safeProp(tt, "Parent")
			local targetInst = parentPart or tt
			local distStr, distNum = getDistFromPlayer(hrpPos, targetInst)
			table.insert(dropRecords, {
				tt = tt,
				parentPart = parentPart,
				distStr = distStr,
				distNum = distNum,
			})
		end
	end
end

table.sort(dropRecords, function(a, b)
	if a.distNum ~= b.distNum then
		return a.distNum < b.distNum
	end
	return safeGetPath(a.tt) < safeGetPath(b.tt)
end)

addLine("Total TouchTransmitter drops (outside player char): " .. tostring(#dropRecords))
for i, rec in ipairs(dropRecords) do
	if i > MAX_TOUCH_DROPS then
		addLine(string.format("... truncated (%d more TouchTransmitters)", #dropRecords - MAX_TOUCH_DROPS))
		break
	end
	local targetInst = rec.parentPart or rec.tt
	local model = findAncestorModel(targetInst)
	local modelName = model and tostring(safeProp(model, "Name")) or "none"
	local tags = recordInstanceTags(targetInst)
	local attrs = safeGetAttributes(targetInst)
	addLine(string.format(
		"  Part=%s | Model=%s | Dist=%s | Tags=[%s] | Attrs={%s}",
		safeGetPath(targetInst),
		modelName,
		rec.distStr,
		table.concat(tags, ","),
		formatAttrsInline(attrs)
	))
end

-- Section 8: CANDIDATE LOOT / CONTAINER FOLDERS
addLine("")
addLine("## 8. CANDIDATE LOOT / CONTAINER FOLDERS")
table.sort(candidateLootFolders, function(a, b)
	return safeGetPath(a) < safeGetPath(b)
end)

addLine("Candidate folders/models matched: " .. tostring(#candidateLootFolders))
for i, folder in ipairs(candidateLootFolders) do
	if i > MAX_LOOT_FOLDERS then
		addLine(string.format("... truncated (%d more candidate folders)", #candidateLootFolders - MAX_LOOT_FOLDERS))
		break
	end
	local ch = safeGetChildren(folder)
	local sampleNames = {}
	local sampleLimit = math.min(#ch, 5)
	for j = 1, sampleLimit do
		table.insert(sampleNames, tostring(safeProp(ch[j], "Name")))
	end
	local tags = recordInstanceTags(folder)
	local attrs = safeGetAttributes(folder)
	addLine(string.format(
		"  [%s] %s | children=%d | Tags=[%s] | Attrs={%s} | samples=[%s]",
		tostring(safeProp(folder, "ClassName")),
		safeGetPath(folder),
		#ch,
		table.concat(tags, ","),
		formatAttrsInline(attrs),
		table.concat(sampleNames, ", ")
	))
end

-- Section 9: REMOTES
addLine("")
addLine("## 9. REMOTES (ReplicatedStorage, Workspace, LocalPlayer, StarterPack)")
local remoteLines = {}
local remoteSeen = {}
local remoteRoots = { ReplicatedStorage, Workspace, localPlayer, StarterPack }

for _, root in ipairs(remoteRoots) do
	if root then
		for _, desc in ipairs(safeGetDescendants(root)) do
			if not remoteSeen[desc] and isRemoteOrBindable(desc) then
				remoteSeen[desc] = true
				local cls = tostring(safeProp(desc, "ClassName"))
				table.insert(remoteLines, "[" .. cls .. "] " .. safeGetPath(desc))
			end
		end
	end
end
table.sort(remoteLines)

addLine("Total Remotes/Bindables found: " .. tostring(#remoteLines))
for i, line in ipairs(remoteLines) do
	if i > MAX_REMOTES then
		addLine(string.format("... truncated (%d more Remotes)", #remoteLines - MAX_REMOTES))
		break
	end
	addLine("  " .. line)
end

-- Section 10: MODULE & CLIENT SCRIPT PATHS (NAMES ONLY)
addLine("")
addLine("## 10. MODULE & CLIENT SCRIPT PATHS (NAMES ONLY)")
local scriptLines = {}
local scriptSeen = {}
local scriptRoots = {
	ReplicatedStorage,
	StarterPlayer,
	localPlayer and safeFindFirstChild(localPlayer, "PlayerScripts") or nil,
	localPlayer and safeFindFirstChild(localPlayer, "PlayerGui") or nil,
}

for _, root in ipairs(scriptRoots) do
	if root then
		for _, desc in ipairs(safeGetDescendants(root)) do
			if not scriptSeen[desc] and (safeIsA(desc, "ModuleScript") or safeIsA(desc, "LocalScript")) then
				scriptSeen[desc] = true
				local cls = tostring(safeProp(desc, "ClassName"))
				table.insert(scriptLines, "[" .. cls .. "] " .. safeGetPath(desc))
			end
		end
	end
end
table.sort(scriptLines)

addLine("Total ModuleScripts/LocalScripts found: " .. tostring(#scriptLines))
for i, line in ipairs(scriptLines) do
	if i > MAX_SCRIPTS then
		addLine(string.format("... truncated (%d more Scripts)", #scriptLines - MAX_SCRIPTS))
		break
	end
	addLine("  " .. line)
end

-- Section 11: PLAYER GUI TOP-LEVEL
addLine("")
addLine("## 11. PLAYER GUI TOP-LEVEL")
local playerGui = localPlayer and safeFindFirstChild(localPlayer, "PlayerGui") or nil
if playerGui then
	local guiChildren = safeGetChildren(playerGui)
	table.sort(guiChildren, function(a, b)
		return tostring(safeProp(a, "Name") or "") < tostring(safeProp(b, "Name") or "")
	end)
	local guiCount = 0
	for _, ch in ipairs(guiChildren) do
		if safeIsA(ch, "ScreenGui") then
			guiCount = guiCount + 1
			addLine(string.format("  ScreenGui: %s | Enabled=%s",
				tostring(safeProp(ch, "Name")),
				tostring(safeProp(ch, "Enabled"))
			))
		end
	end
	if guiCount == 0 then
		addLine("No ScreenGui found under PlayerGui.")
	end
else
	addLine("PlayerGui: nil")
end

addLine("")
addLine("========================================================================")
addLine("END OF DUMP")
addLine("========================================================================")

-- ============================================================================
-- 5. Export & Notification
-- ============================================================================
local report = table.concat(lines, "\n")
local fileName = "game_dump_" .. tostring(placeId) .. ".txt"

local wroteFile = false
if type(writefile) == "function" then
	local okWrite = pcall(function()
		writefile(fileName, report)
	end)
	if okWrite then
		wroteFile = true
	end
end

local copiedClipboard = false
local clipboardFn = nil
if type(setclipboard) == "function" then
	clipboardFn = setclipboard
elseif type(toclipboard) == "function" then
	clipboardFn = toclipboard
end

if clipboardFn then
	local okClip = pcall(function()
		clipboardFn(report)
	end)
	if okClip then
		copiedClipboard = true
	end
end

local summaryLine = string.format(
	"Dump complete | Zombies=%d | Tools=%d | Prompts=%d | Drops=%d | Remotes=%d | Scripts=%d | File=%s | Clipboard=%s",
	nonPlayerCount,
	#toolEntries,
	#promptRecords,
	#dropRecords,
	#remoteLines,
	#scriptLines,
	wroteFile and fileName or "N/A",
	copiedClipboard and "Copied" or "N/A"
)

print("[GameDump] " .. summaryLine)

if not wroteFile and not copiedClipboard then
	local len = #report
	local idx = 1
	while idx <= len do
		local stopIdx = math.min(idx + PRINT_CHUNK_SIZE - 1, len)
		print(string.sub(report, idx, stopIdx))
		idx = stopIdx + 1
	end
end

if StarterGui then
	pcall(function()
		if StarterGui.SetCore then
			StarterGui:SetCore("SendNotification", {
				Title = "Game Info Dump",
				Text = summaryLine,
				Duration = 6,
			})
		end
	end)
end
