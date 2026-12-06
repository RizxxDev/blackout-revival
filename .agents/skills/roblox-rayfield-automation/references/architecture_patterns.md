# Architecture & Implementation Patterns (Lua 5.4 + Luau)

Battle-tested patterns extracted from single-file Roblox automation scripts. Every snippet below is valid in both **Roblox Luau** and **standard Lua 5.4**.

---

## 1. Standard 12-Section Single-File Layout

1. **Services** (`Players`, `Workspace`, `VirtualUser`, `CollectionService`, `ReplicatedStorage`, `ProximityPromptService`, `RunService`, `UserInputService`, `TweenService`, `HttpService`)
2. **Constants & Configuration** (`CONFIG_FOLDER`, `CONFIG_FILE`, `MAX_HIGHLIGHTS = 25`, `MAX_NOTIFICATIONS = 5`, `THEME`, `NOTIF_TYPES`, `ESP_COLORS`, `BUSY_TASK_LOCKS`, exact/keyword prompt maps)
3. **State, Lifecycle & `trackConnection`** (`Running`, `Connections`, toggles, session state, `Stats`, `UIState`, forward UI refs)
4. **Character, Transition & Busy Guards** (`getCharacterParts`, `isStationTransitioning`, `isPlayerBusy`, carrying-state helpers, `getWorkCFrame`)
5. **Prompt Cache, Geometry & Classification** (incremental `TrackedPrompts` + `OriginalPrompts`, `safeFirePrompt`, `getTaggedSafe`)
6. **UI & Teleport Helpers** (deduplicated `updateStatusUI`, `teleportIfAllowed`, `isWithinDistance`)
7. **Domain Handlers (Tag/Remote-Specific Modules)** (prioritized `find*` + `run*` step functions)
8. **Timing Minigames & Passive Remotes** (`ensure*RemoteBound`, `RunService.Heartbeat` timing helpers, debounced `stop*Session`)
9. **ESP / Highlight Manager (`<= 25`)** (`clearHighlights`, `refreshHighlights`)
10. **Unified Priority Scheduler & ESP Loops** (`task.spawn` loops gated by `while Running do`)
11. **Character Events, Anti-AFK, Debug Scanner & Full Cleanup**
12. **Embedded `MenuUI_v3` UI (`initMenuUIv3`), Notifications & Auto JSON Config**

---

## 2. Dual Lua 5.4 + Luau Compatibility Rules

Because offline verification uses `luac -p` (Lua 5.4) alongside a pure Lua 5.4 mock harness, strictly follow these rules:

| Avoid (Luau-only / Offline Incompatible) | Use Instead (Lua 5.4 + Luau) |
|---|---|
| `x += 1` / `x -= 1` | `x = x + 1` / `x = x - 1` |
| `continue` inside loops | Nested `if ... then ... end` around remaining body |
| Type annotations (`a: number`) | Untyped parameters (`local function foo(a)`) |
| `math.clamp(v, lo, hi)` | Custom `clampNum(v, lo, hi)` helper |
| `if cond then a else b` | Standard `if ... then ... end` or `(cond and a or b)` when `a` is non-false/non-nil |
| `obj:FindFirstChild("A") and obj.A.B` | `local a = obj and obj:FindFirstChild("A"); local b = a and a:FindFirstChild("B")` |
| `inst.CustomProp = val` on `Instance`s | Store custom metadata in a separate Lua lookup table |
| > 200 locals in one function/file scope | Group Section 12 helpers & builders inside `initMenuUIv3()` |

> Always check `prompt.Enabled` before falling back with `or` between two prompts; otherwise a disabled primary prompt (`truthy` Instance) shadows a ready secondary prompt.

---

## 3. Connection Hygiene & `fullCleanup()`

Every event connection MUST go through `trackConnection(conn)`:

```lua
local Connections = {}

local function trackConnection(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end
```

Full teardown must gracefully release active server-locked sessions before tearing down local state:

