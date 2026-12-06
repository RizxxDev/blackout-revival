local t = {
    "Event",
    "Contraband",
    "Gear",
    "Gun",
    "Melee",
    "Red",
    "Blue",
    "Orange",
    "Purple",
    "Green",
    "Bounty",
    "Gold",
    "Crimson",
    "Azure"
}
local t_1 = {
    PickUp = { "rbxassetid://9179175899", "rbxassetid://9179156274" },
    Idle = "rbxassetid://9178835411"
}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game.ReplicatedStorage
local Players = game.Players
local LocalPlayer = Players.LocalPlayer
local v1 = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Animator = v1:WaitForChild("Humanoid"):WaitForChild("Animator")
local v2 = LocalPlayer:WaitForChild(Players:GetAttribute("PLAYER_STORAGE"))
local Events = ReplicatedStorage:WaitForChild("Events")
local Mods = ReplicatedStorage:WaitForChild("Mods")
local Frames = script:WaitForChild("Frames")
local Sounds = script:WaitForChild("Sounds")
local TypeDatabase_m = require(Mods:WaitForChild("TypeDatabase"))
local ItemDatabase_m = require(Mods:WaitForChild("ItemDatabase"))
local FormatNumber_m = require(Mods:WaitForChild("FormatNumber"))
local Shared_m = require(Mods.ItemDatabase:WaitForChild("Shared"))
local Preview_m = require(Mods.ItemDatabase:WaitForChild("Preview"))
local Parent = script.Parent
local Items = Parent:WaitForChild("Items")
local Currency = Parent:WaitForChild("Currency")
local PreviewContainer = Parent:WaitForChild("PreviewContainer")
local TopBar = Items:WaitForChild("TopBar")
local Cash = Currency:WaitForChild("Cash")
local Valuables = Currency:WaitForChild("Valuables")
local v8 = 1
local v9 = false
local v10 = false
local v11 = false
local v12 = nil
local t_3 = {}
local t_4 = {}
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
local tweenInfo_1 = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo_2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

for key, val in pairs(t_1) do
    if typeof(val) == "table" then
        local t_5 = {}

        for _, val_1 in pairs(val) do
            local Animation = Instance.new("Animation")
            Animation.AnimationId = val_1
            table.insert(t_5, Animator:LoadAnimation(Animation))
        end

        t_1[key] = t_5
    else
        local Animation_1 = Instance.new("Animation")
        Animation_1.AnimationId = val
        t_1[key] = Animator:LoadAnimation(Animation_1)
    end
end

local function ClearItems() -- line: 100
    -- upvalues:
    --  [1] t_4 (ref)
    --  [2] t_3 (ref)
    --  [3] Items (copy)

    for _, val_2 in pairs(t_4) do
        val_2:Disconnect()
    end

    t_3 = {}
    t_4 = {}

    for _, child in pairs(Items.List:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
end

local function PlayPickUpAnimation(arg1) -- line: 117
    -- upvalues:
    --  [1] v8 (ref)
    --  [2] t_1 (copy)
    --  [3] TweenService (copy)
    --  [4] tweenInfo (copy)

    v8 += 1

    if not t_1.PickUp[v8] then
        v8 = 1
    end

    t_1.PickUp[v8]:Play(0.25)
    local t_6 = { Offset = Vector2.new(0, 0) }
    TweenService:Create(arg1.Bar, tweenInfo, t_6):Play()
    task.wait(0.51)

    if arg1:FindFirstChild("Bar") then
        arg1.Bar.Offset = Vector2.new(-1, 0)
    end
end

local function DisplayPreview(arg2) -- line: 137
    -- upvalues:
    --  [1] v9 (ref)
    --  [2] PreviewContainer (copy)
    --  [3] Preview_m (copy)
    --  [4] LocalPlayer (copy)
    --  [5] v2 (copy)
    --  [6] TweenService (copy)

    local randomValue = math.random(0, 9999)
    v9 = randomValue
    task.wait(0.25)

    if v9 == randomValue then
        for _, val_3 in pairs(PreviewContainer.Canvas:GetChildren()) do
            val_3:Destroy()
        end

        local v17, _ = Preview_m.GetItemPreview(
            LocalPlayer,
            v2,
            arg2,
            true,
            nil
        )

        if v17 then
            v17.Parent = PreviewContainer.Canvas
        end

        TweenService:Create(
            PreviewContainer.NoSelection,
            TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
            { BackgroundTransparency = 1 }
        ):Play()
        TweenService:Create(
            PreviewContainer,
            TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = UDim2.new(0.192, 0, 0.517, 0), Visible = true }
        ):Play()
    end
