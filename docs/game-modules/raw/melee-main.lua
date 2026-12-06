local t = { WeaponStats = {}, HitObjects = {} }
local _ = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
game:GetService("Debris")
local Players = game:GetService("Players")
game:GetService("Lighting")
local MeleeStorage = ReplicatedStorage:WaitForChild("MeleeStorage")
local Events = MeleeStorage:WaitForChild("Events")
local Mods = MeleeStorage:WaitForChild("Mods")
local _ = workspace.CurrentCamera
local Hitbox_m = require(Mods:WaitForChild("Hitbox"))
local Overrides_m = require(Mods:WaitForChild("Overrides"))
local Shared_m = require(
    ReplicatedStorage:WaitForChild("Mods"):WaitForChild("StatusEffectDatabase"):WaitForChild(
        "Shared"
    )
)
local LocalPlayer = Players.LocalPlayer
LocalPlayer:GetMouse()
local Item = ReplicatedStorage:WaitForChild("HudStatus"):WaitForChild("Item")
Item:WaitForChild("LeftAltText")
local RightAltText = Item:WaitForChild("RightAltText")
local RightText = Item:WaitForChild("RightText")
local CenterText = Item:WaitForChild("CenterText")
local LeftText = Item:WaitForChild("LeftText")
TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local raycastParams = RaycastParams.new()
raycastParams.CollisionGroup = "RayCasts"
raycastParams.IgnoreWater = true
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local function OnHit(arg1, _, arg3) -- line: 68
    -- upvalues:
    --  [1] t (copy)
    --  [2] Events (copy)
    --  [3] ReplicatedStorage (copy)

    if arg1:IsDescendantOf(t.Character) then
        return
    end

    local Parent = arg1.Parent
    local v4 = Parent

    if v4 then
        v4 = arg1.Parent:FindFirstChild("Humanoid")
    end

    if if not v4 then arg1:GetAttribute("Breakable") else Parent:HasTag("Hitbox") or arg1:GetAttribute(
        "Breakable"
    ) then
        local v5 = v4 or arg1

        if table.find(t.HitObjects, v5) then
            return
        end

        table.insert(t.HitObjects, v5)
        Events.Hit:FireServer(arg1, arg3.Position)
        local Shake = t.CurrentSwing.Hit.Shake
        ReplicatedStorage.TSH:Fire(Shake / 5, 1, 1)

        if not t.SlowMotionCooldown then
            t.CurrentSwingAnimation:AdjustSpeed(0.1)
            task.delay(Shake / 150, function() -- line: 93
                -- upvalues:
                --  [1] t (ref)

                t.CurrentSwingAnimation:AdjustSpeed(t.CurrentSwing.Speed)
            end)
            t.SlowMotionCooldown = true
            task.delay(0.5, function() -- line: 97
                -- upvalues:
                --  [1] t (ref)

                t.SlowMotionCooldown = false
            end)
        end
    end
end

local _ = function(arg4) --[[ PlaySound ]] -- line: 103
    -- upvalues:
    --  [1] MeleeStorage (copy)

    local v7 = arg4:Clone()
    v7.Parent = MeleeStorage.Assets.Sounds
    v7:Play()
    local StopAt = v7:GetAttribute("StopAt")

    if StopAt then
        repeat
        until not task.wait() or not v7 or not v7.Parent or StopAt <= v7.TimePosition or not v7.Playing
    else
        task.wait(v7.TimeLength)
    end

    v7:Destroy()
end

local v8 = nil

local function RestoreHidden() -- line: 129
    -- upvalues:
    --  [1] v8 (ref)

    local v9 = v8
    v8 = nil
    local v11 = v9 or {}

    for key, val in pairs(v11) do
        if key.Parent and key.Transparency == 1 then
            key.Transparency = val
        end
    end
end