```lua
local function fullCleanup()
	if ActiveSessionId ~= nil and SessionAutoManaged then
		stopActiveSession(true)
	end
	Running = false
	AutoMain = false
	EspEnabled = false
	AutoFarmPaused = false
	ActiveSessionId = nil

	for _, conn in ipairs(Connections) do
		pcall(function()
			if conn and conn.Disconnect then
				conn:Disconnect()
			end
		end)
	end
	Connections = {}

	restoreAllPrompts()
	clearHighlights()

	local character = LocalPlayer and LocalPlayer.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			pcall(function()
				humanoid.WalkSpeed = 16
			end)
		end
	end

	UIState.CapturingKeybind = false
	UIState.MenuVisible = false
	UIState.ConfigControls = {}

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
```

---

## 4. Character, Transition & Busy Guards

```lua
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

local function isPlayerBusy(rootPart)
	if MinigameSessionId ~= nil then
		return true, "Minigame"
	end
	if ActiveSessionId ~= nil then
		return true, "ActiveSession"
	end
	if rootPart and rootPart.Anchored == true then
		return true, "Anchored"
	end
	if ProximityPromptService and ProximityPromptService.Enabled == false then
		return true, "PromptLocked"
	end
	if LocalPlayer then
		local lock = LocalPlayer:GetAttribute("TaskLock")
		if lock and BUSY_TASK_LOCKS[lock] then
			return true, lock
		end
	end
	return false, nil
end
```

Always check `humanoid.Sit` and world transition attributes (e.g., `Workspace:GetAttribute("StaticTransitioning") == true`) before acting.

---

## 5. Incremental `ProximityPrompt` Cache & Instant Restore

Avoid calling `Workspace:GetDescendants()` inside loops. Seed once on startup and track incrementally:

```lua
local TrackedPrompts = {}
local OriginalPrompts = {}

local function registerPrompt(inst)
	if inst and inst:IsA("ProximityPrompt") then
		TrackedPrompts[inst] = true
		if PromptEnabled then
			if OriginalPrompts[inst] == nil then
				OriginalPrompts[inst] = inst.HoldDuration
			end
			inst.HoldDuration = 0
		end
	end
end

local function unregisterPrompt(inst)
	if inst and inst:IsA("ProximityPrompt") then
		TrackedPrompts[inst] = nil
		OriginalPrompts[inst] = nil
	end
end

for _, desc in ipairs(Workspace:GetDescendants()) do
	registerPrompt(desc)
end
trackConnection(Workspace.DescendantAdded:Connect(registerPrompt))
trackConnection(Workspace.DescendantRemoving:Connect(unregisterPrompt))
```

Restore original durations cleanly when `PromptEnabled` becomes `false` or inside `fullCleanup()`. Guard `fireproximityprompt` with `pcall` and verify `prompt.Enabled` and `ProximityPromptService.Enabled ~= false` first.

---

## 6. Safe Targeting, `WorkPosition` & Teleport Re-Validation

Prefer server-designated standing attachments (`WorkPosition`) over arbitrary pivots:

```lua
local function getWorkCFrame(attachmentOrPart, fallbackPos)
	if attachmentOrPart then
		if attachmentOrPart:IsA("Attachment") then
			return attachmentOrPart.WorldCFrame + Vector3.new(0, 3, 0)
		elseif attachmentOrPart:IsA("BasePart") then
			return CFrame.new(attachmentOrPart.Position + Vector3.new(0, 3, 0))
		end
	end
	if fallbackPos then
		return CFrame.new(fallbackPos + Vector3.new(0, 3, 0))
	end
	return nil
end

local function teleportIfAllowed(rootPart, targetCFrame, minDist)
	if not AutoTeleport or not rootPart or not targetCFrame or rootPart.Anchored == true then
		return false
	end
	local threshold = minDist or 2
	if (rootPart.Position - targetCFrame.Position).Magnitude > threshold then
		rootPart.CFrame = targetCFrame
		task.wait(0.15)
		return true
	end
	return false
end
```

> After `teleportIfAllowed(...)` returns (since it yields `0.15s`), **re-validate** `Running`, pause state, session lock, target readiness, and `prompt.Enabled` before firing the prompt.

---

## 7. Lazy Remote Binding & `Heartbeat` Minigames

