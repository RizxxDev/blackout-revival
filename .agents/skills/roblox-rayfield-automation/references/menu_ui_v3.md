# MenuUI_v3 Design System & Embedded UI Reference (`design.md`)

Use this reference when building or modifying the embedded custom `ScreenGui` interface (`MenuUI_v3`) in single-file Roblox Lua/Luau scripts. Do **not** load Rayfield or external `HttpGet` UI libraries; embed `MenuUI_v3` directly inside `local function initMenuUIv3()` at the bottom of the script so everything runs self-contained and stays valid under both **Roblox Luau** and **Lua 5.4** (`luac -p`).

---

## 1. Visual Principles & Color Palettes (`THEME` & `NOTIF_TYPES`)

- **Flat & Layered**: Depth comes strictly from color layering and `1 px` `Stroke` borders — **never** use `UIGradient` or drop shadows.
- **Single Accent**: `Accent` highlights active/selected states only (active sub-tab underline, slider fill & value text, active toggle knob, keybind text, sidebar letter logo).

### Default Slate Palette (`THEME`)

```lua
local THEME = {
	Background = Color3.fromRGB(36, 40, 50),   -- #242832 Window bg
	Sidebar    = Color3.fromRGB(30, 33, 42),   -- #1E212A Sidebar bg
	Card       = Color3.fromRGB(44, 48, 60),   -- #2C303C Cards & notification cards
	Stroke     = Color3.fromRGB(62, 68, 84),   -- #3E4454 1 px borders, dividers, scrollbar
	Field      = Color3.fromRGB(26, 29, 37),   -- #1A1D25 Inputs, dropdowns, buttons, slider track, toggle OFF
	Hover      = Color3.fromRGB(58, 64, 80),   -- #3A4050 Active page item, hover states
	Text       = Color3.fromRGB(240, 243, 250), -- #F0F3FA Primary text, toggle ON track, slider knob
	SubText    = Color3.fromRGB(160, 168, 184), -- #A0A8B8 Secondary text, inactive tabs/pages, section headers
	Accent     = Color3.fromRGB(70, 160, 255),  -- #46A0FF Underline, slider fill, toggle ON knob, keybind, logo
	Danger     = Color3.fromRGB(235, 80, 90),   -- #EB505A Close button (X)
}
```

### Alternative Navy Blue Palette (`Biru Laut`)

```lua
local THEME = {
	Background = Color3.fromRGB(10, 22, 34),    -- #0A1622
	Sidebar    = Color3.fromRGB(8, 18, 28),     -- #08121C
	Card       = Color3.fromRGB(15, 34, 52),    -- #0F2234
	Stroke     = Color3.fromRGB(30, 64, 92),    -- #1E405C
	Field      = Color3.fromRGB(8, 18, 28),     -- #08121C
	Hover      = Color3.fromRGB(22, 50, 72),    -- #163248
	Text       = Color3.fromRGB(232, 245, 255), -- #E8F5FF
	SubText    = Color3.fromRGB(125, 160, 188), -- #7DA0BC
	Accent     = Color3.fromRGB(0, 150, 220),   -- #0096DC
	Danger     = Color3.fromRGB(235, 80, 90),   -- #EB505A
}
```

### Notification Type Colors (`NOTIF_TYPES`)

```lua
local NOTIF_TYPES = {
	info       = { Color = THEME.Accent, Symbol = "i" },
	sukses     = { Color = Color3.fromRGB(46, 196, 140), Symbol = "OK" },
	peringatan = { Color = Color3.fromRGB(245, 176, 65), Symbol = "!" },
	error      = { Color = Color3.fromRGB(235, 80, 90),  Symbol = "X" },
}
```

---

## 2. Typography & Responsive Layout Specs

| Role | Font | Size | Notes |
| --- | --- | --- | --- |
| Page Title (Right Header) | `GothamBold` | `17` | Left-aligned at `x = 18` |
| Menu Title (Sidebar Header) | `GothamBold` | `15` | Left-aligned at `x = 52`, truncated |
| Card Title | `GothamBold` | `14` | First row of card (`height = 22`) |
| Sidebar Section Heading | `GothamBold` | `11` | Uppercase, left padding `8`, `height = 28` |
| Page Item, Sub-Tab, Button | `GothamMedium` | `13` | Sub-tabs auto-fit width |
| Labels, Textbox Input, Dropdown | `Gotham` | `13` | Left-aligned (`v` arrow right-aligned) |
| Keybind Button Text | `GothamMedium` | `12` | `Accent`, centered in `104 × 24` button |
| Slider Value, `AddLabel` | `Gotham` | `12` | Slider value right-aligned; `AddLabel` wrapped |
| Notification Title / Body | `GothamBold` / `Gotham` | `13` / `12` | Title single-line ellipsis; body wrapped max 2 lines |

