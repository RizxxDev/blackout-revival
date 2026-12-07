-- Script Path: game:GetService("StarterPlayer").StarterCharacterScripts.Consumables

local t = { FullHealth = Color3.fromRGB(218, 33, 36), Default = Color3.fromRGB(255, 255, 255) }
local Players = game:GetService("Players")
game:GetService("UserInputService")
local ReplicatedStorage = game.ReplicatedStorage
local Events = ReplicatedStorage:WaitForChild("Events")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")
local Animator = Humanoid:WaitForChild("Animator")
local mouse = LocalPlayer:GetMouse()
local Highlight = Instance.new("Highlight")
Highlight.OutlineTransparency = 0.5
Highlight.FillTransparency = 0.8
Highlight.Parent = script
local InputHandler_m = require(ReplicatedStorage:WaitForChild("Mods"):WaitForChild("InputHandler"))
local v2 = nil
local v3 = nil
local v4 = false
local v5 = nil
local t_1 = {}
local v6 = nil
local v7 = nil

local _ = function(arg1) --[[ GetCharacter ]] -- line: 45
    local v8 = arg1

    if v8 then
        v8 = arg1:FindFirstAncestorWhichIsA("Model")
    end

    if v8 and v8:FindFirstChild("Humanoid") and v8:FindFirstChild("HumanoidRootPart") then
        return v8
    end
end

local _ = function(arg2) --[[ UpdateHighlight ]] -- line: 57
    -- upvalues:
    --  [1] v6 (ref)
    --  [2] Highlight (copy)

    if arg2 == v6 then
        return
    end

    v6 = arg2
    Highlight.OutlineColor = arg2
    Highlight.FillColor = arg2
end

local _ = function() --[[ Use ]] -- line: 71
    -- upvalues:
    --  [1] v4 (ref)
    --  [2] v2 (ref)
    --  [3] v5 (ref)
    --  [4] v3 (ref)
    --  [5] Events (copy)

    v4 = true

    if not v2 or not v5 or not v3.Using.FullHealth and v5.Health >= v5.MaxHealth then
        return
    end

    Events.Items.Use:FireServer(true, v5.Parent)

    return true
end

InputHandler_m.RegisterKeybind(
    nil,
    "Consumable_start",
    { "M1" },
    false,
    { "Began" },
    function() -- line: 84
        -- upvalues:
        --  [1] v7 (ref)
        --  [2] v2 (ref)
        --  [3] Events (copy)
        --  [4] v4 (ref)
        --  [5] v5 (ref)
        --  [6] v3 (ref)

        if v7 and v7 == v2 then
            v7 = nil
            Events.Items.Use:FireServer(false)

            return
        end

        v4 = true

        if not v2 or not v5 or not v3.Using.FullHealth and v5.Health >= v5.MaxHealth then
            return
        end

        Events.Items.Use:FireServer(true, v5.Parent)
    end
)

local function Cancel() -- line: 95
    -- upvalues:
    --  [1] v7 (ref)
    --  [2] v2 (ref)
    --  [3] v4 (ref)
    --  [4] Events (copy)

    if v7 and v7 == v2 then
        return
    end

    v4 = false

    if not v2 then
        return
    end

    Events.Items.Use:FireServer(false)
end

InputHandler_m.RegisterKeybind(
    nil,
    "Consumable_stop",
    { "M1" },
    false,
    { "Ended" },
    Cancel
)

local function Equip(arg3) -- line: 112
    -- upvalues:
    --  [1] v2 (ref)
    --  [2] v3 (ref)
    --  [3] t_1 (copy)
    --  [4] Animator (copy)
    --  [5] Highlight (copy)

    if
        not arg3:GetAttribute("Tool")
        or not arg3:GetAttribute("Consumable")
        or not arg3:FindFirstChild("Settings")
    then
        return
    end

    v2 = arg3
    v3 = require(v2.Settings)

    for key, val in pairs(v3.Anims) do
        local Animation = Instance.new("Animation")
        Animation.AnimationId = val
        t_1[key] = Animator:LoadAnimation(Animation)
    end

    if t_1.Equip then
        t_1.Equip:Play(0)
    end

    if t_1.Idle then
        t_1.Idle:Play(0)
    end

    Highlight.Enabled = not v3.Using.NoHighlight
end

Character.ChildAdded:Connect(Equip)