end

local function HidePreview() -- line: 155
    -- upvalues:
    --  [1] v9 (ref)
    --  [2] TweenService (copy)
    --  [3] PreviewContainer (copy)

    v9 = false
    TweenService:Create(
        PreviewContainer.NoSelection,
        TweenInfo.new(0.025, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
        { BackgroundTransparency = 0 }
    ):Play()
    TweenService:Create(
        PreviewContainer,
        TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.new(0, 0, 0.517, 0), Visible = false }
    ):Play()
end

local function DisplayItems(arg3, arg4) -- line: 164
    -- upvalues:
    --  [1] ClearItems (copy)
    --  [2] ItemDatabase_m (copy)
    --  [3] Shared_m (copy)
    --  [4] TypeDatabase_m (copy)
    --  [5] t_3 (ref)
    --  [6] Frames (copy)
    --  [7] HidePreview (copy)
    --  [8] TweenService (copy)
    --  [9] tweenInfo_1 (copy)
    --  [10] t_4 (ref)
    --  [11] t (copy)
    --  [12] v9 (ref)
    --  [13] Sounds (copy)
    --  [14] tweenInfo_2 (copy)
    --  [15] DisplayPreview (copy)
    --  [16] Events (copy)
    --  [17] ReplicatedStorage (copy)
    --  [18] v11 (ref)
    --  [19] PlayPickUpAnimation (copy)
    --  [20] v12 (ref)
    --  [21] UserInputService (copy)
    --  [22] Items (copy)

    ClearItems()
    table.sort(arg3, function(arg5, arg6) -- line: 168
        return (arg5:GetAttribute("LayoutOrder") or 0) < (arg6:GetAttribute("LayoutOrder") or 0) and true
    end)

    for _, val_4 in pairs(arg3) do
        local v27 = false
        local v28 = ItemDatabase_m[val_4.Name]
        local v29 = Shared_m.GetItemInfo(val_4)
        local v31 = TypeDatabase_m
        local v32 = v31[v28 and v28.Type] or TypeDatabase_m.Default
        v31 = t_3[val_4.Name] and t_3[val_4.Name].Btn or Frames.ItemButton:Clone()
        v31.Name = val_4.Name
        v31.TitleText.Text = val_4.Name:upper()
        v31.OnlyTitleText.Text = val_4.Name:upper()
        local ImageLabel = v31.IconFrame.ImageLabel
        local v33 = v28 and v28.Icon or ItemDatabase_m.Default.Icon
        ImageLabel.Image = v33
        local Modified = v31.IconFrame.Modified
        v33 = if not Shared_m.CheckForAttachments(val_4) then false else true
        Modified.Visible = v33

        if t_3[val_4.Name] then
            v31.IconFrame.StackText.Text = "x" .. t_3[val_4.Name].Stacks
        end

        local Parent_1 = val_4:GetPropertyChangedSignal("Parent"):Connect(function() -- line: 190
            -- upvalues:
            --  [1] val_4 (copy)
            --  [2] t_3 (ref)
            --  [3] v31 (copy)
            --  [4] v27 (ref)
            --  [5] HidePreview (ref)
            --  [6] TweenService (ref)
            --  [7] tweenInfo_1 (ref)

            if not val_4 or not val_4.Parent then
                if t_3[val_4.Name] then
                    local v34 = t_3[val_4.Name]
                    v34.Stacks -= 1
                    v31.IconFrame.StackText.Text = "x" .. t_3[val_4.Name].Stacks

                    if t_3[val_4.Name].Stacks <= 0 then
                        t_3[val_4.Name] = nil
                    else
                        return
                    end
                end

                v27 = true
                HidePreview()
                TweenService:Create(
                    v31,
                    tweenInfo_1,
                    { Size = UDim2.new(0.95, 0, 0, 0), Visible = false }
                ):Play()
                task.wait(0.1)
                v31:Destroy()
            end
        end)
        table.insert(t_4, Parent_1)

        if t_3[val_4.Name] then
            local v39 = t_3[val_4.Name]
            v39.Stacks += 1
            v31.IconFrame.StackText.Text = "x" .. t_3[val_4.Name].Stacks
        else
            if v28.Stackable then
                t_3[val_4.Name] = { Btn = v31, Stacks = 1 }
            end

            if v32 then
                v31.LayoutOrder = v32.Order * 100

                if table.find(t, v28.Type) then
                    v31.BackgroundColor3 = v32.Color
                    v31.Shine.ImageColor3 = v32.Color
                    v31.Ping.BackgroundColor3 = v32.Color
                    v31.Ping.Shine.ImageColor3 = v32.Color
                end
            end

            if v29 then
                v31.InfoText.Text = v29
            else
                v31.TitleText.Visible = false
                v31.OnlyTitleText.Visible = true
                v31.InfoText.Visible = false
            end

            v31.MouseMoved:Connect(function() -- line: 253
                -- upvalues:
                --  [1] v9 (ref)
                --  [2] Sounds (ref)
                --  [3] TweenService (ref)
                --  [4] v31 (copy)
                --  [5] tweenInfo_2 (ref)
                --  [6] DisplayPreview (ref)
                --  [7] val_4 (copy)

                if not v9 then
                    Sounds.Hover:Play()
                    local t_11 = { Position = UDim2.new(0.98, 0, 0.5, 0), Visible = true }
                    TweenService:Create(v31.Ping, tweenInfo_2, t_11):Play()
                    DisplayPreview(val_4)
                end
            end)
            v31.MouseLeave:Connect(function() -- line: 262
                -- upvalues:
                --  [1] v9 (ref)
                --  [2] TweenService (ref)
                --  [3] v31 (copy)
                --  [4] tweenInfo_2 (ref)
                --  [5] HidePreview (ref)

                if v9 then
                    if _G.CurrentInputType ~= "Mobile" then
                        local t_12 = { Position = UDim2.new(1.25, 0, 0.5, 0), Visible = false }
                        TweenService:Create(v31.Ping, tweenInfo_2, t_12):Play()
                    end

                    HidePreview()
                end
            end)

            if _G.CurrentInputType ~= "Mobile" then
                v31.Ping.Position = UDim2.new(1.25, 0, 0.5, 0)
                v31.Ping.Visible = false
            end

            v31:WaitForChild("Ping").MouseButton1Click:Connect(function() -- line: 278
                -- upvalues:
                --  [1] Sounds (ref)
                --  [2] Events (ref)
                --  [3] val_4 (copy)
                --  [4] ReplicatedStorage (ref)

                Sounds.Click:Play()
                Events.Party.Ping:FireServer(val_4)
                local BasePart_1 = val_4:FindFirstAncestorWhichIsA("BasePart")
                ReplicatedStorage.Ping:Fire(BasePart_1, { Item = val_4.Name, IgnoreParty = true })
            end)
            v31.MouseButton1Click:Connect(function() -- line: 293
                -- upvalues:
                --  [1] Sounds (ref)
                --  [2] v11 (ref)
                --  [3] v27 (ref)
                --  [4] PlayPickUpAnimation (ref)
                --  [5] v31 (copy)
                --  [6] t_3 (ref)
                --  [7] val_4 (copy)
                --  [8] Events (ref)
                --  [9] v12 (ref)
                --  [10] arg4 (copy)
                --  [11] UserInputService (ref)

                Sounds.Click:Play()

                if not v11 and not v27 then
                    v11 = true
                    PlayPickUpAnimation(v31)

                    if t_3[val_4.Name] then
                        Events.Loot.LootObject:FireServer(
                            v12,
                            arg4:FindFirstChild(val_4.Name),
                            not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
                        )
                    else
                        Events.Loot.LootObject:FireServer(v12, val_4)
                    end

                    v11 = false
                end
            end)
            v31.Parent = Items.List
        end
    end
