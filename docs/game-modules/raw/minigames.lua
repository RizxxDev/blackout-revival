local t = {}
local LocalPlayer = game.Players.LocalPlayer
local _ = LocalPlayer.Character
LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game.ReplicatedStorage
local Events = ReplicatedStorage:WaitForChild("Events")
local MinigameControls = ReplicatedStorage:WaitForChild("MinigameControls")
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
local tweenInfo_1 = TweenInfo.new(0.025, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
local tweenInfo_2 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
local tweenInfo_3 = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo_4 = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo_5 = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo_6 = TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local v1 = require(script.Spring).create(nil, nil, nil, 25)
local Client_m = require(
    ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Tutorials"):WaitForChild("Client")
)
local v3 = false
local v4 = false

function lerp(arg1, arg2, arg3) -- line: 32
    return arg1 + (arg2 - arg1) * arg3
end

local Safe = script:WaitForChild("Safe")
local v5 = Safe.Frame.SpinPart.C0 * CFrame.Angles(-3.141592653589793, 0, 0)
local C0_1 = Safe.Frame.DoorHandle.C0
local NumberValue = Instance.new("NumberValue")

function t.SafeUnlock(arg4, arg5) -- line: 42
    -- upvalues:
    --  [1] v3 (ref)
    --  [2] TweenService (copy)
    --  [3] NumberValue (copy)
    --  [4] tweenInfo_4 (copy)
    --  [5] Safe (copy)
    --  [6] C0_1 (copy)
    --  [7] v5 (copy)
    --  [8] tweenInfo_1 (copy)
    --  [9] Events (copy)
    --  [10] UserInputService (copy)
    --  [11] tweenInfo_2 (copy)
    --  [12] v1 (copy)
    --  [13] tweenInfo_3 (copy)
    --  [14] RunService (copy)
    --  [15] v4 (ref)
    --  [16] CurrentCamera (copy)

    if v3 then
        return
    end

    v3 = true
    local v7 = false
    local v8 = false
    local v9 = false
    arg4 = arg4 or 5
    local math_random = math.random(1, arg4)
    local math_random_1 = math.random(1, arg4)
    local t_1 = { math_random, math_random_1, math.random(1, arg4) }
    local v15 = 1
    local v16 = 0
    TweenService:Create(NumberValue, tweenInfo_4, { Value = 0 }):Play()
    local DoorHandle_2 = Safe.Frame.DoorHandle
    DoorHandle_2.C0 = C0_1
    local SpinPart_3 = Safe.Frame.SpinPart
    SpinPart_3.C0 = v5
    Safe.Parent = workspace
    local InputBeganConnection = nil
    local RenderSteppedConnection = nil

    local function DisableMinigame(arg6) -- line: 66
        -- upvalues:
        --  [1] Safe (ref)
        --  [2] TweenService (ref)
        --  [3] tweenInfo_1 (ref)
        --  [4] v5 (ref)
        --  [5] v3 (ref)
        --  [6] Events (ref)
        --  [7] arg5 (copy)
        --  [8] InputBeganConnection (ref)
        --  [9] RenderSteppedConnection (ref)

        Safe.Parent = script
        TweenService:Create(Safe.Frame.SpinPart, tweenInfo_1, { C0 = v5 }):Play()
        v3 = false
        Events.Loot.MinigameResult:FireServer(arg5, arg6)
        InputBeganConnection:Disconnect()
        RenderSteppedConnection:Disconnect()
    end

    InputBeganConnection = UserInputService.InputBegan:Connect(function(
        input: InputObject,
        gameProcessedEvent: boolean
    ) -- line: 77
        -- upvalues:
        --  [1] v9 (ref)
        --  [2] DisableMinigame (copy)
        --  [3] Safe (ref)
        --  [4] TweenService (ref)
        --  [5] tweenInfo_2 (ref)
        --  [6] v15 (ref)
        --  [7] v16 (ref)
        --  [8] t_1 (copy)
        --  [9] v1 (ref)
        --  [10] v8 (ref)
        --  [11] tweenInfo_3 (ref)
        --  [12] C0_1 (ref)
        --  [13] v7 (ref)
        --  [14] v5 (ref)

        if not gameProcessedEvent and not v9 then
            if input.KeyCode == Enum.KeyCode.E then
                DisableMinigame()

                return
            end

            if input.KeyCode == Enum.KeyCode.A then
                Safe.TurnSound:Play()
                local t_3 = { C0 = nil }
                local v26 = TweenService
                local SpinPart = Safe.Frame.SpinPart
                local v27 = tweenInfo_2
                t_3.C0 = Safe.Frame.SpinPart.C0 * CFrame.Angles(0.2617993877991494, 0, 0)
                v26:Create(SpinPart, v27, t_3):Play()

                if v15 == 1 then
                    if v16 == t_1[v15] then
                        v15 += 1
                        v16 = 0
                        Safe.NextComboSound:Play()
                    else
                        v16 -= 1
                    end
                elseif v15 ~= 3 then
                    v16 += 1
                end

                if v15 == 2 and v16 == t_1[v15] then
                    Safe.TickSound:Play()
                    local v28 = v1
                    local v29 = math.random(-10, 10) / 25
                    v28:shove(
                        (Vector3.new(v29, math.random(-10, 10) / 25, math.random(-10, 10) / 25))
                    )

                    return
                end
            elseif input.KeyCode == Enum.KeyCode.D then
                Safe.TurnSound:Play()
                local t_4 = { C0 = nil }
                local v31 = TweenService
                local SpinPart_1 = Safe.Frame.SpinPart
                local v32 = tweenInfo_2
                t_4.C0 = Safe.Frame.SpinPart.C0 * CFrame.Angles(-0.2617993877991494, 0, 0)
                v31:Create(SpinPart_1, v32, t_4):Play()

                if v15 == 2 then
                    if v16 == t_1[v15] then
                        v15 += 1
                        v16 = 0
                        Safe.NextComboSound:Play()
                    else
                        v16 -= 1
                    end
                else
                    v16 += 1
                end

                local v34

                if v15 ~= 1 then
                    if v15 == 3 and v16 == t_1[v15] then
                        Safe.TickSound:Play()
                        local v33 = v1
                        v34 = math.random(-10, 10) / 25
                        v33:shove(
                            (Vector3.new(v34, math.random(-10, 10) / 25, math.random(-10, 10) / 25))
                        )

                        return
                    end
                elseif v16 == t_1[v15] then
                    Safe.TickSound:Play()
                    local v36 = v1
                    v34 = math.random(-10, 10) / 25
                    v36:shove(
                        (Vector3.new(v34, math.random(-10, 10) / 25, math.random(-10, 10) / 25))
                    )

                    return
                end
            elseif input.KeyCode == Enum.KeyCode.F then
                if not v8 then
                    v8 = true

                    if v15 == 3 and v16 == t_1[v15] then
                        local t_5 = { C0 = nil }
                        local v37 = TweenService
                        local DoorHandle = Safe.Frame.DoorHandle
                        local v38 = tweenInfo_3
                        t_5.C0 = C0_1 * CFrame.Angles(-1.5707963267948966, 0, 0)
                        v37:Create(DoorHandle, v38, t_5):Play()
                        v7 = true
                        Safe.OpenSound:Play()
                        task.wait(0.5)
                        DisableMinigame(true)
                    else
                        Safe.TryToOpen:Play()
                        local t_6 = { C0 = nil }
                        local v40 = TweenService
                        local DoorHandle_1 = Safe.Frame.DoorHandle
                        local v41 = tweenInfo_3
                        t_6.C0 = C0_1 * CFrame.Angles(-0.8726646259971648, 0, 0)
                        v40:Create(DoorHandle_1, v41, t_6):Play()
                        task.wait(0.4)
                        TweenService:Create(Safe.Frame.DoorHandle, tweenInfo_3, { C0 = C0_1 }):Play()
                    end

                    v8 = false

                    return
                end
            elseif input.KeyCode == Enum.KeyCode.R then
                v9 = true
                Safe.Reset:Play()
                local t_8 = { C0 = nil }
                local v43 = TweenService
                local SpinPart_2 = Safe.Frame.SpinPart
                local v44 = tweenInfo_3
                t_8.C0 = v5 * CFrame.Angles(-3.141592653589793, 0, 0)
                v43:Create(SpinPart_2, v44, t_8):Play()
                task.wait(0.25)
                TweenService:Create(Safe.Frame.SpinPart, tweenInfo_3, { C0 = v5 }):Play()
                v15 = 1
                v16 = 0
                task.wait(0.35)
                Safe.Reset:Stop()
                v9 = false
            end
        end
    end)
    RenderSteppedConnection = RunService.RenderStepped:Connect(function(deltaTime: number) -- line: 169
        -- upvalues:
        --  [1] v4 (ref)
        --  [2] DisableMinigame (copy)
        --  [3] v1 (ref)
        --  [4] Safe (ref)
        --  [5] CurrentCamera (ref)
        --  [6] NumberValue (ref)

        if v4 then
            v4 = false
            DisableMinigame()
        end

        local v46 = v1:update(deltaTime)
        Safe.Frame.CFrame = CFrame.new(
            (CurrentCamera.CFrame * CFrame.new(0, -NumberValue.Value, -1)).Position,
            CurrentCamera.CFrame.Position + v46 * 0.75
        ) * CFrame.Angles(NumberValue.Value / 1.5, -1.5707963267948966, 0)
    end)

    repeat
        task.wait()
    until not v3
end

local Lockpick = script:WaitForChild("Lockpick")
local NumberValue_1 = Instance.new("NumberValue")
local v49 = Lockpick.Lock.LockCover.CFrame:ToObjectSpace(Lockpick.Lock.Lock.CFrame)
local cframe = CFrame.new(0, 0.055, 0.02)
local NumberValue_2 = Instance.new("NumberValue")
local NumberValue_3 = Instance.new("NumberValue")
local CFrameValue = Instance.new("CFrameValue")
local cframe_1 = CFrame.new(
    0.0219745636,
    -0.24977082,
    0.279324055,
    -0.97798264,
    0.0806382224,
    0.192477539,
    -0.18466258,
    -0.764034808,
    -0.618183136,
    0.09721037,
    -0.640115738,
    0.762103736
)
local cframe_2 = CFrame.new(
    -0.000339494087,
    -0.00889447331,
    0.00954911113,
    -1,
    0,
    0,
    0,
    -1,
    0,
    0,
    0,
    1
)
local t_10 = {}

local function Tutorial(arg10, ...) -- line: 198
    -- upvalues:
    --  [1] Client_m (copy)
    --  [2] t_10 (copy)

    local Success, Result = pcall(Client_m[arg10], ...)

    if not Success and not t_10[arg10] then
        t_10[arg10] = true
        warn("[MINIGAMES]: Tutorial " .. arg10 .. " failed: " .. tostring(Result))
    end
end

local v51 = 100

local function StartLockpick(arg11, arg12) -- line: 206
    -- upvalues:
    --  [1] Tutorial (copy)
    --  [2] Lockpick (copy)
    --  [3] cframe_1 (copy)
    --  [4] NumberValue_1 (copy)
    --  [5] TweenService (copy)
    --  [6] tweenInfo_5 (copy)
    --  [7] cframe_2 (copy)
    --  [8] NumberValue_2 (copy)
    --  [9] tweenInfo_1 (copy)
    --  [10] v3 (ref)
    --  [11] Events (copy)
    --  [12] MinigameControls (copy)
    --  [13] NumberValue_3 (copy)
    --  [14] tweenInfo_2 (copy)
    --  [15] tweenInfo (copy)
    --  [16] UserInputService (copy)
    --  [17] RunService (copy)
    --  [18] v4 (ref)
    --  [19] v1 (copy)
    --  [20] v51 (ref)
    --  [21] CFrameValue (copy)
    --  [22] tweenInfo_6 (copy)
    --  [23] ReplicatedStorage (copy)
    --  [24] cframe (copy)
    --  [25] v49 (copy)
    --  [26] CurrentCamera (copy)

    Tutorial("BeginClientActivity", "Lockpick")
    arg11 = arg11 or 1.35
    local v52 = math.random(-25, 25) / 10
    v52 = if not (v52 > -0.1) then v52 else if not (v52 < 0.1) then v52 else 0.1
    local v53 = 1.5
    local v54 = false
    local v55 = false
    local v56 = false
    local v57 = false
    Lockpick.Lock.Lock.T_Wrench.C0 = cframe_1
    NumberValue_1.Value = 0.5
    Lockpick.Parent = workspace
    TweenService:Create(Lockpick.Lock.Lock.T_Wrench, tweenInfo_5, { C0 = cframe_2 }):Play()
    TweenService:Create(NumberValue_1, tweenInfo_5, { Value = 0 }):Play()
    Lockpick.Lock.Lock:AddTag("Interactable")
    local EventConnection = nil
    local InputChangedConnection = nil
    local RenderSteppedConnection_1 = nil

    local function DisableMinigame_1(arg13) --[[ DisableMinigame ]] -- line: 238
        -- upvalues:
        --  [1] Lockpick (ref)
        --  [2] TweenService (ref)
        --  [3] NumberValue_2 (ref)
        --  [4] tweenInfo_1 (ref)
        --  [5] v3 (ref)
        --  [6] Events (ref)
        --  [7] arg12 (copy)
        --  [8] Tutorial (ref)
        --  [9] EventConnection (ref)
        --  [10] InputChangedConnection (ref)
        --  [11] RenderSteppedConnection_1 (ref)

        Lockpick.Parent = script
        TweenService:Create(NumberValue_2, tweenInfo_1, { Value = 0 }):Play()
        Lockpick.Lock.Lock:RemoveTag("Interactable")
        v3 = false
        Events.Loot.MinigameResult:FireServer(arg12, arg13)
        Tutorial("EndClientActivity", "Lockpick")
        EventConnection:Disconnect()
        InputChangedConnection:Disconnect()
        RenderSteppedConnection_1:Disconnect()
    end

    EventConnection = MinigameControls.Event:Connect(function(arg14, arg15) -- line: 253
        -- upvalues:
        --  [1] DisableMinigame_1 (copy)
        --  [2] TweenService (ref)
        --  [3] NumberValue_3 (ref)
        --  [4] tweenInfo_2 (ref)
        --  [5] v56 (ref)
        --  [6] v55 (ref)
        --  [7] v54 (ref)
        --  [8] v57 (ref)
        --  [9] v53 (ref)
        --  [10] v52 (ref)
        --  [11] arg11 (ref)
        --  [12] NumberValue_2 (ref)
        --  [13] tweenInfo_1 (ref)
        --  [14] tweenInfo (ref)

        if arg15 == "Began" then
            if arg14 == Enum.KeyCode.E or arg14 == Enum.KeyCode.ButtonY then
                DisableMinigame_1()

                return
            end

            if arg14 == Enum.KeyCode.D then
                TweenService:Create(NumberValue_3, tweenInfo_2, { Value = -0.05 }):Play()

                return
            end

            if arg14 == Enum.KeyCode.A then
                TweenService:Create(NumberValue_3, tweenInfo_2, { Value = 0.05 }):Play()

                return
            end

            local v61, v63, v67

            if arg14 ~= Enum.KeyCode.F then
                if arg14 == Enum.KeyCode.ButtonX and not v56 then
                    v55 = false
                    v54 = true
                    v57 = false
                    v61 = v53 / v52

                    if v61 > arg11 then
                        v61 = math.clamp(v52 / v53, 0, 0.85)
                    end

                    v63 = lerp(0, -1.6, (math.clamp(v61, 0, 1)))
                    v67 = TweenService:Create(
                        NumberValue_2,
                        TweenInfo.new(
                            math.abs(NumberValue_2.Value - v63) / 3,
                            Enum.EasingStyle.Linear
                        ),
                        { Value = v63 }
                    )
                    v67:Play()
                    v67.Completed:Connect(function() -- line: 281
                        -- upvalues:
                        --  [1] v55 (ref)

                        v55 = true
                    end)

                    return
                end
            elseif not v56 then
                v55 = false
                v54 = true
                v57 = false
                v61 = v53 / v52

                if v61 > arg11 then
                    v61 = math.clamp(v52 / v53, 0, 0.85)
                end

                v63 = lerp(0, -1.6, (math.clamp(v61, 0, 1)))
                v67 = TweenService:Create(
                    NumberValue_2,
                    TweenInfo.new(math.abs(NumberValue_2.Value - v63) / 3, Enum.EasingStyle.Linear),
                    { Value = v63 }
                )
                v67:Play()
                v67.Completed:Connect(function() -- line: 281
                    -- upvalues:
                    --  [1] v55 (ref)

                    v55 = true
                end)

                return
            end
        else
            if arg14 == Enum.KeyCode.D then
                TweenService:Create(NumberValue_3, tweenInfo_1, { Value = 0 }):Play()

                return
            end

            if arg14 == Enum.KeyCode.A then
                TweenService:Create(NumberValue_3, tweenInfo_1, { Value = 0 }):Play()

                return
            end

            if arg14 == Enum.KeyCode.F or arg14 == Enum.KeyCode.ButtonX then
                v54 = false
                TweenService:Create(NumberValue_2, tweenInfo, { Value = 0 }):Play()
            end
        end
    end)
    InputChangedConnection = UserInputService.InputChanged:Connect(function(input_1: InputObject) -- line: 298
        -- upvalues:
        --  [1] TweenService (ref)
        --  [2] NumberValue_3 (ref)
        --  [3] tweenInfo_2 (ref)

        if input_1.KeyCode == Enum.KeyCode.Thumbstick1 and _G.CurrentInputType == "Gamepad" then
            TweenService:Create(NumberValue_3, tweenInfo_2, { Value = -input_1.Position.X / 25 }):Play()
        end
    end)
    local v71 = false
    local v72 = false
    RenderSteppedConnection_1 = RunService.RenderStepped:Connect(function(deltaTime_1: number) -- line: 304
        -- upvalues:
        --  [1] v4 (ref)
        --  [2] DisableMinigame_1 (copy)
        --  [3] NumberValue_2 (ref)
        --  [4] v71 (ref)
        --  [5] Lockpick (ref)
        --  [6] v1 (ref)
        --  [7] v55 (ref)
        --  [8] v54 (ref)
        --  [9] v56 (ref)
        --  [10] v51 (ref)
        --  [11] Tutorial (ref)
        --  [12] Events (ref)
        --  [13] CFrameValue (ref)
        --  [14] TweenService (ref)
        --  [15] tweenInfo (ref)
        --  [16] tweenInfo_6 (ref)
        --  [17] NumberValue_1 (ref)
        --  [18] tweenInfo_5 (ref)
        --  [19] v57 (ref)
        --  [20] v53 (ref)
        --  [21] NumberValue_3 (ref)
        --  [22] v52 (ref)
        --  [23] v72 (ref)
        --  [24] ReplicatedStorage (ref)
        --  [25] cframe (ref)
        --  [26] v49 (ref)
        --  [27] CurrentCamera (ref)

        if v4 then
            v4 = false
            DisableMinigame_1()
        end

        local Value = NumberValue_2.Value

        if Value <= -1.55 and v71 == false then
            v71 = true
            Lockpick.OpenSound:Play()
            v1:shove(Vector3.new(1, 1, 1))
            task.wait(0.05)
            v1:shove(Vector3.new(-0.9, -0.85, -0.85))
            task.wait(0.5)
            DisableMinigame_1(true)
        end

        if v55 and v54 and not v56 and not v71 then
            v51 -= deltaTime_1 * 100

            if v51 <= 0 then
                v56 = true
                Lockpick.Break:Play()
                Tutorial("SignalClientActivity", "Lockpick", "Break")
                Events.Loot.MinigameMistake:FireServer()
                CFrameValue.Value = CFrame.Angles(-0.05, -0.05, -0.35)
                v1:shove(Vector3.new(5, 5, 5))
                local t_14 = { Value = nil }
                local v74 = TweenService
                local v75 = CFrameValue
                local v76 = tweenInfo
                t_14.Value = CFrame.new(0, -1.5, 0.5) * CFrame.Angles(1.5, 5, 5)
                v74:Create(v75, v76, t_14):Play()
                v54 = false
                TweenService:Create(NumberValue_2, tweenInfo_6, { Value = 0 }):Play()
                task.wait(1)
                CFrameValue.Value = CFrame.new()
                NumberValue_1.Value = 0.5
                TweenService:Create(NumberValue_1, tweenInfo_5, { Value = 0 }):Play()
                v51 = 100
                task.wait(0.25)
                v56 = false
            end

            if not v57 then
                v57 = true
                Tutorial("SignalClientActivity", "Lockpick", "Strain")
            end

            local v78 = v1
            local v79 = math.random(-15, 15) / math.clamp(v51 / 2, 20, 50)
            local v80 = math.random(-15, 50) / math.clamp(v51 / 2, 20, 50)
            v78:shove((Vector3.new(v79, v80, math.random(-15, 15) / math.clamp(v51 / 2, 20, 50))))
        end

        local v81 = v1:update(deltaTime_1)

        if not v54 and not v56 then
            v53 = math.clamp(v53 + NumberValue_3.Value * deltaTime_1 * 60, -2.5, 2.5)
        end

        Tutorial("UpdateClientActivity", "Lockpick", v52 - v53)

        if v53 / v52 > 1 and v53 / v52 < 1.15 and v72 == false then
            v72 = true
            Lockpick.TickSound:Play()
            Tutorial("SignalClientActivity", "Lockpick", "SweetSpot")
            v1:shove(Vector3.new(2, 0.5, 0.5))
            ReplicatedStorage.Haptics:Fire(1, Enum.VibrationMotor.Small)
        end

        Lockpick.Lock.Lock.Pick.C0 = CFrameValue.Value * cframe * CFrame.fromOrientation(
            -NumberValue_1.Value * 3,
            -NumberValue_1.Value,
            v53 - Value
        ) * CFrame.new(NumberValue_1.Value / 4, NumberValue_1.Value, 0)
        Lockpick.Lock.LockCover.Lock.C0 = v49 * CFrame.Angles(0, 0, -math.abs(v81.X * 1.5)) * CFrame.fromOrientation(
            0,
            0,
            Value
        )
        Lockpick.Lock.LockCover.CFrame = CFrame.new(
            (CurrentCamera.CFrame * CFrame.new(0, 0, -1)).Position,
            CurrentCamera.CFrame.Position + v81 * 0.15
        ) * CFrame.Angles(0, 3.141592653589793, 0)
    end)
end

function t.Lockpick(arg18, arg19) -- line: 383
    -- upvalues:
    --  [1] v3 (ref)
    --  [2] StartLockpick (copy)
    --  [3] Lockpick (copy)
    --  [4] Tutorial (copy)

    if v3 then
        return false
    end

    v3 = true
    local Success_1, Result_1 = pcall(StartLockpick, arg18, arg19)

    if not Success_1 then
        v3 = false
        warn("[MINIGAMES]: Lockpick failed to start: " .. tostring(Result_1))
        Lockpick.Parent = script
        Tutorial("EndClientActivity", "Lockpick")

        return false
    end

    repeat
        task.wait()
    until not v3

    return true
end

ReplicatedStorage:WaitForChild("DA").Event:Connect(function() -- line: 402
    -- upvalues:
    --  [1] v3 (ref)
    --  [2] v4 (ref)

    if v3 then
        v4 = true
    end
end)

return t