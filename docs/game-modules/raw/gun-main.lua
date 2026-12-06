local t = { "Equip", "Fire" }
local t_1 = { "Size", "Transparency", "Color", "C0" }
local t_2 = {
    WeaponStats = {},
    LerpValues = {},
    Springs = {},
    CurrentTilt = CFrame.new(),
    AimIndex = Instance.new("NumberValue")
}
local t_3 = {
    { Name = "HideLeftArm", ID = "rbxassetid://12507680861", LoadOn = "ViewModel" },
    { Name = "Vaulting", ID = "rbxassetid://86725161834449", LoadOn = "ViewModel" },
    { Name = "CombatRoll", ID = "rbxassetid://77211800480618", LoadOn = "ViewModel" },
    { Name = "WalkCycle", ID = "rbxassetid://11062771020", LoadOn = "ViewModel" },
    { Name = "IdleCycle", ID = "rbxassetid://7391771083", LoadOn = "ViewModel" },
    { Name = "Dizzy", ID = "rbxassetid://6903314235", LoadOn = "ViewModel" },
    { Name = "DizzyAim", ID = "rbxassetid://6903439573", LoadOn = "ViewModel" }
}
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local topLeftInset = nil

local function UpdateInset() -- line: 51
    -- upvalues:
    --  [1] topLeftInset (ref)
    --  [2] GuiService (copy)

    topLeftInset = GuiService:GetGuiInset()
end

topLeftInset = GuiService:GetGuiInset()
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(UpdateInset)

repeat
    task.wait(0.1)
until ReplicatedFirst:GetAttribute("GameLoaded")

local GunStorage = ReplicatedStorage:WaitForChild("GunStorage")
local Events = GunStorage:WaitForChild("Events")
local Mods = GunStorage:WaitForChild("Mods")
local Mods_1 = ReplicatedStorage:WaitForChild("Mods")
local ScopeBlur = Lighting:WaitForChild("ScopeBlur")
local DoF = Lighting:WaitForChild("DoF")
local CurrentCamera = workspace.CurrentCamera
local Raycast_m = require(Mods_1:WaitForChild("Raycast"))
local Spring_m = require(Mods_1:WaitForChild("Spring"))
local Shared_m = require(Mods:WaitForChild("Shared"))
local Overrides_m = require(Mods:WaitForChild("Overrides"))
local BulletHandler_m = require(Mods:WaitForChild("BulletHandler"))
local Shared_m_1 = require(Mods_1:WaitForChild("StatusEffectDatabase"):WaitForChild("Shared"))
local ReducedEffects_m = require(
    ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ReducedEffects")
)
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local GunGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GunGui", 999)
local HudStatus = ReplicatedStorage:WaitForChild("HudStatus")
local Item = HudStatus:WaitForChild("Item")
local LeftAltText = Item:WaitForChild("LeftAltText")
local RightAltText = Item:WaitForChild("RightAltText")
local RightText = Item:WaitForChild("RightText")
local CenterText = Item:WaitForChild("CenterText")
local LeftText = Item:WaitForChild("LeftText")
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local tweenInfo_1 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo_2 = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo_3 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo_4 = TweenInfo.new(0.001)
t_2.LerpValues.Aim = Instance.new("NumberValue")
t_2.LerpValues.Crouch = Instance.new("NumberValue")
t_2.LerpValues.Run = Instance.new("NumberValue")
t_2.LerpValues.Equip = Instance.new("NumberValue")
t_2.JumpOffset = Instance.new("CFrameValue")
t_2.Springs.Sway = Spring_m.new(Vector3.new(0, 0, 0))
t_2.Springs.Sway.Damper = 0.35
t_2.Springs.Sway.Speed = 15
t_2.Springs.Shake = Spring_m.new(Vector3.new(0, 0, 0))
t_2.Springs.Shake.Damper = 0.15
t_2.Springs.Shake.Speed = 150
t_2.Springs.Recoil = Spring_m.new(Vector3.new(0, 0, 0))
t_2.Springs.Recoil.Damper = 0.9
t_2.Springs.Recoil.Speed = 8
t_2.Springs.WeaponKick = Spring_m.new(Vector3.new(0, 0, 0))
t_2.Springs.WeaponKick.Damper = 0.75
t_2.Springs.WeaponKick.Speed = 15
t_2.Springs.WeaponRecoil = Spring_m.new(Vector3.new(0, 0, 0))
t_2.Springs.WeaponRecoil.Damper = 0.35
t_2.Springs.WeaponRecoil.Speed = 25
local JumpOffset = t_2.JumpOffset
local tweenInfo_5 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tween = TweenService:Create(
    JumpOffset,
    tweenInfo_5,
    { Value = CFrame.Angles(-0.08726646259971647, 0, 0) }
)
local JumpOffset_1 = t_2.JumpOffset
local tweenInfo_6 = TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local tween_1 = TweenService:Create(JumpOffset_1, tweenInfo_6, { Value = CFrame.new(0, 0, 0) })
tween.Completed:Connect(function() -- line: 150
    -- upvalues:
    --  [1] tween_1 (copy)

    tween_1:Play()
end)
local Equip = t_2.LerpValues.Equip
local tweenInfo_7 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tween_2 = TweenService:Create(Equip, tweenInfo_7, { Value = 0.025 })
local Equip_1 = t_2.LerpValues.Equip
local tweenInfo_8 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tween_3 = TweenService:Create(Equip_1, tweenInfo_8, { Value = 0 })
tween_2.Completed:Connect(function() -- line: 155
    -- upvalues:
    --  [1] tween_3 (copy)

    tween_3:Play()
end)
Events:WaitForChild("Shoot").OnClientEvent:Connect(function(
    arg1,
    arg2,
    arg3,
    arg4,
    arg5
) -- line: 160
    -- upvalues:
    --  [1] BulletHandler_m (copy)

    BulletHandler_m:Fire(
        arg1,
        arg2,
        arg3,
        arg4,
        arg5
    )
end)

local function GetBlendedAimCF() -- line: 167
    -- upvalues:
    --  [1] t_2 (copy)

    if #t_2.AimPositions == 0 then
        return CFrame.identity
    end

    local clampedValue = math.clamp(math.floor(t_2.AimIndex.Value), 1, #t_2.AimPositions)
    local clampedValue_1 = math.clamp(clampedValue + 1, 1, #t_2.AimPositions)

    return t_2.AimPositions[clampedValue].WorldCFrame:Lerp(
        t_2.AimPositions[clampedValue_1].WorldCFrame,
        t_2.AimIndex.Value - clampedValue
    )
end

local _ = function(arg6, arg7, arg8) --[[ GetBobbing ]] -- line: 179
    return math.cos(tick() * arg6 * arg7) * arg8
end

local function LerpTween(
    arg9,
    arg10,
    arg11,
    arg12,
    arg13
) -- line: 183
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] TweenService (copy)

    if not t_2.LerpValues[arg9] then
        warn("[FPS]: Lerp value not found! " .. arg9)

        return
    end

    TweenService:Create(
        t_2.LerpValues[arg9],
        TweenInfo.new(
            arg11 or 0.5,
            Enum.EasingStyle[arg13 or "Quart"],
            Enum.EasingDirection[arg12 or "Out"]
        ),
        { Value = arg10 }
    ):Play()
end

local function PlaySound(arg14, arg15) -- line: 189
    -- upvalues:
    --  [1] GunStorage (copy)

    if not arg14 then
        return
    end

    local v16 = arg14:Clone()
    v16.Parent = GunStorage.Assets.Sounds

    if arg15 and arg15 > 0 then
        v16.PlaybackSpeed *= arg15
    end

    v16:Play()
    local StopAt = v16:GetAttribute("StopAt")

    if StopAt then
        repeat
        until not task.wait() or not v16 or not v16.Parent or StopAt <= v16.TimePosition or not v16.Playing
    else
        task.wait(v16.TimeLength / v16.PlaybackSpeed)
    end

    v16:Destroy()
end

local _ = function(arg16) --[[ SimplePlaySound ]] -- line: 211
    -- upvalues:
    --  [1] t_2 (copy)

    if not t_2.Sounds then
        return
    end

    local v17 = t_2.Sounds:FindFirstChild(arg16)

    if v17 then
        v17:Stop()
        v17:Play()
    end

    return v17
end

local function UpdateGunVisuals() -- line: 222
    -- upvalues:
    --  [1] t_2 (copy)

    if not t_2.Equipped then
        return
    end

    local v18 = t_2.Reloading and not t_2.Settings.Reloading.ShowBulletsInOrder and math.min(
        t_2.Ammo,
        t_2.MagazineCapacity - t_2.Magazine
    ) or t_2.Magazine

    if t_2.ForceShells then
        v18 = t_2.MagazineCapacity
    end

    for key, val in pairs(t_2.Rounds) do
        local num = tonumber(key.Name)
        local v19 = if num and v18 >= num or not num and (t_2.Magazine > 0 or t_2.ShowMagazine) then 0 else 1
        v19 = if not t_2.ShowMagazine then v19 else if not t_2.Settings.Reloading.WholeMagazine then v19 else 0

        for _, val_1 in pairs(val) do
            if val_1.Transparency ~= v19 then
                val_1.Transparency = v19
            end
        end
    end

    v18 = t_2.GunScreen

    if v18 and v18.CurrentMagazine ~= t_2.Magazine then
        v18.CurrentMagazine = t_2.Magazine

        if v18.MagazineBar then
            v18.MagazineBar.Size = UDim2.new(t_2.Magazine / t_2.MagazineCapacity, 0, 1, 0)
        end

        if v18.MagazinePercentage then
            v18.MagazinePercentage.Text = math.floor(t_2.Magazine / t_2.MagazineCapacity * 100) .. "%"
        end

        if v18.BulletCount then
            v18.BulletCount.Text = t_2.Magazine .. "/" .. t_2.MagazineCapacity
        end

        if v18.NoAmmoFrame then
            local NoAmmoFrame = v18.NoAmmoFrame
            NoAmmoFrame.Visible = t_2.Magazine <= 0
        end
    end
end

local function ChangeAnimationSpeed(arg17, arg18) -- line: 279
    -- upvalues:
    --  [1] t_2 (copy)

    for _, val_2 in pairs(t_2.LoadedAnimations) do
        if val_2.Name == arg17 and val_2.Speed ~= arg18 then
            val_2:AdjustSpeed(arg18)
        end
    end
end

local _ = function(arg19) --[[ GetAnimation ]] -- line: 290
    -- upvalues:
    --  [1] t_2 (copy)

    for _, val_3 in pairs(t_2.LoadedAnimations) do
        if val_3.Name == arg19 then
            return val_3
        end
    end
end

local function PlayAnimation(arg20, ...) -- line: 301
    -- upvalues:
    --  [1] t_2 (copy)

    for _, val_4 in pairs(t_2.LoadedAnimations) do
        if val_4.Name == arg20 then
            val_4:Play(...)
        end
    end
end

local function PlayLoopingAnimation(arg21, arg22, ...) -- line: 310
    -- upvalues:
    --  [1] t_2 (copy)

    for _, val_5 in pairs(t_2.LoadedAnimations) do
        if val_5.Name == arg21 then
            if arg22 then
                if not val_5.IsPlaying then
                    val_5:Play(...)
                end
            elseif val_5.IsPlaying then
                val_5:Stop(...)
            end
        end
    end
end

local function UpdateAmmoType() -- line: 330
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] RightAltText (copy)
    --  [3] Shared_m (copy)
    --  [4] UpdateAmmoType (copy)

    if not t_2.Equipped then
        return
    end

    RightAltText.Value = ""
    local AmmoType = t_2.GunStatus:GetAttribute("AmmoType")

    if AmmoType and t_2.Settings.AmmoTypes and #t_2.Settings.AmmoTypes > 0 then
        local v21 = t_2.Settings.AmmoTypes[AmmoType]

        if v21 then
            Shared_m.SetupFiringStats(t_2.Settings, v21)
            RightAltText.Value = v21.Name:upper()

            if v21.Mesh then
                t_2.ViewModel.Mag.Mesh.MeshId = v21.Mesh
                t_2.ServerModel.Mag.Mesh.MeshId = v21.Mesh
            end

            if v21.Texture then
                t_2.ViewModel.Mag.TextureID = v21.Texture
                t_2.ServerModel.Mag.TextureID = v21.Texture
            end
        else
            t_2.GunStatus:SetAttribute("AmmoType", 1)

            return UpdateAmmoType()
        end
    end

    if t_2.Settings.Firing.Targeting then
        t_2.Character:SetAttribute("Targeting", true)
    end
end

local function UpdateTransformingObjects() -- line: 372
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] t_1 (copy)
    --  [3] TweenService (copy)
    --  [4] tweenInfo (copy)

    local CurrentSight = t_2.GunStatus:GetAttribute("CurrentSight")
    local Aiming = t_2.Aiming

    for _, val_6 in pairs(t_2.TransformList) do
        local v23 = val_6:GetAttribute("TargetSight") or CurrentSight
        local v24 = val_6:GetAttribute("TargetAiming") or Aiming
        local v25 = if v23 == CurrentSight then if v24 ~= Aiming then false else true else false
        local attributes = val_6:GetAttributes()

        if attributes.Transformed ~= v25 then
            val_6:SetAttribute("Transformed", v25)
            local t_7 = {}

            for key_7, val_7 in pairs(attributes) do
                local v26, v27 = string.gsub(key_7, "Offset", "")
                local v28 = if v27 ~= 1 then false else true

                if not v28 then
                    v26 = key_7
                end

                if table.find(t_1, v26) then
                    v27 = attributes["Original" .. v26] or val_6[v26]

                    if not attributes["Original" .. v26] then
                        val_6:SetAttribute("Original" .. v26, val_6[v26])
                    end

                    if v28 and v25 then
                        t_7[v26] = v27 * val_7
                    else
                        local v30 = v25 and val_7 or v27
                        t_7[v26] = v30
                    end
                end
            end

            TweenService:Create(val_6, tweenInfo, t_7):Play()
        end
    end
end

