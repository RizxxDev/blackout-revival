-- Template Offline Mock Test Harness (Lua 5.4) for Embedded MenuUI_v3 Automation Scripts
-- Copy and adapt this file alongside your target script (e.g. verify_<game>.lua).
-- Keep strictly Lua 5.4 compatible (no +=, -=, continue, type annotations, math.clamp, or inline if/then/else).

local SCRIPT_DIR = (debug.getinfo(1, "S").source or ""):match("^@(.*[/\\])") or ""
local TARGET_SCRIPT = SCRIPT_DIR .. "your_script.lua" -- TODO: set target script filename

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

-- 1. Optional Static Audit (ban Rayfield/HttpGet/UIGradient + any removed legacy symbols)
do
	local forbidden = {
		"https://sirius.menu/rayfield",
		"HttpGet",
		"UIGradient",
		-- Example: "OldLegacySymbol",
	}
	if TARGET_SCRIPT:sub(-15) ~= "your_script.lua" then
		local f = assert(io.open(TARGET_SCRIPT, "r"), "Failed to open " .. TARGET_SCRIPT)
		local src = f:read("*a")
		f:close()
		for _, pat in ipairs(forbidden) do
			assertEq(string.find(src, pat, 1, true), nil, "Forbidden symbol present: " .. pat)
		end
	end
end

-- 2. Deterministic Mock os.clock & Roblox Value Types
local fakeClock = 100
local origClock = os.clock
os.clock = function()
	return fakeClock
end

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

Vector2 = {}
function Vector2.new(x, y)
	return { X = x or 0, Y = y or 0 }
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
local CFrameMT = {
	__add = function(a, v)
		return CFrame.new(a.Position.X + v.X, a.Position.Y + v.Y, a.Position.Z + v.Z)
	end,
	__mul = function(a, b)
		return CFrame.new(a.Position.X + b.Position.X, a.Position.Y + b.Position.Y, a.Position.Z + b.Z)
	end,
	__index = function(t, k)
		if k == "X" then return t.Position.X end
		if k == "Y" then return t.Position.Y end
		if k == "Z" then return t.Position.Z end
		return CFrame[k]
	end,
}
function CFrame.new(x, y, z, ...)
	if type(x) == "table" and x.X then
		return setmetatable({ Position = x, comps = { x.X, x.Y, x.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1 } }, CFrameMT)
	end
	local rest = { ... }
	local comps = { x or 0, y or 0, z or 0 }
	if #rest == 9 then
		for i = 1, 9 do comps[3 + i] = rest[i] end
	else
		local id = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
		for i = 1, 9 do comps[3 + i] = id[i] end
	end
	return setmetatable({ Position = Vector3.new(comps[1], comps[2], comps[3]), comps = comps }, CFrameMT)
end
function CFrame:GetComponents()
	return table.unpack(self.comps)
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

-- 3. Signal & Instance Tree Mocks (GuiObject vs BasePart Position + Destroy)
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