end

local _ = function(arg7) --[[ ToggleUI ]] -- line: 318
    -- upvalues:
    --  [1] v12 (ref)
    --  [2] ReplicatedStorage (copy)
    --  [3] v10 (ref)
    --  [4] DisplayItems (copy)
    --  [5] Parent (copy)
    --  [6] v1 (copy)
    --  [7] ClearItems (copy)
    --  [8] HidePreview (copy)

    if not v12 then
        return
    end

    ReplicatedStorage:WaitForChild("ToggledMenu"):Fire("Loot", arg7)

    if arg7 and not v10 then
        DisplayItems(v12:GetChildren(), v12)
        Parent.Visible = true
        v10 = true
        v1:SetAttribute("DP", true)
        v1:SetAttribute("NL", true)

        return
    end

    if not arg7 and v10 then
        ClearItems()
        HidePreview()
        Parent.Visible = false
        v10 = false
        v1:SetAttribute("DP", false)
        v1:SetAttribute("NL", false)
    end
end

Events:WaitForChild("Loot"):WaitForChild("LootObject").OnClientEvent:Connect(function(arg8, _) -- line: 347
    -- upvalues:
    --  [1] v12 (ref)
    --  [2] Parent (copy)
    --  [3] ReplicatedStorage (copy)
    --  [4] v10 (ref)
    --  [5] DisplayItems (copy)
    --  [6] v1 (copy)
    --  [7] t_1 (copy)
    --  [8] ClearItems (copy)
    --  [9] HidePreview (copy)
    --  [10] Cash (copy)
    --  [11] Valuables (copy)
    --  [12] FormatNumber_m (copy)
    --  [13] Currency (copy)
    --  [14] Items (copy)
    --  [15] ItemDatabase_m (copy)
    --  [16] Shared_m (copy)
    --  [17] LocalPlayer (copy)
    --  [18] v2 (copy)
    --  [19] Events (copy)

    v12 = arg8
    local Parent_2 = v12.Parent
    Parent.Items.List.CanvasPosition = Vector2.new()
    Parent.Items.TopBar.TabName.Text = v12:GetAttribute("LootName"):upper()

    if v12 then
        ReplicatedStorage:WaitForChild("ToggledMenu"):Fire("Loot", true)

        if not v10 then
            DisplayItems(v12:GetChildren(), v12)
            Parent.Visible = true
            v10 = true
            v1:SetAttribute("DP", true)
            v1:SetAttribute("NL", true)
        end
    end

    t_1.Idle:Play(0.5)

    while true do
        if not v10 then
            break
        end

        if
            not Parent_2
            or not Parent_2.Parent
            or not v12
            or not v12.Parent
            or (v1.Torso.Position - Parent_2.Position).Magnitude > 10
        then
            if not v12 then
                break
            end

            ReplicatedStorage:WaitForChild("ToggledMenu"):Fire("Loot", false)

            if not v10 then
                break
            end

            ClearItems()
            HidePreview()
            Parent.Visible = false
            v10 = false
            v1:SetAttribute("DP", false)
            v1:SetAttribute("NL", false)
            break
        end

        local Cash_1 = v12:GetAttribute("Cash")
        local Valuables_1 = v12:GetAttribute("Valuables")
        local v49 = Cash_1 > 0 and Color3.fromRGB(101, 255, 84) or Color3.fromRGB(75, 75, 75)
        Cash.Take.BackgroundColor3 = v49
        Cash.Take.Shine.ImageColor3 = v49
        v49 = Valuables_1 > 0 and Color3.fromRGB(255, 226, 62) or Color3.fromRGB(75, 75, 75)
        Valuables.Take.BackgroundColor3 = v49
        Valuables.Take.Shine.ImageColor3 = v49
        Cash.Value.Text = "$" .. FormatNumber_m.Separate(Cash_1)
        Valuables.Value.Text = "$" .. FormatNumber_m.Separate(Valuables_1)
        v49 = if not (Cash_1 > 0) then Valuables_1 > 0 and true else true

        if Currency.Visible ~= v49 then
            Currency.Visible = v49
            local Tip = Parent.Tip
            local v50 = v49 and UDim2.new(0.665, 0, 0.895, 0) or UDim2.new(0.665, 0, 0.745, 0)
            Tip.Position = v50
        end

        for _, val_5 in pairs(Items.List:GetChildren()) do
            if val_5:IsA("TextButton") then
                v49 = ItemDatabase_m[val_5.Name]
                local LockedFrame = val_5.LockedFrame
                local v52 = v49 and not Shared_m.CheckRequirements(
                    LocalPlayer,
                    v2,
                    v49.Requirements,
                    val_5.Name
                )
                LockedFrame.Visible = v52
            end
        end

        task.wait(0.1)
    end

    Events.Loot.LootObject:FireServer("Cancel", Parent_2)

    for _, val_6 in pairs(t_1.PickUp) do
        val_6:Stop(0.25)
    end

    t_1.Idle:Stop(0.5)
end)
Cash:WaitForChild("Take").MouseButton1Click:Connect(function() -- line: 423
    -- upvalues:
    --  [1] Sounds (copy)
    --  [2] v11 (ref)
    --  [3] v12 (ref)
    --  [4] PlayPickUpAnimation (copy)
    --  [5] Cash (copy)
    --  [6] Events (copy)

    Sounds.Click:Play()

    if v11 then
        return
    end

    if v12 and v12:GetAttribute("Cash") > 0 then
        v11 = true
        PlayPickUpAnimation(Cash.Take)
        Events.Loot.LootObject:FireServer(v12, "Cash")
        v11 = false
    end
end)
Cash.Take.MouseEnter:Connect(function() -- line: 438
    -- upvalues:
    --  [1] Sounds (copy)

    Sounds.Hover:Play()
end)
Valuables:WaitForChild("Take").MouseButton1Click:Connect(function() -- line: 440
    -- upvalues:
    --  [1] Sounds (copy)
    --  [2] v11 (ref)
    --  [3] v12 (ref)
    --  [4] PlayPickUpAnimation (copy)
    --  [5] Valuables (copy)
    --  [6] Events (copy)

    Sounds.Click:Play()

    if v11 then
        return
    end

    if v12 and v12:GetAttribute("Valuables") > 0 then
        v11 = true
        PlayPickUpAnimation(Valuables.Take)
        Events.Loot.LootObject:FireServer(v12, "Valuables")
        v11 = false
    end
end)
Valuables.Take.MouseEnter:Connect(function() -- line: 455
    -- upvalues:
    --  [1] Sounds (copy)

    Sounds.Hover:Play()
end)
TopBar:WaitForChild("Close").MouseButton1Click:Connect(function() -- line: 460
    -- upvalues:
    --  [1] Sounds (copy)
    --  [2] v12 (ref)
    --  [3] ReplicatedStorage (copy)
    --  [4] v10 (ref)
    --  [5] ClearItems (copy)
    --  [6] HidePreview (copy)
    --  [7] Parent (copy)
    --  [8] v1 (copy)

    Sounds.Click:Play()

    if not v12 then
        return
    end

    ReplicatedStorage:WaitForChild("ToggledMenu"):Fire("Loot", false)

    if v10 then
        ClearItems()
        HidePreview()
        Parent.Visible = false
        v10 = false
        v1:SetAttribute("DP", false)
        v1:SetAttribute("NL", false)
    end
end)
ReplicatedStorage:WaitForChild("DA").Event:Connect(function() -- line: 468
    -- upvalues:
    --  [1] v10 (ref)
    --  [2] v12 (ref)
    --  [3] ReplicatedStorage (copy)
    --  [4] ClearItems (copy)
    --  [5] HidePreview (copy)
    --  [6] Parent (copy)
    --  [7] v1 (copy)

    if v10 then
        if not v12 then
            return
        end

        ReplicatedStorage:WaitForChild("ToggledMenu"):Fire("Loot", false)

        if v10 then
            ClearItems()
            HidePreview()
            Parent.Visible = false
            v10 = false
            v1:SetAttribute("DP", false)
            v1:SetAttribute("NL", false)
        end
    end
end)
