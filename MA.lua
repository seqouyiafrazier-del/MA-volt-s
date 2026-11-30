
--==========================================
--          ⚡ MA VOLT'S V3 ⚡
--          EXTREME BLUE EDITION
--==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local BLUE = Color3.fromRGB(0, 145, 255)
local DARK = Color3.fromRGB(5, 10, 25)
local WHITE = Color3.new(1, 1, 1)

local enabled = false
local intensity = 100
local mode = "Combined"

local testObjects = {}
local testConnection
local elapsed = 0
local frames = 0
local currentFPS = 0

-- Clean old GUI
local old = playerGui:FindFirstChild("MAVoltsV3")
if old then old:Destroy() end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MAVoltsV3"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 390)
main.Position = UDim2.new(0.5, -150, 0.5, -195)
main.BackgroundColor3 = DARK
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 15)

local outline = Instance.new("UIStroke")
outline.Color = BLUE
outline.Thickness = 2
outline.Parent = main

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 48)
title.BackgroundTransparency = 1
title.Text = "⚡ MA VOLT'S V3"
title.TextColor3 = BLUE
title.Font = Enum.Font.GothamBlack
title.TextSize = 22
title.Parent = main

-- Content
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(10, 55)
content.Size = UDim2.new(1, -20, 1, -65)
content.BackgroundTransparency = 1
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = content

local function makeLabel(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 32)
    label.BackgroundColor3 = Color3.fromRGB(12, 28, 50)
    label.TextColor3 = WHITE
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = content

    Instance.new("UICorner", label).CornerRadius =
        UDim.new(0, 7)

    return label
end

local function makeButton(text, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 34)
    button.BackgroundColor3 = color
    button.TextColor3 = WHITE
    button.Text = text
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = content

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 7)

    return button
end

local fpsLabel = makeLabel("FPS: Measuring...")
local pingLabel = makeLabel("PING: Measuring...")
local memoryLabel = makeLabel("MEMORY: Measuring...")
local statusLabel = makeLabel("STATUS: OFFLINE")
local intensityLabel = makeLabel("INTENSITY: 100%")

local intensityButton =
    makeButton("CHANGE INTENSITY", BLUE)

local modeButton =
    makeButton("MODE: COMBINED", Color3.fromRGB(20, 65, 110))

local startButton =
    makeButton("START STRESS TEST", Color3.fromRGB(0, 125, 220))

local stopButton =
    makeButton("⚡ EMERGENCY OFF", Color3.fromRGB(190, 35, 50))

-- Local test folder
local folder = Instance.new("Folder")
folder.Name = "MAVoltsLocalTest"
folder.Parent = workspace

local function clearTest()
    if testConnection then
        testConnection:Disconnect()
        testConnection = nil
    end

    for _, object in ipairs(testObjects) do
        if object and object.Parent then
            object:Destroy()
        end
    end

    table.clear(testObjects)
end

-- GRAPHICS TEST
local function graphicsTest()
    local count = math.clamp(
        math.floor(intensity / 20), 1, 30
    )

    for i = 1, count do
        local part = Instance.new("Part")
        part.Name = "MAVoltsVisualTest"
        part.Anchored = true
        part.CanCollide = false
        part.Size = Vector3.new(1, 1, 1)
        part.Material = Enum.Material.Neon
        part.Color = BLUE
        part.Position = Vector3.new(
            (i % 6) * 3,
            8 + math.floor(i / 6) * 2,
            -12
        )
        part.Parent = folder

        table.insert(testObjects, part)

        local light = Instance.new("PointLight")
        light.Color = BLUE
        light.Range = 6
        light.Brightness = 1
        light.Parent = part
    end
end

-- PARTICLE TEST
local function particleTest()
    local emitterPart = Instance.new("Part")
    emitterPart.Name = "MAVoltsParticleAnchor"
    emitterPart.Anchored = true
    emitterPart.CanCollide = false
    emitterPart.Transparency = 1
    emitterPart.Size = Vector3.new(1, 1, 1)
    emitterPart.Position = Vector3.new(0, 8, -12)
    emitterPart.Parent = folder

    table.insert(testObjects, emitterPart)

    local attachment = Instance.new("Attachment")
    attachment.Parent = emitterPart

    local emitter = Instance.new("ParticleEmitter")
    emitter.Color = ColorSequence.new(BLUE)
    emitter.LightEmission = 1
    emitter.Rate = math.clamp(intensity / 10, 1, 30)
    emitter.Lifetime = NumberRange.new(1, 2)
    emitter.Speed = NumberRange.new(2, 4)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Parent = attachment
end

-- START TEST
local function startTest()
    if enabled then return end

    enabled = true
    clearTest()

    if mode == "Graphics" or mode == "Combined" then
        graphicsTest()
    end

    if mode == "Particles" or mode == "Combined" then
        particleTest()
    end

    statusLabel.Text = "STATUS: TEST RUNNING"

    testConnection = RunService.RenderStepped:Connect(function(dt)
        elapsed += dt

        for _, object in ipairs(testObjects) do
            if object:IsA("BasePart") then
                object.CFrame = object.CFrame *
                    CFrame.Angles(0, dt, 0)
            end
        end
    end)
end

-- EMERGENCY OFF
local function stopTest()
    enabled = false
    clearTest()

    statusLabel.Text = "STATUS: STOPPED"
end

-- INTENSITY
intensityButton.MouseButton1Click:Connect(function()
    intensity += 100

    if intensity > 1000 then
        intensity = 100
    end

    intensityLabel.Text =
        "INTENSITY: " .. intensity .. "%"
end)

-- TEST MODE
modeButton.MouseButton1Click:Connect(function()
    if mode == "Combined" then
        mode = "Graphics"
    elseif mode == "Graphics" then
        mode = "Particles"
    else
        mode = "Combined"
    end

    modeButton.Text = "MODE: " .. string.upper(mode)

    if enabled then
        stopTest()
        startTest()
    end
end)

startButton.MouseButton1Click:Connect(startTest)
stopButton.MouseButton1Click:Connect(stopTest)

-- MONITOR
RunService.RenderStepped:Connect(function()
    frames += 1

    if elapsed >= 1 then
        currentFPS = frames
        frames = 0
        elapsed = 0

        if enabled then
            fpsLabel.Text = "FPS: " .. currentFPS
        else
            fpsLabel.Text = "FPS: " .. currentFPS
        end

        local ok, ping = pcall(function()
            return Stats.Network.ServerStatsItem[
                "Data Ping"
            ]:GetValue()
        end)

        pingLabel.Text = ok and
            ("PING: " .. math.floor(ping) .. " ms")
            or "PING: Unavailable"

        local memoryOK, memory = pcall(function()
            return Stats:GetTotalMemoryUsageMb()
        end)

        memoryLabel.Text = memoryOK and
            ("MEMORY: " .. string.format("%.1f MB", memory))
            or "MEMORY: Unavailable"
    end
end)

-- CLEANUP
gui.Destroying:Connect(function()
    stopTest()
    folder:Destroy()
end)

print("⚡ MA VOLT'S V3 LOADED!")