local function GetCachedMelee(arg5, arg6) -- line: 138
    -- upvalues:
    --  [1] Players (copy)
    --  [2] LocalPlayer (copy)
    --  [3] Overrides_m (copy)

    local MeleeCacheId = arg5:GetAttribute("MeleeCacheId")
    local v12 = Players:GetAttribute("PLAYER_STORAGE")
    local v13 = MeleeCacheId

    if v13 then
        v13 = v12

        if v13 then
            v13 = LocalPlayer:FindFirstChild(v12)
        end
    end

    v12 = v13

    if v12 then
        v12 = v13:FindFirstChild("MeleeCache")
    end

    v13 = v12

    if v13 then
        v13 = v12:FindFirstChild(MeleeCacheId)
    end

    local v14 = v13

    if v14 then
        v14 = v13:FindFirstChild(Overrides_m.Resolve(arg5.Name, arg6))
    end

    return v14
end

local _ = function(arg7) --[[ HasParts ]] -- line: 148
    return if arg7:FindFirstChild("Settings") == nil then false else true
end

local function WaitForParts(arg8, arg9) -- line: 152
    if if arg8:FindFirstChild("Settings") == nil then false else true then
        return true
    end

    local Parent_1 = arg8.Parent

    if not arg8:IsDescendantOf(workspace) or arg9 and arg9.Parent ~= Parent_1 then
        return false
    end

    local thread = coroutine.running()
    local v17 = false
    local t_2 = {}
    local thread_1 = nil

    local function Finish(arg10) -- line: 159
        -- upvalues:
        --  [1] v17 (ref)
        --  [2] t_2 (copy)
        --  [3] thread_1 (ref)
        --  [4] thread (copy)

        if v17 then
            return
        end

        v17 = true

        for _, val_1 in t_2 do
            val_1:Disconnect()
        end

        if thread_1 and coroutine.running() ~= thread_1 then
            task.cancel(thread_1)
        end

        task.spawn(thread, arg10)
    end

    table.insert(t_2, arg8.ChildAdded:Connect(function() -- line: 166
        -- upvalues:
        --  [1] arg8 (copy)
        --  [2] Finish (copy)

        if if arg8:FindFirstChild("Settings") == nil then false else true then
            Finish(true)
        end
    end))
    table.insert(t_2, arg8.AncestryChanged:Connect(function() -- line: 168
        -- upvalues:
        --  [1] arg8 (copy)
        --  [2] Finish (copy)

        if not arg8:IsDescendantOf(workspace) then
            Finish(false)
        end
    end))
    table.insert(t_2, arg8.Destroying:Connect(function() -- line: 169
        -- upvalues:
        --  [1] Finish (copy)

        Finish(false)
    end))

    if arg9 then
        table.insert(t_2, arg9.AncestryChanged:Connect(function() -- line: 172
            -- upvalues:
            --  [1] arg9 (copy)
            --  [2] Parent_1 (copy)
            --  [3] Finish (copy)

            if arg9.Parent ~= Parent_1 then
                Finish(false)
            end
        end))
    end

    thread_1 = task.delay(5, Finish, false)

    return coroutine.yield()
end

local function FindServerModel(arg11, arg12) -- line: 179
    local EquipID = arg12:GetAttribute("EquipID")

    if EquipID == nil then
        return
    end

    for _, child in arg11:GetChildren() do
        if child.Name == "ServerMeleeModel" and child:GetAttribute("EquipID") == EquipID then
            return child
        end
    end
end

local _ = function(arg13) --[[ RequestServerModel ]] -- line: 188
    -- upvalues:
    --  [1] Events (copy)

    local Equip = Events:FindFirstChild("Equip")

    if not Equip then
        return nil, "NoRemote"
    end

    local Success, Result, v20 = pcall(Equip.InvokeServer, Equip, arg13)

    if not Success then
        return nil, "InvokeFailed"
    end

    return Result, v20
end

