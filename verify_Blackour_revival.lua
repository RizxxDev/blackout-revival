-- Offline Lua 5.4 Mock Test Harness for Blackour_revival.lua (Blackout: Revival)

local SCRIPT_DIR = (debug.getinfo(1, "S").source or ""):match("^@(.*[/\\])") or ""
local TARGET_SCRIPT = SCRIPT_DIR .. "Blackour_revival.lua"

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

local function assertNear(actual, expected, eps, msg)
	if math.abs(actual - expected) > (eps or 0.01) then
		error(string.format("ASSERTION FAILED (%s): expected ~%s, got %s", msg or "?", tostring(expected), tostring(actual)))
	end
end

-- ============================================================================
-- 1. Static Audit
-- ============================================================================
do
	local f = assert(io.open(TARGET_SCRIPT, "r"), "Failed to open " .. TARGET_SCRIPT)
	local src = f:read("*a")
	f:close()

	assertEq(string.find(src, "https://sirius.menu/rayfield", 1, true), nil, "Rayfield URL removed")
	assertEq(string.find(src, "HttpGet", 1, true), nil, "HttpGet removed")
	assertEq(string.find(src, "UIGradient", 1, true), nil, "Flat design: no UIGradient")

	local forbidden = {
		"decompile",
		"saveinstance",
		"getscriptbytecode",
		"hookmetamethod",
		"Events.Player.Report",
		"GetPerms",
	}
	for _, pat in ipairs(forbidden) do
		assertEq(string.find(src, pat, 1, true), nil, "Forbidden symbol present: " .. pat)
	end

	-- Verify Section 8 (Loot Helpers & Instant Lockpick) never writes rootPart.CFrame and deleted AutoLoot symbols are gone
	local sec8Start = string.find(src, "-- 8. Loot Helpers & Instant Lockpick", 1, true)
	local sec9Start = string.find(src, "-- 9. Movement Systems", 1, true)
	assertTrue(sec8Start ~= nil and sec9Start ~= nil, "Section 8 bounds present")
	local sec8Body = string.sub(src, sec8Start, sec9Start)
	assertEq(string.find(sec8Body, ".CFrame =", 1, true), nil, "No teleport CFrame assignment in Section 8")

	for _, removedPat in ipairs({ "stepAutoLoot", "stepAutoGrabLootFrame", "AutoStartLockpick", "MinigameWinDelay" }) do
		assertEq(string.find(src, removedPat, 1, true), nil, "Removed symbol absent: " .. removedPat)
	end
end

-- ============================================================================
-- 2. Deterministic Clock & Extended Roblox Value Types
-- ============================================================================
local fakeClock = 100
local origClock = os.clock
os.clock = function()
	return fakeClock
end

local origRequire = require
_G.require = function(mod)
	if type(mod) == "table" and mod._mockModule ~= nil then
		return mod._mockModule
	end
	return origRequire(mod)
end

Vector3 = {}
local Vector3MT
Vector3MT = {
	__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end,
	__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end,
	__mul = function(a, s)
		if type(a) == "number" then
			return Vector3.new(a * s.X, a * s.Y, a * s.Z)
		elseif type(s) == "number" then
			return Vector3.new(a.X * s, a.Y * s, a.Z * s)
		end
		return Vector3.new(a.X * s.X, a.Y * s.Y, a.Z * s.Z)
	end,
	__index = function(t, k)
		if k == "Magnitude" then
			return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
		elseif k == "Unit" then
			local m = math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
			if m <= 1e-8 then
				return Vector3.new(0, 0, 0)
			end
			return Vector3.new(t.X / m, t.Y / m, t.Z / m)
		elseif k == "Dot" then
			return function(self, other)
				return self.X * other.X + self.Y * other.Y + self.Z * other.Z
			end
		end
		return Vector3[k]
	end,
}
function Vector3.new(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vector3MT)
end

Vector2 = {}
function Vector2.new(x, y)
	return { X = x or 0, Y = y or 0 }
end

NumberRange = {}
function NumberRange.new(mn, mx)
	return { Min = mn or 0, Max = mx or mn or 0 }
end

UDim = {}
function UDim.new(s, o)
	return { Scale = s or 0, Offset = o or 0 }
end

UDim2 = {}
function UDim2.new(xs, xo, ys, yo)
	return { X = UDim.new(xs, xo), Y = UDim.new(ys, yo) }
end

TweenInfo = {}
function TweenInfo.new(t, s, d)
	return { Time = t or 0, EasingStyle = s, EasingDirection = d }
end

Color3 = {}
function Color3.fromRGB(r, g, b)
	return { R = r, G = g, B = b }
end

CFrame = {}
local CFrameMT
CFrameMT = {
	__add = function(a, v)
		return CFrame.lookAt(
			Vector3.new(a.Position.X + v.X, a.Position.Y + v.Y, a.Position.Z + v.Z),
			Vector3.new(a.Position.X + v.X + a.LookVector.X, a.Position.Y + v.Y + a.LookVector.Y, a.Position.Z + v.Z + a.LookVector.Z)
		)
	end,
	__index = function(t, k)
		if k == "X" then return t.Position.X end
		if k == "Y" then return t.Position.Y end
		if k == "Z" then return t.Position.Z end
		return CFrame[k]
	end,
}

function CFrame.new(x, y, z)
	local pos
	if type(x) == "table" and x.X then
		pos = Vector3.new(x.X, x.Y, x.Z)
	else
		pos = Vector3.new(x or 0, y or 0, z or 0)
	end
	return setmetatable({
		Position = pos,
		LookVector = Vector3.new(0, 0, -1),
		RightVector = Vector3.new(1, 0, 0),
		UpVector = Vector3.new(0, 1, 0),
	}, CFrameMT)
end

function CFrame.lookAt(eye, target)
	local dir = (target - eye).Unit
	if dir.Magnitude < 1e-6 then
		dir = Vector3.new(0, 0, -1)
	end
	local right = Vector3.new(-dir.Z, 0, dir.X)
	if right.Magnitude < 1e-6 then
		right = Vector3.new(1, 0, 0)
	else
		right = right.Unit
	end
	local up = Vector3.new(
		right.Y * dir.Z - right.Z * dir.Y,
		right.Z * dir.X - right.X * dir.Z,
		right.X * dir.Y - right.Y * dir.X
	).Unit
	return setmetatable({
		Position = Vector3.new(eye.X, eye.Y, eye.Z),
		LookVector = dir,
		RightVector = right,
		UpVector = up,
	}, CFrameMT)
end

function CFrame:Lerp(goal, alpha)
	local a = alpha or 0.5
	local newPos = Vector3.new(
		self.Position.X + (goal.Position.X - self.Position.X) * a,
		self.Position.Y + (goal.Position.Y - self.Position.Y) * a,
		self.Position.Z + (goal.Position.Z - self.Position.Z) * a
	)
	local newLook = Vector3.new(
		self.LookVector.X + (goal.LookVector.X - self.LookVector.X) * a,
		self.LookVector.Y + (goal.LookVector.Y - self.LookVector.Y) * a,
		self.LookVector.Z + (goal.LookVector.Z - self.LookVector.Z) * a
	).Unit
	return CFrame.lookAt(newPos, newPos + newLook)
end

function CFrame:ToOrientation()
	local pitch = math.asin(math.max(-1, math.min(1, self.LookVector.Y)))
	local yaw = math.atan(-self.LookVector.X, -self.LookVector.Z)
	return pitch, yaw, 0
end

Enum = {
	UserInputType = {
		MouseButton1 = "MouseButton1",
		MouseButton2 = "MouseButton2",
		MouseMovement = "MouseMovement",
		Touch = "Touch",
		Keyboard = "Keyboard",
	},
	KeyCode = {
		W = "W",
		A = "A",
		S = "S",
		D = "D",
		Space = "Space",
		LeftControl = "LeftControl",
		RightShift = "RightShift",
		Escape = "Escape",
		F = "F",
		G = "G",
		X = "X",
		K = "K",
		Unknown = "Unknown",
	},
	RaycastFilterType = {
		Exclude = "Exclude",
	},
	Font = {
		Gotham = "Gotham",
		GothamMedium = "GothamMedium",
		GothamBold = "GothamBold",
	},
	EasingStyle = {
		Quad = "Quad",
		Back = "Back",
		Linear = "Linear",
	},
	EasingDirection = {
		Out = "Out",
		In = "In",
		InOut = "InOut",
	},
	TextXAlignment = {
		Left = "Left",
		Center = "Center",
		Right = "Right",
	},
	VerticalAlignment = {
		Top = "Top",
		Bottom = "Bottom",
	},
	SortOrder = {
		LayoutOrder = "LayoutOrder",
	},
	FillDirection = {
		Horizontal = "Horizontal",
		Vertical = "Vertical",
	},
	AutomaticSize = {
		X = "X",
		Y = "Y",
		XY = "XY",
		None = "None",
	},
	TextTruncate = {
		AtEnd = "AtEnd",
	},
}

RaycastParams = {
	new = function()
		return {
			FilterDescendantsInstances = {},
			FilterType = "Exclude",
		}
	end,
}

-- ============================================================================
-- 3. Signal & Instance Tree Mocks
-- ============================================================================
local function newSignal()
	local listeners = {}
	return {
		Connect = function(_, fn)
			local entry = { fn = fn, connected = true }
			table.insert(listeners, entry)
			return {
				Disconnect = function()
					entry.connected = false
				end,
			}
		end,
		Fire = function(_, ...)
			for _, entry in ipairs(listeners) do
				if entry.connected then
					entry.fn(...)
				end
			end
		end,
		CountConnected = function()
			local c = 0
			for _, e in ipairs(listeners) do
				if e.connected then c = c + 1 end
			end
			return c
		end,
	}
end

local Workspace
local createdHighlights = {}
local taggedMap = {}
local instTagsMap = {}

local function addTag(inst, tag)
	taggedMap[tag] = taggedMap[tag] or {}
	table.insert(taggedMap[tag], inst)
	instTagsMap[inst] = instTagsMap[inst] or {}
	instTagsMap[inst][tag] = true
end

