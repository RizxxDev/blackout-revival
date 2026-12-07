-- Script Path: game:GetService("Players").TheGamingHI1.PlayerGui.InventoryGui.InventoryCore


do
    local v1 = 10
    local t = { 11, 12 }
    local t_1 = { [11] = "Quick_use_slot_1", [12] = "Quick_use_slot_2" }
    local t_2 = { [11] = Enum.KeyCode.H, [12] = Enum.KeyCode.G }
    local color = Color3.fromRGB(255, 196, 70)

    local function IsQuickSlot(arg1) -- line: 9
        return arg1 == 11 or arg1 == 12
    end

    local QuickUseSeparator_Frame = nil
    local t_3 = { { Attribute = "CollectorItem" } }
    local t_4 = {
        ["Sentry Turret"] = true,
        ["Ammo Box"] = true,
        ["Proximity Mine"] = true,
        ["Arc Trap"] = true
    }
    local t_5 = { Pistol = true, ["Heavy Pistol"] = true, Revolver = true }
    local t_6 = {
        {
            Title = "WEAPONS",
            Match = function(arg2, arg3) --[[ Match ]] -- line: 25
                local v4 = arg3 and arg3.GunType
                local v5

                if arg2:FindFirstChild("GunStatus") then
                    if v4 then
                        v5 = v4:upper()

                        if not v5 then
                            return "GUN"
                        end
                    else
                        return "GUN"
                    end
                else
                    v5 = arg2:FindFirstChild("MeleeStatus") and "MELEE"
                end

                return v5
            end,
            Category = function(arg4, arg5) --[[ Category ]] -- line: 29
                -- upvalues:
                --  [1] t_5 (copy)

                if arg4:FindFirstChild("MeleeStatus") then
                    return 3
                end

                local v6 = arg5 and (arg5.HolsterType or arg5.GunType)

                return if not v6 then 1 else if not t_5[v6] then 1 else 2
            end
        },
        {
            Title = "UTILITY",
            Match = function(arg6, arg7) --[[ Match ]] -- line: 34
                -- upvalues:
                --  [1] t_4 (copy)

                if t_4[arg6.Name] then
                    return "DEPLOYABLE"
                end

                local v7

                if arg7 then
                    if arg7.Type ~= "Throwable" then
                        v7 = arg6:GetAttribute("Throwable")

                        if v7 then
                            v7 = "THROWABLE"
                        end
                    else
                        v7 = "THROWABLE"
                    end
                else
                    v7 = arg6:GetAttribute("Throwable")

                    if v7 then
                        v7 = "THROWABLE"
                    end
                end

                return v7
            end
        },
        {
            Title = "HEALING",
            Match = function(arg8, arg9) --[[ Match ]] -- line: 38
                local v8 = arg9 and arg9.Type

                if arg8.Name:find("Inhaler", 1, true) then
                    return "INHALER"
                end

                if v8 == "Consumable" then
                    return "CONSUMABLE"
                end

                local v9

                if v8 ~= "Healing" then
                    v9 = arg8:GetAttribute("Consumable")

                    if v9 then
                        v9 = "HEALING"
                    end
                else
                    v9 = "HEALING"
                end

                return v9
            end
        }
    }
    local tweenInfo = TweenInfo.new(0.25)
    local t_10 = {
        OverLimit = Color3.fromRGB(255, 55, 55),
        Default = Color3.fromRGB(255, 255, 255)
    }
    local Players = game:GetService("Players")
    local GuiService = game:GetService("GuiService")
    do
        local StarterGui = game:GetService("StarterGui")
        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local ContentProvider = game:GetService("ContentProvider")
        local CurrentCamera = workspace.CurrentCamera
        local ReplicatedStorage = game.ReplicatedStorage
        local Mods = ReplicatedStorage:WaitForChild("Mods")
        local Items = ReplicatedStorage:WaitForChild("Events"):WaitForChild("Items")
        local LocalPlayer = Players.LocalPlayer
        local v10 = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local v11 = LocalPlayer:WaitForChild(Players:GetAttribute("PLAYER_STORAGE"))
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local Backpack = v11:WaitForChild("Backpack")
        local EquippedGear = v11:WaitForChild("EquippedGear")
        local Parent = script.Parent
        local Inventory = Parent:WaitForChild("Inventory")
        local Hotbar = Parent:WaitForChild("Hotbar")
        local List = Inventory:WaitForChild("Gear"):WaitForChild("List")
        local Cooldown = Inventory.Gear:WaitForChild("Cooldown")
        local Backdrop = Parent:WaitForChild("Backdrop")
        local MobilePreview = Parent:WaitForChild("MobilePreview")
        local PreviewContainer = Inventory:WaitForChild("PreviewContainer")
        local NoSelection = PreviewContainer:WaitForChild("NoSelection")
        local Space = Hotbar:WaitForChild("Static"):WaitForChild("Space")
        local Weight = Hotbar.Static:WaitForChild("Weight")
        local GamepadCanvas = Parent:WaitForChild("GamepadCanvas")
        local GamepadHotbar = GamepadCanvas:WaitForChild("GamepadHotbar")
        local Position = GamepadHotbar.Position
        local udim2 = UDim2.new(0.88, 0, Position.Y.Scale, Position.Y.Offset)

        local function MakeTip(
            arg10,
            arg11,
            arg12,
            arg13,
            arg14,
            arg15,
            arg16
        ) -- line: 100
            -- upvalues:
            --  [1] GamepadHotbar (copy)
            --  [2] UserInputService (copy)

            local CanvasGroup = Instance.new("CanvasGroup")
            CanvasGroup.Name = arg10
            CanvasGroup.AnchorPoint = Vector2.new(arg11, 0)
            CanvasGroup.Position = arg12
            CanvasGroup.Size = UDim2.fromOffset(0, 24)
            CanvasGroup.AutomaticSize = Enum.AutomaticSize.X
            CanvasGroup.BackgroundTransparency = 1
            CanvasGroup.GroupTransparency = 1
            CanvasGroup.Visible = false
            CanvasGroup.Parent = GamepadHotbar
            local UIListLayout = Instance.new("UIListLayout")
            UIListLayout.FillDirection = Enum.FillDirection.Horizontal
            UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
            UIListLayout.Padding = UDim.new(0, 6)
            UIListLayout.Parent = CanvasGroup

            local function Text(arg17, arg18) -- line: 117
                -- upvalues:
                --  [1] arg13 (copy)
                --  [2] CanvasGroup (copy)

                local Text_TextLabel = Instance.new("TextLabel")
                Text_TextLabel.Name = "Text"
                Text_TextLabel.BackgroundTransparency = 1
                Text_TextLabel.AutomaticSize = Enum.AutomaticSize.X
                Text_TextLabel.Size = UDim2.fromOffset(0, 24)
                Text_TextLabel.Font = Enum.Font.GothamMedium
                Text_TextLabel.TextSize = 13
                Text_TextLabel.TextColor3 = arg13
                Text_TextLabel.Text = arg17
                Text_TextLabel.LayoutOrder = arg18
                Text_TextLabel.Parent = CanvasGroup
            end

            Text(arg14, 1)
            local Frame = Instance.new("Frame")
            Frame.BackgroundTransparency = 1
            Frame.Size = UDim2.fromOffset(20, 20)
            Frame.LayoutOrder = 2
            Frame.Parent = CanvasGroup
            local KeyImage_ImageLabel = Instance.new("ImageLabel")
            KeyImage_ImageLabel.Name = "KeyImage"
            KeyImage_ImageLabel.BackgroundTransparency = 1
            KeyImage_ImageLabel.Size = UDim2.fromScale(1, 1)
            KeyImage_ImageLabel.Image = UserInputService:GetImageForKeyCode(arg15) or ""
            KeyImage_ImageLabel.Parent = Frame
            Text(arg16, 3)

            return CanvasGroup
        end

        local v12 = MakeTip(
            "QuickUseTip",
            1,
            UDim2.new(0, -10, 1, 6),
            color,
            "HOLD",
            Enum.KeyCode.ButtonB,
            "FOR QUICK USE SLOTS"
        )
        local v13 = MakeTip(
            "WheelTip",
            0,
            UDim2.new(1, 10, 1, 6),
            Color3.fromRGB(120, 220, 120),
            "HOLD",
            Enum.KeyCode.DPadUp,
            "FOR ITEM WHEELS"
        )
        task.spawn(function() -- line: 148
            -- upvalues:
            --  [1] LocalPlayer (copy)
            --  [2] v13 (copy)

            local v14 = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ButtonSheet", 30)
            local v15 = v14

            if v15 then
                v15 = v14:WaitForChild("Key", 10)
            end

            v14 = v15

            if v14 then
                v14 = v15:FindFirstChild("ActionText")
            end

            if not v14 then
                return
            end

            for _, child in v13:GetChildren() do
                if child:IsA("TextLabel") then
                    child.TextColor3 = v14.TextColor3
                end
            end
        end)

        local function ShowQuickUseTip(arg19) -- line: 157
            -- upvalues:
            --  [1] v12 (copy)
            --  [2] v13 (copy)
            --  [3] TweenService (copy)
            --  [4] tweenInfo (copy)

            for _, val in pairs({ v12, v13 }) do
                if arg19 then
                    val.Visible = true
                end

                local t_12 = { GroupTransparency = nil }
                local v16 = TweenService
                local v17 = tweenInfo
                local v18 = if not arg19 then 1 else 0
                t_12.GroupTransparency = v18
                v16:Create(val, v17, t_12):Play()

                if not arg19 then
                    task.delay(tweenInfo.Time, function() -- line: 161
                        -- upvalues:
                        --  [1] val (copy)

                        if val.GroupTransparency >= 0.99 then
                            val.Visible = false
                        end
                    end)
                end
            end
        end

        local ItemDatabase_m = require(Mods:WaitForChild("ItemDatabase"))
        local Shared_m = require(Mods.ItemDatabase:WaitForChild("Shared"))
        local Preview_m = require(Mods.ItemDatabase:WaitForChild("Preview"))
        local TypeDatabase_m = require(Mods:WaitForChild("TypeDatabase"))
        local InputHandler_m = require(Mods:WaitForChild("InputHandler"))
        local v24 = true
        local v25 = false
        local v26 = false
        local v27 = false
        local v28 = false
        local v29 = false
        local v30 = false
        local v31 = false
        local v32 = nil
        local v33 = nil
        local v34 = nil
        local v35 = 1
        local t_13 = { Held = nil, LastPick = {}, TapSlot = nil, TapAt = 0 }
        local t_14 = {
            Id = 0,
            Item = nil,
            Previous = nil,
            AimCamera = false,
            StartedAt = 0,
            Lock = false,
            Next = nil,
            HandOff = nil
        }
        local t_102 = nil
        local v37 = nil
        local v38 = nil
        local v39 = nil
        local topLeftInset = nil
        do
            local function UpdateInset() -- line: 215
                -- upvalues:
                --  [1] topLeftInset (ref)
                --  [2] GuiService (copy)

                topLeftInset = GuiService:GetGuiInset()
            end

            topLeftInset = GuiService:GetGuiInset()
            GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(UpdateInset)
        end
        local t_15 = {}
        local t_16 = {}
        local t_17 = {}
        local t_18 = {
            One = "1",
            Two = "2",
            Three = "3",
            Four = "4",
            Five = "5",
            Six = "6",
            Seven = "7",
            Eight = "8",
            Nine = "9",
            Zero = "0"
        }
        local t_19 = {
            One = 1,
            Two = 2,
            Three = 3,
            Four = 4,
            Five = 5,
            Six = 6,
            Seven = 7,
            Eight = 8,
            Nine = 9,
            Zero = 10
        }

        local function GetSlotKey(arg20) -- line: 239
            -- upvalues:
            --  [1] t_1 (copy)
            --  [2] t_2 (copy)
            --  [3] t_19 (copy)

            local v41 = _G.Settings and _G.Settings.Keybinds
            local v42 = v41

            if v42 then
                v42 = v41[t_1[arg20] or "Hotbar_slot_" .. arg20]
            end

            if v42 then
                return v42
            end

            if t_2[arg20] then
                return t_2[arg20]
            end

            for key_2, val_1 in pairs(t_19) do
                if val_1 == arg20 then
                    return Enum.KeyCode[key_2]
                end
            end
        end

        local function GetSlotFromKey(arg21) -- line: 249
            -- upvalues:
            --  [1] t (copy)
            --  [2] GetSlotKey (copy)
            --  [3] v1 (ref)

            for _, val_2 in pairs(t) do
                if GetSlotKey(val_2) == arg21 then
                    return val_2
                end
            end

            for index = 1, v1 do
                if GetSlotKey(index) == arg21 then
                    return index
                end
            end
        end

        local function SlotKeyLabel(arg22) -- line: 258
            -- upvalues:
            --  [1] GetSlotKey (copy)
            --  [2] t_18 (copy)

            local v44 = GetSlotKey(arg22)

            if not v44 then
                return ""
            end

            local v45 = t_18[v44.Name]

            if not v45 then
                v45 = #v44.Name <= 3 and v44.Name:upper() or ""
            end

            return v45
        end

        local t_20 = { Show = nil, Hide = nil }
        local tweenInfo_1 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween = TweenService:Create(
            GamepadCanvas,
            tweenInfo_1,
            { GroupTransparency = 0, Visible = true }
        )
        local v47 = GamepadHotbar
        local tweenInfo_2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween_1 = TweenService:Create(v47, tweenInfo_2, { Size = UDim2.new(0, 60, 0, 60) })
        local New = TweenInfo.new
        local Middle = GamepadHotbar.Middle
        New = New(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        t_20.Show = { tween, tween_1, TweenService:Create(Middle, New, { Rotation = 0 }) }
        do
            local New_1 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            local tween_2 = TweenService:Create(
                GamepadCanvas,
                New_1,
                { GroupTransparency = 1, Visible = false }
            )
            local v50 = GamepadHotbar
            local tweenInfo_3 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local tween_3 = TweenService:Create(
                v50,
                tweenInfo_3,
                { Size = UDim2.new(0, 15, 0, 15) }
            )
            local New_2 = TweenInfo.new
            local Middle_1 = GamepadHotbar.Middle
            New_2 = New_2(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            t_20.Hide = {
                tween_2,
                tween_3,
                TweenService:Create(Middle_1, New_2, { Rotation = 45 })
            }
        end
        local t_25 = {}
        t_25[Enum.KeyCode.DPadLeft] = { 1, 2, 3 }
        t_25[Enum.KeyCode.DPadRight] = { 4, 5, 6 }
        t_25[Enum.KeyCode.DPadUp] = { 7, 8 }
        t_25[Enum.KeyCode.DPadDown] = { 9, 10 }
        local t_30 = {}
        t_30[1] = { 1, 2, 3 }
        t_30[2] = { 4, 5, 6 }
        t_30[3] = { 7, 8 }
        t_30[4] = { 9, 10 }
        local t_35 = {}
        t_35[Enum.KeyCode.DPadUp] = { 11 }
        t_35[Enum.KeyCode.DPadDown] = { 12 }
        local t_38 = {}
        t_38[3] = { 11 }
        t_38[4] = { 12 }
        local v61 = t_25
        local v62 = t_30
        local t_41 = {}
        t_41[1] = { 1, 2, 3 }
        t_41[2] = { 4, 5, 6 }
        t_41[3] = { 7, 8, 11 }
        t_41[4] = { 9, 10, 12 }
        local v63 = nil

        for _, child_1 in pairs(GamepadHotbar:GetChildren()) do
            if child_1.Name ~= "Middle" and child_1.Name ~= "UIAspectRatioConstraint" then
                local Show = t_20.Show
                local tweenInfo_4 = TweenInfo.new(0.5)
                table.insert(
                    Show,
                    TweenService:Create(child_1, tweenInfo_4, { Position = child_1.Position })
                )
                local Hide = t_20.Hide
                local tweenInfo_5 = TweenInfo.new(0.5)
                table.insert(
                    Hide,
                    TweenService:Create(
                        child_1,
                        tweenInfo_5,
                        { Position = UDim2.new(0.5, 0, 0.5, 0) }
                    )
                )
                child_1.Position = UDim2.new(0.5, 0, 0.5, 0)
            end
        end

        local _ = function(arg23) --[[ IsEquipped ]] -- line: 318
            -- upvalues:
            --  [1] v10 (copy)

            return arg23 and arg23.Parent == v10
        end

        local _ = function(arg24) --[[ IsAnItem ]] -- line: 322
            return if arg24:GetAttribute("Tool") ~= true then false else true
        end

        local function GetItemInfo(arg25, arg26) -- line: 326
            -- upvalues:
            --  [1] t_15 (copy)
            --  [2] t_16 (copy)
            --  [3] GetItemInfo (copy)

            for key_5, val_3 in pairs(t_15) do
                if
                    typeof(arg25) == "number" and val_3.Key == arg25
                    or val_3.Item == arg25
                    or val_3.Button == arg25
                then
                    return val_3, key_5
                end
            end

            local v67 = false
            local v68 = t_16

            if typeof(arg25) ~= "number" then
                v67 = arg25.Name
            end

            local v69 = v68[v67]

            if not arg26 and v69 then
                return GetItemInfo(v69.ItemInfo.Item, true)
            end
        end

        local function GetObjectFromPosition(arg27) -- line: 345
            -- upvalues:
            --  [1] PlayerGui (copy)
            --  [2] Parent (copy)
            --  [3] Inventory (copy)
            --  [4] t_17 (copy)
            --  [5] GetItemInfo (copy)
            --  [6] List (copy)

            for _, val_4 in pairs(PlayerGui:GetGuiObjectsAtPosition(arg27.X, arg27.Y)) do
                if val_4.Parent ~= Parent or val_4 == Inventory then
                    if
                        table.find(t_17, val_4)
                        or val_4:IsA("TextButton") and GetItemInfo(val_4)
                        or val_4:IsA("TextButton") and val_4.Parent == List
                        or val_4 == Inventory
                    then
                        return val_4
                    end
                end
            end
        end

        local function Preview(arg28) -- line: 368
            -- upvalues:
            --  [1] TweenService (copy)
            --  [2] NoSelection (copy)
            --  [3] MobilePreview (copy)
            --  [4] PreviewContainer (copy)
            --  [5] Preview_m (copy)
            --  [6] LocalPlayer (copy)
            --  [7] v11 (copy)

            TweenService:Create(NoSelection, TweenInfo.new(0.1), { BackgroundTransparency = 0 }):Play()
            TweenService:Create(
                MobilePreview,
                TweenInfo.new(0.1),
                { GroupTransparency = 1, Visible = false }
            ):Play()

            if arg28 then
                task.delay(0.1, function() -- line: 378
                    -- upvalues:
                    --  [1] MobilePreview (ref)
                    --  [2] PreviewContainer (ref)
                    --  [3] TweenService (ref)
                    --  [4] NoSelection (ref)
                    --  [5] Preview_m (ref)
                    --  [6] LocalPlayer (ref)
                    --  [7] v11 (ref)
                    --  [8] arg28 (copy)

                    local v75 = if _G.CurrentInputType ~= "Mobile" then false else true
                    local v76 = v75 and MobilePreview.PreviewContainer.Canvas or PreviewContainer.Canvas
                    TweenService:Create(
                        NoSelection,
                        TweenInfo.new(0.25),
                        { BackgroundTransparency = 1 }
                    ):Play()
                    TweenService:Create(
                        NoSelection.TextLabel,
                        TweenInfo.new(0.25),
                        { TextTransparency = 1 }
                    ):Play()

                    if v75 then
                        TweenService:Create(
                            MobilePreview,
                            TweenInfo.new(0.1),
                            { GroupTransparency = 0, Visible = true }
                        ):Play()
                    end

                    for _, child_2 in pairs(v76:GetChildren()) do
                        child_2:Destroy()
                    end

                    local v83, _ = Preview_m.GetItemPreview(LocalPlayer, v11, arg28)

                    if v83 then
                        v83.Parent = v76
                    end
                end)
            end
        end

        local function UpdateNewButtonState(arg29) -- line: 399
            -- upvalues:
            --  [1] TweenService (copy)
            --  [2] tweenInfo (copy)

            TweenService:Create(arg29, tweenInfo, { BackgroundColor3 = Color3.new() }):Play()
            TweenService:Create(arg29.NewItem, tweenInfo, { TextTransparency = 1 }):Play()
        end

        local function CreateButton(arg30, arg31, arg32) -- line: 406
            -- upvalues:
            --  [1] TypeDatabase_m (copy)
            --  [2] ItemDatabase_m (copy)
            --  [3] TweenService (copy)
            --  [4] tweenInfo (copy)
            --  [5] UpdateNewButtonState (copy)

            local v89 = TypeDatabase_m[arg30 and arg30.Type]
            local v90 = script.Frames.ItemButton:Clone()
            local v91 = v89 and v89.Order or 0
            v90.Name = v91 .. arg31
            v90.ItemName.Text = arg31
            local Space_1 = v90.Space
            v91 = arg30 and arg30.Requirements.Space or ""
            Space_1.Text = v91
            local SpaceIcon = v90.SpaceIcon
            v91 = if not arg30 then false else if not arg30.Requirements.Space then false else true
            SpaceIcon.Visible = v91
            local Icon = v90.IconFrame.Icon
            v91 = arg30 and arg30.Icon or ItemDatabase_m.Default.Icon
            Icon.Image = v91
            v90.MouseEnter:Connect(function() -- line: 421
                -- upvalues:
                --  [1] TweenService (ref)
                --  [2] v90 (copy)
                --  [3] tweenInfo (ref)
                --  [4] UpdateNewButtonState (ref)

                TweenService:Create(v90.IconFrame.Icon, tweenInfo, { ImageTransparency = 1 }):Play()
                TweenService:Create(v90.ItemName, tweenInfo, { TextTransparency = 0 }):Play()
                UpdateNewButtonState(v90)
            end)
            v90.MouseLeave:Connect(function() -- line: 431
                -- upvalues:
                --  [1] TweenService (ref)
                --  [2] v90 (copy)
                --  [3] tweenInfo (ref)

                TweenService:Create(v90.IconFrame.Icon, tweenInfo, { ImageTransparency = 0 }):Play()
                TweenService:Create(v90.ItemName, tweenInfo, { TextTransparency = 1 }):Play()
            end)
            local v92 = v89 and v89.Color or TypeDatabase_m.Default.Color
            v90.Shine.ImageColor3 = v92
            v90.Outline.Color = v92

            if arg32 then
                v90.NewItem.TextTransparency = 0
                v90.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
            end

            return v90
        end

        local _ = function() --[[ GetScaledHotbarCount ]] -- line: 461
            -- upvalues:
            --  [1] CurrentCamera (copy)
            --  [2] t (copy)

            local floorValue = math.floor(CurrentCamera.ViewportSize.X / 2.5 / 60)

            return (math.clamp(floorValue - #t, 4, 10))
        end

        local t_49 = {}
        local t_50 = { Throwable = true, Healing = true, Consumable = true }

        local _ = function(arg33) --[[ IsUtilityItem ]] -- line: 475
            -- upvalues:
            --  [1] ItemDatabase_m (copy)
            --  [2] t_50 (copy)

            local v93 = ItemDatabase_m[arg33.Name]

            if
                arg33:GetAttribute("Throwable")
                or arg33:GetAttribute("Consumable")
                or v93 and t_50[v93.Type]
            then
                return true
            end

            return false
        end

        local _ = function(arg34) --[[ HasCachedGun ]] -- line: 480
            -- upvalues:
            --  [1] v11 (copy)

            local GunCacheId = arg34:GetAttribute("GunCacheId")
            local v94 = GunCacheId

            if v94 then
                v94 = v11:FindFirstChild("GunCache")
            end

            return if v94 ~= nil then if v94:FindFirstChild(GunCacheId) == nil then false else true else false
        end

        do
            local _ = function(arg35) --[[ HasCachedMelee ]] -- line: 487
                -- upvalues:
                --  [1] v11 (copy)

                local MeleeCacheId = arg35:GetAttribute("MeleeCacheId")
                local v96 = MeleeCacheId

                if v96 then
                    v96 = v11:FindFirstChild("MeleeCache")
                end

                return if v96 ~= nil then if v96:FindFirstChild(MeleeCacheId) == nil then false else true else false
            end

            local function RigInHand(arg36, arg37) -- line: 494
                -- upvalues:
                --  [1] v10 (copy)

                if not arg37 then
                    for _, descendant in arg36:GetDescendants() do
                        local TargetLimb = descendant:GetAttribute("TargetLimb")
                        local v98 = TargetLimb

                        if v98 then
                            v98 = v10:FindFirstChild(TargetLimb)
                        end

                        if
                            v98
                            and descendant:IsA("JointInstance")
                            and descendant.Part1
                            and descendant.Part1:IsDescendantOf(arg36)
                        then
                            local v101 = v98.CFrame * descendant.C0 * descendant.C1:Inverse() * descendant.Part1.CFrame:Inverse()
                            descendant.C1:Inverse()

                            for _, descendant_1 in arg36:GetDescendants() do
                                if descendant_1:IsA("BasePart") then
                                    descendant_1.CFrame = v101 * descendant_1.CFrame
                                end
                            end

                            break
                        end
                    end

                    for _, descendant_2 in arg36:GetDescendants() do
                        if descendant_2:IsA("BasePart") then
                            descendant_2.Massless = true
                            descendant_2.Anchored = false
                        end
                    end

                    return
                end

                for _, descendant_3 in arg36:GetDescendants() do
                    local TargetLimb_1 = descendant_3:GetAttribute("TargetLimb")
                    local v103 = TargetLimb_1

                    if v103 then
                        v103 = v10:FindFirstChild(TargetLimb_1)
                    end

                    if v103 and not v103:GetAttribute("Disconnected") and descendant_3:IsA(
                        "JointInstance"
                    ) then
                        descendant_3.Part0 = v103
                    end
                end
            end

            local function RevertPrediction(arg38) -- line: 524
                -- upvalues:
                --  [1] t_49 (copy)
                --  [2] v10 (copy)
                --  [3] Backpack (copy)

                local v104 = t_49[arg38]

                if not v104 then
                    return
                end

                t_49[arg38] = nil

                if arg38.Parent ~= v10 or arg38:GetAttribute("EquipID") ~= nil then
                    return
                end

                if v104.Rigged then
                    for _, descendant_4 in arg38:GetDescendants() do
                        if descendant_4:IsA("JointInstance") and descendant_4:GetAttribute(
                            "TargetLimb"
                        ) then
                            descendant_4.Part0 = nil
                        end
                    end
                end

                arg38.Parent = Backpack

                for _, val_5 in pairs(v104.Previous) do
                    if val_5.Parent == Backpack and val_5:GetAttribute("EquipID") ~= nil then
                        val_5.Parent = v10
                    end
                end
            end

            Items.Equip.OnClientEvent:Connect(RevertPrediction)

            local function PredictEquip(arg39, arg40) -- line: 543
                -- upvalues:
                --  [1] Backpack (copy)
                --  [2] ItemDatabase_m (copy)
                --  [3] t_50 (copy)
                --  [4] v11 (copy)
                --  [5] v10 (copy)
                --  [6] t_49 (copy)
                --  [7] RigInHand (copy)
                --  [8] RevertPrediction (copy)

                if not arg39:GetAttribute("Tool") or arg39.Parent ~= Backpack then
                    return
                end

                local v105 = not arg39:FindFirstChild("GunStatus")
                local v106

                if v105 then
                    v105 = not arg39:FindFirstChild("MeleeStatus")

                    if v105 then
                        v106 = ItemDatabase_m[arg39.Name]
                        v105 = if arg39:GetAttribute("Throwable") or arg39:GetAttribute(
                            "Consumable"
                        ) or v106 and t_50[v106.Type] then true else false
                    end
                end

                if arg39:FindFirstChild("GunStatus") then
                    local GunCacheId_1 = arg39:GetAttribute("GunCacheId")
                    local v107 = GunCacheId_1

                    if v107 then
                        v107 = v11:FindFirstChild("GunCache")
                    end

                    v106 = if v107 ~= nil then if v107:FindFirstChild(GunCacheId_1) == nil then false else true else false
                elseif arg39:FindFirstChild("MeleeStatus") then
                    local MeleeCacheId_1 = arg39:GetAttribute("MeleeCacheId")
                    local v108 = MeleeCacheId_1

                    if v108 then
                        v108 = v11:FindFirstChild("MeleeCache")
                    end

                    v106 = if v108 ~= nil then if v108:FindFirstChild(MeleeCacheId_1) == nil then false else true else false
                else
                    v106 = v105
                end

                if arg39:GetAttribute("Broken") or arg39:GetAttribute("DoNotEquip") or not v106 then
                    return
                end

                v106 = v10:FindFirstChild("Humanoid")
                local RightArm = v10:FindFirstChild("Right Arm")

                if
                    not v106
                    or v106.Health <= 0
                    or not RightArm
                    or RightArm:GetAttribute("BrokenBone")
                    or RightArm:GetAttribute("Disconnected")
                then
                    return
                end

                if arg40 and not arg39:GetAttribute("FastEquip") then
                    arg39:SetAttribute("FastEquip", -1)
                    task.delay(1, function() -- line: 558
                        -- upvalues:
                        --  [1] arg39 (copy)

                        if arg39:GetAttribute("FastEquip") == -1 then
                            arg39:SetAttribute("FastEquip", nil)
                        end
                    end)
                end

                local t_51 = { Previous = {}, Rigged = v105 }
                t_49[arg39] = t_51

                for _, child_3 in v10:GetChildren() do
                    if child_3:GetAttribute("Tool") then
                        table.insert(t_51.Previous, child_3)
                        child_3.Parent = Backpack
                    end
                end

                if v105 then
                    RigInHand(arg39, false)
                end

                arg39.Parent = v10

                if v105 then
                    RigInHand(arg39, true)
                end

                local EquipIDChangedConnection = arg39:GetAttributeChangedSignal("EquipID"):Connect(
                    function() -- line: 575
                        -- upvalues:
                        --  [1] t_49 (ref)
                        --  [2] arg39 (copy)
                        --  [3] t_51 (copy)

                        if t_49[arg39] == t_51 and arg39:GetAttribute("EquipID") ~= nil then
                            t_49[arg39] = nil
                        end
                    end
                )
                task.delay(3, function() -- line: 578
                    -- upvalues:
                    --  [1] EquipIDChangedConnection (copy)
                    --  [2] t_49 (ref)
                    --  [3] arg39 (copy)
                    --  [4] t_51 (copy)
                    --  [5] RevertPrediction (ref)

                    EquipIDChangedConnection:Disconnect()

                    if t_49[arg39] == t_51 then
                        RevertPrediction(arg39)
                    end
                end)
            end

            local _ = function() --[[ GetHeldItem ]] -- line: 585
                -- upvalues:
                --  [1] v10 (copy)

                for _, child_4 in v10:GetChildren() do
                    if if child_4:GetAttribute("Tool") ~= true then false else true then
                        return child_4
                    end
                end
            end

            local function EquipItem(arg41) -- line: 592
                -- upvalues:
                --  [1] v31 (ref)
                --  [2] v24 (ref)
                --  [3] t_14 (copy)
                --  [4] v37 (ref)
                --  [5] Items (copy)
                --  [6] t_102 (ref)
                --  [7] PredictEquip (copy)

                if v31 or not v24 then
                    return
                end

                if t_14.Lock then
                    t_14.Previous, t_14.Next = arg41, nil

                    return
                end

                if t_14.Item then
                    v37(false)
                end

                Items.Equip:FireServer(arg41, workspace:GetServerTimeNow())
                t_102 = { Item = arg41, At = os.clock() }
                PredictEquip(arg41)
                v31 = true
                task.delay(0.05, function() -- line: 611
                    -- upvalues:
                    --  [1] v31 (ref)

                    v31 = false
                end)

                return true
            end

            function _G.ReequipItem(arg42) -- line: 616
                -- upvalues:
                --  [1] Items (copy)
                --  [2] t_102 (ref)
                --  [3] PredictEquip (copy)

                if not arg42 or not arg42.Parent then
                    return
                end

                local Equip_1 = Items.Equip
                local serverTimestamp = workspace:GetServerTimeNow()
                Equip_1:FireServer(arg42, serverTimestamp, true)
                t_102 = { Item = arg42, At = os.clock() }

                if not arg42:GetAttribute("FastEquip") then
                    arg42:SetAttribute("FastEquip", -1)
                    task.delay(1, function() -- line: 622
                        -- upvalues:
                        --  [1] arg42 (copy)

                        if arg42:GetAttribute("FastEquip") == -1 then
                            arg42:SetAttribute("FastEquip", nil)
                        end
                    end)
                end

                PredictEquip(arg42)
            end

            local function UnequipItem() -- line: 627
                -- upvalues:
                --  [1] v31 (ref)
                --  [2] v24 (ref)
                --  [3] t_14 (copy)
                --  [4] v37 (ref)
                --  [5] Items (copy)
                --  [6] t_102 (ref)

                if v31 or not v24 then
                    return
                end

                if t_14.Lock then
                    t_14.Previous, t_14.Next = nil, nil

                    return
                end

                if t_14.Item then
                    v37(false)
                end

                Items.Unequip:FireServer()
                t_102 = { Item = false, At = os.clock() }
            end

            local function UpdateGearContainers(arg43) -- line: 644
                -- upvalues:
                --  [1] List (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo (copy)

                for _, child_5 in pairs(List:GetChildren()) do
                    if child_5:IsA("TextButton") then
                        if child_5.Name == arg43 then
                            TweenService:Create(child_5.Outline, tweenInfo, { Thickness = 1 }):Play()
                        else
                            TweenService:Create(child_5.Outline, tweenInfo, { Thickness = 0 }):Play()
                        end
                    end
                end
            end

            local _ = function(arg44, arg45, arg46) --[[ UpdateStatDisplay ]] -- line: 660
                -- upvalues:
                --  [1] t_10 (copy)

                local v112 = arg45 >= arg46 and t_10.OverLimit or t_10.Default
                arg44.TextLabel.Text = arg45 .. "/" .. arg46
                arg44.TextLabel.TextColor3 = v112
                arg44.ImageLabel.ImageColor3 = v112
                arg44.Shine.ImageColor3 = v112
            end

            local function PlaceOnDpad() -- line: 675
                -- upvalues:
                --  [1] t (copy)
                --  [2] v62 (ref)
                --  [3] GamepadHotbar (copy)
                --  [4] GetItemInfo (copy)
                --  [5] t_17 (copy)
                --  [6] Hotbar (copy)
                --  [7] GetSlotKey (copy)
                --  [8] t_18 (copy)
                --  [9] v25 (ref)
                --  [10] t_41 (copy)

                local v116, v120

                for index_1 = 1, #t + 10 do
                    local v113 = nil

                    for key_17, val_6 in pairs(v62) do
                        if table.find(val_6, index_1) then
                            v113 = key_17
                        end
                    end

                    local v114 = v113 and GamepadHotbar[v113]
                    v113 = GetItemInfo(index_1)
                    local v115 = t_17[index_1]

                    if v113 then
                        local Button = v113.Button
                        v116 = v114 or Hotbar.List
                        Button.Parent = v116
                        local Keybind = v113.Button.Keybind
                        local v117 = index_1 == 11 or index_1 == 12

                        if v117 then
                            v117 = GetSlotKey(index_1)

                            if not v117 then
                                v116 = ""
                            else
                                v116 = t_18[v117.Name]

                                if not v116 then
                                    v116 = #v117.Name <= 3 and v117.Name:upper() or ""
                                end
                            end

                            if not v116 then
                                v116 = ""
                            end
                        else
                            v116 = ""
                        end

                        Keybind.Text = v116

                        if v115 then
                            v115.Parent = Hotbar.List
                            v115.Visible = false
                        end
                    elseif v115 then
                        local v118 = v25 and v62 == t_41
                        v116 = v118 and v114 or Hotbar.List
                        v115.Parent = v116
                        v116 = v118 and v114 ~= nil
                        v115.Visible = v116
                        v116 = v115.Keybind

                        if index_1 == 11 or index_1 == 12 then
                            v118 = GetSlotKey(index_1)

                            if not v118 then
                                v120 = ""
                            else
                                v120 = t_18[v118.Name]

                                if not v120 then
                                    v120 = #v118.Name <= 3 and v118.Name:upper() or ""
                                end
                            end

                            if not v120 then
                                v120 = ""
                            end
                        else
                            v120 = ""
                        end

                        v116.Text = v120
                    end
                end
            end

            local function UpdateHotbar() -- line: 698
                -- upvalues:
                --  [1] v29 (ref)
                --  [2] v25 (ref)
                --  [3] v62 (ref)
                --  [4] t_41 (copy)
                --  [5] PlaceOnDpad (copy)
                --  [6] Space (copy)
                --  [7] Shared_m (copy)
                --  [8] LocalPlayer (copy)
                --  [9] t_10 (copy)
                --  [10] Preview (copy)
                --  [11] Hotbar (copy)
                --  [12] v1 (ref)
                --  [13] CurrentCamera (copy)
                --  [14] t (copy)
                --  [15] Weight (copy)
                --  [16] t_17 (copy)
                --  [17] GetSlotKey (copy)
                --  [18] t_18 (copy)
                --  [19] GetItemInfo (copy)
                --  [20] QuickUseSeparator_Frame (ref)
                --  [21] TweenService (copy)
                --  [22] tweenInfo (copy)
                --  [23] v30 (ref)

                if v29 and v25 and v62 == t_41 then
                    PlaceOnDpad()
                end

                local v121 = Space
                local v122, v123 = Shared_m.GetInventorySpace(LocalPlayer)
                local v124 = v122 >= v123 and t_10.OverLimit or t_10.Default
                v121.TextLabel.Text = v122 .. "/" .. v123
                v121.TextLabel.TextColor3 = v124
                v121.ImageLabel.ImageColor3 = v124
                v121.Shine.ImageColor3 = v124
                Preview()
                local v125 = 0
                v122 = if Hotbar:GetAttribute("TutorialExpand") ~= true then false else true
                v1 = _G.CurrentInputType == "Mobile" and math.clamp(
                    math.floor(CurrentCamera.ViewportSize.X / 2.5 / 60) - #t,
                    4,
                    10
                ) or 10

                if _G.CurrentInputType == "Mobile" and not v25 then
                    Space.Visible = false
                    Weight.Visible = false
                else
                    Space.Visible = true
                    Weight.Visible = true
                end

                local v127 = 0
                local v128, v131, v130

                for key_18, val_7 in pairs(t_17) do
                    v128 = key_18 == 11 or key_18 == 12

                    if not v29 or val_7.Parent == Hotbar.List then
                        val_7.Parent = Hotbar.List
                        local Keybind_1 = val_7.Keybind
                        local v129 = GetSlotKey(key_18)

                        if not v129 then
                            v130 = ""
                        else
                            v130 = t_18[v129.Name]

                            if not v130 then
                                v130 = #v129.Name <= 3 and v129.Name:upper() or ""
                            end
                        end

                        Keybind_1.Text = v130

                        if GetItemInfo(key_18) then
                            val_7.Visible = false
                            v131 = true
                        else
                            v131 = if v25 then v128 or key_18 <= v1 else v122 and (v128 or key_18 <= v1)
                            val_7.Visible = v131
                        end

                        if v131 and v128 then
                            v127 += 1
                        elseif v131 then
                            v125 += 1
                        end
                    end
                end

                if v29 then
                    v125 = 0
                    v127 = 0
                end

                v125 = math.clamp(v125, 0, v1)
                local v133

                if QuickUseSeparator_Frame then
                    v133 = QuickUseSeparator_Frame
                    v133.Visible = v127 > 0 and v125 > 0
                end

                v133 = if not (v127 > 0) then 0 else if not (v125 > 0) then 0 else 6
                v128 = { Size = UDim2.new(0, (v125 + v127) * 65 + 5 + v133, 0, 70), Visible = nil }
                local v135 = TweenService
                local v136 = Hotbar
                local v137 = tweenInfo
                v131 = not v30 or v25 or v122
                v128.Visible = v131
                v135:Create(v136, v137, v128):Play()
            end

            local function UpdateItemButton(arg47) -- line: 754
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] t_16 (copy)
                --  [3] GetSlotKey (copy)
                --  [4] t_18 (copy)
                --  [5] t_3 (copy)
                --  [6] Shared_m (copy)
                --  [7] v38 (ref)
                --  [8] v29 (ref)
                --  [9] PlaceOnDpad (copy)
                --  [10] Hotbar (copy)
                --  [11] Inventory (copy)
                --  [12] Items (copy)
                --  [13] UpdateHotbar (copy)

                local v138 = GetItemInfo(arg47)

                if not v138 then
                    warn("[INVENTORY]: ITEM INFO MISSING 2")

                    return
                end

                local v139 = t_16[v138.Item.Name]
                local Keybind_2 = v138.Button.Keybind
                local v141

                if v138.Key then
                    local v140 = GetSlotKey(v138.Key)

                    if not v140 then
                        v141 = ""
                    else
                        v141 = t_18[v140.Name]

                        if not v141 then
                            v141 = #v140.Name <= 3 and v140.Name:upper() or ""
                        end
                    end

                    if not v141 then
                        v141 = ""
                    end
                else
                    v141 = ""
                end

                Keybind_2.Text = v141
                v138.Button:SetAttribute("TutorialHotkey", v138.Key)
                local Stack = v138.Button.Stack
                v141 = v139 and v139.Stacks > 1 and "x" .. v139.Stacks or ""
                Stack.Text = v141
                v138.Button.BrokenFrame.Visible = if v138.Item:GetAttribute("Broken") then true else false
                local Tags = v138.Button:FindFirstChild("Tags")

                if Tags then
                    local t_55 = {}

                    for key_19, val_8 in ipairs(t_3) do
                        if v138.Item:GetAttribute(val_8.Attribute) then
                            table.insert(t_55, key_19)
                        end
                    end

                    local text = table.concat(t_55, ",")

                    if Tags:GetAttribute("TagKey") ~= text then
                        Tags:SetAttribute("TagKey", text)

                        for _, val_9 in ipairs(Tags:GetChildren()) do
                            if val_9:IsA("GuiObject") then
                                val_9:Destroy()
                            end
                        end

                        for key_21, val_10 in ipairs(t_55) do
                            local v143 = t_3[val_10]
                            local v144 = script.Frames.TagIcon:Clone()
                            v144.Name = v143.Attribute
                            v144.LayoutOrder = key_21

                            if v143.Image then
                                v144.Image = v143.Image
                            end

                            if v143.Color then
                                v144.ImageColor3 = v143.Color
                            end

                            v144.Parent = Tags
                        end
                    end
                end

                v138.Button.IconFrame.Modified.Visible = Shared_m.CheckForAttachments(v138.Item)

                if v138.Item:GetAttribute("OrbWeapon") then
                    v138.Button.Shine.ImageColor3 = Color3.fromRGB(101, 255, 84)
                    v138.Button.Outline.Color = Color3.fromRGB(101, 255, 84)
                end

                if v38 then
                    v38(v138)
                end

                if v138.Key then
                    v138.Button.LayoutOrder = v138.Key * 10

                    if v29 then
                        PlaceOnDpad()
                    else
                        v138.Button.Parent = Hotbar.List
                    end
                else
                    v138.Button.Parent = Inventory.Items.List
                    v138.Button.LayoutOrder = 0
                end

                if v138.Hotkey ~= v138.Key then
                    v138.Hotkey = v138.Key
                    Items.SetHotkey:FireServer(v138.Item, v138.Hotkey)
                end

                UpdateHotbar()
            end

            local function DragButton(arg48) -- line: 820
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] ItemDatabase_m (copy)
                --  [3] v26 (ref)
                --  [4] Parent (copy)
                --  [5] UpdateHotbar (copy)
                --  [6] UpdateGearContainers (copy)
                --  [7] UserInputService (copy)
                --  [8] v28 (ref)
                --  [9] topLeftInset (ref)
                --  [10] GetObjectFromPosition (copy)
                --  [11] t_17 (copy)
                --  [12] v39 (ref)
                --  [13] ReplicatedStorage (copy)
                --  [14] UpdateItemButton (copy)
                --  [15] List (copy)
                --  [16] Items (copy)
                --  [17] t_16 (copy)

                local v145 = GetItemInfo(arg48)

                if not v145 then
                    return
                end

                local Key = v145.Key
                local v146 = ItemDatabase_m[v145.Item.Name]
                local v147 = v146 and v146.Compatibility and v146.Compatibility.Type
                v26 = true
                arg48.Parent = Parent
                arg48.Selectable, arg48.Active = false, false
                v145.Key = nil
                UpdateHotbar()
                UpdateGearContainers(v147)
                local v148 = Vector2.zero

                while true do
                    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and not v28 then
                        break
                    end

                    local v149 = UserInputService:GetMouseLocation() - topLeftInset
                    v148 = v149
                    arg48.Position = UDim2.new(0, v149.X, 0, v149.Y)
                    task.wait()
                end

                arg48.Selectable, arg48.Active = true, true
                local v150 = GetObjectFromPosition(v148)
                v148 = v150

                if v148 then
                    v148 = GetItemInfo(v150)
                end

                local v151 = v148 and v148.Key or table.find(t_17, v150)
                local v152

                if v151 then
                    v152 = v151 == 11 or v151 == 12

                    if v152 then
                        if v39(v145.Item) then
                            if v148 and Key then
                                v152 = Key == 11 or Key == 12

                                if v152 and not v39(v148.Item) then
                                    v151 = Key
                                    v148 = nil
                                    ReplicatedStorage.Notify:Fire(
                                        "QUICK USE SLOTS TAKE UTILITY AND HEALING",
                                        "Warning"
                                    )
                                end
                            end
                        else
                            v151 = Key
                            v148 = nil
                            ReplicatedStorage.Notify:Fire(
                                "QUICK USE SLOTS TAKE UTILITY AND HEALING",
                                "Warning"
                            )
                        end
                    elseif v148 and Key then
                        v152 = Key == 11 or Key == 12

                        if v152 and not v39(v148.Item) then
                            v151 = Key
                            v148 = nil
                            ReplicatedStorage.Notify:Fire(
                                "QUICK USE SLOTS TAKE UTILITY AND HEALING",
                                "Warning"
                            )
                        end
                    end
                elseif v148 and Key then
                    v152 = Key == 11 or Key == 12

                    if v152 and not v39(v148.Item) then
                        v151 = Key
                        v148 = nil
                        ReplicatedStorage.Notify:Fire(
                            "QUICK USE SLOTS TAKE UTILITY AND HEALING",
                            "Warning"
                        )
                    end
                end

                if v148 then
                    v148.Key = Key
                    UpdateItemButton(v148.Button)
                end

                if v151 then
                    v145.Key = v151
                end

                if v147 and v150 and v150.Parent == List and v150.Name == v147 then
                    Items.EquipGear:FireServer(v145.Item)
                end

                if not v150 and v146 and v146.Dropable then
                    task.spawn(function() -- line: 883
                        -- upvalues:
                        --  [1] t_16 (ref)
                        --  [2] v145 (copy)
                        --  [3] ReplicatedStorage (ref)
                        --  [4] Items (ref)

                        local v153 = t_16[v145.Item.Name]
                        local v155 = if v153 then ReplicatedStorage.Prompt:Invoke(
                            "DROPPING " .. v145.Item.Name:upper(),
                            "How many would you like to drop?",
                            NumberRange.new(1, v153.Stacks)
                        ) or "No" else ReplicatedStorage.Prompt:Invoke(
                            "ARE YOU SURE?",
                            ("You are about to <b>DROP</b> your <b>%s</b>"):format(
                                v145.Item.Name:upper()
                            ),
                            { "No", "Yes" }
                        )

                        if v155 == "Yes" or typeof(v155) == "number" then
                            Items.Drop:FireServer(v145.Item, v153 and v155)
                        end
                    end)
                end

                UpdateGearContainers()
                UpdateItemButton(arg48)
                v26 = false
            end

            local _ = function(arg49) --[[ EquipFromIndex ]] -- line: 907
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] v10 (copy)
                --  [3] EquipItem (copy)
                --  [4] UnequipItem (copy)

                local v157 = GetItemInfo(arg49)

                if not v157 then
                    return
                end

                local Item = v157.Item

                if not (Item and Item.Parent == v10) then
                    EquipItem(v157.Item)

                    return
                end

                UnequipItem()
            end

            local function GetWheelGroup(arg50) -- line: 922
                -- upvalues:
                --  [1] ItemDatabase_m (copy)
                --  [2] t_6 (copy)

                if not arg50 or arg50:GetAttribute("Broken") then
                    return
                end

                local v159 = ItemDatabase_m[arg50.Name]

                for _, val_11 in ipairs(t_6) do
                    local v160 = val_11.Match(arg50, v159)

                    if v160 then
                        return val_11, v160
                    end
                end
            end

            local function QuickUseKind(arg51) -- line: 933
                -- upvalues:
                --  [1] GetWheelGroup (copy)

                local v161, v162 = GetWheelGroup(arg51)

                if not v161 then
                    return
                end

                if v161.Title == "UTILITY" then
                    if arg51:GetAttribute("Throwable") then
                        return "QuickUseThrow"
                    end

                    if v162 == "DEPLOYABLE" and arg51:GetAttribute("Consumable") then
                        return "QuickUseConsume"
                    end

                    return nil
                else
                    if v161.Title == "HEALING" and arg51:GetAttribute("Consumable") then
                        return "QuickUseConsume"
                    end

                    return
                end
            end

            function v38(arg52) -- line: 946
                -- upvalues:
                --  [1] color (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo (copy)

                local Keybind_3 = arg52.Button:FindFirstChild("Keybind")

                if not Keybind_3 then
                    return
                end

                local v163 = Keybind_3:GetAttribute("DefaultColor")

                if typeof(v163) ~= "Color3" then
                    v163 = Keybind_3.TextColor3
                    Keybind_3:SetAttribute("DefaultColor", v163)
                end

                local Key_1 = arg52.Key
                local v165 = (Key_1 == 11 or Key_1 == 12) and color or v163

                if Keybind_3.TextColor3 ~= v165 then
                    TweenService:Create(Keybind_3, tweenInfo, { TextColor3 = v165 }):Play()
                end
            end

            function v39(arg53) -- line: 959
                -- upvalues:
                --  [1] GetWheelGroup (copy)

                local v166 = GetWheelGroup(arg53)

                return if v166 == nil then false else v166.Title == "UTILITY" or v166.Title == "HEALING"
            end

            local function StartQuickUse(arg54, arg55, arg56, arg57) -- line: 965
                -- upvalues:
                --  [1] EquipItem (copy)
                --  [2] t_14 (copy)
                --  [3] v10 (copy)
                --  [4] v37 (ref)

                if not EquipItem(arg54) then
                    return false
                end

                local v168 = t_14
                local v169 = t_14
                local v170 = t_14
                local v171 = arg57 == true
                v168.Item = arg54
                v169.Previous = arg56
                v170.AimCamera = v171
                t_14.StartedAt = os.clock()
                local v173 = t_14
                v173.Id += 1
                local Id = t_14.Id
                task.spawn(function() -- line: 971
                    -- upvalues:
                    --  [1] t_14 (ref)
                    --  [2] Id (copy)
                    --  [3] arg54 (copy)
                    --  [4] v10 (ref)
                    --  [5] arg55 (copy)
                    --  [6] v37 (ref)

                    local v174 = os.clock() + 1.5
                    local v176

                    repeat
                        task.wait()

                        if t_14.Id ~= Id then
                            break
                        end

                        local v175 = arg54
                        v176 = v175 and v175.Parent == v10
                    until v176 or v174 < os.clock()

                    if t_14.Id ~= Id then
                        return
                    end

                    local v177 = arg54
                    local v178 = v177 and v177.Parent == v10

                    if v178 then
                        v178 = t_14
                        v177 = arg55 == "QuickUseThrow"
                        v178.Lock = v177
                        local Success
                        Success, v177 = pcall(_G[arg55], arg54, t_14.AimCamera)

                        if Success and v177 then
                            repeat
                                task.wait()
                            until t_14.Id ~= Id or arg54.Parent ~= v10 or os.clock() + 5 < os.clock()
                        end

                        if t_14.Id ~= Id then
                            return
                        end
                    end

                    local v180 = arg54
                    local v182 = v37
                    local v181 = v180 and v180.Parent == v10

                    if v181 then
                        v181 = arg54:GetAttribute("Armed")
                    end

                    v182(not v181)
                end)

                return true
            end

            function v37(arg58) -- line: 993
                -- upvalues:
                --  [1] t_14 (copy)
                --  [2] v24 (ref)
                --  [3] Backpack (copy)
                --  [4] QuickUseKind (copy)
                --  [5] StartQuickUse (copy)
                --  [6] Items (copy)
                --  [7] t_102 (ref)
                --  [8] PredictEquip (copy)
                --  [9] v10 (copy)

                local Item_1 = t_14.Item
                local Previous = t_14.Previous
                local Next = t_14.Next

                if not Item_1 then
                    return
                end

                t_14.Item, t_14.Previous, t_14.Next, t_14.Lock = nil, nil, nil, false
                local v183 = t_14
                v183.Id += 1

                if not arg58 or not v24 then
                    return
                end

                if Next then
                    local v184 = Next.Item == Item_1 and Backpack:FindFirstChild(Item_1.Name) or Next.Item
                    local v185 = v184

                    if v185 then
                        v185 = false

                        if v184.Parent == Backpack then
                            v185 = if v184:GetAttribute("Tool") ~= true then false else true

                            if v185 then
                                v185 = QuickUseKind(v184)
                            end
                        end
                    end

                    if v185 and StartQuickUse(v184, v185, Previous, Next.AimCamera) then
                        return
                    end
                end

                if Previous and Previous.Parent == Backpack then
                    Items.Equip:FireServer(Previous, nil, "Return")
                    t_102 = { Item = Previous, At = os.clock() }
                    PredictEquip(Previous, true)

                    return
                end

                if Item_1 and Item_1.Parent == v10 then
                    Items.Unequip:FireServer()
                    t_102 = { Item = false, At = os.clock() }
                end
            end

            local function TryQuickUse(arg59, arg60) -- line: 1019
                -- upvalues:
                --  [1] t_14 (copy)
                --  [2] v25 (ref)
                --  [3] QuickUseKind (copy)
                --  [4] v24 (ref)
                --  [5] v31 (ref)
                --  [6] v10 (copy)
                --  [7] t_102 (ref)
                --  [8] Backpack (copy)
                --  [9] v32 (ref)
                --  [10] StartQuickUse (copy)

                local v187 = arg59

                if v187 then
                    v187 = arg59.Item
                end

                if v187 then
                    local Key_2 = arg59.Key
                    local v188 = Key_2 == 11 or Key_2 == 12

                    if not v188 then
                        return false
                    end

                    v188 = if t_14.Item == nil then false else v187 == t_14.Item or v187.Name == t_14.Item.Name

                    if v188 and not v25 then
                        return true
                    end

                    if t_14.Lock then
                        if v25 or not QuickUseKind(v187) then
                            local v191 = if v188 then nil else v187 or nil
                            t_14.Previous, t_14.Next = v191, nil
                        else
                            t_14.Next = { Item = v187, AimCamera = arg60 }
                        end

                        return true
                    end

                    v188 = _G.CharacterStates

                    if not v24 or v25 or v31 or v188 and v188.ForceEquip then
                        return false
                    end

                    v188 = not (v187 and v187.Parent == v10)

                    if v188 then
                        v188 = QuickUseKind(v187)
                    end

                    if not v188 then
                        return false
                    end

                    local v193 = t_102
                    local v194

                    if t_14.Item then
                        v194 = t_14.Previous
                    else
                        local clockTime = os.clock()

                        if
                            v193
                            and clockTime - v193.At < 1
                            and v193.Item ~= v187
                            and (v193.Item == false or v193.Item.Parent == Backpack or v193.Item.Parent == v10)
                        then
                            v194 = v193.Item or nil
                        else
                            local v195 = v32
                            v194 = v195 and v195.Parent == v10 and v32 or nil
                        end
                    end

                    return (StartQuickUse(v187, v188, v194, arg60))
                else
                    return false
                end
            end

            local function CanHoldQuickUse(arg61) -- line: 1058
                -- upvalues:
                --  [1] t_14 (copy)
                --  [2] v24 (ref)
                --  [3] v25 (ref)
                --  [4] v10 (copy)
                --  [5] QuickUseKind (copy)

                local v198 = arg61

                if v198 then
                    v198 = arg61.Item
                end

                local v199 = false

                if v198 ~= nil then
                    local Key_3 = arg61.Key
                    v199 = Key_3 == 11 or Key_3 == 12

                    if v199 then
                        v199 = not t_14.Lock

                        if v199 then
                            v199 = false

                            if t_14.Item ~= v198 then
                                v199 = v24

                                if v199 then
                                    v199 = not v25

                                    if v199 then
                                        v199 = not (v198 and v198.Parent == v10) and QuickUseKind(
                                            v198
                                        ) ~= nil
                                    end
                                end
                            end
                        end
                    end
                end

                return v199
            end

            local _ = function(arg62, arg63) --[[ HoldQuickUse ]] -- line: 1064
                -- upvalues:
                --  [1] t_13 (copy)

                arg62.Quick = true
                t_13.Held = arg62
                task.delay(0.3, function() -- line: 1067
                    -- upvalues:
                    --  [1] t_13 (ref)
                    --  [2] arg62 (copy)
                    --  [3] arg63 (copy)

                    if t_13.Held ~= arg62 then
                        return
                    end

                    t_13.Held = nil
                    arg63()
                end)
            end

            function _G.QuickUseHandOff(arg64) -- line: 1075
                -- upvalues:
                --  [1] t_14 (copy)
                --  [2] v37 (ref)

                if t_14.Item and t_14.Item == arg64 then
                    local t_61 = { Tool = arg64, Previous = t_14.Previous }
                    t_14.HandOff = t_61
                    v37(false)
                end

                local HandOff = t_14.HandOff

                if HandOff and HandOff.Tool == arg64 then
                    return HandOff.Previous
                end

                return arg64
            end

            local _ = function() --[[ CanUseWheel ]] -- line: 1085
                -- upvalues:
                --  [1] v24 (ref)
                --  [2] v25 (ref)
                --  [3] t_14 (copy)
                --  [4] PlayerGui (copy)

                local CharacterStates = _G.CharacterStates
                local v201 = v24

                if v201 then
                    v201 = not v25

                    if v201 then
                        v201 = not (CharacterStates and CharacterStates.ForceEquip)

                        if v201 then
                            v201 = not t_14.Lock

                            if v201 then
                                v201 = if typeof(_G.OpenRadialMenu) == "function" then if PlayerGui:FindFirstChild(
                                    "Store"
                                ) == nil then false else true else false
                            end
                        end
                    end
                end

                return v201
            end

            local function ResolveWheelItem(arg65, arg66, arg67) -- line: 1091
                -- upvalues:
                --  [1] Backpack (copy)
                --  [2] v10 (copy)
                --  [3] GetWheelGroup (copy)

                local v203 = arg65

                if arg65.Parent ~= Backpack then
                    if arg65.Parent == v10 then
                        if not (if arg65:GetAttribute("Tool") ~= true then false else true) then
                            v203 = Backpack:FindFirstChild(arg66)
                        end
                    else
                        v203 = Backpack:FindFirstChild(arg66)
                    end
                end

                if v203 then
                    if (if v203:GetAttribute("Tool") ~= true then false else true) and GetWheelGroup(
                        v203
                    ) == arg67 then
                        return v203
                    end
                end
            end

            local _ = function(arg68) --[[ IsWheelItemHeld ]] -- line: 1100
                -- upvalues:
                --  [1] v10 (copy)
                --  [2] t_16 (copy)
                --  [3] v32 (ref)

                return if arg68.Parent ~= v10 then if t_16[arg68.Name] == nil then false else if v32 == nil then false else if v32.Parent ~= v10 then false else v32.Name == arg68.Name else true
            end

            local function MoveIntoSlot(arg69, arg70) -- line: 1107
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] t_13 (copy)
                --  [3] UpdateItemButton (copy)

                local v205 = GetItemInfo(arg70)
                local v206 = arg69 and GetItemInfo(arg69)

                if not v205 or v205 == v206 then
                    return
                end

                local Key_4 = v205.Key
                v205.Key = arg69

                if v206 then
                    v206.Key = Key_4
                    local t_62 = { Item = v206.Item, Name = v206.Item.Name, Placed = v205 }
                    t_13.LastPick[arg69] = t_62
                    UpdateItemButton(v206.Button)
                end

                UpdateItemButton(v205.Button)
            end

            local _ = function(arg71, arg72, arg73, arg74) --[[ PickWheelItem ]] -- line: 1121
                -- upvalues:
                --  [1] ResolveWheelItem (copy)
                --  [2] MoveIntoSlot (copy)
                --  [3] v10 (copy)
                --  [4] t_16 (copy)
                --  [5] v32 (ref)
                --  [6] EquipItem (copy)

                local v207 = ResolveWheelItem(arg72, arg73, arg71)

                if not v207 then
                    return
                end

                if arg74 then
                    MoveIntoSlot(arg74, v207)
                end

                local v208 = if v207.Parent ~= v10 then if t_16[v207.Name] == nil then false else if v32 == nil then false else if v32.Parent ~= v10 then false else v32.Name == v207.Name else true

                if not v208 then
                    EquipItem(v207)
                end
            end

            local function OpenSlotWheel(arg75) -- line: 1128
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] GetWheelGroup (copy)
                --  [3] ItemDatabase_m (copy)
                --  [4] t_15 (copy)
                --  [5] TypeDatabase_m (copy)
                --  [6] t_16 (copy)
                --  [7] v10 (copy)
                --  [8] ResolveWheelItem (copy)
                --  [9] MoveIntoSlot (copy)
                --  [10] v32 (ref)
                --  [11] EquipItem (copy)

                local Name = GetItemInfo(arg75)
                local v210 = Name

                if v210 then
                    v210 = GetWheelGroup(Name.Item)
                end

                if not v210 then
                    return
                end

                local _ = function(arg76) --[[ GetCategory ]] -- line: 1136
                    -- upvalues:
                    --  [1] v210 (copy)
                    --  [2] ItemDatabase_m (ref)

                    return v210.Category and v210.Category(arg76, ItemDatabase_m[arg76.Name]) or 0
                end

                local Item_2 = Name.Item
                local v212 = v210.Category and v210.Category(Item_2, ItemDatabase_m[Item_2.Name]) or 0
                local t_63 = {}
                local v214, v215

                for _, val_12 in ipairs(t_15) do
                    local v213
                    v213, v214 = GetWheelGroup(val_12.Item)

                    if v213 == v210 then
                        local Item_3 = val_12.Item
                        v215 = v210.Category and v210.Category(Item_3, ItemDatabase_m[Item_3.Name]) or 0
                        local t_64 = {
                            Info = val_12,
                            Word = v214,
                            Category = v215,
                            SameCategory = nil
                        }
                        local v216 = v215 == v212
                        t_64.SameCategory = v216
                        table.insert(t_63, t_64)
                    end
                end

                if #t_63 < 2 then
                    return
                end

                table.sort(t_63, function(arg77, arg78) -- line: 1151
                    return if arg77.SameCategory == arg78.SameCategory then if arg77.Category == arg78.Category then arg77.Info.Item.Name < arg78.Info.Item.Name else arg77.Category < arg78.Category else arg77.SameCategory
                end)

                for index_2 = 9, #t_63 do
                    if t_63[index_2].Info == Name then
                        t_63[8] = t_63[index_2]
                        break
                    end
                end

                v212 = {}

                for index_3 = 1, math.min(#t_63, 8) do
                    local Item_4 = t_63[index_3].Info.Item
                    local Name = Item_4.Name
                    local v217 = ItemDatabase_m[Name]
                    local v218 = TypeDatabase_m
                    v214 = v217 and v217.Type
                    local v219 = v218[v214]
                    local v220 = t_16[Name]
                    v214 = v219 and v219.Color or TypeDatabase_m.Default.Color
                    local v222
                    local _
                    v215, _, v222 = Color3.toHSV(v214)

                    if v222 < 0.2 then
                        v214 = TypeDatabase_m.Default.Color
                    end

                    local t_65 = {
                        Title = Name,
                        SubTitle = nil,
                        Icon = nil,
                        Color = nil,
                        Function = nil
                    }
                    local v224 = if Item_4 and Item_4.Parent == v10 then "EQUIPPED" else v220 and v220.Stacks > 1 and "x" .. v220.Stacks or t_63[index_3].Word
                    t_65.SubTitle = v224
                    v224 = v217 and v217.Icon or ItemDatabase_m.Default.Icon
                    t_65.Icon = v224
                    t_65.Color = v214

                    function t_65.Function() -- line: 1183
                        -- upvalues:
                        --  [1] v210 (copy)
                        --  [2] Item_4 (copy)
                        --  [3] Name (copy)
                        --  [4] arg75 (copy)
                        --  [5] ResolveWheelItem (ref)
                        --  [6] MoveIntoSlot (ref)
                        --  [7] v10 (ref)
                        --  [8] t_16 (ref)
                        --  [9] v32 (ref)
                        --  [10] EquipItem (ref)

                        local v225 = arg75
                        local v226 = ResolveWheelItem(Item_4, Name, v210)

                        if not v226 then
                            return
                        end

                        if v225 then
                            MoveIntoSlot(v225, v226)
                        end

                        local v227 = if v226.Parent ~= v10 then if t_16[v226.Name] == nil then false else if v32 == nil then false else if v32.Parent ~= v10 then false else v32.Name == v226.Name else true

                        if not v227 then
                            EquipItem(v226)
                        end
                    end

                    table.insert(v212, t_65)
                end

                return _G.OpenRadialMenu(v210.Title, v212, { ReleaseOnly = true })
            end

            local t_66 = {}
            t_66[Enum.KeyCode.DPadLeft] = "GUNS"
            t_66[Enum.KeyCode.DPadRight] = "MELEES"
            t_66[Enum.KeyCode.DPadUp] = "UTILITY"
            t_66[Enum.KeyCode.DPadDown] = "HEALING"

            local _ = function(arg79) --[[ ItemKind ]] -- line: 1198
                -- upvalues:
                --  [1] GetWheelGroup (copy)

                if arg79:FindFirstChild("GunStatus") then
                    return "GUNS"
                end

                if arg79:FindFirstChild("MeleeStatus") then
                    return "MELEES"
                end

                local v228 = GetWheelGroup(arg79)

                return if not v228 then nil else if v228.Title == "UTILITY" then v228.Title or nil else if v228.Title ~= "HEALING" then nil else v228.Title or nil
            end

            local function OpenTypeWheel(arg80) -- line: 1204
                -- upvalues:
                --  [1] t_15 (copy)
                --  [2] GetWheelGroup (copy)
                --  [3] ItemDatabase_m (copy)
                --  [4] TypeDatabase_m (copy)
                --  [5] t_16 (copy)
                --  [6] v10 (copy)
                --  [7] Backpack (copy)
                --  [8] v32 (ref)
                --  [9] EquipItem (copy)

                local t_67 = {}
                local v230

                for _, val_13 in ipairs(t_15) do
                    if not val_13.Item:GetAttribute("Broken") then
                        local Item_5 = val_13.Item

                        if Item_5:FindFirstChild("GunStatus") then
                            v230 = "GUNS"
                        elseif Item_5:FindFirstChild("MeleeStatus") then
                            v230 = "MELEES"
                        else
                            local v231 = GetWheelGroup(Item_5)
                            v230 = if not v231 then nil else if v231.Title == "UTILITY" then v231.Title or nil else if v231.Title ~= "HEALING" then nil else v231.Title or nil
                        end

                        if v230 == arg80 then
                            table.insert(t_67, val_13)
                        end
                    end
                end

                if #t_67 == 0 then
                    return
                end

                table.sort(t_67, function(arg81, arg82) -- line: 1210
                    return arg81.Item.Name < arg82.Item.Name
                end)
                local t_68 = {}

                for index_4 = 1, math.min(#t_67, 8) do
                    local Item_6 = t_67[index_4].Item
                    local Name_1 = Item_6.Name
                    local v235 = ItemDatabase_m[Name_1]
                    local v237 = TypeDatabase_m
                    local v236 = v235 and v235.Type
                    local v238 = v237[v236]
                    local v239 = t_16[Name_1]
                    v236 = v238 and v238.Color or TypeDatabase_m.Default.Color
                    local _, _, v242 = Color3.toHSV(v236)

                    if v242 < 0.2 then
                        v236 = TypeDatabase_m.Default.Color
                    end

                    local t_69 = {
                        Title = Name_1,
                        SubTitle = nil,
                        Icon = nil,
                        Color = nil,
                        Function = nil
                    }
                    local v244 = if Item_6 and Item_6.Parent == v10 then "EQUIPPED" else v239 and v239.Stacks > 1 and "x" .. v239.Stacks or nil
                    t_69.SubTitle = v244
                    v244 = v235 and v235.Icon or ItemDatabase_m.Default.Icon
                    t_69.Icon = v244
                    t_69.Color = v236

                    function t_69.Function() -- line: 1227
                        -- upvalues:
                        --  [1] Item_6 (copy)
                        --  [2] Backpack (ref)
                        --  [3] v10 (ref)
                        --  [4] Name_1 (copy)
                        --  [5] t_16 (ref)
                        --  [6] v32 (ref)
                        --  [7] EquipItem (ref)

                        local v245 = if Item_6.Parent ~= Backpack then Item_6.Parent == v10 and Item_6 or Backpack:FindFirstChild(
                            Name_1
                        ) else Item_6 or Backpack:FindFirstChild(Name_1)

                        if v245 then
                            local v246 = if v245.Parent ~= v10 then if t_16[v245.Name] == nil then false else if v32 == nil then false else if v32.Parent ~= v10 then false else v32.Name == v245.Name else true

                            if not v246 then
                                EquipItem(v245)
                            end
                        end
                    end

                    table.insert(t_68, t_69)
                end

                return _G.OpenRadialMenu(arg80, t_68, { ReleaseOnly = true })
            end

            local function EquipLastPick(arg83) -- line: 1236
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] GetWheelGroup (copy)
                --  [3] t_13 (copy)
                --  [4] ResolveWheelItem (copy)
                --  [5] MoveIntoSlot (copy)
                --  [6] v31 (ref)
                --  [7] EquipItem (copy)

                local v247 = GetItemInfo(arg83)
                local v248 = v247 and GetWheelGroup(v247.Item)
                local v249 = v248

                if v249 then
                    v249 = t_13.LastPick[arg83]
                end

                if not v249 or v249.Placed ~= v247 then
                    return false
                end

                local v250 = ResolveWheelItem(v249.Item, v249.Name, v248)

                if not v250 or GetItemInfo(v250) == v247 then
                    return false
                end

                MoveIntoSlot(arg83, v250)

                if v31 then
                    task.delay(0.05, EquipItem, v250)
                else
                    EquipItem(v250)
                end

                return true
            end

            local _ = function(arg84, arg85, arg86) --[[ TapSlot ]] -- line: 1250
                -- upvalues:
                --  [1] TryQuickUse (copy)
                --  [2] GetItemInfo (copy)
                --  [3] v10 (copy)
                --  [4] EquipItem (copy)
                --  [5] UnequipItem (copy)
                --  [6] t_13 (copy)

                local v251 = TryQuickUse

                if not arg86 and v251(GetItemInfo(arg84), arg85) then
                    return
                end

                local v252 = GetItemInfo(arg84)

                if v252 then
                    local Item_7 = v252.Item

                    if not (Item_7 and Item_7.Parent == v10) then
                        EquipItem(v252.Item)
                    else
                        UnequipItem()
                    end
                end

                t_13.TapSlot = arg84
                t_13.TapAt = os.clock()
            end

            local function CancelWheel() -- line: 1259
                -- upvalues:
                --  [1] t_13 (copy)

                local Held = t_13.Held
                t_13.Held = nil

                if Held and Held.Close then
                    Held.Close(false, true)
                end
            end

            local _ = function(arg87) --[[ PressWheelSlot ]] -- line: 1265
                -- upvalues:
                --  [1] t_13 (copy)
                --  [2] v24 (ref)
                --  [3] v25 (ref)
                --  [4] t_14 (copy)
                --  [5] PlayerGui (copy)
                --  [6] EquipLastPick (copy)
                --  [7] OpenSlotWheel (copy)

                local v255 = if t_13.TapSlot ~= arg87 then false else os.clock() - t_13.TapAt <= 0.3
                t_13.TapSlot = nil
                local CharacterStates_1 = _G.CharacterStates
                local v256 = v24

                if v256 then
                    v256 = not v25

                    if v256 then
                        v256 = not (CharacterStates_1 and CharacterStates_1.ForceEquip)

                        if v256 then
                            v256 = not t_14.Lock

                            if v256 then
                                v256 = if typeof(_G.OpenRadialMenu) == "function" then if PlayerGui:FindFirstChild(
                                    "Store"
                                ) == nil then false else true else false
                            end
                        end
                    end
                end

                if not v256 then
                    return
                end

                if v255 and EquipLastPick(arg87) then
                    return true
                end

                return OpenSlotWheel(arg87)
            end

            local t_70 = {}
            UserInputService.TouchStarted:Connect(function(arg88) -- line: 1275
                -- upvalues:
                --  [1] t_70 (copy)

                t_70[arg88] = os.clock()
            end)
            UserInputService.TouchEnded:Connect(function(otherPart: BasePart) -- line: 1278
                -- upvalues:
                --  [1] t_70 (copy)

                t_70[otherPart] = nil
            end)

            local _ = function(arg90) --[[ IsFreshTouch ]] -- line: 1281
                -- upvalues:
                --  [1] t_70 (copy)

                local v259 = t_70[arg90]

                return if arg90.UserInputState ~= Enum.UserInputState.Begin then false else not v259 or os.clock() - v259 < 0.1
            end

            local function PressTouch(arg91, arg92, arg93) -- line: 1286
                -- upvalues:
                --  [1] t_13 (copy)
                --  [2] v24 (ref)
                --  [3] v25 (ref)
                --  [4] t_14 (copy)
                --  [5] PlayerGui (copy)
                --  [6] EquipLastPick (copy)
                --  [7] OpenSlotWheel (copy)
                --  [8] CanHoldQuickUse (copy)
                --  [9] TryQuickUse (copy)
                --  [10] GetItemInfo (copy)
                --  [11] v10 (copy)
                --  [12] EquipItem (copy)
                --  [13] UnequipItem (copy)

                local Key_5 = arg91.Key
                local Held_1 = t_13.Held

                local function LiftedOnButton() -- line: 1291
                    -- upvalues:
                    --  [1] arg92 (copy)
                    --  [2] arg91 (copy)

                    local Position_1 = arg92.Position
                    local AbsolutePosition = arg91.Button.AbsolutePosition
                    local AbsoluteSize = arg91.Button.AbsoluteSize
                    local v261 = if arg92.UserInputState ~= Enum.UserInputState.End then false else Position_1.X >= AbsolutePosition.X and Position_1.X <= AbsolutePosition.X + AbsoluteSize.X and Position_1.Y >= AbsolutePosition.Y and Position_1.Y <= AbsolutePosition.Y + AbsoluteSize.Y

                    return v261
                end

                local v262, v263

                if Held_1 then
                    v262 = Held_1.Touch and (if Held_1.Slot ~= Key_5 then false else not Held_1.Quick and Held_1.IsOpen())
                    v263 = t_13.Held
                    t_13.Held = nil

                    if v263 and v263.Close then
                        v263.Close(false, true)
                    end

                    if v262 then
                        return
                    end
                end

                v262 = nil
                v263 = nil
                local v264, v268

                if Key_5 then
                    v264 = if t_13.TapSlot ~= Key_5 then false else os.clock() - t_13.TapAt <= 0.3
                    t_13.TapSlot = nil
                    local CharacterStates_2 = _G.CharacterStates
                    local v265 = v24

                    if v265 then
                        v265 = not v25

                        if v265 then
                            v265 = not (CharacterStates_2 and CharacterStates_2.ForceEquip)

                            if v265 then
                                v265 = not t_14.Lock

                                if v265 then
                                    v265 = if typeof(_G.OpenRadialMenu) == "function" then if PlayerGui:FindFirstChild(
                                        "Store"
                                    ) == nil then false else true else false
                                end
                            end
                        end
                    end

                    local v267

                    if not v265 then
                        v267 = nil
                        v268 = nil
                    else
                        local _ = v263.Close

                        if v264 and EquipLastPick(Key_5) then
                            v267 = true
                            v268 = nil
                        else
                            local v269, v270 = OpenSlotWheel(Key_5)
                            v267 = v269
                            v268 = v270
                        end
                    end

                    v262 = v267
                    v263 = v268
                end

                if v262 == true then
                    return
                end

                if not v262 and not CanHoldQuickUse(arg91) then
                    arg93(true)

                    return
                end

                if not v262 then
                    local t_73 = { Touch = true, Slot = Key_5, Quick = true }
                    t_13.Held = t_73

                    repeat
                        task.wait()
                    until t_13.Held ~= t_73 or os.clock() + 0.3 < os.clock() or arg92.UserInputState == Enum.UserInputState.End or arg92.UserInputState == Enum.UserInputState.Cancel

                    if t_13.Held ~= t_73 then
                        return
                    end

                    t_13.Held, v268, v264 = nil, arg93, LiftedOnButton
                    v268((v264()))

                    return
                else
                    local t_74 = { Touch = true, Slot = Key_5, Close = v262, IsOpen = v263 }
                    t_13.Held = t_74

                    repeat
                        task.wait()
                    until t_13.Held ~= t_74 or arg92.UserInputState == Enum.UserInputState.End or arg92.UserInputState == Enum.UserInputState.Cancel

                    if t_13.Held ~= t_74 then
                        return
                    end

                    if v263() and v262(false) then
                        t_13.Held, v268 = nil, LiftedOnButton

                        if v268() and TryQuickUse(GetItemInfo(Key_5), true) then
                            return
                        end

                        local v275 = GetItemInfo(Key_5)

                        if v275 then
                            local Item_8 = v275.Item

                            if not (Item_8 and Item_8.Parent == v10) then
                                EquipItem(v275.Item)
                            else
                                UnequipItem()
                            end
                        end

                        t_13.TapSlot = Key_5
                        t_13.TapAt = os.clock()
                    end

                    return
                end
            end

            for _, val_14 in pairs({ "GunCache", "MeleeCache" }) do
                task.spawn(function() -- line: 1338
                    -- upvalues:
                    --  [1] v11 (copy)
                    --  [2] val_14 (copy)
                    --  [3] ContentProvider (copy)

                    local v278 = v11:WaitForChild(val_14, 60)

                    if not v278 then
                        return
                    end

                    v278.ChildAdded:Connect(function(child_7: Instance) --[[ Preload ]] -- line: 1341
                        -- upvalues:
                        --  [1] ContentProvider (ref)

                        task.spawn(
                            pcall,
                            ContentProvider.PreloadAsync,
                            ContentProvider,
                            { child_7 }
                        )
                    end)

                    for _, child_6 in v278:GetChildren() do
                        task.spawn(
                            pcall,
                            ContentProvider.PreloadAsync,
                            ContentProvider,
                            { child_6 }
                        )
                    end
                end)
            end

            local t_78 = {}

            local function PreloadItemAnimations(arg95) -- line: 1348
                -- upvalues:
                --  [1] t_78 (copy)
                --  [2] ContentProvider (copy)

                local PreloadAnimations = arg95:GetAttribute("PreloadAnimations")

                if typeof(PreloadAnimations) ~= "string" then
                    return
                end

                local t_79 = {}

                for _, val_15 in string.split(PreloadAnimations, ",") do
                    if val_15 ~= "" and not t_78[val_15] then
                        t_78[val_15] = true
                        local Animation = Instance.new("Animation")
                        Animation.AnimationId = val_15
                        table.insert(t_79, Animation)
                    end
                end

                if #t_79 > 0 then
                    task.spawn(pcall, ContentProvider.PreloadAsync, ContentProvider, t_79)
                end
            end

            local function AddItem(arg96) -- line: 1366
                -- upvalues:
                --  [1] PreloadItemAnimations (copy)
                --  [2] GetItemInfo (copy)
                --  [3] ItemDatabase_m (copy)
                --  [4] t_16 (copy)
                --  [5] UpdateItemButton (copy)
                --  [6] CreateButton (copy)
                --  [7] t_15 (copy)
                --  [8] v25 (ref)
                --  [9] Preview (copy)
                --  [10] v27 (ref)
                --  [11] Items (copy)
                --  [12] TryQuickUse (copy)
                --  [13] v10 (copy)
                --  [14] EquipItem (copy)
                --  [15] UnequipItem (copy)
                --  [16] v29 (ref)
                --  [17] CanHoldQuickUse (copy)
                --  [18] DragButton (copy)
                --  [19] t_70 (copy)
                --  [20] PressTouch (copy)
                --  [21] v39 (ref)
                --  [22] t (copy)
                --  [23] v1 (ref)
                --  [24] UpdateHotbar (copy)

                if not (if arg96:GetAttribute("Tool") ~= true then false else true) then
                    return
                end

                PreloadItemAnimations(arg96)
                local PreloadAnimations_1 = arg96:GetAttribute("PreloadAnimations")
                local MeleeStatus = arg96:FindFirstChild("MeleeStatus")

                if PreloadAnimations_1 == nil and MeleeStatus then
                    arg96:GetAttributeChangedSignal("PreloadAnimations"):Once(function() -- line: 1372
                        -- upvalues:
                        --  [1] PreloadItemAnimations (ref)
                        --  [2] arg96 (copy)

                        PreloadItemAnimations(arg96)
                    end)
                end

                if GetItemInfo(arg96, true) then
                    return
                end

                local v281 = ItemDatabase_m[arg96.Name]
                local v283 = t_16[arg96.Name]
                local v284 = v281 and v281.Stackable
                local v282 = v281 and v281.Compatibility and v281.Compatibility.Type
                local v285 = false
                local v286 = false

                if v283 then
                    v283.Stacks += 1
                    UpdateItemButton(arg96)

                    return
                end

                local v287 = CreateButton(v281, arg96.Name, true)
                v287:SetAttribute("TutorialItemName", arg96.Name)
                local t_82 = { Item = arg96, Button = v287, Connections = {} }
                table.insert(t_15, t_82)

                if v284 then
                    t_16[arg96.Name] = { Stacks = 1, ItemInfo = t_82 }
                end

                if not v283 then
                    table.insert(t_82.Connections, arg96.AttributeChanged:Connect(function(
                        attribute: string
                    ) -- line: 1406
                        -- upvalues:
                        --  [1] UpdateItemButton (ref)
                        --  [2] arg96 (copy)

                        if attribute == "EquipID" then
                            return
                        end

                        UpdateItemButton(arg96)
                    end))
                    local Attachments = arg96:FindFirstChild("Attachments")

                    if Attachments then
                        table.insert(t_82.Connections, Attachments.AttributeChanged:Connect(function() -- line: 1414
                            -- upvalues:
                            --  [1] UpdateItemButton (ref)
                            --  [2] arg96 (copy)

                            UpdateItemButton(arg96)
                        end))
                    end
                end

                v287.MouseButton2Click:Connect(function() -- line: 1421
                    -- upvalues:
                    --  [1] v25 (ref)
                    --  [2] Preview (ref)
                    --  [3] t_82 (ref)

                    if v25 then
                        Preview(t_82.Item)
                    end
                end)

                local function ClickAction(arg98) -- line: 1426
                    -- upvalues:
                    --  [1] v282 (copy)
                    --  [2] v27 (ref)
                    --  [3] Items (ref)
                    --  [4] t_82 (ref)
                    --  [5] TryQuickUse (ref)
                    --  [6] v10 (ref)
                    --  [7] EquipItem (ref)
                    --  [8] UnequipItem (ref)

                    if v282 and v27 then
                        Items.EquipGear:FireServer(t_82.Item)

                        return
                    end

                    if arg98 and TryQuickUse(t_82, true) then
                        return
                    end

                    local Item_9 = t_82.Item

                    if not (Item_9 and Item_9.Parent == v10) then
                        EquipItem(t_82.Item)

                        return
                    end

                    UnequipItem()
                end

                v287.MouseButton1Down:Connect(function() -- line: 1442
                    -- upvalues:
                    --  [1] v29 (ref)
                    --  [2] v25 (ref)
                    --  [3] v286 (ref)
                    --  [4] v285 (ref)
                    --  [5] Preview (ref)
                    --  [6] t_82 (ref)
                    --  [7] CanHoldQuickUse (ref)
                    --  [8] DragButton (ref)
                    --  [9] v287 (copy)
                    --  [10] ClickAction (copy)

                    if v29 and not v25 then
                        return
                    end

                    v286 = true

                    if v25 and (_G.CurrentInputType ~= "Mobile" or v285) then
                        Preview(t_82.Item)
                    end

                    v285 = true
                    task.delay(0.3, function() -- line: 1454
                        -- upvalues:
                        --  [1] v285 (ref)

                        v285 = false
                    end)
                    local v290 = not v25

                    if v25 then
                        task.wait(0.1)
                    elseif _G.CurrentInputType ~= "Mobile" and CanHoldQuickUse(t_82) then
                        repeat
                            task.wait()
                        until not v286 or os.clock() + 0.3 < os.clock()

                        v290 = not v286
                        v286 = false
                    else
                        v286 = false
                    end

                    if v286 then
                        DragButton(v287)

                        return
                    end

                    if v25 or _G.CurrentInputType ~= "Mobile" then
                        ClickAction(v290)
                    end
                end)
                v287.MouseButton1Up:Connect(function() -- line: 1478
                    -- upvalues:
                    --  [1] v286 (ref)

                    v286 = false
                end)
                v287.InputBegan:Connect(function(input: InputObject) -- line: 1483
                    -- upvalues:
                    --  [1] v25 (ref)
                    --  [2] t_70 (ref)
                    --  [3] PressTouch (ref)
                    --  [4] t_82 (ref)
                    --  [5] ClickAction (copy)

                    if input.UserInputType ~= Enum.UserInputType.Touch or v25 or _G.CurrentInputType ~= "Mobile" then
                        return
                    end

                    local v292 = t_70[input]

                    if not (if input.UserInputState ~= Enum.UserInputState.Begin then false else not v292 or os.clock() - v292 < 0.1) then
                        return
                    end

                    PressTouch(t_82, input, ClickAction)
                end)

                if not _G.Settings or _G.Settings.Gameplay.New_items_fill_the_hotbar then
                    if v39(arg96) then
                        for _, val_16 in pairs(t) do
                            if not GetItemInfo(val_16, true) then
                                t_82.Key = val_16
                                break
                            end
                        end
                    end

                    for index_5 = 1, v1 do
                        if t_82.Key then
                            break
                        end

                        if not GetItemInfo(index_5, true) then
                            t_82.Key = index_5
                            break
                        end
                    end
                end

                local Hotkey = arg96:GetAttribute("Hotkey")

                if Hotkey then
                    local v294 = GetItemInfo(Hotkey)

                    if v294 then
                        v294.Key = nil
                        UpdateItemButton(v294.Button)
                    end

                    t_82.Key = Hotkey
                end

                UpdateItemButton(arg96)
                UpdateHotbar()
            end

            local function RemoveItem(arg100) -- line: 1523
                -- upvalues:
                --  [1] v10 (copy)
                --  [2] GetItemInfo (copy)
                --  [3] t_16 (copy)
                --  [4] Backpack (copy)
                --  [5] v32 (ref)
                --  [6] t_14 (copy)
                --  [7] Items (copy)
                --  [8] t_102 (ref)
                --  [9] PredictEquip (copy)
                --  [10] UpdateItemButton (copy)
                --  [11] t_15 (copy)
                --  [12] GetWheelGroup (copy)
                --  [13] UpdateHotbar (copy)

                if not (if arg100:GetAttribute("Tool") ~= true then false else true) then
                    return
                end

                local v295 = arg100 and arg100.Parent == v10

                if v295 then
                    return
                end

                local v296
                v295, v296 = GetItemInfo(arg100)

                if not v295 then
                    warn("[INVENTORY]: ITEM INFO MISSING 1")

                    return
                end

                local v297 = t_16[arg100.Name]
                local v298 = Backpack:FindFirstChild(arg100.Name)

                if v297 and v298 then
                    v297.Stacks -= 1
                    v295.Item = v298

                    if v32 == arg100 and t_14.Item ~= arg100 and (not t_14.HandOff or t_14.HandOff.Tool ~= arg100) then
                        Items.Equip:FireServer(v298)
                        t_102 = { Item = v298, At = os.clock() }
                        PredictEquip(v298)
                    end

                    UpdateItemButton(arg100)

                    return
                end

                if v297 and not v298 then
                    t_16[arg100.Name] = nil
                end

                if v295.Connections then
                    for _, val_17 in pairs(v295.Connections) do
                        val_17:Disconnect()
                    end
                end

                v295.Button:Destroy()
                table.remove(t_15, v296)
                local Key_6 = v295.Key
                local v300, v301 = GetWheelGroup(arg100)

                if Key_6 and v300 and v300.Title ~= "WEAPONS" and not GetItemInfo(Key_6) then
                    local v302 = nil
                    local v303 = -1

                    for _, val_18 in ipairs(t_15) do
                        local v304, v305 = GetWheelGroup(val_18.Item)

                        if not val_18.Key and v304 == v300 then
                            local v308 = (if v305 ~= v301 then 0 else 1) + (if val_18.Item.Name ~= arg100.Name then 0 else 2)

                            if v308 > v303 then
                                v302 = val_18
                                v303 = v308
                            end
                        end
                    end

                    if v302 then
                        v302.Key = Key_6
                        UpdateItemButton(v302.Button)
                    end
                end

                UpdateHotbar()
            end

            local function UpdateEquipOutlines() -- line: 1598
                -- upvalues:
                --  [1] t_15 (copy)
                --  [2] v10 (copy)
                --  [3] TweenService (copy)
                --  [4] tweenInfo (copy)

                for _, val_19 in ipairs(t_15) do
                    local Item_10 = val_19.Item
                    local v310 = if Item_10 and Item_10.Parent == v10 then 1 else 0

                    if val_19.Button.Outline.Thickness ~= v310 then
                        TweenService:Create(val_19.Button.Outline, tweenInfo, { Thickness = v310 }):Play()
                    end
                end
            end

            local function ItemEquipped(arg101) -- line: 1607
                -- upvalues:
                --  [1] GetItemInfo (copy)
                --  [2] v32 (ref)
                --  [3] v24 (ref)
                --  [4] t_14 (copy)
                --  [5] UpdateEquipOutlines (copy)
                --  [6] UpdateNewButtonState (copy)

                if not (if arg101:GetAttribute("Tool") ~= true then false else true) then
                    return
                end

                local v311 = GetItemInfo(arg101)

                if not v311 then
                    return
                end

                if v311.Item ~= arg101 then
                    v311.Item = arg101
                end

                v32 = arg101

                if v24 then
                    t_14.HandOff = nil
                end

                UpdateEquipOutlines()
                UpdateNewButtonState(v311.Button)
            end

            local function ItemUnequipped(arg102) -- line: 1631
                -- upvalues:
                --  [1] t_14 (copy)
                --  [2] Backpack (copy)
                --  [3] RemoveItem (copy)
                --  [4] v32 (ref)
                --  [5] UpdateEquipOutlines (copy)
                --  [6] v37 (ref)
                --  [7] GetItemInfo (copy)
                --  [8] v10 (copy)

                if not (if arg102:GetAttribute("Tool") ~= true then false else true) then
                    return
                end

                local v312 = t_14.Item == arg102

                if arg102.Parent ~= Backpack then
                    RemoveItem(arg102)

                    if v32 == arg102 then
                        v32 = nil
                    end

                    UpdateEquipOutlines()

                    if v312 then
                        v37(true)
                    end

                    return
                end

                if v312 then
                    v37(false)
                end

                if not GetItemInfo(arg102) then
                    return
                end

                local loop_exited = false
                local v314

                for _, child_8 in v10:GetChildren() do
                    if if child_8:GetAttribute("Tool") ~= true then false else true then
                        v314 = child_8
                        loop_exited = true
                        break
                    end
                end

                if not loop_exited then
                    v314 = nil
                end

                v32 = v314
                UpdateEquipOutlines()
            end

            local function ToggleInventory(arg103) -- line: 1659
                -- upvalues:
                --  [1] t_13 (copy)
                --  [2] v25 (ref)
                --  [3] Inventory (copy)
                --  [4] UserInputService (copy)
                --  [5] v29 (ref)
                --  [6] v62 (ref)
                --  [7] t_41 (copy)
                --  [8] Hotbar (copy)
                --  [9] v61 (ref)
                --  [10] t_25 (copy)
                --  [11] v33 (ref)
                --  [12] t_30 (copy)
                --  [13] GetItemInfo (copy)
                --  [14] v1 (ref)
                --  [15] UpdateItemButton (copy)
                --  [16] t (copy)
                --  [17] PlaceOnDpad (copy)
                --  [18] t_15 (copy)
                --  [19] TweenService (copy)
                --  [20] tweenInfo (copy)
                --  [21] GamepadHotbar (copy)
                --  [22] udim2 (copy)
                --  [23] v63 (ref)
                --  [24] ShowQuickUseTip (copy)
                --  [25] Position (copy)
                --  [26] ReplicatedStorage (copy)
                --  [27] UpdateHotbar (copy)
                --  [28] Preview (copy)
                --  [29] Backdrop (copy)

                if arg103 then
                    local Held_2 = t_13.Held
                    t_13.Held = nil

                    if Held_2 and Held_2.Close then
                        Held_2.Close(false, true)
                    end
                end

                v25 = arg103
                Inventory.Visible = arg103
                local v315 = if UserInputService:GetLastInputType().Name:find("Gamepad") == nil then _G.CurrentInputType == "Gamepad" else true
                local v316 = arg103 and v315
                local v317 = not arg103 and v29 and v62 == t_41

                if v316 then
                    v29 = true
                    Hotbar.List.Visible = false
                    v61, v62 = t_25, t_41
                    v33 = math.random(999)
                elseif not arg103 and v315 and v29 then
                    v61, v62 = t_25, t_30
                elseif v29 then
                    v29 = false
                    Hotbar.List.Visible = true
                    v62 = t_30
                end

                v315 = 0

                for index_6 = 1, 10 do
                    local v318 = GetItemInfo(index_6)

                    if v318 then
                        v315 += 1

                        if v315 > v1 then
                            v318.Key = nil
                        end

                        UpdateItemButton(v318.Item)
                    end
                end

                for _, val_20 in pairs(t) do
                    v315 = GetItemInfo(val_20)

                    if v315 then
                        UpdateItemButton(v315.Item)
                    end
                end

                if not arg103 and v29 then
                    PlaceOnDpad()
                end

                if not arg103 then
                    for _, val_21 in pairs(t_15) do
                        local Button_1 = val_21.Button

                        if Button_1 and Button_1:FindFirstChild("IconFrame") then
                            TweenService:Create(
                                Button_1.IconFrame.Icon,
                                tweenInfo,
                                { ImageTransparency = 0 }
                            ):Play()
                            TweenService:Create(
                                Button_1.ItemName,
                                tweenInfo,
                                { TextTransparency = 1 }
                            ):Play()
                        end
                    end
                end

                if v316 then
                    TweenService:Create(GamepadHotbar, tweenInfo, { Position = udim2 }):Play()
                    v63(true)
                    ShowQuickUseTip(true)
                elseif v317 then
                    TweenService:Create(GamepadHotbar, tweenInfo, { Position = Position }):Play()
                    v63(false)
                    ShowQuickUseTip(false)
                end

                ReplicatedStorage:WaitForChild("ToggledMenu"):Fire("Inventory", arg103)
                ReplicatedStorage:WaitForChild("ToggledInventory"):Fire(arg103)
                UpdateHotbar()
                Preview()
                local v319 = arg103
                local v320 = Backdrop

                if v319 then
                    v319 = _G.CurrentInputType == "Mobile"
                end

                v320.Visible = v319
            end

            local function UpdateGear() -- line: 1745
                -- upvalues:
                --  [1] List (copy)
                --  [2] EquippedGear (copy)
                --  [3] ItemDatabase_m (copy)
                --  [4] CreateButton (copy)
                --  [5] Items (copy)
                --  [6] Preview (copy)
                --  [7] v25 (ref)
                --  [8] Shared_m (copy)
                --  [9] LocalPlayer (copy)
                --  [10] Weight (copy)
                --  [11] t_10 (copy)
                --  [12] v10 (copy)

                for _, child_9 in pairs(List:GetChildren()) do
                    if child_9:FindFirstChild("GearButton") then
                        child_9.GearButton:Destroy()
                    end
                end

                for _, child_10 in pairs(EquippedGear:GetChildren()) do
                    local Name_2 = child_10.Name
                    local Type = child_10:GetAttribute("Type")
                    local v324 = List:FindFirstChild(Type or "")

                    if v324 then
                        local v325 = ItemDatabase_m[Name_2]

                        if v325 then
                            local v326 = CreateButton(v325, Name_2)
                            v326.Name = "GearButton"
                            v326.Parent = v324
                            v326.MouseButton1Click:Connect(function() -- line: 1777
                                -- upvalues:
                                --  [1] Items (ref)
                                --  [2] Type (copy)
                                --  [3] Preview (ref)
                                --  [4] child_10 (copy)

                                Items.UnequipGear:FireServer(Type)
                                Preview(child_10)
                            end)
                            v326.MouseButton2Click:Connect(function() -- line: 1783
                                -- upvalues:
                                --  [1] v25 (ref)
                                --  [2] Preview (ref)
                                --  [3] child_10 (copy)

                                if v25 then
                                    Preview(child_10)
                                end
                            end)
                        end
                    end
                end

                local v327, v328 = Shared_m.GetWeight(LocalPlayer)
                local v329 = Weight
                local v330 = v327 >= v328 and t_10.OverLimit or t_10.Default
                v329.TextLabel.Text = v327 .. "/" .. v328
                v329.TextLabel.TextColor3 = v330
                v329.ImageLabel.ImageColor3 = v330
                v329.Shine.ImageColor3 = v330
                local clampedValue = math.clamp(v327 - v328, 0, 5)
                v10:SetAttribute("OverWeightCapacity", clampedValue)
            end

            Backpack.ChildAdded:Connect(AddItem)
            Backpack.ChildRemoved:Connect(RemoveItem)
            v10.ChildAdded:Connect(ItemEquipped)
            v10.ChildRemoved:Connect(ItemUnequipped)
            local v331 = ReplicatedStorage:FindFirstChild("Shared")

            if v331 then
                v331 = ReplicatedStorage.Shared:FindFirstChild("Nightbound")

                if v331 then
                    v331 = ReplicatedStorage.Shared.Nightbound:FindFirstChild("PlayerRoles")
                end
            end

            local v332 = v331 and require(v331)
            v331 = v332

            local _ = function(arg104) --[[ GunAmmo ]] -- line: 1811
                local v333 = arg104

                if v333 then
                    v333 = arg104:FindFirstChild("GunStatus")
                end

                if not v333 then
                    return nil
                end

                return v333:GetAttribute("Magazine") or 0, v333:GetAttribute("Ammo") or 0
            end

            local _ = function(arg105) --[[ IsOutOfAmmo ]] -- line: 1817
                local v335 = arg105

                if v335 then
                    v335 = arg105:FindFirstChild("GunStatus")
                end

                local v336, v337

                if not v335 then
                    v336 = nil
                    v337 = nil
                else
                    v336 = v335:GetAttribute("Magazine") or 0
                    v337 = v335:GetAttribute("Ammo") or 0
                end

                v335 = if v336 == nil then false else v336 <= 0 and v337 <= 0

                return v335
            end

            function v332(arg106) --[[ FindSwapTarget ]] -- line: 1822
                -- upvalues:
                --  [1] ItemDatabase_m (copy)
                --  [2] Backpack (copy)

                local v338 = ItemDatabase_m[arg106.Name]
                local v339 = v338 and v338.GunType
                local v340 = nil
                local v341 = 0
                local v342, v343

                for _, child_11 in Backpack:GetChildren() do
                    if child_11 ~= arg106 and child_11:FindFirstChild("GunStatus") then
                        v338 = child_11

                        if v338 then
                            v338 = child_11:FindFirstChild("GunStatus")
                        end

                        if not v338 then
                            v342 = nil
                            v343 = nil
                        else
                            v342 = v338:GetAttribute("Magazine") or 0
                            v343 = v338:GetAttribute("Ammo") or 0
                        end

                        if v342 and (not (v342 <= 0) or not (v343 <= 0)) then
                            v343 = ItemDatabase_m[child_11.Name]
                            local v344 = if not v339 then 0 else if not v343 then 0 else if v343.GunType ~= v339 then 0 else 2
                            local v345 = if not (v342 > 0) then 0 else 1
                            local v346 = 1 + v344 + v345

                            if v341 < v346 then
                                v340 = child_11
                                v341 = v346
                            end
                        end
                    end
                end

                return v340
            end

            local v347 = 0

            local function TryAutoSwap() -- line: 1841
                -- upvalues:
                --  [1] v32 (ref)
                --  [2] v10 (copy)
                --  [3] v347 (ref)
                --  [4] v331 (ref)
                --  [5] LocalPlayer (copy)
                --  [6] v332 (copy)
                --  [7] EquipItem (copy)

                local v348 = v32

                if
                    not _G.Settings
                    or not _G.Settings.Gameplay
                    or not _G.Settings.Gameplay.Auto_swap_when_out_of_ammo
                then
                    return
                end

                if v348 then
                    if v348.Parent == v10 then
                        local v349 = v348

                        if v349 then
                            v349 = v348:FindFirstChild("GunStatus")
                        end

                        local v350, v351

                        if not v349 then
                            v350 = nil
                            v351 = nil
                        else
                            v350 = v349:GetAttribute("Magazine") or 0
                            v351 = v349:GetAttribute("Ammo") or 0
                        end

                        if not (if v350 == nil then false else v350 <= 0 and v351 <= 0) or os.clock() - v347 < 0.3 then
                            return
                        end

                        local v353 = _G.CharacterStates or {}

                        if
                            v353.Downed
                            or v353.Stunned
                            or v10:GetAttribute("Downed")
                            or v331 and v331.IsNightbound(LocalPlayer)
                        then
                            return
                        end

                        v353 = v332(v348)

                        if v353 then
                            v347 = os.clock()
                            EquipItem(v353)
                        end

                        return
                    else
                        return
                    end
                else
                    return
                end
            end

            local t_88 = { "Began" }
            InputHandler_m.RegisterKeybind(
                nil,
                "Inventory_auto_swap",
                { "M1" },
                false,
                t_88,
                TryAutoSwap
            )
            EquippedGear.ChildAdded:Connect(UpdateGear)
            EquippedGear.ChildRemoved:Connect(UpdateGear)
            local v354

            for key_38, val_22 in pairs(
                { NBTraining_WeightCapacity = UpdateGear, NBTraining_CarrySpace = UpdateHotbar }
            ) do
                v354 = 0
                v10:GetAttributeChangedSignal(key_38):Connect(function() -- line: 1866
                    -- upvalues:
                    --  [1] v10 (copy)
                    --  [2] key_38 (copy)
                    --  [3] v354 (ref)
                    --  [4] val_22 (copy)

                    local attribute_1 = v10:GetAttribute(key_38)
                    local v356 = if typeof(attribute_1) == "Vector2" then attribute_1.Y else 0

                    if v356 ~= v354 then
                        v354 = v356
                        task.defer(val_22)
                    end
                end)
            end

            EquippedGear.AttributeChanged:Connect(function(attribute_2: string) -- line: 1876
                -- upvalues:
                --  [1] Cooldown (copy)
                --  [2] EquippedGear (copy)

                if attribute_2 == "Cooldown" then
                    Cooldown.Visible = EquippedGear:GetAttribute(attribute_2)
                end
            end)
            Hotbar.AttributeChanged:Connect(function(attribute_3: string) -- line: 1880
                -- upvalues:
                --  [1] v30 (ref)
                --  [2] Hotbar (copy)
                --  [3] UpdateHotbar (copy)

                if attribute_3 == "Hide" then
                    v30 = Hotbar:GetAttribute(attribute_3)
                    Hotbar.Visible = not v30
                    UpdateHotbar()

                    return
                end

                if attribute_3 == "TutorialExpand" then
                    UpdateHotbar()
                end
            end)
            ReplicatedStorage:WaitForChild("SI").Event:Connect(function(arg109, arg110) -- line: 1892
                -- upvalues:
                --  [1] v24 (ref)
                --  [2] t_14 (copy)
                --  [3] t_13 (copy)
                --  [4] v37 (ref)
                --  [5] Hotbar (copy)
                --  [6] Parent (copy)

                v24 = arg109

                if arg109 then
                    t_14.HandOff = nil
                end

                if not arg109 then
                    local Held_3 = t_13.Held
                    t_13.Held = nil

                    if Held_3 and Held_3.Close then
                        Held_3.Close(false, true)
                    end

                    if t_14.Item then
                        local t_89 = { Tool = t_14.Item, Previous = t_14.Previous }
                        t_14.HandOff = t_89
                    end

                    v37(false)
                end

                Hotbar.Static.LockedFrame.Visible = not arg109
                Parent.Enabled = not arg110
            end)

            function v63(arg111) --[[ ToggleGamepadHotbar ]] -- line: 1906
                -- upvalues:
                --  [1] v25 (ref)
                --  [2] v62 (ref)
                --  [3] t_41 (copy)
                --  [4] PlaceOnDpad (copy)
                --  [5] UpdateHotbar (copy)
                --  [6] t_20 (copy)

                if arg111 and (not v25 or v62 == t_41) then
                    PlaceOnDpad()
                    UpdateHotbar()
                end

                local v358 = pairs
                local v359 = arg111 and t_20.Show or t_20.Hide

                for _, val_23 in v358(v359) do
                    val_23:Play()
                end
            end

            local function ProcessDpadInput(arg112) -- line: 1922
                -- upvalues:
                --  [1] v61 (ref)
                --  [2] GetItemInfo (copy)
                --  [3] v34 (ref)
                --  [4] v35 (ref)
                --  [5] v10 (copy)

                local t_90 = {}

                for _, val_24 in ipairs(v61[arg112]) do
                    if GetItemInfo(val_24) then
                        table.insert(t_90, val_24)
                    end
                end

                if #t_90 == 0 then
                    v34 = arg112

                    return
                end

                if v34 == arg112 then
                    v35 = v35 % #t_90 + 1
                else
                    v35 = 1

                    for key_41, val_25 in ipairs(t_90) do
                        local v360 = GetItemInfo(val_25)

                        if v360 then
                            local Item_11 = v360.Item

                            if Item_11 and Item_11.Parent == v10 then
                                v35 = key_41 % #t_90 + 1
                                break
                            end
                        end
                    end
                end

                v34 = arg112

                return t_90[v35]
            end

            local function GetLoneDpadSlot(arg113) -- line: 1946
                -- upvalues:
                --  [1] v61 (ref)
                --  [2] GetItemInfo (copy)

                local v362 = nil
                local v363 = 0

                for _, val_26 in ipairs(v61[arg113]) do
                    if GetItemInfo(val_26) then
                        v362 = val_26
                        v363 += 1
                    end
                end

                return if v363 ~= 1 then nil else v362 or nil
            end

            InputHandler_m.RegisterKeybind(
                nil,
                "Inventory_toggle",
                { "Inventory" },
                false,
                { "Began" },
                function() -- line: 1956
                    -- upvalues:
                    --  [1] ToggleInventory (copy)
                    --  [2] v25 (ref)

                    ToggleInventory(not v25)
                end
            )
            InputHandler_m.RegisterKeybind(
                nil,
                "Inventory_drop_item",
                { "Drop_item" },
                false,
                { "Began" },
                function() -- line: 1957
                    -- upvalues:
                    --  [1] v32 (ref)
                    --  [2] Items (copy)

                    if v32 then
                        Items.Drop:FireServer(v32)
                    end
                end
            )
            local t_96 = { "Began", "Ended" }
            InputHandler_m.RegisterKeybind(
                nil,
                "Inventory_quick_action",
                { "Quick_purchase" },
                true,
                t_96,
                function(arg114) -- line: 1958
                    -- upvalues:
                    --  [1] v27 (ref)

                    v27 = if arg114 ~= "Began" then false else true
                end
            )

            local function PressDpad(arg115, arg116) -- line: 1964
                -- upvalues:
                --  [1] v33 (ref)
                --  [2] v29 (ref)
                --  [3] Hotbar (copy)
                --  [4] v63 (ref)
                --  [5] ProcessDpadInput (copy)
                --  [6] GetLoneDpadSlot (copy)
                --  [7] GetItemInfo (copy)
                --  [8] t_14 (copy)
                --  [9] QuickUseKind (copy)
                --  [10] TryQuickUse (copy)
                --  [11] v10 (copy)
                --  [12] EquipItem (copy)
                --  [13] UnequipItem (copy)

                local randomValue = math.random(999)
                v33 = randomValue
                v29 = true
                Hotbar.List.Visible = false
                v63(true)
                local v372 = ProcessDpadInput(arg115)
                local v373 = GetLoneDpadSlot(arg115)
                local v374

                if v373 then
                    v374 = v373 == 11 or v373 == 12

                    if not v374 then
                        v373 = nil
                    end
                end

                v374 = v373

                if v374 then
                    v374 = GetItemInfo(v373)
                end

                v372 = if not v374 then v372 else if v374.Item == t_14.Item then if not arg116 then v373 else if not TryQuickUse(
                    v374,
                    true
                ) then v373 else nil else if not QuickUseKind(v374.Item) then v372 else if not arg116 then v373 else if not TryQuickUse(
                    v374,
                    true
                ) then v373 else nil

                if v372 then
                    v374 = GetItemInfo(v372)

                    if v374 then
                        local Item_12 = v374.Item

                        if not (Item_12 and Item_12.Parent == v10) then
                            EquipItem(v374.Item)
                        else
                            UnequipItem()
                        end
                    end
                end

                task.delay(1, function() -- line: 1991
                    -- upvalues:
                    --  [1] randomValue (copy)
                    --  [2] v33 (ref)
                    --  [3] v63 (ref)

                    if randomValue == v33 then
                        v63(false)
                    end
                end)
            end

            UserInputService.InputBegan:Connect(function(input_1: InputObject) -- line: 1999
                -- upvalues:
                --  [1] v25 (ref)
                --  [2] InputHandler_m (copy)
                --  [3] UserInputService (copy)
                --  [4] v61 (ref)
                --  [5] v62 (ref)
                --  [6] t_35 (copy)
                --  [7] t_38 (copy)
                --  [8] v33 (ref)
                --  [9] v29 (ref)
                --  [10] Hotbar (copy)
                --  [11] v63 (ref)

                if
                    input_1.KeyCode ~= Enum.KeyCode.ButtonB
                    or v25
                    or InputHandler_m.ClaimedKeys[Enum.KeyCode.ButtonB]
                then
                    return
                end

                local UserInputType = input_1.UserInputType
                task.wait(0.25)

                if
                    not UserInputService:IsGamepadButtonDown(UserInputType, Enum.KeyCode.ButtonB)
                    or v25
                    or InputHandler_m.ClaimedKeys[Enum.KeyCode.ButtonB]
                    or UserInputService:IsGamepadButtonDown(UserInputType, Enum.KeyCode.ButtonL2)
                    or UserInputService:IsGamepadButtonDown(UserInputType, Enum.KeyCode.ButtonL3)
                then
                    return
                end

                v61, v62 = t_35, t_38
                v33 = math.random(999)
                v29 = true
                Hotbar.List.Visible = false
                v63(true)
            end)
            UserInputService.InputBegan:Connect(function(input_2: InputObject) -- line: 2014
                -- upvalues:
                --  [1] v61 (ref)
                --  [2] t_35 (copy)
                --  [3] v62 (ref)
                --  [4] t_25 (copy)
                --  [5] t_30 (copy)
                --  [6] v63 (ref)

                if input_2.KeyCode ~= Enum.KeyCode.ButtonL3 or v61 ~= t_35 then
                    return
                end

                v61, v62 = t_25, t_30
                v63(false)
            end)
            UserInputService.InputEnded:Connect(function(input_3: InputObject) -- line: 2019
                -- upvalues:
                --  [1] v61 (ref)
                --  [2] t_35 (copy)
                --  [3] v62 (ref)
                --  [4] t_25 (copy)
                --  [5] t_30 (copy)
                --  [6] v34 (ref)
                --  [7] v63 (ref)

                if input_3.KeyCode ~= Enum.KeyCode.ButtonB or v61 ~= t_35 then
                    return
                end

                v61, v62 = t_25, t_30
                v34 = nil
                v63(false)
            end)
            UserInputService.InputBegan:Connect(function(
                input_4: InputObject,
                gameProcessedEvent: boolean
            ) -- line: 2027
                -- upvalues:
                --  [1] v28 (ref)
                --  [2] v25 (ref)
                --  [3] v61 (ref)
                --  [4] GetSlotFromKey (copy)
                --  [5] t_13 (copy)
                --  [6] t_25 (copy)
                --  [7] t_66 (copy)
                --  [8] v24 (ref)
                --  [9] t_14 (copy)
                --  [10] PlayerGui (copy)
                --  [11] OpenTypeWheel (copy)
                --  [12] GetLoneDpadSlot (copy)
                --  [13] CanHoldQuickUse (copy)
                --  [14] GetItemInfo (copy)
                --  [15] PressDpad (copy)
                --  [16] UserInputService (copy)
                --  [17] TryQuickUse (copy)
                --  [18] v10 (copy)
                --  [19] EquipItem (copy)
                --  [20] UnequipItem (copy)
                --  [21] EquipLastPick (copy)
                --  [22] OpenSlotWheel (copy)
                --  [23] GetWheelGroup (copy)

                if input_4.KeyCode == Enum.KeyCode.ButtonA then
                    v28 = true
                end

                if gameProcessedEvent then
                    return
                end

                local v376 = not v25

                if v376 then
                    v376 = v61[input_4.KeyCode]
                end

                local v377 = GetSlotFromKey(input_4.KeyCode)

                if not v376 and not v377 then
                    return
                end

                local v378 = t_13.Held
                t_13.Held = nil

                if v378 and v378.Close then
                    v378.Close(false, true)
                end

                if v376 then
                    v378 = if v61 == t_25 then t_66[input_4.KeyCode] else false
                    t_13.TapSlot = nil
                    local v379 = nil
                    local v380 = nil

                    if v378 then
                        local CharacterStates_3 = _G.CharacterStates
                        local v381 = v24

                        if v381 then
                            v381 = not v25

                            if v381 then
                                v381 = not (CharacterStates_3 and CharacterStates_3.ForceEquip)

                                if v381 then
                                    v381 = not t_14.Lock

                                    if v381 then
                                        v381 = if typeof(_G.OpenRadialMenu) == "function" then if PlayerGui:FindFirstChild(
                                            "Store"
                                        ) == nil then false else true else false
                                    end
                                end
                            end
                        end

                        if v381 then
                            local v383
                            v381, v383 = OpenTypeWheel(v378)
                            v379 = v381
                            v380 = v383
                        end
                    end

                    v378 = not v379

                    if v378 then
                        v378 = GetLoneDpadSlot(input_4.KeyCode)
                    end

                    if v378 then
                        if not (v378 == 11 or v378 == 12) then
                            v378 = nil
                        end
                    end

                    if v379 then
                        local t_97 = {
                            Key = input_4.KeyCode,
                            Slot = nil,
                            Close = v379,
                            IsOpen = v380,
                            Dpad = true
                        }
                        t_13.Held = t_97

                        return
                    end

                    if v378 and CanHoldQuickUse(GetItemInfo(v378)) then
                        local t_98 = { Key = nil, Slot = nil, Dpad = true }
                        t_98.Key, t_98.Slot = input_4.KeyCode, v378

                        local function v386() -- line: 2053
                            -- upvalues:
                            --  [1] PressDpad (ref)
                            --  [2] input_4 (copy)

                            PressDpad(input_4.KeyCode)
                        end

                        t_98.Quick = true
                        t_13.Held = t_98
                        task.delay(0.3, function() -- line: 1067
                            -- upvalues:
                            --  [1] t_13 (ref)
                            --  [2] t_98 (copy)
                            --  [3] v386 (copy)

                            if t_13.Held ~= t_98 then
                                return
                            end

                            t_13.Held = nil
                            v386()
                        end)

                        return
                    end

                    PressDpad(input_4.KeyCode, true)

                    return
                else
                    if
                        UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt)
                        or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
                    then
                        t_13.TapSlot = nil

                        if not TryQuickUse(GetItemInfo(v377)) then
                            v376 = GetItemInfo(v377)

                            if not v376 then
                                return
                            end

                            local Item_13 = v376.Item

                            if not (Item_13 and Item_13.Parent == v10) then
                                EquipItem(v376.Item)

                                return
                            end

                            UnequipItem()
                        end

                        return
                    end

                    local v389 = if t_13.TapSlot ~= v377 then false else os.clock() - t_13.TapAt <= 0.3
                    t_13.TapSlot = nil
                    local CharacterStates_4 = _G.CharacterStates
                    local v390 = v24

                    if v390 then
                        v390 = not v25

                        if v390 then
                            v390 = not (CharacterStates_4 and CharacterStates_4.ForceEquip)

                            if v390 then
                                v390 = not t_14.Lock

                                if v390 then
                                    v390 = if typeof(_G.OpenRadialMenu) == "function" then if PlayerGui:FindFirstChild(
                                        "Store"
                                    ) == nil then false else true else false
                                end
                            end
                        end
                    end

                    local v392, v393

                    if not v390 then
                        v392 = nil
                        v393 = nil
                    elseif v389 and EquipLastPick(v377) then
                        v392 = true
                        v393 = nil
                    else
                        local v395, v396 = OpenSlotWheel(v377)
                        v392 = v395
                        v393 = v396
                    end

                    if v392 == true then
                        local t_99 = { Key = input_4.KeyCode }
                        t_13.Held = t_99

                        return
                    end

                    if v392 then
                        local t_100 = {
                            Key = input_4.KeyCode,
                            Slot = v377,
                            Close = v392,
                            IsOpen = v393
                        }
                        t_13.Held = t_100
                        local v397 = GetItemInfo(v377)
                        local v398 = v397

                        if v398 then
                            v398 = GetWheelGroup(v397.Item)
                        end

                        if v398 and v398.Title == "WEAPONS" then
                            local Item_14 = v397.Item

                            if not (Item_14 and Item_14.Parent == v10) then
                                t_13.Held.Pressed = true
                                local v400 = GetItemInfo(v377)

                                if v400 then
                                    local Item_15 = v400.Item

                                    if not (Item_15 and Item_15.Parent == v10) then
                                        EquipItem(v400.Item)
                                    else
                                        UnequipItem()
                                    end
                                end

                                t_13.TapSlot = v377
                                t_13.TapAt = os.clock()

                                return
                            end
                        end
                    else
                        if CanHoldQuickUse(GetItemInfo(v377)) then
                            local t_101 = { Key = nil, Slot = nil }
                            t_101.Key, t_101.Slot = input_4.KeyCode, v377

                            local function v406() -- line: 2082
                                -- upvalues:
                                --  [1] v377 (copy)
                                --  [2] GetItemInfo (ref)
                                --  [3] v10 (ref)
                                --  [4] EquipItem (ref)
                                --  [5] UnequipItem (ref)

                                local v404 = GetItemInfo(v377)

                                if not v404 then
                                    return
                                end

                                local Item_16 = v404.Item

                                if not (Item_16 and Item_16.Parent == v10) then
                                    EquipItem(v404.Item)

                                    return
                                end

                                UnequipItem()
                            end

                            t_101.Quick = true
                            t_13.Held = t_101
                            task.delay(0.3, function() -- line: 1067
                                -- upvalues:
                                --  [1] t_13 (ref)
                                --  [2] t_101 (copy)
                                --  [3] v406 (copy)

                                if t_13.Held ~= t_101 then
                                    return
                                end

                                t_13.Held = nil
                                v406()
                            end)

                            return
                        end

                        if not TryQuickUse(GetItemInfo(v377)) then
                            local v408 = GetItemInfo(v377)

                            if not v408 then
                                return
                            end

                            local Item_17 = v408.Item

                            if not (Item_17 and Item_17.Parent == v10) then
                                EquipItem(v408.Item)

                                return
                            end

                            UnequipItem()
                        end
                    end

                    return
                end
            end)
            UserInputService.InputEnded:Connect(function(arg122, _) -- line: 2088
                -- upvalues:
                --  [1] v28 (ref)
                --  [2] t_13 (copy)
                --  [3] PressDpad (copy)
                --  [4] TryQuickUse (copy)
                --  [5] GetItemInfo (copy)
                --  [6] v10 (copy)
                --  [7] EquipItem (copy)
                --  [8] UnequipItem (copy)

                if arg122.KeyCode == Enum.KeyCode.ButtonA then
                    v28 = false
                end

                local Held_4 = t_13.Held

                if not Held_4 or Held_4.Key ~= arg122.KeyCode then
                    return
                end

                t_13.Held = nil

                if Held_4.Quick then
                    if Held_4.Dpad then
                        PressDpad(arg122.KeyCode, true)

                        return
                    end

                    if not TryQuickUse(GetItemInfo(Held_4.Slot)) then
                        local v411 = GetItemInfo(Held_4.Slot)

                        if not v411 then
                            return
                        end

                        local Item_18 = v411.Item

                        if not (Item_18 and Item_18.Parent == v10) then
                            EquipItem(v411.Item)

                            return
                        end

                        UnequipItem()
                    end

                    return
                else
                    if not Held_4.Close or not Held_4.IsOpen() or not Held_4.Close(true, true) then
                        return
                    end

                    if Held_4.Dpad then
                        PressDpad(arg122.KeyCode, true)

                        return
                    end

                    if not Held_4.Pressed then
                        local Slot = Held_4.Slot

                        if TryQuickUse(GetItemInfo(Slot), nil) then
                            return
                        end

                        local v414 = GetItemInfo(Slot)

                        if v414 then
                            local Item_19 = v414.Item

                            if not (Item_19 and Item_19.Parent == v10) then
                                EquipItem(v414.Item)
                            else
                                UnequipItem()
                            end
                        end

                        t_13.TapSlot = Slot
                        t_13.TapAt = os.clock()
                    end

                    return
                end
            end)
            UserInputService.WindowFocusReleased:Connect(CancelWheel)
            StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
            MobilePreview:WaitForChild("Cancel").MouseButton1Click:Connect(function() -- line: 2122
                -- upvalues:
                --  [1] Preview (copy)

                Preview()
            end)
            local v418 = #t

            for index_7 = 1, v418 + 10 do
                local v420 = script.Frames.ItemButton:Clone()
                v420.Keybind.Text = SlotKeyLabel(index_7)
                v420.LayoutOrder = index_7 * 10
                v420.Visible = false
                local v422
                v420.Parent, v422, t_96 = Hotbar.List, IsQuickSlot, index_7

                if v422(t_96) then
                    v420.Keybind.TextColor3 = color
                    v420:SetAttribute("QuickUseSlot", true)
                end

                t_17[index_7] = v420
            end

            QuickUseSeparator_Frame = Instance.new("Frame")
            QuickUseSeparator_Frame.Name = "QuickUseSeparator"
            QuickUseSeparator_Frame.BackgroundTransparency = 1
            QuickUseSeparator_Frame.Size = UDim2.new(0, 1, 0, 60)
            QuickUseSeparator_Frame.LayoutOrder = 105
            QuickUseSeparator_Frame.Visible = false
            local Frame_1 = Instance.new("Frame")
            Frame_1.Name = "Bar"
            Frame_1.BorderSizePixel = 0
            Frame_1.BackgroundColor3 = color
            Frame_1.BackgroundTransparency = 0
            Frame_1.AnchorPoint = Vector2.new(0.5, 0.5)
            Frame_1.Position = UDim2.fromScale(0.5, 0.5)
            Frame_1.Size = UDim2.new(1, 0, 0.9, 0)
            Frame_1.Parent = QuickUseSeparator_Frame

            for _, child_12 in Frame_1:GetChildren() do
                if child_12:IsA("UICorner") then
                    child_12:Destroy()
                end
            end

            local UIGradient = Instance.new("UIGradient")
            UIGradient.Rotation = 90
            local New_3 = NumberSequence.new
            local t_103 = {
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.35),
                NumberSequenceKeypoint.new(1, 1)
            }
            UIGradient.Transparency = New_3(t_103)
            UIGradient.Parent = Frame_1
            QuickUseSeparator_Frame.Parent = Hotbar.List

            for _, child_13 in pairs(Backpack:GetChildren()) do
                AddItem(child_13)
            end

            ReplicatedStorage:WaitForChild("UpdatedSettings").Event:Connect(function() -- line: 2176
                -- upvalues:
                --  [1] t_15 (copy)
                --  [2] UpdateItemButton (copy)
                --  [3] UpdateHotbar (copy)

                for _, val_27 in ipairs(t_15) do
                    UpdateItemButton(val_27.Button)
                end

                UpdateHotbar()
            end)
            UpdateGear()
            LocalPlayer.CharacterRemoving:Connect(CancelWheel)
            v10:WaitForChild("Humanoid").Died:Connect(CancelWheel)
        end
    end
end