local function CreateStandIn(arg14, arg15) -- line: 197
    -- upvalues:
    --  [1] GetCachedMelee (copy)

    local v21 = GetCachedMelee(arg14, arg15)

    if v21 then
        if not (if v21:FindFirstChild("Settings") == nil then false else true) then
            return
        end

        local v22 = v21:Clone()
        v22:SetAttribute("LocalStandIn", true)
        v22.Name = "LocalMeleeModel"

        for _, descendant in v22:GetDescendants() do
            local TargetLimb = descendant:GetAttribute("TargetLimb")
            local v23 = TargetLimb

            if v23 then
                v23 = arg15:FindFirstChild(TargetLimb)
            end

            if
                v23
                and descendant:IsA("JointInstance")
                and descendant.Part1
                and descendant.Part1:IsDescendantOf(v22)
            then
                v22:PivotTo(
                    v23.CFrame * descendant.C0 * descendant.C1:Inverse() * descendant.Part1.CFrame:Inverse() * v22:GetPivot()
                )
                break
            end
        end

        local v28 = _G.Settings and _G.Settings.Attachments and _G.Settings.Attachments.Effect_color

        for _, descendant_1 in v22:GetDescendants() do
            local TargetLimb_1 = descendant_1:GetAttribute("TargetLimb")
            local v29 = TargetLimb_1

            if v29 then
                v29 = arg15:FindFirstChild(TargetLimb_1)
            end

            if v29 and not v29:GetAttribute("Disconnected") and descendant_1:IsA("JointInstance") then
                descendant_1.Part0 = v29
            end

            if descendant_1:IsA("BasePart") then
                descendant_1.Massless = true
                descendant_1.Anchored = false
            elseif descendant_1:IsA("Sound") and descendant_1.Playing then
                descendant_1.Playing = false
            end

            if v28 and descendant_1.Name == "EffectGlow" then
                descendant_1.Color = v28
            elseif v28 and descendant_1.Name == "EffectTrail" then
                descendant_1.Color = ColorSequence.new(v28)
            end
        end

        v22.Parent = arg15

        return v22
    else
        return
    end
end

local function DisconnectStandIn() -- line: 238
    -- upvalues:
    --  [1] t (copy)

    local v30 = pairs
    local v31 = t.StandInConnections or {}

    for _, val_2 in v30(v31) do
        val_2:Disconnect()
    end

    t.StandInConnections = nil
end

local function BindServerModel(arg16) -- line: 246
    -- upvalues:
    --  [1] WaitForParts (copy)
    --  [2] t (copy)
    --  [3] FindServerModel (copy)
    --  [4] DisconnectStandIn (copy)
    --  [5] LocalPlayer (copy)
    --  [6] v8 (ref)

    if not WaitForParts(arg16, t.Tool) then
        return
    end

    local MeleeModel = t.MeleeModel

    if
        not t.Equipped
        or not MeleeModel
        or not MeleeModel:GetAttribute("LocalStandIn")
        or not t.Tool
        or FindServerModel(t.Character, t.Tool) ~= arg16
    then
        return
    end

    DisconnectStandIn()

    if arg16:GetAttribute("Variant") ~= MeleeModel:GetAttribute("Variant") then
        local Tool = t.Tool
        t.Unequip()

        if Tool.Parent == LocalPlayer.Character then
            t.Equip(Tool)
        end

        return
    end

    if v8 then
        for _, descendant_2 in arg16:GetDescendants() do
            if if descendant_2:IsA("BasePart") then descendant_2.Transparency < 1 else descendant_2:IsA(
                "Decal"
            ) and descendant_2.Transparency < 1 then
                v8[descendant_2] = descendant_2.Transparency
                descendant_2.Transparency = 1
            end
        end
    end

    t.MeleeModel = arg16
    MeleeModel:Destroy()
end

local _ = function() --[[ GetItemEvents ]] -- line: 274
    -- upvalues:
    --  [1] ReplicatedStorage (copy)

    local Events_1 = ReplicatedStorage:FindFirstChild("Events")
    local v32 = Events_1

    if v32 then
        v32 = Events_1:FindFirstChild("Items")
    end

    return v32
end

