
-- MA VOLT'S | Multiplayer Performance Tester
-- Put this Script in ServerScriptService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

-- REPLACE THIS with your Roblox numeric UserId.
local ADMIN_IDS = {
    [123456789] = true
}

local MAX_TEST_OBJECTS = 50
local TEST_DURATION = 60

local remote = ReplicatedStorage:FindFirstChild("MAVoltsRemote")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "MAVoltsRemote"
    remote.Parent = ReplicatedStorage
end

local testFolder
local running = false
local testNumber = 0

local dtTotal = 0
local dtSamples = 0
local serverFPS = 0

RunService.Heartbeat:Connect(function(dt)
    dtTotal += dt
    dtSamples += 1
end)

local function isAdmin(player)
    return ADMIN_IDS[player.UserId] == true
end

local function stopTest()
    running = false

    if testFolder then
        testFolder:Destroy()
        testFolder = nil
    end

    remote:FireAllClients("Status", "Test stopped")
end

local function startTest(player)
    if running then
        remote:FireClient(player, "Status", "Test is already running")
        return
    end

    if not player.Character then
        return
    end

    local root = player.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    running = true
    testNumber += 1
    local thisTest = testNumber

    testFolder = Instance.new("Folder")
    testFolder.Name = "MAVoltsTestObjects"
    testFolder.Parent = Workspace

    -- A bounded shared test: everyone in the server can see these.
    for i = 1, MAX_TEST_OBJECTS do
        local angle = (i / MAX_TEST_OBJECTS) * math.pi * 2

        local part = Instance.new("Part")
        part.Name = "MA_TestPart"
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(2, 2, 2)
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(0, 120, 255)
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false

        part.Position = root.Position + Vector3.new(
            math.cos(angle) * 18,
            8 + (i % 4) * 2,
            math.sin(angle) * 18
        )

        part.Parent = testFolder

        local light = Instance.new("PointLight")
        light.Color = Color3.fromRGB(0, 120, 255)
        light.Range = 8
        light.Brightness = 0.5
        light.Parent = part
    end

    remote:FireAllClients(
        "Status",
        "Shared test running: " .. MAX_TEST_OBJECTS .. " objects"
    )

    -- Automatic stop so a test cannot run indefinitely.
    task.delay(TEST_DURATION, function()
        if running and testNumber == thisTest then
            stopTest()
        end
    end)
end

remote.OnServerEvent:Connect(function(player, action)
    if action == "RequestStats" then
        return
    end

    -- Only your approved UserId can control the test.
    if not isAdmin(player) then
        return
    end

    if action == "Start" then
        startTest(player)
    elseif action == "Stop" then
        stopTest()
    end
end)

-- Send server readings to each player once per second.
task.spawn(function()
    while true do
        task.wait(1)

        if dtSamples > 0 then
            local averageDt = dtTotal / dtSamples
            serverFPS = averageDt > 0 and (1 / averageDt) or 0
        end

        dtTotal = 0
        dtSamples = 0

        local memoryMB = -1
        pcall(function()
            memoryMB = Stats:GetTotalMemoryUsageMb()
        end)

        for _, player in ipairs(Players:GetPlayers()) do
            local ping = -1
            pcall(function()
                ping = math.floor(player:GetNetworkPing() * 1000)
            end)

            remote:FireClient(player, "Telemetry", {
                serverFPS = math.floor(serverFPS),
                memory = math.floor(memoryMB),
                players = #Players:GetPlayers(),
                ping = ping
            })
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if isAdmin(player) and running then
        stopTest()
    end
end)