### Responsive Window & Aligned `52 px` Headers

- **Window size** (computed once on creation via `clampNum(math.floor(vp - 40), min, max)` — write a custom `clampNum(v, lo, hi)` helper instead of `math.clamp` for Lua 5.4 compatibility):
  - Width: `340` to `680` (`ViewportSize.X - 40`)
  - Height: `260` to `420` (`ViewportSize.Y - 40`)
  - Corner radius `12`, border `1 px` `Stroke`, centered (`AnchorPoint (0.5, 0.5)`).
- **Mode switching**:
  - **Wide (`winWidth >= 560`)**: Sidebar width `180`, `2` card columns (`12 px` column gap).
  - **Narrow (`winWidth < 560`)**: Sidebar width `120`, `1` card column (any `col == 2` cards route into `Column1`).
- **Headers**: Both Sidebar Header and Right Header have height `52` with bottom `1 px` `Stroke` dividers so they align seamlessly. Both headers start window drag on `MouseButton1` / `Touch`.
- **Sidebar Header**: `28 × 28` radius `8` `Accent` logo box at `x = 14` with uppercase first letter of `windowTitle`; menu title at `x = 52`.
- **Sidebar Nav List**: Starts `8 px` below header (`y = 60`), padding `0 / 10 / 10 / 10` (T/B/L/R), item spacing `4 px`.
  - Section (`28 px`): uppercase `SubText`.
  - Page (`34 px`, radius `8`): optional `18 × 18` `ImageLabel` at `x = 10` or `6 px` dot at `x = 16`; label at `x = 38`. Active = `Hover` bg / `Text`; Inactive = transparent / `SubText`; Hover = `Hover` at `0.6` transparency (`0.15 s Quad`).
- **Right Header Controls**: Two `28 × 28` radius `7` buttons (`AnchorPoint (1, 0.5)`):
  - Minimize `-` (`Hover` bg, `Position = UDim2.new(1, -46, 0.5, 0)`): toggles height between `winHeight` and `52` (`0.2 s Quad`), hiding `navList`, `subTabBar`, and `contentContainer`.
  - Close `X` (`Danger` bg, `Position = UDim2.new(1, -12, 0.5, 0)`): calls `fullCleanup()`.
- **Sub-Tab Bar**: Height `38`, left padding `18`, gap `20 px`, bottom `1 px` `Stroke` divider. Active sub-tab uses `Text` + `2 px` `Accent` underline; inactive uses `SubText`. Switching pages automatically restores the last selected sub-tab on that page (`pageEntry.activeTab`).
- **Content Area**: Starts at `y = 90`, `ScrollingFrame` with padding `14/14/14/18` (T/B/L/R), `3 px` `Stroke` scrollbar, `12 px` card spacing, deterministic `CanvasSize` calculated from tracked card heights.

---

## 3. Code Structure & Element Specs

### Hierarchy API

```lua
local Window = MenuUIv3:CreateWindow("Game Name", GuiParent, NotifAPI)
Window:SetToggleKey("RightShift")

Window:AddSection("MAIN")
local Page = Window:AddPage("Combat") -- optional icon: "rbxassetid://ID"
local Tab  = Page:AddTab("Overview")
local Card = Tab:AddCard("Live Status", 1) -- column 1 or 2
```

### The 7 Card Elements (`design.md` Section 5)

| Method | Height | Details |
| --- | --- | --- |
| `card:AddLabel(text, optKey)` | `20+` | `SubText` size `12`, `TextWrapped = true`. Returns handle with `:Set(str)` (recalculates height for multi-line text). |
| `card:AddButton(text, cb)` | `32` | `Field` bg, `1 px` `Stroke`, radius `6`, `Text`, `Hover` on `MouseEnter` (`0.15 s Quad`). |
| `card:AddToggle(text, default, cb, flag)` | `26` | Track `40 × 20` radius `10`, knob `16 × 16`. ON = `Text` track + `Accent` knob right; OFF = `Field` track + `SubText` knob left (`0.15 s Quad`). Returns `{ Set, Get, Value }`. |
| `card:AddSlider(text, min, max, default, cb, step, unit, flag)` | `42` | Label left (`13`), value top-right (`12`). Track `4 px` radius `2` at `y = 30` (`Field`), fill `Accent`, circular knob `12 px` (`Text`). Whole row responds to drag/click; optional `step` snapping (default `1`). |
| `card:AddDropdown(text, list, default, cb, flag)` | `52` (closed) | `18 px` top label + `30 px` `Field` box (`Stroke`, radius `6`) with `"v"` arrow. Opens `Field` list (`28 px` options, `0.18 s Quad`), updates card height; clicking an option closes list. |
| `card:AddTextbox(text, placeholder, cb, flag)` | `52` | `18 px` top label + `30 px` `Field` input (`Stroke`, radius `6`, `10 px` left/right padding). Fires `cb` on `FocusLost`. |
| `card:AddKeybind(text, defaultKey, onChanged, onPressed, flag)` | `28` | Label left + `104 × 24` radius `5` `Field` button (`Stroke`, `Accent` text). On click shows `"Press a key..."`, suspends `UIState.MenuToggleKey` and registered hotkeys until a key is pressed; `Escape` cancels and restores previous key. |