local function RetryServerEquip(arg17) -- line: 280
    -- upvalues:
    --  [1] ReplicatedStorage (copy)
    --  [2] Events (copy)

    local v33

    if not arg17:GetAttribute("EquipID") then
        local Events_2 = ReplicatedStorage:FindFirstChild("Events")
        v33 = Events_2

        if v33 then
            v33 = Events_2:FindFirstChild("Items")
        end

        if v33 then
            v33.Equip:FireServer(arg17, workspace:GetServerTimeNow())
        end

        return true
    end

    local v34 = Events:FindFirstChild("Equip")
    local v35

    if not v34 then
        v33 = nil
        v35 = "NoRemote"
    else
        local Success_1, Result_1, v36 = pcall(v34.InvokeServer, v34, arg17)

        if not Success_1 then
            v33 = nil
            v35 = "InvokeFailed"
        else
            v33 = Result_1
            v35 = v36
        end
    end

    v34 = v33 ~= nil or v35 ~= "BuildFailed"

    return v34
end

local function WatchServerEquip(arg18, arg19, arg20) -- line: 293
    -- upvalues:
    --  [1] t (copy)
    --  [2] FindServerModel (copy)
    --  [3] BindServerModel (copy)
    --  [4] RetryServerEquip (copy)
    --  [5] ReplicatedStorage (copy)

    local v37 = 0
    local v38 = 0

    local _ = function() --[[ Watching ]] -- line: 295
        -- upvalues:
        --  [1] t (ref)
        --  [2] arg19 (copy)
        --  [3] arg18 (copy)
        --  [4] arg20 (copy)

        return t.Equipped and (if t.EquipToken ~= arg19 then false else arg18.Parent == arg20)
    end

    while true do
        if not task.wait(0.5) then
            break
        end

        local v40 = t.Equipped and (if t.EquipToken ~= arg19 then false else arg18.Parent == arg20)

        if not v40 then
            return
        end

        v40 = FindServerModel(arg20, arg18)

        if v40 then
            v37 = 0
            v38 = 0

            if t.MeleeModel:GetAttribute("LocalStandIn") then
                if not (if v40:FindFirstChild("Settings") == nil then false else true) then
                    continue
                end

                BindServerModel(v40)
                continue
            end

            if v40 == t.MeleeModel then
                continue
            end

            t.Unequip()

            if arg18.Parent == arg20 then
                t.Equip(arg18)
            end

            return
        else
            v37 += 0.5

            if not (v37 >= 1.5) then
                continue
            end

            v37 = 0
            local v42 = v38 + 1 <= 3 and RetryServerEquip(arg18)

            if not (t.Equipped and (if t.EquipToken ~= arg19 then false else arg18.Parent == arg20)) then
                return
            end

            if v42 then
                continue
            end

            warn("[MELEE]: Server never took the equip, unequipping")
            t.Unequip()
            local Events_3 = ReplicatedStorage:FindFirstChild("Events")
            local v44 = Events_3

            if v44 then
                v44 = Events_3:FindFirstChild("Items")
            end

            if v44 then
                v44.Unequip:FireServer()
            end

            return
        end
    end
end