local function UpdateCurrentSight() -- line: 427
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] LeftAltText (copy)
    --  [3] TweenService (copy)
    --  [4] tweenInfo_1 (copy)
    --  [5] UpdateTransformingObjects (copy)

    if not t_2.Equipped then
        return
    end

    local CurrentSight_1 = t_2.GunStatus:GetAttribute("CurrentSight")

    if #t_2.AimPositions <= 1 then
        t_2.ChosenAim = t_2.AimPositions[1]

        return
    end

    local v31 = t_2.AimPositions[CurrentSight_1] or t_2.AimPositions[1]

    if v31 then
        LeftAltText.Value = "SIGHT " .. CurrentSight_1
        t_2.Character:SetAttribute("WeaponHasMultipleSights", true)
        t_2.ChosenAim = v31
        TweenService:Create(t_2.AimIndex, tweenInfo_1, { Value = CurrentSight_1 }):Play()
        UpdateTransformingObjects()
        t_2.Aim(t_2.Aiming, nil, true)

        return
    end

    warn("[FPS]: Incorrect aim point names!")
end

local function ToggleExtraUI(arg23) -- line: 459
    for _, child in pairs(workspace.Debris.Guis:GetChildren()) do
        child.Enabled = arg23
    end

    for _, child_1 in pairs(workspace.Debris.Nav:GetChildren()) do
        if child_1:FindFirstChild("Beam") then
            child_1.Beam.Enabled = arg23
        end

        if child_1:FindFirstChild("BillboardGui") then
            child_1.BillboardGui.Enabled = arg23
        end
    end
end

local function OnHit(arg24, _, arg26) -- line: 475
    -- upvalues:
    --  [1] Events (copy)

    if arg24.Parent:FindFirstChild("Humanoid") then
        Events.Hit:FireServer(arg24, arg26.BulletID)
    end
end

local function CanPierce(_, _) -- line: 482
end

local function OnPierce(arg29, _, arg31) -- line: 486
    -- upvalues:
    --  [1] Events (copy)

    if arg29.Parent:FindFirstChild("Humanoid") then
        Events.Hit:FireServer(arg29, arg31.BulletID)
    end
end

local function BuildShotgunSpread(arg32, arg33, arg34) -- line: 493
    local t_9 = {}

    if arg33 > 1 then
        table.insert(t_9, arg32)
        local v34 = arg33 - 1

        for index = 0, v34 do
            local v35 = arg32 * CFrame.Angles(0, 0, 6.283185307179586 * (index / v34))
            table.insert(t_9, v35 * CFrame.Angles(math.rad(arg34 * 0.05), 0, 0))
        end
    end

    return t_9
end

local function FireBullet(
    arg35,
    arg36,
    arg37,
    arg38,
    arg39,
    arg40
) -- line: 524
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] Events (copy)
    --  [3] BulletHandler_m (copy)
    --  [4] OnHit (copy)
    --  [5] CanPierce (copy)
    --  [6] OnPierce (copy)

    local v37 = arg39 * CFrame.Angles(
        math.random(-arg40, arg40) / 1000,
        math.random(-arg40, arg40) / 1000,
        0
    )
    local v38 = t_2.IsFP and t_2.ViewModel or t_2.ServerModel
    local randomValue = math.random(1000, 9999)
    local v39 = t_2.Settings.Firing.Targeting
    local Shoot = Events.Shoot
    v39 = v39 and _G.Target
    Shoot:FireServer(
        arg38,
        v37,
        arg36,
        arg37,
        arg35,
        randomValue,
        v39
    )

    if t_2.Settings.Firing.ServerSide then
        return
    end

    local v40 = t_2.Settings.Firing.Targeting

    if v40 then
        v40 = table.clone(t_2.Settings.Firing.Targeting)
    end

    if v40 then
        v40.Object = _G.Target
    end

    local t_10 = {
        Tool = t_2.Tool,
        GunModel = v38,
        Character = t_2.Character,
        Settings = t_2.Settings,
        Magazine = t_2.Magazine,
        Invisible = false,
        Events = nil,
        TargetInformation = nil
    }
    local t_11 = { OnHit = OnHit, CanPierce = CanPierce, OnPierce = OnPierce }
    local v41 = BulletHandler_m
    local LookVector = v37.LookVector
    t_10.Events = t_11
    t_10.TargetInformation = v40
    v41:Fire(
        arg38,
        LookVector,
        arg35,
        randomValue,
        t_10
    )
end

local t_12 = {}

local function EjectShell() -- line: 566
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] ReducedEffects_m (copy)
    --  [3] t_12 (copy)
    --  [4] GunStorage (copy)
    --  [5] Debris (copy)

    if not t_2.Equipped then
        return
    end

    local MaxBulletShells = ReducedEffects_m.GetVideo("Max_bullet_shells")

    if MaxBulletShells <= 0 then
        return
    end

    if MaxBulletShells <= #t_12 then
        repeat
            t_12[1]:Destroy()
            table.remove(t_12, 1)
        until MaxBulletShells > #t_12 or #t_12 <= 0
    end

    local v42 = GunStorage.Assets.Shells:FindFirstChild(t_2.Settings.Firing.Shell or "")

    if not v42 then
        warn("[FPS]: Bullet shell not found! " .. t_2.Settings.Firing.Shell)

        return
    end

    local Chamber = (t_2.IsFP and t_2.ViewModel or t_2.ServerModel).WeaponRootPart:FindFirstChild(
        "Chamber"
    )

    if not Chamber then
        return
    end

    for _, val_8 in pairs(Chamber:GetChildren()) do
        val_8:Emit(val_8:GetAttribute("EmitCount"))
    end

    local v45 = v42:Clone()
    table.insert(t_12, v45)
    Debris:AddItem(v45, 30)
    v45.CollisionGroup = "DontCollideWithPlayers"
    v45.CFrame = Chamber.WorldCFrame * CFrame.new(0, 0.5, 0)
    v45.Parent = workspace.Debris.Guns
    v45.CanCollide = true
    v45.Anchored = false
    v45:ApplyImpulse(Chamber.WorldCFrame.UpVector * (v45.Mass * 40))
    local randomValue_1 = math.random(-50, 50)
    v45:ApplyAngularImpulse(
        Vector3.new(randomValue_1, math.random(-50, 50), math.random(-50, 50)) * 5E-05
    )
    task.delay(0.25, function() -- line: 606
        -- upvalues:
        --  [1] v45 (copy)

        if v45 and v45:FindFirstChild("Sound") then
            local Sound = v45.Sound
            Sound.PlaybackSpeed = Sound.PlaybackSpeed * (math.random(9, 11) / 10)
            v45.Sound:Play()
        end
    end)
end

local t_13 = {}

local function DropMagazine() -- line: 615
    -- upvalues:
    --  [1] t_13 (copy)
    --  [2] t_2 (copy)
    --  [3] Debris (copy)

    if #t_13 >= 3 then
        repeat
            t_13[1]:Destroy()
            table.remove(t_13, 1)
        until #t_13 < 3 or #t_13 <= 0
    end

    local v48 = t_2.IsFP and t_2.ViewModel or t_2.ServerModel
    local Mag = v48:FindFirstChild("Mag")
    v48 = Mag

    if v48 then
        v48 = Mag.CFrame
    end

    if v48 then
        task.wait()
        local v49 = Mag.CFrame
        local v50 = Mag:Clone()
        table.insert(t_13, v50)
        Debris:AddItem(v50, 30)
        v50.CanCollide = true
        v50.CollisionGroup = "DontCollideWithPlayers"
        v50.Parent = workspace.Debris.Guns
        v50:ApplyImpulse((v49.Position - v48.Position).Unit * 20 * v50.Mass)
    end
end

local function HandleSoundMarker(arg41, arg42, arg43) -- line: 642
    -- upvalues:
    --  [1] LocalPlayer (copy)
    --  [2] PlayLoopingAnimation (copy)
    --  [3] t_2 (copy)
    --  [4] UpdateAmmoType (copy)
    --  [5] DropMagazine (copy)
    --  [6] PlaySound (copy)

    if arg41 == "MagOut" or arg41 == "TacticalMagOut" then
        LocalPlayer:SetAttribute("LocalEmissiveClosed", true)
    elseif arg41 == "MagIn" or arg41 == "TacticalMagIn" then
        LocalPlayer:SetAttribute("LocalEmissiveClosed", nil)
    end

    if arg41 == "SlideStart" or arg41 == "SlideBack" or arg41 == "SlideIn" then
        PlayLoopingAnimation("Unchambered", false, 0)
    end

    if arg41 == "SmokeBurst" then
        local v52 = t_2.IsFP and t_2.ViewModel or t_2.ServerModel
        local v53 = v52:FindFirstChild("Barrel")

        if v53 then
            v53 = v52.Barrel:FindFirstChild("SmokeBurst")
        end

        if v53 then
            for _, val_9 in pairs(v53:GetChildren()) do
                val_9.Enabled = true
                task.delay(val_9:GetAttribute("DisableDelay") or 0, function() -- line: 663
                    -- upvalues:
                    --  [1] val_9 (copy)

                    val_9.Enabled = false
                end)
                v52 = val_9:GetAttribute("EmitCount")

                if v52 then
                    val_9:Emit(v52)
                end
            end
        end
    end

    if arg41 == "Swap" then
        UpdateAmmoType()
    end

    if arg41 == "ShowMag" then
        t_2.ShowMagazine = true
    end

    if arg41 == "DropMag" then
        DropMagazine()
    end

    if arg41 == "ShowShells" then
        t_2.ForceShells = true
    elseif arg41 == "HideShells" then
        t_2.ForceShells = false
    end

    if arg42 then
        return
    end

    PlaySound(t_2.Sounds:FindFirstChild(arg41), arg43)
end

local function GetCachedGun(arg44) -- line: 702
    -- upvalues:
    --  [1] Players (copy)
    --  [2] LocalPlayer (copy)
    --  [3] Overrides_m (copy)

    local GunCacheId = arg44:GetAttribute("GunCacheId")
    local v56 = Players:GetAttribute("PLAYER_STORAGE")
    local v57 = GunCacheId

    if v57 then
        v57 = v56

        if v57 then
            v57 = LocalPlayer:FindFirstChild(v56)
        end
    end

    v56 = v57

    if v56 then
        v56 = v57:FindFirstChild("GunCache")
    end

    v57 = v56

    if v57 then
        v57 = v56:FindFirstChild(GunCacheId)
    end

    v56 = Overrides_m.Resolve(arg44.Name, LocalPlayer.Character)
    local v58 = v57

    if v58 then
        v58 = v57:FindFirstChild(v56)
    end

    return v58, v56
end

local function IsServerModelFor(arg45, arg46) -- line: 713
    local EquipID = arg46:GetAttribute("EquipID")
    local v59 = false

    if arg45.Name == "ServerGunModel" then
        v59 = not arg45:GetAttribute("LocalStandIn")

        if v59 then
            v59 = false

            if (arg45:GetAttribute("GunCacheId") or arg45:GetAttribute("Name")) == (arg46:GetAttribute(
                "GunCacheId"
            ) or arg46.Name) then
                v59 = if EquipID ~= nil then if arg45:GetAttribute("EquipID") ~= EquipID then false else true else false
            end
        end
    end

    return v59
end

local function UsesMag(arg47) -- line: 721
    if arg47.Unchambered and arg47.Unchambered.InvisibleMagazine then
        return true
    end

    local v62 = arg47.AmmoTypes or {}

    for _, val_10 in v62 do
        if val_10.Mesh or val_10.Texture then
            return true
        end
    end

    return false
end

local function HasParts(arg48) -- line: 730
    -- upvalues:
    --  [1] UsesMag (copy)

    local Settings = arg48:FindFirstChild("Settings")

    if not Settings or not arg48:FindFirstChild("WeaponRootPart") then
        return false
    end

    return if arg48:FindFirstChild("Mag") == nil then not UsesMag(require(Settings)) else true
end

local function WaitForParts(arg49, arg50, arg51) -- line: 737
    -- upvalues:
    --  [1] HasParts (copy)

    if HasParts(arg49) then
        return true
    end

    local v66 = arg51 or arg49.Parent

    if not arg49:IsDescendantOf(game) or arg50 and arg50.Parent ~= v66 then
        return false
    end

    local thread = coroutine.running()
    local v67 = false
    local t_14 = {}
    local thread_1 = nil

    local function Finish(arg52) -- line: 744
        -- upvalues:
        --  [1] v67 (ref)
        --  [2] t_14 (copy)
        --  [3] thread_1 (ref)
        --  [4] thread (copy)

        if v67 then
            return
        end

        v67 = true

        for _, val_11 in t_14 do
            val_11:Disconnect()
        end

        if thread_1 and coroutine.running() ~= thread_1 then
            task.cancel(thread_1)
        end

        task.spawn(thread, arg52)
    end

    table.insert(t_14, arg49.ChildAdded:Connect(function() -- line: 751
        -- upvalues:
        --  [1] HasParts (ref)
        --  [2] arg49 (copy)
        --  [3] Finish (copy)

        if HasParts(arg49) then
            Finish(true)
        end
    end))
    table.insert(t_14, arg49.AncestryChanged:Connect(function() -- line: 753
        -- upvalues:
        --  [1] arg49 (copy)
        --  [2] Finish (copy)

        if not arg49:IsDescendantOf(game) then
            Finish(false)
        end
    end))
    table.insert(t_14, arg49.Destroying:Connect(function() -- line: 754
        -- upvalues:
        --  [1] Finish (copy)

        Finish(false)
    end))

    if arg50 then
        table.insert(t_14, arg50.AncestryChanged:Connect(function() -- line: 757
            -- upvalues:
            --  [1] arg50 (copy)
            --  [2] v66 (ref)
            --  [3] Finish (copy)

            if arg50.Parent ~= v66 then
                Finish(false)
            end
        end))
    end

    thread_1 = task.delay(5, Finish, false)

    return coroutine.yield()
end

local _ = function(arg53, arg54) --[[ FindServerModel ]] -- line: 763
    -- upvalues:
    --  [1] IsServerModelFor (copy)

    for _, child_2 in arg53:GetChildren() do
        if IsServerModelFor(child_2, arg54) then
            return child_2
        end
    end
end

local function ReadWeaponStatus(arg55) -- line: 770
    local GunStatus = arg55:FindFirstChild("GunStatus")

    return {
        Magazine = GunStatus:GetAttribute("Magazine"),
        MagazineCapacity = GunStatus:GetAttribute("MagazineCapacity"),
        Ammo = GunStatus:GetAttribute("Ammo")
    }
end