local function makeInstance(className, name, parent)
	local inst
	inst = {
		ClassName = className,
		Name = name or className,
		Parent = nil,
		Children = {},
		Attributes = {},
		Enabled = true,
		Visible = true,
		Active = true,
		Anchored = false,
		CanCollide = true,
		CastShadow = true,
		Transparency = 0,
		HoldDuration = 0.5,
		MaxActivationDistance = 5,
		ActionText = "",
		ObjectText = "",
		Text = "",
		WalkSpeed = 16,
		Health = 100,
		MaxHealth = 100,
		Sit = false,
		PlatformStand = false,
		Value = 0,
		AbsolutePosition = Vector2.new(100, 100),
		AbsoluteSize = Vector2.new(200, 30),
		AbsoluteContentSize = Vector2.new(0, 200),
		Size = UDim2.new(0, 0, 0, 0),
		AnchorPoint = Vector2.new(0, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarThickness = 0,
		ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
		ClipsDescendants = false,
		Velocity = Vector3.new(0, 0, 0),
		MaxForce = Vector3.new(0, 0, 0),
		MaxTorque = Vector3.new(0, 0, 0),
		AssemblyLinearVelocity = Vector3.new(0, 0, 0),
		CFrame = CFrame.new(0, 0, 0),
		WorldCFrame = CFrame.new(0, 0, 0),
		MouseButton1Click = newSignal(),
		MouseEnter = newSignal(),
		MouseLeave = newSignal(),
		InputBegan = newSignal(),
		FocusLost = newSignal(),
		Activated = newSignal(),
		ChildAdded = newSignal(),
		DescendantAdded = newSignal(),
		DescendantRemoving = newSignal(),
		PropSignals = {},
		AttrSignals = {},
		GetPropertyChangedSignal = function(self, propName)
			if not self.PropSignals[propName] then
				self.PropSignals[propName] = newSignal()
			end
			return self.PropSignals[propName]
		end,
		GetAttributeChangedSignal = function(self, attrName)
			if not self.AttrSignals[attrName] then
				self.AttrSignals[attrName] = newSignal()
			end
			return self.AttrSignals[attrName]
		end,
		GetAttribute = function(self, k)
			return self.Attributes[k]
		end,
		SetAttribute = function(self, k, v)
			local prev = self.Attributes[k]
			self.Attributes[k] = v
			if prev ~= v and self.AttrSignals[k] then
				self.AttrSignals[k]:Fire()
			end
		end,
		GetAttributes = function(self)
			local copy = {}
			for k, v in pairs(self.Attributes) do copy[k] = v end
			return copy
		end,
		IsA = function(self, c)
			if c == "BasePart" and (self.ClassName == "Part" or self.ClassName == "MeshPart" or self.ClassName == "BasePart") then
				return true
			end
			if c == "GuiButton" and (self.ClassName == "TextButton" or self.ClassName == "ImageButton" or self.ClassName == "GuiButton") then
				return true
			end
			if c == "GuiObject" and (
				self.ClassName == "Frame" or self.ClassName == "TextLabel" or
				self.ClassName == "TextButton" or self.ClassName == "ImageButton" or
				self.ClassName == "ImageLabel" or self.ClassName == "GuiButton" or
				self.ClassName == "TextBox" or self.ClassName == "ScrollingFrame"
			) then
				return true
			end
			if c == "LayerCollector" and self.ClassName == "ScreenGui" then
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
		IsDescendantOf = function(self, target)
			local curr = self.Parent
			while curr do
				if curr == target then return true end
				curr = curr.Parent
			end
			return false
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
		Destroy = function(self)
			local childrenCopy = {}
			for i, ch in ipairs(self.Children) do childrenCopy[i] = ch end
			for _, ch in ipairs(childrenCopy) do
				ch:Destroy()
			end
			if self.Parent then
				for i, ch in ipairs(self.Parent.Children) do
					if ch == self then
						table.remove(self.Parent.Children, i)
						break
					end
				end
				if Workspace and self:IsDescendantOf(Workspace) then
					Workspace.DescendantRemoving:Fire(self)
				end
				self.Parent = nil
			end
		end,
	}

	setmetatable(inst, {
		__index = function(t, k)
			if k == "Position" then
				if t:IsA("GuiObject") then
					return UDim2.new(0, 0, 0, 0)
				end
				return t.CFrame.Position
			elseif k == "WorldPosition" then
				return t.WorldCFrame.Position
			end
			return nil
		end,
		__newindex = function(t, k, v)
			if k == "Position" then
				if t:IsA("GuiObject") then
					rawset(t, "Position", v)
				else
					rawset(t, "CFrame", CFrame.new(v))
				end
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
		parent.ChildAdded:Fire(inst)
		if parent.DescendantAdded then
			parent.DescendantAdded:Fire(inst)
		end
		if Workspace and (parent == Workspace or inst:IsDescendantOf(Workspace)) then
			local function fireAdded(node)
				Workspace.DescendantAdded:Fire(node)
				for _, sub in ipairs(node.Children) do
					fireAdded(sub)
				end
			end
			fireAdded(inst)
		end
	end
	return inst
end

Instance = {
	new = function(cls)
		local obj = makeInstance(cls, cls, nil)
		if cls == "Highlight" then
			table.insert(createdHighlights, obj)
		end
		return setmetatable(obj, {
			__newindex = function(t, k, v)
				rawset(t, k, v)
				if k == "Parent" and v ~= nil then
					table.insert(v.Children, t)
				end
			end,
		})
	end,
}

-- ============================================================================
-- 4. World & Services Builder (Mirroring Blackout: Revival Dump)
-- ============================================================================
local function resetWorldAndRun(setupFn)
	fakeClock = 100
	createdHighlights = {}
	taggedMap = {}
	instTagsMap = {}

	Workspace = makeInstance("Workspace", "Workspace", nil)
	Workspace.DescendantAdded = newSignal()
	Workspace.DescendantRemoving = newSignal()

	local raycastBlocker = nil
	Workspace.Raycast = function(_, origin, direction, _)
		if raycastBlocker then
			return raycastBlocker(origin, direction)
		end
		return nil
	end

	local initVp = (type(setupFn) == "table" and setupFn.viewportSize) or Vector2.new(1920, 1080)
	local camera = {
		CFrame = CFrame.lookAt(Vector3.new(0, 5, 0), Vector3.new(0, 5, -10)),
		ViewportSize = initVp,
		FieldOfView = 90,
		WorldToViewportPoint = function(self, worldPos)
			local rel = worldPos - self.CFrame.Position
			local forward = rel:Dot(self.CFrame.LookVector)
			local right = rel:Dot(self.CFrame.RightVector)
			local up = rel:Dot(self.CFrame.UpVector)
			if forward <= 0.1 then
				return Vector3.new(-9999, -9999, forward), false
			end
			local sx = 960 + (right / forward) * 500
			local sy = 540 - (up / forward) * 500
			local onScreen = sx >= 0 and sx <= 1920 and sy >= 0 and sy <= 1080
			return Vector3.new(sx, sy, forward), onScreen
		end,
	}
	Workspace.CurrentCamera = camera

	local charsFolder = makeInstance("Folder", "Chars", Workspace)
	local char = makeInstance("Model", "TheGamingHI1", charsFolder)
	local hrp = makeInstance("Part", "HumanoidRootPart", char)
	hrp.CFrame = CFrame.new(0, 3, 0)
	local torso = makeInstance("Part", "Torso", char)
	torso.CanCollide = false
	local hum = makeInstance("Humanoid", "Humanoid", char)

	local npcsFolder = makeInstance("Folder", "NPCs", Workspace)
	local customNpcs = makeInstance("Folder", "Custom", npcsFolder)
	local shopsFolder = makeInstance("Folder", "Shops", Workspace)
	local mapFolder = makeInstance("Folder", "Map", Workspace)
	local lootFolder = makeInstance("Folder", "Loot", mapFolder)

	local localPlayer = makeInstance("Player", "TheGamingHI1", nil)
	localPlayer.UserId = 1
	localPlayer.Character = char
	localPlayer.CharacterAdded = newSignal()
	localPlayer.Idled = newSignal()
	local friendUserIds = {}
	localPlayer.IsFriendsWith = function(_, uid)
		return friendUserIds[uid] == true
	end

	local backpack = makeInstance("Backpack", "Backpack", localPlayer)
	local storageFolder = makeInstance("Folder", "Storage", localPlayer)
	storageFolder:SetAttribute("Stamina", 100)
	local playerGui = makeInstance("PlayerGui", "PlayerGui", localPlayer)
	local gunCache = makeInstance("Folder", "GunCache", playerGui)
	local gunUuid = makeInstance("Folder", "uuid-1", gunCache)
	local judgeFolder = makeInstance("Folder", "JUDGE", gunUuid)
	local judgeSettings = makeInstance("ModuleScript", "Settings", judgeFolder)
	judgeSettings._mockModule = {
		Spread = 3.2,
		MaxSpread = 5.0,
		Recoil = 2.4,
		BulletDrop = 0.6,
		CameraShake = 1.1,
		Damage = 45,
		FireRate = 600,
		MagSize = 12,
		RecoilProfile = {
			Vertical = 1.5,
			Horizontal = 0.8,
		},
	}

	local mainGui = makeInstance("ScreenGui", "MainGui", playerGui)
	local lootFrame = makeInstance("Frame", "LootFrame", mainGui)
	lootFrame.Visible = false

	local minigamesFolder = makeInstance("Folder", "Minigames", playerGui)
	local minigameHandler = makeInstance("Folder", "MinigameHandler", minigamesFolder)
	local minigamesModule = makeInstance("ModuleScript", "Minigames", minigameHandler)
	local origSafeCalls = 0
	local origLockCalls = 0
	local function origSafe(arg4, arg5)
		origSafeCalls = origSafeCalls + 1
		return { mode = "origSafe", diff = arg4, token = arg5 }
	end
	local function origLock(arg18, arg19)
		origLockCalls = origLockCalls + 1
		return { mode = "origLock", diff = arg18, token = arg19 }
	end
	minigamesModule._mockModule = {
		SafeUnlock = origSafe,
		Lockpick = origLock,
	}

	local extraPlayers = {}
	local playersSvc = {
		LocalPlayer = localPlayer,
		PlayerAdded = newSignal(),
		PlayerRemoving = newSignal(),
		GetPlayers = function()
			local list = { localPlayer }
			for _, p in ipairs(extraPlayers) do
				table.insert(list, p)
			end
			return list
		end,
		GetAttribute = function(_, attr)
			if attr == "PLAYER_STORAGE" then return "Storage" end
			return nil
		end,
		GetPlayerFromCharacter = function(_, m)
			if m == char then return localPlayer end
			for _, p in ipairs(extraPlayers) do
				if p.Character == m then
					return p
				end
			end
			if m and m.Parent == charsFolder then return { Name = m.Name } end
			return nil
		end,
	}

	local function addMockPlayer(name, userId, pos, opts)
		local p = makeInstance("Player", name, nil)
		p.UserId = userId or 100
		p.Team = opts and opts.team or nil
		if opts and opts.partyId ~= nil then
			p:SetAttribute("PartyId", opts.partyId)
		end
		local mdl = makeInstance("Model", name, charsFolder)
		local pHrp = makeInstance("Part", "HumanoidRootPart", mdl)
		pHrp.Position = pos or Vector3.new(0, 5, -20)
		local pHead = makeInstance("Part", "Head", mdl)
		pHead.Position = (pos or Vector3.new(0, 5, -20)) + Vector3.new(0, 1.5, 0)
		local pTorso = makeInstance("Part", "Torso", mdl)
		pTorso.Position = pos or Vector3.new(0, 5, -20)
		local pUpper = makeInstance("Part", "UpperTorso", mdl)
		pUpper.Position = (pos or Vector3.new(0, 5, -20)) + Vector3.new(0, 0.5, 0)
		local pHum = makeInstance("Humanoid", "Humanoid", mdl)
		pHum.MaxHealth = (opts and opts.maxHp) or 100
		pHum.Health = (opts and opts.hp) or pHum.MaxHealth
		p.Character = mdl
		table.insert(extraPlayers, p)
		playersSvc.PlayerAdded:Fire(p)
		return p, mdl, pHead, pHrp
	end

	local function removeMockPlayer(p)
		for i = #extraPlayers, 1, -1 do
			if extraPlayers[i] == p then
				table.remove(extraPlayers, i)
			end
		end
		if p and p.Character then
			p.Character:Destroy()
		end
		playersSvc.PlayerRemoving:Fire(p)
	end

	local collectionSvc = {
		GetTagged = function(_, tag)
			return taggedMap[tag] or {}
		end,
		HasTag = function(_, inst, tag)
			return instTagsMap[inst] ~= nil and instTagsMap[inst][tag] == true
		end,
		GetTags = function(_, inst)
			local list = {}
			if instTagsMap[inst] then
				for t, _ in pairs(instTagsMap[inst]) do
					table.insert(list, t)
				end
			end
			return list
		end,
	}

	local proximitySvc = { Enabled = true }
	local runSvc = {
		RenderStepped = newSignal(),
		Stepped = newSignal(),
		Heartbeat = newSignal(),
	}
	local mockMouseLocation = Vector2.new(960, 540)
	local userInputSvc = {
		InputBegan = newSignal(),
		InputChanged = newSignal(),
		InputEnded = newSignal(),
		GetMouseLocation = function()
			return mockMouseLocation
		end,
	}
	local tweenSvc = {
		Create = function(_, inst, _, props)
			return {
				Play = function()
					for k, v in pairs(props) do
						inst[k] = v
					end
				end,
			}
		end,
	}
	local httpSvc = {
		JSONEncode = function(_, tbl)
			local parts = {}
			for k, v in pairs(tbl) do
				local valStr
				if type(v) == "boolean" then
					valStr = tostring(v)
				elseif type(v) == "number" then
					valStr = tostring(v)
				else
					valStr = string.format("%q", tostring(v))
				end
				table.insert(parts, string.format("%q:%s", tostring(k), valStr))
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end,
		JSONDecode = function(_, str)
			local out = {}
			if type(str) ~= "string" then
				return out
			end
			for k, rawVal in string.gmatch(str, '"([^"]+)":([^,}]+)') do
				if rawVal == "true" then
					out[k] = true
				elseif rawVal == "false" then
					out[k] = false
				elseif string.sub(rawVal, 1, 1) == '"' then
					out[k] = string.sub(rawVal, 2, -2)
				else
					out[k] = tonumber(rawVal)
				end
			end
			return out
		end,
	}
	local coreGui = makeInstance("CoreGui", "CoreGui", nil)
	local replicatedStorage = makeInstance("ReplicatedStorage", "ReplicatedStorage", nil)
	local rsEvents = makeInstance("Folder", "Events", replicatedStorage)
	local rsLoot = makeInstance("Folder", "Loot", rsEvents)
	local minigameResults = {}
	local minigameResultRemote = makeInstance("RemoteEvent", "MinigameResult", rsLoot)
	minigameResultRemote.FireServer = function(_, token, won)
		table.insert(minigameResults, { token = token, won = won })
	end
	local lootObjectCalls = {}
	local lootObjectRemote = makeInstance("RemoteEvent", "LootObject", rsLoot)
	lootObjectRemote.OnClientEvent = newSignal()
	lootObjectRemote.FireServer = function(_, tbl, target, fullStack)
		table.insert(lootObjectCalls, { table = tbl, target = target, fullStack = fullStack })
	end
	local rsMods = makeInstance("Folder", "Mods", replicatedStorage)
	local gunStorage = makeInstance("Folder", "GunStorage", replicatedStorage)
	local gunMods = makeInstance("Folder", "Mods", gunStorage)
	local gunEvents = makeInstance("Folder", "Events", gunStorage)
	local gunHitCalls = {}
	local gunHitRemote = makeInstance("RemoteEvent", "Hit", gunEvents)
	gunHitRemote.FireServer = function(_, part, bulletId)
		table.insert(gunHitCalls, { part = part, bulletId = bulletId })
	end
	local bulletFireCalls = {}
	local bulletHandlerMod = makeInstance("ModuleScript", "BulletHandler", gunMods)
	local function origBulletFire(selfArg, origin, direction, shootId, bulletId, config)
		table.insert(bulletFireCalls, {
			selfArg = selfArg,
			origin = origin,
			direction = direction,
			shootId = shootId,
			bulletId = bulletId,
			config = config,
		})
		return true
	end
	bulletHandlerMod._mockModule = {
		Fire = origBulletFire,
	}
	local itemDbMod = makeInstance("ModuleScript", "ItemDatabase", rsMods)
	itemDbMod._mockModule = {
		Bandage = { Stackable = true },
		Medkit = { Stackable = false },
		LockedRifle = { Stackable = false, Requirements = { Level = 99 } },
	}
	local itemSharedMod = makeInstance("ModuleScript", "Shared", itemDbMod)
	itemSharedMod._mockModule = {
		CheckRequirements = function(_, _, req)
			if type(req) == "table" and req.Level and req.Level > 1 then
				return false
			end
			return true
		end,
	}
	local lightingSvc = makeInstance("Lighting", "Lighting", nil)
	lightingSvc.GlobalShadows = true
	local bloomEffect = makeInstance("BloomEffect", "Bloom", lightingSvc)
	bloomEffect.Enabled = true

	local virtualUserClicks = 0
	local virtualUserSvc = {
		CaptureController = function() end,
		ClickButton2 = function() virtualUserClicks = virtualUserClicks + 1 end,
	}

	local mouseClickCount = 0
	mouse1click = function()
		mouseClickCount = mouseClickCount + 1
	end

	local firedPrompts = {}
	fireproximityprompt = function(p)
		table.insert(firedPrompts, p)
	end

	local firedTouches = {}
	firetouchinterest = function(partA, partB, state)
		table.insert(firedTouches, { a = partA, b = partB, state = state })
	end

	local firedGuiButtons = {}
	firesignal = function(sig)
		sig:Fire()
		table.insert(firedGuiButtons, sig)
	end

	local clipboardData = nil
	setclipboard = function(str) clipboardData = str end

	local mockFiles = (type(setupFn) == "table" and setupFn.mockFiles) or {}
	makefolder = function() end
	writefile = function(path, content)
		mockFiles[path] = content
	end
	readfile = function(path)
		return mockFiles[path]
	end
	isfile = function(path)
		return mockFiles[path] ~= nil
	end

	local spawned = {}
	task = {
		spawn = function(fn)
			local co = coroutine.create(fn)
			table.insert(spawned, co)
			local ok, err = coroutine.resume(co)
			if not ok then error(err) end
		end,
		wait = function()
			coroutine.yield()
		end,
	}

	local function stepTasks(steps)
		for _ = 1, (steps or 1) do
			for i = #spawned, 1, -1 do
				local co = spawned[i]
				if coroutine.status(co) == "dead" then
					table.remove(spawned, i)
				else
					local ok, err = coroutine.resume(co)
					if not ok then error(err) end
					if coroutine.status(co) == "dead" then
						table.remove(spawned, i)
					end
				end
			end
		end
	end

	game = {
		GetService = function(_, name)
			if name == "Players" then return playersSvc end
			if name == "Workspace" then return Workspace end
			if name == "VirtualUser" then return virtualUserSvc end
			if name == "CollectionService" then return collectionSvc end
			if name == "ReplicatedStorage" then return replicatedStorage end
			if name == "ProximityPromptService" then return proximitySvc end
			if name == "RunService" then return runSvc end
			if name == "UserInputService" then return userInputSvc end
			if name == "Lighting" then return lightingSvc end
			if name == "TweenService" then return tweenSvc end
			if name == "HttpService" then return httpSvc end
			if name == "CoreGui" then return coreGui end
			return nil
		end,
	}

	_G.__BR_TEST_CAPTURE = true
	_G.__BR_TEST_UI = nil

	local envCtx = {
		uiState = nil,
		mockFiles = mockFiles,
		coreGui = coreGui,
		stepTasks = stepTasks,
		spawned = spawned,
		firedPrompts = firedPrompts,
		firedTouches = firedTouches,
		firedGuiButtons = firedGuiButtons,
		runSvc = runSvc,
		userInputSvc = userInputSvc,
		playersSvc = playersSvc,
		replicatedStorage = replicatedStorage,
		gunHitRemote = gunHitRemote,
		gunHitCalls = gunHitCalls,
		bulletHandlerMod = bulletHandlerMod,
		origBulletFire = origBulletFire,
		bulletFireCalls = bulletFireCalls,
		addMockPlayer = addMockPlayer,
		removeMockPlayer = removeMockPlayer,
		setFriend = function(uid, val) friendUserIds[uid] = val end,
		setMouseLocation = function(v) mockMouseLocation = v end,
		minigameResults = minigameResults,
		minigamesModule = minigamesModule,
		lootObjectRemote = lootObjectRemote,
		lootObjectCalls = lootObjectCalls,
		origSafe = origSafe,
		origLock = origLock,
		getOrigSafeCalls = function() return origSafeCalls end,
		getOrigLockCalls = function() return origLockCalls end,
		lightingSvc = lightingSvc,
		bloomEffect = bloomEffect,
		camera = camera,
		char = char,
		charsFolder = charsFolder,
		hrp = hrp,
		torso = torso,
		hum = hum,
		localPlayer = localPlayer,
		backpack = backpack,
		storageFolder = storageFolder,
		playerGui = playerGui,
		gunCache = gunCache,
		gunUuid = gunUuid,
		judgeSettings = judgeSettings,
		lootFrame = lootFrame,
		lootFolder = lootFolder,
		customNpcs = customNpcs,
		shopsFolder = shopsFolder,
		proximitySvc = proximitySvc,
		setRaycastBlocker = function(fn) raycastBlocker = fn end,
		advanceClock = function(dt) fakeClock = fakeClock + dt end,
		getClipboard = function() return clipboardData end,
		getVirtualUserClicks = function() return virtualUserClicks end,
		getMouseClicks = function() return mouseClickCount end,
		addTag = addTag,
		makeInstance = makeInstance,
	}

	if type(setupFn) == "function" then
		setupFn(envCtx)
	end

	local chunk, err = loadfile(TARGET_SCRIPT)
	assertTrue(chunk ~= nil, "Load failed: " .. tostring(err))
	chunk()

	local captured = _G.__BR_TEST_UI
	assertTrue(captured ~= nil, "DeepNavyUI test capture populated")
	for k, v in pairs(captured.buttons) do
		captured.controls[k] = v
	end
	for k, v in pairs(captured.cards) do
		captured.controls[k] = v
	end
	envCtx.uiState = captured
	return envCtx
end

local function spawnZombie(env, name, pos, maxHp, parentFolder)
	local folder = parentFolder or env.customNpcs
	local mdl = env.makeInstance("Model", name, folder)
	local zHrp = env.makeInstance("Part", "HumanoidRootPart", mdl)
	zHrp.Position = pos
	local zHead = env.makeInstance("Part", "Head", mdl)
	zHead.Position = pos + Vector3.new(0, 1.5, 0)
	local zTorso = env.makeInstance("Part", "Torso", mdl)
	zTorso.Position = pos
	local zHum = env.makeInstance("Humanoid", "Humanoid", mdl)
	zHum.MaxHealth = maxHp or 100
	zHum.Health = maxHp or 100
	if folder == env.customNpcs then
		env.addTag(mdl, "NPC")
		env.addTag(mdl, "ActiveCharacter")
	end
	return mdl, zHum, zHead, zHrp
end

-- ============================================================================
-- 5. Test Suites (2 through 12)
-- ============================================================================

-- Suite 1B: MenuUI_v3 Biru Laut Tokens, Responsive Layout & Sub-Tab Memory
do
	local env = resetWorldAndRun()
	local ui = env.uiState

	assertEq(#ui.sections, 2, "2 sidebar sections created")
	assertEq(ui.sections[1], "MAIN", "Section 1 is MAIN")
	assertEq(ui.sections[2], "UTILITY", "Section 2 is UTILITY")

	assertEq(#ui.pages, 4, "4 sidebar pages created")
	assertEq(ui.pages[1], "Combat", "Page 1 name")
	assertEq(ui.pages[2], "Loot", "Page 2 name")
	assertEq(ui.pages[3], "Player", "Page 3 name")
	assertEq(ui.pages[4], "Settings", "Page 4 name")

	assertEq(#ui.tabs["Combat"], 3, "Combat has 3 sub-tabs")
	assertEq(ui.tabs["Combat"][1], "Overview", "Combat sub-tab 1")
	assertEq(ui.tabs["Combat"][2], "Aim & Weapon", "Combat sub-tab 2")
	assertEq(ui.tabs["Combat"][3], "FOV & Whitelist", "Combat sub-tab 3")
	assertEq(#ui.tabs["Loot"], 1, "Loot has only 1 sub-tab")
	assertEq(ui.tabs["Loot"][1], "Looting", "Loot sub-tab 1 is Looting")
	assertEq(#ui.tabs["Player"], 2, "Player has 2 sub-tabs")
	assertEq(#ui.tabs["Settings"], 2, "Settings has 2 sub-tabs")

	-- Responsive wide window: 1920x1080 viewport -> 680x420, sidebar 180, 2 columns
	assertEq(ui.layout.winWidth, 680, "Wide mode width clamped to 680")
	assertEq(ui.layout.winHeight, 420, "Wide mode height clamped to 420")
	assertEq(ui.layout.isWide, true, "Wide mode detected")
	assertEq(ui.layout.sidebarWidth, 180, "Wide sidebar width 180")
	assertEq(ui.layout.numCols, 2, "Wide mode 2 columns")

	assertEq(ui.mainWindow.Size.X.Offset, 680, "MainWindow width 680")
	assertEq(ui.mainWindow.Size.Y.Offset, 420, "MainWindow height 420")

	-- Biru Laut v3 palette checks
	assertEq(ui.mainWindow.BackgroundColor3.R, 10, "Background R=10")
	assertEq(ui.mainWindow.BackgroundColor3.G, 22, "Background G=22")
	assertEq(ui.mainWindow.BackgroundColor3.B, 34, "Background B=34")
	assertEq(ui.sidebar.BackgroundColor3.R, 8, "Sidebar R=8")
	assertEq(ui.sidebar.BackgroundColor3.G, 18, "Sidebar G=18")
	assertEq(ui.sidebar.BackgroundColor3.B, 28, "Sidebar B=28")

	-- Aligned 52px headers, logo "B", 28x28 header buttons at -46 and -12
	assertEq(ui.sidebarHeader.Size.Y.Offset, 52, "SidebarHeader height 52")
	assertEq(ui.rightHeader.Size.Y.Offset, 52, "RightHeader height 52")
	local logoFrame = ui.sidebarHeader:FindFirstChild("SidebarLogo")
	assertTrue(logoFrame ~= nil, "SidebarLogo exists")
	assertEq(logoFrame.Size.X.Offset, 28, "SidebarLogo width 28")
	assertEq(logoFrame.Size.Y.Offset, 28, "SidebarLogo height 28")
	assertEq(logoFrame:FindFirstChild("LogoLetter").Text, "B", "SidebarLogo shows first letter B")

	assertEq(ui.minimizeBtn.Size.X.Offset, 28, "MinimizeBtn width 28")
	assertEq(ui.minimizeBtn.Size.Y.Offset, 28, "MinimizeBtn height 28")
	assertEq(ui.minimizeBtn.Position.X.Offset, -46, "MinimizeBtn at x=-46")
	assertEq(ui.closeBtn.Size.X.Offset, 28, "CloseBtn width 28")
	assertEq(ui.closeBtn.Size.Y.Offset, 28, "CloseBtn height 28")
	assertEq(ui.closeBtn.Position.X.Offset, -12, "CloseBtn at x=-12")
	assertEq(ui.closeBtn.BackgroundColor3.R, 235, "Danger R=235")
	assertEq(ui.closeBtn.BackgroundColor3.G, 80, "Danger G=80")
	assertEq(ui.closeBtn.BackgroundColor3.B, 90, "Danger B=90")

	-- Right panel geometry & scrollbar 3px Stroke
	assertEq(ui.subTabBar.Size.Y.Offset, 38, "SubTabBar height 38")
	assertEq(ui.contentContainer.Position.Y.Offset, 90, "ContentContainer y=90")
	assertEq(ui.pageTitleLabel.Text, "Combat", "Initial PageTitleLabel is Combat")

	local overviewScroll = ui.contentContainer:FindFirstChild("TabScroll_Combat_Overview")
	local aimScroll = ui.contentContainer:FindFirstChild("TabScroll_Combat_Aim & Weapon")
	local lootScroll = ui.contentContainer:FindFirstChild("TabScroll_Loot_Looting")
	assertTrue(overviewScroll ~= nil and overviewScroll.Visible == true, "First page first sub-tab auto-selected")
	assertTrue(overviewScroll:FindFirstChild("Column2") ~= nil, "Wide mode has Column2")
	assertEq(overviewScroll.ScrollBarThickness, 3, "ScrollBarThickness=3")
	assertEq(overviewScroll.ScrollBarImageColor3.R, 30, "ScrollBar Stroke R=30")
	assertEq(overviewScroll.ScrollBarImageColor3.G, 64, "ScrollBar Stroke G=64")
	assertEq(overviewScroll.ScrollBarImageColor3.B, 92, "ScrollBar Stroke B=92")

	-- Verify Looting sub-tab has only 1 card with the 3 Looting toggles (Instant Interactions, Instant Lockpick, Auto Take Loot)
	local lootingCol1 = lootScroll:FindFirstChild("Column1")
	local lootingCard = lootingCol1 and lootingCol1:FindFirstChild("Card_Looting")
	assertTrue(lootingCard ~= nil, "Card_Looting exists in Loot -> Looting")
	assertTrue(lootingCard:FindFirstChild("Toggle_InstantInteractionsToggle") ~= nil, "InstantInteractionsToggle inside Card_Looting")
	assertTrue(lootingCard:FindFirstChild("Toggle_InstantLockpickToggle") ~= nil, "InstantLockpickToggle inside Card_Looting")
	assertTrue(lootingCard:FindFirstChild("Toggle_AutoTakeLootToggle") ~= nil, "AutoTakeLootToggle inside Card_Looting")
	local lootingCol2 = lootScroll:FindFirstChild("Column2")
	assertEq(#lootingCol1:GetChildren(), 2, "Looting Column1 holds UIListLayout + 1 Card_Looting only")
	assertEq(#lootingCol2:GetChildren(), 1, "Looting Column2 has no extra cards")
	assertTrue(ui.controls.ZombieFolderInput ~= nil, "ZombieFolderInput moved to Combat -> Aim & Weapon")

	-- Verify Combat -> Aim & Weapon & FOV & Whitelist cards + no watermark
	local fovScroll = ui.contentContainer:FindFirstChild("TabScroll_Combat_FOV & Whitelist")
	assertTrue(aimScroll ~= nil and fovScroll ~= nil, "Aim & Weapon and FOV & Whitelist scrolls exist")
	assertTrue(aimScroll:FindFirstChild("Column1"):FindFirstChild("Card_Combat Features") ~= nil, "Card_Combat Features exists")
	assertTrue(aimScroll:FindFirstChild("Column2"):FindFirstChild("Card_Quick Settings") ~= nil, "Card_Quick Settings exists")
	assertTrue(fovScroll:FindFirstChild("Column1"):FindFirstChild("Card_FOV") ~= nil, "Card_FOV exists")
	assertTrue(fovScroll:FindFirstChild("Column2"):FindFirstChild("Card_Whitelister") ~= nil, "Card_Whitelister exists")
	assertEq(ui.controls["Maxhub Watermark"], nil, "No watermark toggle exists")
	assertTrue(ui.controls.IncludeAIToggle ~= nil and ui.controls.AlwaysHitToggle ~= nil, "Silent Aim toggles exist")
	assertTrue(ui.controls.MaxTargetDistanceSlider ~= nil and ui.controls.HitChanceSlider ~= nil, "MaxDist and HitChance sliders exist")
	assertTrue(ui.controls.WhitelistPlayersDropdown ~= nil, "WhitelistPlayersDropdown exists")
	for _, removedFlag in ipairs({
		"AutoLootToggle", "AutoOpenContainersToggle", "AutoGrabLootFrameToggle",
		"AutoStartLockpickToggle", "AutoWinMinigameToggle", "MinigameWinDelaySlider",
		"AutoPickupMiscToggle", "EmergencyHealToggle", "HealHpThresholdSlider",
		"LootRangeSlider", "LootDelaySlider", "CustomLootKeywordsInput",
	}) do
		assertEq(ui.controls[removedFlag], nil, "Removed loot control absent: " .. removedFlag)
	end

	-- Toggle v3 colors: OFF (Track=Field, Knob=SubText) -> ON (Track=Text, Knob=Accent)
	local kaToggle = ui.controls.KillAuraToggle
	assertEq(kaToggle.Track.BackgroundColor3.R, 8, "Toggle OFF track Field R=8")
	assertEq(kaToggle.Knob.BackgroundColor3.R, 125, "Toggle OFF knob SubText R=125")
	kaToggle:Set(true)
	assertEq(kaToggle.Track.BackgroundColor3.R, 232, "Toggle ON track Text R=232")
	assertEq(kaToggle.Knob.BackgroundColor3.R, 0, "Toggle ON knob Accent R=0")
	assertEq(kaToggle.Knob.BackgroundColor3.G, 150, "Toggle ON knob Accent G=150")

	-- Sub-tab memory across page switches
	local combatRow = ui.subTabBar:FindFirstChild("SubTabRow_Combat")
	local aimBtn = combatRow and combatRow:FindFirstChild("SubTab_Aim & Weapon")
	assertTrue(aimBtn ~= nil, "Aim & Weapon sub-tab button exists")
	aimBtn.MouseButton1Click:Fire()
	assertEq(overviewScroll.Visible, false, "Overview hidden after switching sub-tab")
	assertEq(aimScroll.Visible, true, "Aim & Weapon visible after click")

	local lootNavBtn = ui.navList:FindFirstChild("PageBtn_Loot")
	local combatNavBtn = ui.navList:FindFirstChild("PageBtn_Combat")
	assertTrue(lootNavBtn ~= nil and combatNavBtn ~= nil, "Sidebar page buttons exist")
	lootNavBtn.MouseButton1Click:Fire()
	assertEq(ui.pageTitleLabel.Text, "Loot", "Right header title tracks Loot page")
	assertEq(lootScroll.Visible, true, "Loot starts on Looting sub-tab")
	assertEq(aimScroll.Visible, false, "Combat Aim & Weapon hidden while on Loot")

	combatNavBtn.MouseButton1Click:Fire()
	assertEq(ui.pageTitleLabel.Text, "Combat", "Right header title back to Combat")
	assertEq(aimScroll.Visible, true, "Combat remembers Aim & Weapon sub-tab when revisited")
	assertEq(overviewScroll.Visible, false, "Combat Overview stays hidden on return")

	-- Responsive Narrow Mode: 440x600 viewport -> winWidth=400, sidebar=120, 1 column
	local narrowEnv = resetWorldAndRun({ viewportSize = Vector2.new(440, 600) })
	local nUi = narrowEnv.uiState
	assertEq(nUi.layout.winWidth, 400, "Narrow width 440-40=400")
	assertEq(nUi.layout.isWide, false, "Narrow mode detected (<560)")
	assertEq(nUi.layout.sidebarWidth, 120, "Narrow sidebar width 120")
	assertEq(nUi.layout.numCols, 1, "Narrow mode forces 1 column")
	local narrowOverview = nUi.contentContainer:FindFirstChild("TabScroll_Combat_Overview")
	assertTrue(narrowOverview:FindFirstChild("Column2") == nil, "Narrow mode omits Column2")
	local col1 = narrowOverview:FindFirstChild("Column1")
	assertTrue(col1:FindFirstChild("Card_Kill Aura") ~= nil, "Column 2 cards fallback into Column1 in narrow mode")
end

-- Suite 1C: Window Controls, Minimize (52px), Keybind Capture & Step/Integer Sliders
do
	local env = resetWorldAndRun()
	local ui = env.uiState

	-- RightShift toggles MainWindow.Visible
	assertEq(ui.mainWindow.Visible, true, "Menu starts visible")
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.RightShift }, false)
	assertEq(ui.mainWindow.Visible, false, "RightShift hides menu")
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.RightShift }, false)
	assertEq(ui.mainWindow.Visible, true, "RightShift shows menu")

	-- Minimize button shrinks to 680x52 (header height) and restores to 680x420
	ui.minimizeBtn.MouseButton1Click:Fire()
	assertEq(ui.mainWindow.Size.X.Offset, 680, "Minimized width 680")
	assertEq(ui.mainWindow.Size.Y.Offset, 52, "Minimized height 52")
	assertEq(ui.navList.Visible, false, "NavList hidden when minimized")
	assertEq(ui.subTabBar.Visible, false, "SubTabBar hidden when minimized")
	assertEq(ui.contentContainer.Visible, false, "Content hidden when minimized")
	ui.minimizeBtn.MouseButton1Click:Fire()
	assertEq(ui.mainWindow.Size.Y.Offset, 420, "Restored height 420")
	assertEq(ui.navList.Visible, true, "NavList visible when restored")
	assertEq(ui.subTabBar.Visible, true, "SubTabBar visible when restored")
	assertEq(ui.contentContainer.Visible, true, "Content visible when restored")

	-- Keybind capture isolation + Escape cancel + Rebind
	local kb = ui.controls.KillAuraKeybind
	assertEq(kb.Button.Size.X.Offset, 104, "Keybind button width 104")
	assertEq(kb.Button.Size.Y.Offset, 24, "Keybind button height 24")
	kb.Button.MouseButton1Click:Fire()
	assertEq(kb.Button.Text, "Press a key...", "Keybind shows Press a key...")

	-- While capturing, RightShift must NOT toggle menu visibility
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.RightShift }, false)
	assertEq(ui.mainWindow.Visible, true, "Menu toggle suppressed during keybind capture")
	kb:Set("F")
	kb.Button.MouseButton1Click:Fire()
	assertEq(kb.Button.Text, "Press a key...", "Re-entered capture")
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false)
	assertEq(kb.Button.Text, "F", "Escape cancelled capture and restored F")

	-- Rebind to K and trigger K
	kb.Button.MouseButton1Click:Fire()
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.K }, false)
	assertEq(kb.Button.Text, "K", "Rebound keybind to K")
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.K }, false)
	assertEq(ui.controls.KillAuraToggle.Value, true, "Pressing K toggled Kill Aura ON")

	-- Slider step snapping + integer rounding + 12px knob
	assertEq(ui.controls.KillAuraDelaySlider.Knob.Size.X.Offset, 12, "Slider knob size 12x12")
	ui.controls.KillAuraDelaySlider:Set(172)
	assertEq(ui.controls.KillAuraDelaySlider:Get(), 150, "KillAuraDelaySlider snapped 172 to 150 (step 50)")
	ui.controls.KillAuraDelaySlider:Set(176)
	assertEq(ui.controls.KillAuraDelaySlider:Get(), 200, "KillAuraDelaySlider snapped 176 to 200 (step 50)")
	ui.controls.AimSmoothnessSlider:Set(7)
	assertEq(ui.controls.AimSmoothnessSlider:Get(), 7, "AimSmoothnessSlider set to 7 (1-20 step 1)")
	ui.controls.AimSmoothnessSlider:Set(25)
	assertEq(ui.controls.AimSmoothnessSlider:Get(), 20, "AimSmoothnessSlider clamped to 20")
	ui.controls.AimFovSlider:Set(172)
	assertEq(ui.controls.AimFovSlider:Get(), 170, "AimFovSlider snapped 172 to 170 (step 5)")
	ui.controls.HitChanceSlider:Set(47)
	assertEq(ui.controls.HitChanceSlider:Get(), 45, "HitChanceSlider snapped 47 to 45 (step 5)")
	ui.controls.KillAuraRangeSlider:Set(64.7)
	assertEq(ui.controls.KillAuraRangeSlider:Get(), 65, "KillAuraRangeSlider rounded to integer 65 (step 1)")

	-- CloseButton (X) triggers fullCleanup()
	ui.closeBtn.MouseButton1Click:Fire()
	assertEq(ui.screenGui.Parent, nil, "Close button destroyed UIScreenGui")
	assertEq(ui.notifGui.Parent, nil, "Close button destroyed NotifScreenGui")
	assertEq(env.userInputSvc.InputBegan.CountConnected(), 0, "Close button disconnected InputBegan")