### Notifications (`window:Notify`)

Signature: **`window:Notify(title, body, notifType, duration)`** (default `duration = 3`, `notifType = "info"`):

- Bottom-right stack (`AnchorPoint (1, 1)`, margin `16`, gap `8`, max `5` cards; oldest auto-dismissed on overflow).
- Card `290 × 66`, `Card` bg, radius `8`, `1 px` `Stroke`.
- `28 px` circle icon colored by `NOTIF_TYPES[notifType]`, symbol text colored `THEME.Background`.
- Title at `x = 52, y = 8` (truncated), body at `x = 52, y = 28` (wrapped max 2 lines), `"x"` button `22 × 22` at top-right, `3 px` bottom progress bar (`duration Linear`).
- Slide/pop enter (`0.3 s Back`), fade exit (`0.25 s Quad`). Step expiry inside the existing ESP/maintenance loop via `UIState.StepNotifExpiry()` so notifications spawn zero extra coroutines.

---

## 4. Deduplicated Live Status & Auto JSON Config

Keep a `LastStatusRender` string so `StatusParagraph:Set(...)` only updates when text changes:

```lua
local function updateStatusUI(statusText)
	if statusText then
		CurrentStatus = statusText
	end
	local activeEsp = countActiveHighlights()
	local rendered = string.format(
		"Status: %s\nHits: %d\nActive ESP: %d / %d",
		CurrentStatus,
		Stats.TotalHits,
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
```

### Auto JSON Config (`HttpService` + `writefile` / `readfile`)

Guard config callbacks with `UIState.IsLoadingConfig` so calling `:Set(val)` during `loadConfig()` does not immediately re-write `MainConfig.json`. Wrap `makefolder`, `writefile`, `isfile`, and `readfile` in `pcall` and feature checks so the script degrades gracefully in executors without filesystem APIs.

---

## 5. Lua 5.4 `200`-Local Limit & Recommended Blueprint

Standard Lua 5.4 rejects any single function or top-level chunk with more than `200` local variables (`luac -p` catches this). Keep **all Section 12 helpers and UI population inside**:

```lua
local function initMenuUIv3()
	-- helper functions: clampNum, getGuiParent, tweenProp, addCorner, addStroke,
	-- saveConfig, loadConfig, createNotifManager, createCardAPI, MenuUIv3:CreateWindow
	-- populate Sections, Pages, Sub-Tabs, Cards
	-- updateStatusUI("Standby"); loadConfig(); Window:Notify(...)
end

initMenuUIv3()
```

Breaking `createNotifManager`, `createCardAPI`, `MenuUIv3:CreateWindow`, `AddPage`, `AddTab`, and `AddCard` into separate inner functions ensures every closure stays well below 200 locals while keeping `Blackour_revival.lua`-scale single-file scripts clean.

### Recommended 2-Section Layout Blueprint

1. **`MAIN`**:
   - **Page 1 (`Combat` / Primary)**: Sub-tab 1 `Overview` (`Live Status` + `Reset Counter` in col 1; main auto controls in col 2); Sub-tab 2 for tuning/aim/filters.
   - **Page 2 (`Loot` / Secondary)**: Focused sub-tab(s) keeping cards compact (2–6 elements each).
2. **`UTILITY`**:
   - **Page 3 (`Player`)**: Sub-tab `Movement` (`Fly`, `Fly Speed`, `Noclip`, `WalkSpeed`, `Anti-AFK`); Sub-tab `Visuals & FPS` (`ESP Master <= 25`, per-category ESP, safe FPS booster).
   - **Page 4 (`Settings`)**: Sub-tab `Controls` (`Menu Toggle Key` = `RightShift`, feature hotkeys, `Pause/Resume` = `G`); Sub-tab `Debug` (`Debug Prompt Scanner`, inspector buttons, `Last Scan Result`, `Delete GUI (Full Cleanup)`).

> Always clean up `UIState.ScreenGui` and `UIState.NotifGui` inside `fullCleanup()` (`:Destroy()`, clear `UIState.ConfigControls`, reset `CapturingKeybind = false`), and never store custom Lua fields on Roblox `Instance` userdata.