Bind remotes lazily via `ensure*RemoteBound()` both at load time and inside the scheduler loop in case `ReplicatedStorage` replicates children late. Deduplicate timing attempts by sequence/cycle ID using `Workspace:GetServerTimeNow()`:

```lua
local function stepAutoMinigame()
	if not Running or not AutoMain or AutoFarmPaused or not SessionId or SessionBypass or not ActiveCycle or not MinigameRemote then
		return
	end
	local cycle = ActiveCycle
	if LastAttemptSeq == cycle.Sequence then
		return
	end
	local hitStart = tonumber(cycle.HitStart)
	local hitEnd = tonumber(cycle.HitEnd)
	if not hitStart or not hitEnd or hitEnd <= hitStart then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local center = (hitStart + hitEnd) * 0.5
	if now >= center and now <= hitEnd then
		LastAttemptSeq = cycle.Sequence
		pcall(function()
			MinigameRemote:FireServer("Attempt", SessionId, cycle.Sequence, now)
		end)
	end
end
```

---

## 8. Anti-Cancel Active Session State Machine

When a server locks the player into an interactive session (`StartScanning`, etc.) and moves items/work out of their folder while animating:

1. **Reset idle state** on `"Session"`, `"Cycle"`, `"Result"`, visual busy events (`"Preparing"`, `"Pickup"`, `"Scan"`), or whenever new valid items appear.
2. **Start idle countdown (`IdleSince = os.clock()`) ONLY on the server-authoritative `"Idle"` event**—never solely because folder child count momentarily reaches `0`.
3. **Debounce stop calls** (`0.6s`) via `stopSession(false)` so the loop does not spam `StopScanning` while waiting for `"End"`, using `stopSession(true)` on immediate user actions (Toggle OFF, Keybind Pause, `Delete GUI`).
4. **Protect manual sessions**: Set `SessionAutoManaged = true` only when started by automation (or while `AutoMain` is active). Never auto-exit a manual session when `AutoMain` is `false`.

---

## 9. Priority 0 Preemption & Passive Background Remotes

- **Passive Background Remotes** (e.g., playtime paycheck claims): Run cleanly right before `isPlayerBusy(rootPart)` without teleporting or interrupting active work. Track claimed IDs, guard eligibility attributes, apply a `10s` in-flight timeout, and enforce a `5s` backoff on failures.
- **Urgent Priority 0 Preemption** (e.g., low-stamina energy drink):
  1. Evaluate `urgentRecovery = hasUrgentRecovery(character, rootPart)` (checks threshold, stock/availability, and mode guards) before `isPlayerBusy`.
  2. While `urgentRecovery` is `true`, issue debounced stop remotes for blocking active sessions (`Checkout`, `Crank`) and wait for `End`/`Stopped`.
  3. Once unbusy, run Priority 0 at the top of the action branch (immediately disposing blocking hand items like `CarryingTrash` straight to `Dumpster`, then executing recovery) before lower-priority tasks.

---

## 10. ESP / Highlight Manager (`<= 25`)

Cap active `Highlight`s at `MAX_HIGHLIGHTS = 25` to protect frame rate and rendering limits:

1. Collect enabled targets into `{ adornee, category, dist }`, deduplicating by `seenAdornee[adornee]`.
2. `table.sort(candidates, function(a, b) return a.dist < b.dist end)`.
3. Slice `1..math.min(#candidates, MAX_HIGHLIGHTS)` into `desired`.
4. Destroy stale `Highlight`s not in `desired`, then create or recolor `Instance.new("Highlight")` parented to `adornee`.

---

## 11. Debug Prompt Scanner Pattern

Iterate `TrackedPrompts`, classify each live prompt (`isInsidePlayerCharacter` vs exact table vs keyword fallback), compute distance from `HumanoidRootPart`, log formatted lines `[CATEGORY] Enabled=... | Dist=... | MaxDist=... | Action=... | Object=... | Path=...` via `print(...)`, update the Debug paragraph summary (plus up to 5 unmatched enabled samples), and copy details via `setclipboard` if available.
