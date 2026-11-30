
--================================================
--             ⚡ MA VOLT'S V2 ⚡
--              ULTIMATE BLUE EDITION
--================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- COLORS
local BLUE = Color3.fromRGB(0, 145, 255)
local DARK = Color3.fromRGB(5, 10, 25)
local WHITE = Color3.fromRGB(255, 255, 255)
local RED = Color3.fromRGB(190, 40, 55)

-- SETTINGS
local enabled = false
local monitoring = false
local intensity = 1000
local minimized = false

local frameCount = 0
local lastUpdate = os.clock()

-- REMOVE OLD GUI
local old = playerGui:FindFirstChild("MAVoltsV2")
if old then
    old:Destroy()
end

-- SCREEN GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MAVoltsV2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

-- MAIN PANEL
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(310, 445)
main.Position = UDim2.new(0.5, -155, 0.5, -222)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 15)

local outline = Instance.new("UIStroke")
outline.Color = BLUE
outline.Thickness = 2
outline.Parent = main

-- FLOATING LIGHTNING BUTTON
local floating = Instance.new("TextButton")
floating.Name = "FloatingButton"
floating.Size = UDim2.fromOffset(55, 55)
floating.Position = UDim2.new(0, 15, 0.5, -27)
floating.BackgroundColor3 = DARK
floating.Text = "⚡"
floating.TextColor3 = BLUE
floating.TextSize = 32
floating.Font = Enum.Font.GothamBlack
floating.Parent = gui

Instance.new("UICorner", floating).CornerRadius =
    UDim.new(1, 0)

local floatingStroke = Instance.new("UIStroke")
floatingStroke.Color = BLUE
floatingStroke.Thickness = 2
floatingStroke.Parent = floating

-- HEADER
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 48)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ MA VOLT'S V2"
title.TextColor3 = BLUE
title.TextSize = 22
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

-- MINIMIZE
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(35, 35)
minimize.Position = UDim2.new(1, -43, 0, 7)
minimize.BackgroundColor3 = Color3.fromRGB(15, 35, 65)
minimize.Text = "_"
minimize.TextColor3 = WHITE
minimize.TextSize = 22
minimize.Parent = main

Instance.new("UICorner", minimize).CornerRadius =
    UDim.new(0, 8)

-- CONTENT
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(10, 55)
content.Size = UDim2.new(1, -20, 1, -65)
content.BackgroundTransparency = 1
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

-- LABEL CREATOR
local function createLabel(name, text, color)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.new(1, 0, 0, 35)
    label.BackgroundColor3 = Color3.fromRGB(10, 25, 48)
    label.Text = text
    label.TextColor3 = color or WHITE
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.Parent = content

    Instance.new("UICorner", label).CornerRadius =
        UDim.new(0, 8)

    return label
end

-- BUTTON CREATOR
local function createButton(text, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 36)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = WHITE
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.Parent = content

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    return button
end

-- MONITOR LABELS
local fpsLabel = createLabel(
    "FPS", "FPS: OFF", BLUE
)

local pingLabel = createLabel(
    "Ping", "PING: OFF", WHITE
)

local memoryLabel = createLabel(
    "Memory", "MEMORY: OFF", WHITE
)

local statusLabel = createLabel(
    "Status", "STATUS: OFFLINE", WHITE
)

local intensityLabel = createLabel(
    "Intensity", "INTENSITY: 1000%", BLUE
)

-- INTENSITY BUTTON
local intensityButton = createButton(
    "CHANGE INTENSITY: 1000%",
    Color3.fromRGB(15, 45, 80)
)

intensityButton.MouseButton1Click:Connect(function()
    intensity += 100

    if intensity > 1000 then
        intensity = 0
    end

    intensityLabel.Text = "INTENSITY: " .. intensity .. "%"
    intensityButton.Text =
        "CHANGE INTENSITY: " .. intensity .. "%"
end)

