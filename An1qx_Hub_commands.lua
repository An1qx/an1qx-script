local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
if not player then
    warn("An1qx Hub: LocalPlayer unavailable")
    return
end

local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("An1qxHub")
if old then
    old:Destroy()
end

--// Theme
local GREEN = Color3.fromRGB(0, 255, 65)
local DARK_GREEN = Color3.fromRGB(0, 90, 25)
local BLACK = Color3.fromRGB(5, 5, 5)
local RED = Color3.fromRGB(180, 40, 40)
local WHITE = Color3.fromRGB(220, 255, 220)

--// State
local flying = false
local noclip = false
local flyConnection
local noclipConnection

local function character()
    return player.Character
end

local function humanoid()
    local c = character()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function root()
    local c = character()
    return c and c:FindFirstChild("HumanoidRootPart")
end

--// GUI
local gui = Instance.new("ScreenGui")
gui.Name = "An1qxHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(600, 420)
frame.Position = UDim2.new(0.5, -300, 0.5, -210)
frame.BackgroundColor3 = BLACK
frame.BorderColor3 = GREEN
frame.BorderSizePixel = 2
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = DARK_GREEN
header.BorderSizePixel = 0
header.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "An1qx Hub"
title.TextColor3 = GREEN
title.Font = Enum.Font.Code
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -35, 0, 4)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = RED
close.Font = Enum.Font.Code
close.Parent = header

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local commandList = Instance.new("ScrollingFrame")
commandList.Size = UDim2.new(0, 230, 1, -85)
commandList.Position = UDim2.fromOffset(8, 47)
commandList.BackgroundColor3 = Color3.fromRGB(8, 15, 8)
commandList.BorderColor3 = DARK_GREEN
commandList.ScrollBarThickness = 5
commandList.ScrollBarImageColor3 = GREEN
commandList.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 2)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = commandList

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1, -255, 1, -85)
output.Position = UDim2.fromOffset(245, 47)
output.BackgroundColor3 = Color3.fromRGB(3, 8, 3)
output.BorderColor3 = DARK_GREEN
output.ScrollBarThickness = 5
output.ScrollBarImageColor3 = GREEN
output.Parent = frame

local outputLayout = Instance.new("UIListLayout")
outputLayout.Padding = UDim.new(0, 2)
outputLayout.SortOrder = Enum.SortOrder.LayoutOrder
outputLayout.Parent = output

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -16, 0, 30)
input.Position = UDim2.fromOffset(8, 1)
input.BackgroundColor3 = BLACK
input.BorderColor3 = GREEN
input.TextColor3 = GREEN
input.PlaceholderColor3 = DARK_GREEN
input.PlaceholderText = "Type command, e.g. !speed 50"
input.Text = ""
input.Font = Enum.Font.Code
input.TextSize = 14
input.ClearTextOnFocus = false
input.Parent = frame

--// Console
local outputCount = 0
local function printOut(text, color)
    outputCount += 1

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = "> " .. tostring(text)
    label.TextColor3 = color or GREEN
    label.Font = Enum.Font.Code
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.LayoutOrder = outputCount
    label.Parent = output

    task.defer(function()
        output.CanvasSize = UDim2.fromOffset(0, outputLayout.AbsoluteContentSize.Y + 8)
        output.CanvasPosition = Vector2.new(0, math.max(0, output.CanvasSize.Y.Offset))
    end)
end

--// Commands
local commands = {}

local function stopFly()
    flying = false
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    local r = root()
    if r then
        local bv = r:FindFirstChild("An1qxFlyVelocity")
        local bg = r:FindFirstChild("An1qxFlyGyro")
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end

    local h = humanoid()
    if h then
        h.PlatformStand = false
    end
end

commands.fly = function(args)
    local speed = tonumber(args[1]) or 50
    stopFly()

    local r = root()
    local h = humanoid()
    if not r or not h then
        printOut("Character not ready", RED)
        return
    end

    flying = true
    h.PlatformStand = true

    local bv = Instance.new("BodyVelocity")
    bv.Name = "An1qxFlyVelocity"
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Parent = r

    local bg = Instance.new("BodyGyro")
    bg.Name = "An1qxFlyGyro"
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.D = 100
    bg.Parent = r

    flyConnection = RunService.Heartbeat:Connect(function()
        if not flying or not r.Parent then
            stopFly()
            return
        end

        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end

        bv.Velocity = direction.Magnitude > 0 and direction.Unit * speed or Vector3.zero
        bg.CFrame = camera.CFrame
    end)

    printOut("Fly enabled | speed " .. speed)
end

commands.unfly = function()
    stopFly()
    printOut("Fly disabled")
end

commands.noclip = function()
    if noclipConnection then
        noclipConnection:Disconnect()
    end

    noclip = true
    noclipConnection = RunService.Stepped:Connect(function()
        if not noclip then return end
        local c = character()
        if c then
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)

    printOut("Noclip enabled")
