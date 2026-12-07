local t = { "Head", "Torso", "Right Arm", "Left Arm", "Right Leg", "Left Leg" }
local v1 = false
local v2 = false
local v3 = false
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
game:GetService("PhysicsService")
local Events = game:GetService("ReplicatedStorage"):WaitForChild("Events")
local Character = Players.LocalPlayer.Character
local Torso = Character:WaitForChild("Torso")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local RootJoint = HumanoidRootPart:WaitForChild("RootJoint")
local Humanoid = Character:WaitForChild("Humanoid")
Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
local Head = Character:WaitForChild("Head", 5)
local Wind = script:WaitForChild("Sounds"):WaitForChild("Wind")
local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Include
overlapParams.FilterDescendantsInstances = { workspace:WaitForChild("LandingPads") }
local Animation = Instance.new("Animation")
Animation.AnimationId = "rbxassetid://9688318661"
local animationTrack = Humanoid:WaitForChild("Animator"):LoadAnimation(Animation)
local Animation_1 = Instance.new("Animation")
Animation_1.AnimationId = "rbxassetid://9297684873"
local animationTrack_1 = Humanoid:WaitForChild("Animator"):LoadAnimation(Animation_1)
local BodyForce = Instance.new("BodyForce")
BodyForce.Force = Vector3.new(0, -300, 0)
local TorsoWeld_Weld = Instance.new("Weld")
TorsoWeld_Weld.Name = "TorsoWeld"
TorsoWeld_Weld.Part1 = Torso
TorsoWeld_Weld.Part0 = HumanoidRootPart
TorsoWeld_Weld.Enabled = false
TorsoWeld_Weld.Parent = HumanoidRootPart
local math_clamp = math.clamp
local HumanoidStateType = Enum.HumanoidStateType

local function CheckForVelocityObjects(arg1) -- line: 71
    -- upvalues:
    --  [1] Debris (copy)

    if arg1.Name == "KnockbackVelocity" then
        Debris:AddItem(arg1, arg1:GetAttribute("RemoveDelay"))
    end
end

local _ = function(arg2, arg3, arg4) --[[ Lerp ]] -- line: 77
    return arg2 + (arg3 - arg2) * arg4
end

local _ = function(arg5, arg6, arg7, arg8) --[[ ScaleRagdollDamage ]] -- line: 81
    local clampedValue = math.clamp((arg5 - arg6).Magnitude, arg7.Min, arg7.Max)
    local Min = arg8.Min

    return Min + (arg8.Max - Min) * ((clampedValue - arg7.Min) / (arg7.Max - arg7.Min))
end

