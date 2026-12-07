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
function Color3.new(r, g, b)
	return { R = r or 0, G = g or 0, B = b or 0 }
end

ColorSequence = {}
function ColorSequence.new(c)
	return { Keypoints = { { Time = 0, Value = c }, { Time = 1, Value = c } } }
end

NumberSequence = {}
function NumberSequence.new(v)
	return { Keypoints = { { Time = 0, Value = v }, { Time = 1, Value = v } } }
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
		Y = "Y",
		N = "N",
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
		Code = "Code",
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
	HumanoidStateType = {
		Physics = "Physics",
		GettingUp = "GettingUp",
		Freefall = "Freefall",
		Landed = "Landed",
		Jumping = "Jumping",
	},
	Material = {
		Neon = "Neon",
		SmoothPlastic = "SmoothPlastic",
		ForceField = "ForceField",
		Glass = "Glass",
	},
	HighlightDepthMode = {
		AlwaysOnTop = "AlwaysOnTop",
		Occluded = "Occluded",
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
		Rotation = 0,
		TextSize = 14,
		Material = "Plastic",
		Color = Color3.fromRGB(255, 255, 255),
		FillColor = Color3.fromRGB(255, 255, 255),
		OutlineColor = Color3.fromRGB(255, 255, 255),
		FillTransparency = 0.5,
		OutlineTransparency = 0,
		DepthMode = "AlwaysOnTop",
		HoldDuration = 0.5,
		MaxActivationDistance = 5,
		ActionText = "",
		ObjectText = "",
		Text = "",
		RichText = false,
		TextStrokeTransparency = 1,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		WalkSpeed = 16,
		Health = 100,
		MaxHealth = 100,
		Sit = false,
		PlatformStand = false,
		JumpPower = 50,
		AutoRotate = true,
		StateEnabled = {},
		CurrentState = "Running",
		IsPlaying = false,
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
		SetStateEnabled = function(self, st, val)
			self.StateEnabled[st] = val
		end,
		GetStateEnabled = function(self, st)
			return self.StateEnabled[st] ~= false
		end,
		GetState = function(self)
			return self.CurrentState
		end,
		ChangeState = function(self, st)
			self.CurrentState = st
		end,
		BreakJoints = function(self)
			self._brokenJoints = true
			local h = self:FindFirstChildOfClass("Humanoid")
			if h then
				h.Health = 0
			end
		end,
		Play = function(self)
			self.IsPlaying = true
		end,
		Stop = function(self)
			self.IsPlaying = false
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
	local head = makeInstance("Part", "Head", char)
	head.Position = Vector3.new(0, 4.5, 0)
	local hum = makeInstance("Humanoid", "Humanoid", char)
	local movementHandler = makeInstance("LocalScript", "MovementHandler", char)
	local ragdollClient = makeInstance("LocalScript", "RagdollClient", char)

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
	local storageBackpack = makeInstance("Folder", "Backpack", storageFolder)
	local equippedGear = makeInstance("Folder", "EquippedGear", storageFolder)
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
	local downedFrame = makeInstance("Frame", "DownedFrame", mainGui)
	downedFrame.Visible = false
	local overScreenEffects = makeInstance("Folder", "OverScreenEffects", mainGui)
	local psFlash = makeInstance("Frame", "Flash", overScreenEffects)
	psFlash.BackgroundTransparency = 1
	local flashbangGui = makeInstance("ScreenGui", "Flashbang", playerGui)
	local flashOverlay = makeInstance("Frame", "Flash", flashbangGui)
	flashOverlay.BackgroundTransparency = 1
	local blindOverlay = makeInstance("Frame", "Blind", flashbangGui)
	blindOverlay.BackgroundTransparency = 1
	local flashbangCore = makeInstance("LocalScript", "FlashbangCore", flashbangGui)
	local flashSounds = makeInstance("Folder", "Sounds", flashbangCore)
	local flashSound = makeInstance("Sound", "Flash", flashSounds)
	local ringingSound = makeInstance("Sound", "Ringing", flashSounds)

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
		local pBase = pos or Vector3.new(0, 5, -20)
		makeInstance("Part", "Left Arm", mdl).Position = pBase + Vector3.new(-1.5, 0, 0)
		makeInstance("Part", "Right Arm", mdl).Position = pBase + Vector3.new(1.5, 0, 0)
		makeInstance("Part", "Left Leg", mdl).Position = pBase + Vector3.new(-0.5, -2, 0)
		makeInstance("Part", "Right Leg", mdl).Position = pBase + Vector3.new(0.5, -2, 0)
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
	local gunShootCalls = {}
	local gunShootRemote = makeInstance("RemoteEvent", "Shoot", gunEvents)
	gunShootRemote.FireServer = function(_, origin, aimCF, mode, fireArg, shootId, bulletId, extra)
		table.insert(gunShootCalls, {
			origin = origin,
			aimCF = aimCF,
			mode = mode,
			fireArg = fireArg,
			shootId = shootId,
			bulletId = bulletId,
			extra = extra,
		})
	end
	local rsItems = makeInstance("Folder", "Items", rsEvents)
	local equipGearCalls = {}
	local equipGearRemote = makeInstance("RemoteEvent", "EquipGear", rsItems)
	equipGearRemote.FireServer = function(_, item)
		table.insert(equipGearCalls, item)
	end
	local rsPlayer = makeInstance("Folder", "Player", rsEvents)
	local bashCalls = {}
	local bashRemote = makeInstance("RemoteEvent", "Bash", rsPlayer)
	bashRemote.FireServer = function(_, door, dirFlag)
		table.insert(bashCalls, { door = door, dir = dirFlag })
	end
	local negateCalls = {}
	local negateRemote = makeInstance("RemoteEvent", "Negate", rsPlayer)
	negateRemote.FireServer = function(_, part)
		table.insert(negateCalls, part)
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
		TacticalVest = { Compatibility = { Type = "Armor" } },
		CombatHelmet = { Compatibility = { Type = "Helmet" } },
		GasMask = { Compatibility = { Type = "Helmet" } },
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
	lightingSvc.Ambient = Color3.fromRGB(40, 45, 55)
	lightingSvc.OutdoorAmbient = Color3.fromRGB(50, 55, 65)
	lightingSvc.Brightness = 1
	lightingSvc.ClockTime = 0
	lightingSvc.FogStart = 20
	lightingSvc.FogEnd = 250
	lightingSvc.ExposureCompensation = 0
	local atmosphere = makeInstance("Atmosphere", "Atmosphere", lightingSvc)
	atmosphere.Color = Color3.fromRGB(199, 170, 107)
	atmosphere.Decay = Color3.fromRGB(92, 60, 13)
	atmosphere.Glare = 0.2
	atmosphere.Haze = 2.5
	atmosphere.Density = 0.45
	local bloomEffect = makeInstance("BloomEffect", "Bloom", lightingSvc)
	bloomEffect.Enabled = true
	local flashBlur = makeInstance("BlurEffect", "FlashBlur", lightingSvc)
	flashBlur.Size = 0
	local blur2 = makeInstance("BlurEffect", "Blur2", lightingSvc)
	blur2.Size = 0
	local flashCC = makeInstance("ColorCorrectionEffect", "FlashCC", lightingSvc)
	flashCC.Contrast = 0
	flashCC.Saturation = 0
	flashCC.TintColor = Color3.new(1, 1, 1)

	local soundSvc = makeInstance("SoundService", "SoundService", nil)
	local genSoundGroup = makeInstance("SoundGroup", "GeneralSoundGroup", soundSvc)
	local soundEq = makeInstance("EqualizerSoundEffect", "Eq", genSoundGroup)
	soundEq.Enabled = false
	local downedEq = makeInstance("EqualizerSoundEffect", "DownedEq", genSoundGroup)
	downedEq.Enabled = false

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
			if name == "SoundService" then return soundSvc end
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
		gunShootCalls = gunShootCalls,
		equipGearCalls = equipGearCalls,
		bashCalls = bashCalls,
		negateCalls = negateCalls,
		movementHandler = movementHandler,
		ragdollClient = ragdollClient,
		storageBackpack = storageBackpack,
		equippedGear = equippedGear,
		downedFrame = downedFrame,
		psFlash = psFlash,
		flashbangGui = flashbangGui,
		flashOverlay = flashOverlay,
		blindOverlay = blindOverlay,
		flashbangCore = flashbangCore,
		flashSound = flashSound,
		ringingSound = ringingSound,
		soundSvc = soundSvc,
		soundEq = soundEq,
		downedEq = downedEq,
		flashBlur = flashBlur,
		blur2 = blur2,
		flashCC = flashCC,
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
		atmosphere = atmosphere,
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
	env.makeInstance("Part", "Left Arm", mdl).Position = pos + Vector3.new(-1.5, 0, 0)
	env.makeInstance("Part", "Right Arm", mdl).Position = pos + Vector3.new(1.5, 0, 0)
	env.makeInstance("Part", "Left Leg", mdl).Position = pos + Vector3.new(-0.5, -2, 0)
	env.makeInstance("Part", "Right Leg", mdl).Position = pos + Vector3.new(0.5, -2, 0)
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

	assertEq(#ui.pages, 5, "5 sidebar pages created")
	assertEq(ui.pages[1], "Combat", "Page 1 name")
	assertEq(ui.pages[2], "Loot", "Page 2 name")
	assertEq(ui.pages[3], "Player", "Page 3 name")
	assertEq(ui.pages[4], "Visuals", "Page 4 name")
	assertEq(ui.pages[5], "Settings", "Page 5 name")

	assertEq(#ui.tabs["Combat"], 5, "Combat has 5 sub-tabs")
	assertEq(ui.tabs["Combat"][1], "Overview", "Combat sub-tab 1")
	assertEq(ui.tabs["Combat"][2], "Aim & Weapon", "Combat sub-tab 2")
	assertEq(ui.tabs["Combat"][3], "FOV & Whitelist", "Combat sub-tab 3")
	assertEq(ui.tabs["Combat"][4], "Gun Mods", "Combat sub-tab 4")
	assertEq(ui.tabs["Combat"][5], "Melee", "Combat sub-tab 5")
	assertEq(#ui.tabs["Loot"], 1, "Loot has only 1 sub-tab")
	assertEq(ui.tabs["Loot"][1], "Looting", "Loot sub-tab 1 is Looting")
	assertEq(#ui.tabs["Player"], 2, "Player has 2 sub-tabs")
	assertEq(ui.tabs["Player"][1], "Player", "Player sub-tab 1")
	assertEq(ui.tabs["Player"][2], "Movement", "Player sub-tab 2")
	assertEq(#ui.tabs["Visuals"], 5, "Visuals has 5 sub-tabs")
	assertEq(ui.tabs["Visuals"][1], "ESP", "Visuals sub-tab 1")
	assertEq(ui.tabs["Visuals"][2], "Footsteps & Radar", "Visuals sub-tab 2")
	assertEq(ui.tabs["Visuals"][3], "Gun Visuals", "Visuals sub-tab 3")
	assertEq(ui.tabs["Visuals"][4], "World & FPS", "Visuals sub-tab 4")
	assertEq(ui.tabs["Visuals"][5], "Ambient", "Visuals sub-tab 5")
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

	-- Verify Combat -> Melee & Combat -> Gun Mods & Visuals cards & controls
	local meleeScroll = ui.contentContainer:FindFirstChild("TabScroll_Combat_Melee")
	local gunModsScroll = ui.contentContainer:FindFirstChild("TabScroll_Combat_Gun Mods")
	local gvScroll = ui.contentContainer:FindFirstChild("TabScroll_Visuals_Gun Visuals")
	local espScroll = ui.contentContainer:FindFirstChild("TabScroll_Visuals_ESP")
	local fsScroll = ui.contentContainer:FindFirstChild("TabScroll_Visuals_Footsteps & Radar")
	assertTrue(meleeScroll ~= nil and gunModsScroll ~= nil and gvScroll ~= nil and espScroll ~= nil and fsScroll ~= nil, "Melee, Gun Mods, ESP, Footsteps & Gun Visuals scrolls exist")
	assertTrue(gunModsScroll:FindFirstChild("Column1"):FindFirstChild("Card_Gun") ~= nil, "Card_Gun exists in Gun Mods")
	assertTrue(espScroll:FindFirstChild("Column1"):FindFirstChild("Card_ESP Settings") ~= nil, "Card_ESP Settings exists")
	assertTrue(espScroll:FindFirstChild("Column2"):FindFirstChild("Card_Boxes") ~= nil, "Card_Boxes exists")
	assertTrue(fsScroll:FindFirstChild("Column1"):FindFirstChild("Card_Footsteps") ~= nil, "Card_Footsteps exists")
	assertTrue(fsScroll:FindFirstChild("Column2"):FindFirstChild("Card_Direction ESP") ~= nil, "Card_Direction ESP exists")
	assertTrue(meleeScroll:FindFirstChild("Column1"):FindFirstChild("Card_Melee Settings") ~= nil, "Card_Melee Settings exists")
	assertTrue(meleeScroll:FindFirstChild("Column1"):FindFirstChild("Card_Kill Aura") ~= nil, "Card_Kill Aura moved to Melee")
	assertTrue(meleeScroll:FindFirstChild("Column2"):FindFirstChild("Card_Auto Parry") ~= nil, "Card_Auto Parry exists")
	assertTrue(meleeScroll:FindFirstChild("Column2"):FindFirstChild("Card_Melee Reach") ~= nil, "Card_Melee Reach exists")
	assertTrue(gvScroll:FindFirstChild("Column1"):FindFirstChild("Card_Bullet tracers") ~= nil, "Card_Bullet tracers exists")
	assertTrue(gvScroll:FindFirstChild("Column2"):FindFirstChild("Card_Bullet Hit Markers") ~= nil, "Card_Bullet Hit Markers exists")
	assertTrue(ui.controls.AutoParryToggle ~= nil and ui.controls.ExtendedMeleeReachToggle ~= nil, "Melee Parry & Reach toggles exist")
	assertTrue(ui.controls.BulletTracersToggle ~= nil and ui.controls.HitMarkersToggle ~= nil, "Gun Visuals toggles exist")
	local playerMainScroll = ui.contentContainer:FindFirstChild("TabScroll_Player_Player")
	assertTrue(playerMainScroll ~= nil, "Player -> Player sub-tab scroll exists")
	assertTrue(playerMainScroll:FindFirstChild("Column1"):FindFirstChild("Card_Helper") ~= nil, "Card_Helper exists")
	assertTrue(playerMainScroll:FindFirstChild("Column1"):FindFirstChild("Card_Blatant") ~= nil, "Card_Blatant exists")
	assertTrue(playerMainScroll:FindFirstChild("Column2"):FindFirstChild("Card_Removals") ~= nil, "Card_Removals exists")
	assertTrue(playerMainScroll:FindFirstChild("Column2"):FindFirstChild("Card_Underground") ~= nil, "Card_Underground exists")
	assertEq(ui.controls.InstantRespawnToggle, nil, "InstantRespawnToggle skipped as requested")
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
	assertTrue(col1:FindFirstChild("Card_Combat Summary") ~= nil, "Column 2 cards fallback into Column1 in narrow mode")
	local narrowMeleeCol1 = nUi.contentContainer:FindFirstChild("TabScroll_Combat_Melee"):FindFirstChild("Column1")
	assertTrue(narrowMeleeCol1:FindFirstChild("Card_Auto Parry") ~= nil, "Melee Column 2 cards fallback into Column1 in narrow mode")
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
	ui.controls.ParryCooldownSlider:Set(0.47)
	assertNear(ui.controls.ParryCooldownSlider:Get(), 0.5, 0.001, "ParryCooldownSlider snapped 0.47 to 0.5 (step 0.1)")
	ui.controls.TracerLifetimeSlider:Set(1.54)
	assertNear(ui.controls.TracerLifetimeSlider:Get(), 1.5, 0.001, "TracerLifetimeSlider snapped 1.54 to 1.5 (step 0.1)")
	assertEq(ui.controls.FlyKeybind.Button.Text, "Y", "FlyKeybind defaults to Y")
	assertEq(ui.controls.NoclipKeybind.Button.Text, "N", "NoclipKeybind defaults to N")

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
	-- Teammate in Workspace.Chars (RushPVE=true co-op ally as in datamodel-dump)
	env.char:SetAttribute("RushPVE", true)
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

	-- Valid Nightbound Wraith (Melee Kill Aura requires melee equipped)
	local wraith = spawnZombie(env, "Nightbound Wraith", Vector3.new(0, 3, -15), 100)
	env.makeInstance("Model", "ServerMeleeModel", env.char)
	env.uiState.controls.KillAuraModeDropdown:Set({ "Melee Click Fallback" })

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
	env.makeInstance("Model", "ServerMeleeModel", env.char)
	env.uiState.controls.KillAuraModeDropdown:Set({ "Melee Click Fallback" })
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

	-- 7: Strict Melee-Only Kill Aura: removing melee & holding gun must NEVER click or swing
	serverMelee:Destroy()
	local gunTool4B = mk("Tool", "Pistol", env.char)
	mk("Folder", "GunStatus", gunTool4B)
	env.uiState.controls.KillAuraModeDropdown:Set({ "Melee Remote Only" })
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 0, "Melee Remote Only does not fire mouse1click without melee")
	assertEq(#swingCalls, 4, "Melee Remote Only does not swing without melee")

	env.uiState.controls.KillAuraModeDropdown:Set({ "Melee Click Fallback" })
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(env.getMouseClicks(), 0, "Melee Click Fallback NEVER fires mouse1click when holding a gun")
	assertEq(#swingCalls, 4, "Melee Click Fallback does not swing without melee")
end

-- Suite 4C: Auto Parry (Multi-Signal + Cooldown/Delay/Guards), Extended Melee Reach & Only Target NPCs
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance
	local meleeStorage = mk("Folder", "MeleeStorage", env.replicatedStorage)
	local meleeEvents = mk("Folder", "Events", meleeStorage)
	local meleeMods = mk("Folder", "Mods", meleeStorage)

	local swingCalls = {}
	local hitCalls = {}
	local blockCalls = 0
	local swingRemote = mk("RemoteFunction", "Swing", meleeEvents)
	swingRemote.InvokeServer = function(_, a1, a2, a3)
		table.insert(swingCalls, { a1 = a1, a2 = a2, a3 = a3 })
		return { Animation = "rbxassetid://1", Speed = 1 }
	end
	local hitRemote = mk("RemoteEvent", "Hit", meleeEvents)
	hitRemote.FireServer = function(_, part, pos)
		table.insert(hitCalls, { part = part, pos = pos })
	end
	local blockRemote = mk("RemoteFunction", "Block", meleeEvents)
	blockRemote.InvokeServer = function()
		blockCalls = blockCalls + 1
		return true
	end

	local hitboxPtsCalls = {}
	local hitboxMod = mk("ModuleScript", "Hitbox", meleeMods)
	local function origSetPoints(selfArg, obj, points)
		table.insert(hitboxPtsCalls, { obj = obj, points = points })
		return true
	end
	hitboxMod._mockModule = { SetPoints = origSetPoints }

	local serverMelee = mk("Model", "ServerMeleeModel", env.char)
	local wraithModel = select(1, spawnZombie(env, "AttackWraith", Vector3.new(0, 3, -15), 100))
	local wHum = wraithModel:FindFirstChildOfClass("Humanoid")
	local wAnim = mk("Animator", "Animator", wHum)
	local mockTracks = {}
	wAnim.GetPlayingAnimationTracks = function()
		return mockTracks
	end

	-- Auto Parry triggers via Swinging attribute when enemy in Detection Range
	env.uiState.controls.KillAuraRangeSlider:Set(25)
	env.uiState.controls.ParryCooldownSlider:Set(0.5)
	env.uiState.controls.ParryDelaySlider:Set(0)
	env.uiState.controls.AutoParryToggle:Set(true)
	env.advanceClock(1)
	wraithModel:SetAttribute("Swinging", true)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 1, "Auto Parry invoked Events.Block on Swinging=true")

	-- Parry Cooldown prevents immediate spam
	env.advanceClock(0.2)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 1, "Parry Cooldown blocked repeat parry at +0.2s")

	-- Animator animation track triggers parry (non-idle track with TimePosition < 0.35)
	wraithModel:SetAttribute("Swinging", false)
	env.advanceClock(0.6)
	mockTracks = { { Name = "SlashOverhead", TimePosition = 0.05 } }
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 2, "Auto Parry triggered on enemy attack animation track")
	mockTracks = {}

	-- Parry Delay schedules parry cleanly
	env.advanceClock(0.6)
	env.uiState.controls.ParryDelaySlider:Set(0.15)
	wraithModel:SetAttribute("PreparingSwing", true)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 2, "Parry Delay=0.15s held immediate invoke")
	wraithModel:SetAttribute("PreparingSwing", false)
	env.advanceClock(0.2)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 3, "Delayed Auto Parry invoked after 0.15s elapsed")
	env.uiState.controls.ParryDelaySlider:Set(0)

	-- BlockingCooldown & Include NPC=false guards
	env.advanceClock(0.6)
	env.char:SetAttribute("BlockingCooldown", true)
	wraithModel:SetAttribute("Swinging", true)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 3, "BlockingCooldown blocked Auto Parry")
	env.char:SetAttribute("BlockingCooldown", false)

	env.uiState.controls.MeleeIncludeNPCToggle:Set(false)
	env.advanceClock(0.6)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(blockCalls, 3, "Include NPC=false skipped NPC attack in Auto Parry")
	wraithModel:SetAttribute("Swinging", false)

	-- Extended Melee Reach: hooks Hitbox.SetPoints without mutating caller points, plus fallback swing hit
	local origPts = { Vector3.new(0, 0, -2) }
	env.uiState.controls.ExtendedMeleeReachToggle:Set(true)
	hitboxMod._mockModule:SetPoints(serverMelee, origPts)
	assertEq(#hitboxPtsCalls, 1, "Hitbox.SetPoints called")
	assertEq(#origPts, 1, "Original points table not mutated")
	assertTrue(#hitboxPtsCalls[1].points > 1, "Extended Reach appended scaled raycast points")

	-- Direct swing reach fallback targets enemy player within Detection Range
	env.addMockPlayer("ReachVictim", 601, Vector3.new(0, 3, -18))
	env.char:SetAttribute("Swinging", true)
	env.advanceClock(0.5)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(#hitCalls, 1, "Extended Reach fired MeleeHitRemote while character Swinging")
	env.char:SetAttribute("Swinging", false)

	env.uiState.controls.ExtendedMeleeReachToggle:Set(false)
	assertEq(hitboxMod._mockModule.SetPoints, origSetPoints, "Extended Reach restored Hitbox.SetPoints on OFF")

	-- Only Target NPCs skips player ReachVictim in Kill Aura
	env.uiState.controls.MeleeIncludeNPCToggle:Set(true)
	env.uiState.controls.KillAuraOnlyNpcsToggle:Set(true)
	env.uiState.controls.KillAuraToggle:Set(true)
	env.advanceClock(1)
	env.stepTasks(1)
	assertTrue(#swingCalls >= 1 and swingCalls[1].a3 == wraithModel, "Only Target NPCs targeted AttackWraith instead of ReachVictim")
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

-- Suite 5E: Gun Visuals (3D Beam Bullet Tracers & 2D World-Projected Bullet Hit Markers)
do
	local env = resetWorldAndRun()
	local ui = env.uiState
	assertTrue(ui.visualsGui ~= nil, "BlackoutRevivalVisualsUI created")

	local _, _, enemyHead = env.addMockPlayer("TracerTarget", 701, Vector3.new(4, 5, -25))
	ui.controls.AutoAimToggle:Set(true)
	ui.controls.BulletTracersToggle:Set(true)
	ui.controls.TracerStyleDropdown:Set("Laser")
	ui.controls.TracerColorDropdown:Set("Cyan")
	ui.controls.TracerSizeSlider:Set(1.5)
	ui.controls.TracerBrightnessSlider:Set(0.8)
	ui.controls.TracerLifetimeSlider:Set(1.0)
	ui.controls.HitMarkersToggle:Set(true)
	ui.controls.MarkerSizeSlider:Set(40)
	ui.controls.MarkerTransparencySlider:Set(0.8)
	ui.controls.MarkerLifetimeSlider:Set(0.8)
	env.runSvc.RenderStepped:Fire(0.016)

	local origEventsCalled = 0
	local origEvents = {
		OnHit = function(part, rayRes, userData)
			origEventsCalled = origEventsCalled + 1
			env.gunHitRemote:FireServer(part, userData.BulletID)
		end,
	}
	local cfg = {
		Player = env.localPlayer,
		Settings = { Firing = { Gravity = 1.2, MaxRange = 250 } },
		Events = origEvents,
	}

	-- Mode 1: Always Hit = false -> spawns tracer Beam & wraps cloned Events.OnHit without mutating caller table
	local savedOnHitFn = origEvents.OnHit
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 1, 901, cfg)
	assertEq(origEvents.OnHit, savedOnHitFn, "Caller config.Events.OnHit was not mutated")

	local anchor = Workspace:FindFirstChild("BR_TracerAnchor")
	assertTrue(anchor ~= nil, "Bullet Tracer spawned BR_TracerAnchor in Workspace")
	local beam = anchor:FindFirstChild("BR_BulletTracer")
	assertTrue(beam ~= nil, "Bullet Tracer created Beam")
	assertNear(beam.Width0, 1.5 * 0.15, 0.001, "Laser Tracer Style applied Width0=0.225")
	assertEq(beam.Color.Keypoints[1].Value.B, 240, "Cyan Tracer Color applied B=240")

	-- Simulate FastCast natural OnHit callback -> spawns HitMarker & calls original OnHit
	env.bulletFireCalls[1].config.Events.OnHit(enemyHead, { Instance = enemyHead, Position = enemyHead.Position }, { BulletID = 901 })
	assertEq(origEventsCalled, 1, "Wrapped OnHit forwarded to original OnHit")
	local hm1 = ui.visualsGui:FindFirstChild("HitMarker")
	assertTrue(hm1 ~= nil, "HitMarker spawned in VisualsGui on wrapped OnHit")
	assertEq(hm1.Size.X.Offset, 40, "HitMarker applied MarkerSize=40")

	-- Mode 2: Always Hit = true -> spawns HitMarker immediately
	ui.controls.AlwaysHitToggle:Set(true)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 2, 902, cfg)
	assertEq(origEventsCalled, 2, "Always Hit invoked original OnHit once")
	local hmCount = 0
	for _, ch in ipairs(ui.visualsGui:GetChildren()) do
		if ch.Name == "HitMarker" then hmCount = hmCount + 1 end
	end
	assertEq(hmCount, 2, "Always Hit spawned second HitMarker immediately")

	-- Expiry cleanup in RenderStepped
	env.advanceClock(0.85)
	env.runSvc.RenderStepped:Fire(0.016)
	hmCount = 0
	for _, ch in ipairs(ui.visualsGui:GetChildren()) do
		if ch.Name == "HitMarker" then hmCount = hmCount + 1 end
	end
	assertEq(hmCount, 0, "HitMarkers destroyed after MarkerLifetime=0.8s")
	assertTrue(Workspace:FindFirstChild("BR_TracerAnchor") ~= nil, "Tracer still alive before TracerLifetime=1.0s")

	env.advanceClock(0.25)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(Workspace:FindFirstChild("BR_TracerAnchor"), nil, "Tracer destroyed after TracerLifetime=1.0s")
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
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.Y }, false)
	assertEq(env.uiState.controls.FlyToggle.Value, true, "Keybind Y toggled Fly ON")
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.N }, false)
	assertEq(env.uiState.controls.NoclipToggle.Value, true, "Keybind N toggled Noclip ON")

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
	env.uiState.controls.AutoParryToggle:Set(true)
	local ms12 = env.makeInstance("Folder", "MeleeStorage", env.replicatedStorage)
	local mods12 = env.makeInstance("Folder", "Mods", ms12)
	local hb12 = env.makeInstance("ModuleScript", "Hitbox", mods12)
	local function origHb12() end
	hb12._mockModule = { SetPoints = origHb12 }
	env.uiState.controls.ExtendedMeleeReachToggle:Set(true)
	env.uiState.controls.BulletTracersToggle:Set(true)
	env.uiState.controls.HitMarkersToggle:Set(true)
	env.uiState.controls.InstantBulletsToggle:Set(true)
	env.uiState.controls.NoRecoilToggle:Set(true)
	env.uiState.controls.AdvEspEnabledToggle:Set(true)
	env.uiState.controls.BoxesFullToggle:Set(true)
	env.uiState.controls.FootstepEspToggle:Set(true)
	env.uiState.controls.DirectionEspToggle:Set(true)
	env.uiState.controls.BetterMovementToggle:Set(true)
	env.uiState.controls.AutoEquipGearToggle:Set(true)
	env.uiState.controls.NoRagdollToggle:Set(true)
	env.uiState.controls.NoFlashbangsToggle:Set(true)
	env.char:SetAttribute("OverWeightCapacity", 4)
	env.uiState.controls.NoWeightToggle:Set(true)
	env.uiState.controls.NoJumpCooldownToggle:Set(true)
	local preUndergroundY = env.hrp.Position.Y
	env.uiState.controls.UndergroundToggle:Set(true)
	env.runSvc.Stepped:Fire(0.016)
	env.runSvc.RenderStepped:Fire(0.016)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 1, 999, {
		Player = env.localPlayer,
		Settings = { Firing = { MaxRange = 100 } },
		Events = {},
	})

	env.uiState.controls.AmbientEnabledToggle:Set(true)
	env.uiState.controls.FullbrightToggle:Set(true)
	env.uiState.controls.NoFogToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)

	-- Trigger fullCleanup()
	env.uiState.controls["Delete GUI (Full Cleanup)"].Callback()

	assertEq(env.uiState.screenGui.Parent, nil, "UIScreenGui destroyed")
	assertEq(env.uiState.fovGui.Parent, nil, "FovScreenGui destroyed")
	assertEq(env.uiState.visualsGui.Parent, nil, "VisualsScreenGui destroyed")
	assertEq(env.uiState.espGui.Parent, nil, "EspScreenGui destroyed")
	assertEq(Workspace:FindFirstChild("BR_Footstep"), nil, "All BR_Footstep parts destroyed on cleanup")
	assertEq(env.uiState.notifGui.Parent, nil, "NotifScreenGui destroyed")
	assertEq(Workspace:FindFirstChild("BR_TracerAnchor"), nil, "All Bullet Tracers cleaned up on fullCleanup")
	assertEq(hb12._mockModule.SetPoints, origHb12, "Hitbox.SetPoints restored on cleanup")
	assertEq(env.bulletHandlerMod._mockModule.Fire, env.origBulletFire, "BulletHandler.Fire restored on cleanup")
	assertEq(env.movementHandler.Enabled, true, "MovementHandler restored on cleanup")
	assertEq(env.ragdollClient.Enabled, true, "RagdollClient restored on cleanup")
	assertEq(env.flashbangCore.Enabled, true, "FlashbangCore restored on cleanup")
	assertEq(env.char:GetAttribute("OverWeightCapacity"), 4, "OverWeightCapacity restored on cleanup")
	assertEq(env.char:GetAttribute("NoJumpCooldown"), nil, "NoJumpCooldown restored on cleanup")
	assertNear(env.hrp.Position.Y, preUndergroundY, 0.01, "Underground surface Y restored on cleanup")
	assertEq(env.storageBackpack.ChildAdded.CountConnected(), 0, "Backpack.ChildAdded disconnected on cleanup")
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
	assertEq(env.lightingSvc.Ambient.R, 40, "Lighting.Ambient restored on cleanup")
	assertEq(env.lightingSvc.Brightness, 1, "Lighting.Brightness restored on cleanup")
	assertEq(env.lightingSvc.ClockTime, 0, "Lighting.ClockTime restored on cleanup")
	assertEq(env.lightingSvc.FogEnd, 250, "Lighting.FogEnd restored on cleanup")
	assertNear(env.atmosphere.Density, 0.45, 0.001, "Atmosphere.Density restored on cleanup")
	assertNear(env.atmosphere.Glare, 0.2, 0.001, "Atmosphere.Glare restored on cleanup")
	assertNear(env.atmosphere.Haze, 2.5, 0.001, "Atmosphere.Haze restored on cleanup")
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