end

commands.clip = function()
    noclip = false
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    printOut("Noclip disabled")
end

commands.speed = function(args)
    local value = tonumber(args[1]) or 16
    local h = humanoid()
    if h then
        h.WalkSpeed = value
        printOut("WalkSpeed = " .. value)
    else
        printOut("Humanoid not found", RED)
    end
end

commands.ws = commands.speed
commands.walkspeed = commands.speed

commands.jump = function(args)
    local value = tonumber(args[1]) or 50
    local h = humanoid()
    if h then
        h.JumpPower = value
        printOut("JumpPower = " .. value)
    else
        printOut("Humanoid not found", RED)
    end
end

commands.jp = commands.jump
commands.jumppower = commands.jump

commands.god = function()
    local h = humanoid()
    if h then
        h.MaxHealth = math.huge
        h.Health = math.huge
        printOut("Client god mode enabled")
    end
end

commands.ungod = function()
    local h = humanoid()
    if h then
        h.MaxHealth = 100
        h.Health = 100
        printOut("God mode disabled")
    end
end

commands.invisible = function()
    local c = character()
    if c then
        for _, obj in ipairs(c:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.LocalTransparencyModifier = 1
            elseif obj:IsA("Decal") then
                obj.Transparency = 1
            end
        end
        printOut("Invisible")
    end
end

commands.visible = function()
    local c = character()
    if c then
        for _, obj in ipairs(c:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.LocalTransparencyModifier = 0
            elseif obj:IsA("Decal") then
                obj.Transparency = 0
            end
        end
        printOut("Visible")
    end
end

commands.gravity = function(args)
    local value = tonumber(args[1]) or 196.2
    workspace.Gravity = value
    printOut("Gravity = " .. value)
end

commands.fullbright = function()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(128, 128, 128)
    printOut("Fullbright enabled")
end

commands.unfullbright = function()
    Lighting.Brightness = 1
    Lighting.GlobalShadows = true
    printOut("Fullbright disabled")
end

commands.pos = function()
    local r = root()
    if r then
        local p = r.Position
        printOut(string.format("X %.1f | Y %.1f | Z %.1f", p.X, p.Y, p.Z))
    end
end

commands.players = function()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        table.insert(names, p.Name)
    end
    printOut(table.concat(names, ", "))
end

commands.reset = function()
    local h = humanoid()
    if h then
        h.Health = 0
        printOut("Reset")
    end
end

commands.cmds = function()
    printOut("=== An1qx Hub Commands ===", WHITE)

    local names = {}
    for name in pairs(commands) do
        table.insert(names, name)
    end
    table.sort(names)

    for i = 1, #names, 4 do
        local row = {}
        for j = i, math.min(i + 3, #names) do
            table.insert(row, "!" .. names[j])
        end
        printOut(table.concat(row, "    "))
    end
end

commands.help = commands.cmds

commands.clear = function()
    for _, child in ipairs(output:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    outputCount = 0
end

--// Execute
local function execute(text)
    text = text:match("^%s*(.-)%s*$")
    if text == "" then return end

    if text:sub(1, 1) == "!" then
        text = text:sub(2)
    end

    local parts = {}
    for word in text:gmatch("%S+") do
        table.insert(parts, word)
    end

    local name = (parts[1] or ""):lower()
    table.remove(parts, 1)

    local command = commands[name]
    if command then
        local ok, err = pcall(command, parts)
        if not ok then
            printOut("Error: " .. tostring(err), RED)
        end
    else
        printOut("Unknown command: " .. name, RED)
    end
end

input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local text = input.Text
        input.Text = ""
        execute(text)
    end
end)

--// Visible command buttons
local commandNames = {
    "cmds", "fly", "unfly", "noclip", "clip",
    "speed", "jump", "god", "ungod", "invisible",
    "visible", "gravity", "fullbright", "unfullbright",
    "pos", "players", "reset", "clear"
}

for _, name in ipairs(commandNames) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -8, 0, 28)
    button.BackgroundColor3 = BLACK
    button.BorderColor3 = DARK_GREEN
    button.Text = "!" .. name
    button.TextColor3 = GREEN
    button.Font = Enum.Font.Code
    button.TextSize = 13
    button.Parent = commandList

    button.MouseButton1Click:Connect(function()
        execute("!" .. name)
    end)
end

printOut("An1qx Hub loaded successfully.", WHITE)
printOut("Click a command on the left or type !cmds.", GREEN)
printOut("Fly: W/A/S/D + Space/Ctrl.", GREEN)

-- F4 toggle
UserInputService.InputBegan:Connect(function(inputObject, processed)
    if processed then return end

    if inputObject.KeyCode == Enum.KeyCode.F4 then
        frame.Visible = not frame.Visible
    end
end)
