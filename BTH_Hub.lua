-- BTH Hub v1.0.6
local Player = game:GetService("Players").LocalPlayer
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CFG = {WindowWidth=620, WindowHeight=365}
local State = {status="Ready", dig=false}
local connections = {}
local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections,c)
    return c
end
local setStatus
local old = CoreGui:FindFirstChild("BTHHub")
if old then old:Destroy() end
local legacy = Player:WaitForChild("PlayerGui"):FindFirstChild("BTHHub")
if legacy then legacy:Destroy() end
local remote = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Network"):WaitForChild("Events"):WaitForChild("ToolCollect")

local THEME = {
    Background = Color3.fromRGB(18, 21, 29),
    Sidebar = Color3.fromRGB(15, 18, 25),
    Panel = Color3.fromRGB(25, 29, 39),
    Control = Color3.fromRGB(34, 39, 51),
    Hover = Color3.fromRGB(44, 51, 67),
    Border = Color3.fromRGB(52, 60, 77),

    Accent = Color3.fromRGB(102, 153, 239),
    AccentDim = Color3.fromRGB(39, 55, 80),

    Text = Color3.fromRGB(239, 242, 248),
    Muted = Color3.fromRGB(151, 161, 178),

    Green = Color3.fromRGB(102, 214, 162),
    Red = Color3.fromRGB(232, 112, 123)
}

local FONT = Enum.Font.Gotham
local FONT_BOLD = Enum.Font.GothamBold

local function create(class, props, radius)
    local object = Instance.new(class)

    for key, value in pairs(props) do
        object[key] = value
    end

    if radius then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = object
    end

    return object
end

local function addStroke(parent)
    return create("UIStroke", {
        Color = THEME.Border,
        Thickness = 1,
        Parent = parent
    })
end

local gui = create("ScreenGui", {
    Name = "BTHHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Global,
    Parent = CoreGui
})

local main = create("Frame", {
    Size = UDim2.fromOffset(CFG.WindowWidth, CFG.WindowHeight),
    Position = UDim2.new(0.5, 0, 0.4, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = THEME.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Parent = gui
}, 8)

addStroke(main)

local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 43),
    BackgroundColor3 = THEME.Sidebar,
    BorderSizePixel = 0,
    Parent = main
})

create("Frame", {
    Size = UDim2.fromOffset(3, 20),
    Position = UDim2.fromOffset(14, 11),
    BackgroundColor3 = THEME.Accent,
    BorderSizePixel = 0,
    Parent = header
}, 2)

create("TextLabel", {
    Size = UDim2.fromOffset(150, 43),
    Position = UDim2.fromOffset(26, 0),
    BackgroundTransparency = 1,
    Text = "BTH HUB",
    TextSize = 15,
    Font = FONT_BOLD,
    TextColor3 = THEME.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = header
})

create("TextLabel", {
    Size = UDim2.fromOffset(70, 23),
    Position = UDim2.new(1, -83, 0.5, -11),
    BackgroundColor3 = THEME.Control,
    Text = "RCtrl",
    TextSize = 11,
    Font = FONT,
    TextColor3 = THEME.Muted,
    Parent = header
}, 4)

local sidebar = create("Frame", {
    Size = UDim2.new(0, 118, 1, -69),
    Position = UDim2.fromOffset(0, 43),
    BackgroundColor3 = THEME.Sidebar,
    BorderSizePixel = 0,
    Parent = main
})

local sideList = create("Frame", {
    Size = UDim2.new(1, -14, 1, -16),
    Position = UDim2.fromOffset(7, 8),
    BackgroundTransparency = 1,
    Parent = sidebar
})

create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = sideList
})

local content = create("Frame", {
    Size = UDim2.new(1, -118, 1, -69),
    Position = UDim2.fromOffset(118, 43),
    BackgroundTransparency = 1,
    Parent = main
})

local footer = create("Frame", {
    Size = UDim2.new(1, 0, 0, 26),
    Position = UDim2.new(0, 0, 1, -26),
    BackgroundColor3 = THEME.Sidebar,
    BorderSizePixel = 0,
    Parent = main
})

local statusDot = create("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.new(0, 12, 0.5, -3),
    BackgroundColor3 = THEME.Accent,
    Parent = footer
}, 6)

local statusLabel = create("TextLabel", {
    Size = UDim2.new(1, -155, 1, 0),
    Position = UDim2.fromOffset(25, 0),
    BackgroundTransparency = 1,
    Text = State.status,
    TextSize = 11,
    Font = FONT,
    TextColor3 = THEME.Muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = footer
})