local function BindServerModel(arg56) -- line: 780
    -- upvalues:
    --  [1] WaitForParts (copy)
    --  [2] t_2 (copy)
    --  [3] IsServerModelFor (copy)
    --  [4] LocalPlayer (copy)
    --  [5] UpdateGunVisuals (copy)

    if not WaitForParts(arg56, t_2.Tool) then
        return
    end

    local ServerModel = t_2.ServerModel

    if
        not t_2.Equipped
        or not ServerModel
        or not ServerModel:GetAttribute("LocalStandIn")
        or not t_2.Tool
        or not IsServerModelFor(arg56, t_2.Tool)
    then
        return
    end

    if arg56:GetAttribute("Variant") ~= ServerModel:GetAttribute("Variant") then
        local Tool = t_2.Tool
        task.spawn(function() -- line: 789
            -- upvalues:
            --  [1] t_2 (ref)
            --  [2] Tool (copy)
            --  [3] LocalPlayer (ref)

            t_2.Unequip()

            if Tool and Tool.Parent == LocalPlayer.Character then
                t_2.Equip(Tool)
            end
        end)

        return
    end

    local Sounds = arg56:FindFirstChild("Sounds")

    if t_2.Sounds and Sounds then
        for _, child_3 in t_2.Sounds:GetChildren() do
            if child_3:GetAttribute("FromViewModel") then
                child_3.Parent = Sounds
            end
        end

        t_2.Sounds = Sounds
    end

    for _, val_12 in pairs(arg56:GetDescendants()) do
        if val_12:GetAttribute("ReplicatingSound") and not val_12:GetAttribute("FromViewModel") then
            val_12.Volume = 0
        end
    end

    if t_2.ServerMuzzle then
        t_2.ServerMuzzle:Destroy()
    end

    local WeaponRootPart = arg56:FindFirstChild("WeaponRootPart")
    local v70 = t_2
    local v71 = WeaponRootPart

    if v71 then
        v71 = WeaponRootPart:FindFirstChild("Muzzle")
    end

    v70.ServerMuzzle = v71

    for key_17, _ in pairs(t_2.Rounds) do
        if key_17:IsDescendantOf(ServerModel) then
            t_2.Rounds[key_17] = nil
        end
    end

    local v72 = arg56:FindFirstChild("Mag") and arg56.Mag:FindFirstChild("Bullets") or arg56:FindFirstChild(
        "Bullets"
    )

    if v72 then
        for _, val_14 in pairs(v72:GetChildren()) do
            t_2.Rounds[val_14] = val_14:GetChildren()
        end
    end

    t_2.ServerModel = arg56
    ServerModel:Destroy()
    UpdateGunVisuals()
end

local _ = function() --[[ GetItemEvents ]] -- line: 825
    -- upvalues:
    --  [1] ReplicatedStorage (copy)

    local Events_1 = ReplicatedStorage:FindFirstChild("Events")
    local v74 = Events_1

    if v74 then
        v74 = Events_1:FindFirstChild("Items")
    end

    return v74
end

local function RetryServerEquip(arg57) -- line: 831
    -- upvalues:
    --  [1] ReplicatedStorage (copy)
    --  [2] Events (copy)

    local v75

    if not arg57:GetAttribute("EquipID") then
        local Events_2 = ReplicatedStorage:FindFirstChild("Events")
        v75 = Events_2

        if v75 then
            v75 = Events_2:FindFirstChild("Items")
        end

        if v75 then
            v75.Equip:FireServer(arg57, workspace:GetServerTimeNow())
        end

        return true
    end

    local Result
    local v76
    v75, Result, v76 = pcall(Events.Equip.InvokeServer, Events.Equip)

    return not v75 or Result ~= nil or v76 ~= "BuildFailed"
end

local function FindEquipModel(arg58, arg59) -- line: 844
    local EquipID_1 = arg59:GetAttribute("EquipID")

    if EquipID_1 == nil then
        return
    end

    for _, child_4 in arg58:GetChildren() do
        if
            child_4.Name == "ServerGunModel"
            and not child_4:GetAttribute("LocalStandIn")
            and child_4:GetAttribute("EquipID") == EquipID_1
        then
            return child_4
        end
    end
end

local function WatchServerEquip(arg60, arg61, arg62) -- line: 855
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] FindEquipModel (copy)
    --  [3] HasParts (copy)
    --  [4] BindServerModel (copy)
    --  [5] RetryServerEquip (copy)
    --  [6] ReplicatedStorage (copy)

    local v78 = 0
    local v79 = 0

    local _ = function() --[[ Watching ]] -- line: 857
        -- upvalues:
        --  [1] t_2 (ref)
        --  [2] arg60 (copy)
        --  [3] arg61 (copy)
        --  [4] arg62 (copy)

        return t_2.Equipped and (if t_2.Tool ~= arg60 then false else if t_2.EquipID ~= arg61 then false else arg60.Parent == arg62)
    end

    while true do
        if not task.wait(0.5) then
            break
        end

        local v81 = t_2.Equipped and (if t_2.Tool ~= arg60 then false else if t_2.EquipID ~= arg61 then false else arg60.Parent == arg62)

        if not v81 then
            return
        end

        v81 = arg62:GetAttribute("EquippedGun")

        if v81 then
            v81 = FindEquipModel(arg62, arg60)
        end

        if v81 then
            v78 = 0
            v79 = 0

            if t_2.ServerModel:GetAttribute("LocalStandIn") then
                if not HasParts(v81) then
                    continue
                end

                BindServerModel(v81)
                continue
            end

            if v81 == t_2.ServerModel then
                continue
            end

            t_2.Unequip()

            if arg60.Parent == arg62 then
                t_2.Equip(arg60)
            end

            return
        else
            v78 += 0.5

            if not (v78 >= 1.5) then
                continue
            end

            v78 = 0
            local v82 = v79 + 1 <= 3 and RetryServerEquip(arg60)

            if not (t_2.Equipped and (if t_2.Tool ~= arg60 then false else if t_2.EquipID ~= arg61 then false else arg60.Parent == arg62)) then
                return
            end

            if v82 then
                continue
            end

            warn("[FPS]: Server never took the equip, unequipping")
            t_2.Unequip()
            local Events_3 = ReplicatedStorage:FindFirstChild("Events")
            local v84 = Events_3

            if v84 then
                v84 = Events_3:FindFirstChild("Items")
            end

            if v84 then
                v84.Unequip:FireServer()
            end

            return
        end
    end
end