local function Unequip(arg4) -- line: 138
    -- upvalues:
    --  [1] v2 (ref)
    --  [2] v3 (ref)
    --  [3] Highlight (copy)
    --  [4] t_1 (copy)

    if arg4 ~= v2 then
        return
    end

    v2 = nil
    v3 = nil
    Highlight.Adornee = nil

    for key_1, val_1 in pairs(t_1) do
        val_1:Stop()
        val_1:Destroy()
        t_1[key_1] = nil
    end
end

Character.ChildRemoved:Connect(Unequip)

function _G.QuickUseConsume(arg5) -- line: 161
    -- upvalues:
    --  [1] v2 (ref)
    --  [2] Character (copy)
    --  [3] v7 (ref)
    --  [4] v5 (ref)
    --  [5] Humanoid (copy)
    --  [6] v4 (ref)
    --  [7] v3 (ref)
    --  [8] Events (copy)

    local v10 = os.clock() + 1.5

    repeat
        task.wait()
    until if v2 ~= arg5 then arg5.Parent ~= Character or v10 < os.clock() else not Character:GetAttribute(
        "UsingItem"
    ) or arg5.Parent ~= Character or v10 < os.clock()

    if v2 ~= arg5 or Character:GetAttribute("UsingItem") then
        return
    end

    v7 = arg5
    v5 = Humanoid
    v4 = true
    local v11

    if not v2 then
        v11 = nil
    elseif not v5 then
        v11 = nil
    elseif not v3.Using.FullHealth and v5.Health >= v5.MaxHealth then
        v11 = nil
    else
        Events.Items.Use:FireServer(true, v5.Parent)
        v11 = true
    end

    if v11 then
        v11 = v3.Using

        repeat
            task.wait()
        until Character:GetAttribute("UsingItem") or v2 ~= arg5 or v7 ~= arg5 or os.clock() + 1.5 < os.clock()

        local v13 = os.clock() + v11.Time / (v11.Speed or 1) * 3 + 3

        repeat
            task.wait()
        until not Character:GetAttribute("UsingItem") or v2 ~= arg5 or v7 ~= arg5 or v13 < os.clock()

        local v14 = os.clock() + 0.5

        while true do
            if v2 ~= arg5 or v7 ~= arg5 or not (v14 > os.clock()) then
                break
            end

            task.wait()
        end
    end

    if v7 == arg5 then
        v7 = nil
    end

    if not v7 then
        v4 = false
    end
end

while true do
    if not task.wait(0.05) then
        break
    end

    if not v2 then
        continue
    end

    if not v4 then
        local Target = mouse.Target
        local v15 = Target

        if v15 then
            v15 = Target:FindFirstAncestorWhichIsA("Model")
        end

        Unequip = if v15 and v15:FindFirstChild("Humanoid") and v15:FindFirstChild(
            "HumanoidRootPart"
        ) then v15 else nil
        v5 = if not v3.Using.OnOthers then Humanoid else if not Unequip then Humanoid else if not ((Unequip.HumanoidRootPart.Position - HumanoidRootPart.Position).magnitude <= 6) then Humanoid else Unequip.Humanoid
    end

    if not v5 then
        continue
    end

    if t_1.Run then
        local Sprinting = _G.CharacterStates.Sprinting

        if Sprinting and not t_1.Run.IsPlaying then
            t_1.Run:Play(0.1)
        elseif not Sprinting and t_1.Run.IsPlaying then
            t_1.Run:Stop(0.1)
        end
    end

    Highlight.Adornee = v5.Parent

    if
        Highlight.Adornee
        and Highlight.Adornee:FindFirstChild("HumanoidRootPart")
        and (Highlight.Adornee.HumanoidRootPart.Position - HumanoidRootPart.Position).Magnitude > 10
        and not (v7 and v7 == v2)
    then
        v4 = false

        if v2 then
            Events.Items.Use:FireServer(false)
        end
    end

    if not v3.Using.FullHealth and v5.Health >= v5.MaxHealth then
        local FullHealth = t.FullHealth

        if FullHealth == v6 then
            continue
        end

        v6 = FullHealth
        Highlight.OutlineColor = FullHealth
        Highlight.FillColor = FullHealth
        continue
    end

    local Default = t.Default

    if Default == v6 then
        continue
    end

    v6 = Default
    Highlight.OutlineColor = Default
    Highlight.FillColor = Default
end
