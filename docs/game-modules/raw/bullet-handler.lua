local t = {}
local t_1 = {}
local t_2 = { Enum.Material.Metal, Enum.Material.CorrodedMetal, Enum.Material.DiamondPlate }
local t_3 = { workspace:WaitForChild("Debris") }
local Guns = workspace:WaitForChild("Debris"):WaitForChild("Guns")
game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local isServer = game:GetService("RunService"):IsServer()
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")
local GunStorage = ReplicatedStorage:WaitForChild("GunStorage")
GunStorage:WaitForChild("Events")
local Assets = GunStorage:WaitForChild("Assets")
local Eqs = GunStorage:WaitForChild("Eqs")
local Sounds = GunStorage:WaitForChild("Assets"):WaitForChild("Sounds")
local GeneralSoundGroup = game.SoundService:WaitForChild("GeneralSoundGroup")
local BulletHit_m = require(GunStorage.Mods.BulletHit)
local FastCast_m = require(ReplicatedStorage:WaitForChild("Mods"):WaitForChild("FastCast"))
local PartCache_m = require(ReplicatedStorage:WaitForChild("Mods"):WaitForChild("PartCache"))
local t_4 = {}
local t_5 = {}

for _, child in pairs(Assets:WaitForChild("Projectiles"):GetChildren()) do
    t_4[child.Name] = PartCache_m.new(child, 30, Guns)
end

for _, child_1 in pairs(Assets:WaitForChild("SoundModifiers"):GetChildren()) do
    t_5[child_1.Name] = child_1:GetChildren()
end

local v5 = FastCast_m.new()
local v6 = FastCast_m.newBehavior()
v6.HighFidelityBehavior = FastCast_m.HighFidelityBehavior.Default
v6.CosmeticBulletContainer = Guns
v6.AutoIgnoreContainer = false
local raycastParams = RaycastParams.new()
raycastParams.IgnoreWater = true
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.CollisionGroup = "RayCasts"

local _ = function(arg1, arg2, arg3) --[[ PlaySound ]] -- line: 72
    -- upvalues:
    --  [1] GeneralSoundGroup (copy)

    local v7 = arg1:Clone()
    v7.SoundGroup = GeneralSoundGroup
    v7.PlaybackSpeed = arg3
    v7.Parent = arg2
    v7:Play()

    return v7
end