local function EquipGun(arg63) -- line: 894
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] LocalPlayer (copy)
    --  [3] IsServerModelFor (copy)
    --  [4] GetCachedGun (copy)
    --  [5] HasParts (copy)
    --  [6] Shared_m (copy)
    --  [7] ReadWeaponStatus (copy)
    --  [8] WaitForParts (copy)
    --  [9] Events (copy)
    --  [10] GunStorage (copy)
    --  [11] CurrentCamera (copy)
    --  [12] t_3 (copy)
    --  [13] PlayLoopingAnimation (copy)
    --  [14] LerpTween (copy)
    --  [15] UpdateAmmoType (copy)
    --  [16] UpdateCurrentSight (copy)
    --  [17] Item (copy)
    --  [18] LeftText (copy)
    --  [19] RightText (copy)
    --  [20] CenterText (copy)
    --  [21] BindServerModel (copy)
    --  [22] WatchServerEquip (copy)
    --  [23] Shared_m_1 (copy)

    if
        t_2.Equipped
        or t_2.TryingToEquip
        or not LocalPlayer.Character
        or not arg63
        or not arg63:FindFirstChild("GunStatus")
    then
        return
    end

    local randomValue_3 = math.random(1000, 9999)
    local FastEquip = arg63:GetAttribute("FastEquip")
    t_2.TryingToEquip = true
    t_2.LastRefusal = nil
    local v85 = nil
    local v86 = nil
    local v87 = nil
    local Character = LocalPlayer.Character
    local loop_exited = false
    local v89

    for _, child_5 in Character:GetChildren() do
        if IsServerModelFor(child_5, arg63) then
            v89 = child_5
            loop_exited = true
            break
        end
    end

    if not loop_exited then
        v89 = nil
    end

    local v90, v91 = GetCachedGun(arg63)
    local Torso = Character:FindFirstChild("Torso")

    if v89 and HasParts(v89) then
        v85 = v89
        v86 = Shared_m.PrepareSettings(require(v89.Settings), arg63:FindFirstChild("Attachments"))
        v87 = ReadWeaponStatus(arg63)
    elseif v90 and Torso and WaitForParts(v90, arg63, Character) then
        v85 = v90:Clone()
        v85:SetAttribute("LocalStandIn", true)
        v85:SetAttribute("Variant", v91)
        v85.Name = "ServerGunModel"
        v85:PivotTo(Torso.CFrame)
        local Weapon = v85.WeaponRootPart:FindFirstChild("Weapon")

        if Weapon then
            Weapon.Part0 = Torso
        end

        v85.Parent = Character
        v86 = Shared_m.PrepareSettings(require(v85.Settings), arg63:FindFirstChild("Attachments"))
        v87 = ReadWeaponStatus(arg63)
    else
        local v94, v95, v96 = Events.Equip:InvokeServer()

        if not v94 then
            t_2.LastRefusal = v95
        elseif WaitForParts(v94, arg63) then
            v85 = v94
            v86 = v95
            v87 = v96
        else
            t_2.LastRefusal = "NotLoaded"
        end
    end

    t_2.TryingToEquip = false

    if not v85 then
        warn("[FPS]: Server rejected equip:", t_2.LastRefusal)

        return
    end

    t_2.ZoomRecoilModifier = 1
    t_2.LerpValues.Equip.Value = 1
    t_2.EquipID = randomValue_3
    t_2.CanFire = true
    t_2.CanAim = true
    t_2.Equipped = true
    t_2.Aiming = false
    t_2.Firing = false
    t_2.Disabled = true
    t_2.Equipping = true
    t_2.DisableRunningAnimation = true
    t_2.AimPositions = {}
    t_2.Lasers = {}
    t_2.Rounds = {}
    t_2.SightScreens = {}
    t_2.LoadedAnimations = {}
    t_2.TransformList = {}
    t_2.LastCameraCF = nil
    t_2.GunScreen = nil
    t_2.Tool = arg63
    t_2.Settings = v86
    t_2.Character = LocalPlayer.Character
    t_2.Humanoid = t_2.Character.Humanoid
    t_2.RootPart = t_2.Character.HumanoidRootPart
    t_2.ServerModel = v85
    t_2.ViewModel = GunStorage.Assets.ViewModel:Clone()
    t_2.GunStatus = arg63:WaitForChild("GunStatus", 1)
    t_2.GunAttachments = arg63:FindFirstChild("Attachments", 1)
    t_2.ServerMuzzle = v85:WaitForChild("WeaponRootPart", 1):FindFirstChild("Muzzle")
    t_2.Sounds = v85:WaitForChild("Sounds", 1)
    t_2.Ammo = v87.Ammo
    t_2.Magazine = v87.Magazine
    t_2.MagazineCapacity = v87.MagazineCapacity
    t_2.LastMagazine = v87.Magazine
    t_2.ForceMagazineSync = t_2.GunStatus:GetAttribute("ForceMagazineSync")
    t_2.MovementSpeed = t_2.RootPart.AssemblyLinearVelocity.Magnitude
    t_2.FireConditions = require(t_2.ServerModel.Settings).FireConditions
    t_2.SprintPlaying = false
    t_2.WalkCyclePlaying = false
    t_2.LeftArmHidden = false
    t_2.PlayingRoll = false
    t_2.RunningConnection = t_2.Humanoid.Running:Connect(function(speed: number) -- line: 998
        -- upvalues:
        --  [1] t_2 (ref)

        t_2.MovementSpeed = speed
    end)

    if not t_2.GunStatus:GetAttribute("Mode") then
        t_2.GunStatus:SetAttribute("Mode", 1)
    end

    if not t_2.GunStatus:GetAttribute("CurrentSight") then
        t_2.GunStatus:SetAttribute("CurrentSight", 1)
    end

    if not t_2.GunStatus:GetAttribute("AmmoType") and t_2.Settings.AmmoTypes then
        t_2.GunStatus:SetAttribute("AmmoType", 1)
    end

    local v105 = v85:Clone()
    local WeaponRootPart_1 = v105:FindFirstChild("WeaponRootPart")
    v90 = WeaponRootPart_1

    if v90 then
        v90 = WeaponRootPart_1:FindFirstChild("Equip")
    end

    v89 = WeaponRootPart_1

    if v89 then
        v89 = WeaponRootPart_1:FindFirstChild("Weapon")
    end

    if v90 then
        v90:Destroy()
    end

    if v89 then
        v89:Destroy()
    end

    for _, val_15 in pairs(CurrentCamera:GetChildren()) do
        if val_15.Name == "ViewModel" then
            val_15:Destroy()
        end
    end

    for _, val_16 in pairs(v105:GetChildren()) do
        val_16.Parent = t_2.ViewModel
    end

    local Shirt = t_2.Character:FindFirstChild("Shirt")

    if Shirt then
        t_2.ViewModel.Clothing:Destroy()
        Shirt:Clone().Parent = t_2.ViewModel
    end

    local BodyColors = t_2.Character:FindFirstChild("Body Colors")

    if BodyColors then
        BodyColors:Clone().Parent = t_2.ViewModel
    end

    t_2.ViewModel.Torso.Weapon.Part1 = t_2.ViewModel.WeaponRootPart
    t_2.ViewModel.Parent = CurrentCamera
    local t_16 = {}

    for _, val_17 in pairs(t_3) do
        table.insert(t_16, val_17)
    end

    for _, val_18 in pairs(t_2.Settings.Animations) do
        table.insert(t_16, val_18)
    end

    for _, val_19 in pairs(t_16) do
        local Animation = Instance.new("Animation")
        Animation.AnimationId = val_19.ID
        Animation.Name = val_19.Name

        if val_19.LoadOn == "ViewModel" then
            table.insert(
                t_2.LoadedAnimations,
                t_2.ViewModel.AnimationController.Animator:LoadAnimation(Animation)
            )

            if val_19.Name == "CombatRoll" then
                t_2.LoadedAnimations[#t_2.LoadedAnimations].Priority = Enum.AnimationPriority.Action4
            end
        elseif val_19.LoadOn == "Character" then
            table.insert(t_2.LoadedAnimations, t_2.Humanoid.Animator:LoadAnimation(Animation))
        else
            table.insert(t_2.LoadedAnimations, t_2.Humanoid.Animator:LoadAnimation(Animation))
            table.insert(
                t_2.LoadedAnimations,
                t_2.ViewModel.AnimationController.Animator:LoadAnimation(Animation)
            )
        end
    end

    PlayLoopingAnimation("Idle", true, 0)
    PlayLoopingAnimation("IdleCycle", true, 0.25)
    LerpTween("Equip", 0, 0.5)

    if t_2.Settings.Unchambered.PlayOnEquip and t_2.Magazine <= 0 then
        PlayLoopingAnimation("Unchambered", true, 0)
    end

    local children = GunStorage.Assets.Sounds.Equip:GetChildren()
    children[math.random(#children)]:Play()

    for _, val_20 in pairs(t_2.ViewModel.SightScreens:GetChildren()) do
        val_20.ReticleGui.Enabled = true
        local t_17 = {
            Screen = val_20,
            Reticle = val_20.ReticleGui.ClipFrame.Reticle,
            Bar = val_20.ReticleGui.ClipFrame.Reticle:FindFirstChild("Bar")
        }
        table.insert(t_2.SightScreens, t_17)
    end

    for _, val_21 in pairs(t_2.ServerModel:GetDescendants()) do
        if val_21:GetAttribute("ReplicatingSound") then
            val_21.Volume = 0
        end
    end

    for _, val_22 in pairs(t_2.ViewModel:GetDescendants()) do
        if val_22:GetAttribute("ReplicatingSound") then
            val_22:SetAttribute("FromViewModel", true)
            val_22.Parent = t_2.Sounds
        end

        if val_22:IsA("BasePart") then
            val_22.Massless = true
            val_22.CanCollide = false
            val_22.CastShadow = false
            val_22.CollisionGroup = "ViewModel"
        end

        if val_22:GetAttribute("Transform") then
            val_22:SetAttribute("Transform", nil)
            table.insert(t_2.TransformList, val_22)
        end

        if val_22:IsA("ParticleEmitter") or val_22:IsA("Beam") or val_22:IsA("Trail") then
            val_22.LocalTransparencyModifier = 0
        end

        if val_22.Name == "ExtraSound" then
            val_22:Destroy()
        end

        if val_22.Name == "GunScreen" and val_22:IsA("SurfaceGui") then
            local MagazinePercentage_1 = val_22:FindFirstChild("MagazinePercentage")
            v90 = val_22:FindFirstChild("AmmoFrame")
            v89 = v90:FindFirstChild("Bar")
            v87 = v90:FindFirstChild("BulletCount")
            v85 = v90:FindFirstChild("GunName")
            local NoAmmo = val_22:FindFirstChild("NoAmmo")

            if v85 then
                v85.Text = arg63.Name:upper()
            end

            val_22.Enabled = true
            t_2.GunScreen = {
                MagazinePercentage = MagazinePercentage_1,
                MagazineBar = v89,
                BulletCount = v87,
                NoAmmoFrame = NoAmmo,
                CurrentMagazine = -1
            }
        end

        if val_22.Name == "AimPosition" and val_22:IsA("Attachment") then
            table.insert(t_2.AimPositions, val_22)
        end

        if val_22.Name == "Laser" and val_22:IsA("Attachment") and val_22:FindFirstChild("Beam") then
            local v113 = GunStorage.Assets.Attachments.Laser.Dot:Clone()
            v113.Parent = t_2.ViewModel
            v113.Trail.Color = ColorSequence.new(_G.Settings.Attachments.Laser_color)
            v113.BillboardGui.Frame.BackgroundColor3 = _G.Settings.Attachments.Laser_color
            local Motor6D = Instance.new("Motor6D")
            Motor6D.Parent = v113
            Motor6D.Part1 = v113
            Motor6D.Part0 = val_22.Parent
            local Beam = val_22.Beam
            local Attachment1 = Beam.Attachment1
            v113.FullBeam.Attachment0 = Beam.Attachment0
            v113.BeamTrail.Attachment0 = Beam.Attachment0
            v113.BeamTrail.Color = ColorSequence.new(_G.Settings.Attachments.Laser_color)
            v113.FullBeam.Color = ColorSequence.new(_G.Settings.Attachments.Laser_color)
            table.insert(
                t_2.Lasers,
                { Origin = val_22, Target = Attachment1, Dot = v113, Motor = Motor6D, Beam = Beam }
            )
        end
    end

    local v114 = t_2.ViewModel:FindFirstChild("Mag") and t_2.ViewModel.Mag:FindFirstChild("Bullets") or t_2.ViewModel:FindFirstChild(
        "Bullets"
    )
    local v115 = t_2.ServerModel:FindFirstChild("Mag") and t_2.ServerModel.Mag:FindFirstChild(
        "Bullets"
    ) or t_2.ServerModel:FindFirstChild("Bullets")

    if v114 then
        for _, val_23 in pairs(v114:GetChildren()) do
            t_2.Rounds[val_23] = val_23:GetChildren()
        end

        for _, val_24 in pairs(v115:GetChildren()) do
            t_2.Rounds[val_24] = val_24:GetChildren()
        end
    end

    table.sort(t_2.AimPositions, function(arg65, arg66) -- line: 1221
        return arg65:GetAttribute("Order") < arg66:GetAttribute("Order") and true
    end)
    UpdateAmmoType()
    UpdateCurrentSight()
    Item.Active.Value = true
    LeftText.Value = arg63.Name:upper()
    RightText.Value = t_2.Settings.Modes[t_2.GunStatus:GetAttribute("Mode")].Name:upper()
    CenterText.Value = ""

    if t_2.ServerModel:GetAttribute("LocalStandIn") then
        function v115() --[[ TryBind ]] -- line: 1235
            -- upvalues:
            --  [1] Character (copy)
            --  [2] arg63 (copy)
            --  [3] IsServerModelFor (ref)
            --  [4] BindServerModel (ref)

            local v121 = arg63
            local loop_exited_1 = false
            local v122

            for _, child_6 in Character:GetChildren() do
                if IsServerModelFor(child_6, v121) then
                    v122 = child_6
                    loop_exited_1 = true
                    break
                end
            end

            if not loop_exited_1 then
                v122 = nil
            end

            if v122 then
                task.spawn(BindServerModel, v122)
            end
        end

        local _ = {}
        t_2.ServerModelConnections = {
            Character.ChildAdded:Connect(function(child_8: Instance) -- line: 1241
                -- upvalues:
                --  [1] IsServerModelFor (ref)
                --  [2] arg63 (copy)
                --  [3] BindServerModel (ref)

                if IsServerModelFor(child_8, arg63) then
                    task.spawn(BindServerModel, child_8)
                end
            end),
            arg63:GetAttributeChangedSignal("EquipID"):Connect(v115)
        }
        local loop_exited_2 = false

        for _, child_7 in Character:GetChildren() do
            if IsServerModelFor(child_7, arg63) then
                v114 = child_7
                loop_exited_2 = true
                break
            end
        end

        if not loop_exited_2 then
            v114 = nil
        end

        if v114 then
            task.spawn(BindServerModel, v114)
        end
    end

    task.spawn(WatchServerEquip, arg63, randomValue_3, Character)
    local v124 = v86.EquipDuration or 1
    v86 = (t_2.Settings.Firing.EquipSpeed or 1) * (Shared_m_1.GetScaledStats(_G.CharacterStates).EquipSpeed or 1)
    v124 = if v86 == 0 then v124 else v124 / v86

    if FastEquip then
        PlayLoopingAnimation("Run", true, 0.1)
        PlayLoopingAnimation("Idle", false, 0.1)
        task.delay(0.1, function() -- line: 1265
            -- upvalues:
            --  [1] t_2 (ref)

            t_2.SprintPlaying = true
        end)
    else
        PlayLoopingAnimation(
            "Equip",
            true,
            0.05,
            nil,
            v86
        )
    end

    local v126 = if not FastEquip then v124 else 0.2
    task.wait(v126)

    if t_2.EquipID ~= randomValue_3 then
        return
    end

    t_2.DisableRunningAnimation = false
    t_2.FireCooldown = false
    t_2.Chambering = false
    t_2.Equipping = false
    t_2.Disabled = false
end

function t_2.Equip(arg68) -- line: 1283
    -- upvalues:
    --  [1] EquipGun (copy)
    --  [2] t_2 (copy)

    local Success, Result_1 = xpcall(EquipGun, debug.traceback, arg68)

    if Success then
        return
    end

    t_2.TryingToEquip = false
    warn("[FPS]: Equip failed:", Result_1)

    if t_2.Equipped then
        t_2.Unequip()
    end
end

function t_2.Unequip() -- line: 1291
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] LocalPlayer (copy)
    --  [3] GunStorage (copy)
    --  [4] HudStatus (copy)
    --  [5] Item (copy)
    --  [6] RightAltText (copy)
    --  [7] LeftAltText (copy)

    if t_2.TryingToEquip then
        repeat
            task.wait(0.025)
        until not t_2.TryingToEquip
    end

    if not t_2.Equipped then
        return
    end

    if t_2.Firing then
        t_2.Fire(false)
    end

    if t_2.Aiming then
        t_2.Aim(false)
    end

    if t_2.Reloading then
        local Reload = t_2.Reload
        task.spawn(Reload, false)
    end

    if t_2.Inspecting then
        local Inspect = t_2.Inspect
        task.spawn(Inspect, false)
    end

    t_2.Equipped = false
    t_2.ConfirmProjectileType = "Cancel"
    LocalPlayer:SetAttribute("LocalEmissiveClosed", nil)
    GunStorage.Events.Unequip:FireServer()
    t_2.Character:SetAttribute("Reloading", false)
    t_2.Character:SetAttribute("Aiming", false)
    t_2.Character:SetAttribute("AimingMovementSpeed", nil)
    t_2.Character:SetAttribute("ReloadingMovementSpeed", nil)
    t_2.Character:SetAttribute("WeaponHasMultipleSights", nil)
    t_2.Character:SetAttribute("Targeting", nil)
    HudStatus.Crosshair.Active.Value = false
    HudStatus.Reloading:SetAttribute("CannotReload", nil)
    HudStatus.Crosshair.Disabled.Value = false
    Item.Active.Value = false
    RightAltText.Value = ""
    LeftAltText.Value = ""
    local LoadedAnimations_4 = t_2.LoadedAnimations

    for _, val_25 in pairs(LoadedAnimations_4) do
        val_25:Stop()
        val_25:Destroy()
    end

    if t_2.RunningConnection then
        t_2.RunningConnection:Disconnect()
    end

    if t_2.ServerModelConnections then
        for _, val_26 in t_2.ServerModelConnections, nil do
            val_26:Disconnect()
        end

        t_2.ServerModelConnections = nil
    end

    local ServerMuzzle = t_2.ServerMuzzle
    local v142 = t_2.ServerModel

    if v142 then
        v142 = t_2.ServerModel:FindFirstChild("WeaponRootPart")
    end

    t_2.ServerMuzzle = nil

    if ServerMuzzle and v142 and ServerMuzzle.Parent ~= v142 then
        pcall(function() -- line: 1342
            -- upvalues:
            --  [1] ServerMuzzle (copy)
            --  [2] v142 (copy)

            ServerMuzzle.Parent = v142
        end)
    end

    if t_2.ViewModel then
        t_2.ViewModel:Destroy()
    end

    if t_2.ServerModel and t_2.ServerModel:GetAttribute("LocalStandIn") then
        t_2.ServerModel:Destroy()

        return
    end

    if t_2.Sounds then
        for _, child_9 in t_2.Sounds:GetChildren() do
            if child_9:GetAttribute("FromViewModel") then
                child_9:Destroy()
            end
        end
    end
end

local v143 = 0

function t_2.Fire(arg69) -- line: 1364
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] v143 (ref)
    --  [3] ReplicatedStorage (copy)
    --  [4] GunStorage (copy)
    --  [5] PlayLoopingAnimation (copy)
    --  [6] LocalPlayer (copy)
    --  [7] Shared_m_1 (copy)
    --  [8] Events (copy)
    --  [9] PlayAnimation (copy)
    --  [10] TweenService (copy)
    --  [11] tweenInfo_3 (copy)
    --  [12] EjectShell (copy)
    --  [13] CurrentCamera (copy)
    --  [14] mouse (copy)
    --  [15] BuildShotgunSpread (copy)
    --  [16] FireBullet (copy)

    if arg69 ~= nil then
        t_2.HoldingFire = arg69
    end

    if arg69 and t_2.SelectingProjectileType then
        t_2.ConfirmProjectileType = true

        return
    end

    if arg69 and t_2.Reloading then
        if _G.Settings and _G.Settings.Gameplay and _G.Settings.Gameplay.Click_to_cancel_reload then
            t_2.Reload(false)

            return
        end

        if t_2.PlayerReload and not _G.AutoShootFiring and os.clock() - v143 >= 5 then
            v143 = os.clock()
            ReplicatedStorage.Notify:Fire("Double tap reload to cancel", "Warning", nil, 1.5)
        end

        return
    end

    if arg69 and t_2.Inspecting then
        t_2.Inspect(false)
    end

    if
        not t_2.HoldingFire
        or not t_2.Equipped
        or not t_2.CanFire
        or t_2.Firing
        or t_2.Disabled
        or t_2.Reloading
        or t_2.FireCooldown
        or t_2.SprintPlaying
        or t_2.DisableFiring
        or _G.CharacterStates.Sprinting
        or _G.CharacterStates.Stunned
    then
        return
    end

    if t_2.Magazine <= 0 then
        if not GunStorage.Assets.Sounds.GunState.EmptyGunSound.Playing then
            GunStorage.Assets.Sounds.GunState.EmptyGunSound:Play()
        end

        if t_2.Ammo > 0 and _G.Settings.Gameplay.Reload_on_empty then
            t_2.Reload(true)
        end

        return
    end

    if arg69 then
        PlayLoopingAnimation("Equip", false, 0.25)
    end

    if t_2.FireConditions then
        local v144 = t_2.FireConditions(LocalPlayer)

        if v144 ~= true then
            if typeof(v144) == "string" then
                ReplicatedStorage.Notify:Fire(v144, "Warning")
            end

            return
        end
    end

    t_2.Firing = true
    t_2.FireCooldown = true
    t_2.Character:SetAttribute("RotateChar", true)
    local randomValue_4 = math.random(1000, 9999)
    t_2.FireID = randomValue_4
    local Mode = t_2.GunStatus:GetAttribute("Mode")
    local v145 = t_2.Settings.Modes[Mode]
    local v146 = t_2.GunStatus:GetAttribute("AmmoType")
    local v147 = Shared_m_1.GetScaledStats(_G.CharacterStates)

    if v145 then
        local v148 = false

        if v145.Prepare.Enabled then
            local loop_exited_3 = false
            local v149

            for _, val_27 in pairs(t_2.LoadedAnimations) do
                if val_27.Name == "Prepare" then
                    v149 = val_27
                    loop_exited_3 = true
                    break
                end
            end

            if not loop_exited_3 then
                v149 = nil
            end

            if v149 then
                t_2.Character:SetAttribute("GunPreparing", true)
                Events.Prepare:FireServer(true)
                local v150 = t_2.Settings.Firing.PrepareSpeed or 1

                if v147.PrepareSpeed then
                    v150 *= v147.PrepareSpeed
                end

                local v151 = v145.Prepare.Speed * v150
                PlayAnimation("Prepare", nil, nil, v151)

                if not t_2.Sounds then
                    v150 = nil
                else
                    local Prepare = t_2.Sounds:FindFirstChild("Prepare")

                    if Prepare then
                        Prepare:Stop()
                        Prepare:Play()
                    end

                    v150 = Prepare
                end

                for _, val_28 in pairs(t_2.SightScreens) do
                    if val_28.Bar then
                        TweenService:Create(
                            val_28.Bar.Gradient,
                            TweenInfo.new(
                                v149.Length / v151,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.Out
                            ),
                            { Offset = Vector2.new() }
                        ):Play()
                    end
                end

                repeat
                    task.wait()
                until not v149.IsPlaying or not t_2.HoldingFire

                if t_2.Equipped then
                    for _, val_29 in pairs(t_2.SightScreens) do
                        if val_29.Bar then
                            local t_22 = { Offset = Vector2.new(0, 1) }
                            TweenService:Create(val_29.Bar.Gradient, tweenInfo_3, t_22):Play()
                        end
                    end
                end

                t_2.Character:SetAttribute("GunPreparing", false)

                if not t_2.HoldingFire then
                    if v150 then
                        v150:Stop()
                    end

                    Events.Prepare:FireServer(false)

                    if t_2.Sounds then
                        local PrepareCancel = t_2.Sounds:FindFirstChild("PrepareCancel")

                        if PrepareCancel then
                            PrepareCancel:Stop()
                            PrepareCancel:Play()
                        end
                    end

                    PlayLoopingAnimation("Prepare", false)
                    v148 = true
                end
            else
                warn("[FPS]: Prepare animation not found!")
            end
        end

        local New_1
        local v169

        for _ = 1, v145.Burst.Rounds do
            if v148 or t_2.Magazine <= 0 then
                break
            end

            local randomValue_5 = math.random(1000, 9999)
            local v155 = t_2
            v155.Magazine -= 1
            LocalPlayer:SetAttribute("LocalShotClock", os.clock())

            if not t_2.ReduceAimSway then
                PlayAnimation("Fire")
            end

            if v145.EjectShell and not v145.Chamber.Enabled then
                EjectShell()
            end

            if t_2.Magazine <= 0 then
                PlayLoopingAnimation("Unchambered", true)
            end

            local v157 = if not t_2.Aiming then t_2.Settings.Firing.Kickback else if t_2.ReduceAimSway then t_2.Settings.Firing.Kickback else t_2.Settings.Firing.AimedKickback or t_2.Settings.Firing.Kickback
            local v158 = t_2.Settings.Firing.Recoil
            local v159 = t_2.Settings.Firing.Drift or 1
            local range = NumberRange.new(math.max(v158.Min, 1), (math.max(v158.Max, 1)))
            local v161 = math.random(range.Min, range.Max) / 1000
            local v162 = math.random(-range.Max, range.Max) / 1000 * v159 * 0.05
            v158 = Vector3.new(v161, v162, math.random(-range.Max, range.Max) / 1000 * 0.6) * 5

            if t_2.HarderHandling then
                v158 *= 1.5
            end

            v158 = if _G.CurrentInputType == "Gamepad" then v158 * 0.75 else if _G.CurrentInputType ~= "Mobile" then v158 else v158 * 0.75
            v158 = if not t_2.IsFP then v158 else if not _G.CharacterStates.Crouching then v158 else v158 * 0.96

            if _G.CharacterStates.SpeedBoost then
                v158 *= 1.5
            end

            v158 *= t_2.ZoomRecoilModifier
            local v163 = Shared_m_1.GetScaledStats(_G.CharacterStates)

            if v163.RecoilReduction then
                v158 *= 1 - v163.RecoilReduction
            end

            t_2.Springs.Recoil:Impulse(v158 * 5)
            t_2.Springs.WeaponRecoil:Impulse(v158 * v157)
            t_2.Springs.Shake:Impulse(
                Vector3.new(t_2.Settings.Firing.InstantRecoil, 0, t_2.Settings.Firing.Shake) * 5
            )
            t_2.Springs.WeaponKick:Impulse((Vector3.new(0, 0, v158.X * 5)))
            ReplicatedStorage.Haptics:Fire(t_2.Settings.Firing.Kickback, Enum.VibrationMotor.Large)
            v158 = t_2.Character

            if v158 then
                v158 = t_2.Character:FindFirstChild("Head")
            end

            if not v158 then
                return
            end

            local v167 = t_2.IsFP and CurrentCamera.CFrame.Position or v158.Position

            if t_2.IsFP then
                v158 = CurrentCamera.CFrame

                if not v158 then
                    New_1 = CFrame.new
                    v169 = LocalPlayer:GetAttribute("MousePosition") or mouse.Hit.Position
                    v158 = New_1(v167, v169)
                end
            else
                New_1 = CFrame.new
                v169 = LocalPlayer:GetAttribute("MousePosition") or mouse.Hit.Position
                v158 = New_1(v167, v169)
            end

            v157 = math.max(t_2.WeaponStats.Spread, 0.1)
            local v170 = BuildShotgunSpread(v158, v145.Rounds, v157)
            local v172 = t_2.Settings.Firing.OverrideRounds or v145.Rounds

            for index_2 = 1, v172 do
                local v175 = FireBullet
                v175(
                    randomValue_5,
                    Mode,
                    v146,
                    v167,
                    v170[index_2] or v158,
                    v170[index_2] and v157 * 0.1 or v157
                )
            end

            if v145.Chamber.Enabled then
                local loop_exited_4 = false

                for _, val_30 in pairs(t_2.LoadedAnimations) do
                    if val_30.Name == "Chamber" then
                        v170 = val_30
                        loop_exited_4 = true
                        break
                    end
                end

                if not loop_exited_4 then
                    v170 = nil
                end

                if v170 then
                    v158 = t_2.ChosenAim:GetAttribute("UnscopeToChamber")
                    v167 = t_2.Sounds:FindFirstChild("Chamber")

                    repeat
                        task.wait()
                    until not t_2.Aiming or not v158

                    t_2.Chambering = v158
                    task.wait(0.25)
                    PlayLoopingAnimation("Fire", false, 0.05)

                    if not t_2.Equipped then
                        return
                    end

                    v158 = t_2.Settings.Firing.ChamberSpeed or 1

                    if v163.ChamberSpeed then
                        v158 *= math.max(v163.ChamberSpeed, 0.1)
                    end

                    PlayAnimation("Chamber", nil, nil, v145.Chamber.Speed * v158)

                    if v167 then
                        v167:Play()
                    end

                    if v145.EjectShell then
                        task.delay(v145.ShellDelay, EjectShell)
                    end

                    v170.Stopped:Wait()
                    t_2.Chambering = false
                else
                    warn("[FPS]: Chamber animation not found!")
                end
            end

            if v145.Burst.Rounds > 1 then
                task.wait(60 / v145.Burst.RPM)
            end
        end

        if not v145.Automatic and _G.CurrentInputType ~= "Mobile" then
            t_2.HoldingFire = false
        end
    end

    task.delay(5, function() -- line: 1623
        -- upvalues:
        --  [1] randomValue_4 (copy)
        --  [2] t_2 (ref)

        if randomValue_4 == t_2.FireID then
            t_2.Character:SetAttribute("RotateChar", false)
        end
    end)
    v146 = t_2.Settings.Firing.RPM or 1
    v146 = if not v147.FireRate then v146 else v146 * v147.FireRate
    task.wait(60 / (v145.RPM * v146))
    t_2.Firing = false
    t_2.FireCooldown = false
end

local _ = function() --[[ NotifyElectrifiedReload ]] -- line: 1641
    -- upvalues:
    --  [1] ReplicatedStorage (copy)

    ReplicatedStorage.Notify:Fire("Can't reload while electrified", "Warning", nil, 1.5)
end

local v178 = 0

function t_2.ReloadPressed() -- line: 1651
    -- upvalues:
    --  [1] v178 (ref)
    --  [2] t_2 (copy)

    local clockTime = os.clock()
    local v179 = clockTime - v178 <= 0.4
    v178 = clockTime

    if t_2.Reloading then
        if
            _G.Settings and _G.Settings.Gameplay and _G.Settings.Gameplay.Click_to_cancel_reload
            or clockTime - (t_2.ReloadStartedAt or 0) < 0.5
        then
            v178 = 0

            return
        end

        if v179 then
            v178 = 0
            t_2.Reload(false)
        end

        return
    end

    v178 = 0
    t_2.Reload(true, true)
end

function t_2.Reload(arg70, arg71) -- line: 1669
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] HudStatus (copy)
    --  [3] PlayLoopingAnimation (copy)
    --  [4] TweenService (copy)
    --  [5] tweenInfo_4 (copy)
    --  [6] Events (copy)
    --  [7] ReplicatedStorage (copy)
    --  [8] Shared_m_1 (copy)
    --  [9] LerpTween (copy)
    --  [10] HandleSoundMarker (copy)
    --  [11] PlayAnimation (copy)
    --  [12] LocalPlayer (copy)

    if not t_2.Equipped then
        return
    end

    if not arg70 then
        if t_2.CancelReload or not t_2.Reloading then
            return
        end

        t_2.DisableFiring = true
        t_2.CancelReload = true
        HudStatus.Reloading.Cancelled.Value = true
        PlayLoopingAnimation("Reload", false, 0.1)
        PlayLoopingAnimation("TacticalReload", false, 0.1)
        TweenService:Create(
            HudStatus.Reloading.Progress,
            tweenInfo_4,
            { Value = HudStatus.Reloading.Progress.Value }
        ):Play()
        Events.Reload:InvokeServer(true)
        task.wait(0.5)
        t_2.DisableFiring = false

        return
    end

    if arg70 and t_2.Inspecting then
        t_2.Inspect(false)
    end

    if
        t_2.Reloading
        or t_2.Disabled
        or t_2.Firing
        or t_2.Magazine >= t_2.MagazineCapacity
        or t_2.Ammo <= 0
    then
        return
    end

    if _G.CharacterStates.Electrified then
        ReplicatedStorage.Notify:Fire("Can't reload while electrified", "Warning", nil, 1.5)

        return
    end

    local v181 = if t_2.Magazine > 0 then t_2.Settings.Reloading.TacticalLenght else false
    local v182 = if not v181 then "Reload" else "TacticalReload"
    local loop_exited_5 = false
    local v183

    for _, val_31 in pairs(t_2.LoadedAnimations) do
        if val_31.Name == v182 then
            v183 = val_31
            loop_exited_5 = true
            break
        end
    end

    if not loop_exited_5 then
        v183 = nil
    end

    if not v183 then
        return
    end

    local RoundsPerReload = t_2.Settings.Reloading.RoundsPerReload
    local WholeMagazine = t_2.Settings.Reloading.WholeMagazine
    local v184 = v181 and t_2.Settings.Reloading.TacticalSpeed or t_2.Settings.Reloading.Speed
    v181 = t_2.Magazine
    local v185 = 1
    local v186 = t_2.Settings.Firing.ReloadSpeed or 1

    if v186 then
        v184 *= v186
        v185 *= v186
    end

    local v187 = Shared_m_1.GetScaledStats(_G.CharacterStates)

    if v187.ReloadSpeed then
        v184 *= v187.ReloadSpeed
        v185 *= v187.ReloadSpeed
    end

    t_2.Reloading = true
    t_2.ReloadStartedAt = os.clock()
    local v189 = t_2
    v189.PlayerReload = arg71 == true
    t_2.CancelReload = false
    t_2.AmmoPickupReload = false
    t_2.ShowMagazine = false
    HudStatus.Reloading.Active.Value = true
    HudStatus.Reloading.Cancelled.Value = false
    t_2.Character:SetAttribute("Reloading", true)
    t_2.Character:SetAttribute("ReloadingMovementSpeed", t_2.Settings.Firing.ReloadingMovementSpeed)
    v187 = if WholeMagazine then 0 else math.min(t_2.MagazineCapacity, t_2.Magazine) / t_2.MagazineCapacity
    TweenService:Create(HudStatus.Reloading.Progress, tweenInfo_4, { Value = v187 }):Play()
    PlayLoopingAnimation("Fire", false, 0.05)
    PlayLoopingAnimation("Chamber", false, 0.05)
    PlayLoopingAnimation("ReloadStart", false, 0.05)
    PlayLoopingAnimation("ReloadIdle", false, 0.05)
    PlayLoopingAnimation("ReloadEnd", false, 0.05)
    PlayLoopingAnimation("ReloadChamber", false, 0.05)

    if t_2.OneHanded then
        LerpTween("Equip", 1, 0.5)
    end

    local loop_exited_6 = false

    for _, val_32 in pairs(t_2.LoadedAnimations) do
        if val_32.Name == "ReloadStart" then
            v187 = val_32
            loop_exited_6 = true
            break
        end
    end

    if not loop_exited_6 then
        v187 = nil
    end

    local v192

    if v187 then
        local t_25 = {}

        for _, val_33 in pairs(t_2.Settings.Reloading.Markers) do
            v192 = nil
            v192 = v187:GetMarkerReachedSignal(val_33):Connect(function() -- line: 1768
                -- upvalues:
                --  [1] v192 (ref)
                --  [2] HandleSoundMarker (ref)
                --  [3] val_33 (copy)
                --  [4] v185 (ref)

                v192:Disconnect()
                HandleSoundMarker(val_33, nil, v185)
            end)
            table.insert(t_25, v192)
        end

        PlayAnimation(v187.Name, nil, nil, v185)
        v187.Stopped:Wait()

        for _, val_34 in pairs(t_25) do
            if val_34 then
                val_34:Disconnect()
            end
        end
    end

    PlayLoopingAnimation("ReloadIdle", true)
    v187 = {}
    local val_35

    repeat
        if
            not task.wait()
            or not (t_2.Magazine < t_2.MagazineCapacity)
            or not t_2.Reloading
            or not t_2.Equipped
            or t_2.CancelReload
            or not Events.Reload:InvokeServer()
            or not (t_2.Magazine < t_2.MagazineCapacity)
            or not t_2.Reloading
            or not t_2.Equipped
            or t_2.CancelReload
        then
            break
        end

        local v195 = PlayAnimation
        v192 = if not t_2.OneHanded then 1 else 0.75
        v195(v182, nil, nil, v184 * v192)

        for _, val_35 in pairs(t_2.Settings.Reloading.Markers) do
            v192 = nil
            v192 = v183:GetMarkerReachedSignal(val_35):Connect(function() -- line: 1807
                -- upvalues:
                --  [1] v192 (ref)
                --  [2] HandleSoundMarker (ref)
                --  [3] val_35 (copy)
                --  [4] Events (ref)

                v192:Disconnect()
                HandleSoundMarker(val_35, true)
                Events.Action:FireServer(val_35)
            end)
            table.insert(v187, v192)
        end

        local v201 = t_2.OneHanded and v183.Length / 0.75 or v183.Length / v184

        if WholeMagazine then
            val_35 = v201
            v192 = Enum.EasingStyle.Linear
            local v202 = TweenService
            local Progress = HudStatus.Reloading.Progress
            local tweenInfo_11 = TweenInfo.new(val_35, v192)
            val_35 = { Value = 1 }
            v202:Create(Progress, tweenInfo_11, val_35):Play()
        else
            val_35 = t_2.Magazine
            local v203 = math.min(t_2.MagazineCapacity, val_35 + RoundsPerReload) / t_2.MagazineCapacity
            val_35 = TweenInfo.new
            v192 = v201
            local v204 = TweenService
            local Progress_1 = HudStatus.Reloading.Progress
            val_35 = val_35(v192, Enum.EasingStyle.Linear)
            v192 = { Value = v203 }
            v204:Create(Progress_1, val_35, v192):Play()
        end

        repeat
            task.wait()
        until not v183 or not v183.IsPlaying

        for _, val_36 in pairs(v187) do
            if val_36 then
                val_36:Disconnect()
            end
        end
    until WholeMagazine

    LerpTween("Equip", 0, 0.5)
    PlayLoopingAnimation("ReloadIdle", false)
    t_2.Character:SetAttribute("Reloading", false)
    t_2.Character:SetAttribute("ReloadingMovementSpeed", nil)

    if v181 <= 0 then
        if t_2.Magazine ~= v181 then
            local loop_exited_7 = false

            for _, val_37 in pairs(t_2.LoadedAnimations) do
                if val_37.Name == "ReloadChamber" then
                    v187 = val_37
                    loop_exited_7 = true
                    break
                end
            end

            if not loop_exited_7 then
                v187 = nil
            end

            if not v187 then
                local loop_exited_8 = false

                for _, val_38 in pairs(t_2.LoadedAnimations) do
                    if val_38.Name == "ReloadEnd" then
                        v187 = val_38
                        loop_exited_8 = true
                        break
                    end
                end

                if not loop_exited_8 then
                    v187 = nil
                end
            end
        else
            local loop_exited_9 = false

            for _, val_39 in pairs(t_2.LoadedAnimations) do
                if val_39.Name == "ReloadEnd" then
                    v187 = val_39
                    loop_exited_9 = true
                    break
                end
            end

            if not loop_exited_9 then
                v187 = nil
            end
        end
    else
        local loop_exited_10 = false

        for _, val_40 in pairs(t_2.LoadedAnimations) do
            if val_40.Name == "ReloadEnd" then
                v187 = val_40
                loop_exited_10 = true
                break
            end
        end

        if not loop_exited_10 then
            v187 = nil
        end
    end

    if v187 and t_2.Equipped and not t_2.AmmoPickupReload then
        v184 = {}
        local v205

        for _, val_41 in pairs(t_2.Settings.Reloading.Markers) do
            v205 = nil
            v205 = v187:GetMarkerReachedSignal(val_41):Connect(function() -- line: 1855
                -- upvalues:
                --  [1] v205 (ref)
                --  [2] HandleSoundMarker (ref)
                --  [3] val_41 (copy)
                --  [4] v185 (ref)

                v205:Disconnect()
                HandleSoundMarker(val_41, nil, v185)
            end)
            table.insert(v184, v205)
        end

        PlayAnimation(v187.Name, nil, nil, v185)
        task.wait(0.5)

        for _, val_42 in pairs(v184) do
            if val_42 then
                val_42:Disconnect()
            end
        end
    end

    t_2.Reloading = false
    t_2.CancelReload = false
    t_2.AmmoPickupReload = false
    LocalPlayer:SetAttribute("LocalEmissiveClosed", nil)
    t_2.ShowMagazine = false
    t_2.ForceShells = false
    HudStatus.Reloading.Active.Value = false
    HudStatus.Reloading.Cancelled.Value = false