local function EquipMelee(arg21) -- line: 332
    -- upvalues:
    --  [1] t (copy)
    --  [2] LocalPlayer (copy)
    --  [3] FindServerModel (copy)
    --  [4] CreateStandIn (copy)
    --  [5] Events (copy)
    --  [6] WaitForParts (copy)
    --  [7] Item (copy)
    --  [8] LeftText (copy)
    --  [9] RightText (copy)
    --  [10] CenterText (copy)
    --  [11] RightAltText (copy)
    --  [12] DisconnectStandIn (copy)
    --  [13] BindServerModel (copy)
    --  [14] WatchServerEquip (copy)
    --  [15] Shared_m (copy)
    --  [16] RestoreHidden (copy)
    --  [17] v8 (ref)

    if t.Equipped then
        return
    end

    local Character = LocalPlayer.Character

    if
        not Character
        or not arg21
        or arg21.Parent ~= Character
        or not arg21:FindFirstChild("MeleeStatus")
    then
        return
    end

    t.LastRefusal = nil
    local v45 = FindServerModel(Character, arg21)
    local v46 = v45
    local v47

    if v46 then
        v47 = v45:FindFirstChild("Settings")
        v46 = if v47 == nil then false else true
    end

    local v48 = not v46

    if v48 then
        v48 = CreateStandIn(arg21, Character)
    end

    if v48 then
        v45 = v48
    else
        if not v45 then
            local v49 = t
            local Equip_2 = Events:FindFirstChild("Equip")
            local v50

            if not Equip_2 then
                v50 = nil
                v47 = "NoRemote"
            else
                local Success_2, Result_2, v51 = pcall(Equip_2.InvokeServer, Equip_2, arg21)

                if not Success_2 then
                    v50 = nil
                    v47 = "InvokeFailed"
                else
                    v50 = Result_2
                    v47 = v51
                end
            end

            v49.LastRefusal = v47
            v45 = v50
        end

        if v45 and not WaitForParts(v45, arg21) then
            v45 = nil
            t.LastRefusal = "NotLoaded"
        end
    end

    local v52 = v45

    if v52 then
        v52 = v45:FindFirstChild("Settings")
    end

    if not v52 or t.Equipped or arg21.Parent ~= Character then
        if v48 then
            v48:Destroy()
        end

        if not v45 then
            warn("[MELEE]: Server rejected equip:", t.LastRefusal)
        end

        return
    end

    v48 = require(v52)
    local t_6 = {}
    t.EquipToken = t_6
    t.Equipping = true
    t.Equipped = true
    t.Disabled = false
    t.Blocking = false
    t.Swinging = false
    t.Endlag = false
    t.Settings = v48
    t.Character = Character
    t.Humanoid = Character:WaitForChild("Humanoid")
    t.MeleeModel = v45
    t.Tool = arg21
    t.LoadedAnimations = {}
    task.delay(0.05, function() -- line: 380
        -- upvalues:
        --  [1] t (ref)
        --  [2] t_6 (copy)
        --  [3] Item (ref)
        --  [4] LeftText (ref)
        --  [5] arg21 (copy)
        --  [6] RightText (ref)
        --  [7] CenterText (ref)
        --  [8] RightAltText (ref)

        if t.EquipToken ~= t_6 or not t.Equipped then
            return
        end

        Item.Active.Value = true
        LeftText.Value = arg21.Name:upper()
        RightText.Value = "MELEE"
        CenterText.Value = math.ceil(arg21:GetAttribute("Durability") or 100) .. "%"
        RightAltText.Value = ""
    end)
    local AttributeChanged = arg21.AttributeChanged
    local v68 = t
    AttributeChanged = AttributeChanged:Connect(function(arg22) -- line: 390
        -- upvalues:
        --  [1] CenterText (ref)
        --  [2] arg21 (copy)

        if arg22 == "Durability" then
            CenterText.Value = math.ceil((arg21:GetAttribute(arg22))) .. "%"
        end
    end)
    v68.ItemStatusConnection = AttributeChanged
    DisconnectStandIn()

    if v45:GetAttribute("LocalStandIn") then
        local function TryBind(arg23) -- line: 399
            -- upvalues:
            --  [1] arg21 (copy)
            --  [2] BindServerModel (ref)

            local EquipID_1 = arg21:GetAttribute("EquipID")

            if
                arg23.Name == "ServerMeleeModel"
                and EquipID_1 ~= nil
                and arg23:GetAttribute("EquipID") == EquipID_1
            then
                task.spawn(BindServerModel, arg23)
            end
        end

        t.StandInConnections = {
            Character.ChildAdded:Connect(TryBind),
            arg21:GetAttributeChangedSignal("EquipID"):Connect(function() -- line: 407
                -- upvalues:
                --  [1] Character (copy)
                --  [2] arg21 (copy)
                --  [3] BindServerModel (ref)

                for _, child_1 in Character:GetChildren() do
                    local EquipID_3 = arg21:GetAttribute("EquipID")

                    if
                        child_1.Name == "ServerMeleeModel"
                        and EquipID_3 ~= nil
                        and child_1:GetAttribute("EquipID") == EquipID_3
                    then
                        task.spawn(BindServerModel, child_1)
                    end
                end
            end)
        }

        for _, val_3 in Character:GetChildren(), nil, nil do
            local EquipID_4 = arg21:GetAttribute("EquipID")

            if
                val_3.Name == "ServerMeleeModel"
                and EquipID_4 ~= nil
                and val_3:GetAttribute("EquipID") == EquipID_4
            then
                task.spawn(BindServerModel, val_3)
            end
        end
    end

    task.spawn(WatchServerEquip, arg21, t_6, Character)

    for _, val_4 in pairs(v48.Animations) do
        local Animation = Instance.new("Animation")
        Animation.AnimationId = val_4.ID
        Animation.Name = val_4.Name
        t.LoadedAnimations[val_4.Name] = t.Humanoid.Animator:LoadAnimation(Animation)
    end

    local maximum = math.max(Shared_m.GetScaledStats(_G.CharacterStates).EquipSpeed or 1, 0.1)
    RestoreHidden()
    local Idle = t.LoadedAnimations.Idle

    if Idle and Idle.Length <= 0 then
        local t_5 = {}
        v8 = t_5

        for _, descendant_3 in v45:GetDescendants() do
            if if descendant_3:IsA("BasePart") then descendant_3.Transparency < 1 else descendant_3:IsA(
                "Decal"
            ) and descendant_3.Transparency < 1 then
                t_5[descendant_3] = descendant_3.Transparency
                descendant_3.Transparency = 1
            end
        end

        task.spawn(function() -- line: 439
            -- upvalues:
            --  [1] v8 (ref)
            --  [2] t_5 (copy)
            --  [3] Idle (copy)
            --  [4] RestoreHidden (ref)

            local v72 = os.clock() + 0.5

            repeat
                task.wait()
            until v8 ~= t_5 or Idle.Length > 0 or v72 < os.clock()

            task.wait()

            if v8 == t_5 then
                RestoreHidden()
            end
        end)
    end

    if t.LoadedAnimations.Idle then
        t.LoadedAnimations.Idle:Play()
    end

    if t.LoadedAnimations.Equip then
        t.LoadedAnimations.Equip:Play(nil, nil, maximum)
    end

    v45 = arg21:GetAttribute("FastEquip")
    task.wait(if v45 then 0.1 else 0.5 / maximum)
    local EquipToken = t.EquipToken
    local Equipped = t.Equipped

    if EquipToken ~= t_6 or not Equipped then
        return
    end

    if v45 and t.LoadedAnimations.Equip then
        t.LoadedAnimations.Equip:Stop(0.25)
    end

    t.Equipping = false

    if t.Settings.Targeting then
        t.Character:SetAttribute("Targeting", true)
    end