-- Suite 13: Player -> Helper (Better Movement, Auto Equip Gear, Auto Open/Bash Doors, Reset Character)
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance

	-- 1. Better Movement disables/restores MovementHandler
	assertEq(env.movementHandler.Enabled, true, "MovementHandler starts Enabled")
	env.uiState.controls.BetterMovementToggle:Set(true)
	assertEq(env.movementHandler.Enabled, false, "Better Movement disabled MovementHandler")
	env.uiState.controls.BetterMovementToggle:Set(false)
	assertEq(env.movementHandler.Enabled, true, "Turning Better Movement OFF restored MovementHandler")

	-- 2. Auto Equip Gear fills empty slots only and respects Cooldown
	local equippedArmor = mk("Folder", "OldVest", env.equippedGear)
	equippedArmor:SetAttribute("Type", "Armor")
	local bpVest = mk("Model", "TacticalVest", env.storageBackpack)
	local bpHelmet = mk("Model", "CombatHelmet", env.storageBackpack)

	env.uiState.controls.AutoEquipGearToggle:Set(true)
	assertEq(#env.equipGearCalls, 1, "Equipped empty Helmet slot only (skipped occupied Armor slot)")
	assertEq(env.equipGearCalls[1], bpHelmet, "EquipGear fired with CombatHelmet")
	assertTrue(bpVest ~= nil, "TacticalVest kept untouched")

	env.equippedGear:SetAttribute("Cooldown", true)
	mk("Model", "GasMask", env.storageBackpack)
	assertEq(#env.equipGearCalls, 1, "Skipped Auto Equip Gear while EquippedGear.Cooldown=true")
	env.equippedGear:SetAttribute("Cooldown", nil)
	env.uiState.controls.AutoEquipGearToggle:Set(false)

	-- 3. Auto Open/Bash Doors (locked -> Bash, unlocked -> OpenDoor prompt)
	local lockedDoor = mk("Model", "LockedDoor", Workspace)
	env.addTag(lockedDoor, "Doors")
	lockedDoor:SetAttribute("Locked", true)
	local ldPrimary = mk("Part", "DoorPart", lockedDoor)
	ldPrimary.CFrame = CFrame.new(0, 3, -4)
	lockedDoor.PrimaryPart = ldPrimary

	local openDoor = mk("Model", "UnlockedDoor", Workspace)
	env.addTag(openDoor, "Doors")
	openDoor:SetAttribute("Locked", false)
	local odPrimary = mk("Part", "DoorPart", openDoor)
	odPrimary.CFrame = CFrame.new(3, 3, -3)
	openDoor.PrimaryPart = odPrimary
	local shadowedPrompt = mk("ProximityPrompt", "OpenDoor", odPrimary)
	shadowedPrompt.Enabled = false
	local activePrompt = mk("ProximityPrompt", "OpenDoor", odPrimary)
	activePrompt.Enabled = true

	env.uiState.controls.AutoDoorsToggle:Set(true)
	assertEq(#env.bashCalls, 1, "Auto Doors bashed locked door")
	assertEq(env.bashCalls[1].door, lockedDoor, "Bash targeted LockedDoor")
	assertEq(type(env.bashCalls[1].dir), "boolean", "Bash passed boolean direction flag")
	assertEq(#env.firedPrompts, 1, "Auto Doors triggered unlocked OpenDoor prompt")
	assertEq(env.firedPrompts[1], activePrompt, "Selected Enabled=true OpenDoor prompt (no shadowing)")

	-- 4. Reset Character
	env.uiState.controls["Reset Character"].Callback()
	assertEq(env.hum.Health, 0, "Reset Character zeroed Humanoid.Health")
end

-- Suite 14: Player -> Blatant (Gun Kill Aura & Bidirectional UI Sync)
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance

	-- Sync checks between Player -> Blatant/Helper and Movement sub-tab
	env.uiState.controls.PlayerFlyToggle:Set(true)
	assertEq(env.uiState.controls.FlyToggle.Value, true, "PlayerFlyToggle synced FlyToggle ON")
	env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.Y }, false)
	assertEq(env.uiState.controls.PlayerFlyToggle.Value, false, "Hotkey Y synced PlayerFlyToggle OFF")

	env.uiState.controls.PlayerNoclipToggle:Set(true)
	assertEq(env.uiState.controls.NoclipToggle.Value, true, "PlayerNoclipToggle synced NoclipToggle ON")
	env.uiState.controls.PlayerInfiniteStaminaToggle:Set(true)
	assertEq(env.uiState.controls.InfiniteStaminaToggle.Value, true, "PlayerInfiniteStaminaToggle synced InfiniteStaminaToggle ON")

	-- Gun Kill Aura (requires gun equipped with Magazine > 0, respects whitelist/team/co-op)
	local gunTool = mk("Tool", "JUDGE", env.char)
	local gunStatus = mk("Folder", "GunStatus", gunTool)
	gunStatus:SetAttribute("Magazine", 8)
	gunStatus:SetAttribute("Mode", "Semi")
	gunStatus:SetAttribute("FireRate", 0.1)

	local _, _, wlHead = env.addMockPlayer("FriendTarget", 301, Vector3.new(0, 3, -10))
	env.uiState.controls.WhitelistPlayersDropdown:Set("FriendTarget")
	local _, _, hostileHead = spawnZombie(env, "HostileGhoul", Vector3.new(0, 3, -15), 100)

	env.uiState.controls.GunKillAuraToggle:Set(true)
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(#env.gunShootCalls, 1, "Gun Kill Aura fired GunStorage.Events.Shoot")
	assertEq(#env.gunHitCalls, 1, "Gun Kill Aura fired GunStorage.Events.Hit")
	assertEq(env.gunShootCalls[1].bulletId, env.gunHitCalls[1].bulletId, "Shoot and Hit shared matching bulletId")
	assertEq(env.gunHitCalls[1].part, hostileHead, "Gun Kill Aura hit HostileGhoul.Head and skipped whitelisted FriendTarget")
	assertTrue(wlHead ~= nil, "FriendTarget reference valid")

	-- Magazine == 0 stops Gun Kill Aura
	gunStatus:SetAttribute("Magazine", 0)
	env.advanceClock(1)
	env.stepTasks(1)
	assertEq(#env.gunShootCalls, 1, "Gun Kill Aura did not shoot with empty Magazine=0")
end

-- Suite 15: Player -> Removals (All 9 Toggles, Isolated Fall Damage & UsingItem Preservation)
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance
	_G.CharacterStates = {
		Ragdolled = true,
		OverWeightCapacity = 3,
		Downed = true,
		Blocking = true,
		ServerBlocking = true,
		UsingItem = true,
		AutoRotate = false,
	}

	-- 1. No Fall Damage ISOLATED (RagdollClient stays Enabled while velocity clamps & FallNegate fires)
	local pad = mk("Part", "SafePad", Workspace)
	env.addTag(pad, "FallNegate")
	env.hum:ChangeState(Enum.HumanoidStateType.Freefall)
	env.hrp.AssemblyLinearVelocity = Vector3.new(2, -160, 0)
	env.char:SetAttribute("CS", true)
	env.uiState.controls.NoFallDamageToggle:Set(true)
	env.runSvc.Stepped:Fire(0.016)
	assertEq(env.ragdollClient.Enabled, true, "Isolated No Fall Damage keeps RagdollClient enabled")
	assertEq(env.hrp.AssemblyLinearVelocity.Y, -95, "No Fall Damage clamped Y velocity to -95")
	assertEq(#env.negateCalls, 1, "No Fall Damage fired Events.Player.Negate for FallNegate part")
	assertEq(env.char:GetAttribute("CS"), false, "Cleared CS stun attribute")

	-- 2. No Ragdoll
	local bf = mk("BodyForce", "BodyForce", env.hrp)
	env.char:SetAttribute("InPhysics", true)
	env.hum:ChangeState(Enum.HumanoidStateType.Physics)
	env.uiState.controls.NoRagdollToggle:Set(true)
	env.runSvc.Stepped:Fire(0.016)
	assertEq(env.ragdollClient.Enabled, false, "No Ragdoll disabled RagdollClient")
	assertEq(env.hum:GetStateEnabled(Enum.HumanoidStateType.Physics), false, "Physics state disabled")
	assertEq(env.hrp:FindFirstChild("BodyForce"), nil, "Destroyed BodyForce in HRP")
	assertEq(env.char:GetAttribute("InPhysics"), false, "Cleared InPhysics attribute")
	assertEq(_G.CharacterStates.Ragdolled, false, "Cleared CharacterStates.Ragdolled")
	assertEq(env.hum:GetState(), Enum.HumanoidStateType.GettingUp, "Transitioned Physics -> GettingUp")
	assertTrue(bf ~= nil, "BodyForce ref checked")

	-- 3. No Weight
	env.char:SetAttribute("OverWeightCapacity", 4)
	env.uiState.controls.NoWeightToggle:Set(true)
	env.runSvc.Stepped:Fire(0.016)
	assertEq(env.char:GetAttribute("OverWeightCapacity"), 0, "Zeroed OverWeightCapacity attribute")
	assertEq(_G.CharacterStates.OverWeightCapacity, 0, "Zeroed CharacterStates.OverWeightCapacity")
	env.uiState.controls.NoWeightToggle:Set(false)
	assertEq(env.char:GetAttribute("OverWeightCapacity"), 4, "Restored OverWeightCapacity when OFF")

	-- 4. No Downed
	env.char:SetAttribute("Downed", true)
	env.downedFrame.Visible = true
	env.downedEq.Enabled = true
	env.uiState.controls.NoDownedToggle:Set(true)
	assertEq(env.char:GetAttribute("Downed"), false, "Cleared Downed attribute")
	assertEq(_G.CharacterStates.Downed, false, "Cleared CharacterStates.Downed")
	assertEq(env.downedFrame.Visible, false, "Hid DownedFrame")
	assertEq(env.downedEq.Enabled, false, "Disabled DownedEq")

	-- 5. No Flashbangs
	env.flashOverlay.BackgroundTransparency = 0
	env.blindOverlay.BackgroundTransparency = 0
	env.psFlash.BackgroundTransparency = 0.2
	mk("Frame", "Glare", env.flashbangGui)
	env.flashBlur.Size = 15
	env.blur2.Size = 20
	env.flashCC.Contrast = 5
	env.soundEq.Enabled = true
	env.flashSound:Play()
	env.ringingSound:Play()
	env.uiState.controls.NoFlashbangsToggle:Set(true)
	assertEq(env.flashbangCore.Enabled, false, "Disabled FlashbangCore")
	assertEq(env.flashOverlay.BackgroundTransparency, 1, "Cleared Flashbang.Flash")
	assertEq(env.blindOverlay.BackgroundTransparency, 1, "Cleared Flashbang.Blind")
	assertEq(env.psFlash.BackgroundTransparency, 1, "Cleared OverScreenEffects.Flash")
	assertEq(env.flashbangGui:FindFirstChild("Glare"), nil, "Destroyed Glare frame")
	assertEq(env.flashBlur.Size, 0, "Reset FlashBlur")
	assertEq(env.blur2.Size, 0, "Reset Blur2")
	assertEq(env.flashCC.Contrast, 0, "Reset FlashCC Contrast")
	assertEq(env.soundEq.Enabled, false, "Disabled SoundService Eq")
	assertEq(env.flashSound.IsPlaying, false, "Stopped Flash sound")
	assertEq(env.ringingSound.IsPlaying, false, "Stopped Ringing sound")

	-- 6. No Jump Cooldown
	env.hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	env.uiState.controls.NoJumpCooldownToggle:Set(true)
	assertEq(env.char:GetAttribute("NoJumpCooldown"), true, "Set NoJumpCooldown=true")
	assertEq(env.hum:GetStateEnabled(Enum.HumanoidStateType.Jumping), true, "Re-enabled Jumping state")

	-- 7 & 8. No Block Slowdown & No Item Use Slowdown (MUST preserve Character:GetAttribute("UsingItem"))
	env.char:SetAttribute("UsingItem", true)
	env.hum.WalkSpeed = 7
	env.hum.JumpPower = 0
	env.uiState.controls.NoBlockSlowdownToggle:Set(true)
	env.uiState.controls.NoItemUseSlowdownToggle:Set(true)
	assertEq(_G.CharacterStates.Blocking, false, "Cleared CharacterStates.Blocking")
	assertEq(_G.CharacterStates.ServerBlocking, false, "Cleared CharacterStates.ServerBlocking")
	assertEq(_G.CharacterStates.UsingItem, false, "Cleared CharacterStates.UsingItem")
	assertEq(env.char:GetAttribute("UsingItem"), true, "Preserved Character:GetAttribute('UsingItem') for QuickUseConsume")
	assertEq(env.hum.WalkSpeed, 16, "Restored WalkSpeed from slowdown 7 to 16")
	assertEq(env.hum.JumpPower, 50, "Restored JumpPower from 0 to 50")

	-- 9. Character Rotate
	env.hum.AutoRotate = false
	env.char:SetAttribute("AutoRotate", false)
	env.char:SetAttribute("RotateChar", true)
	env.uiState.controls.CharacterRotateToggle:Set(true)
	assertEq(env.hum.AutoRotate, true, "Forced Humanoid.AutoRotate=true")
	assertEq(env.char:GetAttribute("AutoRotate"), true, "Forced AutoRotate attribute true")
	assertEq(env.char:GetAttribute("RotateChar"), false, "Cleared RotateChar attribute")
	assertEq(_G.CharacterStates.AutoRotate, true, "Forced CharacterStates.AutoRotate=true")
	_G.CharacterStates = nil
end

-- Suite 16: Player -> Underground (Depth Drop, Y-Lock + Noclip, Live Depth Slider & Surface Restore)
do
	local env = resetWorldAndRun()
	local startY = env.hrp.Position.Y
	assertEq(env.uiState.controls.UndergroundDepthSlider:Get(), 7, "UndergroundDepth defaults to 7")
	assertEq(env.hrp.CanCollide, true, "HRP CanCollide starts true")

	env.uiState.controls.UndergroundToggle:Set(true)
	assertNear(env.hrp.Position.Y, startY - 7, 0.01, "Dropped HRP by UndergroundDepth=7")
	assertEq(env.hrp.CanCollide, false, "Underground applied noclip to HRP")

	-- Simulate falling velocity drift + horizontal move -> Stepped re-locks Y & zeroes Y velocity
	env.hrp.CFrame = CFrame.new(10, startY - 20, -5)
	env.hrp.AssemblyLinearVelocity = Vector3.new(4, -50, 1)
	env.runSvc.Stepped:Fire(0.016)
	assertNear(env.hrp.Position.Y, startY - 7, 0.01, "Stepped locked Underground Y position")
	assertEq(env.hrp.Position.X, 10, "Underground preserved horizontal X movement")
	assertEq(env.hrp.AssemblyLinearVelocity.Y, 0, "Underground zeroed vertical velocity (no void fall)")

	-- Adjust depth slider live
	env.uiState.controls.UndergroundDepthSlider:Set(12)
	assertNear(env.hrp.Position.Y, startY - 12, 0.01, "Live depth slider updated Y to -12")

	-- Turn OFF -> returns to surface & restores CanCollide
	env.uiState.controls.UndergroundToggle:Set(false)
	assertNear(env.hrp.Position.Y, startY, 0.01, "Restored HRP to surface Y when Underground OFF")
	assertEq(env.hrp.CanCollide, true, "Restored HRP CanCollide when Underground OFF")
end

-- Suite 17: AddColorPicker (Presets, Custom Hex, JSON Persistence & Zero UIGradient)
do
	local sharedFiles = {}
	local env = resetWorldAndRun({ mockFiles = sharedFiles })
	local cp = env.uiState.controls.ChamsFillColorPicker
	assertTrue(cp ~= nil, "ChamsFillColorPicker exists")
	assertEq(cp:Get(), "#7B6BFF", "Default color picker value #7B6BFF")

	-- Open tray, click a preset (#0096DC = Preset_8), and test custom Hex via FocusLost
	cp.Swatch.MouseButton1Click:Fire()
	assertEq(cp.Tray.Visible, true, "ColorTray opened on swatch click")
	local preset8 = cp.Tray:FindFirstChild("Preset_8")
	assertTrue(preset8 ~= nil, "Preset_8 swatch exists")
	preset8.MouseButton1Click:Fire()
	assertEq(cp:Get(), "#0096DC", "Preset swatch updated hex to #0096DC")

	cp.HexInput.Text = "  #11aaff  "
	cp.HexInput.FocusLost:Fire()
	assertEq(cp:Get(), "#11AAFF", "FocusLost normalized hex to #11AAFF")
	assertEq(cp.Color.R, 17, "Parsed R=17")
	assertEq(cp.Color.G, 170, "Parsed G=170")
	assertEq(cp.Color.B, 255, "Parsed B=255")

	-- Reload from JSON config
	local env2 = resetWorldAndRun({ mockFiles = sharedFiles })
	assertEq(env2.uiState.controls.ChamsFillColorPicker:Get(), "#11AAFF", "Reloaded custom Hex color from MainConfig.json")
end

-- Suite 18: Combat -> Gun Mods (Instant Bullets, No Recoil + Reduction %, No Reload/Aiming Slowdown)
do
	local env = resetWorldAndRun()
	_G.CharacterStates = {
		ReloadingMovementSpeed = 0.4,
		OverrideReloadingMovementSpeed = 0.3,
		CanSprintReload = false,
		AimingMovementSpeed = 0.5,
	}

	-- 1. Instant Bullets (non-mutating Velocity=100000 & Gravity=0)
	local origFiring = { Velocity = 450, Gravity = -25, MaxRange = 300 }
	local origConfig = {
		Player = env.localPlayer,
		Settings = { Firing = origFiring },
		Events = {},
	}
	env.uiState.controls.InstantBulletsToggle:Set(true)
	env.bulletHandlerMod._mockModule:Fire(Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), 1, 501, origConfig)
	assertEq(#env.bulletFireCalls, 1, "BulletHandler.Fire invoked")
	local sentFiring = env.bulletFireCalls[1].config.Settings.Firing
	assertEq(sentFiring.Velocity, 100000, "Instant Bullets injected Velocity=100000")
	assertEq(sentFiring.Gravity, 0, "Instant Bullets injected Gravity=0")
	assertEq(origFiring.Velocity, 450, "Caller original Velocity untouched")
	assertEq(origFiring.Gravity, -25, "Caller original Gravity untouched")

	-- 2. No Recoil + Recoil Reduction 100% -> 50% -> OFF restore
	env.uiState.controls.NoRecoilToggle:Set(true)
	assertEq(env.judgeSettings._mockModule.Recoil, 0, "No Recoil 100% zeroed GunCache Recoil")
	assertEq(env.judgeSettings._mockModule.CameraShake, 0, "No Recoil 100% zeroed CameraShake")
	assertEq(env.judgeSettings._mockModule.RecoilProfile.Vertical, 0, "No Recoil 100% zeroed nested RecoilProfile.Vertical")
	assertEq(env.judgeSettings._mockModule.Spread, 3.2, "No Recoil preserved Spread")
	assertEq(env.judgeSettings._mockModule.Damage, 45, "No Recoil preserved Damage")

	env.uiState.controls.RecoilReductionSlider:Set(50)
	assertNear(env.judgeSettings._mockModule.Recoil, 1.2, 0.001, "Recoil Reduction 50% scaled 2.4 -> 1.2")
	assertNear(env.judgeSettings._mockModule.RecoilProfile.Vertical, 0.75, 0.001, "Recoil Reduction 50% scaled nested 1.5 -> 0.75")

	env.uiState.controls.NoRecoilToggle:Set(false)
	assertNear(env.judgeSettings._mockModule.Recoil, 2.4, 0.001, "Restored Recoil 2.4 when No Recoil OFF")
	assertNear(env.judgeSettings._mockModule.RecoilProfile.Vertical, 1.5, 0.001, "Restored RecoilProfile.Vertical 1.5 when No Recoil OFF")

	-- 3. No Reload Slowdown & No Aiming Slowdown
	env.char:SetAttribute("ReloadingMovementSpeed", 0.4)
	env.char:SetAttribute("AimingMovementSpeed", 0.5)
	env.hum.JumpPower = 30
	env.uiState.controls.NoReloadSlowdownToggle:Set(true)
	env.uiState.controls.NoAimingSlowdownToggle:Set(true)
	assertEq(env.char:GetAttribute("ReloadingMovementSpeed"), nil, "Cleared ReloadingMovementSpeed attr")
	assertEq(_G.CharacterStates.ReloadingMovementSpeed, nil, "Cleared CharacterStates.ReloadingMovementSpeed")
	assertEq(_G.CharacterStates.OverrideReloadingMovementSpeed, nil, "Cleared CharacterStates.OverrideReloadingMovementSpeed")
	assertEq(_G.CharacterStates.CanSprintReload, true, "Set CharacterStates.CanSprintReload=true")
	assertEq(env.char:GetAttribute("AimingMovementSpeed"), nil, "Cleared AimingMovementSpeed attr")
	assertEq(_G.CharacterStates.AimingMovementSpeed, nil, "Cleared CharacterStates.AimingMovementSpeed")
	assertEq(env.hum.JumpPower, 50, "Restored JumpPower from ADS 30 to 50")
	_G.CharacterStates = nil
end

-- Suite 19: Visuals -> ESP (Chams <= 25 Shared Quota, Thermal AlwaysOnTop, Inline Tags/Dist, Multi-Segment Healthbar, SafeZone Player Visibility)
do
	local env = resetWorldAndRun()
	local mk = env.makeInstance
	local u = env.uiState.controls

	-- Setup players: HostilePlayer (HP 70, holding JUDGE), FriendPlayer (friend + same Team + ProtectFromPlayers, unarmed),
	-- SafeZoneEnemy (ProtectFromPlayers + RushPVE), TeamPlayer (same team, non-friend -> excluded), ProtectedNpc & DeadNpc (excluded), ValidNpc
	local _, hostileMdl = env.addMockPlayer("HostilePlayer", 701, Vector3.new(0, 3, -15), { hp = 70, maxHp = 100 })
	local gunTool = mk("Tool", "JUDGE", hostileMdl)
	mk("Folder", "GunStatus", gunTool)

	env.localPlayer.Team = "Alpha"
	env.char:SetAttribute("RushPVE", true)
	env.setFriend(702, true)
	local _, friendMdl = env.addMockPlayer("FriendPlayer", 702, Vector3.new(2, 3, -18), { team = "Alpha" })
	friendMdl:SetAttribute("ProtectFromPlayers", true)

	local _, safeEnemyMdl = env.addMockPlayer("SafeZoneEnemy", 704, Vector3.new(-4, 3, -20))
	safeEnemyMdl:SetAttribute("ProtectFromPlayers", true)
	safeEnemyMdl:SetAttribute("RushPVE", true)

	local _, teamMdl = env.addMockPlayer("TeamPlayer", 703, Vector3.new(-2, 3, -18), { team = "Alpha" })

	local npcMdl = spawnZombie(env, "Nightbound Wraith", Vector3.new(4, 3, -22), 100)
	local protNpc = spawnZombie(env, "SafeNpc", Vector3.new(6, 3, -22), 100)
	protNpc:SetAttribute("ProtectFromPlayers", true)
	local deadAttrNpc, deadAttrHum = spawnZombie(env, "DeadAttrNpc", Vector3.new(8, 3, -22), 100)
	deadAttrHum:SetAttribute("Died", true)

	u.AdvEspEnabledToggle:Set(true)
	u.AdvEspTeamCheckToggle:Set(true)
	u.FriendCheckToggle:Set(true)
	u.NpcEspEnabledToggle:Set(true)
	u.ChamsEnabledToggle:Set(true)
	u.NpcChamsToggle:Set(true)
	u.BoxesFullToggle:Set(true)
	u.BoxesGradientToggle:Set(true)
	u.HealthbarEnabledToggle:Set(true)
	u.HealthTextToggle:Set(true)
	u.HealthbarGradientToggle:Set(true)
	u.WeaponsTextToggle:Set(true)
	u.DistanceCheckToggle:Set(true)
	u.DistancePosDropdown:Set({ "Top" })
	u.NamesEnabledToggle:Set(true)
	u.SkeletonEspToggle:Set(true)
	u.SkeletonNpcToggle:Set(true)

	-- Add 26 loot containers to ensure global Highlight quota stays strictly <= 25
	for i = 1, 26 do
		local bag = mk("Model", "LootBag_" .. i, env.lootFolder)
		env.addTag(bag, "Loot")
		local bp = mk("Part", "Part", bag)
		bp.Position = Vector3.new(0, 3, -30 - i)
		bag.PrimaryPart = bp
		mk("ProximityPrompt", "OpenLootTable", bp).Enabled = true
	end
	u.EspMasterToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)

	local activeHl = 0
	for _, hl in ipairs(createdHighlights) do
		if hl.Parent ~= nil then activeHl = activeHl + 1 end
	end
	assertTrue(activeHl <= 25, "Global Highlight budget strictly <= 25 across Chams + NPC + World ESP")

	-- Verify Chams applied to HostilePlayer, FriendPlayer, SafeZoneEnemy, ValidNpc, and excluded TeamPlayer/ProtectedNpc/DeadNpc
	local hostHl = hostileMdl:FindFirstChild("BR_Highlight")
	assertTrue(hostHl ~= nil, "HostilePlayer got Chams Highlight")
	u.ChamsThermalToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)
	hostHl = hostileMdl:FindFirstChild("BR_Highlight")
	assertNear(hostHl.FillTransparency, 0.05, 0.01, "ChamsThermal set solid FillTransparency=0.05")
	assertEq(hostHl.DepthMode, "AlwaysOnTop", "Chams Highlight uses AlwaysOnTop")
	assertEq(hostHl.FillColor.R, 123, "ChamsThermal uses Chams Fill Color R (#7B6BFF)")
	assertEq(hostHl.FillColor.B, 255, "ChamsThermal uses Chams Fill Color B (#7B6BFF)")

	local friendHl = friendMdl:FindFirstChild("BR_Highlight")
	assertTrue(friendHl ~= nil, "FriendPlayer got Chams Highlight despite same Team + ProtectFromPlayers")
	assertEq(friendHl.FillColor.R, 123, "FriendPlayer Chams keeps Chams Fill Color (not overwritten green)")
	assertEq(friendHl.FillColor.B, 255, "FriendPlayer Chams Fill B=255")
	assertTrue(safeEnemyMdl:FindFirstChild("BR_Highlight") ~= nil, "SafeZoneEnemy player stays visible despite ProtectFromPlayers/RushPVE")
	assertTrue(npcMdl:FindFirstChild("BR_Highlight") ~= nil, "Valid NPC got NPC Chams Highlight")
	assertEq(teamMdl:FindFirstChild("BR_Highlight"), nil, "TeamCheck excluded non-friend TeamPlayer from Chams")
	assertEq(protNpc:FindFirstChild("BR_Highlight"), nil, "HeatVision ProtectFromPlayers still excluded SafeNpc")
	assertEq(deadAttrNpc:FindFirstChild("BR_Highlight"), nil, "HeatVision Died attr excluded DeadAttrNpc")

	-- Verify 2D EspGui elements rendered for HostilePlayer + FriendPlayer + SafeZoneEnemy + ValidNPC (4 visible)
	local espGui = env.uiState.espGui
	assertTrue(espGui ~= nil, "BlackoutRevivalEspUI created")
	local visibleTargets = 0
	local sawHostileInline = false
	local sawFriendInline = false
	local sawSafeEnemyTag = false
	local sawJudgeWeapon = false
	local sawHp70Green = false
	local sawGradientSlices = false
	local sawUnarmedHidden = false
	local sawSkeletonBone = false
	for _, entry in ipairs(espGui:GetChildren()) do
		if entry.Name == "BR_EspTarget" and entry.Visible then
			visibleTargets = visibleTargets + 1
			local nameLbl = entry:FindFirstChild("NameLbl")
			local wepLbl = entry:FindFirstChild("WeaponLbl")
			local distLbl = entry:FindFirstChild("DistLbl")
			local hpText = entry:FindFirstChild("HpText")
			if string.find(nameLbl.Text, "#FF4444", 1, true) and string.find(nameLbl.Text, "(E)", 1, true) and string.find(nameLbl.Text, "HostilePlayer", 1, true) and string.find(nameLbl.Text, "[15]", 1, true) then
				sawHostileInline = true
				assertEq(distLbl.Visible, false, "Inline Top Distance hides separate DistLbl")
				assertEq(nameLbl.RichText, true, "NameLbl uses RichText")
				assertEq(nameLbl.TextStrokeTransparency, 0, "NameLbl uses full black outline")
			end
			if string.find(nameLbl.Text, "#22FF22", 1, true) and string.find(nameLbl.Text, "(F)", 1, true) and string.find(nameLbl.Text, "FriendPlayer", 1, true) and string.find(nameLbl.Text, "[18]", 1, true) then
				sawFriendInline = true
				if not wepLbl.Visible then sawUnarmedHidden = true end
			end
			if string.find(nameLbl.Text, "(E)", 1, true) and string.find(nameLbl.Text, "SafeZoneEnemy", 1, true) then
				sawSafeEnemyTag = true
			end
			if wepLbl.Visible and wepLbl.Text == "JUDGE" then sawJudgeWeapon = true end
			if hpText.Visible and hpText.Text == "70" and hpText.TextColor3.G == 255 and hpText.TextColor3.R == 70 then
				sawHp70Green = true
				local seg1 = entry:FindFirstChild("HpSeg_1")
				local seg8 = entry:FindFirstChild("HpSeg_8")
				if seg1 and not seg1.Visible and seg8 and seg8.Visible and seg8.BackgroundColor3.R > 180 then
					sawGradientSlices = true
				end
			end
			if entry:FindFirstChild("Bone_1").Visible then sawSkeletonBone = true end
			assertEq(entry:FindFirstChild("BoxTop").Visible, true, "Boxes Full rendered")
		end
	end
	assertEq(visibleTargets, 4, "Rendered 2D ESP for HostilePlayer + FriendPlayer + SafeZoneEnemy + ValidNPC")
	assertTrue(sawHostileInline, "HostilePlayer rendered inline (E) #FF4444 + Name + [15]")
	assertTrue(sawFriendInline, "FriendPlayer rendered inline (F) #22FF22 + Name + [18]")
	assertTrue(sawSafeEnemyTag, "SafeZoneEnemy rendered (E) tag")
	assertTrue(sawJudgeWeapon, "Weapons Text displayed JUDGE")
	assertTrue(sawUnarmedHidden, "Unarmed player hid WeaponLbl")
	assertTrue(sawHp70Green, "HealthText displayed 70 in bright green")
	assertTrue(sawGradientSlices, "Healthbar Gradient rendered 8-segment Blue->Red bar with missing HP clipped")
	assertTrue(sawSkeletonBone, "Skeleton ESP rendered bone segments")

	-- Verify EnemyColorPicker + Distance Position Bottom mode
	u.EnemyColorPicker:Set("#FF00AA")
	u.DistancePosDropdown:Set({ "Bottom" })
	env.runSvc.RenderStepped:Fire(0.016)
	local sawCustomEnemyHex = false
	local sawBottomDist = false
	for _, entry in ipairs(espGui:GetChildren()) do
		if entry.Name == "BR_EspTarget" and entry.Visible then
			local nameLbl = entry:FindFirstChild("NameLbl")
			local distLbl = entry:FindFirstChild("DistLbl")
			if string.find(nameLbl.Text, "HostilePlayer", 1, true) then
				if string.find(nameLbl.Text, "#FF00AA", 1, true) and not string.find(nameLbl.Text, "[15]", 1, true) then
					sawCustomEnemyHex = true
				end
				if distLbl.Visible and distLbl.Text == "[15]" then
					sawBottomDist = true
				end
			end
		end
	end
	assertTrue(sawCustomEnemyHex, "EnemyColorPicker updated (E) color and Bottom removed inline distance")
	assertTrue(sawBottomDist, "DistancePos=Bottom showed [15] on DistLbl below feet")
end

-- Suite 20: Visuals -> Footsteps & Radar (Footstep Spawn/Fade/Cap<=40 & Direction ESP)
do
	local env = resetWorldAndRun()
	local u = env.uiState.controls
	env.localPlayer.Team = "Alpha"
	local _, hostileMdl, _, hostileHrp = env.addMockPlayer("Runner", 801, Vector3.new(10, 3, -20))
	local _, teamMdl, _, teamHrp = env.addMockPlayer("AllyRunner", 802, Vector3.new(-10, 3, -20), { team = "Alpha" })
	local _, _, _, zHrp = spawnZombie(env, "CreepingWraith", Vector3.new(0, 3, -35), 100)

	u.FootstepEspToggle:Set(true)
	u.FootstepMaterialDropdown:Set({ "ForceField" })
	u.FootstepFadeTimeSlider:Set(2.0)
	u.DirectionEspToggle:Set(true)
	u.DirectionTeamCheckToggle:Set(true)
	u.DirectionDistColorsToggle:Set(true)
	u.DirectionCloseDistSlider:Set(30)
	u.DirectionMidDistSlider:Set(100)
	u.DirectionFarDistSlider:Set(260)

	-- First frame records LastPos; moving >= 2.5 studs spawns BR_Footstep parts
	env.runSvc.RenderStepped:Fire(0.016)
	hostileHrp.Position = Vector3.new(10, 3, -24)
	teamHrp.Position = Vector3.new(-10, 3, -24)
	zHrp.Position = Vector3.new(0, 3, -39)
	env.runSvc.RenderStepped:Fire(0.016)

	local fsCount = 0
	local sampleFs = nil
	for _, ch in ipairs(Workspace:GetChildren()) do
		if ch.Name == "BR_Footstep" then
			fsCount = fsCount + 1
			sampleFs = ch
		end
	end
	assertEq(fsCount, 2, "Spawned BR_Footstep for hostile player + NPC (skipped Team Ally)")
	assertEq(sampleFs.Material, Enum.Material.ForceField, "Footstep used selected ForceField material")
	assertNear(sampleFs.Transparency, 0.2, 0.01, "Initial footstep transparency 0.2")

	-- Verify fade and expiry after FadeTime (2.0s)
	env.advanceClock(1.0)
	env.runSvc.RenderStepped:Fire(0.016)
	assertTrue(sampleFs.Transparency > 0.5, "Footstep faded after 1.0s")
	env.advanceClock(1.2)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(Workspace:FindFirstChild("BR_Footstep"), nil, "Expired Footstep destroyed after FadeTime")

	-- Verify Direction ESP indicators & distance colors (Runner ~24m -> Close #FF4444, Wraith ~39m -> Mid #FFA500)
	local dirCount = 0
	local sawClose = false
	local sawMid = false
	for _, ch in ipairs(env.uiState.espGui:GetChildren()) do
		if ch.Name == "BR_DirArrow" and ch.Visible then
			dirCount = dirCount + 1
			local arr = ch:FindFirstChild("Arrow")
			if arr.BackgroundColor3.R == 255 and arr.BackgroundColor3.G == 68 then
				sawClose = true
			elseif arr.BackgroundColor3.R == 255 and arr.BackgroundColor3.G == 165 then
				sawMid = true
			end
		end
	end
	assertEq(dirCount, 2, "Direction ESP showed 2 markers (Hostile + NPC, skipped Team Ally)")
	assertTrue(sawClose, "Close target colored Close Color (#FF4444)")
	assertTrue(sawMid, "Mid target colored Mid Color (#FFA500)")

	-- Test Hide On Screen hides visible on-screen target Runner (at z=-24 directly ahead of camera)
	u.DirectionHideOnScreenToggle:Set(true)
	env.runSvc.RenderStepped:Fire(0.016)
	local visibleAfterHide = 0
	for _, ch in ipairs(env.uiState.espGui:GetChildren()) do
		if ch.Name == "BR_DirArrow" and ch.Visible then
			visibleAfterHide = visibleAfterHide + 1
		end
	end
	assertEq(visibleAfterHide, 0, "DirectionHideOnScreen hid on-screen targets")
	assertTrue(hostileMdl ~= nil and teamMdl ~= nil, "Target model references valid")
end

-- Suite 21: Visuals -> Ambient (Atmosphere Visuals + Camera Fullbright & No Fog + FPS Cooperation)
do
	local env = resetWorldAndRun()
	local u = env.uiState.controls

	-- 1. Atmosphere Visuals applies colors & sliders then cleanly restores on disable
	u.AmbientColorPicker:Set("#3366FF")
	u.AtmosphereColorPicker:Set("#FF8800")
	u.AtmosphereDecayColorPicker:Set("#22AA44")
	u.AtmosphereGlareSlider:Set(4.5)
	u.AtmosphereHazeSlider:Set(3.2)
	u.AtmosphereDensitySlider:Set(0.65)
	u.AmbientEnabledToggle:Set(true)

	assertEq(env.lightingSvc.Ambient.R, 51, "Ambient Color R=51 (#3366FF)")
	assertEq(env.lightingSvc.Ambient.G, 102, "Ambient Color G=102")
	assertEq(env.lightingSvc.Ambient.B, 255, "Ambient Color B=255")
	assertEq(env.lightingSvc.OutdoorAmbient.R, 51, "OutdoorAmbient synced to Ambient Color")
	assertEq(env.atmosphere.Color.R, 255, "Atmosphere Color R=255 (#FF8800)")
	assertEq(env.atmosphere.Color.G, 136, "Atmosphere Color G=136")
	assertEq(env.atmosphere.Decay.R, 34, "Atmosphere Decay R=34 (#22AA44)")
	assertEq(env.atmosphere.Decay.G, 170, "Atmosphere Decay G=170")
	assertNear(env.atmosphere.Glare, 4.5, 0.01, "Atmosphere Glare set to 4.5")
	assertNear(env.atmosphere.Haze, 3.2, 0.01, "Atmosphere Haze set to 3.2")
	assertNear(env.atmosphere.Density, 0.65, 0.01, "Atmosphere Density set to 0.65")

	u.AmbientEnabledToggle:Set(false)
	assertEq(env.lightingSvc.Ambient.R, 40, "Ambient R restored to 40")
	assertEq(env.lightingSvc.OutdoorAmbient.G, 55, "OutdoorAmbient G restored to 55")
	assertEq(env.atmosphere.Color.R, 199, "Atmosphere Color restored")
	assertEq(env.atmosphere.Decay.R, 92, "Atmosphere Decay restored")
	assertNear(env.atmosphere.Glare, 0.2, 0.01, "Atmosphere Glare restored to 0.2")
	assertNear(env.atmosphere.Haze, 2.5, 0.01, "Atmosphere Haze restored to 2.5")
	assertNear(env.atmosphere.Density, 0.45, 0.01, "Atmosphere Density restored to 0.45")

	-- 2. Auto-creates BR_Atmosphere when none exists in Lighting and destroys it on disable
	env.atmosphere:Destroy()
	assertEq(env.lightingSvc:FindFirstChild("Atmosphere"), nil, "Existing Atmosphere removed for fallback test")
	u.AmbientEnabledToggle:Set(true)
	local managedAtmos = env.lightingSvc:FindFirstChild("BR_Atmosphere")
	assertTrue(managedAtmos ~= nil, "Created BR_Atmosphere when Lighting has no Atmosphere")
	assertNear(managedAtmos.Glare, 4.5, 0.01, "BR_Atmosphere inherited Glare=4.5")
	u.AmbientEnabledToggle:Set(false)
	assertEq(env.lightingSvc:FindFirstChild("BR_Atmosphere"), nil, "BR_Atmosphere destroyed on Ambient disable")

	-- 3. Fullbright ON/OFF & FPS Booster GlobalShadows cooperation
	u.FpsBoostToggle:Set(true)
	assertEq(env.lightingSvc.GlobalShadows, false, "FPS Booster disabled GlobalShadows")
	u.FullbrightToggle:Set(true)
	assertEq(env.lightingSvc.Brightness, 2, "Fullbright set Brightness=2")
	assertEq(env.lightingSvc.ClockTime, 14, "Fullbright set ClockTime=14")
	assertEq(env.lightingSvc.Ambient.R, 178, "Fullbright brightened Ambient without AmbientEnabled")
	u.FpsBoostToggle:Set(false)
	assertEq(env.lightingSvc.GlobalShadows, false, "GlobalShadows stays false while Fullbright is active")
	u.FullbrightToggle:Set(false)
	assertEq(env.lightingSvc.GlobalShadows, true, "GlobalShadows restored to true once both Fullbright and FPS Booster are off")
	assertEq(env.lightingSvc.Brightness, 1, "Brightness restored to 1")
	assertEq(env.lightingSvc.ClockTime, 0, "ClockTime restored to 0")

	-- 4. No Fog + Combined Ambient Enabled + RenderStepped override persistence
	local newAtmos = env.makeInstance("Atmosphere", "Atmosphere", env.lightingSvc)
	newAtmos.Density = 0.45
	newAtmos.Haze = 2.5
	u.NoFogToggle:Set(true)
	assertEq(env.lightingSvc.FogStart, 100000, "No Fog set FogStart=100000")
	assertEq(env.lightingSvc.FogEnd, 100000, "No Fog set FogEnd=100000")
	assertEq(newAtmos.Density, 0, "No Fog zeroed Atmosphere.Density")
	assertEq(newAtmos.Haze, 0, "No Fog zeroed Atmosphere.Haze when Ambient disabled")

	-- Combine with Ambient Enabled -> No Fog keeps Density=0 while Ambient controls Glare/Ambient color
	u.AmbientEnabledToggle:Set(true)
	assertEq(newAtmos.Density, 0, "No Fog overrides Atmosphere.Density to 0 even when AmbientEnabled")
	assertNear(newAtmos.Glare, 4.5, 0.01, "Ambient Glare stays active with No Fog")
	assertEq(env.lightingSvc.Ambient.R, 51, "Ambient color takes precedence over Fullbright/default")

	-- Simulate game resetting fog & ambient; RenderStepped re-enforces configured state
	env.lightingSvc.FogEnd = 120
	env.lightingSvc.Ambient = Color3.fromRGB(0, 0, 0)
	env.runSvc.RenderStepped:Fire(0.016)
	assertEq(env.lightingSvc.FogEnd, 100000, "RenderStepped re-applied No Fog after game override")
	assertEq(env.lightingSvc.Ambient.R, 51, "RenderStepped re-applied Ambient Color after game override")

	u.AmbientEnabledToggle:Set(false)
	u.NoFogToggle:Set(false)
	assertEq(env.lightingSvc.FogStart, 20, "FogStart restored to 20")
	assertEq(env.lightingSvc.FogEnd, 250, "FogEnd restored to 250")
	assertNear(newAtmos.Density, 0.45, 0.01, "Atmosphere.Density restored to 0.45")
end

os.clock = origClock
print("ALL_TESTS_PASSED")