local function CalculateLimbDamage() -- line: 92
    -- upvalues:
    --  [1] v3 (ref)
    --  [2] t (copy)
    --  [3] Character (copy)
    --  [4] Events (copy)
    --  [5] HumanoidRootPart (copy)
    --  [6] CalculateLimbDamage (copy)

    if not v3 then
        v3 = true
        local v6 = false
        local v7 = false
        local v8 = 0
        local v9 = 0
        local v10 = 0
        local v11 = 0
        local t_2 = {}
        local t_3 = {}

        for _, val in pairs(t) do
            local v12 = Character:FindFirstChild(val)

            if v12 then
                t_2[val] = 0
                t_3[val] = false
                task.spawn(function() -- line: 117
                    -- upvalues:
                    --  [1] v12 (copy)
                    --  [2] Character (ref)
                    --  [3] Events (ref)
                    --  [4] v3 (ref)
                    --  [5] v7 (ref)
                    --  [6] HumanoidRootPart (ref)
                    --  [7] v6 (ref)
                    --  [8] t_2 (copy)
                    --  [9] val (copy)
                    --  [10] v10 (ref)
                    --  [11] t_3 (copy)
                    --  [12] v9 (ref)
                    --  [13] v8 (ref)

                    local TouchedConnection = v12.Touched:Connect(function(otherPart: BasePart) -- line: 118
                        -- upvalues:
                        --  [1] Character (ref)
                        --  [2] Events (ref)
                        --  [3] v3 (ref)
                        --  [4] v7 (ref)
                        --  [5] HumanoidRootPart (ref)
                        --  [6] v6 (ref)
                        --  [7] t_2 (ref)
                        --  [8] val (ref)
                        --  [9] v10 (ref)
                        --  [10] t_3 (ref)

                        if not otherPart:IsDescendantOf(Character) then
                            if otherPart:HasTag("FallNegate") and not otherPart:GetAttribute(
                                "Disabled"
                            ) then
                                Events.Player.Negate:FireServer(otherPart)
                                v3 = false
                                v7 = false
                                HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                HumanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

                                return
                            end

                            if otherPart:HasTag("FallMultiplier") then
                                v6 = true
                                t_2[val] = 1000
                                v10 = 1000

                                return
                            end

                            t_3[val] = true
                            task.defer(function() -- line: 144
                                -- upvalues:
                                --  [1] v7 (ref)
                                --  [2] t_2 (ref)
                                --  [3] t_3 (ref)
                                --  [4] val (ref)

                                if not v7 then
                                    v7 = true

                                    for key_1, _ in pairs(t_2) do
                                        if not t_3[key_1] then
                                            t_2[key_1] = 0
                                        elseif key_1 == val then
                                            local v13 = t_2
                                            v13[key_1] /= 2
                                        end
                                    end
                                end
                            end)
                        end
                    end)

                    while true do
                        if not v3 or v7 then
                            break
                        end

                        local v14 = v12.AssemblyLinearVelocity.Magnitude / 2
                        local v15 = HumanoidRootPart.AssemblyLinearVelocity.Magnitude / 4.5

                        if v14 > t_2[val] then
                            t_2[val] = v14
                        elseif v14 < t_2[val] / 10 and not v6 then
                            t_2[val] = 0
                        end

                        if v15 > v10 then
                            v10 = v15
                            v9 = HumanoidRootPart.AssemblyLinearVelocity
                        end

                        v8 = HumanoidRootPart.AssemblyLinearVelocity
                        task.wait()
                    end

                    v3 = false
                    TouchedConnection:Disconnect()
                end)
            end
        end

        task.spawn(function() -- line: 196
            -- upvalues:
            --  [1] v11 (ref)
            --  [2] HumanoidRootPart (ref)
            --  [3] Events (ref)
            --  [4] v3 (ref)
            --  [5] v7 (ref)
            --  [6] v9 (ref)
            --  [7] v8 (ref)
            --  [8] t_2 (copy)
            --  [9] v10 (ref)
            --  [10] CalculateLimbDamage (ref)

            repeat
                v11 = v11 + task.wait()

                if v11 > 0.1 and HumanoidRootPart.AssemblyLinearVelocity.Magnitude > 15 then
                    v11 = 0
                    Events.Player.Ragdoll:FireServer()
                end
            until not v3

            if v7 then
                local v17 = v9
                local v18 = v8
                local range = NumberRange.new(25, 75)
                local range_1 = NumberRange.new(0.2, 1)
                local clampedValue_1 = math.clamp((v17 - v18).Magnitude, range.Min, range.Max)
                local Min_1 = range_1.Min
                local v19 = Min_1 + (range_1.Max - Min_1) * ((clampedValue_1 - range.Min) / (range.Max - range.Min))

                for key_2, _ in pairs(t_2) do
                    local v20 = t_2
                    v20[key_2] *= v19
                end

                Events.Player.Damage:FireServer(v10 * v19, t_2)
            end

            task.wait(0.1)

            if HumanoidRootPart.AssemblyLinearVelocity.Magnitude > 20 then
                CalculateLimbDamage()
            end
        end)
    end
end

local _ = function() --[[ KickstartRagdoll ]] -- line: 224
    -- upvalues:
    --  [1] CalculateLimbDamage (copy)
    --  [2] v1 (ref)
    --  [3] Events (copy)

    CalculateLimbDamage()

    if v1 then
        return
    end

    Events.Player.Ragdoll:FireServer()
end

