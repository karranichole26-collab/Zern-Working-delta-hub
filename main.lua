-- ZERN HUB - iOS Delta (Key + Short Intro)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)

if not PlayerGui then return end

-- Clean old GUIs
pcall(function()
    for _, name in ipairs({"Zern Hub", "ZernKeyLogin", "ZernIntro"}) do
        local old = PlayerGui:FindFirstChild(name)
        if old then old:Destroy() end
    end
end)

local function StartZernHub()
    local success, err = pcall(function()
        local Workspace = game:GetService("Workspace")
        local UserInputService = game:GetService("UserInputService")
        local RunService = game:GetService("RunService")

        -- Settings
        local WALK_SPEED_ENABLED = true
        local CUSTOM_WALKSPEED = 21.5
        local DEFAULT_WALKSPEED = 16
        local HITBOX_ENABLED = true
        local HITBOX_SIZE = 2.5
        local TR_ENABLED = true
        local TR_SIZE = 4.0
        local PULL_ENABLED = true
        local pullRadius = 28
        local magnetSmoothness = 0.12
        local BALL_TP_ENABLED = false
        local BALL_TP_REACH = 14
        local EXT_REACH_ENABLED = false
        local EXT_REACH_DISTANCE = 100
        local CF_SPEED_ENABLED = false
        local CF_SPEED_BOOST = 5.2
        local AUTO_STICKY_ENABLED = false

        local isPulling = false
        local character, humanoid, humanoidRootPart

        -- Character
        local function bindCharacter(char)
            character = char
            humanoidRootPart = char:WaitForChild("HumanoidRootPart", 5)
            humanoid = char:WaitForChild("Humanoid", 5)
            if humanoid and WALK_SPEED_ENABLED then
                humanoid.WalkSpeed = CUSTOM_WALKSPEED
            end
        end

        if LocalPlayer.Character then
            bindCharacter(LocalPlayer.Character)
        end
        LocalPlayer.CharacterAdded:Connect(bindCharacter)

        -- Ball cache
        local cachedBall = nil
        local function getFootball()
            if cachedBall and cachedBall.Parent then return cachedBall end
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("BasePart") and v.Name == "Football" then
                    cachedBall = v
                    return v
                end
            end
            return nil
        end
        Workspace.DescendantAdded:Connect(function(obj)
            if obj:IsA("BasePart") and obj.Name == "Football" then
                cachedBall = obj
            end
        end)

        -- GUI
        local mainGui = Instance.new("ScreenGui")
        mainGui.Name = "Zern Hub"
        mainGui.ResetOnSpawn = false
        mainGui.IgnoreGuiInset = true
        mainGui.Parent = PlayerGui

        local panel = Instance.new("Frame")
        panel.Size = UDim2.fromOffset(300, 460)
        panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.AnchorPoint = Vector2.new(0.5, 0.5)
        panel.BackgroundColor3 = Color3.fromRGB(15, 25, 40)
        panel.BorderSizePixel = 0
        panel.Parent = mainGui
        Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

        local header = Instance.new("Frame")
        header.Size = UDim2.new(1, 0, 0, 48)
        header.BackgroundColor3 = Color3.fromRGB(25, 60, 100)
        header.BorderSizePixel = 0
        header.Parent = panel
        Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -50, 1, 0)
        title.Position = UDim2.fromOffset(14, 0)
        title.BackgroundTransparency = 1
        title.Text = "❄ ZERN HUB"
        title.TextColor3 = Color3.new(1, 1, 1)
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = header

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.fromOffset(28, 28)
        closeBtn.Position = UDim2.new(1, -38, 0.5, -14)
        closeBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 40)
        closeBtn.Text = "X"
        closeBtn.TextColor3 = Color3.new(1, 1, 1)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 14
        closeBtn.Parent = header
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)
        closeBtn.MouseButton1Click:Connect(function()
            mainGui.Enabled = false
        end)

        local content = Instance.new("ScrollingFrame")
        content.Size = UDim2.new(1, -16, 1, -58)
        content.Position = UDim2.fromOffset(8, 52)
        content.BackgroundTransparency = 1
        content.ScrollBarThickness = 3
        content.CanvasSize = UDim2.new(0, 0, 0, 620)
        content.Parent = panel

        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 7)
        list.Parent = content

        local function makeToggle(name, default, callback)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 34)
            row.BackgroundColor3 = Color3.fromRGB(25, 45, 65)
            row.Parent = content
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.65, 0, 1, 0)
            lbl.Position = UDim2.fromOffset(12, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = name
            lbl.TextColor3 = Color3.fromRGB(220, 235, 255)
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 13
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local on = default
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.fromOffset(52, 22)
            btn.Position = UDim2.new(1, -62, 0.5, -11)
            btn.BackgroundColor3 = on and Color3.fromRGB(200, 30, 40) or Color3.fromRGB(40, 55, 75)
            btn.Text = on and "ON" or "OFF"
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 11
            btn.Parent = row
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

            btn.MouseButton1Click:Connect(function()
                on = not on
                btn.Text = on and "ON" or "OFF"
                btn.BackgroundColor3 = on and Color3.fromRGB(200, 30, 40) or Color3.fromRGB(40, 55, 75)
                callback(on)
            end)
        end

        -- Toggles
        makeToggle("WalkSpeed", true, function(v)
            WALK_SPEED_ENABLED = v
            if humanoid then
                humanoid.WalkSpeed = v and CUSTOM_WALKSPEED or DEFAULT_WALKSPEED
            end
        end)

        makeToggle("Hitbox Expand", true, function(v)
            HITBOX_ENABLED = v
        end)

        makeToggle("Tackle Reach", true, function(v)
            TR_ENABLED = v
        end)

        makeToggle("Pull Vector", true, function(v)
            PULL_ENABLED = v
        end)

        makeToggle("Ball TP", false, function(v)
            BALL_TP_ENABLED = v
        end)

        makeToggle("Extended Reach", false, function(v)
            EXT_REACH_ENABLED = v
        end)

        makeToggle("CFrame Speed", false, function(v)
            CF_SPEED_ENABLED = v
        end)

        makeToggle("Auto Sticky", false, function(v)
            AUTO_STICKY_ENABLED = v
        end)

        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(1, 0, 0, 36)
        info.BackgroundTransparency = 1
        info.Text = "RightShift = Hide/Show\nHold M1 / ButtonR2 to Pull"
        info.TextColor3 = Color3.fromRGB(130, 160, 190)
        info.Font = Enum.Font.Gotham
        info.TextSize = 12
        info.Parent = content

        -- Dragging
        local dragging, dragStart, startPos
        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = panel.Position
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)

        -- Keybinds
        UserInputService.InputBegan:Connect(function(input, gp)
            if gp then return end
            if input.KeyCode == Enum.KeyCode.RightShift then
                mainGui.Enabled = not mainGui.Enabled
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
                isPulling = true
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
                isPulling = false
            end
        end)

        -- Loops
        RunService.Heartbeat:Connect(function()
            -- WalkSpeed
            if humanoid and humanoid.Parent and WALK_SPEED_ENABLED then
                if humanoid.WalkSpeed ~= CUSTOM_WALKSPEED then
                    humanoid.WalkSpeed = CUSTOM_WALKSPEED
                end
            end

            -- Pull
            if PULL_ENABLED and isPulling and humanoidRootPart then
                local ball = getFootball()
                if ball then
                    local dist = (ball.Position - humanoidRootPart.Position).Magnitude
                    if dist < pullRadius and dist > 1 then
                        local target = ball.Position + Vector3.new(0, 1.5, 0)
                        local dir = (target - humanoidRootPart.Position)
                        humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(CFrame.new(humanoidRootPart.Position + dir.Unit * math.min(dir.Magnitude, 6), target), magnetSmoothness)
                    end
                end
            end

            -- CFrame Speed
            if CF_SPEED_ENABLED and humanoid and humanoidRootPart then
                local move = humanoid.MoveDirection
                if move.Magnitude > 0 then
                    humanoidRootPart.CFrame = humanoidRootPart.CFrame + move * (CF_SPEED_BOOST / 60)
                end
            end
        end)

        print("[Zern Hub] Loaded on iOS Delta")
    end)

    if not success then
        warn("[Zern Hub] Error:", err)
    end