local function addTag(inst, tag)
	taggedMap[tag] = taggedMap[tag] or {}
	table.insert(taggedMap[tag], inst)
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
		HoldDuration = 1.5,
		MaxActivationDistance = 10,
		ActionText = "",
		ObjectText = "",
		Text = "",
		WalkSpeed = 16,
		Health = 100,
		Sit = false,
		Transparency = 0,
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
		CFrame = CFrame.new(0, 0, 0),
		WorldCFrame = CFrame.new(0, 0, 0),
		MouseButton1Click = newSignal(),
		MouseEnter = newSignal(),
		MouseLeave = newSignal(),
		InputBegan = newSignal(),
		FocusLost = newSignal(),
		Activated = newSignal(),
		PropSignals = {},
		GetPropertyChangedSignal = function(self, propName)
			if not self.PropSignals[propName] then
				self.PropSignals[propName] = newSignal()
			end
			return self.PropSignals[propName]
		end,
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
		FindFirstAncestorWhichIsA = function(self, cls)
			local curr = self.Parent
			while curr do
				if curr:IsA(cls) then return curr end
				curr = curr.Parent
			end
			return nil
		end,
		FindFirstAncestorOfClass = function(self, cls)
			local curr = self.Parent
			while curr do
				if curr.ClassName == cls then return curr end
				curr = curr.Parent
			end
			return nil
		end,
		WaitForChild = function(self, childName)
			return self:FindFirstChild(childName)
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
			if self.ClassName == "Model" and self.PivotCF then
				return self.PivotCF
			end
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

	if inst:IsA("GuiObject") then
		inst.Position = UDim2.new(0, 0, 0, 0)
	end

	setmetatable(inst, {
		__index = function(t, k)
			if k == "Position" and not t:IsA("GuiObject") then
				return t.CFrame.Position
			elseif k == "WorldPosition" then
				return t.WorldCFrame.Position
			end
			return nil
		end,
		__newindex = function(t, k, v)
			if k == "Position" and not t:IsA("GuiObject") then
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
				if k == "Position" and not t:IsA("GuiObject") then
					rawset(t, "CFrame", CFrame.new(v))
					return
				end
				rawset(t, k, v)
				if k == "Parent" and v ~= nil then
					table.insert(v.Children, t)
				end
			end,
			__index = function(t, k)
				if k == "Position" and not t:IsA("GuiObject") then
					return t.CFrame.Position
				end
				return nil
			end,
		})
	end,
}

-- 4. World & Services Builder (Supports responsive viewportSize + mockFiles)
local function resetWorldAndRun(opts)
	fakeClock = 100
	createdHighlights = {}
	taggedMap = {}

	local serverTime = 1000
	Workspace = makeInstance("Workspace", "Workspace", nil)
	Workspace.DescendantAdded = newSignal()
	Workspace.DescendantRemoving = newSignal()
	Workspace.GetServerTimeNow = function()
		return serverTime
	end

	local initVp = (type(opts) == "table" and opts.viewportSize) or Vector2.new(1920, 1080)
	Workspace.CurrentCamera = {
		CFrame = CFrame.new(0, 5, 0),
		ViewportSize = initVp,
	}

	local char = makeInstance("Model", "PlayerChar", Workspace)
	local hrp = makeInstance("Part", "HumanoidRootPart", char)
	hrp.CFrame = CFrame.new(0, 3, 0)
	local hum = makeInstance("Humanoid", "Humanoid", char)

	local localPlayer = makeInstance("Player", "Tester", nil)
	localPlayer.Character = char
	localPlayer.CharacterAdded = newSignal()
	localPlayer.Idled = newSignal()
	makeInstance("PlayerGui", "PlayerGui", localPlayer)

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
	}

	local proximitySvc = { Enabled = true }
	local runSvc = {
		RenderStepped = newSignal(),
		Stepped = newSignal(),
		Heartbeat = newSignal(),
	}
	local userInputSvc = {
		InputBegan = newSignal(),
		InputChanged = newSignal(),
		InputEnded = newSignal(),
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
				local valStr = (type(v) == "boolean" or type(v) == "number") and tostring(v) or string.format("%q", tostring(v))
				table.insert(parts, string.format("%q:%s", tostring(k), valStr))
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end,
		JSONDecode = function(_, str)
			local out = {}
			if type(str) ~= "string" then return out end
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

	-- TODO: Add game-specific tagged models, attributes, and Remotes here

	local virtualUserClicks = 0
	local virtualUserSvc = {
		CaptureController = function() end,
		ClickButton2 = function() virtualUserClicks = virtualUserClicks + 1 end,
	}

	local mockFiles = (type(opts) == "table" and opts.mockFiles) or {}
	makefolder = function() end
	writefile = function(path, content) mockFiles[path] = content end
	readfile = function(path) return mockFiles[path] end
	isfile = function(path) return mockFiles[path] ~= nil end

	-- Coroutine scheduler mock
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

	local firedPrompts = {}
	fireproximityprompt = function(p)
		table.insert(firedPrompts, p)
	end

	local clipboardData = nil
	setclipboard = function(str) clipboardData = str end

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
			if name == "TweenService" then return tweenSvc end
			if name == "HttpService" then return httpSvc end
			if name == "CoreGui" then return coreGui end
		end,
	}

	-- In target script, expose Window._testRefs into _G.__SCRIPT_TEST_UI when _G.__SCRIPT_TEST_CAPTURE is true
	_G.__SCRIPT_TEST_CAPTURE = true
	_G.__SCRIPT_TEST_UI = nil

	local chunk, err = loadfile(TARGET_SCRIPT)
	if not chunk then error("Load failed: " .. tostring(err)) end
	chunk()

	return {
		uiState = _G.__SCRIPT_TEST_UI,
		mockFiles = mockFiles,
		coreGui = coreGui,
		stepTasks = stepTasks,
		spawned = spawned,
		firedPrompts = firedPrompts,
		replicatedStorage = replicatedStorage,
		runSvc = runSvc,
		userInputSvc = userInputSvc,
		setServerTime = function(t) serverTime = t end,
		advanceClock = function(dt) fakeClock = fakeClock + dt end,
		getClipboard = function() return clipboardData end,
		getVirtualUserClicks = function() return virtualUserClicks end,
		char = char,
		hrp = hrp,
		hum = hum,
		localPlayer = localPlayer,
		proximitySvc = proximitySvc,
	}