end

function t.Equip(arg24) -- line: 467
    -- upvalues:
    --  [1] EquipMelee (copy)
    --  [2] t (copy)

    local Success_3, Result_3 = xpcall(EquipMelee, debug.traceback, arg24)

    if Success_3 then
        return
    end

    warn("[MELEE]: Equip failed:", Result_3)

    if t.Equipped then
        t.Unequip()
    end
end

function t.Unequip() -- line: 474
    -- upvalues:
    --  [1] t (copy)
    --  [2] RestoreHidden (copy)
    --  [3] DisconnectStandIn (copy)
    --  [4] Item (copy)

    if not t.Equipped then
        return
    end

    RestoreHidden()
    DisconnectStandIn()

    if t.MeleeModel and t.MeleeModel:GetAttribute("LocalStandIn") then
        t.MeleeModel:Destroy()
    end

    t.Equipped = false
    t.Blocking = false
    t.Character:SetAttribute("Blocking", false)
    t.Character:SetAttribute("Targeting", nil)
    Item.Active.Value = false

    if t.ItemStatusConnection then
        t.ItemStatusConnection:Disconnect()
    end

    for _, val_5 in pairs(t.LoadedAnimations) do
        val_5:Stop()
        val_5:Destroy()
    end

    if t.CurrentSwingAnimation then
        t.CurrentSwingAnimation:Stop()
        t.CurrentSwingAnimation:Destroy()
    end
end