local function ToggleRagdoll(arg10) -- line: 234
    -- upvalues:
    --  [1] v1 (ref)
    --  [2] BodyForce (copy)
    --  [3] HumanoidRootPart (copy)
    --  [4] Character (copy)
    --  [5] Humanoid (copy)
    --  [6] CalculateLimbDamage (copy)
    --  [7] v3 (ref)

    if arg10 then
        v1 = true
        BodyForce.Parent = HumanoidRootPart
        Character:SetAttribute("AutoRotate", false)
        Character:SetAttribute("InPhysics", true)
        Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        CalculateLimbDamage()

        return
    end

    if Humanoid.Health > 0 then
        v1 = false
        BodyForce.Parent = nil
        v3 = false
        Character:SetAttribute("AutoRotate", true)
        Character:SetAttribute("InPhysics", false)
        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

for _, val_3 in pairs(t) do
    local v22 = Character:FindFirstChild(val_3)

    if v22 then
        v22.ChildAdded:Connect(CheckForVelocityObjects)
    end
end

Humanoid.StateChanged:Connect(function(old, new) -- line: 271
    -- upvalues:
    --  [1] HumanoidStateType (copy)
    --  [2] v2 (ref)
    --  [3] HumanoidRootPart (copy)
    --  [4] overlapParams (copy)
    --  [5] CalculateLimbDamage (copy)
    --  [6] v1 (ref)
    --  [7] Events (copy)
    --  [8] Character (copy)
    --  [9] animationTrack_1 (copy)

    if old == HumanoidStateType.Freefall and new == HumanoidStateType.Landed then
        if not v2 then
            return
        end

        v2 = false
        local absoluteValue = math.abs(HumanoidRootPart.AssemblyLinearVelocity.Y / 10)

        if absoluteValue > 10 then
            if #workspace:GetPartBoundsInRadius(HumanoidRootPart.Position, 4, overlapParams) > 0 then
                CalculateLimbDamage()

                if v1 then
                    return
                end

                Events.Player.Ragdoll:FireServer()

                return
            else
                local t_4 = {
                    ["Right Leg"] = absoluteValue * math.random(5, 15) / 15,
                    ["Left Leg"] = absoluteValue * math.random(5, 15) / 15
                }
                Events.Player.Damage:FireServer(absoluteValue, t_4, true)
                Character:SetAttribute("CS", true)
                task.delay(math.clamp(absoluteValue / 15, 0, 0.75) / 2, function() -- line: 293
                    -- upvalues:
                    --  [1] Character (ref)

                    Character:SetAttribute("CS", false)
                end)
            end
        end

        local maximum = math.max(0.5 / (absoluteValue / 4), 0.2)
        animationTrack_1:Play(maximum)
        task.wait(0.15)
        animationTrack_1:Stop(maximum * 2)

        return
    end

    if new == HumanoidStateType.Freefall then
        v2 = true

        return
    end

    v2 = false
end)
Events:WaitForChild("Player"):WaitForChild("Ragdoll").OnClientEvent:Connect(ToggleRagdoll)
RootJoint.Changed:Connect(function() -- line: 321
    -- upvalues:
    --  [1] TorsoWeld_Weld (copy)
    --  [2] RootJoint (copy)

    TorsoWeld_Weld.Enabled = not RootJoint.Enabled
end)

while true do
    if not task.wait(0.025) then
        break
    end

    if HumanoidRootPart then
        local AssemblyLinearVelocity = HumanoidRootPart.AssemblyLinearVelocity
        local Magnitude = AssemblyLinearVelocity.Magnitude

        if not Wind.Playing then
            Wind.Playing = true
        end

        Wind.Volume = math_clamp((Magnitude / 25 - 1) / 1.5, 0, 5)
        Wind.PlaybackSpeed = math_clamp((Magnitude / 25 - 1) / 2, 1, 2.5)

        if
            not Character:FindFirstChild("CarryObject")
            and (AssemblyLinearVelocity.Y < -125 or (if _G.CharacterStates.Downed then AssemblyLinearVelocity.Y < -40 else v1 and AssemblyLinearVelocity.Y < -40))
        then
            CalculateLimbDamage()

            if not v1 then
                Events.Player.Ragdoll:FireServer()
            end
        end

        if _G.CharacterStates.Ragdolled then
            if animationTrack.IsPlaying then
                animationTrack:Play()
            end
        elseif animationTrack.IsPlaying then
            animationTrack:Stop()
        end
    end

    if not Head then
        continue
    end

    Head.CanCollide = v1
end