end

function t_2.Aim(arg72, arg73, arg74) -- line: 1883
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] LocalPlayer (copy)
    --  [3] ReplicatedStorage (copy)
    --  [4] ToggleExtraUI (copy)
    --  [5] PlayLoopingAnimation (copy)
    --  [6] tweenInfo_1 (copy)
    --  [7] Shared_m_1 (copy)
    --  [8] UpdateTransformingObjects (copy)
    --  [9] LerpTween (copy)
    --  [10] TweenService (copy)
    --  [11] GunGui (copy)
    --  [12] UserInputService (copy)
    --  [13] CurrentCamera (copy)
    --  [14] GunStorage (copy)

    if arg73 ~= nil then
        t_2.HoldingAim = arg73
    end

    if not t_2.Equipped or not t_2.CanAim then
        return
    end

    local ChosenAim = t_2.ChosenAim
    local v207 = ChosenAim and ChosenAim:GetAttribute("Zoom") or 1.4
    local Aiming_1 = t_2.Aiming

    if not ChosenAim then
        return
    end

    if not t_2.IsFP and not LocalPlayer:GetAttribute("MouseLocked") then
        arg72 = false
    elseif not t_2.IsFP and v207 > 3 and arg72 then
        ReplicatedStorage.Notify:Fire("CAN'T TPS AIM WITH THIS SIGHT", "Warning")
        arg72 = false
    end

    if t_2.Reloading or _G.CharacterStates.Sliding then
        arg72 = false
    end

    if t_2.ChosenAim:GetAttribute("CannotAim") then
        arg72 = false

        if arg73 then
            ReplicatedStorage.Notify:Fire("CAN'T AIM", "Warning")
        end
    end

    if t_2.Chambering then
        arg72 = false
    end

    if t_2.Disabled then
        arg72 = false
    end

    if arg72 == Aiming_1 and not arg74 then
        return
    end

    if arg72 and t_2.Inspecting then
        t_2.Inspect(false)
    end

    local randomValue_6 = math.random(1000, 9999)
    t_2.AimID = randomValue_6
    t_2.Aiming = arg72
    t_2.Character:SetAttribute("Aiming", arg72)
    t_2.Character:SetAttribute(
        "AimingMovementSpeed",
        arg72 and t_2.Settings.Firing.AimingMovementSpeed or nil
    )
    ToggleExtraUI(not arg72)
    PlayLoopingAnimation("IdleCycle", not arg72, 0.1)
    local v209 = 70 / v207
    v207 = math.min(1, v209 / 70) * _G.Settings.Gameplay.Aim_sensitivity
    local v210 = ChosenAim:GetAttribute("Speed")
    local v211 = ChosenAim:GetAttribute("ScreenShadow") or 0.8

    if not v210 then
        v210 = tweenInfo_1.Time
    end

    local v212 = Shared_m_1.GetScaledStats(_G.CharacterStates)
    v210 = if not v212.AimSpeed then v210 else if v212.AimSpeed == 0 then v210 else v210 / v212.AimSpeed
    local v213 = t_2.Settings.Firing.AimSpeed or 1

    if v213 ~= 0 then
        v210 /= v213
    end

    local v214 = if v210 == tweenInfo_1.Time then tweenInfo_1 else TweenInfo.new(
        v210,
        tweenInfo_1.EasingStyle,
        tweenInfo_1.EasingDirection
    ) or tweenInfo_1
    local v215 = t_2
    local v216 = arg72 and math.clamp(v209 / 70 * 2.5, 0.5, 1) or 1
    v215.ZoomRecoilModifier = v216
    v216 = arg72
    local v217 = t_2

    if v216 then
        v216 = ChosenAim:GetAttribute("Blur")
    end

    v217.EnableScopeBlur = v216
    local v218 = t_2
    v216 = arg72 and v209 < 15
    v218.ReduceAimSway = v216
    t_2.AimWithCrosshair = ChosenAim:GetAttribute("ShowCrosshair")
    t_2.FinishedAiming = false
    UpdateTransformingObjects()

    if arg72 then
        LerpTween("Aim", 1, v210)
        PlayLoopingAnimation("Aim", true, v210)
        TweenService:Create(GunGui.ScreenEffects.Aim, v214, { ImageTransparency = v211 }):Play()
        TweenService:Create(UserInputService, v214, { MouseDeltaSensitivity = v207 }):Play()
        TweenService:Create(CurrentCamera, v214, { FieldOfView = v209 }):Play()

        if t_2.ViewModel:FindFirstChild("Lens") then
            TweenService:Create(t_2.ViewModel.Lens, v214, { Transparency = 1 }):Play()
        end

        if Aiming_1 == false then
            GunStorage.Assets.Sounds.Aim.AimDown:Play()
            GunStorage.Assets.Sounds.Aim.AimDownMove:Play()
        end

        task.delay(v210 / 2, function() -- line: 2001
            -- upvalues:
            --  [1] randomValue_6 (copy)
            --  [2] t_2 (ref)
            --  [3] v209 (copy)
            --  [4] GunStorage (ref)

            if randomValue_6 == t_2.AimID and t_2.Aiming then
                if v209 < 10 then
                    GunStorage.Assets.Sounds.GunState.Scope:Play()
                end

                t_2.FinishedAiming = true
            end
        end)

        return
    end

    LerpTween("Aim", 0, v210)
    PlayLoopingAnimation("Aim", false, v210)
    TweenService:Create(GunGui.ScreenEffects.Aim, v214, { ImageTransparency = 1 }):Play()
    TweenService:Create(
        UserInputService,
        v214,
        { MouseDeltaSensitivity = _G.Settings.Gameplay.Sensitivity }
    ):Play()

    if t_2.ViewModel:FindFirstChild("Lens") then
        TweenService:Create(t_2.ViewModel.Lens, v214, { Transparency = 0 }):Play()
    end

    if Aiming_1 == true then
        GunStorage.Assets.Sounds.Aim.AimUp:Play()
        GunStorage.Assets.Sounds.Aim.AimUpMove:Play()
    end