end

-- Suite 1D: MenuUI_v3 Notification Stack (Max 5, v3 Args, Background Symbol) & Auto JSON Config
do
	local sharedFiles = {}
	local env = resetWorldAndRun({ mockFiles = sharedFiles })
	local ui = env.uiState

	local notifContainer = ui.notifGui:FindFirstChild("NotifContainer")
	assertTrue(notifContainer ~= nil, "NotifContainer exists")
	assertEq(notifContainer.AnchorPoint.X, 1, "Default KananBawah AnchorPoint.X=1")
	assertEq(notifContainer.AnchorPoint.Y, 1, "Default KananBawah AnchorPoint.Y=1")
	assertEq(notifContainer.Position.X.Offset, -16, "Default KananBawah margin X=-16")
	assertEq(notifContainer.Position.Y.Offset, -16, "Default KananBawah margin Y=-16")

	-- Startup notification is already 1; send 5 via window:Notify(title, body, type, duration) -> total 6, capped at 5
	ui.window:Notify("Info Title", "Info body", "info", 4)
	ui.window:Notify("Success Title", "Success body", "sukses", 4)
	ui.window:Notify("Warn Title", "Warn body", "peringatan", 4)
	ui.window:Notify("Error Title", "Error body", "error", 4)
	local fifthCard = ui.window:Notify("Overflow Title", "Overflow body", "info")
	assertTrue(fifthCard ~= nil, "Overflow card created with default 3s duration")

	local cardCount = 0
	for _, ch in ipairs(notifContainer:GetChildren()) do
		if ch.Name == "NotifCard" then
			cardCount = cardCount + 1
			assertEq(ch.Size.X.Offset, 290, "NotifCard width 290")
			assertEq(ch.Size.Y.Offset, 66, "NotifCard height 66")
			assertEq(ch.BackgroundColor3.R, 15, "NotifCard Card R=15")
			local iconSym = ch:FindFirstChild("TypeIcon"):FindFirstChild("IconSymbol")
			assertEq(iconSym.TextColor3.R, 10, "Notif symbol color Background R=10")
			assertEq(iconSym.TextColor3.G, 22, "Notif symbol color Background G=22")
			assertEq(iconSym.TextColor3.B, 34, "Notif symbol color Background B=34")
		end
	end
	assertEq(cardCount, 5, "Notification stack capped at max 5")

	-- Close button "x" (22x22) dismisses a notification card
	local sampleCard = notifContainer:FindFirstChild("NotifCard")
	local xBtn = sampleCard and sampleCard:FindFirstChild("CloseNotifButton")
	assertTrue(xBtn ~= nil, "CloseNotifButton exists")
	assertEq(xBtn.Size.X.Offset, 22, "CloseNotifButton width 22")
	assertEq(xBtn.Size.Y.Offset, 22, "CloseNotifButton height 22")
	xBtn.MouseButton1Click:Fire()
	local afterCloseCount = 0
	for _, ch in ipairs(notifContainer:GetChildren()) do
		if ch.Name == "NotifCard" then
			afterCloseCount = afterCloseCount + 1
		end
	end
	assertEq(afterCloseCount, 4, "Clicking x closed notification card")

	-- Auto JSON Config Save -> Reload on fresh world
	ui.controls.KillAuraToggle:Set(true)
	ui.controls.KillAuraRangeSlider:Set(65)
	assertTrue(type(sharedFiles["BlackoutRevivalAuto/MainConfig.json"]) == "string", "MainConfig.json written on change")

	local env2 = resetWorldAndRun({ mockFiles = sharedFiles })
	assertEq(env2.uiState.controls.KillAuraToggle.Value, true, "Reloaded KillAuraToggle=true from JSON config")
	assertEq(env2.uiState.controls.KillAuraRangeSlider:Get(), 65, "Reloaded KillAuraRangeSlider=65 from JSON config")
