-- Script Path: game:GetService("StarterPlayer").StarterCharacterScripts.Bash
-- Took 0.01s to decompile.
-- Executor: Madium (2.0.0)

local RunService = game:GetService("RunService")
local ReplicatedStorage = game.ReplicatedStorage
local Events = ReplicatedStorage:WaitForChild("Events")
local LocalPlayer = game.Players.LocalPlayer
local v1 = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = v1:WaitForChild("HumanoidRootPart")
v1 = v1:WaitForChild("Humanoid"):WaitForChild("Animator")
local Raycast_m = require(ReplicatedStorage:WaitForChild("Mods"):WaitForChild("Raycast"))
local v3 = false
local Animation = Instance.new("Animation")
local v4
Animation.AnimationId, v4 = "rbxassetid://13752492869", Animation
local animationTrack = v1:LoadAnimation(v4)
RunService.Heartbeat:Connect(function() -- line: 35
    -- upvalues:
    --  [1] HumanoidRootPart (copy)
    --  [2] v3 (ref)
    --  [3] Raycast_m (copy)
    --  [4] ReplicatedStorage (copy)
    --  [5] Events (copy)
    --  [6] animationTrack (copy)

    if
        _G.CharacterStates.Sprinting
        and HumanoidRootPart.AssemblyLinearVelocity.Magnitude >= 15
        and not v3
    then
        local v5 = Raycast_m.CastRay(
            HumanoidRootPart.Position,
            HumanoidRootPart.CFrame.LookVector * 2,
            { CanCollide = false }
        )

        if v5 then
            local Model = v5.Instance:FindFirstAncestorWhichIsA("Model")
            local v6 = Model

            if v6 then
                v6 = Model.PrimaryPart
            end

            if Model:HasTag("Doors") and Model:GetAttribute("Locked") and not Model:GetAttribute(
                "Broken"
            ) then
                local v7 = v6.CFrame.RightVector:Dot((HumanoidRootPart.Position - v6.Position).Unit) > 0 and true
                v3 = true
                script.Sound:Play()
                ReplicatedStorage.SH:Fire(
                    Vector3.new(0, 2.5, 0),
                    3,
                    1,
                    1,
                    1
                )
                Events.Player.Bash:FireServer(Model, v7)
                animationTrack:Play(0.25)
                task.wait(1)
                v3 = false
            end
        end
    end
end)