end

-------------------------------------------------
-- LIGHT KEY SYSTEM + SHORT INTRO
-------------------------------------------------
local LoginGui = Instance.new("ScreenGui")
LoginGui.Name = "ZernKeyLogin"
LoginGui.ResetOnSpawn = false
LoginGui.IgnoreGuiInset = true
LoginGui.Parent = PlayerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(300, 200)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(15, 25, 40)
panel.BorderSizePixel = 0
panel.Parent = LoginGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(25, 60, 100)
title.Text = "❄ ZERN HUB KEY"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.Parent = panel
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 12)

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -30, 0, 36)
keyBox.Position = UDim2.fromOffset(15, 60)
keyBox.BackgroundColor3 = Color3.fromRGB(25, 45, 65)
keyBox.PlaceholderText = "Enter key..."
keyBox.Text = ""
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.Font = Enum.Font.Gotham
keyBox.TextSize = 14
keyBox.Parent = panel
Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 8)

local enter = Instance.new("TextButton")
enter.Size = UDim2.new(1, -30, 0, 36)
enter.Position = UDim2.fromOffset(15, 110)
enter.BackgroundColor3 = Color3.fromRGB(200, 30, 40)
enter.Text = "UNLOCK"
enter.TextColor3 = Color3.new(1, 1, 1)
enter.Font = Enum.Font.GothamBold
enter.TextSize = 14
enter.Parent = panel
Instance.new("UICorner", enter).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.fromOffset(10, 160)
status.BackgroundTransparency = 1
status.Text = ""
status.TextColor3 = Color3.fromRGB(200, 200, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = panel

local function checkKey()
    if keyBox.Text == "zernjumps91" then
        status.Text = "ACCESS GRANTED"
        status.TextColor3 = Color3.fromRGB(100, 255, 100)
        task.wait(0.4)
        LoginGui:Destroy()

        -- Short intro
        local intro = Instance.new("ScreenGui")
        intro.Name = "ZernIntro"
        intro.IgnoreGuiInset = true
        intro.Parent = PlayerGui

        local bg = Instance.new("Frame")
        bg.Size = UDim2.fromScale(1, 1)
        bg.BackgroundColor3 = Color3.fromRGB(10, 15, 25)
        bg.Parent = intro

        local text = Instance.new("TextLabel")
        text.Size = UDim2.fromScale(1, 0.2)
        text.Position = UDim2.fromScale(0, 0.4)
        text.BackgroundTransparency = 1
        text.Text = "ZERN HUB"
        text.TextColor3 = Color3.new(1, 1, 1)
        text.Font = Enum.Font.GothamBlack
        text.TextSize = 42
        text.Parent = intro

        task.wait(1.2)
        intro:Destroy()
        StartZernHub()
    else
        status.Text = "Wrong key"
        status.TextColor3 = Color3.fromRGB(255, 80, 80)
        keyBox.Text = ""
    end
end

enter.MouseButton1Click:Connect(checkKey)
keyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then checkKey() end
end)