end

-- Suite 3: Blackout Revival Zombie Filtering & Folder Override
do
	local env = resetWorldAndRun()
	-- Teammate in Workspace.Chars
	local teammate = env.makeInstance("Model", "kazxtem", env.charsFolder)
	env.makeInstance("Part", "HumanoidRootPart", teammate).Position = Vector3.new(0, 3, -5)
	env.makeInstance("Humanoid", "Humanoid", teammate)

	-- Shop merchant in Workspace.Shops
	local shopMdl = env.makeInstance("Model", "Shop", env.shopsFolder)
	env.makeInstance("Part", "HumanoidRootPart", shopMdl).Position = Vector3.new(0, 3, -6)
	env.makeInstance("Humanoid", "Humanoid", shopMdl)
	env.addTag(shopMdl, "Merchants")

	-- Dead zombie
	local deadZ, deadHum = spawnZombie(env, "DeadWraith", Vector3.new(0, 3, -7), 100)
	deadHum.Health = 0

	-- Valid Nightbound Wraith
	local wraith = spawnZombie(env, "Nightbound Wraith", Vector3.new(0, 3, -15), 100)

	env.uiState.controls.KillAuraToggle:Set(true)
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 1, "Attacked valid Nightbound Wraith")
	assertTrue(string.find(env.uiState.controls["Status & Stats"].Content, "Nightbound Wraith", 1, true) ~= nil, "Targeted Nightbound Wraith, skipped teammate/merchant/dead")

	-- Test ZombieFolderInput override
	local zoneFolder = env.makeInstance("Folder", "CustomZone", Workspace)
	spawnZombie(env, "ZoneWraith", Vector3.new(0, 3, -12), 100, zoneFolder)
	env.uiState.controls.ZombieFolderInput:Set("CustomZone")
	env.advanceClock(1)
	env.stepTasks(1)
	assertTrue(string.find(env.uiState.controls["Status & Stats"].Content, "ZoneWraith", 1, true) ~= nil, "ZombieFolderInput override targeted ZoneWraith")
