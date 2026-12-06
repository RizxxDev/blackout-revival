do
    local MAXLEVEL = game.Players:GetAttribute("MAX_LEVEL")
    local XPMODIFIER = game.Players:GetAttribute("XP_MODIFIER")
    local LEVELUPCASHMODIFIER = game.Players:GetAttribute("LEVEL_UP_CASH_MODIFIER")
    local STARTXP = game.Players:GetAttribute("START_XP")
    game.Players:GetAttribute("MAX_BOUNTY")
    local range = NumberRange.new(10, 50)
    local Players = game:GetService("Players")
    local Lighting = game:GetService("Lighting")
    local RunService = game:GetService("RunService")
    local SoundService = game:GetService("SoundService")
    local Debris = game:GetService("Debris")
    local UserInputService = game:GetService("UserInputService")
    local CollectionService = game:GetService("CollectionService")
    local ReplicatedStorage = game.ReplicatedStorage
    local CurrentCamera = workspace.CurrentCamera
    local Sounds = script:WaitForChild("Sounds")
    local LocalPlayer = Players.LocalPlayer
    local v1 = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local v2 = LocalPlayer:WaitForChild(Players:GetAttribute("PLAYER_STORAGE"))
    local Humanoid = v1:WaitForChild("Humanoid")
    local HumanoidRootPart = v1:WaitForChild("HumanoidRootPart")
    local Torso = v1:WaitForChild("Torso")
    local Events = ReplicatedStorage:WaitForChild("Events")
    local v3 = ReplicatedStorage:WaitForChild("Mods")
    local SI = ReplicatedStorage:WaitForChild("SI")
    local Highlight = Instance.new("Highlight")
    Highlight.FillTransparency = 1
    Highlight.OutlineTransparency = 0.8
    Highlight.OutlineColor = Color3.new(1, 1, 1)
    local math_clamp = math.clamp
    local _ = math.abs
    local _ = math.floor
    local _ = math.random
    local math_ceil = math.ceil
    local MedalClipper_m = require(v3:WaitForChild("MedalClipper"))
    local InputHandler_m = require(v3:WaitForChild("InputHandler"))
    do
        local ItemDatabase_m = require(v3:WaitForChild("ItemDatabase"))
        local Shared_m = require(v3.ItemDatabase:WaitForChild("Shared"))
        local FormatNumber_m = require(v3:WaitForChild("FormatNumber"))
        local Raycast_m = require(v3:WaitForChild("Raycast"))
        local Spring_m = require(v3:WaitForChild("Spring"))
        local WorldToGui_m = require(v3:WaitForChild("WorldToGui"))
        local BloodEffects_m = require(v3:WaitForChild("BloodEffects"))
        local ReducedEffects_m = require(
            ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ReducedEffects")
        )
        local v14 = nil
        local v15 = false
        local v16 = 100
        local v17 = 0
        local v18 = 0
        local v19 = false
        local v20 = false
        local v21 = false
        local v22 = false
        local v23 = false
        local v24 = false
        local v25 = false
        local v26 = false
        local v27 = nil
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local Parent = script.Parent
        local MainStaticGui = PlayerGui:WaitForChild("MainStaticGui")
        local OverlayGui = PlayerGui:WaitForChild("OverlayGui")
        local PlayerStatus = Parent:WaitForChild("PlayerStatus")
        local Background = PlayerStatus:WaitForChild("Background")
        local Health = Background:WaitForChild("Health"):WaitForChild("Health")
        local Stamina = Background:WaitForChild("Stamina"):WaitForChild("Stamina")
        local LimbStatus = PlayerStatus:WaitForChild("LimbStatus")
        local children = LimbStatus:GetChildren()
        local ProgressBars = Parent:WaitForChild("ProgressBars")
        local DownedFrame = Parent:WaitForChild("DownedFrame")
        local UnderScreenEffects = Parent:WaitForChild("UnderScreenEffects")
        local OverScreenEffects = Parent:WaitForChild("OverScreenEffects")
        local Hurt = UnderScreenEffects:WaitForChild("Hurt")
        local HurtEdges = UnderScreenEffects:WaitForChild("HurtEdges")
        local StatModifiers = Parent:WaitForChild("StatModifiers")
        local TweenService = game:GetService("TweenService")
        local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tweenInfo_1 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tweenInfo_2 = TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tweenInfo_3 = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tweenInfo_4 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        local tweenInfo_5 = TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
        local tweenInfo_6 = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local tweenInfo_8 = TweenInfo.new(10, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local tweenInfo_9 = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        _G.CharacterStates = {}
        ReplicatedStorage:WaitForChild("ToggledMenu"):Fire(nil)
        SI:Fire(true)
        Highlight.Parent = v1
        v1:SetAttribute("AutoRotate", true)
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
        LocalPlayer:GetMouse().Icon = "rbxassetid://8990979480"
        CurrentCamera.CameraSubject = Humanoid
        CurrentCamera.CameraType = Enum.CameraType.Custom
        SoundService.RolloffScale = 1
        local v28 = ReplicatedStorage:WaitForChild("Particles"):WaitForChild("ColdSmoke"):Clone()
        v28.Parent = v1:WaitForChild("Head", 1)
        TweenService:Create(CurrentCamera, tweenInfo_4, { CFrame = HumanoidRootPart.CFrame }):Play()
        do
            local t_1 = { TintColor = Color3.new(1, 1, 1), Saturation = 0, Contrast = 0 }
            TweenService:Create(Lighting.CC2, tweenInfo, t_1):Play()
        end
        TweenService:Create(Lighting.ShopBlur, tweenInfo, { Size = 0 }):Play()
        TweenService:Create(Lighting.Blur, tweenInfo, { Size = 0 }):Play()
        do
            local t_2 = {
                TintColor = Color3.fromRGB(255, 236, 226),
                Saturation = -0.3,
                Contrast = 0,
                Brightness = 0
            }
            TweenService:Create(Lighting.CC, tweenInfo, t_2):Play()
        end
        TweenService:Create(Lighting.DoF, tweenInfo, { FarIntensity = 0 }):Play()
        do
            local t_3 = {
                TintColor = Color3.new(1, 1, 1),
                Saturation = 0,
                Contrast = 0,
                Brightness = 0,
                Enabled = false
            }
            TweenService:Create(Lighting.LowHealthCC, tweenInfo, t_3):Play()
        end
        TweenService:Create(
            SoundService.GeneralSoundGroup.DownedEq,
            tweenInfo,
            { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
        ):Play()
        TweenService:Create(
            SoundService.GeneralSoundGroup.LowHealthEq,
            tweenInfo,
            { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
        ):Play()
        TweenService:Create(
            SoundService.GeneralSoundGroup.Eq,
            tweenInfo,
            { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
        ):Play()
        TweenService:Create(SoundService.GeneralSoundGroup, tweenInfo, { Volume = 1 }):Play()
        do
            local function UpdateSettings() -- line: 161
                -- upvalues:
                --  [1] Health (copy)
                --  [2] Stamina (copy)
                --  [3] StatModifiers (copy)

                Health.Parent.GroupTransparency = _G.Settings.Interface.Status_transparency
                Stamina.Parent.GroupTransparency = _G.Settings.Interface.Status_transparency
                Health.Amount.Visible = _G.Settings.Interface.Display_health_percentage
                Stamina.Amount.Visible = _G.Settings.Interface.Display_stamina_percentage
                StatModifiers.Visible = _G.Settings.Interface.Display_stat_modifiers
            end

            ReplicatedStorage:WaitForChild("UpdatedSettings").Event:Connect(UpdateSettings)
            UpdateSettings()
        end
        local t_4 = {}
        t_4[1] = { Tilt = Spring_m.new(), Offset = Spring_m.new(Vector3.new(0, 0, 0)) }
        t_4[2] = { Tilt = Spring_m.new(), Offset = Spring_m.new(Vector3.new(0, 0, 0)) }
        local t_7 = {}

        local function GetShakeOcclusionScale(arg1) -- line: 184
            -- upvalues:
            --  [1] v1 (copy)
            --  [2] CurrentCamera (copy)

            local WallOcclusionScale = arg1:GetAttribute("WallOcclusionScale")

            if typeof(WallOcclusionScale) ~= "number" then
                return 1
            end

            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            raycastParams.CollisionGroup = "RayCasts"
            raycastParams.FilterDescendantsInstances = {
                v1,
                arg1:FindFirstAncestorOfClass("Model"),
                workspace.Debris
            }

            return workspace:Raycast(
                CurrentCamera.CFrame.Position,
                arg1.Position - CurrentCamera.CFrame.Position,
                raycastParams
            ) and math.clamp(WallOcclusionScale, 0, 1) or 1
        end

        local function ShakeCamera(
            arg2,
            arg3,
            arg4,
            arg5,
            arg6,
            arg7,
            arg8
        ) -- line: 199
            -- upvalues:
            --  [1] t_4 (copy)
            --  [2] CurrentCamera (copy)
            --  [3] OverScreenEffects (copy)
            --  [4] TweenService (copy)
            --  [5] Lighting (copy)
            --  [6] SoundService (copy)

            local v32 = t_4[arg8 or 1]

            if not v32 then
                warn("[CAMERA SHAKE]: Target spring not found!")

                return
            end

            v32.Tilt.Damper = 0.1 * arg4
            v32.Tilt.Speed = 50 * arg5
            v32.Offset.Damper = 0.1 * arg4
            v32.Offset.Speed = 25 * arg5

            if typeof(arg2) ~= "Vector3" then
                local v33 = CurrentCamera.CFrame.Position - arg2.Position
                local clampedValue = math.clamp(
                    (v33.Magnitude - arg2.Min) / (arg2.Max - arg2.Min),
                    0,
                    1
                )
                local v34 = (1 - clampedValue) * arg3

                if not arg7 then
                    local tweenInfo_10 = TweenInfo.new(
                        arg6,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out
                    )
                    OverScreenEffects.Flash.BackgroundTransparency = clampedValue * 1.5
                    TweenService:Create(
                        OverScreenEffects.Flash,
                        tweenInfo_10,
                        { BackgroundTransparency = 1 }
                    ):Play()
                    Lighting.Blur2.Size = (1 - clampedValue) * 30
                    TweenService:Create(Lighting.Blur2, tweenInfo_10, { Size = 0 }):Play()
                    SoundService.GeneralSoundGroup.Eq.Enabled = true
                    SoundService.GeneralSoundGroup.Eq.HighGain = (1 - clampedValue) * -50
                    SoundService.GeneralSoundGroup.Eq.MidGain = (1 - clampedValue) * -25
                    SoundService.GeneralSoundGroup.Eq.LowGain = 0
                    TweenService:Create(
                        SoundService.GeneralSoundGroup.Eq,
                        tweenInfo_10,
                        { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
                    ):Play()
                end

                v32.Tilt:Impulse(v34 / 2)
                v32.Offset:Impulse(v33.Unit * v34)

                return
            end

            v32.Tilt:Impulse(arg3)
            v32.Offset:Impulse(arg2)
        end

        ReplicatedStorage:WaitForChild("SH").Event:Connect(ShakeCamera)
        Events:WaitForChild("Player"):WaitForChild("CamShake").OnClientEvent:Connect(ShakeCamera)
        do
            local function TiltShakeCamera(arg9, arg10, arg11, arg12) -- line: 248
                -- upvalues:
                --  [1] t_4 (copy)

                local v37 = t_4[arg12 or 1]

                if not v37 then
                    warn("[CAMERA SHAKE]: Target spring not found!")

                    return
                end

                v37.Tilt.Damper = 0.25 * arg10
                v37.Tilt.Speed = 50 * arg11
                v37.Tilt:Impulse(arg9)
            end

            ReplicatedStorage:WaitForChild("TSH").Event:Connect(TiltShakeCamera)
        end
        CollectionService:GetInstanceAddedSignal("ShakeOrigin"):Connect(function(arg13) -- line: 262
            -- upvalues:
            --  [1] t_7 (copy)

            table.insert(t_7, arg13)
        end)
        CollectionService:GetInstanceRemovedSignal("ShakeOrigin"):Connect(function(arg14) -- line: 266
            -- upvalues:
            --  [1] t_7 (copy)

            table.remove(t_7, table.find(t_7, arg14))
        end)
        local t_9 = {}
        do
            local t_10 = {
                "downedIdle",
                "downedWalk",
                "crouchIdle",
                "crouchWalk",
                "sprint",
                "hurtSprint"
            }
            local g_require_10 = require
            local v39 = v1:GetAttribute("AnimationPack") or ""
            local v40 = ReplicatedStorage:WaitForChild("AnimationPacks"):FindFirstChild(v39)

            if not v40 then
                v40 = ReplicatedStorage.AnimationPacks.Default
            end

            g_require_10 = g_require_10(v40)
            v40 = pairs

            for key, val in v40(g_require_10) do
                if table.find(t_10, key) then
                    local v41 = val[1]
                    local Animation = Instance.new("Animation")
                    Animation.AnimationId = v41.id
                    local t_11 = {
                        Animation = Humanoid:WaitForChild("Animator"):LoadAnimation(Animation),
                        Speed = v41.speedModifier
                    }
                    t_9[key] = t_11
                    t_9[key].Animation.Priority = Enum.AnimationPriority.Idle
                end
            end
        end

        local function PlayAnimation(arg15, arg16, arg17, arg18) -- line: 295
            -- upvalues:
            --  [1] t_9 (copy)
            --  [2] v15 (ref)

            for key_1, val_1 in pairs(t_9) do
                local v42 = val_1.Speed or arg17 or 16

                if key_1 == arg15 then
                    if arg16 then
                        val_1.Animation:AdjustSpeed(arg16 / v42)
                    end

                    if val_1.Animation.IsPlaying == false then
                        val_1.Animation:Play(arg18 or 0.15)
                    end
                elseif val_1.Animation.IsPlaying == true then
                    if key_1 == "hurtSprint" or key_1 == "sprint" then
                        val_1.Animation:Stop(0.35)
                    elseif key_1 == "crouchWalk" or key_1 == "crouchIdle" then
                        val_1.Animation:Stop(0.25)
                    elseif key_1 == "downedIdle" and v15 == false then
                        val_1.Animation:Stop(0.05)
                    else
                        val_1.Animation:Stop(arg18 or 0.75)
                    end
                end
            end
        end

        local v44 = 0
        local v45 = true
        do
            local function DisableBackpack(arg19, arg20) -- line: 334
                -- upvalues:
                --  [1] v44 (ref)

                if arg20 then
                    v44 = arg19

                    return
                end

                if arg19 > v44 then
                    v44 = arg19
                end
            end

            ReplicatedStorage:WaitForChild("SIT").Event:Connect(DisableBackpack)
        end

        local _ = function(arg21, arg22, arg23) --[[ LerpNumber ]] -- line: 343
            return arg21 + (arg22 - arg21) * arg23
        end

        local _ = function(arg24) --[[ UpdateSprinting ]] -- line: 348
            -- upvalues:
            --  [1] v23 (ref)
            --  [2] v1 (copy)

            if arg24 == true then
                if v23 == false then
                    v23 = true
                    v1:SetAttribute("Sprinting", v23)

                    return
                end
            elseif arg24 == false and v23 == true then
                v23 = false
                v1:SetAttribute("Sprinting", v23)
            end
        end

        local function ToggleCinematicMode(arg25, arg26, arg27) -- line: 363
            -- upvalues:
            --  [1] v25 (ref)
            --  [2] v26 (ref)
            --  [3] ReplicatedStorage (copy)
            --  [4] LocalPlayer (copy)
            --  [5] SI (copy)
            --  [6] v45 (ref)
            --  [7] MainStaticGui (copy)
            --  [8] Parent (copy)
            --  [9] PlayerStatus (copy)

            if v25 and arg25 or v26 and not arg27 then
                return
            end

            local DisableUI = ReplicatedStorage:GetAttribute("DisableUI")
            v26 = arg27

            if DisableUI then
                arg25 = false
            end

            if not arg25 and not arg26 and not DisableUI then
                ReplicatedStorage.Notify:Fire("CINEMATIC MODE ENABLED | PRESS J TO DISABLE")
            end

            local Character = LocalPlayer.Character
            local v46

            if Character then
                v46 = Character:GetAttribute("DisableInventory")

                if not v46 then
                    if Character then
                        v46 = true

                        if Character:GetAttribute("TFERole") ~= "Nightbound" then
                            v46 = _G.CharacterStates and _G.CharacterStates.DisableInventory
                        end
                    else
                        v46 = _G.CharacterStates and _G.CharacterStates.DisableInventory
                    end
                end
            elseif Character then
                v46 = true

                if Character:GetAttribute("TFERole") ~= "Nightbound" then
                    v46 = _G.CharacterStates and _G.CharacterStates.DisableInventory
                end
            else
                v46 = _G.CharacterStates and _G.CharacterStates.DisableInventory
            end

            SI:Fire(v45, v46 or not arg25)
            MainStaticGui.Enabled = arg25
            local v50 = arg25
            local v51 = Parent

            if v50 then
                v50 = not v46
            end

            v51.Enabled = v50

            if ReplicatedStorage:GetAttribute("HideNonEssentialUI") then
                Parent.Minimap.Visible = false
                Parent.LevelFrame.Visible = false
                PlayerStatus.Position = UDim2.new(3, 0, 3, 0)
            end
        end

        ToggleCinematicMode(true)
        ReplicatedStorage:WaitForChild("CinematicMode").Event:Connect(ToggleCinematicMode)

        local function UpdateDowned(arg28) -- line: 405
            -- upvalues:
            --  [1] v15 (ref)
            --  [2] TweenService (copy)
            --  [3] Lighting (copy)
            --  [4] tweenInfo (copy)
            --  [5] DownedFrame (copy)
            --  [6] SoundService (copy)
            --  [7] tweenInfo_5 (copy)
            --  [8] Sounds (copy)
            --  [9] tweenInfo_8 (copy)
            --  [10] Background (copy)

            if arg28 and not v15 then
                v15 = true
                local t_12 = {
                    Saturation = -0.85,
                    Contrast = 0,
                    Brightness = 0,
                    TintColor = Color3.fromRGB(255, 100, 100)
                }
                TweenService:Create(Lighting.CC, tweenInfo, t_12):Play()
                TweenService:Create(Lighting.DoF, tweenInfo, { FarIntensity = 0.5 }):Play()
                DownedFrame.Visible = true
                TweenService:Create(
                    SoundService.GeneralSoundGroup.DownedEq,
                    tweenInfo_5,
                    { Enabled = true, HighGain = -80, MidGain = -80, LowGain = 0 }
                ):Play()
                Sounds.Downed:Play()
                Sounds.HeartbeatFast:Play()
                Sounds.HeartbeatFast.Volume = 0.75
                TweenService:Create(
                    Sounds.HeartbeatFast,
                    tweenInfo_8,
                    { Volume = 0, Playing = false }
                ):Play()
                local t_13 = { GroupColor3 = Color3.fromRGB(255, 0, 0) }
                TweenService:Create(Background.Health, tweenInfo, t_13):Play()
                Background.Health.TopBar.HealthTitle.TextLabel.Text = "DOWNED"

                return
            end

            if not arg28 and v15 then
                v15 = false
                Sounds.Downed:Stop()
                Sounds.HeartbeatFast:Stop()
                local t_14 = {
                    Saturation = -0.3,
                    Contrast = 0.025,
                    Brightness = 0,
                    TintColor = Color3.fromRGB(255, 236, 226)
                }
                TweenService:Create(Lighting.CC, tweenInfo, t_14):Play()
                TweenService:Create(Lighting.DoF, tweenInfo, { FarIntensity = 0 }):Play()
                DownedFrame.Visible = false
                TweenService:Create(
                    SoundService.GeneralSoundGroup.DownedEq,
                    tweenInfo_5,
                    { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
                ):Play()
                local t_15 = { GroupColor3 = Color3.fromRGB(101, 255, 84) }
                TweenService:Create(Background.Health, tweenInfo, t_15):Play()
                Background.Health.TopBar.HealthTitle.TextLabel.Text = "HEALTH"
            end
        end

        do
            local function UpdateHealth(arg29) -- line: 449
                -- upvalues:
                --  [1] v21 (ref)
                --  [2] range (copy)
                --  [3] TweenService (copy)
                --  [4] UnderScreenEffects (copy)
                --  [5] tweenInfo_5 (copy)
                --  [6] Lighting (copy)
                --  [7] tweenInfo (copy)
                --  [8] SoundService (copy)
                --  [9] v15 (ref)
                --  [10] Sounds (copy)
                --  [11] v16 (ref)
                --  [12] HurtEdges (copy)
                --  [13] Hurt (copy)
                --  [14] Humanoid (copy)
                --  [15] math_clamp (copy)
                --  [16] Health (copy)
                --  [17] tweenInfo_6 (copy)
                --  [18] math_ceil (copy)

                local v61 = arg29 <= 25
                v21 = v61
                v61 = 1 - math.clamp((arg29 - range.Min) / (range.Max - range.Min), 0, 1)

                if not _G.CharacterStates.Died then
                    TweenService:Create(
                        UnderScreenEffects.LowHealth,
                        tweenInfo_5,
                        { ImageTransparency = 1 - v61 }
                    ):Play()
                    local t_17 = {
                        TintColor = nil,
                        Saturation = nil,
                        Contrast = 0,
                        Brightness = 0,
                        Enabled = nil
                    }
                    local v62 = TweenService
                    local LowHealthCC_1 = Lighting.LowHealthCC
                    local v63 = tweenInfo
                    t_17.TintColor = Color3.new(1, 1, 1):Lerp(Color3.new(1, 0.5, 0.5), v61)
                    t_17.Saturation = 0 + -0.5 * v61
                    t_17.Enabled = v61 > 0 and true
                    v62:Create(LowHealthCC_1, v63, t_17):Play()
                    local t_18 = {
                        HighGain = 0 + -15 * v61,
                        MidGain = 0,
                        LowGain = 0 + 5 * v61,
                        Enabled = nil
                    }
                    local v65 = TweenService
                    local LowHealthEq = SoundService.GeneralSoundGroup.LowHealthEq
                    local v66 = tweenInfo
                    t_18.Enabled = v61 > 0 and true
                    v65:Create(LowHealthEq, v66, t_18):Play()
                end

                v61 = if v21 then not _G.CharacterStates.Died else v15 and not _G.CharacterStates.Died

                if v61 and not Sounds.LowHealth.Playing then
                    Sounds.LowHealth:Play()
                elseif not v61 and Sounds.LowHealth.Playing then
                    Sounds.LowHealth:Stop()
                end

                if arg29 < v16 then
                    local v68 = math.min(v16 - arg29, 20) / 20
                    HurtEdges.ImageTransparency = 1 - v68
                    HurtEdges.BackgroundTransparency = math.max(1 - v68, 0.5)
                    TweenService:Create(
                        HurtEdges,
                        TweenInfo.new(
                            math.clamp(v68, 0.5, 1),
                            Enum.EasingStyle.Quad,
                            Enum.EasingDirection.Out
                        ),
                        { ImageTransparency = 1, BackgroundTransparency = 1 }
                    ):Play()
                    Hurt.ImageTransparency = 1 - v68
                    Hurt.BackgroundTransparency = math.max(1 - v68, 0.75)
                    TweenService:Create(
                        Hurt,
                        TweenInfo.new(
                            math.clamp(v68, 0.5, 1),
                            Enum.EasingStyle.Quad,
                            Enum.EasingDirection.Out
                        ),
                        { ImageTransparency = 1, BackgroundTransparency = 1 }
                    ):Play()
                end

                v16 = arg29
                local udim2 = UDim2.new(math_clamp(arg29 / Humanoid.MaxHealth, 0, 1), 0, 1, 0)
                TweenService:Create(Health.Bar, tweenInfo, { Size = udim2 }):Play()
                TweenService:Create(Health.Bar2, tweenInfo_6, { Size = udim2 }):Play()
                local t_21 = { Offset = Vector2.new(udim2.X.Scale, 0) }
                TweenService:Create(Health.Amount.Bar, tweenInfo, t_21):Play()
                Health.Amount.Text = math_ceil(arg29) .. "%"

                if Humanoid.MaxHealth >= 1000000000 then
                    Health.Amount.Text = "INF"
                end
            end

            Humanoid.HealthChanged:Connect(UpdateHealth)
            UpdateHealth(Humanoid.Health)
        end
        do
            local LimitedHealth = Health:WaitForChild("LimitedHealth", 5)

            local function UpdateLimitedHealth() -- line: 527
                -- upvalues:
                --  [1] LimitedHealth (copy)
                --  [2] v1 (copy)
                --  [3] Humanoid (copy)
                --  [4] math_clamp (copy)
                --  [5] TweenService (copy)
                --  [6] tweenInfo (copy)

                if not LimitedHealth then
                    return
                end

                local SoulDrained = v1:GetAttribute("SoulDrained")
                local v81 = math_clamp(
                    (if typeof(SoulDrained) == "Vector2" then if not (SoulDrained.X > 0) then 0 else SoulDrained.Y or 0 else 0) / math.max(
                        Humanoid.MaxHealth,
                        1
                    ),
                    0,
                    1
                )
                local Y = LimitedHealth.Size.Y
                local t_22 = { Size = nil }
                local v83 = TweenService
                local v84 = LimitedHealth
                local v85 = tweenInfo
                t_22.Size = UDim2.new(v81, 0, Y.Scale, Y.Offset)
                v83:Create(v84, v85, t_22):Play()
            end

            v1:GetAttributeChangedSignal("SoulDrained"):Connect(UpdateLimitedHealth)
            Humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(UpdateLimitedHealth)
            UpdateLimitedHealth()
        end

        local _ = function(arg30) --[[ LoadAnimation ]] -- line: 545
            -- upvalues:
            --  [1] Humanoid (copy)

            local Animation_1 = Instance.new("Animation")
            Animation_1.AnimationId = arg30

            return Humanoid:WaitForChild("Animator"):LoadAnimation(Animation_1)
        end

        local t_23 = {}
        local EffectStatuses = Parent:WaitForChild("EffectStatuses")
        local StatusEffectDatabase_m = require(v3:WaitForChild("StatusEffectDatabase"))
        local Shared_m_1 = require(v3:WaitForChild("StatusEffectDatabase"):WaitForChild("Shared"))
        do
            local ClientEffects_m = require(v3.StatusEffectDatabase:WaitForChild("ClientEffects"))
            local Themes_m = require(v3.StatusEffectDatabase:WaitForChild("Themes"))

            for key_2, val_2 in pairs(StatusEffectDatabase_m) do
                v3 = Themes_m[val_2.Theme]

                if not v3 then
                    warn("[STATUS EFFECTS]: Effect theme is not found!", val_2.Theme)
                else
                    local v90 = script.Frames.Effect:Clone()
                    v90.Name = key_2
                    v90.Visible = false

                    if val_2.Icon then
                        v90.Icon.Image = val_2.Icon
                    else
                        v90.Icon.Visible = false
                        v90.NoIcon.Visible = true
                    end

                    if val_2.Description then
                        v90.Info.Title.Text = val_2.Title
                        v90.Info.Desc.Text = val_2.Description
                    else
                        v90.Info.OnlyTitle.Text = val_2.Title
                        v90.Info.OnlyTitle.Visible = true
                        v90.Info.Title.Visible = false
                        v90.Info.Desc.Visible = false
                    end

                    v90.Edge.ImageColor3 = v3.BackgroundColor
                    v90.Edge2.ImageColor3 = v3.BackgroundColor
                    v90.Shine.ImageColor3 = v3.BackgroundColor
                    v90.Bar.BackgroundColor3 = v3.BackgroundColor
                    v90.Bar.Extend.BackgroundColor3 = v3.BackgroundColor
                    v90.Info.Shine.ImageColor3 = v3.BackgroundColor
                    v90.Info.OnlyTitle.TextColor3 = v3.IconColor
                    v90.Info.Title.TextColor3 = v3.IconColor
                    v90.Info.Desc.TextColor3 = v3.IconColor
                    v90.NoIcon.TextColor3 = v3.IconColor
                    v90.Icon.ImageColor3 = v3.IconColor
                    v90.ValueText.TextColor3 = v3.IconColor
                    v90.MouseEnter:Connect(function() -- line: 611
                        -- upvalues:
                        --  [1] TweenService (copy)
                        --  [2] v90 (copy)
                        --  [3] tweenInfo_4 (copy)
                        --  [4] Sounds (copy)

                        TweenService:Create(
                            v90,
                            tweenInfo_4,
                            { BackgroundTransparency = 0, ZIndex = 25 }
                        ):Play()
                        local t_24 = {
                            Size = UDim2.new(2.5, 0, 1, 0),
                            BackgroundTransparency = 0,
                            Visible = true
                        }
                        TweenService:Create(v90.Info, tweenInfo_4, t_24):Play()
                        local t_25 = { Position = UDim2.new(3.5, 1, 0.5, 0) }
                        TweenService:Create(v90.Edge2, tweenInfo_4, t_25):Play()
                        local t_26 = { Size = UDim2.new(2.5, 0, 1, 0) }
                        TweenService:Create(v90.Bar.Extend, tweenInfo_4, t_26):Play()
                        Sounds.Hover:Play()
                    end)
                    v90.MouseLeave:Connect(function() -- line: 619
                        -- upvalues:
                        --  [1] TweenService (copy)
                        --  [2] v90 (copy)
                        --  [3] tweenInfo_4 (copy)

                        TweenService:Create(
                            v90,
                            tweenInfo_4,
                            { BackgroundTransparency = 0.7, ZIndex = 1 }
                        ):Play()
                        local t_27 = {
                            Size = UDim2.new(0, 0, 1, 0),
                            BackgroundTransparency = 0.7,
                            Visible = false
                        }
                        TweenService:Create(v90.Info, tweenInfo_4, t_27):Play()
                        local t_28 = { Position = UDim2.new(1, 1, 0.5, 0) }
                        TweenService:Create(v90.Edge2, tweenInfo_4, t_28):Play()
                        local t_29 = { Size = UDim2.new(0, 0, 1, 0) }
                        TweenService:Create(v90.Bar.Extend, tweenInfo_4, t_29):Play()
                    end)
                    local t_30 = { Offset = Vector2.new(0, -1) }
                    local v3 = TweenService:Create(v90.Icon.Gradient, tweenInfo, t_30)
                    v3:Play()
                    v3.Completed:Connect(function() -- line: 630
                        -- upvalues:
                        --  [1] v90 (copy)
                        --  [2] v3 (copy)

                        v90.Icon.Gradient.Offset = Vector2.new(0, 1)
                        v3:Play()
                    end)
                    local t_31 = {
                        Icon = v90,
                        Animations = {},
                        Stats = val_2.Stats,
                        Settings = val_2.Settings,
                        Priority = val_2.Priority,
                        CustomEffects = ClientEffects_m[key_2],
                        Highest = 0,
                        Value = 0
                    }
                    t_23[key_2] = t_31

                    for key_3, val_3 in pairs(val_2.Animations) do
                        local Animations = t_23[key_2].Animations
                        local Animation_2 = Instance.new("Animation")
                        Animation_2.AnimationId = val_3
                        Animations[key_3] = Humanoid:WaitForChild("Animator"):LoadAnimation(
                            Animation_2
                        )
                    end

                    if t_23[key_2].CustomEffects then
                        t_23[key_2].CustomEffects(nil, t_23[key_2], true)
                    end

                    v90.Parent = EffectStatuses
                end
            end
        end
        do
            local function UpdateStatusEffect(arg31) -- line: 662
                -- upvalues:
                --  [1] t_23 (copy)
                --  [2] v1 (copy)
                --  [3] FormatNumber_m (copy)

                local v103 = t_23[arg31]

                if not v103 then
                    return
                end

                local attribute = v1:GetAttribute(arg31)

                if attribute then
                    if v103.Animations.Idle and not v103.Animations.Idle.IsPlaying then
                        v103.Animations.Idle:Play()
                    end

                    v103.Active = true
                    v103.Icon.Visible = not v103.Settings.Hidden
                    local ValueText = v103.Icon.ValueText
                    ValueText.Text = v103.MaxValue and FormatNumber_m.Round(
                        attribute.Y / v103.MaxValue * 100
                    ) .. "%" or FormatNumber_m.Round(attribute.Y, 2)

                    if typeof(attribute) == "Vector2" then
                        if v103.Highest < attribute.X then
                            v103.Highest = attribute.X
                        end

                        v103.Value = attribute.Y
                        local Bar_1 = v103.Icon.Bar
                        local New_3 = UDim2.new
                        local v105 = v103.Highest > 0 and attribute.X / v103.Highest or 0
                        Bar_1.Size = New_3(1, 0, v105, 0)

                        if v103.CustomEffects then
                            v103.CustomEffects(attribute, v103)

                            return
                        end
                    end
                else
                    v103.Active = false
                    v103.Icon.Visible = false
                    v103.Highest = 0
                    v103.Value = 0

                    if v103.CustomEffects then
                        v103.CustomEffects(nil, v103, true)
                    end

                    if v103.Animations.Idle and v103.Animations.Idle.IsPlaying then
                        v103.Animations.Idle:Stop()
                    end
                end
            end

            v1.AttributeChanged:Connect(UpdateStatusEffect)

            for key_4, _ in pairs(t_23) do
                if v1:GetAttribute(key_4) ~= nil then
                    UpdateStatusEffect(key_4)
                end
            end
        end
        do
            local v106 = true
            local v107 = false
            local v108 = false
            local v109 = nil
            local JumpCooldown = LimbStatus:WaitForChild("Extra"):WaitForChild("JumpCooldown")
            local v110 = 0.35
            local now = tick()
            local v111 = 0

            local function StartJumpCooldown() -- line: 731
                -- upvalues:
                --  [1] v1 (copy)
                --  [2] v107 (ref)
                --  [3] v106 (ref)
                --  [4] v27 (ref)
                --  [5] v109 (ref)
                --  [6] v110 (ref)
                --  [7] now (ref)
                --  [8] Humanoid (copy)
                --  [9] JumpCooldown (copy)
                --  [10] TweenService (copy)

                if v1:GetAttribute("NoJumpCooldown") then
                    v107 = false
                    task.delay(0.1, function() -- line: 735
                        -- upvalues:
                        --  [1] v107 (ref)

                        v107 = true
                    end)

                    return
                end

                task.spawn(function() -- line: 738
                    -- upvalues:
                    --  [1] v106 (ref)
                    --  [2] v27 (ref)
                    --  [3] v107 (ref)
                    --  [4] v109 (ref)
                    --  [5] v110 (ref)
                    --  [6] now (ref)
                    --  [7] Humanoid (ref)
                    --  [8] JumpCooldown (ref)
                    --  [9] TweenService (ref)

                    v106 = false
                    v27 = nil
                    v107 = false
                    task.delay(0.1, function() -- line: 742
                        -- upvalues:
                        --  [1] v107 (ref)

                        v107 = true
                    end)
                    local randomValue = math.random(999)
                    v109 = randomValue
                    v110 = tick() - now < 2 and v110 + 0.35 or 0.35
                    now = tick()
                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                    JumpCooldown.Bar.Offset = Vector2.new(0, 1)
                    TweenService:Create(
                        JumpCooldown.Bar,
                        TweenInfo.new(v110, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                        { Offset = Vector2.new(0, 0) }
                    ):Play()
                    task.wait(v110)

                    if randomValue ~= v109 then
                        return
                    end

                    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                    v106 = true
                end)
            end

            Humanoid.Jumping:Connect(function(active: boolean) -- line: 770
                -- upvalues:
                --  [1] v106 (ref)
                --  [2] StartJumpCooldown (copy)
                --  [3] v23 (ref)
                --  [4] HumanoidRootPart (copy)
                --  [5] Humanoid (copy)
                --  [6] Events (copy)

                if v106 and active then
                    StartJumpCooldown()

                    if v23 then
                        HumanoidRootPart:ApplyImpulse(Humanoid.MoveDirection * 75)
                    end

                    Events.Player.Stamina:FireServer(5)
                end
            end)
            local Animation_3 = Instance.new("Animation")
            Animation_3.AnimationId = "rbxassetid://14498993498"
            local animationTrack = Humanoid:WaitForChild("Animator"):LoadAnimation(Animation_3)
            local children_1 = Sounds.Slide:GetChildren()
            local Name_1 = nil
            local v116 = false
            local v117 = false

            local _ = function(arg33, arg34) --[[ ClampMagnitude ]] -- line: 796
                if arg33.magnitude == 0 then
                    return Vector3.new(0, 0, 0)
                end

                return arg33.Unit * math.min(arg33.Magnitude, arg34)
            end

            local function Slide() -- line: 801
                -- upvalues:
                --  [1] v116 (ref)
                --  [2] v19 (ref)
                --  [3] v23 (ref)
                --  [4] v24 (ref)
                --  [5] v1 (copy)
                --  [6] Sounds (copy)
                --  [7] Events (copy)
                --  [8] v117 (ref)
                --  [9] ReplicatedStorage (copy)
                --  [10] HumanoidRootPart (copy)
                --  [11] Shared_m_1 (copy)
                --  [12] Humanoid (copy)
                --  [13] animationTrack (copy)
                --  [14] children_1 (copy)
                --  [15] Name_1 (ref)
                --  [16] Raycast_m (copy)
                --  [17] Debris (copy)
                --  [18] StartJumpCooldown (copy)

                if v116 or _G.CharacterStates.NoSlide then
                    return
                end

                if
                    v19 == false
                    and v23 == true
                    and v24
                    and not _G.CharacterStates.PreparingSwing
                    and not _G.CharacterStates.Falling
                    and _G.CharacterStates.AutoRotate
                    and not _G.CharacterStates.Reloading
                    and not _G.CharacterStates.Carrying
                    and not v1:FindFirstChild("CarryWeld")
                    and not v1:FindFirstChild("CarryingPlr")
                    and not _G.CharacterStates.Finishing
                    and not _G.CharacterStates.Ragdolled
                then
                    v116 = true
                    v19 = true
                    v1:SetAttribute("Sliding", true)
                    local v118 = _G.CharacterStates.PowerSlide

                    if v118 then
                        v118 = not _G.CharacterStates.PowerSlideCD
                    end

                    local v119 = if not v118 then 0.97 else 0.995
                    local v120 = if not v118 then 4 else 25

                    if v118 then
                        Sounds.Booster:Play()
                        Events.Player.GearAbility:FireServer("Slide", true)
                    end

                    v117 = true
                    Events.Player.Stamina:FireServer(5)
                    local v121 = ReplicatedStorage.Particles.Slide:Clone()
                    v121.Parent = HumanoidRootPart
                    local maximum = math.max(
                        Shared_m_1.GetScaledStats(_G.CharacterStates).SlideSpeed or 1,
                        0.15
                    )
                    local ActionVelocity_BodyVelocity = Instance.new("BodyVelocity")
                    ActionVelocity_BodyVelocity.Name = "ActionVelocity"
                    ActionVelocity_BodyVelocity.MaxForce = Vector3.new(15000, 0, 15000)
                    ActionVelocity_BodyVelocity.Velocity = Humanoid.MoveDirection * (20 + v120) * math.clamp(
                        Humanoid.WalkSpeed / 25,
                        1,
                        2
                    ) * maximum
                    ActionVelocity_BodyVelocity.Parent = HumanoidRootPart
                    animationTrack:Play(0.25)
                    Sounds.SlideLoop:Play()
                    local v123 = nil

                    for _ = 1, 10 do
                        v123 = children_1[math.random(#children_1)]

                        if v123.Name ~= Name_1 then
                            break
                        end
                    end

                    Name_1 = v123.Name
                    v123:Play()
                    v120 = HumanoidRootPart.Position
                    local Position = HumanoidRootPart.Position

                    while true do
                        if not task.wait(0.025) then
                            break
                        end

                        ActionVelocity_BodyVelocity.Velocity *= v119
                        local v125 = true

                        if not v118 then
                            v125 = Humanoid.FloorMaterial ~= Enum.Material.Air or Raycast_m.CastRay(
                                HumanoidRootPart.Position,
                                Vector3.new(0, -4, 0),
                                { CanCollide = false }
                            )

                            if Position.Y + 1 < HumanoidRootPart.Position.Y then
                                break
                            end
                        end

                        local Magnitude = (v120 - HumanoidRootPart.Position).Magnitude

                        if
                            ActionVelocity_BodyVelocity.Velocity.Magnitude < 3
                            or not v125
                            or v19 == false
                            or not _G.CharacterStates.AutoRotate
                            or Magnitude < math.min(maximum, 1) * 0.25
                            or _G.CharacterStates.NoSlide
                        then
                            break
                        end

                        if v120.Y - HumanoidRootPart.Position.Y > 0.25 then
                            local v126 = ActionVelocity_BodyVelocity.Velocity * ((v120.Y - HumanoidRootPart.Position.Y) * 15)
                            local v127 = v126.Unit * math.min(
                                v126.Magnitude,
                                math.min(maximum, 1) * 20
                            )

                            if ActionVelocity_BodyVelocity.Velocity.Magnitude < v127.Magnitude then
                                ActionVelocity_BodyVelocity.Velocity = v127
                            end
                        end

                        v120 = HumanoidRootPart.Position
                    end

                    v123:Stop()
                    Sounds.SlideLoop:Stop()
                    v121.Smoke.Enabled = false
                    Debris:AddItem(v121, 2)
                    animationTrack:Stop(0.25)
                    ActionVelocity_BodyVelocity:Destroy()

                    if v118 then
                        Events.Player.GearAbility:FireServer("Slide", false)
                    end

                    StartJumpCooldown()
                    v1:SetAttribute("Sliding", false)
                    v19 = false
                    task.delay(0.5, function() -- line: 914
                        -- upvalues:
                        --  [1] v116 (ref)
                        --  [2] v117 (ref)

                        v116 = false
                        task.wait(1)
                        v117 = false
                    end)
                end
            end

            local t_33 = { "Cash", "Bank", "Valuables", "Bounty" }
            local Stats = Parent:WaitForChild("Minimap"):WaitForChild("Stats")

            local function UpdateCurrency(arg35, arg36) -- line: 929
                -- upvalues:
                --  [1] Stats (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo (copy)
                --  [4] tweenInfo_4 (copy)
                --  [5] FormatNumber_m (copy)

                if not arg35 or not arg36 then
                    return
                end

                local v128 = Stats:FindFirstChild(arg35)

                if v128 then
                    local v129 = v128:GetAttribute("LastValue") or 0
                    local absoluteValue = math.abs(arg36 - v129)

                    if
                        v128:GetAttribute("LastValue")
                        and v128:FindFirstChild("AddedText")
                        and (arg36 > v129 or arg36 < v129)
                    then
                        TweenService:Create(v128.AddedText, tweenInfo, { TextTransparency = 0 }):Play()
                        TweenService:Create(v128.ValueText, tweenInfo_4, { TextTransparency = 1 }):Play()
                        TweenService:Create(
                            v128.FullValueText,
                            tweenInfo_4,
                            { TextTransparency = 1 }
                        ):Play()

                        if not v128.AddedText:GetAttribute("DefaultColor") then
                            v128.AddedText:SetAttribute("DefaultColor", v128.AddedText.TextColor3)
                        end

                        if arg36 > v129 then
                            v128.AddedText.TextColor3 = v128.AddedText:GetAttribute("DefaultColor")
                            v128.AddedText.Text = "+$" .. FormatNumber_m.Separate(absoluteValue)
                        elseif arg36 < v129 then
                            v128.AddedText.TextColor3 = Color3.fromRGB(255, 155, 155)
                            v128.AddedText.Text = "-$" .. FormatNumber_m.Separate(absoluteValue)
                        end

                        task.delay(1, function() -- line: 961
                            -- upvalues:
                            --  [1] TweenService (ref)
                            --  [2] v128 (copy)
                            --  [3] tweenInfo (ref)
                            --  [4] tweenInfo_4 (ref)

                            TweenService:Create(v128.AddedText, tweenInfo, { TextTransparency = 1 }):Play()
                            TweenService:Create(
                                v128.ValueText,
                                tweenInfo_4,
                                { TextTransparency = 0 }
                            ):Play()
                            TweenService:Create(
                                v128.FullValueText,
                                tweenInfo_4,
                                { TextTransparency = 1 }
                            ):Play()
                        end)
                    end

                    v128.FullValueText.Text = "$" .. FormatNumber_m.Separate(arg36)
                    v128.ValueText.Text = "$" .. FormatNumber_m.Abbreviate(arg36)
                    v128:SetAttribute("LastValue", arg36)
                end
            end

            for _, val_5 in pairs(t_33) do
                UpdateCurrency(val_5, v2:GetAttribute(val_5))
                local v130 = Stats:FindFirstChild(val_5)

                if v130 then
                    v130.MouseEnter:Connect(function() -- line: 983
                        -- upvalues:
                        --  [1] TweenService (copy)
                        --  [2] v130 (copy)
                        --  [3] tweenInfo_4 (copy)

                        TweenService:Create(v130.ValueText, tweenInfo_4, { TextTransparency = 1 }):Play()
                        TweenService:Create(
                            v130.FullValueText,
                            tweenInfo_4,
                            { TextTransparency = 0 }
                        ):Play()

                        if v130:FindFirstChild("AddedText") then
                            TweenService:Create(
                                v130.AddedText,
                                tweenInfo_4,
                                { TextTransparency = 1 }
                            ):Play()
                        end
                    end)
                    v130.MouseLeave:Connect(function() -- line: 989
                        -- upvalues:
                        --  [1] TweenService (copy)
                        --  [2] v130 (copy)
                        --  [3] tweenInfo_4 (copy)

                        TweenService:Create(v130.ValueText, tweenInfo_4, { TextTransparency = 0 }):Play()
                        TweenService:Create(
                            v130.FullValueText,
                            tweenInfo_4,
                            { TextTransparency = 1 }
                        ):Play()

                        if v130:FindFirstChild("AddedText") then
                            TweenService:Create(
                                v130.AddedText,
                                tweenInfo_4,
                                { TextTransparency = 1 }
                            ):Play()
                        end
                    end)
                end
            end

            Stats:WaitForChild("Cash"):WaitForChild("DropCash").MouseButton1Click:Connect(function() -- line: 1000
                -- upvalues:
                --  [1] Players (copy)
                --  [2] v2 (copy)
                --  [3] ReplicatedStorage (copy)
                --  [4] Events (copy)

                local CASHDROPRANGE = Players:GetAttribute("CASH_DROP_RANGE")

                if v2:GetAttribute("Cash") < 1 then
                    ReplicatedStorage.Notify:Fire("Not enough cash to drop", "Warning")

                    return
                end

                local v131 = ReplicatedStorage.Prompt:Invoke(
                    "DROPPING CASH",
                    "How much cash would you like to drop?",
                    NumberRange.new(
                        CASHDROPRANGE.Min,
                        (math.clamp(v2:GetAttribute("Cash"), CASHDROPRANGE.Min, CASHDROPRANGE.Max))
                    )
                )

                if v131 then
                    Events.Player.DropMoney:FireServer(v131)
                end
            end)
            local LevelFrame = Parent:WaitForChild("LevelFrame")
            local Level = LevelFrame:WaitForChild("Level")
            local LevelUp = LevelFrame:WaitForChild("LevelUp")
            local MaxLevel = LevelFrame:WaitForChild("MaxLevel")
            local XpFrame = LevelFrame:WaitForChild("XpFrame")
            local tweenInfo_12 = TweenInfo.new(
                0.25,
                Enum.EasingStyle.Sine,
                Enum.EasingDirection.Out
            )
            local tweenInfo_13 = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
            local tweenInfo_14 = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
            local v132 = false
            local T_m = require(script.t)
            script.t:Destroy()
            local v133 = 0
            local v134 = 0
            local v135 = false
            local v136 = true

            local function UpdateLevel(arg37, arg38, arg39) -- line: 1038
                -- upvalues:
                --  [1] STARTXP (copy)
                --  [2] XPMODIFIER (copy)
                --  [3] Level (copy)
                --  [4] TweenService (copy)
                --  [5] tweenInfo_12 (copy)
                --  [6] v133 (ref)
                --  [7] v134 (ref)
                --  [8] v135 (ref)
                --  [9] v132 (ref)
                --  [10] v136 (ref)
                --  [11] Sounds (copy)
                --  [12] v2 (copy)
                --  [13] tweenInfo_14 (copy)
                --  [14] tweenInfo_13 (copy)
                --  [15] MAXLEVEL (copy)
                --  [16] MaxLevel (copy)

                local floorValue = math.floor(STARTXP * XPMODIFIER ^ arg37)
                arg38 = math.floor(arg38)
                Level.LevelBox.LevelText.Text = arg37
                Level.XpBar.XpText.Text = arg38 .. "/" .. floorValue .. " XP"
                local t_34 = { Size = UDim2.new(arg38 / floorValue, 0, 1, 0) }
                TweenService:Create(Level.XpBar.CountingBar, tweenInfo_12, t_34):Play()
                v133 = arg37

                if arg38 > v134 then
                    v134 = arg38

                    if not v135 then
                        v135 = true
                        local v140 = arg38
                        local v141 = 1

                        repeat
                            if not task.wait(0.1) then
                                break
                            end

                            if v140 < v134 then
                                v140 = v134
                                v141 = 1
                            end

                            if arg37 ~= v133 then
                                break
                            end

                            v141 -= 0.1
                        until v141 <= 0 and not v132

                        if not v136 then
                            Sounds.XpAdd:Play()
                            Sounds.XpCount:Play()
                        else
                            v136 = false
                        end

                        floorValue = math.floor(STARTXP * XPMODIFIER ^ v2:GetAttribute("Level"))
                        v134 = v2:GetAttribute("Xp")
                        local t_35 = { Size = UDim2.new(v134 / floorValue, 0, 1, 0) }
                        TweenService:Create(Level.XpBar.Bar, tweenInfo_14, t_35):Play()
                        local t_36 = { Offset = Vector2.new(v134 / floorValue, 0) }
                        TweenService:Create(Level.XpBar.XpText.Bar, tweenInfo_14, t_36):Play()
                        v135 = false
                    end
                else
                    v134 = arg38
                end

                if arg39 then
                    local t_37 = { Size = UDim2.new(v134 / floorValue, 0, 1, 0) }
                    TweenService:Create(Level.XpBar.Bar, tweenInfo_13, t_37):Play()
                    local t_38 = { Offset = Vector2.new(v134 / floorValue, 0) }
                    TweenService:Create(Level.XpBar.XpText.Bar, tweenInfo_13, t_38):Play()
                end

                if arg37 >= MAXLEVEL then
                    Level.Visible = false
                    MaxLevel.Visible = true
                end
            end

            local Level_1 = v2:GetAttribute("Level")
            UpdateLevel(Level_1, v2:GetAttribute("Xp"), true)
            MaxLevel.LevelBox.TextLabel.Text = MAXLEVEL

            local function AddXpFrame(arg40, arg41, arg42) -- line: 1107
                -- upvalues:
                --  [1] XpFrame (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo_12 (copy)

                local children_2 = XpFrame.XpList:GetChildren()

                if #children_2 > 4 then
                    for key_6, val_6 in pairs(children_2) do
                        if val_6.Name == "Xp" then
                            table.remove(children_2, key_6)
                            val_6:Destroy()
                        end

                        if #children_2 <= 4 then
                            break
                        end
                    end
                end

                local v152 = script.Frames.Xp:Clone()
                v152.Title.Text = arg41
                v152.Amount.Text = if typeof(arg40) == "string" then arg40 else "+" .. arg40 .. " XP"

                if arg42 then
                    v152.Shine.ImageColor3 = arg42
                    v152.Title.TextColor3 = arg42
                    v152.Amount.TextColor3 = arg42
                end

                v152.Parent = XpFrame.XpList
                TweenService:Create(v152.Shine, tweenInfo_12, { ImageTransparency = 0 }):Play()
                TweenService:Create(v152.Title, tweenInfo_12, { TextTransparency = 0.15 }):Play()
                TweenService:Create(v152.Amount, tweenInfo_12, { TextTransparency = 0.15 }):Play()
                task.delay(0.1, function() -- line: 1139
                    -- upvalues:
                    --  [1] v152 (copy)
                    --  [2] TweenService (ref)
                    --  [3] tweenInfo_12 (ref)

                    if v152 and v152:FindFirstChild("Shine") then
                        TweenService:Create(v152.Shine, tweenInfo_12, { ImageTransparency = 0.9 }):Play()
                    end
                end)
            end

            local function CleanupXpFrames() -- line: 1145
                -- upvalues:
                --  [1] XpFrame (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo_12 (copy)

                for _, child in pairs(XpFrame.XpList:GetChildren()) do
                    if child.Name == "Xp" then
                        TweenService:Create(child, tweenInfo_12, { Size = UDim2.new(1, 0, 0, 0) }):Play()
                        TweenService:Create(child.Shine, tweenInfo_12, { ImageTransparency = 1 }):Play()
                        TweenService:Create(child.Title, tweenInfo_12, { TextTransparency = 1 }):Play()
                        TweenService:Create(child.Amount, tweenInfo_12, { TextTransparency = 1 }):Play()
                        task.delay(0.5, function() -- line: 1154
                            -- upvalues:
                            --  [1] child (copy)

                            child:Destroy()
                        end)
                    end
                end
            end

            local function LevelUp_1(arg43, arg44) --[[ LevelUp ]] -- line: 1161
                -- upvalues:
                --  [1] UpdateLevel (copy)
                --  [2] Sounds (copy)
                --  [3] LevelUp (copy)
                --  [4] FormatNumber_m (copy)
                --  [5] LEVELUPCASHMODIFIER (copy)
                --  [6] ItemDatabase_m (copy)
                --  [7] ReplicatedStorage (copy)
                --  [8] T_m (copy)
                --  [9] Level (copy)
                --  [10] MaxLevel (copy)
                --  [11] XpFrame (copy)

                UpdateLevel(arg43, arg44, true)
                Sounds.Level:Play()
                LevelUp.LevelLabel.Text = arg43
                LevelUp.MoneyLabel.Text = "+$" .. FormatNumber_m.Separate(
                    arg43 * LEVELUPCASHMODIFIER
                )

                for _, child_1 in pairs(LevelUp.UnlockedFrame:GetChildren()) do
                    if child_1:IsA("Frame") then
                        child_1:Destroy()
                    end
                end

                local v158 = false

                for key_9, val_7 in pairs(ItemDatabase_m) do
                    if val_7.Requirements.Level == arg43 and val_7.Price.Buy then
                        v158 = true
                        local v159 = script.Frames.UnlockedItem:Clone()
                        v159.TextLabel.Text = key_9:upper()
                        local Icon = val_7.Icon
                        local ItemIcon = v159.ItemIcon

                        if not Icon then
                            Icon = ItemDatabase_m.Default.Icon
                        end

                        ItemIcon.Image = Icon
                        v159.Parent = LevelUp.UnlockedFrame
                    end
                end

                if ReplicatedStorage:GetAttribute("NoLevelUpRewards") then
                    LevelUp.TextLabel.Position = UDim2.new(0.667, 0, 0.3, 0)
                    LevelUp.MoneyLabel.Text = ""
                    v158 = false
                else
                    LevelUp.TextLabel.Position = UDim2.new(0.667, 0, 0.086, 0)
                end

                T_m.Level(
                    LevelUp,
                    Level,
                    MaxLevel,
                    XpFrame,
                    v158
                )
            end

            local v161 = 0
            Events.Player.Xp.OnClientEvent:Connect(function(arg45, arg46, arg47, arg48) -- line: 1202
                -- upvalues:
                --  [1] AddXpFrame (copy)
                --  [2] Sounds (copy)
                --  [3] MedalClipper_m (copy)
                --  [4] v132 (ref)
                --  [5] TweenService (copy)
                --  [6] XpFrame (copy)
                --  [7] tweenInfo_12 (copy)
                --  [8] v161 (ref)
                --  [9] CleanupXpFrames (copy)

                AddXpFrame(arg46, arg45, arg47)
                Sounds.Xp:Play()

                if typeof(arg46) ~= "number" then
                    arg46 = 0
                end

                if arg48 == "PlayerKill" then
                    MedalClipper_m:TriggerClip(
                        "KZ_player_kill",
                        "Recorded kill in Killzone",
                        { duration = 30, captureDelayMs = 5000 }
                    )
                elseif arg48 == "PlayerAssist" then
                    MedalClipper_m:TriggerClip(
                        "KZ_player_assist",
                        "Recorded assist in Killzone",
                        { duration = 30, captureDelayMs = 5000 }
                    )
                end

                if arg47 == Color3.fromRGB(255, 55, 55) then
                    Sounds.KillFeed.Kill:Play()
                    Sounds.KillFeed.Kill2:Play()
                    Sounds.KillFeed.Killed:Play()
                elseif arg47 == Color3.fromRGB(255, 174, 61) then
                    Sounds.KillFeed.Kill:Play()
                    Sounds.KillFeed.Kill2:Play()
                    Sounds.KillFeed.Assisted:Play()
                end

                if not v132 then
                    v132 = true
                    TweenService:Create(
                        XpFrame.Total.Shine,
                        tweenInfo_12,
                        { ImageTransparency = 0 }
                    ):Play()
                    TweenService:Create(XpFrame.Total.Title, tweenInfo_12, { TextTransparency = 0 }):Play()
                    TweenService:Create(
                        XpFrame.Total.XpText,
                        tweenInfo_12,
                        { TextTransparency = 0 }
                    ):Play()
                    task.delay(0.1, function() -- line: 1238
                        -- upvalues:
                        --  [1] TweenService (ref)
                        --  [2] XpFrame (ref)
                        --  [3] tweenInfo_12 (ref)

                        TweenService:Create(
                            XpFrame.Total.Shine,
                            tweenInfo_12,
                            { ImageTransparency = 0.9 }
                        ):Play()
                    end)
                    v161 = arg46
                    XpFrame.Total.XpText.Text = "+" .. v161 .. " XP"
                    local v162 = 3
                    local v163 = v161

                    repeat
                        if not task.wait(0.1) then
                            break
                        end

                        XpFrame.Total.XpText.Text = "+" .. v161 .. " XP"

                        if v163 < v161 then
                            v163 = v161
                            v162 = 3
                        end

                        v162 -= 0.1
                    until v162 <= 0

                    TweenService:Create(
                        XpFrame.Total.Shine,
                        tweenInfo_12,
                        { ImageTransparency = 1 }
                    ):Play()
                    TweenService:Create(XpFrame.Total.Title, tweenInfo_12, { TextTransparency = 1 }):Play()
                    TweenService:Create(
                        XpFrame.Total.XpText,
                        tweenInfo_12,
                        { TextTransparency = 1 }
                    ):Play()
                    CleanupXpFrames()
                    v132 = false

                    return
                end

                v161 += arg46
            end)
            local Hunger = LimbStatus:WaitForChild("Extra"):WaitForChild("Hunger")
            local Thirst = LimbStatus:WaitForChild("Extra"):WaitForChild("Thirst")
            local _ = {
                Hunger = Color3.fromRGB(255, 174, 61),
                Thirst = Color3.fromRGB(71, 145, 255),
                Critical = Color3.fromRGB(255, 55, 55)
            }

            local function UpdateNourishment(arg49, arg50) -- line: 1289
                -- upvalues:
                --  [1] math_clamp (copy)
                --  [2] TweenService (copy)
                --  [3] Hunger (copy)
                --  [4] tweenInfo (copy)
                --  [5] Thirst (copy)

                local t_41 = { Size = UDim2.new(1, 0, math_clamp(arg49 / 100, 0, 1), 0) }
                TweenService:Create(Hunger.Bar, tweenInfo, t_41):Play()
                local t_42 = { Size = UDim2.new(1, 0, math_clamp(arg50 / 100, 0, 1), 0) }
                TweenService:Create(Thirst.Bar, tweenInfo, t_42):Play()
            end

            local Hunger_1 = v2:GetAttribute("Hunger")
            UpdateNourishment(Hunger_1, v2:GetAttribute("Thirst"))
            local v166 = 0

            local _ = function(arg51) --[[ TweenHipHeight ]] -- line: 1305
                -- upvalues:
                --  [1] v166 (ref)
                --  [2] TweenService (copy)
                --  [3] Humanoid (copy)
                --  [4] tweenInfo_1 (copy)

                if v166 ~= arg51 then
                    v166 = arg51
                    TweenService:Create(Humanoid, tweenInfo_1, { HipHeight = arg51 }):Play()
                end
            end

            TweenInfo.new(0.75, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local Blood = workspace:WaitForChild("Debris"):WaitForChild("Blood")
            Blood:ClearAllChildren()
            local t_44 = {
                "rbxassetid://10545730058",
                "rbxassetid://10545730466",
                "rbxassetid://10545729090",
                "rbxassetid://10545729411",
                "rbxassetid://10545643017",
                "rbxassetid://10545741009",
                "rbxassetid://10545729090",
                "rbxassetid://10545729411",
                "rbxassetid://10545643017",
                "rbxassetid://10545741009"
            }

            local function MakeBlood(
                arg52,
                arg53,
                arg54,
                arg55,
                arg56
            ) -- line: 1320
                -- upvalues:
                --  [1] ReducedEffects_m (copy)
                --  [2] Blood (copy)
                --  [3] ReplicatedStorage (copy)
                --  [4] BloodEffects_m (copy)
                --  [5] Debris (copy)
                --  [6] Raycast_m (copy)
                --  [7] WorldToGui_m (copy)
                --  [8] t_44 (copy)

                local v167 = _G.Settings

                if v167 then
                    v167 = ReducedEffects_m.GetVideo("Max_blood")
                end

                if v167 and v167 <= #Blood:GetChildren() then
                    return
                end

                if not arg54 then
                    arg54 = 1
                end

                local v168 = "LookVector"
                v168 = arg55 or v168
                v167 = ReplicatedStorage.BloodStuff.BloodDrop:Clone()
                BloodEffects_m.Recolor(v167, arg56)
                v167.CollisionGroup = "DontCollideWithPlayers"
                v167.Position = arg52.Position
                Debris:AddItem(v167, 5)
                v167.Touched:Connect(function(otherPart: BasePart) -- line: 1337
                    -- upvalues:
                    --  [1] v167 (copy)
                    --  [2] Raycast_m (ref)
                    --  [3] arg52 (copy)
                    --  [4] v168 (ref)
                    --  [5] WorldToGui_m (ref)
                    --  [6] t_44 (ref)

                    if
                        v167.Anchored == false
                        and otherPart.CanCollide == true
                        and otherPart.Anchored == true
                        and otherPart.Transparency ~= 1
                        and otherPart:IsA("Part")
                    then
                        local v169 = Raycast_m.CastRay(
                            v167.Position,
                            v167.AssemblyLinearVelocity.Unit * 2,
                            { CanCollide = false }
                        ) or Raycast_m.CastRay(
                            v167.Position,
                            arg52[v168] / 2,
                            { CanCollide = false }
                        ) or Raycast_m.CastRay(
                            v167.Position,
                            Vector3.new(0, -5, 0),
                            { CanCollide = false }
                        )

                        if v169 and v169.Instance.Anchored then
                            local randomValue_1 = math.random(200, 225)
                            local randomValue_2 = math.random(130, 150)
                            local v170 = WorldToGui_m
                            local v171 = v169.Instance
                            local Position_1 = v169.Position
                            local v173 = t_44[math.random(#t_44)]
                            v170:MakeGui(
                                v171,
                                Position_1,
                                v173,
                                Color3.fromRGB(randomValue_1, randomValue_1, randomValue_1),
                                math.random(50, 80) / 10,
                                math.random(50, 80) / 10,
                                true,
                                Color3.fromRGB(randomValue_2, randomValue_2, randomValue_2)
                            )
                        end

                        if v167.Parent then
                            v167.PE:Emit(5)
                            v167.Trail.Enabled = false
                            v167.Anchored = true
                            v167.Transparency = 1
                            task.wait(0.5)
                        end

                        v167:Destroy()
                    end
                end)
                v167.Parent = Blood

                if arg53 then
                    local v176 = math.random(-10, 10) / 100
                    v167:ApplyImpulse(
                        Vector3.new(v176, math.random(50, 150) / 1000, math.random(-10, 10) / 100) * arg54
                    )
                else
                    local v180 = arg52[v168] * math.random(15, 35) / 100
                    local v181 = math.random(-10, 10) / 100
                    v167:ApplyImpulse(
                        v180 + Vector3.new(
                            v181,
                            math.random(-20, 20) / 100,
                            math.random(-10, 10) / 100
                        ) * arg54
                    )
                end
            end

            local function GiveHurtFeedback(arg58) -- line: 1378
                -- upvalues:
                --  [1] UnderScreenEffects (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo (copy)
                --  [4] Sounds (copy)
                --  [5] Lighting (copy)
                --  [6] SoundService (copy)
                --  [7] tweenInfo_3 (copy)
                --  [8] tweenInfo_2 (copy)
                --  [9] tweenInfo_9 (copy)

                if arg58 == "BrokenBone" then
                    UnderScreenEffects.LostLimb.BackgroundTransparency = 0
                    TweenService:Create(
                        UnderScreenEffects.LostLimb,
                        tweenInfo,
                        { ImageTransparency = 0.25, BackgroundTransparency = 1 }
                    ):Play()
                    Sounds.BoneBreak:Play()
                    Lighting.Blur.Size = 54
                    TweenService:Create(Lighting.Blur, tweenInfo, { Size = 0 }):Play()
                    SoundService.GeneralSoundGroup.Eq.Enabled = true
                    SoundService.GeneralSoundGroup.Eq.HighGain = -30
                    SoundService.GeneralSoundGroup.Eq.MidGain = -5
                    TweenService:Create(
                        SoundService.GeneralSoundGroup.Eq,
                        tweenInfo_3,
                        { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
                    ):Play()
                    Sounds.HeartbeatFast:Play()
                    Sounds.HeartbeatFast.Volume = 0.75
                    Lighting.CC2.TintColor = Color3.new(1, 0.5, 0.5)
                    Lighting.CC2.Contrast = 0.5
                    local t_45 = { TintColor = Color3.new(1, 1, 1), Contrast = 0 }
                    TweenService:Create(Lighting.CC2, tweenInfo_2, t_45):Play()
                    TweenService:Create(
                        Sounds.HeartbeatFast,
                        tweenInfo_3,
                        { Volume = 0, Playing = false }
                    ):Play()
                    task.delay(0.5, function() -- line: 1403
                        -- upvalues:
                        --  [1] TweenService (ref)
                        --  [2] UnderScreenEffects (ref)
                        --  [3] tweenInfo_3 (ref)

                        TweenService:Create(
                            UnderScreenEffects.LostLimb,
                            tweenInfo_3,
                            { ImageTransparency = 1 }
                        ):Play()
                    end)

                    return
                end

                if arg58 == "LimbMissing" then
                    UnderScreenEffects.LostLimb.BackgroundTransparency = 0
                    TweenService:Create(
                        UnderScreenEffects.LostLimb,
                        tweenInfo_9,
                        { ImageTransparency = 0, BackgroundTransparency = 1 }
                    ):Play()
                    Sounds.BoneBreak:Play()
                    Sounds.Dismember:Play()
                    Lighting.Blur.Size = 54
                    TweenService:Create(Lighting.Blur, tweenInfo_9, { Size = 0 }):Play()
                    SoundService.GeneralSoundGroup.Eq.Enabled = true
                    SoundService.GeneralSoundGroup.Eq.HighGain = -30
                    SoundService.GeneralSoundGroup.Eq.MidGain = -5
                    TweenService:Create(
                        SoundService.GeneralSoundGroup.Eq,
                        tweenInfo_3,
                        { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
                    ):Play()
                    Sounds.HeartbeatFast:Play()
                    Sounds.HeartbeatFast.Volume = 1.25
                    Lighting.CC2.TintColor = Color3.new(1, 0.35, 0.35)
                    Lighting.CC2.Contrast = 0.5
                    local t_46 = { TintColor = Color3.new(1, 1, 1), Contrast = 0 }
                    TweenService:Create(Lighting.CC2, tweenInfo_2, t_46):Play()
                    TweenService:Create(
                        Sounds.HeartbeatFast,
                        tweenInfo_3,
                        { Volume = 0, Playing = false }
                    ):Play()
                    task.delay(0.5, function() -- line: 1431
                        -- upvalues:
                        --  [1] TweenService (ref)
                        --  [2] UnderScreenEffects (ref)
                        --  [3] tweenInfo_3 (ref)

                        TweenService:Create(
                            UnderScreenEffects.LostLimb,
                            tweenInfo_3,
                            { ImageTransparency = 1 }
                        ):Play()
                    end)
                end
            end

            local v188 = nil
            local t_47 = {}
            local t_48 = {}
            Humanoid.Running:Connect(function(speed: number) -- line: 1443
                -- upvalues:
                --  [1] v188 (ref)

                v188 = speed
            end)
            local t_49 = {}
            task.spawn(function() -- line: 1452
                -- upvalues:
                --  [1] t_49 (copy)
                --  [2] Events (copy)

                while true do
                    if not task.wait(10) then
                        break
                    end

                    for _, val_8 in pairs(game.Players:GetPlayers()) do
                        if val_8.Character and val_8.Character:FindFirstChild("Head") then
                            if
                                t_49[val_8.Name]
                                and (not t_49[val_8.Name][1] or not t_49[val_8.Name][2] or not t_49[val_8.Name][1].Parent)
                            then
                                t_49[val_8.Name][2]:Disconnect()
                                t_49[val_8.Name] = nil
                            end

                            if not t_49[val_8.Name] then
                                t_49[val_8.Name] = {
                                    val_8.Character.Head,
                                    val_8.Character.Head:GetPropertyChangedSignal("Size"):Connect(
                                        function() -- line: 1461
                                            -- upvalues:
                                            --  [1] Events (ref)

                                            Events.Player.WalkSpeed:FireServer(20)
                                        end
                                    )
                                }
                            end
                        end
                    end

                    for key_11, val_9 in pairs(t_49) do
                        if not game.Players:FindFirstChild(key_11) then
                            val_9[2]:Disconnect()
                            t_49[key_11] = nil
                        end
                    end
                end
            end)
            local tweenInfo_16 = TweenInfo.new(
                0.5,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.InOut
            )
            local tweenInfo_17 = TweenInfo.new(
                0.25,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.InOut
            )
            local v191 = nil
            local v192 = nil
            local CutscenePart = v1:WaitForChild("CutscenePart")
            local NumberValue = Instance.new("NumberValue")
            local v193 = nil
            local raycastParams_1 = RaycastParams.new()
            raycastParams_1.FilterType = Enum.RaycastFilterType.Exclude
            raycastParams_1.FilterDescendantsInstances = {
                workspace.Terrain,
                workspace.Chars,
                workspace.NPCs
            }
            raycastParams_1.CollisionGroup = "DontCollideWithPlayers"
            RunService.RenderStepped:Connect(function() -- line: 1497
                -- upvalues:
                --  [1] v25 (ref)
                --  [2] v191 (ref)
                --  [3] v192 (ref)
                --  [4] CutscenePart (copy)
                --  [5] v193 (ref)
                --  [6] CurrentCamera (copy)
                --  [7] NumberValue (copy)
                --  [8] Torso (copy)
                --  [9] raycastParams_1 (copy)
                --  [10] v17 (ref)
                --  [11] v18 (ref)
                --  [12] t_4 (copy)

                if v25 and not v191 then
                    v192 = nil
                end

                local v194 = v191 and v191.CFrame or v192 or CutscenePart.CFrame

                if v193 then
                    CurrentCamera.CFrame = v193:Lerp(v194, NumberValue.Value)
                else
                    CurrentCamera.CFrame = CurrentCamera.CFrame:Lerp(v194, NumberValue.Value)
                end

                if v25 and not v191 then
                    v194 = workspace:Blockcast(
                        CFrame.new(Torso.Position, CurrentCamera.CFrame.Position) * CFrame.new(
                            0,
                            0,
                            3
                        ),
                        Vector3.new(5, 3, 0),
                        CurrentCamera.CFrame.Position - Torso.Position,
                        raycastParams_1
                    )

                    if v194 and v194.Instance:IsA("BasePart") then
                        v194.Instance.LocalTransparencyModifier = 0.8
                        local FilterDescendantsInstances = raycastParams_1.FilterDescendantsInstances
                        table.insert(FilterDescendantsInstances, v194.Instance)
                        raycastParams_1.FilterDescendantsInstances = FilterDescendantsInstances
                    end
                end

                if v17 >= 0.01 then
                    local v200 = tick() * 1.25
                    local sine = math.sin(v200)
                    local cosine = math.cos(v200)
                    local sine_1 = math.sin(v200)
                    local v201 = CFrame.new(sine / 8, cosine / 6, sine_1 / 8) * CFrame.Angles(
                        0,
                        0,
                        sine_1 / 35
                    )
                    local v202 = tick() * 10
                    local sine_2 = math.sin(v202)
                    local cosine_1 = math.cos(v202)
                    local sine_3 = math.sin(v202)
                    v201 *= CFrame.new(sine_2 / 24, cosine_1 / 28, sine_3 / 24) * CFrame.Angles(
                        0,
                        0,
                        sine_3 / 100
                    )
                    local v203 = CurrentCamera
                    v203.CFrame = v203.CFrame * CFrame.new():Lerp(v201, v17)
                end

                local v206 = v17
                v17 = v206 + (v18 - v206) * 0.01

                for _, val_10 in pairs(t_4) do
                    local v210 = CurrentCamera.CFrame * CFrame.Angles(0, 0, val_10.Tilt.Position) * CFrame.Angles(
                        0,
                        0,
                        val_10.Offset.Position.X / 5
                    ) * CFrame.new(val_10.Offset.Position)

                    if v210 == v210 then
                        CurrentCamera.CFrame = v210
                    end
                end
            end)

            local function UpdateCamPartState(arg60) -- line: 1545
                -- upvalues:
                --  [1] v25 (ref)
                --  [2] v193 (ref)
                --  [3] CurrentCamera (copy)
                --  [4] TweenService (copy)
                --  [5] NumberValue (copy)
                --  [6] tweenInfo_16 (copy)
                --  [7] ToggleCinematicMode (copy)
                --  [8] Parent (copy)
                --  [9] tweenInfo_17 (copy)
                --  [10] raycastParams_1 (copy)

                if arg60 and not v25 then
                    v25 = true
                    v193 = CurrentCamera.CFrame
                    TweenService:Create(NumberValue, tweenInfo_16, { Value = 1 }):Play()
                    ToggleCinematicMode(false, true)
                    Parent.Parent.Cutscene.Enabled = true

                    return
                end

                if not arg60 and v25 then
                    v25 = false
                    ToggleCinematicMode(true, true)
                    Parent.Parent.Cutscene.Enabled = false
                    v193 = nil
                    TweenService:Create(NumberValue, tweenInfo_17, { Value = 0 }):Play()

                    for _, val_11 in pairs(raycastParams_1.FilterDescendantsInstances) do
                        if val_11 and val_11:IsA("BasePart") then
                            val_11.LocalTransparencyModifier = 0
                        end
                    end

                    raycastParams_1.FilterDescendantsInstances = { workspace.Terrain }
                end
            end

            Events:WaitForChild("Player"):WaitForChild("SetCutscenePart").OnClientEvent:Connect(function(
                arguments
            ) -- line: 1576
                -- upvalues:
                --  [1] v191 (ref)
                --  [2] v192 (ref)
                --  [3] v25 (ref)
                --  [4] v193 (ref)
                --  [5] CurrentCamera (copy)
                --  [6] TweenService (copy)
                --  [7] NumberValue (copy)
                --  [8] tweenInfo_16 (copy)
                --  [9] ToggleCinematicMode (copy)
                --  [10] Parent (copy)
                --  [11] UpdateCamPartState (copy)

                if not arguments and v191 then
                    v192 = v191.CFrame
                end

                v191 = arguments

                if arguments then
                    v192 = nil

                    if not v25 then
                        v25 = true
                        v193 = CurrentCamera.CFrame
                        TweenService:Create(NumberValue, tweenInfo_16, { Value = 1 }):Play()
                        ToggleCinematicMode(false, true)
                        Parent.Parent.Cutscene.Enabled = true

                        return
                    end
                elseif not _G.CharacterStates or not _G.CharacterStates.PlayingCameraAnim then
                    UpdateCamPartState(false)
                end
            end)
            ReplicatedStorage:WaitForChild("Wind").Event:Connect(function(arguments_1) -- line: 1595
                -- upvalues:
                --  [1] v18 (ref)

                v18 = arguments_1
            end)

            local function UpdateStamina(arg63) -- line: 1600
                -- upvalues:
                --  [1] TweenService (copy)
                --  [2] Stamina (copy)
                --  [3] tweenInfo (copy)
                --  [4] tweenInfo_6 (copy)
                --  [5] math_ceil (copy)

                local t_53 = { Size = UDim2.new(arg63 / 100, 0, 1, 0) }
                TweenService:Create(Stamina.Bar, tweenInfo, t_53):Play()
                local t_54 = { Size = UDim2.new(arg63 / 100, 0, 1, 0) }
                TweenService:Create(Stamina.Bar2, tweenInfo_6, t_54):Play()
                local t_55 = { Offset = Vector2.new(arg63 / 100, 0) }
                TweenService:Create(Stamina.Amount.Bar, tweenInfo, t_55):Play()
                Stamina.Amount.Text = math_ceil(arg63) .. "%"
            end

            UpdateStamina(100)
            Events.Player.KB.OnClientEvent:Connect(function(arg64, arg65) -- line: 1608
                -- upvalues:
                --  [1] v1 (copy)

                if arg64 and arg64:IsDescendantOf(v1) and arg65 then
                    v1.HumanoidRootPart:ApplyImpulse(
                        (arg65 + Vector3.new(0, 1, 0)) * 25 * 0.25 * v1.HumanoidRootPart.AssemblyMass
                    )
                end
            end)

            local function RemoveProgressBar(arg66, arg67) -- line: 1617
                -- upvalues:
                --  [1] TweenService (copy)
                --  [2] tweenInfo_4 (copy)
                --  [3] tweenInfo_1 (copy)

                if arg67 then
                    arg66.Flash.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
                    arg66.TitleText.TextColor3 = Color3.new(0.8, 0.2, 0.2)
                    TweenService:Create(arg66.Bar, tweenInfo_4, { Size = arg66.Bar.Size }):Play()
                end

                local t_57 = { Position = UDim2.new(0, 0, 0.75, 0), TextTransparency = 1 }
                TweenService:Create(arg66.TitleText, tweenInfo_1, t_57):Play()
                TweenService:Create(arg66.Flash, tweenInfo_1, { BackgroundTransparency = 0 }):Play()
                task.wait(0.15)
                TweenService:Create(arg66, tweenInfo_1, { Size = UDim2.new(0, 0, 0.17, 0) }):Play()
                task.wait(0.25)
                arg66:Destroy()
            end

            local t_59 = {}

            local function MakeProgressBar(arg68, arg69) -- line: 1635
                -- upvalues:
                --  [1] t_59 (copy)
                --  [2] RemoveProgressBar (copy)
                --  [3] ProgressBars (copy)
                --  [4] TweenService (copy)
                --  [5] tweenInfo_1 (copy)

                if not arg69 then
                    return
                end

                if arg68 then
                    if t_59[arg69] then
                        task.spawn(RemoveProgressBar, t_59[arg69])
                    end

                    local v222 = script.Frames.ProgressBar:Clone()
                    v222.TitleText.Text = arg69:upper()
                    v222.Parent = ProgressBars
                    t_59[arg69] = v222
                    TweenService:Create(v222, tweenInfo_1, { Size = UDim2.new(0.99, 0, 0.17, 0) }):Play()
                    task.delay(0.15, function() -- line: 1657
                        -- upvalues:
                        --  [1] t_59 (ref)
                        --  [2] arg69 (copy)
                        --  [3] RemoveProgressBar (ref)
                        --  [4] v222 (copy)
                        --  [5] TweenService (ref)
                        --  [6] tweenInfo_1 (ref)

                        if not t_59[arg69] then
                            task.spawn(RemoveProgressBar, v222, true)

                            return
                        end

                        local t_61 = {
                            Position = UDim2.new(0, 0, -0.1, 0),
                            TextTransparency = 0.15
                        }
                        TweenService:Create(v222.TitleText, tweenInfo_1, t_61):Play()
                        TweenService:Create(v222.Flash, tweenInfo_1, { BackgroundTransparency = 1 }):Play()
                    end)
                    TweenService:Create(
                        v222.Bar,
                        TweenInfo.new(arg68, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                        { Size = UDim2.new(1, 0, 1, 0) }
                    ):Play()
                    task.wait(arg68)

                    if v222 and v222.Parent then
                        t_59[arg69] = nil
                        RemoveProgressBar(v222)

                        return
                    end
                elseif t_59[arg69] then
                    task.spawn(RemoveProgressBar, t_59[arg69], true)
                    t_59[arg69] = nil
                end
            end

            ReplicatedStorage:WaitForChild("Bar").Event:Connect(MakeProgressBar)
            Events.Player.ProgressGui.OnClientEvent:Connect(MakeProgressBar)
            local tweenInfo_19 = TweenInfo.new(
                0.25,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )
            local tweenInfo_20 = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            Events.Player.Popup.OnClientEvent:Connect(function(arg70, arg71, arg72, arg73) -- line: 1691
                -- upvalues:
                --  [1] Parent (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo_20 (copy)
                --  [4] tweenInfo_19 (copy)

                if arg70 then
                    local str = tostring(arg73 or arg70)

                    if Parent.Popups:FindFirstChild(str) then
                        Parent.Popups[str]:Destroy()
                    end

                    local v228 = Parent:WaitForChild("Popup"):Clone()
                    v228.Name = str
                    v228.Parent = Parent.Popups
                    v228.Title.Text = arg70:upper()
                    v228.Size = UDim2.new(0, 0, 1, 0)
                    v228.Flash.BackgroundTransparency = 0

                    if not arg72 then
                        arg72 = Color3.fromRGB(101, 255, 84)
                    end

                    v228.Flash.BackgroundColor3 = arg72
                    v228.Edge.ImageColor3 = arg72
                    v228.Edge2.ImageColor3 = arg72
                    v228.Shine.ImageColor3 = arg72
                    v228.Title.TextColor3 = arg72
                    TweenService:Create(
                        v228,
                        tweenInfo_20,
                        { Size = UDim2.new(1, 0, 1, 0), Visible = true }
                    ):Play()
                    TweenService:Create(v228.Flash, tweenInfo_19, { BackgroundTransparency = 1 }):Play()

                    if arg71 then
                        task.wait(arg71)

                        if not v228.Parent then
                            return
                        end

                        TweenService:Create(
                            v228,
                            tweenInfo_20,
                            { Size = UDim2.new(0, 0, 1, 0), Visible = false }
                        ):Play()
                        TweenService:Create(
                            v228.Flash,
                            tweenInfo_20,
                            { BackgroundTransparency = 0 }
                        ):Play()
                        task.wait(tweenInfo_20.Time)
                        v228:Destroy()

                        return
                    end
                elseif arg73 ~= nil then
                    local v233 = Parent.Popups:FindFirstChild((tostring(arg73)))

                    if v233 then
                        v233:Destroy()

                        return
                    end
                else
                    for _, val_12 in pairs(Parent.Popups:GetChildren()) do
                        if val_12:IsA("Frame") then
                            val_12:Destroy()
                        end
                    end
                end
            end)
            Humanoid.StateChanged:Connect(function(old, new) -- line: 1741
                -- upvalues:
                --  [1] v1 (copy)
                --  [2] v20 (ref)
                --  [3] v111 (ref)
                --  [4] HumanoidRootPart (copy)
                --  [5] v27 (ref)

                if new == Enum.HumanoidStateType.Freefall or new == Enum.HumanoidStateType.Jumping then
                    v1:SetAttribute("Falling", true)
                    v20 = false
                    v111 = HumanoidRootPart.Position.Y
                elseif new == Enum.HumanoidStateType.Landed then
                    if not (math.abs(HumanoidRootPart.Position.Y - v111) >= 1) then
                    end

                    v1:SetAttribute("Falling", false)
                    v20 = false
                elseif new == Enum.HumanoidStateType.Climbing then
                    v1:SetAttribute("Falling", false)
                    v20 = true
                else
                    v1:SetAttribute("Falling", false)
                    v20 = false
                end

                if old ~= Enum.HumanoidStateType.Jumping and new == Enum.HumanoidStateType.Freefall then
                    v27 = tick()
                end
            end)
            Events.Player.StaminaNeeded.OnClientEvent:Connect(function(arguments_2) -- line: 1773
                -- upvalues:
                --  [1] Stamina (copy)
                --  [2] TweenService (copy)
                --  [3] tweenInfo_1 (copy)

                local v235 = Stamina.StaminaNeeded:Clone()
                v235.Parent = Stamina
                v235.Size = UDim2.new(arguments_2 / 100, 0, 1, 0)
                TweenService:Create(v235, tweenInfo_1, { BackgroundTransparency = 0.5 }):Play()
                task.wait(0.25)
                TweenService:Create(v235, tweenInfo_1, { BackgroundTransparency = 1 }):Play()
                task.wait(0.25)
                v235:Destroy()
            end)
            ReplicatedStorage:WaitForChild("UI").Event:Connect(function(_) -- line: 1785
            end)
            ReplicatedStorage:WaitForChild("Blood").Event:Connect(function(
                arg78,
                arg79,
                arg80,
                arg81,
                arg82
            ) -- line: 1791
                -- upvalues:
                --  [1] MakeBlood (copy)

                for _ = 1, arg80 or 1 do
                    MakeBlood(
                        arg78,
                        arg79,
                        arg81,
                        nil,
                        arg82
                    )
                end
            end)
            local v236 = 0
            local Animation_4 = Instance.new("Animation")
            Animation_4.AnimationId = "rbxassetid://8258318705"
            local animationTrack_1 = Humanoid:WaitForChild("Animator"):LoadAnimation(Animation_4)

            local function TryDash(arg83) -- line: 1805
                -- upvalues:
                --  [1] v2 (copy)
                --  [2] v1 (copy)
                --  [3] Shared_m (copy)
                --  [4] LocalPlayer (copy)
                --  [5] Humanoid (copy)
                --  [6] v106 (ref)
                --  [7] v19 (ref)
                --  [8] ReplicatedStorage (copy)
                --  [9] HumanoidRootPart (copy)
                --  [10] StartJumpCooldown (copy)
                --  [11] Events (copy)
                --  [12] animationTrack_1 (copy)
                --  [13] Debris (copy)

                local Stamina_1 = v2:GetAttribute("Stamina")
                local v237 = Shared_m.GetRollScale(LocalPlayer)
                local v238 = v1:GetAttribute("CombatRollCooldownUntil") or 0
                local v239 = Humanoid.MoveDirection.Magnitude < 0.1 and true

                if
                    v106
                    and not v19
                    and not v1:GetAttribute("Sliding")
                    and Stamina_1 >= 10
                    and (if not v239 then not v1:GetAttribute("CombatRollDirection") and v238 <= workspace:GetServerTimeNow() and not _G.CharacterStates.Aiming and v237 > 0 and not _G.CharacterStates.Downed and not _G.CharacterStates.Stunned and not _G.CharacterStates.Carrying and not _G.CharacterStates.PlayingActionCutscene and not _G.CharacterStates.NoCombatRoll and (ReplicatedStorage:GetAttribute(
                        "GameModeLogic"
                    ) ~= "Main" or not v1:GetAttribute("Reloading")) else arg83 and not _G.CharacterStates.E and not v1:GetAttribute(
                        "CombatRollDirection"
                    ) and v238 <= workspace:GetServerTimeNow() and not _G.CharacterStates.Aiming and v237 > 0 and not _G.CharacterStates.Downed and not _G.CharacterStates.Stunned and not _G.CharacterStates.Carrying and not _G.CharacterStates.PlayingActionCutscene and not _G.CharacterStates.NoCombatRoll and (ReplicatedStorage:GetAttribute(
                        "GameModeLogic"
                    ) ~= "Main" or not v1:GetAttribute("Reloading")))
                then
                    if
                        Humanoid.Health <= 0
                        or Humanoid:GetAttribute("Died")
                        or v1:GetAttribute("Died")
                        or v1:GetAttribute("Downed")
                        or v1:GetAttribute("Ragdolled")
                        or v1:GetAttribute("Stunned")
                        or v1:GetAttribute("PlayingActionCutscene")
                        or HumanoidRootPart.Anchored
                    then
                        return
                    end

                    local v241

                    if v239 then
                        v241 = HumanoidRootPart.CFrame.LookVector
                    else
                        v241 = Humanoid.MoveDirection
                    end

                    local v242 = v241 * Vector3.new(1, 0, 1)

                    if v242.Magnitude < 0.1 then
                        return
                    end

                    v242 = v242.Unit
                    StartJumpCooldown()
                    v1:SetAttribute("CombatRollDirection", v242)
                    task.delay(0.35, function() -- line: 1853
                        -- upvalues:
                        --  [1] v1 (ref)

                        if v1.Parent then
                            v1:SetAttribute("CombatRollDirection", nil)
                        end
                    end)
                    Events.Player.Dash:FireServer(v239)
                    animationTrack_1:Play(0.1, nil, 2)
                    local v247 = ReplicatedStorage.Particles.Dash:Clone()
                    v247.Parent = workspace.Debris
                    v247.CFrame = CFrame.new(
                        HumanoidRootPart.Position,
                        HumanoidRootPart.Position + v242
                    )
                    v247.Dash:Play()

                    for _, val_13 in pairs(v247:GetChildren()) do
                        if val_13:IsA("ParticleEmitter") then
                            val_13:Emit(val_13:GetAttribute("EmitCount"))
                        end
                    end

                    local v249 = 50 * v237
                    local BodyVelocity_1 = Instance.new("BodyVelocity")
                    BodyVelocity_1.Name = "ServerDashVelocity"
                    BodyVelocity_1.MaxForce = Vector3.new(15000, 0, 15000)
                    BodyVelocity_1.Velocity = v242 * v249
                    BodyVelocity_1.Parent = HumanoidRootPart
                    Debris:AddItem(BodyVelocity_1, 0.2)
                    task.delay(0.2, function() -- line: 1890
                        -- upvalues:
                        --  [1] v247 (copy)

                        task.wait(1)
                        v247:Destroy()
                    end)
                end
            end

            InputHandler_m.RegisterKeybind(
                nil,
                "Core_quick_exit",
                { "Quick_Exit" },
                false,
                { "Began" },
                function() -- line: 1897
                    -- upvalues:
                    --  [1] ReplicatedStorage (copy)

                    ReplicatedStorage.DA:Fire()
                end
            )
            InputHandler_m.RegisterKeybind(
                nil,
                "Core_controls_began",
                { "Sprint", "Crouch" },
                false,
                { "Began" },
                function(_, arg85) -- line: 1898
                    -- upvalues:
                    --  [1] v24 (ref)
                    --  [2] v1 (copy)
                    --  [3] v236 (ref)
                    --  [4] TryDash (copy)
                    --  [5] v22 (ref)
                    --  [6] v19 (ref)
                    --  [7] v23 (ref)
                    --  [8] Slide (copy)

                    if arg85 == "Sprint" then
                        if v24 == true and _G.ToggleSprint then
                            v24 = false
                        else
                            v24 = true
                        end

                        v1:SetAttribute("RotateChar", false)
                        local v250 = if _G.CurrentInputType ~= "Mobile" then false else true

                        if (_G.ToggleSprint or v250) and tick() - v236 < 0.3 then
                            v236 = 0
                            TryDash(v250)

                            return
                        end

                        v236 = tick()

                        return
                    end

                    if arg85 == "Crouch" then
                        if v22 == true and _G.ToggleCrouch then
                            v22 = false
                            v19 = false

                            return
                        end

                        if not _G.CharacterStates.NoCrouch then
                            v22 = true

                            if v23 == true then
                                Slide()
                            end
                        end
                    end
                end
            )
            InputHandler_m.RegisterKeybind(
                nil,
                "Core_controls_ended",
                { "Sprint", "Crouch" },
                true,
                { "Ended" },
                function(_, arg87) -- line: 1929
                    -- upvalues:
                    --  [1] v24 (ref)
                    --  [2] v236 (ref)
                    --  [3] TryDash (copy)
                    --  [4] v15 (ref)
                    --  [5] v22 (ref)
                    --  [6] v19 (ref)

                    if arg87 == "Sprint" and not _G.ToggleSprint then
                        v24 = false

                        if tick() - v236 < 0.4 then
                            TryDash()

                            return
                        end
                    elseif arg87 == "Crouch" and v15 == false and not _G.ToggleCrouch then
                        v22 = false
                        v19 = false
                    end
                end
            )
            UserInputService.InputBegan:Connect(function(
                input: InputObject,
                gameProcessedEvent: boolean
            ) -- line: 1945
                -- upvalues:
                --  [1] ToggleCinematicMode (copy)
                --  [2] Parent (copy)

                if not gameProcessedEvent and input.KeyCode == Enum.KeyCode.J then
                    ToggleCinematicMode(not Parent.Enabled)
                end
            end)
            Events:WaitForChild("Player"):WaitForChild("DisableActions").OnClientEvent:Connect(function(
                ...
            ) -- line: 1951
                -- upvalues:
                --  [1] ReplicatedStorage (copy)

                ReplicatedStorage.DA:Fire(...)
            end)
            local v251 = false

            local function JumpRequest() -- line: 1956
                -- upvalues:
                --  [1] Humanoid (copy)
                --  [2] v107 (ref)
                --  [3] v108 (ref)
                --  [4] Events (copy)
                --  [5] ShakeCamera (copy)
                --  [6] Sounds (copy)
                --  [7] v27 (ref)
                --  [8] v106 (ref)
                --  [9] v23 (ref)
                --  [10] now (ref)
                --  [11] HumanoidRootPart (copy)
                --  [12] v251 (ref)

                if
                    Humanoid:GetState() == Enum.HumanoidStateType.Freefall
                    and v107
                    and not v108
                    and not _G.CharacterStates.Parkour
                    and _G.CharacterStates.DoubleJump
                    and not _G.CharacterStates.DoubleJumpCD
                then
                    v107 = false
                    v108 = true
                    task.delay(2, function() -- line: 1960
                        -- upvalues:
                        --  [1] v108 (ref)

                        v108 = false
                    end)
                    Events.Player.GearAbility:FireServer("DoubleJump")
                    Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    ShakeCamera(Vector3.new(0, -10, 5), 2, 3, 0.25)
                    Sounds.Booster:Play()
                end

                if not v27 then
                    return
                end

                if
                    Humanoid:GetState() == Enum.HumanoidStateType.Freefall
                    and tick() - v27 <= 0.05
                    and v106
                    and not _G.CharacterStates.Parkour
                then
                    if v23 and _G.CharacterStates.OverWeightCapacity <= 0 then
                        v27 = nil
                        now = 0
                        HumanoidRootPart:ApplyImpulse(
                            (Humanoid.MoveDirection + Vector3.new(0, 0.25, 0)) * 50
                        )
                        ShakeCamera(Vector3.new(0, -5, 5), 1.5, 2, 0.25)
                        Sounds.CoyoteLeap:Play()
                        v251 = true
                        task.delay(0.5, function() -- line: 1992
                            -- upvalues:
                            --  [1] v251 (ref)

                            v251 = false
                        end)
                    end

                    Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    v27 = nil
                end
            end

            UserInputService.JumpRequest:Connect(JumpRequest)
            ReplicatedStorage:WaitForChild("RequestJump").Event:Connect(JumpRequest)
            v2.AttributeChanged:Connect(function(attribute_1: string) -- line: 2004
                -- upvalues:
                --  [1] LevelUp_1 (copy)
                --  [2] v2 (copy)
                --  [3] UpdateLevel (copy)
                --  [4] UpdateNourishment (copy)
                --  [5] UpdateStamina (copy)
                --  [6] Background (copy)
                --  [7] FormatNumber_m (copy)
                --  [8] t_33 (copy)
                --  [9] UpdateCurrency (copy)

                if attribute_1 == "Level" then
                    LevelUp_1(v2:GetAttribute("Level"), v2:GetAttribute("Xp"))

                    return
                end

                if attribute_1 == "Xp" then
                    UpdateLevel(v2:GetAttribute("Level"), v2:GetAttribute("Xp"))

                    return
                end

                if attribute_1 == "Hunger" or attribute_1 == "Thirst" then
                    UpdateNourishment(v2:GetAttribute("Hunger"), v2:GetAttribute("Thirst"))

                    return
                end

                if attribute_1 == "Stamina" then
                    UpdateStamina(v2:GetAttribute("Stamina"))

                    return
                end

                if attribute_1 == "CombatTimer" or attribute_1 == "InDanger" then
                    local CombatTimer = v2:GetAttribute("CombatTimer")

                    if CombatTimer > 0 then
                        Background.Combat.Visible = true
                        Background.Combat.TextLabel.Text = if v2:GetAttribute("InDanger") then "DANGER" else FormatNumber_m.Time(
                            CombatTimer
                        )

                        return
                    end

                    Background.Combat.Visible = false

                    return
                end

                if table.find(t_33, attribute_1) then
                    UpdateCurrency(attribute_1, v2:GetAttribute(attribute_1))
                end
            end)
            local taggedInstances = CollectionService:GetTagged("OneWayBarrier")

            local function UpdateBarriers() -- line: 2043
                -- upvalues:
                --  [1] taggedInstances (copy)
                --  [2] HumanoidRootPart (copy)

                for _, val_14 in pairs(taggedInstances) do
                    local v259 = val_14.CFrame
                    local v260 = val_14.CFrame
                    local v261 = v259.RightVector:Dot(
                        (HumanoidRootPart.Position - (v260 * CFrame.new(val_14.Size.X / 2, 0, 0)).Position).Unit
                    ) > 0 and true
                    val_14.CanCollide = v261
                end
            end

            ReplicatedStorage:WaitForChild("ToggledInventory").Event:Connect(function(arguments_3) -- line: 2055
                -- upvalues:
                --  [1] Background (copy)
                --  [2] Hunger (copy)
                --  [3] Thirst (copy)
                --  [4] Stamina (copy)

                local v262 = Background
                v262.Position = arguments_3 and UDim2.new(0.5, 0, 1, -515) or UDim2.new(
                    0.5,
                    0,
                    1,
                    -70
                )
                Hunger.TitleText.Visible = arguments_3
                Thirst.TitleText.Visible = arguments_3
                Stamina.TitleText.Visible = arguments_3
            end)
            local v264 = nil
            local v265 = 0
            local Success_1, Result_1 = pcall(function() -- line: 2071
                -- upvalues:
                --  [1] UpdateBarriers (copy)
                --  [2] t_7 (copy)
                --  [3] GetShakeOcclusionScale (copy)
                --  [4] ShakeCamera (copy)
                --  [5] v1 (copy)
                --  [6] v44 (ref)
                --  [7] v45 (ref)
                --  [8] SI (copy)
                --  [9] v264 (ref)
                --  [10] Torso (copy)
                --  [11] Events (copy)
                --  [12] HumanoidRootPart (copy)
                --  [13] v2 (copy)
                --  [14] Highlight (copy)
                --  [15] v265 (ref)
                --  [16] Lighting (copy)
                --  [17] v28 (copy)
                --  [18] Background (copy)
                --  [19] FormatNumber_m (copy)
                --  [20] v14 (ref)
                --  [21] UpdateDowned (copy)
                --  [22] Shared_m_1 (copy)
                --  [23] ReplicatedStorage (copy)
                --  [24] v22 (ref)
                --  [25] v27 (ref)
                --  [26] now (ref)
                --  [27] v251 (ref)
                --  [28] UpdateCamPartState (copy)
                --  [29] v191 (ref)
                --  [30] OverlayGui (copy)
                --  [31] v19 (ref)
                --  [32] TweenService (copy)
                --  [33] CurrentCamera (copy)
                --  [34] tweenInfo (copy)
                --  [35] Humanoid (copy)
                --  [36] UnderScreenEffects (copy)
                --  [37] Sounds (copy)
                --  [38] v24 (ref)
                --  [39] v23 (ref)
                --  [40] v15 (ref)
                --  [41] JumpCooldown (copy)
                --  [42] v166 (ref)
                --  [43] tweenInfo_1 (copy)
                --  [44] PlayAnimation (copy)
                --  [45] v188 (ref)
                --  [46] v21 (ref)
                --  [47] v20 (ref)
                --  [48] children (copy)
                --  [49] t_48 (copy)
                --  [50] t_47 (copy)
                --  [51] GiveHurtFeedback (copy)
                --  [52] Players (copy)
                --  [53] MakeBlood (copy)

                while true do
                    if not task.wait(0.1) then
                        break
                    end

                    UpdateBarriers()

                    for _, val_15 in pairs(t_7) do
                        local v266 = val_15:GetAttribute("Range") or NumberRange.new(10, 25)
                        local v268 = (val_15:GetAttribute("Intensity") or 5) * GetShakeOcclusionScale(
                            val_15
                        )
                        local Scale = val_15:GetAttribute("Scale")
                        pcall(
                            ShakeCamera,
                            { Position = val_15.Position, Min = v266.Min, Max = v266.Max },
                            v268,
                            Scale,
                            Scale,
                            nil,
                            true,
                            2
                        )
                    end

                    local RayValue = v1:FindFirstChildWhichIsA("RayValue")
                    local v270 = _G.CharacterStates.ForceEquip

                    if _G.CharacterStates.DisableInventory then
                        v44 = 1
                    end

                    if v44 > 0 then
                        v44 -= 0.1

                        if v45 == true then
                            SI:Fire(false, _G.CharacterStates.DisableInventory)
                            v45 = false
                        end
                    elseif v45 == false then
                        SI:Fire(true, _G.CharacterStates.DisableInventory)
                        v45 = true

                        if v264 and v264.Parent and not Torso:FindFirstChild("ForceField") then
                            if _G.ReequipItem then
                                _G.ReequipItem(v264)
                            else
                                Events.Items.Equip:FireServer(
                                    v264,
                                    workspace:GetServerTimeNow(),
                                    true
                                )
                            end

                            v264 = nil
                        end
                    end

                    local v272 = _G.CharacterStates.PlayingActionCutscene or _G.CharacterStates.Ragdolled or _G.CharacterStates.Downed or _G.CharacterStates.NT or _G.CharacterStates.E or _G.CharacterStates.CarryingPlayer or HumanoidRootPart and HumanoidRootPart.Anchored and not v1:GetAttribute(
                        "Burrowing"
                    )
                    local v273 = not v1:FindFirstChild("Right Arm")

                    if v270 and not v272 and not v273 and (not RayValue or RayValue.Name ~= v270) then
                        local v274 = v2.Backpack:FindFirstChild(v270)

                        if v274 then
                            Events.Items.Equip:FireServer(v274, true)
                        end
                    end

                    if v273 then
                        v44 = 0.25

                        if RayValue then
                            Events.Items.Unequip:FireServer()
                        end
                    end

                    if v272 then
                        v44 = 0.25

                        if RayValue then
                            v264 = RayValue

                            if _G.QuickUseHandOff then
                                local Success, Result = pcall(_G.QuickUseHandOff, RayValue)

                                if Success then
                                    v264 = Result
                                end
                            end

                            Events.Items.Unequip:FireServer()
                        end
                    end

                    if _G.CharacterStates.InFirstPerson then
                        Highlight.Enabled = false
                    else
                        Highlight.Enabled = true
                    end

                    v265 += 0.1

                    if v265 >= 2 then
                        v265 = 0

                        if Lighting:GetAttribute("Season") == "Winter" and not _G.CharacterStates.Aiming then
                            v28.Smoke.Enabled = true
                            task.delay(0.5, function() -- line: 2167
                                -- upvalues:
                                --  [1] v28 (ref)

                                v28.Smoke.Enabled = false
                            end)
                        end
                    end

                    local ForceField = Torso:FindFirstChild("ForceField")
                    v272 = ForceField

                    if v272 then
                        v272 = ForceField:GetAttribute("Duration")
                    end

                    if ForceField then
                        Background.Protection.Visible = true
                        local TextLabel_4 = Background.Protection.TextLabel
                        local v275 = v272 and FormatNumber_m.Time(v272) or "\226\136\158"
                        TextLabel_4.Text = v275
                    else
                        Background.Protection.Visible = false
                    end

                    local v276 = _G.CharacterStates.Crippled and _G.CharacterStates.Crippled.Y or _G.CharacterStates.Endlag or _G.CharacterStates.DashSpeed
                    v14 = v276
                    local v277 = v1:FindFirstChild("Left Leg")
                    v272 = v1:FindFirstChild("Right Leg")
                    v270 = not v277 or v277:GetAttribute("BrokenBone")
                    v277 = not v272 or v272:GetAttribute("BrokenBone")
                    local v278 = _G.CharacterStates.Downed
                    local v279 = UpdateDowned
                    v278 = v278 and not _G.CharacterStates.Died
                    v279(v278)
                    v279 = 16
                    v278 = 50
                    local v280 = 0
                    local v281 = false
                    local v282 = false
                    local v283 = nil
                    local v284 = Shared_m_1.GetScaledStats(_G.CharacterStates)
                    v279 = if not v284.Walkspeed then v279 else v279 * v284.Walkspeed

                    if v284.Jumppower then
                        v278 *= v284.Jumppower
                    end

                    if v284.FieldOfView then
                        v280 *= v284.FieldOfView
                    end

                    if RayValue and RayValue:GetAttribute("Walkspeed") then
                        v279 += RayValue:GetAttribute("Walkspeed")
                    end

                    local OverWeightCapacity = _G.CharacterStates.OverWeightCapacity

                    if OverWeightCapacity then
                        v279 -= math.abs(OverWeightCapacity)
                    end

                    if ReplicatedStorage:GetAttribute("NightboundRoundActive") == false then
                        v279 *= 1.25
                    end

                    if _G.CharacterStates.Reviving then
                        v22 = false
                    end

                    if _G.CharacterStates.Parkour then
                        v27 = nil
                        now = 0
                    end

                    if (v277 or v270) and v279 > 11 then
                        v279 = 11
                    end

                    if v270 and v277 then
                        v278 = 40
                        v279 = 5
                        v22 = false
                        v282 = true
                    end

                    if
                        RayValue
                        and RayValue:GetAttribute("Armed")
                        and not RayValue:GetAttribute("NS")
                        and v279 > 11
                    then
                        v282 = true
                        v279 = 11
                    end

                    if _G.CharacterStates.Swinging then
                        v282 = true
                    end

                    if _G.CharacterStates.AimingMovementSpeed then
                        v282 = true
                        v278 = 30
                        v279 *= _G.CharacterStates.AimingMovementSpeed
                    end

                    if _G.CharacterStates.ReloadingMovementSpeed then
                        if not _G.CharacterStates.CanSprintReload then
                            v282 = true
                        end

                        local v285 = _G.CharacterStates.OverrideReloadingMovementSpeed or _G.CharacterStates.ReloadingMovementSpeed
                        v279 *= v285
                    end

                    if _G.CharacterStates.GunPreparing then
                        v281 = true
                        v282 = true
                    end

                    if
                        _G.CharacterStates.Blocking
                        or _G.CharacterStates.ServerBlocking
                        or _G.CharacterStates.UsingItem
                    then
                        v281 = true
                        v282 = true

                        if v279 > 7 then
                            v279 = 7
                        end
                    end

                    if if not _G.CharacterStates.Reloading then _G.CharacterStates.UsingItem or _G.CharacterStates.Blocking or _G.CharacterStates.Parkour else not _G.CharacterStates.CanSprintReload or _G.CharacterStates.UsingItem or _G.CharacterStates.Blocking or _G.CharacterStates.Parkour then
                        v278 = 0
                    end

                    v279 = if not _G.CharacterStates.ES then v279 else if not (v279 > _G.CharacterStates.ES) then v279 else _G.CharacterStates.ES

                    if _G.CharacterStates.E then
                        v281 = true

                        if v279 > 5 then
                            v279 = 5
                        end
                    end

                    if _G.CharacterStates.RestrictedMovement then
                        v279 = 0
                        v278 = 0
                        v283 = true
                    end

                    if _G.CharacterStates.ZL then
                        v280 = 20
                    end

                    if v251 then
                        v280 += 25
                    end

                    local PlayingCameraAnim = _G.CharacterStates.PlayingCameraAnim
                    UpdateCamPartState(PlayingCameraAnim or v191)

                    if not _G.CharacterStates.Aiming and OverlayGui.Enabled then
                        if v19 then
                            v280 += 25
                        end

                        if _G.Settings.Gameplay.Walkspeed_affects_FOV and not PlayingCameraAnim then
                            TweenService:Create(
                                CurrentCamera,
                                tweenInfo,
                                {
                                    FieldOfView = v280 + _G.Settings.Gameplay.FOV + (Humanoid.WalkSpeed - 16) / 1.5
                                }
                            ):Play()
                        else
                            TweenService:Create(
                                CurrentCamera,
                                tweenInfo,
                                { FieldOfView = v280 + _G.Settings.Gameplay.FOV }
                            ):Play()
                        end
                    end

                    if _G.CharacterStates.CutsceneFieldOfView then
                        TweenService:Create(
                            CurrentCamera,
                            tweenInfo,
                            { FieldOfView = _G.CharacterStates.CutsceneFieldOfView }
                        ):Play()
                    end

                    local Stamina_2 = v2:GetAttribute("Stamina")

                    if Stamina_2 < 35 then
                        v280 = 1 - Stamina_2 / 2 / 35
                        TweenService:Create(
                            UnderScreenEffects.Stamina,
                            tweenInfo,
                            { ImageTransparency = 1 - v280 }
                        ):Play()
                        TweenService:Create(Sounds.OutOfStamina, tweenInfo, { Volume = v280 / 4 }):Play()
                    elseif UnderScreenEffects.Stamina.ImageTransparency ~= 1 then
                        TweenService:Create(
                            UnderScreenEffects.Stamina,
                            tweenInfo,
                            { ImageTransparency = 1 }
                        ):Play()
                        TweenService:Create(Sounds.OutOfStamina, tweenInfo, { Volume = 0 }):Play()
                    end

                    if if not v24 then v14 and v14 >= 20 else if v282 then v14 and v14 >= 20 else if HumanoidRootPart.Anchored ~= false then v14 and v14 >= 20 else if v22 ~= false then v14 and v14 >= 20 else if v19 ~= false then v14 and v14 >= 20 else if _G.CharacterStates.CS then v14 and v14 >= 20 else if _G.CharacterStates.ZL then v14 and v14 >= 20 else not _G.CharacterStates.Aiming or v14 and v14 >= 20 then
                        if if Humanoid.MoveDirection:Dot(HumanoidRootPart.CFrame.LookVector) > 0.5 then not v14 or (if Humanoid.MoveDirection:Dot(
                            HumanoidRootPart.CFrame.LookVector
                        ) > 0.5 then v14 > 16 and not (v22 ~= false) and not (v19 ~= false) else _G.CharacterStates.Parkour and v14 > 16 and not (v22 ~= false) and not (v19 ~= false)) else if not _G.CharacterStates.Parkour then if Humanoid.MoveDirection:Dot(
                            HumanoidRootPart.CFrame.LookVector
                        ) > 0.5 then v14 > 16 and not (v22 ~= false) and not (v19 ~= false) else _G.CharacterStates.Parkour and v14 > 16 and not (v22 ~= false) and not (v19 ~= false) else not v14 or (if Humanoid.MoveDirection:Dot(
                            HumanoidRootPart.CFrame.LookVector
                        ) > 0.5 then v14 > 16 and not (v22 ~= false) and not (v19 ~= false) else _G.CharacterStates.Parkour and v14 > 16 and not (v22 ~= false) and not (v19 ~= false)) then
                            if v23 == false then
                                v23 = true
                                v1:SetAttribute("Sprinting", v23)
                            end
                        elseif v23 == true then
                            v23 = false
                            v1:SetAttribute("Sprinting", v23)
                        end
                    elseif v23 == true then
                        v23 = false
                        v1:SetAttribute("Sprinting", v23)
                    end

                    if v15 then
                        if not v14 or v14 > 3 then
                            if v279 - 14 > 2 then
                                Humanoid.WalkSpeed = v279 - 14
                            else
                                Humanoid.WalkSpeed = 1.5
                            end
                        else
                            Humanoid.WalkSpeed = v14
                        end

                        JumpCooldown.BackgroundColor3 = Color3.new(1, 0, 0)
                        Humanoid.JumpPower = 0

                        if v166 ~= -1.75 then
                            v166 = -1.75
                            TweenService:Create(Humanoid, tweenInfo_1, { HipHeight = -1.75 }):Play()
                        end

                        if v23 == true then
                            v23 = false
                            v1:SetAttribute("Sprinting", v23)
                        end

                        v22 = false

                        if not v1:FindFirstChild("CarryWeld") then
                            if Humanoid.MoveDirection == Vector3.new(0, 0, 0) then
                                PlayAnimation("downedIdle", nil, nil, 0.5)
                            else
                                PlayAnimation("downedWalk", v188, 2.5, 0.5)
                            end
                        else
                            PlayAnimation("")
                        end
                    elseif if v22 ~= true then v283 else HumanoidRootPart.Anchored == false or v283 then
                        if v23 == true then
                            v23 = false
                            v1:SetAttribute("Sprinting", v23)
                        end

                        if v19 == false then
                            if Humanoid.MoveDirection == Vector3.new(0, 0, 0) then
                                PlayAnimation("crouchIdle", nil, nil, 0.25)
                            else
                                PlayAnimation("crouchWalk", v188, 6, 0.15)
                            end

                            if Stamina_2 < 10 then
                                JumpCooldown.BackgroundColor3 = Color3.new(1, 0, 0)
                                Humanoid.JumpPower = 0
                            else
                                JumpCooldown.BackgroundColor3 = Color3.new(1, 1, 1)
                                Humanoid.JumpPower = v278
                            end

                            if v166 ~= -1.35 then
                                v166 = -1.35
                                TweenService:Create(Humanoid, tweenInfo_1, { HipHeight = -1.35 }):Play()
                            end
                        else
                            JumpCooldown.BackgroundColor3 = Color3.new(1, 0, 0)
                            Humanoid.JumpPower = 0

                            if v166 ~= -1.75 then
                                v166 = -1.75
                                TweenService:Create(Humanoid, tweenInfo_1, { HipHeight = -1.75 }):Play()
                            end
                        end

                        if not v14 or v14 > 6 then
                            if v279 - 10 > 5 then
                                Humanoid.WalkSpeed = v279 - 10
                            elseif v279 > 6 then
                                Humanoid.WalkSpeed = 5
                            else
                                Humanoid.WalkSpeed = v279
                            end
                        else
                            Humanoid.WalkSpeed = v14
                        end
                    else
                        if v166 ~= 0.1 then
                            v166 = 0.1
                            TweenService:Create(Humanoid, tweenInfo_1, { HipHeight = 0.1 }):Play()
                        end

                        if Stamina_2 < 10 then
                            JumpCooldown.BackgroundColor3 = Color3.new(1, 0, 0)
                            Humanoid.JumpPower = 0
                        else
                            JumpCooldown.BackgroundColor3 = Color3.new(1, 1, 1)
                            Humanoid.JumpPower = v278
                        end

                        if
                            v23 == true
                            and Stamina_2 > 0
                            and Humanoid.MoveDirection ~= Vector3.new(0, 0, 0)
                            and not v281
                        then
                            if not _G.CharacterStates.Falling then
                                if v21 then
                                    PlayAnimation("hurtSprint", v188, 17, 0.35)
                                else
                                    PlayAnimation("sprint", v188, 17, 0.35)
                                end
                            end

                            if v14 then
                                v22 = false
                                Humanoid.WalkSpeed = v14
                            else
                                Humanoid.WalkSpeed = v279 + 9
                            end
                        else
                            if v23 == true then
                                v23 = false
                                v1:SetAttribute("Sprinting", v23)
                            end

                            if v14 and v14 < 16 then
                                Humanoid.WalkSpeed = v14
                            else
                                Humanoid.WalkSpeed = v279
                            end
                        end
                    end

                    if if v23 then v20 or _G.CharacterStates.Falling else if v15 then v20 or _G.CharacterStates.Falling else not v22 or v20 or _G.CharacterStates.Falling then
                        PlayAnimation("")

                        if v20 then
                            v22 = false
                        end
                    end

                    if _G.CharacterStates.Crouching ~= v22 then
                        v1:SetAttribute("Crouching", v22)
                    end

                    for _, val_16 in pairs(children) do
                        if val_16:IsA("Frame") and val_16.Name ~= "Extra" then
                            if
                                v1:FindFirstChild(val_16.Name)
                                and v1[val_16.Name]:GetAttribute("Health")
                                and not v1[val_16.Name]:GetAttribute("Disconnected")
                            then
                                local Health_3 = v1[val_16.Name]:GetAttribute("Health")
                                v283 = table.find(t_48, val_16.Name)

                                if v283 then
                                    table.remove(t_48, v283)
                                end

                                if v1[val_16.Name]:GetAttribute("BrokenBone") and val_16:FindFirstChild(
                                    "Broken"
                                ) then
                                    val_16.Broken.Visible = true
                                    val_16.Broken.Bar.Offset = Vector2.new(0, -(Health_3 / 100))

                                    if not table.find(t_47, val_16.Name) then
                                        table.insert(t_47, val_16.Name)
                                        GiveHurtFeedback("BrokenBone")
                                    end
                                else
                                    if val_16:FindFirstChild("Broken") then
                                        val_16.Broken.Visible = false
                                    end

                                    local index_2 = table.find(t_47, val_16.Name)

                                    if index_2 then
                                        table.remove(t_47, index_2)
                                    end

                                    local v294 = Health_3 / 100
                                    val_16.BackgroundColor3 = Color3.fromRGB(255, 55, 55):Lerp(
                                        Color3.fromRGB(101, 255, 84),
                                        v294
                                    )
                                end
                            elseif not v1:FindFirstChild(val_16.Name) or v1[val_16.Name]:GetAttribute(
                                "Disconnected"
                            ) then
                                if val_16:FindFirstChild("Broken") then
                                    val_16.Broken.Visible = false
                                end

                                if not table.find(t_48, val_16.Name) then
                                    table.insert(t_48, val_16.Name)
                                    GiveHurtFeedback("LimbMissing")
                                end

                                val_16.BackgroundColor3 = Color3.new(0.25, 0.25, 0.25)
                            end
                        end
                    end

                    if _G.Settings.Video.Blood == false then
                        for _, val_17 in pairs(Players:GetPlayers()) do
                            if val_17.Character and val_17.Character:FindFirstChild("Torso") then
                                for _, val_18 in pairs(val_17.Character.Torso:GetChildren()) do
                                    if val_18.Name == "Blood" then
                                        val_18:Destroy()
                                    end
                                end
                            end
                        end

                        workspace.Debris.Blood:ClearAllChildren()
                        continue
                    end

                    for _, val_19 in pairs(workspace.Chars:GetChildren()) do
                        if
                            val_19
                            and val_19:FindFirstChild("Torso")
                            and HumanoidRootPart
                            and (HumanoidRootPart.Position - val_19.Torso.Position).Magnitude <= 30
                        then
                            for _, val_20 in pairs(val_19.Torso:GetChildren()) do
                                if
                                    val_20.Name == "Blood"
                                    and val_20:FindFirstChild("At")
                                    and val_20.At:FindFirstChild("PE")
                                    and val_20.At.PE.Enabled
                                then
                                    MakeBlood(
                                        val_20.CFrame,
                                        nil,
                                        nil,
                                        "UpVector",
                                        val_19
                                    )
                                end
                            end

                            v282 = val_19:GetAttribute("Bleeding")

                            if v282 and math.random(0, 5) < v282.Y then
                                MakeBlood(
                                    val_19.Torso.CFrame,
                                    true,
                                    nil,
                                    nil,
                                    val_19
                                )
                            end
                        end
                    end
                end
            end)

            if not Success_1 and Result_1 and script and script.Parent then
                LocalPlayer:Kick(Result_1 .. " Code: 140")
                error(Result_1)
            end
        end
    end
end