function t.Swing(arg25, arg26) -- line: 513
    -- upvalues:
    --  [1] t (copy)
    --  [2] Events (copy)
    --  [3] Hitbox_m (copy)
    --  [4] raycastParams (copy)
    --  [5] OnHit (copy)

    if arg25 ~= nil then
        t.HoldingSwing = arg25
    end

    if arg25 == false or not t.Equipped or t.Equipping or t.Disabled or t.Swinging or t.Blocking then
        return
    end

    if t.Character:GetAttribute("Sliding") then
        return
    end

    if t.Character:GetAttribute("ZL") then
        return
    end

    if t.Character:GetAttribute("Stunned") then
        return
    end

    if t.Inspecting then
        t.Inspect(false)
    end

    t.Swinging = true
    t.Character:SetAttribute("PreparingSwing", true)
    local Swing = Events.Swing
    local v92 = _G.Target

    if v92 then
        v92 = _G.Target.Parent
    end

    local v93, v94 = Swing:InvokeServer(arg26, nil, v92)

    if v93 then
        t.Character:SetAttribute("Swinging", true)
        local New = Instance.new("Animation")
        New.AnimationId = v93.Animation
        local animationTrack = t.Humanoid.Animator:LoadAnimation(New)
        animationTrack:Play(nil, 1, v93.Speed)
        local v96 = false

        if t.CurrentSwingAnimation then
            t.CurrentSwingAnimation:Stop(0.15)
        end

        if t.LoadedAnimations.Block then
            t.LoadedAnimations.Block:Stop(0.15)
        end

        t.CurrentSwingAnimation = animationTrack
        t.CurrentSwing = v93
        table.clear(t.HitObjects)
        local t_7 = {}

        for _, val_6 in pairs(v94) do
            local v97 = Hitbox_m.new(val_6.Object)
            raycastParams.FilterDescendantsInstances = { t.Character }
            v97.RaycastParams = raycastParams
            v97:SetPoints(val_6.Object, val_6.RayPoints)
            v97.OnHit:Connect(OnHit)
            v97.DebugLog = false
            v97.Visualizer = _G.Settings.Gameplay.Melee_debug
            v97.DetectionMode = Hitbox_m.DetectionMode.Bypass
            table.insert(t_7, v97)
        end

        local function AttackStart() -- line: 579
            -- upvalues:
            --  [1] v96 (ref)
            --  [2] t_7 (copy)

            v96 = false

            for _, val_7 in pairs(t_7) do
                val_7:HitStart()
            end
        end

        local function AttackStop() -- line: 587
            -- upvalues:
            --  [1] v96 (ref)
            --  [2] t_7 (copy)
            --  [3] t (ref)
            --  [4] v93 (copy)

            if v96 then
                return
            end

            v96 = true

            for _, val_8 in pairs(t_7) do
                if val_8.Destroy then
                    val_8:Destroy()
                end
            end

            table.clear(t_7)
            t.Character:SetAttribute("DashSpeed", nil)

            if v93.Endlag then
                t.Character:SetAttribute("Endlag", v93.Endlag.Walkspeed)
                t.Endlag = true
                task.delay(v93.Endlag.Duration, function() -- line: 602
                    -- upvalues:
                    --  [1] t (ref)

                    t.Character:SetAttribute("Endlag", nil)
                    t.Endlag = false
                end)
            end
        end

        animationTrack:GetMarkerReachedSignal("AttackStart"):Connect(AttackStart)
        animationTrack:GetMarkerReachedSignal("AttackStop"):Connect(AttackStop)
        animationTrack:GetMarkerReachedSignal("AttackReset"):Connect(function() -- line: 610
            -- upvalues:
            --  [1] t (ref)

            table.clear(t.HitObjects)
        end)
        animationTrack.Stopped:Once(AttackStop)

        repeat
            task.wait()
        until animationTrack.Length > 0 or not t.Swinging

        t.Character:SetAttribute("DashSpeed", v93.Walkspeed)

        repeat
            task.wait()
        until v96 or not t.Swinging
    else
        task.wait(0.25)
    end

    t.Swinging = false
    t.Character:SetAttribute("PreparingSwing", false)
    t.Character:SetAttribute("Swinging", false)
    t.Character:SetAttribute("DashSpeed", nil)
end