create("TextLabel", {
    Size = UDim2.fromOffset(125, 26),
    Position = UDim2.new(1, -136, 0, 0),
    BackgroundTransparency = 1,
    Text = "@" .. Player.Name,
    TextSize = 10,
    Font = FONT,
    TextColor3 = THEME.Muted,
    TextXAlignment = Enum.TextXAlignment.Right,
    Parent = footer
})

setStatus = function(message)
    State.status = message
    statusLabel.Text = message

    if message:lower():find("error")
        or message:lower():find("stalled") then
        statusDot.BackgroundColor3 = THEME.Red
    elseif State.dig then
        statusDot.BackgroundColor3 = THEME.Green
    else
        statusDot.BackgroundColor3 = THEME.Accent
    end
end

local tabs = {}

local function switchTab(name)
    for tabName, data in pairs(tabs) do
        local selected = tabName == name

        data.page.Visible = selected
        data.indicator.Visible = selected
        data.button.BackgroundColor3 = selected
            and THEME.Control or THEME.Sidebar

        data.button.TextColor3 = selected
            and THEME.Text or THEME.Muted
    end
end

local function addTab(name, order)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        LayoutOrder = order,
        BackgroundColor3 = THEME.Sidebar,
        AutoButtonColor = false,
        Text = "   " .. name,
        TextSize = name == "Glitch Challenge" and 10 or 12,
        Font = FONT,
        TextColor3 = THEME.Muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = sideList
    }, 4)

    local indicator = create("Frame", {
        Size = UDim2.fromOffset(3, 18),
        Position = UDim2.new(0, 0, 0.5, -9),
        BackgroundColor3 = THEME.Accent,
        Visible = false,
        Parent = button
    }, 2)

    local page = create("Frame", {
        Size = UDim2.new(1, -20, 1, -20),
        Position = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = content
    })

    tabs[name] = {
        button = button,
        indicator = indicator,
        page = page
    }

    connect(button.MouseButton1Click, function()
        switchTab(name)
    end)

    return page
end

local function makePanel(parent)
    local panel = create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.Panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = parent
    }, 5)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 11),
        PaddingBottom = UDim.new(0, 11),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = panel
    })

    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = panel
    })

    return panel
end

local function makeColumns(parent)
    local leftHolder = create("Frame", {
        Size = UDim2.new(0.5, -5, 1, 0),
        BackgroundTransparency = 1,
        Parent = parent
    })

    local rightHolder = create("Frame", {
        Size = UDim2.new(0.5, -5, 1, 0),
        Position = UDim2.new(0.5, 5, 0, 0),
        BackgroundTransparency = 1,
        Parent = parent
    })

    return makePanel(leftHolder), makePanel(rightHolder)
end

local function heading(parent, title, order)
    return create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        LayoutOrder = order,
        BackgroundTransparency = 1,
        Text = title,
        TextSize = 12,
        Font = FONT_BOLD,
        TextColor3 = THEME.Muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = parent
    })
end

local function infoRow(parent, text, order)
    local frame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        LayoutOrder = order,
        BackgroundColor3 = THEME.Control,
        BorderSizePixel = 0,
        Parent = parent
    }, 4)

    return create("TextLabel", {
        Size = UDim2.new(1, -18, 1, 0),
        Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextSize = 12,
        Font = FONT,
        TextColor3 = THEME.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame
    })
end

local function makeButton(parent, title, order, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        LayoutOrder = order,
        BackgroundColor3 = THEME.Control,
        AutoButtonColor = false,
        Text = "  " .. title,
        TextSize = 12,
        Font = FONT,
        TextColor3 = THEME.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = parent
    }, 4)

    connect(button.MouseEnter, function()
        button.BackgroundColor3 = THEME.Hover
    end)

    connect(button.MouseLeave, function()
        button.BackgroundColor3 = THEME.Control
    end)

    connect(button.MouseButton1Click, function()
        callback(button)
    end)

    return button
end

local function makeToggle(parent, title, order, callback)
    local enabled = false

    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 35),
        LayoutOrder = order,
        BackgroundColor3 = THEME.Control,
        AutoButtonColor = false,
        Text = "",
        Parent = parent
    }, 4)

    create("TextLabel", {
        Size = UDim2.new(1, -55, 1, 0),
        Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextSize = 12,
        Font = FONT,
        TextColor3 = THEME.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = button
    })

    local track = create("Frame", {
        Size = UDim2.fromOffset(34, 18),
        Position = UDim2.new(1, -43, 0.5, -9),
        BackgroundColor3 = THEME.Border,
        Parent = button
    }, 10)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = THEME.Text,
        Parent = track
    }, 7)

    local function set(value)
        enabled = value

        track.BackgroundColor3 = enabled
            and THEME.Accent or THEME.Border

        knob.Position = enabled
            and UDim2.fromOffset(19, 3)
            or UDim2.fromOffset(3, 3)
    end

    connect(button.MouseButton1Click, function()
        set(not enabled)
        callback(enabled)
    end)

    return set
