-- Script Path: game:GetService("Players").TheGamingHI1.PlayerGui.Flashbang.FlashbangCore

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local LocalPlayer = game.Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local Sounds = script:WaitForChild("Sounds")
local Frames = script:WaitForChild("Frames")
local Mods = ReplicatedStorage:WaitForChild("Mods")
local FlashCC = Lighting:WaitForChild("FlashCC")
local FlashBlur = Lighting:WaitForChild("FlashBlur")
local GeneralSoundGroup = SoundService:WaitForChild("GeneralSoundGroup")
local Parent = script.Parent
local Flash = Parent:WaitForChild("Flash")
local Blind = Parent:WaitForChild("Blind")
local Animation = Instance.new("Animation")
Animation.AnimationId = "rbxassetid://8080668894"
local Animation_1 = Instance.new("Animation")
Animation_1.AnimationId = "rbxassetid://6903871794"
local Raycast_m = require(ReplicatedStorage:WaitForChild("Mods"):WaitForChild("Raycast"))
local Shared_m = require(Mods:WaitForChild("StatusEffectDatabase"):WaitForChild("Shared"))

local function Flash_3(arg1, arg2) --[[ Flash ]] -- line: 38
    -- upvalues:
    --  [1] CurrentCamera (copy)
    --  [2] LocalPlayer (copy)
    --  [3] Raycast_m (copy)
    --  [4] Shared_m (copy)
    --  [5] Sounds (copy)
    --  [6] TweenService (copy)
    --  [7] GeneralSoundGroup (copy)
    --  [8] FlashCC (copy)
    --  [9] FlashBlur (copy)
    --  [10] Flash (copy)
    --  [11] Blind (copy)
    --  [12] Frames (copy)
    --  [13] Animation (copy)
    --  [14] Animation_1 (copy)

    local Position = CurrentCamera.CFrame.Position
    local Magnitude = (Position - arg1).Magnitude

    if Magnitude > arg2.Max then
        return
    end

    local v3 = math.max(1 - math.clamp((Magnitude - arg2.Min) / (arg2.Max - arg2.Min), 0, 1), 0.25)
    local v4 = LocalPlayer.Character
    local v5 = v4

    if v5 then
        v5 = v4:FindFirstChild("HumanoidRootPart")
    end

    local v6 = v4

    if v6 then
        v6 = v4:FindFirstChild("Humanoid")
    end

    v4 = v6

    if v4 then
        v4 = v6:FindFirstChild("Animator")
    end

    v6 = Raycast_m.CastRay(
        arg1,
        (Position - arg1) * 0.9,
        { CanCollide = false, Anchored = false },
        {
            workspace:FindFirstChild("Chars"),
            workspace:FindFirstChild("NPCs"),
            workspace:FindFirstChild("Debris")
        }
    )

    if v6 then
        v3 *= 0.5
    end

    if v5 and v5:GetAttribute("AntiFlash") then
        v3 *= 0.3
    end

    v5 = Shared_m.GetScaledStats(_G.CharacterStates)

    if v5.FlashProtection then
        v3 *= math.clamp(1 - v5.FlashProtection, 0, 1)
    end

    local v8, v9 = CurrentCamera:WorldToScreenPoint(arg1)

    if not v9 then
        v3 *= 0.4
    end

    local v10 = nil
    local tweenInfo = TweenInfo.new(5)
    local tweenInfo_1 = TweenInfo.new(0.5)
    local tweenInfo_2 = TweenInfo.new(v3 * 25)
    local tweenInfo_3 = TweenInfo.new(v3 * 10, Enum.EasingStyle.Linear)
    Sounds:WaitForChild("Flash").Volume = v3 * 3
    TweenService:Create(Sounds:WaitForChild("Flash"), tweenInfo, { Volume = 0 }):Play()
    Sounds:WaitForChild("Flash"):Play()
    Sounds:WaitForChild("Ringing"):Play()
    TweenService:Create(
        GeneralSoundGroup.Eq,
        tweenInfo_1,
        { Enabled = true, HighGain = v3 * -80, MidGain = v3 * -50, LowGain = 0 }
    ):Play()
    local t_3 = { Contrast = v3 * 20, Saturation = v3 * -0.2, TintColor = nil }
    local v13 = TweenService
    local v14 = FlashCC
    t_3.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(40, 40, 40), v3)
    v13:Create(v14, tweenInfo_1, t_3):Play()
    TweenService:Create(FlashBlur, tweenInfo_1, { Size = v3 * 15 }):Play()
    Flash.BackgroundTransparency = 0
    Blind.BackgroundTransparency = 0
    TweenService:Create(Flash, tweenInfo_1, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(Blind, tweenInfo_3, { BackgroundTransparency = 1 }):Play()

    if v9 and not v6 then
        v10 = Frames.Glare:Clone()
        v10.Position = UDim2.fromOffset(v8.X, v8.Y)
        v10.Parent = script.Parent
        v10.Visible = true

        for _, val in pairs(v10:GetChildren()) do
            if val:IsA("ImageLabel") then
                TweenService:Create(
                    val,
                    tweenInfo_2,
                    { BackgroundTransparency = 1, ImageTransparency = 1 }
                ):Play()
            end
        end
    end

    v9 = v4

    if v9 then
        v9 = v4:LoadAnimation(Animation)
    end

    if v9 then
        v9:Play(0.25)
    end

    v8 = v4

    if v8 then
        v8 = v4:LoadAnimation(Animation_1)
    end

    if v8 then
        v8:Play(0.25)
    end

    task.wait(0.5)

    if v8 then
        v8:Stop(tweenInfo_2.Time)
    end

    TweenService:Create(
        GeneralSoundGroup.Eq,
        tweenInfo_3,
        { HighGain = 0, MidGain = 0, LowGain = 0, Enabled = false }
    ):Play()
    TweenService:Create(FlashBlur, tweenInfo_3, { Size = 0 }):Play()
    TweenService:Create(
        FlashCC,
        tweenInfo_3,
        { Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }
    ):Play()
    task.wait(tweenInfo_2.Time / 2)

    if v9 then
        v9:Stop(0.25)
    end

    task.wait(tweenInfo_2.Time / 2)

    if v10 then
        v10:Destroy()
    end
end

ReplicatedStorage:WaitForChild("Events"):WaitForChild("Player"):WaitForChild("Flashbang").OnClientEvent:Connect(
    Flash_3
)