function t.Block(arg27, arg28) -- line: 642
    -- upvalues:
    --  [1] t (copy)
    --  [2] Events (copy)

    if arg28 ~= nil then
        t.HoldingBlock = arg28
    end

    if not t.Equipped then
        return
    end

    if t.Character:GetAttribute("Sliding") then
        arg27 = false
    end

    if t.Character:GetAttribute("ZL") then
        arg27 = false
    end

    if t.Disabled then
        arg27 = false
    end

    if t.Swinging then
        arg27 = false
    end

    if t.Endlag then
        arg27 = false
    end

    if not arg27 or t.Character:GetAttribute("BlockingCooldown") then
        return
    end

    if t.Inspecting and arg27 then
        t.Inspect(false)
    end

    t.Blocking = true
    t.Character:SetAttribute("Blocking", true)

    if t.CurrentSwingAnimation then
        t.CurrentSwingAnimation:Stop(0.1)
    end

    if Events.Block:InvokeServer() then
        t.LoadedAnimations.Block:Play(0.1)
    end

    t.Blocking = false
    t.Character:SetAttribute("Blocking", false)
end

function t.Inspect(arg29) -- line: 678
    -- upvalues:
    --  [1] t (copy)
    --  [2] MeleeStorage (copy)

    if
        not t.Equipped
        or t.Equipping
        or t.Disabled
        or t.Swinging
        or not t.LoadedAnimations.Inspect
        or t.Inspecting == arg29
    then
        return
    end

    if arg29 then
        t.Inspecting = true
        t.LoadedAnimations.Inspect:Play(0.1, nil, t.Settings.Inspecting.Speed)
        local t_9 = {}
        local v106 = nil
        local children_1 = MeleeStorage.Assets.Sounds.Inspect:GetChildren()
        local Move = t.LoadedAnimations.Inspect:GetMarkerReachedSignal("Move"):Connect(function() -- line: 703
            -- upvalues:
            --  [1] children_1 (copy)
            --  [2] v106 (ref)

            local v107 = nil

            for _ = 1, 10 do
                v107 = children_1[math.random(#children_1)]

                if v107 ~= v106 then
                    break
                end
            end

            v106 = v107
            v107.PlaybackSpeed = math.random(9, 11) / 10
            v107:Play()
        end)
        table.insert(t_9, Move)

        for _, val_9 in pairs(t.Settings.Inspecting.Markers) do
            table.insert(t_9, (t.LoadedAnimations.Inspect:GetMarkerReachedSignal(val_9):Connect(function() -- line: 721
                -- upvalues:
                --  [1] t (ref)
                --  [2] val_9 (copy)

                local v110 = t.MeleeModel.Sounds.Inspect:FindFirstChild(val_9)

                if v110 then
                    v110:Play()
                end
            end)))
        end

        t.LoadedAnimations.Inspect.Stopped:Wait()

        for _, val_10 in pairs(t_9) do
            if val_10 then
                val_10:Disconnect()
            end
        end

        if t.Equipped then
            for _, val_11 in pairs(t.MeleeModel.Sounds.Inspect:GetChildren()) do
                val_11:Stop()
            end
        end
    else
        t.LoadedAnimations.Inspect:Stop(0.1)
    end

    t.Inspecting = false
end

function t.Update(arg30) -- line: 756
    -- upvalues:
    --  [1] t (copy)

    arg30 = math.min(arg30, 1)

    if not t.Equipped then
        return
    end

    local Sprinting = t.Character:GetAttribute("Sprinting")

    if t.LoadedAnimations.Run then
        if Sprinting and not t.LoadedAnimations.Run.IsPlaying then
            t.LoadedAnimations.Run:Play(0.2)
            t.LoadedAnimations.Idle:Stop(0.2)
        elseif not Sprinting and t.LoadedAnimations.Run.IsPlaying then
            t.LoadedAnimations.Run:Stop(0.2)
            t.LoadedAnimations.Idle:Play(0.2)
        end
    end

    if t.Character:GetAttribute("Stunned") and t.CurrentSwingAnimation then
        t.CurrentSwingAnimation:Stop(0.15)
    end

    t.Block(t.HoldingBlock)

    if t.HoldingSwing then
        t.Swing()
    end
end

return t