---
name: roblox-rayfield-automation
description: >-
  Guides the creation, refactoring, and offline verification of single-file
  Roblox Luau auto-farm, QoL, ESP, and utility scripts using the embedded custom
  MenuUI_v3 UI system from design.md (zero external Rayfield/HttpGet
  dependency). Use when the user asks to build or extend a Roblox automation
  script with the custom MenuUI_v3 GUI, integrate decompiled game modules
  (Remotes, CollectionService tags, ProximityPrompts, attributes), or add
  offline Lua 5.4 mock unit tests.
---

# Roblox MenuUI_v3 Automation (`design.md`)

Build reliable, single-file Roblox automation and utility scripts with an
embedded, zero-dependency **`MenuUI_v3`** custom interface (`design.md`),
tightly aligned with real server contracts and verified offline before touching
a live executor.

## References (Progressive Disclosure)

Load only the reference file needed for the current step:

- [MenuUI_v3 Design System & API](./references/menu_ui_v3.md) — Embedded
  `ScreenGui` engine (`THEME` palettes, responsive wide/narrow sizing, aligned
  `52 px` headers, grouped sidebar sections/pages, sub-tabs with per-page memory,
  2-column cards, 7 card elements, `window:Notify` stack, `RightShift` + keybind
  capture isolation, Lua 5.4 `200`-local wrapper `initMenuUIv3()`, and auto JSON
  config persistence).
- [Architecture & Implementation Patterns](./references/architecture_patterns.md)
  — Single-file 12-section order, `trackConnection`/`fullCleanup`, busy &
  transition guards, incremental prompt cache, timing minigames, anti-cancel
  session state machines, Priority 0 preemption, passive background remotes, ESP
  (`<= 25`), Debug Prompt Scanner, and Lua 5.4 + Luau compatibility rules.
- [Offline Mock Test Harness Template](./references/mock_test_harness.lua) —
  Standalone Lua 5.4 mock Roblox environment (`os.clock` control, signals,
  instances with `GuiObject` vs `BasePart` `Position`, `TweenService`,
  `HttpService`, `UserInputService`, `Highlight` tracker, responsive viewport
  testing, and coroutine scheduler) to adapt for offline verification.

## Workflow

### Phase 0: Initialize & Maintain Project Knowledge Base (`docs/`)

Every project built with this skill MUST maintain a modular `docs/` knowledge base and an automatic workspace rule:

1. **Starting a New Project (when `docs/` does not exist yet)**:
   Create the following starter structure alongside the project scripts (write prose in the user's language, keeping technical terms, symbol names, paths, and code snippets in English):
   - `docs/README.md` — Project overview, directory map, **Living Docs Update Checklist**, and changelog.
   - `docs/architecture.md` — 12-section script architecture, `MenuUI_v3` UI layout, lifecycle (`trackConnection`/`fullCleanup`), and offline test suite overview.
   - `docs/bugs-and-pitfalls.md` — Post-mortem log (**Symptoms**, **Root Cause**, **Solution / Mandatory Rule**, **Code Reference**) pre-seeded with critical pitfalls (`200`-local Lua 5.4 ceiling, Luau-only syntax/`math.clamp`, no custom fields on `Instance`, prompt shadowing, highlight cap, zero-leak cleanup).
   - `docs/game-modules/README.md` & `docs/game-modules/raw/` — Structured module summaries (`<module>.md`) plus unmodified raw decompiled sources/dumps (`raw/<module>.lua|.txt`).
   - `docs/features/` — Step-by-step implementation recipes for each major feature (`<feature>.md`: game contracts, hooks/remotes, edge cases, cleanup, and test suite).
   - `.agents/rules/project-docs.md` (`trigger: always_on`) — Enforces reading `docs/README.md` + `docs/bugs-and-pitfalls.md` before coding and updating `docs/` whenever new modules, features, or bugs appear.
2. **Working in an Existing Project (`docs/` already exists)**:
   - Read `docs/README.md` and `docs/bugs-and-pitfalls.md` before designing or editing code.
   - Archive any newly shared decompiled module or DataModel dump in `docs/game-modules/raw/` and add/update its summary in `docs/game-modules/`.
   - Document every newly added or changed feature in `docs/features/` (how to build it from the game modules, remote contracts, and cleanup).
   - Append every newly discovered bug, runtime failure, or pitfall to `docs/bugs-and-pitfalls.md` so the mistake is never repeated.

### Phase 1: Inspect Game Internals & Safety Guards

1. Read any decompiled game modules, remote logs, or existing script files the
   user provides before writing automation logic.
2. Map the **authoritative server contracts**:
   - `CollectionService` tags and model name prefixes (prefer tags/exact paths
     over brittle workspace text guessing).
   - `ProximityPrompt` names, parent chains, `WorkPosition` attachments, and
     server-side range limits.
   - `RemoteEvent` / `RemoteFunction` actions, payload schemas, and server time
     usage (`Workspace:GetServerTimeNow()`).
   - `LocalPlayer`, `Character`, model, and `Workspace` attributes controlling
     eligibility, cooldowns, capacity, and locks (`TaskLock`, `InUse`,
     `Broken`, `PowerPowered`, `PowerEnabled`).
3. Identify and **avoid** anti-cheat traps:
   - Never fire honeypot purchase/admin remotes unless explicitly safe.
   - Never fire prompts when `Enabled == false`, while occupied (`InUse`), or
     below server dirty/readiness thresholds that trigger `ExploitFlags`.
   - Never implement or assist with DRM/obfuscator/key-system bypasses.

### Phase 2: Architect Single-File Script & Scheduler

Follow the 12-section single-file layout and patterns in
[architecture_patterns.md](./references/architecture_patterns.md):

1. Wrap every event listener with `trackConnection(conn)` so teardown never
   leaks signals or background loops.
2. Put non-blocking **passive background remote claims** (e.g., playtime payouts
   with failure backoff and eligibility checks) before `isPlayerBusy(rootPart)`
   so they execute even during active minigames without cancelling work.
3. Put **urgent Priority 0 preemption** (e.g., low stamina/HP recovery) both
   before active session exit checks (to cleanly send stop remotes for active
   sessions) and at the top of the action tree (clearing blocking hand states
   first).
4. For **server-locked interactive sessions** (scanning, crafting, cranking),
   only enter when a real target is ready, keep the player locked through
   intermediate animations/server transitions (`CheckoutVisual`, `Cycle`,
   `Result`), and exit cleanly via server-authoritative idle events plus a
   configurable safety delay—never exit merely because a belt/folder looks
   briefly empty mid-action.
5. Leave the character in **Free Standby** when no task is active unless the
   user explicitly asks for a fixed standby coordinate.

### Phase 3: Build Embedded `MenuUI_v3` UI (`design.md`)

Do **not** load Rayfield or call `game:HttpGet`. Follow
[menu_ui_v3.md](./references/menu_ui_v3.md):

1. Wrap Section 12 UI builders and population inside `local function initMenuUIv3()`
   with modular inner helpers (`createNotifManager`, `createCardAPI`,
   `MenuUIv3:CreateWindow`) so no function exceeds Lua 5.4's `200`-local limit.
2. Use a flat, unshadowed `THEME` table from `design.md` (default slate or Biru
   Laut) with **zero `UIGradient`s**:
   - Responsive window size from `ViewportSize` (`340–680` × `260–420`); wide
     mode (`>= 560`) uses a `180 px` sidebar and `2` card columns (`12 px` gap),
     narrow mode (`< 560`) uses a `120 px` sidebar and `1` column.
   - Aligned `52 px` sidebar & right headers (both draggable), `28 × 28` first
     letter logo, `-` minimize to height `52` (`0.2 s Quad`), and `X` close
     calling `fullCleanup()`.
   - `38 px` sub-tab bar with `2 px` `Accent` underline and per-page sub-tab
     memory.
   - `window:Notify(title, body, notifType, duration)` (`290 × 66`, bottom-right
     `16 px` margin, `Background`-colored icon symbol, max `5` stack, default `3s`,
     expiry ticked inside the existing ESP/maintenance loop via
     `UIState.StepNotifExpiry()`).
3. Match all visible UI labels, status strings, and notifications to the
   **user's language** (Indonesian or English), while keeping internal `flag`
   keys and game identifiers consistent.
4. Expose `RightShift` toggle key (`SetToggleKey` + `MenuToggleKeybind`),
   keybind capture isolation (suspends menu toggle & registered hotkeys while
   capturing; `Escape` cancels cleanly), and auto JSON config persistence
   (`HttpService` + `writefile`/`readfile`, loaded via `loadConfig()` after
   `updateStatusUI("Standby")`).

### Phase 4: Enforce Lua 5.4 + Luau Compatibility & Hygiene

Keep every script dual-compatible with Roblox Luau and local `luac` (Lua 5.4):

- **Forbidden Luau-only syntax**: `+=`, `-=`, `*=`, `/=`, `..=`, `continue`,
  type annotations (`x: number`), `math.clamp` (use a custom `clampNum(v, lo, hi)`
  helper), and inline `if cond then a else b` expressions.
- **Lua 5.4 `200`-local limit**: Keep module-level locals tidy and split Section 12
  UI creation across modular helper functions inside `initMenuUIv3()`.
- **No custom fields on Roblox `Instance`s**: Never assign arbitrary Lua keys to
  `Instance` userdata (`Frame`, `TextButton`, etc.); track metadata in Lua
  tables.
- **Safe child lookups**: Always bind intermediate `FindFirstChild` results to
  locals before accessing descendants (`local root = obj and obj:FindFirstChild("Root")`).
- **Prompt shadowing bug**: Never write `promptA or promptB` without checking
  `promptA.Enabled` first, because a disabled prompt still evaluates truthy.
- **Clean legacy removal**: When replacing or simplifying an old system, remove
  all unused helpers, globals, tests, and UI flags completely.

### Phase 5: Verify Offline (`luac -p` + Mock Harness)

1. Run `luac -p <script>.lua` and confirm exit code `0`.
2. Copy and adapt [mock_test_harness.lua](./references/mock_test_harness.lua) to
   verify:
   - Static forbidden-symbol audit (zero `sirius.menu/rayfield`, `HttpGet`,
     `UIGradient`, and zero leftover legacy globals/UI flags).
   - `MenuUI_v3` tokens, wide (`>= 560`, 2 columns) vs narrow (`< 560`, 1
     column) responsive geometry, `52 px` headers/minimize, sub-tab memory,
     keybind capture isolation (`Escape` cancel), slider `step`/integer snapping,
     `window:Notify` max-5 stack, and JSON config save/reload.
   - `Instant Interactions` (`HoldDuration = 0` + full restore on OFF/cleanup)
     and `Instant Lockpick` (when applicable).
   - Busy/transition guards (`TaskLock`, `Anchored`, `ProximityPromptService`),
     ESP `Highlight` cap (`<= 25`), keybinds, Anti-AFK, and Debug Prompt Scanner.
   - `fullCleanup()` destroys `UIState.ScreenGui` and `UIState.NotifGui`, restores
     modified game state, and leaves `0` connected listeners across all mocked
     signals (`Workspace`, `RunService`, `UserInputService`, `LocalPlayer`) and
     `0` live coroutines.

## Common Mistakes

- **Direct `FindFirstChild` chaining**: Calling `if obj:FindFirstChild("Root") and obj.Root.WorkPosition` crashes when `Root` exists without `WorkPosition` or in minimal mocks. Always chain through locals.
- **Using `math.clamp` or >200 locals**: `math.clamp` is Luau-only (`luac` fails at runtime/compile), and flat monolithic UI code hits Lua 5.4's `200`-local ceiling. Always use `clampNum(...)` and modular builders inside `initMenuUIv3()`.
- **Writing custom properties to `Instance` userdata**: Works in naive mock tables, crashes in live Roblox executors. Store UI/card metadata in separate Lua tables.
- **Exceeding Roblox Highlight limits**: Creating unbounded `Highlight` instances breaks rendering. Always sort candidates by distance and cap active highlights at `25`.
- **Leaked `RenderStepped`/`Heartbeat`/`UserInputService` connections**: Un-tracked `:Connect(...)` listeners keep running after `fullCleanup()`. Route every `:Connect(...)`—including UI hover, slider drags, and `InputBegan`/`InputChanged`/`InputEnded`—through `trackConnection(...)`.