-- ON/OFF BUTTON
local toggleButton = createButton(
    "⚡ TURN ON",
    BLUE
)

-- START / STOP BUTTONS
local startButton = createButton(
    "START MONITORING",
    Color3.fromRGB(0, 100, 200)
)

local stopButton = createButton(
    "STOP MONITORING",
    RED
)

-- RESET BUTTON
local resetButton = createButton(
    "RESET SETTINGS",
    Color3.fromRGB(30, 65, 110)
)

-- ENABLE SYSTEM
local function setEnabled(state)
    enabled = state
    monitoring = state

    if state then
        toggleButton.Text = "⚡ TURN OFF"
        toggleButton.BackgroundColor3 = RED
        statusLabel.Text = "STATUS: ONLINE"
        statusLabel.TextColor3 = BLUE
    else
        toggleButton.Text = "⚡ TURN ON"
        toggleButton.BackgroundColor3 = BLUE
        statusLabel.Text = "STATUS: OFFLINE"
        statusLabel.TextColor3 = WHITE

        fpsLabel.Text = "FPS: OFF"
        pingLabel.Text = "PING: OFF"
        memoryLabel.Text = "MEMORY: OFF"
    end
end

toggleButton.MouseButton1Click:Connect(function()
    setEnabled(not enabled)
end)

-- START MONITORING
startButton.MouseButton1Click:Connect(function()
    if enabled then
        monitoring = true
        statusLabel.Text = "STATUS: MONITORING"
    end
end)

-- STOP MONITORING
stopButton.MouseButton1Click:Connect(function()
    monitoring = false

    if enabled then
        statusLabel.Text = "STATUS: PAUSED"
    end
end)

-- RESET
resetButton.MouseButton1Click:Connect(function()
    intensity = 1000
    frameCount = 0

    intensityLabel.Text = "INTENSITY: 1000%"
    intensityButton.Text = "CHANGE INTENSITY: 1000%"

    setEnabled(false)
end)

-- MINIMIZE
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    content.Visible = not minimized

    main.Size = minimized
        and UDim2.fromOffset(310, 55)
        or UDim2.fromOffset(310, 445)

    minimize.Text = minimized and "+" or "_"
end)

-- OPEN / CLOSE
floating.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- DRAG MAIN PANEL
local dragging = false
local dragStart
local startPosition

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- FPS / PING / MEMORY MONITOR
RunService.RenderStepped:Connect(function()
    if not monitoring then
        return
    end

    frameCount += 1

    if os.clock() - lastUpdate >= 1 then
        local currentFPS = frameCount

        fpsLabel.Text = "FPS: " .. currentFPS

        frameCount = 0
        lastUpdate = os.clock()

        -- PING
        local success, ping = pcall(function()
            return Stats.Network.ServerStatsItem[
                "Data Ping"
            ]:GetValue()
        end)

        if success then
            pingLabel.Text =
                "PING: " .. math.floor(ping) .. " ms"
        else
            pingLabel.Text = "PING: Unavailable"
        end

        -- MEMORY
        local memorySuccess, memory = pcall(function()
            return Stats:GetTotalMemoryUsageMb()
        end)

        if memorySuccess then
            memoryLabel.Text =
                "MEMORY: " .. string.format("%.1f MB", memory)
        else
            memoryLabel.Text = "MEMORY: Unavailable"
        end
    end
end)

-- ANIMATED BORDER
task.spawn(function()
    while gui.Parent do
        if enabled then
            outline.Transparency = 0.35
            floatingStroke.Transparency = 0.35
            task.wait(0.4)

            outline.Transparency = 0
            floatingStroke.Transparency = 0
            task.wait(0.4)
        else
            task.wait(0.5)
        end
    end
end)

-- CLEANUP
gui.Destroying:Connect(function()
    enabled = false
    monitoring = false
end)

print("⚡ MA VOLT'S V2 LOADED SUCCESSFULLY!")