end

-- Suite 4: Kill Aura + Stud Range Slider (No Teleport)
do
	local env = resetWorldAndRun()
	local startPos = Vector3.new(env.hrp.Position.X, env.hrp.Position.Y, env.hrp.Position.Z)
	spawnZombie(env, "NearWraith", Vector3.new(0, 3, -15), 100)
	local farZ, farHum = spawnZombie(env, "FarWraith", Vector3.new(0, 3, -40), 100)

	env.uiState.controls.KillAuraRangeSlider:Set(25)
	env.uiState.controls.KillAuraToggle:Set(true)
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 1, "Hit NearWraith within 25 studs")
	assertEq(env.hrp.Position.Z, startPos.Z, "Kill Aura never teleports player")

	-- Kill NearWraith so only FarWraith (40 studs) remains
	local nearZ = env.customNpcs:FindFirstChild("NearWraith")
	nearZ:FindFirstChildOfClass("Humanoid").Health = 0

	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 1, "Ignored FarWraith at 40 studs when range=25")

	env.uiState.controls.KillAuraRangeSlider:Set(50)
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 2, "Hit FarWraith after KillAuraRangeSlider set to 50")
	assertEq(farHum.Health, 100, "Mock did not mutate enemy HP directly")
	assertTrue(farZ ~= nil, "FarWraith reference valid")
end