end

function t_2.Inspect(arg75) -- line: 2035
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] PlayLoopingAnimation (copy)
    --  [3] GunStorage (copy)
    --  [4] HandleSoundMarker (copy)
    --  [5] LocalPlayer (copy)

    if not arg75 or t_2.Inspecting then
        t_2.Inspecting = false
        PlayLoopingAnimation("Inspect", false, 0.15)

        for _, val_43 in pairs(GunStorage.Assets.Sounds:GetChildren()) do
            if val_43:IsA("Sound") then
                val_43:Stop()
            end
        end

        return
    end

    if
        not t_2.Equipped
        or t_2.Firing
        or t_2.Aiming
        or t_2.Disabled
        or t_2.Reloading
        or t_2.HoldingFire
    then
        return
    end

    if arg75 then
        PlayLoopingAnimation("Equip", false, 0.25)
    end

    local LoadedAnimations_5 = t_2.LoadedAnimations
    local loop_exited_11 = false
    local v223

    for _, val_44 in pairs(LoadedAnimations_5) do
        if val_44.Name == "Inspect" then
            v223 = val_44
            loop_exited_11 = true
            break
        end
    end

    if not loop_exited_11 then
        v223 = nil
    end

    if v223 then
        t_2.Inspecting = true
        PlayLoopingAnimation(
            "Inspect",
            true,
            0.1,
            nil,
            t_2.Settings.Inspecting.Speed
        )
        local t_30 = {}
        local v226 = nil
        local children_1 = GunStorage.Assets.Sounds.Inspect:GetChildren()
        local Move = v223:GetMarkerReachedSignal("Move"):Connect(function() -- line: 2073
            -- upvalues:
            --  [1] children_1 (copy)
            --  [2] v226 (ref)

            local v227 = nil

            for _ = 1, 10 do
                v227 = children_1[math.random(#children_1)]

                if v227 ~= v226 then
                    break
                end
            end

            v226 = v227
            v227.PlaybackSpeed = math.random(9, 11) / 10
            v227:Play()
        end)
        table.insert(t_30, Move)
        local v229

        for _, val_45 in pairs(t_2.Settings.Inspecting.Markers) do
            v229 = nil
            v229 = v223:GetMarkerReachedSignal(val_45):Connect(function() -- line: 2092
                -- upvalues:
                --  [1] v229 (ref)
                --  [2] HandleSoundMarker (ref)
                --  [3] val_45 (copy)

                v229:Disconnect()
                HandleSoundMarker(val_45)
            end)
            table.insert(t_30, v229)
        end

        v223.Stopped:Wait()

        for _, val_46 in pairs(t_30) do
            if val_46 then
                val_46:Disconnect()
            end
        end

        t_2.Inspecting = false
        LocalPlayer:SetAttribute("LocalEmissiveClosed", nil)
    end
end

function t_2.ChangeSight() -- line: 2113
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] GunStorage (copy)
    --  [3] UpdateCurrentSight (copy)

    if not t_2.Equipped or t_2.Disabled or t_2.Reloading or t_2.Inspecting then
        return
    end

    local CurrentSight_2 = t_2.GunStatus:GetAttribute("CurrentSight")

    if #t_2.AimPositions <= 0 then
        return
    end

    if t_2.AimPositions[CurrentSight_2 + 1] then
        t_2.GunStatus:SetAttribute("CurrentSight", CurrentSight_2 + 1)
    else
        t_2.GunStatus:SetAttribute("CurrentSight", 1)
    end

    GunStorage.Assets.Sounds.GunState.ChangeSight:Play()
    UpdateCurrentSight()
end

function t_2.ChangeMode() -- line: 2140
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] GunStorage (copy)
    --  [3] tween_2 (copy)
    --  [4] RightText (copy)

    if not t_2.Equipped or t_2.Firing or t_2.Disabled or t_2.Reloading or t_2.Inspecting then
        return
    end

    if #t_2.Settings.Modes > 1 then
        t_2.Disabled = true
        local v232 = t_2.GunStatus:GetAttribute("Mode")
        GunStorage.Assets.Sounds.GunState.ChangeMode:Play()

        if v232 + 1 > #t_2.Settings.Modes then
            v232 = 1
            t_2.GunStatus:SetAttribute("Mode", 1)
        else
            v232 += 1
            t_2.GunStatus:SetAttribute("Mode", v232)
        end

        tween_2:Play()
        RightText.Value = t_2.Settings.Modes[v232].Name:upper()
        task.wait(0.25)
        t_2.Disabled = false
    end