end

local homePage = addTab("Home", 1)
local farmPage = addTab("Farming", 2)
local tpPage = addTab("Teleports", 3)
local homePanel = makePanel(homePage)
local farmLeft, farmRight = makeColumns(farmPage)
local tpLeft, tpRight = makeColumns(tpPage)
heading(homePanel, "OVERVIEW", 1)
infoRow(homePanel, "Welcome, " .. Player.DisplayName, 2)
local sessionLabel = infoRow(homePanel, "Session Time: 00:00:00", 3)
local modeLabel = infoRow(homePanel, "Mode: Idle", 4)
infoRow(homePanel, "BTH Hub v1.0.6", 5)
heading(farmLeft, "FARMING", 1)
local generation = 0
local setDigVisual
setDigVisual = makeToggle(farmLeft, "Auto Dig", 2, function(value)
    State.dig = value
    generation += 1
    local id = generation
    modeLabel.Text = value and "Mode: Auto Dig" or "Mode: Idle"
    setStatus(value and "Auto Dig active" or "Ready")
    if not value then return end
    task.spawn(function()
        while gui.Parent and State.dig and generation == id do
            local ok, err = pcall(function()
                remote:FireServer(buffer.fromstring("BSRP\001\000\000"))
            end)
            if not ok then
                if generation == id and gui.Parent then
                    State.dig = false
                    setDigVisual(false)
                    modeLabel.Text = "Mode: Idle"
                    setStatus("Auto Dig error")
                    warn(err)
                end
                break
            end
            task.wait(0.1)
        end
    end)
end)
-- Hive teleport: resolve the current claim using the game's hive identifiers.
local function getHiveDestination()
    local platforms = workspace:FindFirstChild("HivePlatforms")
        or workspace:FindFirstChild("HivePlatforms", true)
    if not platforms then
        return nil, "HivePlatforms not visible on client"
    end

    local function destination(platform, method)
        if not platform or platform.Parent ~= platforms then return nil end
        local marker = platform:FindFirstChild("HiveRespawnPoint")
        if marker and marker:IsA("BasePart") then
            return CFrame.new(marker.Position + Vector3.new(0, 4, 0)), method
        end
        return nil
    end

    local function byId(id, method)
        if typeof(id) == "Instance" then id = id.Name end
        if type(id) ~= "number" and type(id) ~= "string" then return nil end
        local name = tostring(id)
        local number = tonumber(name) or tonumber(name:match("^Hive(%d+)$"))
        local platform = platforms:FindFirstChild(name)
        if not platform and number and number >= 1 and number % 1 == 0 then
            platform = platforms:FindFirstChild("Hive" .. tostring(number))
        end
        return destination(platform, method)
    end

    -- The exported game first matches Player.Honeycomb.Value.Name to the slot.
    local ref = Player:FindFirstChild("Honeycomb")
    local honeycomb = ref and ref:IsA("ObjectValue") and ref.Value
    if honeycomb then
        local cf, method = byId(honeycomb, "Honeycomb name")
        if cf then return cf, method end
    end

    for _, platform in ipairs(platforms:GetChildren()) do
        local owner = platform:FindFirstChild("PlayerRef")
        local hive = platform:FindFirstChild("Honeycomb") or platform:FindFirstChild("Hive")
        if (owner and owner:IsA("ObjectValue") and owner.Value == Player)
            or (honeycomb and hive and hive:IsA("ObjectValue") and hive.Value == honeycomb) then
            local cf, method = destination(platform, "Ownership reference")
            if cf then return cf, method end
        end
    end

    -- The server stores the claimed slot in Transient.ClaimedHive.
    -- Read the already-loaded client stats; never modify them.
    local rs = game:GetService("ReplicatedStorage")
    local client = rs:FindFirstChild("Client")
    local systems = client and client:FindFirstChild("Systems")
    local cache = systems and systems:FindFirstChild("ClientStatCache")
    local claimedId
    if cache and cache:IsA("ModuleScript") then
        local ok, value = pcall(function()
            local module = require(cache)
            local stats
            if type(module.Peek) == "function" then
                stats = module:Peek()
            end
            if not stats and type(module.Get) == "function" then
                stats = module:Get()
            end
            return stats and stats.Transient and stats.Transient.ClaimedHive
        end)
        if ok then claimedId = value end
        local cf, method = byId(claimedId, "ClaimedHive stat")
        if cf then return cf, method end
    end

    -- The game's claim handler also writes the exact username on the hive pad.
    for _, platform in ipairs(platforms:GetChildren()) do
        for _, object in ipairs(platform:GetDescendants()) do
            if object:IsA("TextLabel") and object.Text == Player.Name then
                local cf, method = destination(platform, "Hive nameplate")
                if cf then return cf, method end
            end
        end
    end

    -- A personal spawn is useful only if it belongs to a hive platform.
    local spawn = Player.RespawnLocation
    if spawn then
        for _, platform in ipairs(platforms:GetChildren()) do
            if spawn:IsDescendantOf(platform) then
                local cf, method = destination(platform, "Hive spawn")
                if cf then return cf, method end
            end
        end
    end

    if claimedId then
        return nil, "Claimed slot " .. tostring(claimedId) .. " has no visible marker"
    end
    return nil, "HivePlatforms found; no matching claim on client"
