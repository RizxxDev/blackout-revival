-- Script Path: game:GetService("Players").TheGamerHI3.PlayerGui.HeatVision.HeatVisionCore

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end

local Mods = ReplicatedStorage:WaitForChild("Mods")
local GlowRig = script:WaitForChild("GlowRig")
local Parent = script.Parent
local ViewportFrame = Parent:WaitForChild("ViewportFrame")
local Overlay = Parent:WaitForChild("Overlay")
local Raycast_m = require(Mods:WaitForChild("Raycast"))
local t = {}
local v3 = false
local v4 = nil
local Camera = Instance.new("Camera")
Camera.FieldOfView = 5
Camera.Parent = script.Parent
ViewportFrame.CurrentCamera = Camera

local function AddTarget(arg1) -- line: 40
    -- upvalues:
    --  [1] LocalPlayer (copy)
    --  [2] GlowRig (copy)
    --  [3] ViewportFrame (copy)
    --  [4] t (copy)

    local HumanoidRootPart = arg1:WaitForChild("HumanoidRootPart", 2)
    local Humanoid = arg1:WaitForChild("Humanoid", 2)

    if
        not HumanoidRootPart
        or not Humanoid
        or LocalPlayer.Character == arg1
        or arg1:GetAttribute("ProtectFromPlayers")
        or Humanoid:GetAttribute("Died")
    then
        return
    end

    local t_1 = {}

    for _, val in pairs(GlowRig:GetChildren()) do
        local v6 = arg1:FindFirstChild(val.Name)

        if v6 then
            local v7 = val:Clone()
            v7.Transparency = 1
            v7.Parent = ViewportFrame
            table.insert(t_1, { Hidden = true, Limb = v7, TargetLimb = v6 })
        end
    end

    t[arg1] = { Humanoid = Humanoid, RootPart = HumanoidRootPart, LimbsToReplicate = t_1 }
end

for _, val_1 in pairs(CollectionService:GetTagged("Hitbox")) do
    AddTarget(val_1)
end

CollectionService:GetInstanceAddedSignal("Hitbox"):Connect(AddTarget)

local function RemoveTarget(arg2) -- line: 85
    -- upvalues:
    --  [1] t (copy)

    if t[arg2] then
        for _, val_2 in pairs(t[arg2].LimbsToReplicate) do
            val_2.Limb:Destroy()
        end

        t[arg2] = nil
    end
end

CollectionService:GetInstanceRemovedSignal("Hitbox"):Connect(RemoveTarget)
CurrentCamera.ChildAdded:Connect(function(child: Instance) -- line: 97
    -- upvalues:
    --  [1] Parent (copy)
    --  [2] v4 (ref)
    --  [3] Camera (copy)
    --  [4] Overlay (copy)
    --  [5] ViewportFrame (copy)

    local WeaponRootPart = child:FindFirstChild("WeaponRootPart")

    if not WeaponRootPart or not WeaponRootPart:GetAttribute("HeatVisionEnabled") then
        return
    end

    local SightScreens = child:FindFirstChild("SightScreens")

    if SightScreens then
        for _, val_3 in pairs(SightScreens:GetChildren()) do
            if val_3:GetAttribute("HeatVision") then
                Parent.Adornee = val_3
                v4 = child
                Camera.FieldOfView = val_3:GetAttribute("VisionFOV") or 5
                local v11 = Overlay
                local v12 = val_3:GetAttribute("VisionColor") or Color3.new(1, 0, 0)
                v11.BackgroundColor3 = v12
                local v13 = ViewportFrame
                v12 = val_3:GetAttribute("VisionColor") or Color3.new(1, 0, 0)
                v13.ImageColor3 = v12
                local UICorner = Overlay.UICorner
                v12 = val_3:GetAttribute("VisionCornerRadius") or UDim.new(0, 0)
                UICorner.CornerRadius = v12
                local UICorner_1 = ViewportFrame.UICorner
                v12 = val_3:GetAttribute("VisionCornerRadius") or UDim.new(0, 0)
                UICorner_1.CornerRadius = v12

                return
            end
        end
    end
end)
CurrentCamera.ChildRemoved:Connect(function(child_1: Instance) -- line: 133
    -- upvalues:
    --  [1] v4 (ref)

    if v4 == child_1 then
        v4 = false
    end
end)
RunService.Heartbeat:Connect(function() -- line: 141
    -- upvalues:
    --  [1] v3 (ref)
    --  [2] Parent (copy)
    --  [3] v4 (ref)
    --  [4] CurrentCamera (copy)
    --  [5] Camera (copy)
    --  [6] t (copy)
    --  [7] Raycast_m (copy)

    if _G.CharacterStates.Aiming and not v3 then
        v3 = true
        Parent.Enabled = true
    elseif not _G.CharacterStates.Aiming and v3 then
        v3 = false
        Parent.Enabled = false
    end

    if not v3 or not v4 then
        return
    end

    local v14 = CurrentCamera.CFrame
    local Position = CurrentCamera.CFrame.Position
    Camera.CFrame = v14

    for key_4, val_4 in pairs(t) do
        local v15 = (Position - val_4.RootPart.Position).Magnitude < 200
        local v16 = v14.LookVector:Dot((val_4.RootPart.Position - Position).Unit) >= 0.9 and true
        local v17 = v15 and v16

        for _, val_5 in pairs(val_4.LimbsToReplicate) do
            v16 = v17

            if v16 then
                v16 = Raycast_m.CastRay(
                    Position,
                    val_5.TargetLimb.Position - Position,
                    {
                        Transparency = 1,
                        Custom = function(arg5) --[[ Custom ]] -- line: 177
                            return arg5.Transparency >= 0.2
                        end
                    },
                    { CurrentCamera, key_4, workspace.NPCs, workspace.Chars }
                )
            end

            if not v16 and v17 then
                if val_5.Hidden then
                    val_5.Hidden = false
                    val_5.Limb.Transparency = 0
                end

                val_5.Limb.CFrame = val_5.TargetLimb.CFrame
            elseif not val_5.Hidden then
                val_5.Hidden = true
                val_5.Limb.Transparency = 1
            end
        end
    end
end)