end

function t_2.ChangeProjectileMode() -- line: 2178
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] GunStorage (copy)
    --  [3] RightAltText (copy)
    --  [4] ReplicatedStorage (copy)
    --  [5] PlayLoopingAnimation (copy)
    --  [6] UpdateAmmoType (copy)
    --  [7] HandleSoundMarker (copy)

    if
        t_2.Disabled and not t_2.SelectingProjectileType
        or not t_2.Equipped
        or t_2.Firing
        or t_2.Reloading
        or t_2.Inspecting
        or not t_2.Settings.AmmoTypes
        or #t_2.Settings.AmmoTypes <= 1
        or not t_2.GunStatus:GetAttribute("AmmoType")
    then
        return
    end

    t_2.Disabled = true
    local v234 = t_2.GunStatus:GetAttribute("AmmoType")
    GunStorage.Assets.Sounds.GunState.ChangeProjectileMode:Play()
    local AmmoTypes_1 = t_2.Settings.AmmoTypes

    if v234 + 1 > #AmmoTypes_1 then
        v234 = 1
        t_2.GunStatus:SetAttribute("AmmoType", v234)
    else
        v234 += 1
        t_2.GunStatus:SetAttribute("AmmoType", v234)
    end

    if not t_2.SelectingProjectileType then
        local AmmoTypes_2 = t_2.Settings.AmmoTypes
        RightAltText.Value = AmmoTypes_2[v234].Name:upper()
    else
        RightAltText.Value = "[" .. t_2.Settings.AmmoTypes[v234].Name:upper() .. "]"
    end

    local LoadedAnimations_6 = t_2.LoadedAnimations
    local loop_exited_12 = false
    local v243

    for _, val_47 in pairs(LoadedAnimations_6) do
        if val_47.Name == "Swap" then
            v243 = val_47
            loop_exited_12 = true
            break
        end
    end

    if not loop_exited_12 then
        v243 = nil
    end

    if t_2.Magazine > 0 and v243 then
        if not t_2.SelectingProjectileType then
            t_2.SelectingProjectileType = true
            t_2.ConfirmProjectileType = false
            ReplicatedStorage.Notify:Fire("LEFT CLICK TO CONFIRM", "Information", true)
            RightAltText.Value = "[" .. t_2.Settings.AmmoTypes[v234].Name:upper() .. "]"

            repeat
            until not task.wait() or t_2.ConfirmProjectileType

            if t_2.Equipped then
                local v249 = RightAltText
                local v250 = t_2.Settings.AmmoTypes[t_2.GunStatus:GetAttribute("AmmoType")].Name:upper()
                v249.Value = v250
            end

            t_2.SelectingProjectileType = false
            ReplicatedStorage.Notify:Fire(nil, nil, false)

            if t_2.ConfirmProjectileType == "Cancel" then
                return
            end

            t_2.Swapping = true

            if v243 then
                PlayLoopingAnimation(
                    "Swap",
                    true,
                    0,
                    nil,
                    t_2.Settings.Swaping.Speed
                )
                local t_31 = {}
                local v254 = nil
                local children_2 = GunStorage.Assets.Sounds.Inspect:GetChildren()
                local Move_1 = v243:GetMarkerReachedSignal("Move"):Connect(function() -- line: 2258
                    -- upvalues:
                    --  [1] children_2 (copy)
                    --  [2] v254 (ref)

                    local v255 = nil

                    for _ = 1, 10 do
                        v255 = children_2[math.random(#children_2)]

                        if v255 ~= v254 then
                            break
                        end
                    end

                    v254 = v255
                    v255.PlaybackSpeed = math.random(9, 11) / 10
                    v255:Play()
                end)
                table.insert(t_31, Move_1)
                local Swap = v243:GetMarkerReachedSignal("Swap"):Connect(function() -- line: 2272
                    -- upvalues:
                    --  [1] UpdateAmmoType (ref)

                    UpdateAmmoType()
                end)
                table.insert(t_31, Swap)

                if t_2.Settings.Swaping.Markers then
                    local v259

                    for _, val_48 in pairs(t_2.Settings.Swaping.Markers) do
                        v259 = nil
                        v259 = v243:GetMarkerReachedSignal(val_48):Connect(function() -- line: 2282
                            -- upvalues:
                            --  [1] v259 (ref)
                            --  [2] HandleSoundMarker (ref)
                            --  [3] val_48 (copy)

                            v259:Disconnect()
                            HandleSoundMarker(val_48)
                        end)
                        table.insert(t_31, v259)
                    end
                end

                v243.Stopped:Wait()

                for _, val_49 in pairs(t_31) do
                    if val_49 then
                        val_49:Disconnect()
                    end
                end
            end

            t_2.Swapping = false
        end
    else
        UpdateAmmoType()
    end

    task.wait(0.25)

    if not t_2.SelectingProjectileType and not t_2.Swapping then
        t_2.Disabled = false
    end
end

function t_2.SteppedUpdate(_) -- line: 2313
    -- upvalues:
    --  [1] t_2 (copy)
    --  [2] CurrentCamera (copy)
    --  [3] Raycast_m (copy)

    if not t_2.Equipped then
        return
    end

    local v264 = CurrentCamera.CFrame

    for _, val_50 in pairs(t_2.SightScreens) do
        local v267 = val_50.Screen.CFrame:PointToObjectSpace(v264.Position) / val_50.Screen.Size / (val_50.Screen:GetAttribute(
            "Modifier"
        ) or 1.5)
        val_50.Reticle.Position = UDim2.new(0.5 + v267.X, 0, 0.5 - v267.Y, 0)
    end

    for _, val_51 in pairs(t_2.Lasers) do
        if t_2.IsFP then
            local v268 = Raycast_m.CastRay(
                val_51.Origin.WorldPosition,
                val_51.Origin.WorldCFrame.LookVector * 80,
                { Transparency = 1 }
            )
            local v269 = v268 and (val_51.Origin.WorldPosition - v268.Position).Magnitude or 80
            val_51.Motor.Transform = CFrame.new(val_51.Origin.CFrame.LookVector * (v269 * 0.9))
            val_51.Target.CFrame = val_51.Origin.CFrame * CFrame.new(
                -val_51.Origin.CFrame.LookVector * math.min(v269, 2)
            )

            if not v268 and val_51.DotVisible then
                val_51.DotVisible = false
                val_51.Dot.BillboardGui.Enabled = false
                val_51.Dot.Trail.Enabled = false
            elseif v268 and not val_51.DotVisible then
                val_51.DotVisible = true
                val_51.Dot.BillboardGui.Enabled = true
                val_51.Dot.Trail.Enabled = true
            end
        end
    end

    local MoveDirection = t_2.Humanoid.MoveDirection
    local RootHip = t_2.ViewModel.HumanoidRootPart["Root Hip"]
    local v274 = t_2.ViewModel.HumanoidRootPart.CFrame:VectorToObjectSpace(MoveDirection) * (if t_2.Aiming then 0.05 else 0.5)
    local v275 = MoveDirection.Magnitude > 0.1 and CFrame.Angles(-v274.Z * 0.1, -v274.X * 0.1, 0) or CFrame.new()
    t_2.CurrentTilt = t_2.CurrentTilt:Lerp(v275, 0.1)
    RootHip.Transform *= t_2.CurrentTilt
end

function t_2.RenderSteppedUpdate(arg77) -- line: 2362
    -- upvalues:
    --  [1] GunGui (copy)
    --  [2] UserInputService (copy)
    --  [3] topLeftInset (ref)
    --  [4] mouse (copy)
    --  [5] t_2 (copy)
    --  [6] HudStatus (copy)
    --  [7] PlayLoopingAnimation (copy)
    --  [8] LerpTween (copy)
    --  [9] Events (copy)
    --  [10] UpdateGunVisuals (copy)
    --  [11] ReplicatedStorage (copy)
    --  [12] TweenService (copy)
    --  [13] tweenInfo_2 (copy)
    --  [14] t (copy)
    --  [15] ChangeAnimationSpeed (copy)
    --  [16] PlayAnimation (copy)
    --  [17] Shared_m_1 (copy)
    --  [18] CurrentCamera (copy)
    --  [19] DoF (copy)
    --  [20] ScopeBlur (copy)
    --  [21] CenterText (copy)
    --  [22] tween (copy)
    --  [23] GunStorage (copy)
    --  [24] GetBlendedAimCF (copy)

    arg77 = math.min(arg77, 0.03)
    local FollowMouse = GunGui.FollowMouse
    local v277 = if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then if _G.CurrentInputType ~= "Gamepad" then if _G.CurrentInputType ~= "Mobile" then UDim2.new(
        0,
        mouse.X,
        0,
        mouse.Y
    ) else UDim2.new(0.5, 0, 0.5, -topLeftInset.Y / 2) or UDim2.new(0, mouse.X, 0, mouse.Y) else UDim2.new(
        0.5,
        0,
        0.5,
        -topLeftInset.Y / 2
    ) or (if _G.CurrentInputType ~= "Mobile" then UDim2.new(0, mouse.X, 0, mouse.Y) else UDim2.new(
        0.5,
        0,
        0.5,
        -topLeftInset.Y / 2
    ) or UDim2.new(0, mouse.X, 0, mouse.Y)) else if _G.CurrentInputType ~= "Mobile" then UDim2.new(
        0,
        mouse.X,
        0,
        mouse.Y
    ) else UDim2.new(0.5, 0, 0.5, -topLeftInset.Y / 2) or UDim2.new(0, mouse.X, 0, mouse.Y)
    FollowMouse.Position = v277

    if not t_2.Equipped then
        return
    end

    local Active = HudStatus.Crosshair.Active
    v277 = t_2.Equipped

    if v277 then
        v277 = t_2.Settings.ShowCrosshair
    end

    Active.Value = v277
    local v278 = HudStatus.Crosshair.Disabled
    v277 = t_2.Disabled or t_2.SprintPlaying
    v278.Value = v277
    v278 = t_2.Magazine <= 0 and not t_2.Reloading and (t_2.Ammo <= 0 or _G.CharacterStates.Electrified ~= nil)

    if (if HudStatus.Reloading:GetAttribute("CannotReload") ~= true then false else true) ~= v278 then
        HudStatus.Reloading:SetAttribute("CannotReload", v278 or nil)
    end

    if not t_2.Character.Parent or not t_2.Humanoid or t_2.Humanoid.Health <= 0 then
        t_2.Unequip()

        return
    end

    v278 = tick()
    local v280 = UserInputService:GetMouseDelta() * 0.5
    local Falling = _G.CharacterStates.Falling
    local AssemblyLinearVelocity = t_2.RootPart.AssemblyLinearVelocity
    local Magnitude = AssemblyLinearVelocity.Magnitude
    t_2.IsFP = _G.CharacterStates.InFirstPerson
    local v281 = t_2
    v281.OneHanded = not t_2.Character:FindFirstChild("Left Arm") or t_2.Character["Left Arm"]:GetAttribute(
        "BrokenBone"
    ) or _G.CharacterStates.ZL
    t_2.HarderHandling = t_2.OneHanded
    local v283 = t_2
    v283.MagazineCapacity = t_2.GunStatus:GetAttribute("MagazineCapacity") or t_2.MagazineCapacity
    local Magazine = t_2.GunStatus:GetAttribute("Magazine")
    local ForceMagazineSync = t_2.GunStatus:GetAttribute("ForceMagazineSync")

    if t_2.ForceMagazineSync ~= ForceMagazineSync then
        t_2.ForceMagazineSync = ForceMagazineSync
        local num_1 = tonumber(string.match(ForceMagazineSync or "", "^[^:]+:(.+)$"))

        if num_1 then
            t_2.LastMagazine = num_1
            t_2.Magazine = num_1
            PlayLoopingAnimation("Unchambered", num_1 <= 0, 0.25)

            if t_2.Reloading then
                if string.sub(ForceMagazineSync, 1, 11) == "AmmoPickup-" then
                    t_2.AmmoPickupReload = true
                    t_2.CancelReload = true
                    t_2.Reloading = false

                    for _, val_52 in pairs(
                        {
                            "Reload",
                            "TacticalReload",
                            "ReloadStart",
                            "ReloadIdle",
                            "ReloadEnd",
                            "ReloadChamber"
                        }
                    ) do
                        PlayLoopingAnimation(val_52, false, 0.05)
                    end

                    t_2.Character:SetAttribute("Reloading", false)
                    t_2.Character:SetAttribute("ReloadingMovementSpeed", nil)
                    t_2.ShowMagazine = false
                    HudStatus.Reloading.Active.Value = false
                    HudStatus.Reloading.Cancelled.Value = false
                    LerpTween("Equip", 0, 0.05)
                    task.spawn(function() -- line: 2425
                        -- upvalues:
                        --  [1] Events (ref)

                        Events.Reload:InvokeServer(true)
                    end)
                end
            end
        end
    elseif Magazine > t_2.LastMagazine then
        t_2.LastMagazine = Magazine
        t_2.Magazine = Magazine
        PlayLoopingAnimation("Unchambered", false, 0.25)
    end

    t_2.LastMagazine = Magazine
    local Ammo = t_2.GunStatus:GetAttribute("Ammo")

    if t_2.Ammo ~= Ammo then
        t_2.Ammo = Ammo
    end

    UpdateGunVisuals()

    if _G.CharacterStates.Electrified and t_2.Reloading and not t_2.CancelReload then
        ReplicatedStorage.Notify:Fire("Can't reload while electrified", "Warning", nil, 1.5)
        t_2.Reload(false)
    end

    if if _G.CharacterStates.Crouching then not t_2.Inspecting and not t_2.Reloading and not t_2.Equipping else t_2.Aiming and not t_2.Inspecting and not t_2.Reloading and not t_2.Equipping then
        if not t_2.CrouchTweened then
            t_2.CrouchTweened = true
            TweenService:Create(t_2.LerpValues.Crouch, tweenInfo_2, { Value = 1 }):Play()
        end
    elseif t_2.CrouchTweened then
        t_2.CrouchTweened = false
        TweenService:Create(t_2.LerpValues.Crouch, tweenInfo_2, { Value = 0 }):Play()
    end

    if
        _G.CharacterStates.Sprinting
        and not t_2.DisableRunningAnimation
        and not t_2.Inspecting
        and not t_2.Reloading
        and not t_2.Swapping
    then
        if not t_2.SprintPlaying then
            t_2.SprintPlaying = true
            PlayLoopingAnimation("Run", true, 0.2)
            PlayLoopingAnimation("Idle", false, 0.2)

            for _, val_53 in ipairs(t) do
                PlayLoopingAnimation(val_53, false, 0.2)
            end
        end

        local v296 = t_2.MovementSpeed
        local v297 = ChangeAnimationSpeed
        local v298 = v296 / 25
        v296 = if not Falling then 1 else 0
        v297("Run", v298 * v296)
    elseif t_2.SprintPlaying then
        t_2.SprintPlaying = false
        PlayLoopingAnimation("Run", false, 0.2)
        PlayLoopingAnimation("Idle", true, 0.2)
    end

    if
        _G.CharacterStates.Sprinting
        and not t_2.DisableRunningAnimation
        and not t_2.Inspecting
        and not t_2.Reloading
        and not t_2.Swapping
    then
        if not t_2.RunTweened then
            t_2.RunTweened = true
            TweenService:Create(t_2.LerpValues.Run, tweenInfo_2, { Value = 1 }):Play()
        end
    elseif t_2.RunTweened then
        t_2.RunTweened = false
        TweenService:Create(t_2.LerpValues.Run, tweenInfo_2, { Value = 0 }):Play()
    end

    if t_2.MovementSpeed > 0 and not t_2.Aiming and not t_2.SprintPlaying then
        if not t_2.WalkCyclePlaying then
            t_2.WalkCyclePlaying = true
            PlayLoopingAnimation("WalkCycle", true, 0.5)
        end

        local v299 = t_2.MovementSpeed
        local v300 = ChangeAnimationSpeed
        local v301 = v299 / 16
        v299 = if not Falling then 1 else 0
        v300("WalkCycle", v301 * v299)
    elseif t_2.WalkCyclePlaying then
        t_2.WalkCyclePlaying = false
        PlayLoopingAnimation("WalkCycle", false, 0.25)
    end

    if t_2.OneHanded then
        if not t_2.LeftArmHidden then
            t_2.LeftArmHidden = true
            PlayLoopingAnimation("HideLeftArm", true, 0.1)
        end
    elseif t_2.LeftArmHidden then
        t_2.LeftArmHidden = false
        PlayLoopingAnimation("HideLeftArm", false, 0.1)
    end

    if _G.CharacterStates.Vaulting and not t_2.PlayingVaulting then
        t_2.PlayingVaulting = true
        PlayLoopingAnimation("Vaulting", true, 0.1)
        task.delay(0.1, function() -- line: 2510
            -- upvalues:
            --  [1] t_2 (ref)

            t_2.PlayingVaulting = false
        end)
    end

    if _G.CharacterStates.CombatRollDirection then
        if not t_2.PlayingRoll then
            t_2.PlayingRoll = true
            PlayAnimation("CombatRoll", 0.1, nil, 2)
        end
    else
        t_2.PlayingRoll = false
    end

    local v302

    if t_2.Settings.Unchambered.InvisibleMagazine then
        local Mag_1 = t_2.ViewModel.Mag
        v302 = if t_2.Magazine > 0 then 0 else if not t_2.ShowMagazine then 1 else 0
        Mag_1.Transparency = v302
        local Mag_2 = t_2.ServerModel.Mag
        v302 = if t_2.Magazine > 0 then 0 else if not t_2.ShowMagazine then 1 else 0
        Mag_2.Transparency = v302
    end

    local Position = t_2.Springs.Sway.Position
    local Position_1 = t_2.Springs.Shake.Position
    local Position_2 = t_2.Springs.Recoil.Position
    v302 = t_2.Springs.WeaponKick.Position
    local Position_3 = t_2.Springs.WeaponRecoil.Position
    local v304 = Position_2 - (t_2.PreviousRecoil or Vector3.new(0, 0, 0))
    local v305 = Position_1 - (t_2.PreviousShake or Vector3.new(0, 0, 0))
    t_2.PreviousRecoil = Position_2
    t_2.PreviousShake = Position_1
    local v306 = t_2.Aiming and t_2.FinishedAiming and t_2.Settings.Firing.AimedSpread or t_2.Settings.Firing.Spread
    v306 = if not t_2.Aiming then v306 + v302.Z * 350 else if t_2.IsFP then v306 else v306 + v302.Z * 350

    if not t_2.IsFP then
        v306 = (v306 + 15) * 1.5
    end

    v306 += Magnitude
    v306 *= 1 - (Shared_m_1.GetScaledStats(_G.CharacterStates).SpreadReduction or 0)
    t_2.WeaponStats.Spread = v306
    local v307 = CurrentCamera
    local v308 = v307.CFrame
    local Angles_2 = CFrame.Angles
    Angles_2 = Angles_2(v304.X * (if not (v304.X < 0) then 1 else 0.25), v304.Y, v304.Z * 2)
    v307.CFrame = v308 * (Angles_2 * CFrame.Angles(v305.X, v305.Y, v305.Z))
    local v310 = DoF
    v308 = t_2.IsFP and v302.Z * 3 or 0
    v310.NearIntensity = v308
    local v311 = ScopeBlur
    v308 = t_2.EnableScopeBlur and t_2.FinishedAiming and Magnitude + v280.Magnitude or 0
    v311.Size = v308
    local v312 = CenterText

    if t_2.Magazine > 10000 then
        v308 = "INF"
    else
        local Magazine_1
        local v313

        if t_2.Settings.Reloading.Disabled then
            v308 = t_2.Magazine

            if not v308 then
                Magazine_1 = t_2.Magazine
                v313 = if not (t_2.Ammo > 10000) then t_2.Ammo else "INF"
                v308 = Magazine_1 .. " / " .. v313
            end
        else
            Magazine_1 = t_2.Magazine
            v313 = if not (t_2.Ammo > 10000) then t_2.Ammo else "INF"
            v308 = Magazine_1 .. " / " .. v313
        end
    end

    v312.Value = v308
    HudStatus.Crosshair.Gap.Value = v306
    local Visible = HudStatus.Crosshair.Visible
    v308 = if t_2.IsFP then t_2.AimWithCrosshair or not t_2.Aiming else true
    Visible.Value = v308
    t_2.Aim(t_2.HoldingAim)

    if t_2.HoldingFire then
        task.spawn(t_2.Fire)
    end

    if t_2.ServerMuzzle then
        local WeaponRootPart_2

        if t_2.IsFP then
            WeaponRootPart_2 = t_2.ViewModel:FindFirstChild("WeaponRootPart")

            if not WeaponRootPart_2 then
                WeaponRootPart_2 = t_2.ServerModel:FindFirstChild("WeaponRootPart")
            end
        else
            WeaponRootPart_2 = t_2.ServerModel:FindFirstChild("WeaponRootPart")
        end

        if t_2.ServerMuzzle.Parent ~= WeaponRootPart_2 then
            local ServerMuzzle_1 = t_2.ServerMuzzle

            if not pcall(function() -- line: 2583
                -- upvalues:
                --  [1] ServerMuzzle_1 (copy)
                --  [2] WeaponRootPart_2 (copy)

                ServerMuzzle_1.Parent = WeaponRootPart_2
            end) then
                t_2.ServerMuzzle = nil
            end
        end
    end

    if t_2.IsFP then
        if _G.CharacterStates.Dizzy then
            v306 = if t_2.Aiming then "Aiming" else "Normal"

            if v306 ~= t_2.DizzyAnimationTarget then
                t_2.DizzyAnimationTarget = v306
                PlayLoopingAnimation("Dizzy", not t_2.Aiming, 0.25)
                PlayLoopingAnimation("DizzyAim", t_2.Aiming, 0.25)
            end
        elseif t_2.DizzyAnimationTarget then
            t_2.DizzyAnimationTarget = false
            PlayLoopingAnimation("Dizzy", false, 0.25)
            PlayLoopingAnimation("DizzyAim", false, 0.25)
        end

        if t_2.Aiming and t_2.MovementSpeed > 0 then
            local v315 = math.cos(v278 * t_2.MovementSpeed) * 0.005
            local Sway = t_2.Springs.Sway
            local vec3_1 = Vector3.new(
                v315,
                -math.abs(math.sin(v278 * t_2.MovementSpeed) * 0.005 / 1.5),
                v315
            )
            Sway:Impulse(vec3_1 * math.clamp(t_2.MovementSpeed, 0, 1) * 60 * arg77)
        end

        if Falling and not _G.CharacterStates.ZL then
            t_2.Falling = true
            local v318 = math.cos(v278 * 3) * (if t_2.Aiming then 0.001 else 0.0025)
            local Y = AssemblyLinearVelocity.Y
            local Sway_1 = t_2.Springs.Sway
            local clampedValue_2 = math.clamp(Y, -0.0025, 0.001)
            local v320 = Vector3.new(v318, clampedValue_2 * (if t_2.Aiming then 1 else 1.5), v318) * math.min(
                math.abs(Y) * 0.25,
                25
            ) * 60 * arg77
            Sway_1:Impulse(v320)
        elseif t_2.Falling then
            t_2.Falling = false
            t_2.MovementSpeed = t_2.RootPart.AssemblyLinearVelocity.Magnitude
            tween:Play()
        end

        local v321 = if not t_2.Aiming then 0.05 else 0.01
        local v322 = if not t_2.Aiming then 0.005 else 0.0025

        if t_2.ReduceAimSway then
            v321 *= 0.25
            v322 *= 0.5
        end

        local clampedValue_3 = math.clamp(v280.x * v322, -v321, v321)
        local clampedValue_6 = math.clamp(v280.y * v322, -v321, v321)
        t_2.Springs.Sway:Impulse(Vector3.new(clampedValue_3, clampedValue_6) * 60 * arg77)

        if t_2.ReduceAimSway then
            Position_3 /= 3
        end

        local v326 = CurrentCamera.CFrame
        local v327 = t_2.ChosenAim:GetAttribute("Distance") or 3
        local v328 = v326 * (CFrame.new(-Position.x * v327, Position.y * v327, 0) * CFrame.Angles(
            -Position.y,
            -Position.x,
            0
        ))
        v322 = t_2.ViewModel.Offsets.Idle.Value
        v321 = t_2.ViewModel.Offsets:FindFirstChild("Run")

        if v321 then
            v322 = v322:Lerp(v321.Value, t_2.LerpValues.Run.Value)
        end

        v321 = t_2.ViewModel.Offsets:FindFirstChild("Crouch") or GunStorage.Offsets.Crouch
        v322 = v322:Lerp(v321.Value, t_2.LerpValues.Crouch.Value)
        v328 = v328:ToWorldSpace(
            (v322:Lerp(GunStorage.Offsets.Equip.Value, t_2.LerpValues.Equip.Value))
        )
        local v331

        if not t_2.Aiming then
            v328 *= CFrame.new(0, -Position_3.x * 4, Position_3.x * 5) * CFrame.Angles(
                Position_3.x * 2,
                Position_3.y * 1.5,
                Position_3.z * 1.5
            ) * CFrame.new(Position_3.y * 2, 0, 0)
            v328 *= CFrame.new(v302.X * 2, v302.Y * 2, v302.Z * 2)
            v328 *= CFrame.Angles(Position_1.X, Position_1.Y, Position_1.Z)
            local Value = t_2.JumpOffset.Value
            local cframe_2 = CFrame.new()
            v331 = if not t_2.Aiming then 0 else 0.5
            v328 *= Value:Lerp(cframe_2, v331)
        end

        local v332 = t_2.ViewModel.CamPart.CFrame:ToObjectSpace(t_2.ViewModel.CamRoot.CFrame)

        if t_2.LastCameraCF then
            local _, _, v335 = v332:ToOrientation()
            local v336
            local _
            v331, v336, _ = v332:ToObjectSpace(t_2.LastCameraCF):ToEulerAnglesXYZ()
            CurrentCamera.CFrame = CurrentCamera.CFrame:Lerp(
                CurrentCamera.CFrame * CFrame.Angles(v331, v336, -v335),
                _G.Settings.Gameplay.Camera_animations
            )
        end

        t_2.LastCameraCF = v332
        t_2.ViewModel.HumanoidRootPart.CFrame = v328 * v332.Rotation
        local v344 = t_2.ViewModel.HumanoidRootPart.CFrame
        local HumanoidRootPart = t_2.ViewModel.HumanoidRootPart
        v321 = GetBlendedAimCF()
        local v347 = (t_2.LastAimTarget or v344):Lerp(
            CurrentCamera.CFrame * v321:Inverse() * v344,
            1
        )
        local v343
        t_2.LastAimTarget, v343 = v347, v347
        local v348 = v344:Lerp(v343, (math.clamp(t_2.LerpValues.Aim.Value, 0, 1)))
        local v349 = t_2.Aiming and CFrame.new(-Position_3.y * v327, -Position_3.x * v327, 0) * CFrame.Angles(
            Position_3.x,
            -Position_3.y,
            0
        ) or CFrame.new()
        local v352 = v348 * v349 * CFrame.new(v302.X * 2, v302.Y * 2, v302.Z * 2) * CFrame.new(
            -Position.x * v327,
            Position.y * v327,
            0
        )
        local v353 = v352 * CFrame.Angles(-Position.y, -Position.x, 0)
        local Value_1 = t_2.JumpOffset.Value
        local cframe_4 = CFrame.new()
        local v354 = if not t_2.Aiming then 0 else 0.5
        HumanoidRootPart.CFrame = v353 * Value_1:Lerp(cframe_4, v354)

        return
    end

    t_2.ViewModel.HumanoidRootPart.CFrame = CFrame.new(0, -500, 0)
end

return t_2