-- Suite 4B: Blackout Revival Melee Remote Kill Aura Contract
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance
	local startX, startZ = env.hrp.Position.X, env.hrp.Position.Z

	local meleeStorage = mk("Folder", "MeleeStorage", env.replicatedStorage)
	local meleeEvents = mk("Folder", "Events", meleeStorage)
	local swingCalls = {}
	local hitCalls = {}
	local swingReturnValue = { Animation = "rbxassetid://1", Speed = 1 }

	local swingRemote = mk("RemoteFunction", "Swing", meleeEvents)
	swingRemote.InvokeServer = function(_, a1, a2, a3)
		table.insert(swingCalls, { a1 = a1, a2 = a2, a3 = a3 })
		return swingReturnValue
	end

	local hitRemote = mk("RemoteEvent", "Hit", meleeEvents)
	hitRemote.FireServer = function(_, part, pos)
		table.insert(hitCalls, { part = part, pos = pos })
	end

	local serverMelee = mk("Model", "ServerMeleeModel", env.char)
	local _, _, z1Head = spawnZombie(env, "Wraith_A", Vector3.new(0, 3, -10), 100)
	local _, _, z2Head = spawnZombie(env, "Wraith_B", Vector3.new(0, 3, -20), 100)
	spawnZombie(env, "Wraith_Far", Vector3.new(0, 3, -45), 100)

	local wraithA = env.customNpcs:FindFirstChild("Wraith_A")

	-- 1 & 2 & 3: Swing receives (nil, nil, nearestWraith), Hit fires for both within 25 studs, 0 teleport
	env.uiState.controls.KillAuraRangeSlider:Set(25)
	env.uiState.controls.KillAuraMultiTargetToggle:Set(true)
	env.uiState.controls.KillAuraToggle:Set(true)
	env.advanceClock(1)
	env.stepTasks(1)

	assertEq(#swingCalls, 1, "Swing invoked once")
	assertEq(swingCalls[1].a1, nil, "Swing arg1 nil")
	assertEq(swingCalls[1].a2, nil, "Swing arg2 nil")
	assertEq(swingCalls[1].a3, wraithA, "Swing arg3 is nearest zombie model")
	assertEq(#hitCalls, 2, "Hit fired for both zombies inside 25 studs (far 45-stud ignored)")
	assertEq(hitCalls[1].part, z1Head, "Hit 1 targeted Wraith_A Head")
	assertEq(hitCalls[1].pos.Z, z1Head.Position.Z, "Hit 1 passed Head position")
	assertEq(hitCalls[2].part, z2Head, "Hit 2 targeted Wraith_B Head")
	assertEq(env.hrp.Position.X, startX, "Melee Kill Aura never teleports X")
	assertEq(env.hrp.Position.Z, startZ, "Melee Kill Aura never teleports Z")
	assertEq(env.getMouseClicks(), 0, "Melee remote path did not fire mouse1click")

	-- 4: Multi-target OFF fires only 1 Hit
	env.uiState.controls.KillAuraMultiTargetToggle:Set(false)
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(#swingCalls, 2, "Swing invoked second time")
	assertEq(#hitCalls, 3, "Single-target melee fired only 1 additional Hit")

	-- 5: Refused Swing (returns nil) -> 0 Hit + 0.25s backoff
	swingReturnValue = nil
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(#swingCalls, 3, "Swing invoked on refusal test")
	assertEq(#hitCalls, 3, "Zero Hit calls when Swing refused")

	env.advanceClock(0.20)
	env.stepTasks(1)
	assertEq(#swingCalls, 3, "0.25s backoff blocked immediate re-swing at +0.20s")

	swingReturnValue = { Animation = "rbxassetid://1", Speed = 1 }
	env.advanceClock(0.10)
	env.stepTasks(1)
	assertEq(#swingCalls, 4, "Swing resumed after 0.25s backoff expired")
	assertEq(#hitCalls, 4, "Hit resumed after backoff")

	-- 6: Character state guards (Sliding, Blocking, ZL, Stunned)
	for _, guardAttr in ipairs({ "Sliding", "Blocking", "ZL", "Stunned" }) do
		env.char:SetAttribute(guardAttr, true)
		env.advanceClock(1)
		env.stepTasks(1)
		assertEq(#swingCalls, 4, guardAttr .. "=true blocked Melee Swing")
		env.char:SetAttribute(guardAttr, false)
	end

	-- 7: Mode switching when ServerMeleeModel removed
	serverMelee:Destroy()
	env.uiState.controls.KillAuraModeDropdown:Set({ "Melee Remote Only" })
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 0, "Melee Remote Only does not fall back to mouse1click")

	env.uiState.controls.KillAuraModeDropdown:Set({ "Auto (Melee Remote + Gun Click)" })
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 1, "Auto mode falls back to mouse1click when no melee equipped")
end

-- Suite 5: Aim Modes (Silent Aim, Aimbot Hold RMB, Aimbot Always), WallCheck, Include AI, BlockAimAssist, Priority, Part
do
	local env = resetWorldAndRun()
	local _, _, zHead = spawnZombie(env, "TargetWraith", Vector3.new(4, 5, -20), 100)

	-- Silent Aim mode: never moves camera
	env.uiState.controls.AutoAimToggle:Set(true)
	local initialLookX = env.camera.CFrame.LookVector.X
	env.runSvc.RenderStepped:Fire(0.016)
	assertNear(env.camera.CFrame.LookVector.X, initialLookX, 0.001, "Silent Aim never moves camera")

	-- Aimbot (Hold RMB) mode: should NOT aim until RMB held
	env.uiState.controls.AutoAimModeDropdown:Set({ "Aimbot (Hold RMB)" })
	env.uiState.controls.AimSmoothnessSlider:Set(1)
	env.runSvc.RenderStepped:Fire(0.016)
	assertNear(env.camera.CFrame.LookVector.X, initialLookX, 0.001, "No aim before RMB pressed")

	env.userInputSvc.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton2 }, false)
	env.runSvc.RenderStepped:Fire(0.016)
	local expectedDir = (zHead.Position - env.camera.CFrame.Position).Unit
	assertNear(env.camera.CFrame.LookVector.X, expectedDir.X, 0.02, "Aimed at TargetWraith Head while RMB held")
	env.userInputSvc.InputEnded:Fire({ UserInputType = Enum.UserInputType.MouseButton2 })

	-- WallCheck blocking (default is OFF, enable explicitly to test occlusion)
	env.uiState.controls.AutoAimModeDropdown:Set({ "Aimbot (Always)" })
	env.uiState.controls.WallCheckToggle:Set(true)
	env.camera.CFrame = CFrame.lookAt(Vector3.new(0, 5, 0), Vector3.new(0, 5, -10))
	env.setRaycastBlocker(function()
		return { Instance = env.makeInstance("Part", "Wall", Workspace) }
	end)
	env.runSvc.RenderStepped:Fire(0.016)
	assertNear(env.camera.CFrame.LookVector.X, 0, 0.001, "WallCheck blocked occluded zombie")
	env.setRaycastBlocker(nil)
	env.uiState.controls.WallCheckToggle:Set(false)

	-- BlockAimAssist tag
	local targetMdl = env.customNpcs:FindFirstChild("TargetWraith")
	env.addTag(targetMdl, "BlockAimAssist")
	env.runSvc.RenderStepped:Fire(0.016)
	assertNear(env.camera.CFrame.LookVector.X, 0, 0.001, "Respect BlockAimAssist skipped tagged zombie")

	-- TargetPriority Lowest HP & Torso part (both inside 150px FOV)
	local lowHpZ, _, _, lowZhrp = spawnZombie(env, "LowHpWraith", Vector3.new(-3, 5, -25), 100)
	lowHpZ:FindFirstChildOfClass("Humanoid").Health = 15
	local highHpZ = spawnZombie(env, "HighHpWraith", Vector3.new(3, 5, -18), 100)
	assertTrue(highHpZ ~= nil, "HighHpWraith spawned")

	env.uiState.controls.TargetPriorityDropdown:Set({ "Lowest HP" })
	env.uiState.controls.AimPartDropdown:Set({ "Torso" })
	env.runSvc.RenderStepped:Fire(0.016)
	local lowTorsoDir = (lowZhrp.Position - env.camera.CFrame.Position).Unit
	assertTrue(env.camera.CFrame.LookVector.X < -0.05 and math.abs(env.camera.CFrame.LookVector.X - lowTorsoDir.X) < 0.05, "Prioritized Lowest HP & aimed Torso")

	-- Include AI OFF skips NPCs while still targeting enemy Players in Chars
	env.camera.CFrame = CFrame.lookAt(Vector3.new(0, 5, 0), Vector3.new(0, 5, -10))
	env.uiState.controls.IncludeAIToggle:Set(false)
	env.runSvc.RenderStepped:Fire(0.016)
	assertNear(env.camera.CFrame.LookVector.X, 0, 0.001, "Include AI OFF skipped NPCs")

	local _, _, enemyHead = env.addMockPlayer("EnemyHunter", 202, Vector3.new(3, 5, -20))
	env.uiState.controls.AimPartDropdown:Set({ "Head" })
	env.runSvc.RenderStepped:Fire(0.016)
	local enemyDir = (enemyHead.Position - env.camera.CFrame.Position).Unit
	assertNear(env.camera.CFrame.LookVector.X, enemyDir.X, 0.02, "Include AI OFF still aimed at enemy Player in Chars")
end

-- Suite 5B: Silent Aim (BulletHandler.Fire), Always Hit, Hit Chance, Max Distance & Random Bone
do
	local env = resetWorldAndRun()
	local _, _, enemyHead, enemyHrp = env.addMockPlayer("RivalPlayer", 301, Vector3.new(4, 5, -25))
	env.uiState.controls.AutoAimToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)

	local origin = Vector3.new(0, 5, 0)
	local wrongDir = Vector3.new(0, 0, -1)
	local origFiring = { Gravity = 1.5, Velocity = 300 }
	local origSettings = { Firing = origFiring }
	local onHitDirectCount = 0
	local origConfig = {
		Player = env.localPlayer,
		Settings = origSettings,
		Events = {
			OnHit = function(part, _, userData)
				onHitDirectCount = onHitDirectCount + 1
				env.gunHitRemote:FireServer(part, userData.BulletID)
			end,
		},
	}

	-- Always Hit = OFF: redirects direction & injects Gravity=0 + TargetInformation on cloned config
	env.bulletHandlerMod._mockModule:Fire(origin, wrongDir, 10, 501, origConfig)
	assertEq(#env.bulletFireCalls, 1, "BulletHandler.Fire forwarded call")
	local call1 = env.bulletFireCalls[1]
	local expectedDir = (enemyHead.Position - origin).Unit
	assertNear(call1.direction.X, expectedDir.X, 0.01, "Silent Aim redirected direction X on-point")
	assertNear(call1.direction.Y, expectedDir.Y, 0.01, "Silent Aim redirected direction Y on-point")
	assertEq(call1.config.Settings.Firing.Gravity, 0, "Silent Aim zeroed Gravity on cloned config")
	assertEq(call1.config.TargetInformation.Object, enemyHead, "TargetInformation Object set to target Head")
	assertEq(call1.config.TargetInformation.Lerp.Min, 1, "TargetInformation Lerp Min=1")
	assertEq(call1.config.TargetInformation.Lerp.Max, 1, "TargetInformation Lerp Max=1")
	assertNear(origFiring.Gravity, 1.5, 0.001, "Original Firing.Gravity unmutated")
	assertEq(origConfig.TargetInformation, nil, "Original caller config unmutated")
	assertEq(#env.gunHitCalls, 0, "Always Hit OFF defers hit to FastCast Events.OnHit")
	assertTrue(type(call1.config.Events.OnHit) == "function", "Always Hit OFF preserves Events.OnHit")

	-- Always Hit = ON: triggers Events.OnHit immediately and clears cloned Events to avoid double hit
	env.uiState.controls.AlwaysHitToggle:Set(true)
	env.bulletHandlerMod._mockModule:Fire(origin, wrongDir, 11, 502, origConfig)
	assertEq(onHitDirectCount, 1, "Always Hit invoked OnHit immediately")
	assertEq(#env.gunHitCalls, 1, "GunStorage.Events.Hit fired once")
	assertEq(env.gunHitCalls[1].part, enemyHead, "Always Hit reported enemy Head")
	assertEq(env.gunHitCalls[1].bulletId, 502, "Always Hit reported BulletID 502")
	assertEq(env.bulletFireCalls[2].config.Events.OnHit, nil, "Always Hit cleared cloned Events to avoid double-hit")

	-- Hit Chance = 0%: skips silent redirection and Always Hit
	env.uiState.controls.HitChanceSlider:Set(0)
	env.bulletHandlerMod._mockModule:Fire(origin, wrongDir, 12, 503, origConfig)
	assertNear(env.bulletFireCalls[3].direction.X, 0, 0.001, "Hit Chance 0% kept original wrongDir")
	assertEq(#env.gunHitCalls, 1, "Hit Chance 0% skipped Always Hit")

	-- Max Targeting Distance filter
	env.uiState.controls.HitChanceSlider:Set(100)
	env.uiState.controls.AlwaysHitToggle:Set(false)
	env.uiState.controls.MaxTargetDistanceSlider:Set(50)
	local _, farMdl, farHead = env.addMockPlayer("FarPlayer", 302, Vector3.new(2, 5, -90))
	enemyHrp.Position = Vector3.new(4, 5, -90)
	enemyHead.Position = Vector3.new(4, 6.5, -90)
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(origin, wrongDir, 13, 504, origConfig)
	assertEq(env.bulletFireCalls[4].config.TargetInformation, nil, "Targets beyond MaxDistance 50 ignored")
	farMdl:Destroy()
	enemyHrp.Position = Vector3.new(4, 5, -25)
	enemyHead.Position = Vector3.new(4, 6.5, -25)

	-- Targeted Bones = Random selects valid body part
	env.uiState.controls.MaxTargetDistanceSlider:Set(200)
	env.uiState.controls.AimPartDropdown:Set({ "Random" })
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(origin, wrongDir, 14, 505, origConfig)
	local randObj = env.bulletFireCalls[5].config.TargetInformation and env.bulletFireCalls[5].config.TargetInformation.Object
	assertTrue(randObj ~= nil and (randObj.Name == "Head" or randObj.Name == "Torso" or randObj.Name == "UpperTorso" or randObj.Name == "HumanoidRootPart"), "Random bone selected valid limb")
	assertTrue(farHead ~= nil, "FarPlayer created cleanly")
end

-- Suite 5C: FOV Overlay (Position, Size, Auto Adjust, Filled/Outline, Effects Highlight, Colors)
do
	local env = resetWorldAndRun()
	local ui = env.uiState
	assertTrue(ui.fovGui ~= nil and ui.fovCircle ~= nil and ui.fovStroke ~= nil, "FOV UI created")
	assertEq(ui.fovCircle.Visible, true, "FOV Circle starts visible")
	assertEq(ui.fovCircle.Size.X.Offset, 300, "Initial FOV diameter 300 (radius 150)")
	assertEq(ui.fovStroke.Enabled, true, "FOV Outline starts enabled")
	assertEq(ui.fovStroke.Thickness, 2, "FOV Thickness starts 2px")
	assertNear(ui.fovCircle.BackgroundTransparency, 0.8, 0.01, "FOV 20% opacity -> BackgroundTransparency 0.8")
	assertEq(ui.fovStroke.Color.B, 220, "Default FOV Color Ocean Blue B=220")

	-- Mouse follow when FOV Lock Center = false vs centered when true
	env.setMouseLocation(Vector2.new(420, 310))
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(ui.fovCircle.Position.X.Offset, 420, "FOV follows mouse X=420")
	assertEq(ui.fovCircle.Position.Y.Offset, 310, "FOV follows mouse Y=310")

	ui.controls.FovLockCenterToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(ui.fovCircle.Position.X.Offset, 960, "FOV Lock Center X=960")
	assertEq(ui.fovCircle.Position.Y.Offset, 540, "FOV Lock Center Y=540")

	-- FOV Auto Adjust scales with 90 / FieldOfView
	env.camera.FieldOfView = 45
	ui.controls.FovAutoAdjustToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(ui.fovCircle.Size.X.Offset, 600, "FOV Auto Adjust scaled 45deg FOV to 600px diameter")
	ui.controls.FovAutoAdjustToggle:Set(false)
	env.camera.FieldOfView = 90

	-- Visual controls: Color, Transparency, Thickness, Size, Filled, Outline, Enabled
	ui.controls.FovColorDropdown:Set("Purple")
	assertEq(ui.fovStroke.Color.R, 145, "FOV Color Purple R=145")
	ui.controls.FovTransparencySlider:Set(50)
	assertNear(ui.fovCircle.BackgroundTransparency, 0.5, 0.01, "FOV 50% -> BackgroundTransparency 0.5")
	ui.controls.FovThicknessSlider:Set(5)
	assertEq(ui.fovStroke.Thickness, 5, "FOV Thickness updated to 5")
	ui.controls.AimFovSlider:Set(100)
	assertEq(ui.fovCircle.Size.X.Offset, 200, "FOV Size 100 -> diameter 200")
	ui.controls.FovFilledToggle:Set(false)
	assertEq(ui.fovCircle.BackgroundTransparency, 1, "FOV Filled OFF -> BackgroundTransparency 1")
	ui.controls.FovOutlineToggle:Set(false)
	assertEq(ui.fovStroke.Enabled, false, "FOV Outline OFF disables stroke")

	-- FOV Effects highlights ring Danger color when target locked inside FOV
	ui.controls.FovOutlineToggle:Set(true)
	spawnZombie(env, "FovTarget", Vector3.new(2, 5, -20), 100)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(ui.fovStroke.Color.R, 235, "FOV Effects turns stroke Danger R=235 on target lock")
	assertEq(ui.fovStroke.Color.G, 80, "FOV Effects turns stroke Danger G=80 on target lock")

	ui.controls.FovEnabledToggle:Set(false)
	assertEq(ui.fovCircle.Visible, false, "FOV Enabled OFF hides circle")
end

-- Suite 5D: Whitelister, PlayerAdded/PlayerRemoving, Friends Cache, Team/Party/RushPVE
do
	local env = resetWorldAndRun()
	local ui = env.uiState
	ui.controls.AutoAimToggle:Set(true)
	ui.controls.IncludeAIToggle:Set(false)

	-- Dynamic PlayerAdded updates dropdown options
	local bob = env.addMockPlayer("EnemyBob", 401, Vector3.new(3, 5, -20))
	local hasBobOpt = false
	for _, opt in ipairs(ui.controls.WhitelistPlayersDropdown.Options) do
		if opt == "EnemyBob" then hasBobOpt = true end
	end
	assertTrue(hasBobOpt, "PlayerAdded populated WhitelistPlayersDropdown with EnemyBob")

	-- Before whitelisting: Silent Aim locks EnemyBob
	env.runSvc.RenderStepped:Fire(0.016)
	local cfg = { Player = env.localPlayer, Settings = { Firing = { Gravity = 1 } }, Events = {} }
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 1, 601, cfg)
	assertTrue(env.bulletFireCalls[1].config.TargetInformation ~= nil, "Targets EnemyBob before whitelist")

	-- Select EnemyBob in dropdown -> whitelisted & skipped
	ui.controls.WhitelistPlayersDropdown:Set("EnemyBob")
	assertEq(ui.controls["Whitelisted Players"].Content, "Whitelisted: EnemyBob", "Status label shows EnemyBob")
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 2, 602, cfg)
	assertEq(env.bulletFireCalls[2].config.TargetInformation, nil, "Whitelisted EnemyBob skipped")

	-- Enable Whitelist = false -> EnemyBob targeted again
	ui.controls.WhitelistEnabledToggle:Set(false)
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 3, 603, cfg)
	assertTrue(env.bulletFireCalls[3].config.TargetInformation ~= nil, "Disabling whitelist targets EnemyBob again")
	ui.controls.WhitelistEnabledToggle:Set(true)

	-- Clear Whitelist button
	ui.controls["Clear Whitelist"].Callback()
	assertEq(ui.controls["Whitelisted Players"].Content, "Whitelisted: None", "Clear Whitelist resets label to None")

	-- Auto Whitelist Friends
	env.setFriend(401, true)
	ui.controls.AutoWhitelistFriendsToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 4, 604, cfg)
	assertEq(env.bulletFireCalls[4].config.TargetInformation, nil, "Auto Whitelist Friends skipped friend EnemyBob")
	ui.controls.AutoWhitelistFriendsToggle:Set(false)

	-- Team / PartyId / RushPVE teammate exclusion
	env.localPlayer.Team = "Alpha"
	bob.Team = "Alpha"
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 5, 605, cfg)
	assertEq(env.bulletFireCalls[5].config.TargetInformation, nil, "Same Team player excluded")
	bob.Team = "Bravo"

	env.localPlayer:SetAttribute("PartyId", "P99")
	bob:SetAttribute("PartyId", "P99")
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 6, 606, cfg)
	assertEq(env.bulletFireCalls[6].config.TargetInformation, nil, "Same PartyId player excluded")
	bob:SetAttribute("PartyId", "P00")

	Workspace:SetAttribute("RushPVE", true)
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 7, 607, cfg)
	assertEq(env.bulletFireCalls[7].config.TargetInformation, nil, "RushPVE co-op ally excluded")

	-- PlayerRemoving removes EnemyBob from dropdown options
	env.removeMockPlayer(bob)
	local stillHasBob = false
	for _, opt in ipairs(ui.controls.WhitelistPlayersDropdown.Options) do
		if opt == "EnemyBob" then stillHasBob = true end
	end
	assertEq(stillHasBob, false, "PlayerRemoving cleared EnemyBob from WhitelistPlayersDropdown")
end

-- Suite 6: Straight Bullet (GunCache + Dynamic Add + Full Restore)
do
	local env = resetWorldAndRun()
	local s = env.judgeSettings._mockModule

	env.uiState.controls.AutoAimToggle:Set(true)
	env.uiState.controls.StraightBulletToggle:Set(true)
	assertEq(s.Spread, 0, "Spread zeroed")
	assertEq(s.MaxSpread, 0, "MaxSpread zeroed")
	assertEq(s.Recoil, 0, "Recoil zeroed")
	assertEq(s.BulletDrop, 0, "BulletDrop zeroed")
	assertEq(s.CameraShake, 0, "CameraShake zeroed")
	assertEq(s.RecoilProfile.Vertical, 0, "Nested RecoilProfile.Vertical zeroed")
	assertEq(s.RecoilProfile.Horizontal, 0, "Nested RecoilProfile.Horizontal zeroed")
	assertEq(s.Damage, 45, "Damage protected")
	assertEq(s.FireRate, 600, "FireRate protected")
	assertEq(s.MagSize, 12, "MagSize protected")

	-- Dynamically add AK47 module
	local akFolder = env.makeInstance("Folder", "AK47", env.gunUuid)
	local akSettings = env.makeInstance("ModuleScript", "Settings", akFolder)
	akSettings._mockModule = { Spread = 4.5, Recoil = 3.1, Damage = 34 }
	-- Re-fire DescendantAdded on gunCache since makeInstance fired on akFolder
	env.gunCache.DescendantAdded:Fire(akSettings)
	assertEq(akSettings._mockModule.Spread, 0, "Dynamic GunCache module Spread zeroed")
	assertEq(akSettings._mockModule.Damage, 34, "Dynamic GunCache module Damage protected")

	-- Toggle OFF -> 100% restore
	env.uiState.controls.StraightBulletToggle:Set(false)
	assertEq(s.Spread, 3.2, "Spread restored")
	assertEq(s.MaxSpread, 5.0, "MaxSpread restored")
	assertEq(s.Recoil, 2.4, "Recoil restored")
	assertEq(s.BulletDrop, 0.6, "BulletDrop restored")
	assertEq(s.CameraShake, 1.1, "CameraShake restored")
	assertEq(s.RecoilProfile.Vertical, 1.5, "Nested Vertical restored")
	assertEq(s.RecoilProfile.Horizontal, 0.8, "Nested Horizontal restored")
	assertEq(akSettings._mockModule.Spread, 4.5, "AK47 Spread restored")
end

-- Suite 7B: Instant Lockpick Contract (0 ms Lockpick + SafeUnlock)
do
	local env = resetWorldAndRun()
	local tbl = env.minigamesModule._mockModule

	-- Toggle OFF -> calls originals directly, 0 MinigameResult fired
	tbl.SafeUnlock(5, "SAFE_1")
	tbl.Lockpick(1.35, "LOCK_1")
	assertEq(env.getOrigSafeCalls(), 1, "Original SafeUnlock called when OFF")
	assertEq(env.getOrigLockCalls(), 1, "Original Lockpick called when OFF")
	assertEq(#env.minigameResults, 0, "Zero MinigameResult fired when OFF")

	-- Toggle ON -> immediate 0 ms synchronous win for both SafeUnlock & Lockpick
	env.uiState.controls.InstantLockpickToggle:Set(true)
	env.uiState.controls.AutoTakeLootToggle:Set(true)
	env.uiState.controls.InfiniteStaminaToggle:Set(true)

	local safeRes = tbl.SafeUnlock(5, "SAFE_2")
	assertEq(safeRes, true, "SafeUnlock returned true")
	assertEq(env.getOrigSafeCalls(), 1, "Original SafeUnlock bypassed when ON")
	assertEq(#env.minigameResults, 1, "MinigameResult fired for SafeUnlock")
	assertEq(env.minigameResults[1].token, "SAFE_2", "SafeUnlock passed token arg5")
	assertEq(env.minigameResults[1].won, true, "SafeUnlock passed won=true")

	local lockRes = tbl.Lockpick(1.35, "LOCK_2")
	assertEq(lockRes, true, "Lockpick returned true")
	assertEq(env.getOrigLockCalls(), 1, "Original Lockpick bypassed when ON")
	assertEq(#env.minigameResults, 2, "MinigameResult fired for Lockpick")
	assertEq(env.minigameResults[2].token, "LOCK_2", "Lockpick passed token arg19")
	assertEq(env.minigameResults[2].won, true, "Lockpick passed won=true")
	assertTrue(string.find(env.uiState.controls["Status & Stats"].Content, "Instant Lockpicks: 2", 1, true) ~= nil, "Status UI shows Instant Lockpicks: 2")

	-- Global Pause ON -> delegates to original
	env.uiState.controls.PauseKeybind.Callback()
	tbl.Lockpick(1.35, "LOCK_PAUSED")
	assertEq(env.getOrigLockCalls(), 2, "Paused mode delegates to original Lockpick")
	assertEq(#env.minigameResults, 2, "No MinigameResult fired while paused")
	env.uiState.controls.PauseKeybind.Callback()

	-- Toggle OFF -> restores exact original functions
	env.uiState.controls.InstantLockpickToggle:Set(false)
	assertEq(tbl.SafeUnlock, env.origSafe, "SafeUnlock restored on toggle OFF")
	assertEq(tbl.Lockpick, env.origLock, "Lockpick restored on toggle OFF")
end

-- Suite 8: Instant Interactions (ProximityPrompt HoldDuration=0 & Restore)
do
	local env = resetWorldAndRun()
	local p1 = env.makeInstance("ProximityPrompt", "OpenLootTable", env.makeInstance("Part", "Bag", Workspace))
	p1.HoldDuration = 0.75

	env.uiState.controls.InstantInteractionsToggle:Set(true)
	assertEq(p1.HoldDuration, 0, "Existing prompt HoldDuration zeroed")

	local p2 = env.makeInstance("ProximityPrompt", "OpenLootTable", env.makeInstance("Part", "Bag2", Workspace))
	assertEq(p2.HoldDuration, 0, "Dynamic prompt HoldDuration zeroed")

	env.uiState.controls.InstantInteractionsToggle:Set(false)
	assertEq(p1.HoldDuration, 0.75, "Prompt 1 HoldDuration restored")
	assertEq(p2.HoldDuration, 0.5, "Prompt 2 HoldDuration restored")
end

-- Suite 8B: Auto Take Loot (Events.Loot.LootObject Contract)
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance
	local startX, startZ = env.hrp.Position.X, env.hrp.Position.Z

	local containerPart = mk("Part", "LootContainer", env.lootFolder)
	containerPart.Position = Vector3.new(0, 3, -5)
	local lootTbl = mk("Folder", "LootTable", containerPart)
	lootTbl:SetAttribute("LootName", "Duffel Bag")
	lootTbl:SetAttribute("Cash", 500)
	lootTbl:SetAttribute("Valuables", 250)

	local medkit = mk("Folder", "Medkit", lootTbl)
	medkit:SetAttribute("LayoutOrder", 2)
	local bandage1 = mk("Folder", "Bandage", lootTbl)
	bandage1:SetAttribute("LayoutOrder", 1)
	local bandage2 = mk("Folder", "Bandage", lootTbl)
	bandage2:SetAttribute("LayoutOrder", 1)
	local lockedRifle = mk("Folder", "LockedRifle", lootTbl)
	lockedRifle:SetAttribute("LayoutOrder", 3)

	-- 1. Toggle OFF -> OnClientEvent records nothing
	env.lootObjectRemote.OnClientEvent:Fire(lootTbl)
	assertEq(#env.lootObjectCalls, 0, "Zero FireServer calls when AutoTakeLootToggle is OFF")

	-- 2. Toggle ON -> immediately claims open CurrentLootTable in LayoutOrder, deduplicating Stackable & skipping unmet requirements
	env.uiState.controls.AutoTakeLootToggle:Set(true)
	assertEq(#env.lootObjectCalls, 4, "Took Cash, Valuables, Bandage stack, and Medkit (skipped LockedRifle & duplicate stack)")
	assertEq(env.lootObjectCalls[1].table, lootTbl, "Call 1 passes lootTable")
	assertEq(env.lootObjectCalls[1].target, "Cash", "Call 1 claims Cash")
	assertEq(env.lootObjectCalls[2].target, "Valuables", "Call 2 claims Valuables")
	assertEq(env.lootObjectCalls[3].target.Name, "Bandage", "Call 3 claims sorted LayoutOrder=1 Bandage")
	assertEq(env.lootObjectCalls[3].fullStack, true, "Call 3 passes true for Stackable full-stack take")
	assertEq(env.lootObjectCalls[4].target, medkit, "Call 4 claims LayoutOrder=2 Medkit")
	assertEq(env.lootObjectCalls[4].fullStack, nil, "Non-stackable item omits 3rd arg")
	assertEq(env.hrp.Position.X, startX, "Auto Take Loot never teleports X")
	assertEq(env.hrp.Position.Z, startZ, "Auto Take Loot never teleports Z")
	assertTrue(string.find(env.uiState.controls["Status & Stats"].Content, "Loot Taken: 4", 1, true) ~= nil, "Status shows Loot Taken: 4")

	-- 3. Out-of-range container (> 10 studs) -> ignored
	local farPart = mk("Part", "FarContainer", env.lootFolder)
	farPart.Position = Vector3.new(0, 3, -25)
	local farTbl = mk("Folder", "FarLootTable", farPart)
	farTbl:SetAttribute("LootName", "Far Bag")
	farTbl:SetAttribute("Cash", 999)
	env.lootObjectRemote.OnClientEvent:Fire(farTbl)
	assertEq(#env.lootObjectCalls, 4, "Out-of-range (>10 studs) container skipped")

	-- 4. Global Pause ON -> ignored even when in range
	env.uiState.controls.PauseKeybind.Callback()
	env.lootObjectRemote.OnClientEvent:Fire(lootTbl)
	assertEq(#env.lootObjectCalls, 4, "Paused mode skips Auto Take Loot")
end

-- Suite 9: Fly & Noclip Lifecycle
do
	local env = resetWorldAndRun()

	-- Fly
	env.uiState.controls.FlySpeedSlider:Set(80)
	env.uiState.controls.FlyToggle:Set(true)
	assertTrue(env.hrp:FindFirstChild("BR_FlyVelocity") ~= nil, "BodyVelocity created")
	assertTrue(env.hrp:FindFirstChild("BR_FlyGyro") ~= nil, "BodyGyro created")
	assertEq(env.hum.PlatformStand, true, "PlatformStand enabled during Fly")

	env.userInputSvc.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode.W }, false)
	env.userInputSvc.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode.Space }, false)
	env.runSvc.RenderStepped:Fire(0.016)
	local bv = env.hrp:FindFirstChild("BR_FlyVelocity")
	assertNear(bv.Velocity.Magnitude, 80, 0.5, "Fly velocity matches FlySpeed")
	assertTrue(bv.Velocity.Y > 0, "Space moves upward")

	env.uiState.controls.FlyToggle:Set(false)
	assertEq(env.hrp:FindFirstChild("BR_FlyVelocity"), nil, "BodyVelocity destroyed on OFF")
	assertEq(env.hrp:FindFirstChild("BR_FlyGyro"), nil, "BodyGyro destroyed on OFF")
	assertEq(env.hum.PlatformStand, false, "PlatformStand reset on OFF")

	-- Noclip
	assertEq(env.hrp.CanCollide, true, "HRP starts CanCollide=true")
	assertEq(env.torso.CanCollide, false, "Torso starts CanCollide=false")
	env.uiState.controls.NoclipToggle:Set(true)
	env.runSvc.Stepped:Fire(0.016)
	assertEq(env.hrp.CanCollide, false, "HRP CanCollide=false during Noclip")
	env.uiState.controls.NoclipToggle:Set(false)
	assertEq(env.hrp.CanCollide, true, "HRP CanCollide restored to true")
	assertEq(env.torso.CanCollide, false, "Torso CanCollide preserved as false")
end

-- Suite 9B: Infinite Stamina (Player Storage Stamina Attribute + Signal + Stepped + Toggle OFF)
do
	local env = resetWorldAndRun()

	-- Toggle OFF -> Stamina drains normally
	env.storageFolder:SetAttribute("Stamina", 35)
	assertEq(env.storageFolder:GetAttribute("Stamina"), 35, "Stamina stays 35 when InfiniteStaminaToggle OFF")

	-- Toggle ON -> immediately clamps Stamina back to 100
	env.uiState.controls.InfiniteStaminaToggle:Set(true)
	assertEq(env.storageFolder:GetAttribute("Stamina"), 100, "Stamina immediately restored to 100 on toggle ON")

	-- Simulated server drain -> GetAttributeChangedSignal snaps back to 100 (never nil or < 100)
	env.storageFolder:SetAttribute("Stamina", 12)
	assertEq(env.storageFolder:GetAttribute("Stamina"), 100, "Stamina drain via SetAttribute immediately snapped to 100")

	-- Simulated raw/silent attribute mutation + Stepped -> Stepped clamps back to 100
	env.storageFolder.Attributes.Stamina = 5
	env.runSvc.Stepped:Fire(0.016)
	assertEq(env.storageFolder:GetAttribute("Stamina"), 100, "Stepped restored Stamina=100 after silent drop")

	-- Toggle OFF -> Stamina no longer forced
	env.uiState.controls.InfiniteStaminaToggle:Set(false)
	env.storageFolder:SetAttribute("Stamina", 40)
	env.runSvc.Stepped:Fire(0.016)
	assertEq(env.storageFolder:GetAttribute("Stamina"), 40, "Stamina drains normally after InfiniteStaminaToggle OFF")
end

-- Suite 10: ESP Cap (<= 25) & Empty Container Skip
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance

	-- 29 normal zombies + 1 Boss zombie
	for i = 1, 29 do
		spawnZombie(env, "Wraith_" .. tostring(i), Vector3.new(0, 3, -i * 2), 100)
	end
	local boss = spawnZombie(env, "NightboundBoss", Vector3.new(0, 3, -3), 500)
	env.addTag(boss, "BossHealthBar")

	-- 15 active loot bags (1 MedBox) + 5 empty already-looted bags
	for i = 1, 15 do
		local name = (i == 1) and "MedBox" or "DuffelBag"
		local bag = mk("Model", name, env.lootFolder)
		local base = mk("Part", "LootBase", bag)
		base.Position = Vector3.new(i, 3, 0)
		local p = mk("ProximityPrompt", "OpenLootTable", base)
		p.Enabled = true
		env.addTag(bag, "Loot")
	end
	local emptyBags = {}
	for i = 1, 5 do
		local eBag = mk("Model", "EmptyBag_" .. tostring(i), env.lootFolder)
		local base = mk("Part", "LootBase", eBag)
		base.Position = Vector3.new(0.5 * i, 3, 0)
		local p = mk("ProximityPrompt", "OpenLootTable", base)
		p.Enabled = false
		env.addTag(eBag, "Loot")
		table.insert(emptyBags, eBag)
	end

	env.uiState.controls.EspMasterToggle:Set(true)
	local activeCount = 0
	for _, hl in ipairs(createdHighlights) do
		if hl.Parent ~= nil then
			activeCount = activeCount + 1
		end
	end
	assertEq(activeCount, 25, "Active highlights strictly capped at 25")

	for _, eb in ipairs(emptyBags) do
		assertEq(eb:FindFirstChild("BR_Highlight"), nil, "Empty looted bag not highlighted")
	end

	local bossHl = boss:FindFirstChild("BR_Highlight")
	assertTrue(bossHl ~= nil and bossHl.FillColor.R == 200, "BossZombie got Boss highlight color")

	env.uiState.controls.EspMasterToggle:Set(false)
	local afterOffCount = 0
	for _, hl in ipairs(createdHighlights) do
		if hl.Parent ~= nil then
			afterOffCount = afterOffCount + 1
		end
	end
	assertEq(afterOffCount, 0, "All highlights cleared on ESP OFF")
end

-- Suite 10B: FPS Booster & Hide Snow/Foliage (Apply + Dynamic Spawn + Full Restore)
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance

	local emitter = mk("ParticleEmitter", "BloodVFX", Workspace)
	emitter.Enabled = true
	local light = mk("PointLight", "LampLight", Workspace)
	light.Enabled = true
	local mapPart = mk("Part", "BuildingWall", Workspace)
	mapPart.CastShadow = true

	local snowFolder = mk("Folder", "Snow", Workspace)
	local snowPart = mk("Part", "SnowBank", snowFolder)
	snowPart.Transparency = 0.2
	snowPart.CanCollide = true
	env.addTag(snowPart, "Snow")

	local leafPart = mk("Part", "Leaves", Workspace)
	leafPart.Transparency = 0
	env.addTag(leafPart, "Leaves")

	local extraTex = mk("Texture", "RoadSnowTex", Workspace)
	extraTex.Transparency = 0.1
	env.addTag(extraTex, "ExtraMapDetails")

	-- Enable FPS Booster (Safe)
	env.uiState.controls.FpsBoostToggle:Set(true)
	assertEq(env.lightingSvc.GlobalShadows, false, "GlobalShadows disabled")
	assertEq(env.bloomEffect.Enabled, false, "BloomEffect disabled")
	assertEq(emitter.Enabled, false, "ParticleEmitter disabled")
	assertEq(light.Enabled, false, "PointLight disabled")
	assertEq(mapPart.CastShadow, false, "BasePart CastShadow disabled")

	-- Dynamically spawned VFX while FPS Booster is ON
	local dynEmitter = mk("ParticleEmitter", "DynBlood", Workspace)
	assertEq(dynEmitter.Enabled, false, "Dynamic ParticleEmitter auto-disabled")

	-- Enable Hide Snow & Foliage
	env.uiState.controls.FpsHideClutterToggle:Set(true)
	assertEq(snowPart.Transparency, 1, "Snow part hidden via Transparency=1")
	assertEq(snowPart.CanCollide, true, "Snow part CanCollide untouched")
	assertEq(leafPart.Transparency, 1, "Leaves part hidden via Transparency=1")
	assertEq(extraTex.Transparency, 1, "ExtraMapDetails Texture hidden via Transparency=1")

	-- Toggle OFF -> 100% restore
	env.uiState.controls.FpsBoostToggle:Set(false)
	env.uiState.controls.FpsHideClutterToggle:Set(false)
	assertEq(env.lightingSvc.GlobalShadows, true, "GlobalShadows restored")
	assertEq(env.bloomEffect.Enabled, true, "BloomEffect restored")
	assertEq(emitter.Enabled, true, "ParticleEmitter restored")
	assertEq(dynEmitter.Enabled, true, "Dynamic ParticleEmitter restored")
	assertEq(light.Enabled, true, "PointLight restored")
	assertEq(mapPart.CastShadow, true, "BasePart CastShadow restored")
	assertNear(snowPart.Transparency, 0.2, 0.001, "Snow Transparency restored to 0.2")
	assertEq(leafPart.Transparency, 0, "Leaves Transparency restored to 0")
	assertNear(extraTex.Transparency, 0.1, 0.001, "ExtraMapDetails Texture Transparency restored to 0.1")
end

-- Suite 11: WalkSpeed, Anti-AFK, Keybinds & Discovery Scanners
do
	local env = resetWorldAndRun()

	-- WalkSpeed + CharacterAdded
	env.uiState.controls.WalkSpeedSlider:Set(32)
	assertEq(env.hum.WalkSpeed, 32, "WalkSpeed applied immediately")
	local newChar = env.makeInstance("Model", "TheGamingHI1", env.charsFolder)
	env.makeInstance("Part", "HumanoidRootPart", newChar)
	local newHum = env.makeInstance("Humanoid", "Humanoid", newChar)
	env.localPlayer.Character = newChar
	env.localPlayer.CharacterAdded:Fire(newChar)
	assertEq(newHum.WalkSpeed, 32, "WalkSpeed re-applied on CharacterAdded")

	-- Anti-AFK
	env.localPlayer.Idled:Fire()
	assertEq(env.getVirtualUserClicks(), 1, "Anti-AFK clicked on Idled")

	-- Keybinds
	env.uiState.controls.KillAuraKeybind.Callback()
	assertEq(env.uiState.controls.KillAuraToggle.Value, true, "Keybind F toggled Kill Aura ON")
	env.uiState.controls.PauseKeybind.Callback()
	local notifContainer = env.uiState.notifGui:FindFirstChild("NotifContainer")
	local notifCards = 0
	for _, ch in ipairs(notifContainer:GetChildren()) do
		if ch.Name == "NotifCard" then notifCards = notifCards + 1 end
	end
	assertTrue(notifCards >= 2, "Keybind G notified pause")
	env.uiState.controls.FlyKeybind.Callback()
	assertEq(env.uiState.controls.FlyToggle.Value, true, "Keybind X toggled Fly ON")

	-- Discovery Scanners
	local bag = env.makeInstance("Model", "DuffelBag", env.lootFolder)
	local base = env.makeInstance("Part", "LootBase", bag)
	env.makeInstance("ProximityPrompt", "OpenLootTable", base)
	env.uiState.controls["Debug Prompt Scanner"].Callback()
	assertTrue(string.find(env.getClipboard(), "LOOT_CONTAINER", 1, true) ~= nil, "Prompt scanner copied classified prompts")
	assertTrue(string.find(env.uiState.controls["Last Scan Result"].Content, "LOOT_CONTAINER", 1, true) ~= nil, "Prompt scanner updated paragraph")

	env.uiState.controls["Inspect GunCache & LootFrame"].Callback()
	assertTrue(string.find(env.getClipboard(), "Settings", 1, true) ~= nil, "GunCache inspector copied Settings")
	assertTrue(string.find(env.uiState.controls["Last Scan Result"].Content, "GunCache Modules: 1", 1, true) ~= nil, "GunCache inspector updated paragraph")
end

-- Suite 12: Full Cleanup Zero-Leak Verification
do
	local env = resetWorldAndRun()
	local p = env.makeInstance("ProximityPrompt", "OpenLootTable", env.makeInstance("Part", "Bag", Workspace))
	p.HoldDuration = 0.8
	spawnZombie(env, "Nightbound Wraith", Vector3.new(0, 3, -10), 100)

	-- Turn EVERYTHING ON before cleanup
	local snowCleanupPart = env.makeInstance("Part", "SnowCleanup", env.makeInstance("Folder", "Snow", Workspace))
	snowCleanupPart.Transparency = 0.3
	env.uiState.controls.AutoAimToggle:Set(true)
	env.uiState.controls.StraightBulletToggle:Set(true)
	env.uiState.controls.InstantInteractionsToggle:Set(true)
	env.uiState.controls.FlyToggle:Set(true)
	env.uiState.controls.NoclipToggle:Set(true)
	env.runSvc.Stepped:Fire(0.016)
	env.uiState.controls.WalkSpeedSlider:Set(44)
	env.uiState.controls.EspMasterToggle:Set(true)
	env.uiState.controls.FpsBoostToggle:Set(true)
	env.uiState.controls.FpsHideClutterToggle:Set(true)
	env.uiState.controls.InstantLockpickToggle:Set(true)
	env.uiState.controls.AutoTakeLootToggle:Set(true)
	env.uiState.controls.InfiniteStaminaToggle:Set(true)

	-- Trigger fullCleanup()
	env.uiState.controls["Delete GUI (Full Cleanup)"].Callback()

	assertEq(env.uiState.screenGui.Parent, nil, "UIScreenGui destroyed")
	assertEq(env.uiState.fovGui.Parent, nil, "FovScreenGui destroyed")
	assertEq(env.uiState.notifGui.Parent, nil, "NotifScreenGui destroyed")
	assertEq(env.bulletHandlerMod._mockModule.Fire, env.origBulletFire, "BulletHandler.Fire restored on cleanup")
	assertEq(env.hum.WalkSpeed, 16, "WalkSpeed reset to 16")
	assertEq(p.HoldDuration, 0.8, "Prompt HoldDuration restored")
	assertEq(env.judgeSettings._mockModule.Spread, 3.2, "GunCache Spread restored")
	assertEq(env.judgeSettings._mockModule.RecoilProfile.Vertical, 1.5, "GunCache nested Vertical restored")
	assertEq(env.minigamesModule._mockModule.SafeUnlock, env.origSafe, "SafeUnlock restored on cleanup")
	assertEq(env.minigamesModule._mockModule.Lockpick, env.origLock, "Lockpick restored on cleanup")
	assertEq(env.hrp:FindFirstChild("BR_FlyVelocity"), nil, "Fly velocity destroyed")
	assertEq(env.hum.PlatformStand, false, "PlatformStand reset")
	assertEq(env.hrp.CanCollide, true, "Noclip CanCollide restored")
	assertEq(env.lightingSvc.GlobalShadows, true, "FPS Booster GlobalShadows restored on cleanup")
	assertNear(snowCleanupPart.Transparency, 0.3, 0.001, "FPS Clutter Transparency restored on cleanup")

	local activeHl = 0
	for _, hl in ipairs(createdHighlights) do
		if hl.Parent ~= nil then activeHl = activeHl + 1 end
	end
	assertEq(activeHl, 0, "All ESP highlights destroyed")

	assertEq(Workspace.DescendantAdded.CountConnected(), 0, "Workspace.DescendantAdded disconnected")
	assertEq(Workspace.DescendantRemoving.CountConnected(), 0, "Workspace.DescendantRemoving disconnected")
	assertEq(env.runSvc.RenderStepped.CountConnected(), 0, "RenderStepped disconnected")
	assertEq(env.runSvc.Stepped.CountConnected(), 0, "Stepped disconnected")
	assertEq(env.runSvc.Heartbeat.CountConnected(), 0, "Heartbeat disconnected")
	assertEq(env.userInputSvc.InputBegan.CountConnected(), 0, "InputBegan disconnected")
	assertEq(env.userInputSvc.InputChanged.CountConnected(), 0, "InputChanged disconnected")
	assertEq(env.userInputSvc.InputEnded.CountConnected(), 0, "InputEnded disconnected")
	assertEq(env.localPlayer.Idled.CountConnected(), 0, "Idled disconnected")
	assertEq(env.localPlayer.CharacterAdded.CountConnected(), 0, "CharacterAdded disconnected")
	assertEq(env.gunCache.DescendantAdded.CountConnected(), 0, "GunCache.DescendantAdded disconnected")
	assertEq(env.playerGui.DescendantAdded.CountConnected(), 0, "PlayerGui.DescendantAdded disconnected")
	assertEq(env.lootObjectRemote.OnClientEvent.CountConnected(), 0, "LootObject.OnClientEvent disconnected")
	assertEq(env.storageFolder:GetAttributeChangedSignal("Stamina").CountConnected(), 0, "Storage Stamina signal disconnected")
	assertEq(env.playersSvc.PlayerAdded.CountConnected(), 0, "Players.PlayerAdded disconnected")
	assertEq(env.playersSvc.PlayerRemoving.CountConnected(), 0, "Players.PlayerRemoving disconnected")

	env.stepTasks(3)
	assertEq(#env.spawned, 0, "All background loops exited cleanly")
end

os.clock = origClock
print("ALL_TESTS_PASSED")