local _ = function(arg4) --[[ GetRandom ]] -- line: 82
    local children = arg4:GetChildren()

    return children[math.random(#children)]
end

local function CheckSuppress(arg5) -- line: 87
    -- upvalues:
    --  [1] isServer (copy)
    --  [2] CurrentCamera (copy)
    --  [3] ReplicatedStorage (copy)
    --  [4] Sounds (copy)
    --  [5] GeneralSoundGroup (copy)
    --  [6] Debris (copy)

    if not isServer and (arg5 - CurrentCamera.CFrame.Position).Magnitude <= 10 then
        ReplicatedStorage.SUP:Fire()
        local Attachment = Instance.new("Attachment")
        Attachment.Parent = workspace.Terrain
        Attachment.WorldPosition = arg5
        local children_1 = Sounds.Bullet.Supress:GetChildren()
        local v8 = children_1[math.random(#children_1)]
        local v9 = math.random(80, 120) / 100
        local v10 = v8:Clone()
        v10.SoundGroup = GeneralSoundGroup
        v10.PlaybackSpeed = v9
        v10.Parent = Attachment
        v10:Play()
        Debris:AddItem(Attachment, 5)
    end
end

function rayUpdated(
    arg6,
    arg7,
    arg8,
    arg9,
    arg10,
    arg11
) -- line: 106
    -- upvalues:
    --  [1] isServer (copy)
    --  [2] CurrentCamera (copy)
    --  [3] Sounds (copy)
    --  [4] GeneralSoundGroup (copy)
    --  [5] ReplicatedStorage (copy)

    if not arg11 then
        return
    end

    local UserData = arg6.UserData
    UserData.TraveledDistance += arg9

    if arg6.UserData.TargetInformation and arg6.UserData.TargetInformation.Object then
        local TargetInformation = arg6.UserData.TargetInformation
        local v11 = TargetInformation.Object.Position - arg7
        local v12 = v11.Magnitude + 10
        local v13 = v11.Unit * arg6.UserData.Velocity
        local Lerp = TargetInformation.Lerp
        local v14 = TargetInformation.Deadzone
        local v15 = Lerp.Min

        if if v14 and v14 > arg8:Dot(v11.Unit) then false else true then
            if Lerp.Min ~= Lerp.Max then
                v15 = math.clamp(1 - v12 / TargetInformation.Distance, Lerp.Min, Lerp.Max)
            end

            v14 = arg10:Lerp(v13, v15)

            if not TargetInformation.TurningDrag then
                v14 = v14.Unit * arg6.UserData.Velocity
            end

            arg6:SetVelocity(v14)
        elseif TargetInformation.KeepVelocity then
            arg6:SetVelocity(arg10:Lerp(arg10.Unit * arg6.UserData.Velocity, v15))
        end
    end

    if arg6.UserData.Beam then
        local maximum = math.max(arg10.Magnitude / 50, 10)
        arg6.UserData.BeamAt1.Position = Vector3.new(0, 0, -2 - maximum / 10)
        arg6.UserData.BeamAt2.Position = Vector3.new(0, 0, maximum)
        arg6.UserData.BillboardGui.Size = UDim2.new(maximum / 25, 0, maximum / 25, 0)
        arg6.UserData.Beam.Width0 = maximum / 20
        arg6.UserData.Beam.Width1 = maximum / 10
    end

    if not arg6.UserData.EnableEffects and arg6.UserData.TraveledDistance >= 40 then
        arg6.UserData.EnableEffects = true

        if arg6.UserData.Beam then
            arg6.UserData.Beam.Enabled = true
        end

        if arg6.UserData.Trail then
            arg6.UserData.Trail.Enabled = true
        end

        if arg6.UserData.BillboardGui then
            arg6.UserData.BillboardGui.Enabled = true
        end
    end

    if
        not arg6.UserData.Armed
        and arg6.UserData.ArmingDistance
        and arg6.UserData.TraveledDistance >= arg6.UserData.ArmingDistance
    then
        arg6.UserData.Armed = true

        if arg6.UserData.ArmedSound then
            arg6.UserData.ArmedSound:Play()
        end

        if arg6.UserData.ArmedParticle then
            arg6.UserData.ArmedParticle.Enabled = true
        end
    end

    arg11.CFrame = CFrame.new(arg7, arg7 + arg8) * CFrame.new(0, 0, -arg9)

    if
        not isServer
        and arg6.UserData.Replicated
        and (arg7 - CurrentCamera.CFrame.Position).Magnitude <= 15
        and not arg6.UserData.PlayedFlyBy
    then
        arg6.UserData.PlayedFlyBy = true
        local children_2 = Sounds.Bullet.FlyBy:GetChildren()
        local v19 = children_2[math.random(#children_2)]
        local v20 = math.random(70, 150) / 100
        local v21 = v19:Clone()
        v21.SoundGroup = GeneralSoundGroup
        v21.PlaybackSpeed = v20
        v21.Parent = arg11
        v21:Play()
        local children_3 = Sounds.Bullet.Whizz:GetChildren()
        local v22 = children_3[math.random(#children_3)]
        local v23 = math.random(80, 120) / 100
        local v24 = v22:Clone()
        v24.SoundGroup = GeneralSoundGroup
        v24.PlaybackSpeed = v23
        v24.Parent = arg11
        v24:Play()
        ReplicatedStorage.TSH:Fire(5, 2, 2)
    end
end

function rayHit(arg12, arg13, arg14, arg15) -- line: 207
    -- upvalues:
    --  [1] BulletHit_m (copy)
    --  [2] CheckSuppress (copy)
    --  [3] Debris (copy)

    local v25 = arg13.Instance
    arg12.UserData.Hit = true

    if arg12.UserData.Events.OnHit then
        arg12.UserData.Events.OnHit(v25, arg13, arg12.UserData, arg12:GetVelocity())
    end

    if not arg15 then
        return
    end

    BulletHit_m.HitEffect(
        v25,
        arg13.Position,
        arg13.Normal,
        arg13.Material,
        arg14,
        arg15:GetAttribute("HitParticles")
    )
    CheckSuppress(arg13.Position)

    if arg15:GetAttribute("StickToWall") then
        local v26 = arg15:FindFirstChild("Bullet")

        if v26 then
            v26 = arg15.Bullet:Clone()
        end

        if not v26 then
            return
        end

        v26.AssemblyLinearVelocity = Vector3.new()
        v26.AssemblyAngularVelocity = Vector3.new()
        v26.Massless = true
        v26.Position = arg13.Position
        v26.CFrame = v26.CFrame * CFrame.new(0, 0, 0.75)
        local Weld = Instance.new("Weld")
        Weld.Parent = v26
        Weld.C0 = v26.CFrame:Inverse()
        Weld.C1 = v25.CFrame:Inverse()
        Weld.Part0 = v26
        Weld.Part1 = v25
        Debris:AddItem(v26, 20)
        v26.Parent = v25
    end
end

local function IsPlayerAllyShot(arg16) -- line: 257
    -- upvalues:
    --  [1] Players (copy)

    local v28 = arg16

    if v28 then
        v28 = arg16.AlliedCharacters
    end

    if not v28 then
        return false
    end

    for _, val in ipairs(v28) do
        if Players:GetPlayerFromCharacter(val) then
            return true
        end
    end

    return false
end

function CanRayPierce(arg17, arg18, arg19) -- line: 267
    -- upvalues:
    --  [1] isServer (copy)
    --  [2] raycastParams (copy)
    --  [3] t_2 (copy)
    --  [4] CheckSuppress (copy)
    --  [5] BulletHit_m (copy)

    local v29 = arg18.Instance
    local CosmeticBulletObject = arg17.RayInfo.CosmeticBulletObject
    local Settings = arg17.UserData.Settings

    if
        isServer
        and _G.HitboxFolder
        and v29:IsDescendantOf(_G.HitboxFolder)
        and arg17.UserData.Events.OnHitboxHit
    then
        arg17.UserData.Events.OnHitboxHit(v29, arg18, arg17.UserData)

        return true
    end

    if v29:IsA("Terrain") or v29:GetAttribute("BulletProof") then
        return false
    end

    if
        v29.Name == "HumanoidRootPart"
        or v29.Transparency == 1 and v29.CanCollide == false
        or CosmeticBulletObject and v29:IsDescendantOf(CosmeticBulletObject)
        or arg17.UserData.PlayerAllyShot and v29:GetAttribute("NPCOnlyBreakable")
    then
        return true
    end

    local Breakable = v29:GetAttribute("Breakable")

    if isServer and Breakable and Breakable > 0 then
        _G.SM.Misc.DamageBreakable(v29, Settings.Firing.Damage, arg17.UserData.Player)
    end

    if Breakable and Breakable - Settings.Firing.Damage <= 0 then
        return true
    end

    if Breakable and v29:GetAttribute("BreakableBlocks") then
        return false
    end

    if v29.Transparency == 1 and not arg17.UserData.ShouldHitInvisible then
        return true
    end

    local Model = v29:FindFirstAncestorWhichIsA("Model")
    local v30 = Model

    if v30 then
        v30 = Model:FindFirstChild("Humanoid")
    end

    if
        v30 and v29.Parent ~= Model
        or v30 and v30.Health <= 0
        or Model and Model:GetAttribute("BulletIgnore")
    then
        return true
    end

    local UserData_2 = arg17.UserData
    UserData_2.Hits += 1

    if not Settings.Firing.PierceSize or arg17.UserData.Hits > Settings.Firing.PierceAmount then
        return false
    end

    local v31 = if arg17.UserData.Events.CanPierce then arg17.UserData.Events.CanPierce(
        v29,
        arg17.UserData
    ) else nil

    if v31 ~= nil then
        return v31
    end

    raycastParams.FilterDescendantsInstances = { v29 }
    v31 = arg18.Position + arg19
    local raycastResult = workspace:Raycast(v31, arg18.Position - v31, raycastParams)

    if raycastResult then
        local Magnitude = (raycastResult.Position - arg18.Position).magnitude

        if table.find(t_2, v29.Material) then
            Magnitude *= 1.5
        end

        if Magnitude <= Settings.Firing.PierceSize then
            task.spawn(function() -- line: 334
                -- upvalues:
                --  [1] CosmeticBulletObject (copy)
                --  [2] CheckSuppress (ref)
                --  [3] arg18 (copy)
                --  [4] arg17 (copy)
                --  [5] v29 (copy)
                --  [6] BulletHit_m (ref)
                --  [7] arg19 (copy)
                --  [8] raycastResult (copy)

                if not CosmeticBulletObject then
                    return
                end

                CheckSuppress(arg18.Position)

                if arg17.UserData.Events.OnPierce then
                    arg17.UserData.Events.OnPierce(v29, arg18, arg17.UserData)
                end

                BulletHit_m.HitEffect(
                    v29,
                    arg18.Position,
                    arg18.Normal,
                    arg18.Material,
                    arg19
                )
                BulletHit_m.HitEffect(
                    v29,
                    raycastResult.Position,
                    raycastResult.Normal,
                    raycastResult.Material,
                    arg19
                )
            end)

            return true
        end
    end

    return false
end

function OnRayTerminated(arg20) -- line: 352
    local CosmeticBulletObject_1 = arg20.RayInfo.CosmeticBulletObject

    if CosmeticBulletObject_1 then
        if arg20.UserData.Beam then
            arg20.UserData.Beam.Enabled = false
        end

        if arg20.UserData.Trail then
            arg20.UserData.Trail.Enabled = false
        end

        if arg20.UserData.BillboardGui then
            arg20.UserData.BillboardGui.Enabled = false
        end

        if arg20.UserData.ArmedParticle then
            arg20.UserData.ArmedParticle.Enabled = false
        end

        if arg20.UserData.CosmeticBulletProvider then
            arg20.UserData.CosmeticBulletProvider:ReturnPart(CosmeticBulletObject_1)
        end
    end

    if arg20.UserData.Events.OnTerminated then
        arg20.UserData.Events.OnTerminated(arg20:GetPosition(), arg20:GetVelocity(), arg20.UserData)
    end
end

function t.Fire(
    _,
    arg22,
    arg23,
    arg24,
    arg25,
    arg26
) -- line: 373
    -- upvalues:
    --  [1] v6 (copy)
    --  [2] t_4 (copy)
    --  [3] t_1 (copy)
    --  [4] Debris (copy)
    --  [5] Eqs (copy)
    --  [6] Sounds (copy)
    --  [7] GeneralSoundGroup (copy)
    --  [8] t_5 (copy)
    --  [9] t_3 (copy)
    --  [10] v5 (copy)
    --  [11] IsPlayerAllyShot (copy)

    local Tool = arg26.Tool
    local v36 = arg26.GunModel
    local Settings_1 = arg26.Settings
    local v37 = v36

    if v37 then
        v37 = v36:FindFirstChild("WeaponRootPart")
    end

    if not v37 then
        return
    end

    v36 = Tool

    if v36 then
        v36 = Tool:FindFirstChild("GunStatus")
    end

    local Muzzle = v37:FindFirstChild("Muzzle")

    if not Muzzle then
        return
    end

    local v38 = arg26.Character and arg26.Character:FindFirstChild("HumanoidRootPart") or v37
    local raycastParams_1 = RaycastParams.new()
    raycastParams_1.IgnoreWater = true
    raycastParams_1.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams_1.FilterDescendantsInstances = {}
    raycastParams_1.CollisionGroup = "RayCasts"
    v6.RaycastParams = raycastParams_1
    local v39 = t_4[Settings_1.Firing.Projectile] or t_4.Default

    if not t_1[arg24] and not arg26.Invisible then
        t_1[arg24] = true
        task.delay(5, function() -- line: 403
            -- upvalues:
            --  [1] t_1 (ref)
            --  [2] arg24 (copy)

            t_1[arg24] = nil
        end)
        local v40 = v37.Fire:Clone()
        Debris:AddItem(v40, 5)
        v40.PlaybackSpeed = v40.PlaybackSpeed * (math.random(90, 110) / 100)
        v40.Parent = v38
        v40:Play()

        if v40:GetAttribute("Suppressed") then
            Eqs.Silenced:Clone().Parent = v40
            v40.RollOffMode = Enum.RollOffMode.InverseTapered
            v40.RollOffMaxDistance = 100
            v40.RollOffMinDistance = 10
            local Suppressed = Sounds.GunState.Suppressed
            local v41 = math.random(90, 110) / 100
            local v42 = Suppressed:Clone()
            v42.SoundGroup = GeneralSoundGroup
            v42.PlaybackSpeed = v41
            v42.Parent = v38
            v42:Play()
            Debris:AddItem(v42, 10)
        elseif not v40:GetAttribute("NoFarSound") then
            local v43 = v37.Fire:Clone()
            Debris:AddItem(v43, 5)
            v43.PlaybackSpeed = v40.PlaybackSpeed
            v43.RollOffMode = Enum.RollOffMode.InverseTapered
            v43.RollOffMaxDistance *= 2.5
            v43.RollOffMinDistance *= 2.5
            v43.Volume /= 3
            v43.Parent = v38
            Eqs.FarAway:Clone().Parent = v43
            v43:Play()
            local children_4 = Sounds.Bullet.Far:GetChildren()
            local v44 = children_4[math.random(#children_4)]
            local v45 = math.random(80, 120) / 100
            local v46 = v44:Clone()
            v46.SoundGroup = GeneralSoundGroup
            v46.PlaybackSpeed = v45
            v46.Parent = v38
            v46:Play()
            v46.Volume = 0.2
            Debris:AddItem(v46, 10)
        end

        local v47 = t_5[Settings_1.Firing.Projectile]

        if v47 then
            for _, val_1 in pairs(v47) do
                local v48 = val_1:Clone()

                if val_1:IsA("Sound") then
                    v48.Parent = v38
                    v48:Play()
                else
                    v48.Parent = v40
                end
            end
        end

        for _, val_2 in pairs(Muzzle:GetChildren()) do
            if val_2:IsA("ParticleEmitter") then
                val_2:Emit(val_2:GetAttribute("EmitCount"))
            elseif val_2:IsA("PointLight") then
                val_2.Enabled = true
                task.delay(0.1, function() -- line: 469
                    -- upvalues:
                    --  [1] val_2 (copy)

                    val_2.Enabled = false
                end)
            end
        end

        v47 = arg26.Magazine or v36:GetAttribute("Magazine")

        if Tool and v47 <= Settings_1.Firing.LowAmmo then
            local v50 = Sounds.GunState.LowAmmo:Clone()
            Debris:AddItem(v50, 5)
            v50.Volume = 5 + (1 - v47 / Settings_1.Firing.LowAmmo) * 2
            v50.Parent = v38
            v50:Play()

            if v47 == 0 then
                v50.PlaybackSpeed = 0.75
                v50.Volume *= 2
            else
                v50.PlaybackSpeed = 1
            end
        end
    end

    raycastParams_1.FilterDescendantsInstances = { arg26.Character, table.unpack(t_3) }
    v6.Acceleration = Vector3.new(0, Settings_1.Firing.Gravity or -25, 0)
    v6.MaxDistance = Settings_1.Firing.MaxRange
    local v52 = v6
    v52.CosmeticBulletProvider = not arg26.Invisible and v39 or nil
    v39 = v5:Fire(arg22, arg23 * Settings_1.Firing.MaxRange, Settings_1.Firing.Velocity, v6)
    v39.UserData.Tool = arg26.Tool
    v39.UserData.Player = arg26.Player
    v39.UserData.Replicated = arg26.Replicated
    v39.UserData.HitboxOnly = arg26.HitboxOnly
    v39.UserData.Settings = Settings_1
    v39.UserData.CosmeticBulletProvider = v6.CosmeticBulletProvider
    v39.UserData.Origin = arg22
    v39.UserData.ShouldHitInvisible = Settings_1.Firing.HitInvisible
    v39.UserData.Velocity = Settings_1.Firing.Velocity
    v39.UserData.TargetInformation = arg26.TargetInformation
    v39.UserData.Events = arg26.Events
    v39.UserData.ExtraInformation = arg26.ExtraInformation
    v39.UserData.PlayerAllyShot = IsPlayerAllyShot(arg26.ExtraInformation)
    v39.UserData.ArmingDistance = Settings_1.Firing.ArmingDistance
    v39.UserData.TraveledDistance = 0
    v39.UserData.glassHits = 0
    v39.UserData.Hits = 0
    v39.UserData.ShootID = arg24
    v39.UserData.BulletID = arg25
    local CosmeticBulletObject_2 = v39.RayInfo.CosmeticBulletObject

    if not CosmeticBulletObject_2 then
        return
    end

    if CosmeticBulletObject_2:FindFirstChild("Sound") then
        CosmeticBulletObject_2.Sound.TimePosition = 0
        CosmeticBulletObject_2.Sound:Play()
    end

    v39.UserData.BillboardGui = CosmeticBulletObject_2:FindFirstChild("BillboardGui")
    v39.UserData.Trail = CosmeticBulletObject_2:FindFirstChild("BulletTrail")
    v39.UserData.Beam = CosmeticBulletObject_2:FindFirstChild("Beam")

    if v39.UserData.Beam then
        local UserData_7 = v39.UserData
        UserData_7.BeamAt1 = CosmeticBulletObject_2:FindFirstChild("At1") or CosmeticBulletObject_2.Bullet:FindFirstChild(
            "At1"
        )
        local UserData_8 = v39.UserData
        UserData_8.BeamAt2 = CosmeticBulletObject_2:FindFirstChild("At2") or CosmeticBulletObject_2.Bullet:FindFirstChild(
            "At2"
        )
    end

    v39.UserData.ArmedSound = CosmeticBulletObject_2:FindFirstChild("ArmedSound")
    v39.UserData.ArmedParticle = CosmeticBulletObject_2:FindFirstChild("ArmedParticle")

    if v39.UserData.Beam then
        v39.UserData.Beam.Enabled = false
    end

    if v39.UserData.Trail then
        v39.UserData.Trail.Enabled = false
    end

    if v39.UserData.BillboardGui then
        v39.UserData.BillboardGui.Enabled = false
    end
end

v5.RayHit:Connect(rayHit)
v5.LengthChanged:Connect(rayUpdated)
v5.CastTerminating:Connect(OnRayTerminated)
v6.CanPierceFunction = CanRayPierce

return t