end

heading(tpLeft, "FIELD & HIVE", 1)
local teleportBusy = false
makeButton(tpLeft, "Teleport to Hive", 2, function()
    if teleportBusy then return end
    teleportBusy = true
    setStatus("Finding claimed hive...")
    task.spawn(function()
        local ok, err = pcall(function()
            local destination, method = getHiveDestination()
            if not gui.Parent then return end
            if not destination then
                setStatus(method)
                return
            end
            local character = Player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not root or not humanoid or humanoid.Health <= 0 then
                setStatus("Character not ready")
                return
            end
            root.CFrame = destination
            root.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.5)
            if not gui.Parent then return end
            if root.Parent and (root.Position - destination.Position).Magnitude <= 15 then
                setStatus("Hive reached (" .. method .. ")")
            else
                setStatus("Hive found; movement not confirmed")
            end
        end)
        teleportBusy = false
        if not ok and gui.Parent then
            setStatus("Hive teleport error")
            warn("[BTH] Hive teleport:", err)
        end
    end)
end)

switchTab("Home")
local started = os.clock()
task.spawn(function()
    while gui.Parent do
        local t = math.floor(os.clock()-started)
        sessionLabel.Text = string.format("Session Time: %02d:%02d:%02d", math.floor(t/3600), math.floor(t/60)%60, t%60)
        task.wait(1)
    end
end)
header.Active = true
local dragging = false
local dragStart
local startPosition

connect(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position

        local release
        release = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                release:Disconnect()
            end
        end)
    end
end)

connect(UIS.InputChanged, function(input)
    if not dragging or not dragStart or not startPosition then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)
-- Fast, modern window transition: no cinematic overlays or temporary GUI.
-- UIScale scales the entire interface together, preventing stray fixed-size rows.
local alive = true
local windowScale = Instance.new('UIScale')
windowScale.Scale = 1
windowScale.Parent = main
local uiOpen = true
local animationTween = nil
local function setWindowOpen(open, instant)
    uiOpen = open
    if animationTween then animationTween:Cancel(); animationTween = nil end
    if not alive then return end
    if instant then
        windowScale.Scale = open and 1 or .965
        main.Visible = open
        return
    end
    if open then
        windowScale.Scale = .965
        main.Visible = true
    end
    local tween = TweenService:Create(windowScale,
        TweenInfo.new(open and .12 or .095, Enum.EasingStyle.Quart,
            open and Enum.EasingDirection.Out or Enum.EasingDirection.In),
        {Scale = open and 1 or .965})
    animationTween = tween
    tween:Play()
    local thisTween = tween
    task.spawn(function()
        thisTween.Completed:Wait()
        if animationTween ~= thisTween or not alive then return end
        animationTween = nil
        main.Visible = uiOpen
    end)
end
connect(UIS.InputBegan, function(input, processed)
    if processed or input.KeyCode ~= Enum.KeyCode.RightControl then return end
    setWindowOpen(not uiOpen, false)
end)
-- Initial reveal is quick and clean.

gui.Destroying:Connect(function()
    alive = false
    State.dig = false
    generation += 1
    if animationTween then animationTween:Cancel() end
    for _, c in ipairs(connections) do c:Disconnect() end
end)
setStatus("Ready")
print("[BTH Hub v1.0.6] Successfully loaded!")