end

-- 5. Example Test Cases (Uncomment and adapt to your script's MenuUI_v3 controls & gameplay)
--[[
-- Wide (1920x1080 -> 680x420, 180px sidebar, 2 cols) vs Narrow (440x600 -> 400px, 120px sidebar, 1 col)
local env = resetWorldAndRun({ viewportSize = Vector2.new(1920, 1080) })
local ui = env.uiState
assertEq(ui.layout.winWidth, 680, "Wide width 680")
assertEq(ui.layout.numCols, 2, "Wide mode 2 columns")

-- Minimize (52 px) & RightShift toggle
ui.minimizeBtn.MouseButton1Click:Fire()
assertEq(ui.mainWindow.Size.Y.Offset, 52, "Minimized to 52px header")
env.userInputSvc.InputBegan:Fire({ KeyCode = Enum.KeyCode.RightShift }, false)
assertEq(ui.mainWindow.Visible, false, "RightShift hides window")

-- Instant Interactions zeroing + restore
env.uiState.controls.InstantInteractionsToggle:Set(true)
env.uiState.controls.InstantInteractionsToggle:Set(false)

-- ESP Cap <= 25 + Clear on OFF
env.uiState.controls.EspMasterToggle:Set(true)
local activeHlCount = 0
for _, hl in ipairs(createdHighlights) do
	if hl.Parent ~= nil then activeHlCount = activeHlCount + 1 end
end
assertTrue(activeHlCount <= 25, "ESP capped at <= 25 highlights")
env.uiState.controls.EspMasterToggle:Set(false)

-- Full Cleanup zero-leak check (via close button X or Delete GUI button)
ui.closeBtn.MouseButton1Click:Fire()
assertEq(ui.screenGui.Parent, nil, "ScreenGui destroyed")
assertEq(ui.notifGui.Parent, nil, "NotifGui destroyed")
assertEq(Workspace.DescendantAdded.CountConnected(), 0, "DescendantAdded disconnected")
assertEq(env.runSvc.Heartbeat.CountConnected(), 0, "Heartbeat disconnected")
assertEq(env.userInputSvc.InputBegan.CountConnected(), 0, "InputBegan disconnected")
env.stepTasks(3)
assertEq(#env.spawned, 0, "All background loops exited")
]]

os.clock = origClock
print("HARNESS_TEMPLATE_OK")
