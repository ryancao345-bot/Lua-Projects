-- BTH Hub v1.6.12
local Player = game:GetService("Players").LocalPlayer
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local CFG = {WindowWidth=620, WindowHeight=365}
local State = {status="Ready", dig=false, farm=false, phase="Idle"}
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
    elseif State.dig or State.farm then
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

local refreshMaster = function() end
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
        refreshMaster()
    end

    -- Programmatic requests use exactly the same callback as individual clicks.
    -- The visual-only setter remains available for automatic feature shutdowns.
    local function request(value)
        if enabled == value then return end
        set(value)
        callback(value)
        refreshMaster()
    end

    connect(button.MouseButton1Click, function()
        request(not enabled)
    end)

    return set, request
end

local homePage = addTab("Home", 1)
local farmPage = addTab("Farming", 2)
local tpPage = addTab("Teleports", 3)
local homePanel, movementPanel = makeColumns(homePage)
local farmLeft, farmRight = makeColumns(farmPage)
local tpLeft, tpRight = makeColumns(tpPage)
heading(homePanel, "OVERVIEW", 1)
infoRow(homePanel, "Welcome, " .. Player.DisplayName, 2)
local sessionLabel = infoRow(homePanel, "Session Time: 00:00:00", 3)
local modeLabel = infoRow(homePanel, "Mode: Idle", 4)
infoRow(homePanel, "BTH Hub v1.6.12", 5)
-- Read-only hive export. No remote calls, movement or changes to the hive.
do
    local function formatHive(hive)
        local bees, groups = {}, {}
        local giftedCount = 0
        for columnKey, column in pairs(hive) do
            local x = type(columnKey) == "string" and tonumber(columnKey:match("^x(%d+)$"))
            if x and type(column) == "table" then
                for rowKey, bee in pairs(column) do
                    local y = type(rowKey) == "string" and tonumber(rowKey:match("^y(%d+)$"))
                    if y and type(bee) == "table" and type(bee.Type) == "string" and bee.Type ~= "" and bee.Type ~= "Empty" then
                        local gifted = false
                        if type(bee.Traits) == "table" then
                            for _, trait in pairs(bee.Traits) do
                                if trait == "Gifted" then gifted = true; break end
                            end
                        end
                        if gifted then giftedCount = giftedCount + 1 end
                        local name = bee.Type
                        local group = groups[name] or {count=0, gifted=0}
                        groups[name] = group
                        group.count = group.count + 1
                        if gifted then group.gifted = group.gifted + 1 end
                        bees[#bees+1] = {x=x, y=y, name=name, gifted=gifted, level=tonumber(bee.Level or bee.Lvl)}
                    end
                end
            end
        end
        table.sort(bees, function(a,b)
            if a.y ~= b.y then return a.y > b.y end
            return a.x < b.x
        end)
        local names = {}
        for name in pairs(groups) do names[#names+1] = name end
        table.sort(names)
        local lines = {string.format("BTH Hive | %d bees | %d gifted", #bees, giftedCount), "", "Bee counts:"}
        for _, name in ipairs(names) do
            local group = groups[name]
            lines[#lines+1] = string.format("%dx %s (%d gifted)", group.count, name, group.gifted)
        end
        lines[#lines+1] = ""
        lines[#lines+1] = "Slots (top to bottom):"
        for _, bee in ipairs(bees) do
            lines[#lines+1] = string.format("C%d,%d: %s%s | Lv. %s", bee.x, bee.y, bee.gifted and "Gifted " or "", bee.name, tostring(bee.level or "?"))
        end
        return table.concat(lines, "\n"), #bees
    end

    local copying = false
    makeButton(homePanel, "Copy Hive", 6, function(button)
        if copying then return end
        copying = true
        button.Text = "  Reading hive..."
        local ok, report, count = pcall(function()
            local rs = game:GetService("ReplicatedStorage")
            local client = rs:FindFirstChild("Client")
            local systems = client and client:FindFirstChild("Systems")
            local module = systems and systems:FindFirstChild("ClientStatCache")
            if not module or not module:IsA("ModuleScript") then error("Hive stats module unavailable") end
            local cache = require(module)
            if type(cache.Peek) ~= "function" then error("Hive cache unavailable") end
            local stats = cache:Peek("Honeycomb")
            if type(stats) ~= "table" then error("Hive data not loaded yet") end
            local result, n = formatHive(stats)
            if n == 0 then error("No bees in loaded hive data") end
            return result, n
        end)
        if not ok then
            if gui.Parent then button.Text = "  Copy Hive - retry"; setStatus("Hive data unavailable - retry") end
            warn("[BTH] Copy Hive:", report)
        elseif gui.Parent then
            print(report)
            local clipboard = setclipboard or toclipboard
            local copied = type(clipboard) == "function" and pcall(clipboard, report)
            button.Text = copied and ("  Copied " .. count .. " bees!") or ("  Printed " .. count .. " bees (F9)")
            setStatus(copied and "Hive copied and printed" or "Hive printed; clipboard unavailable")
        end
        copying = false
        task.delay(3, function()
            if gui.Parent and button.Parent and not copying then button.Text = "  Copy Hive" end
        end)
    end)
end
-- Independent anti-idle control. Never disable the game's own event connections.
do
    local enabled, busy = false, false
    local nextAttempt = 0
    local INTERVAL = 300
    local status
    local function sendActivity()
        if not enabled or busy or not gui.Parent or os.clock() < nextAttempt then return end
        busy = true
        local ok, err = pcall(function()
            local input = game:GetService("VirtualInputManager")
            input:SendMouseButtonEvent(0, 0, 1, true, game, 0)
            task.wait(0.05)
            -- Always release the button, even if disabled during the wait.
            input:SendMouseButtonEvent(0, 0, 1, false, game, 0)
        end)
        if not ok and enabled and gui.Parent then
            ok, err = pcall(function()
                local input = game:GetService("VirtualUser")
                input:CaptureController()
                input:ClickButton2(Vector2.new(0, 0))
            end)
        end
        busy = false
        if not enabled or not gui.Parent then return end
        nextAttempt = os.clock() + (ok and INTERVAL or 60)
        status.Text = ok and "Anti AFK: Input sent" or "Anti AFK: Input unavailable"
        status.TextColor3 = ok and THEME.Green or THEME.Red
        if not ok then warn("[BTH] Anti AFK:", err) end
    end
    heading(homePanel, "SESSION", 7)
    local _, requestAntiIdle = makeToggle(homePanel, "Anti AFK", 8, function(value)
        enabled = value
        nextAttempt = os.clock() + (value and INTERVAL or 0)
        status.Text = value and "Anti AFK: Waiting" or "Anti AFK: Off"
        status.TextColor3 = THEME.Muted
    end)
    status = infoRow(homePanel, "Anti AFK: Off", 9)
    task.spawn(function()
        while gui.Parent do
            if enabled then sendActivity() end
            task.wait(1)
        end
    end)
    requestAntiIdle(true)
end
-- Independent movement setting. Do not include it in Farming's master toggle.
do
    local targetSpeed = 60
    local enabled = false
    local trackedHumanoid, normalSpeed, appliedSpeed
    heading(movementPanel, "MOVEMENT", 1)
    local function releaseSpeed()
        local h, previous, applied = trackedHumanoid, normalSpeed, appliedSpeed
        trackedHumanoid, normalSpeed, appliedSpeed = nil, nil, nil
        -- Do not overwrite a fresh game update, a death, or a movement lock.
        if h and h.Parent and h.Health > 0 and applied and previous
            and math.abs(h.WalkSpeed - applied) < 0.001 then
            h.WalkSpeed = previous
        end
    end
    local function updateSpeed()
        if not enabled or not gui.Parent then return end
        local character = Player.Character
        local h = character and character:FindFirstChildOfClass("Humanoid")
        if h ~= trackedHumanoid then
            releaseSpeed()
            trackedHumanoid = h
            normalSpeed = h and h.WalkSpeed or nil
        end
        if not h or not h.Parent or h.Health <= 0 then return end
        local current = h.WalkSpeed
        -- Only treat changes that were not our own last write as game speed.
        if not appliedSpeed or math.abs(current - appliedSpeed) > 0.001 then
            normalSpeed = current
            appliedSpeed = nil
        end
        -- Respect zero-speed locks and seated states rather than fighting them.
        if current <= 0 or h.Sit then return end
        if math.abs(current - targetSpeed) > 0.001 then
            appliedSpeed = targetSpeed
            h.WalkSpeed = targetSpeed
        end
    end
    local _, requestSpeedBoost = makeToggle(movementPanel, "Speed Boost", 2, function(value)
        enabled = value
        if enabled then updateSpeed() else releaseSpeed() end
    end)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 3,
        BackgroundColor3 = THEME.Control, BorderSizePixel = 0, Parent = movementPanel
    }, 4)
    create("TextLabel", {
        Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1, Text = "Walk Speed", TextSize = 12,
        Font = FONT, TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })
    local input = create("TextBox", {
        Size = UDim2.fromOffset(62, 24), Position = UDim2.new(1, -70, 0.5, -12),
        BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
        Text = tostring(targetSpeed), TextSize = 12, Font = FONT,
        TextColor3 = THEME.Text, ClearTextOnFocus = false, Parent = row
    }, 4)
    local border = addStroke(input)
    border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    connect(input.Focused, function() border.Color = THEME.Accent end)
    connect(input.FocusLost, function()
        local number = tonumber(input.Text)
        if number and number == number and number > -math.huge and number < math.huge then
            targetSpeed = math.clamp(math.floor(number + 0.5), 1, 100)
        end
        input.Text = tostring(targetSpeed)
        border.Color = THEME.Border
        updateSpeed()
    end)
    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 4,
        BackgroundTransparency = 1, Text = "Enter 1–100. Game may limit speed.",
        TextSize = 10, Font = FONT, TextColor3 = THEME.Muted,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, Parent = movementPanel
    })
    connect(RunService.Heartbeat, updateSpeed)
    connect(gui.Destroying, function()
        enabled = false
        releaseSpeed()
    end)
    -- Enable by default through the same path as a manual toggle click.
    requestSpeedBoost(true)
end
heading(farmLeft, "FARMING", 2)
local setDigVisual, requestDig
local digError
-- The farm-specific check is assigned after the field and flower helpers load.
local canDigFarm = function() return false, "Initializing" end
setDigVisual, requestDig = makeToggle(farmLeft, "Auto Dig", 3, function(value)
    State.dig = value
    digError = nil
    if not State.farm then
        modeLabel.Text = value and "Mode: Auto Dig" or "Mode: Idle"
        setStatus(value and "Auto Dig active" or "Ready")
    end
end)
-- Auto Dig is independently enabled. During Auto Farm, pause it outside the field phase.
-- Status counts successful local sends, not server acknowledgements or pollen gains.
do
    local digLabel = infoRow(farmRight, "Dig: Off", 2)
    digLabel.Parent.Size = UDim2.new(1, 0, 0, 44)
    digLabel.TextWrapped = true
    local digPayload = buffer.fromstring("BSRP\001\000\000")
    local sent, lastRefresh, lastStatus, lastCheckError = 0, 0, nil, nil
    local function updateDigStatus(status, color)
        local now = os.clock()
        if status ~= lastStatus or now - lastRefresh >= 0.5 then
            digLabel.Text = "Dig: " .. status .. "\nRequests sent: " .. tostring(sent)
            digLabel.TextColor3 = color
            if status ~= lastStatus then
                digLabel.Parent.Size = UDim2.new(1, 0, 0, color == THEME.Red and 78 or 44)
            end
            lastStatus, lastRefresh = status, now
        end
    end
    local function digStep()
        if not State.dig then
            if digError then return "Send error: " .. digError:gsub("^.-:%d+: ", ""):sub(1, 90), THEME.Red end
            return "Off", THEME.Muted
        end
        local character = Player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") then
            return "Paused - character not ready", THEME.Muted
        end
        if State.farm then
            if State.phase ~= "Farming" then
                return "Paused - " .. State.phase, THEME.Muted
            end
            local checked, allowed, reason = pcall(canDigFarm)
            if not checked then
                local detail = tostring(allowed)
                if detail ~= lastCheckError then warn("[BTH] Auto Dig eligibility:", detail) end
                lastCheckError = detail
                return "Check error - " .. detail:gsub("^.-:%d+: ", ""):sub(1, 90), THEME.Red
            end
            lastCheckError = nil
            if allowed ~= true then return "Paused - " .. (reason or "Not eligible"), THEME.Muted end
        end
        local ok, err = pcall(function() remote:FireServer(digPayload) end)
        if not ok then
            digError = tostring(err)
            if not State.farm then
                State.dig = false
                setDigVisual(false)
                modeLabel.Text = "Mode: Idle"
                setStatus("Auto Dig error")
            end
            warn("[BTH] Auto Dig:", err)
            return "Send error: " .. digError:gsub("^.-:%d+: ", ""):sub(1, 90), THEME.Red
        end
        digError = nil
        sent += 1
        return "Sending", THEME.Green
    end
    task.spawn(function()
        while gui.Parent do
            local status, color = digStep()
            updateDigStatus(status, color)
            task.wait(0.1)
        end
    end)
end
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

-- Farming controller: live field selection, one dig worker, and explicit phases.
local function liveRoot()
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and humanoid and humanoid.Health > 0 then return root end
    return nil
end

local function cleanNumber(raw)
    if raw == nil then return nil end
    local value = tonumber((tostring(raw):gsub(",", ""):gsub("%s", "")))
    if value and value == value and value >= 0 and value < math.huge then return value end
    return nil
end

local function readPollen()
    -- The hive conversion meter updater writes the plain CoreStats values.
    -- Prefer that live pair over the exact mirrors or formatted HUD text.
    local stats = Player:FindFirstChild("CoreStats")
    local function stat(name)
        local obj = stats and stats:FindFirstChild(name)
        return obj and obj:IsA("ValueBase") and cleanNumber(obj.Value) or nil
    end
    local p, c = stat("Pollen"), stat("Capacity")
    if p ~= nil and c and c > 0 then return p, c, "CoreStats (live)" end

    local playerGui = Player:FindFirstChildOfClass("PlayerGui")
    local screen = playerGui and playerGui:FindFirstChild("ScreenGui")
    local hud = screen and screen:FindFirstChild("MeterHUD")
    local meter = hud and hud:FindFirstChild("PollenMeter")
    local bar = meter and meter:FindFirstChild("Bar")
    local text = bar and bar:FindFirstChild("TextLabel")
    if text and text:IsA("TextLabel") then
        local left, right = text.Text:match("^%s*([%d,%.%s]+)%s*/%s*([%d,%.%s]+)%s*$")
        local hp, hc = cleanNumber(left), cleanNumber(right)
        if hp ~= nil and hc and hc > 0 then return hp, hc, "HUD" end
    end
    -- Exact mirrors may be stale during hive conversion. Never let a stale
    -- value keep the conversion loop running when the plain value is zero.
    if State.phase == "Converting" then
        return nil, nil, "Waiting for live stats"
    end
    local ep, ec = stat("PollenExact"), stat("CapacityExact")
    if ep ~= nil and ec and ec > 0 then return ep, ec, "CoreStats (exact)" end
    return nil, nil, "Unavailable"
end

-- FieldNames provides progression order; list the actual live FlowerZones,
-- including additional zones not present in that module.
local fieldOrder = {
    "Sunflower Field", "Dandelion Field", "Mushroom Field", "Blue Flower Field",
    "Clover Field", "Strawberry Field", "Spider Field", "Bamboo Field",
    "Pineapple Patch", "Stump Field", "Cactus Field", "Pumpkin Patch",
    "Pine Tree Forest", "Rose Field", "Mountain Top Field", "Ant Field",
    "Pepper Patch", "Coconut Field", "Hub Field"
}
local fieldRank = {}
for i, name in ipairs(fieldOrder) do fieldRank[name] = i end
local function fieldFolder()
    return workspace:FindFirstChild("FlowerZones") or workspace:FindFirstChild("FlowerZones", true)
end
local function getField(name)
    local folder = fieldFolder()
    local zone = folder and folder:FindFirstChild(name)
    return zone and zone:IsA("BasePart") and zone or nil
end
local function listFields()
    local folder = fieldFolder()
    local names = {}
    if folder then
        for _, zone in ipairs(folder:GetChildren()) do
            if zone:IsA("BasePart") then table.insert(names, zone.Name) end
        end
    end
    table.sort(names, function(a,b)
        local ra, rb = fieldRank[a] or 999, fieldRank[b] or 999
        if ra == rb then return a < b end
        return ra < rb
    end)
    return names
end
local function inField(zone, position)
    if not zone or not zone.Parent then return false end
    local p = zone.CFrame:PointToObjectSpace(position)
    local half = zone.Size * 0.5
    return math.abs(p.X) <= half.X and math.abs(p.Z) <= half.Z
        and p.Y >= -half.Y - 5 and p.Y <= half.Y + 20
end
local function fieldDestination(zone)
    local root = liveRoot()
    local humanoid = root and root.Parent:FindFirstChildOfClass("Humanoid")
    local height = humanoid and (humanoid.HipHeight + root.Size.Y/2) or 3
    return CFrame.new(zone.Position + Vector3.new(0, zone.Size.Y/2 + height + 0.15, 0))
end
local function conversionActive()
    local ref = Player:FindFirstChild("Honeycomb")
    local hive = ref and ref:IsA("ObjectValue") and ref.Value
    local phase = hive and hive:FindFirstChild("Phase")
    return Player:GetAttribute("ConvertingAtHive") == true
        or (phase and phase:IsA("ValueBase") and phase.Value == "Making") or false
end

-- The native conversion worker creates HoneyBeam on the bee's attachment.
-- Attachment1 points to the backpack for bag loads and to the balloon for
-- balloon loads. The server clears the link immediately before awarding honey.
local function backpackCarryLinks()
    local character = Player.Character
    local bees = workspace:FindFirstChild("Bees")
    if not character or not bees then return nil end
    local attachment = character:FindFirstChild("BodyBackAttachment", true)
    if not attachment then return nil end
    local count = 0
    for _, object in ipairs(bees:GetDescendants()) do
        if object:IsA("Beam") and object.Name == "HoneyBeam" and
            object.Attachment1 == attachment then
            count = count + 1
        end
    end
    return count
end
local function goTo(destination, stillActive)
    if not stillActive() then return false, "Cancelled" end
    local root = liveRoot()
    if not root then return false, "Character not ready" end
    root.CFrame = destination
    root.AssemblyLinearVelocity = Vector3.zero
    task.wait(0.5)
    if not stillActive() then return false, "Cancelled" end
    if liveRoot() ~= root or (root.Position - destination.Position).Magnitude > 15 then
        return false, "Movement not confirmed"
    end
    return true
end

heading(farmRight, "FARM STATUS", 1)
local fieldLabel = infoRow(farmRight, "Field: None", 3)
local pollenLabel = infoRow(farmRight, "Backpack: --", 4)
local cycleLabel = infoRow(farmRight, "Cycles: 0", 5)
local phaseLabel = infoRow(farmRight, "Phase: Idle", 6)
local sourceLabel = infoRow(farmRight, "Stats: Waiting", 7)
local farmGeneration = 0
local conversionWorker
local function cancelConversionWorker()
    local worker = conversionWorker
    conversionWorker = nil
    if worker and coroutine.status(worker) ~= "dead" then
        pcall(task.cancel, worker)
    end
end
local teleportBusy = false
local setFarmVisual, requestFarm
local farmCycles = 0
local selectedField
-- Collectible visuals are created by CollectiblesAnimator in workspace.Collectibles.
-- Parts are pooled; the CollectibleID, not the part instance alone, identifies a token.
local tokenRecords = {}
local bubbleRecords = {}
local tokenTarget
local tokenGoal
local pendingPickups = {} -- confirmation happens in the background, never while standing still
local idlePatch = {zone=nil, target=nil, scanAt=0, checkAt=0, flowers={}, grid={}, deadline=0, fallback=nil, moveAt=0, settledAt=nil}
local tokenStatus = infoRow(farmRight, "Token: --", 8)
local espEnabled = true
local espFolder = Instance.new("Folder")
espFolder.Name = "BTH_TokenESP"
espFolder.Parent = workspace
local function removeBox(record)
    if record.box then record.box:Destroy(); record.box = nil end
    if record.proxy then record.proxy:Destroy(); record.proxy = nil end
end
local function removeRecord(part)
    local record = tokenRecords[part]
    if record then
        removeBox(record)
        tokenRecords[part] = nil
    end
end
local function resetTokenTarget()
    tokenTarget = nil
    tokenGoal = nil
    if tokenStatus.Parent then tokenStatus.Text = "Token: --" end
end
-- Match exported tokens first; support older client visuals without the debug attributes.
local function tokenId(part)
    return part:GetAttribute("CollectibleID") or part.Name:match("^[Cc]ollectible_(.+)$") or part
end
local function visibleDecal(part)
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Decal") and child.Texture ~= "" and child.Transparency < 0.98 then
            return true
        end
    end
    return false
end
local function isToken(part, trustedFolder)
    if not part:IsA("BasePart") or not part:IsDescendantOf(workspace) then return false end
    if part:IsDescendantOf(espFolder) or part:GetAttribute("TreasureID") ~= nil then return false end
    local name = part.Name:lower()
    if name:find("treasure", 1, true) then return false end
    if not visibleDecal(part) then return false end
    if part:GetAttribute("CollectibleID") ~= nil or name:match("^collectible_") then return true end
    -- Only relax the metadata requirement inside a dedicated token container.
    return trustedFolder == true and part.Anchored and not part.CanCollide
end
-- Visual lifetime is separate from pickup eligibility. Collected tokens
-- remain in the world while the native animator lifts, rotates and shrinks them.
local function tokenVisualPresent(record)
    if not record or tokenRecords[record.part] ~= record then return false end
    local part = record.part
    if part.Parent ~= record.parent or not part:IsDescendantOf(workspace)
        or tokenId(part) ~= record.id then return false end
    -- Roblox clamps part dimensions above zero; the animator requests zero at
    -- its final frame. For transparent-bodied tokens, retain visible decals.
    if part.Size.Magnitude <= 0.01 then return false end
    if part.Transparency < 1 then return true end
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Decal") and child.Texture ~= "" and child.Transparency < 1 then
            return true
        end
    end
    return false
end
local function liveToken(record)
    return tokenVisualPresent(record) and not record.retired and visibleDecal(record.part)
end
local tokenScanLabel = infoRow(farmRight, "Detected: --", 9)
infoRow(farmRight, "Excluded: 0 | F8: Debug", 10).Name = "BTH_FilterCount"
local tokenFolders = {}
local nextFolderScan = 0
local fallbackCandidates = {}
local bubbleFolders = {}
local function registerTokenObject(object)
    local name = object.Name:lower()
    if object:IsA("Folder") or object:IsA("Model") then
        if name == "particles" or name == "bubbles" then bubbleFolders[object] = true end
        if name == "collectibles" or name == "tokens" or name == "collectibletokens" or name == "dupedtokens" then
            tokenFolders[object] = true
        end
    elseif object:IsA("BasePart") and (object:GetAttribute("CollectibleID") ~= nil or name:match("^collectible_")) then
        fallbackCandidates[object] = true
    end
end
local function discoverTokenFolders()
    table.clear(tokenFolders)
    table.clear(fallbackCandidates)
    table.clear(bubbleFolders)
    for _, object in ipairs(workspace:GetDescendants()) do registerTokenObject(object) end
end
connect(workspace.DescendantAdded, registerTokenObject)
connect(workspace.DescendantRemoving, function(object)
    tokenFolders[object] = nil
    bubbleFolders[object] = nil
    fallbackCandidates[object] = nil
end)
local function ensureBox(record)
    if record.box then return end
    local proxy = Instance.new("Part")
    proxy.Name = "BTH_ESP_Visual_Only"
    proxy.Anchored = true
    proxy.CanCollide = false
    proxy.CanTouch = false
    proxy.CanQuery = false
    proxy.Transparency = 1
    proxy.CastShadow = false
    proxy.Size = record.part.Size + Vector3.new(0.15, 0.15, 0.15)
    proxy.CFrame = record.part.CFrame
    proxy.Parent = espFolder
    local box = Instance.new("SelectionBox")
    box.Name = "BTH_ESP_Box"
    box.Adornee = proxy
    box.Color3 = Color3.fromRGB(255, 0, 255)
    box.SurfaceTransparency = 1
    box.LineThickness = 0.08
    box.Parent = proxy
    record.proxy, record.box = proxy, box
end
-- The native Bubble effect clones a Part named Bubble into Workspace.Particles.
-- Treat pooled visuals as transient records; never invoke a pop remote.
local function bubblePresent(record)
    local part = record.part
    return bubbleRecords[part] == record and part.Parent == record.parent
        and part:IsDescendantOf(workspace) and part.Transparency < 0.98
        and part.Size.Magnitude > 0.05
end
local function refreshBubbles(zone)
    local seen = {}
    local count = 0
    for folder in pairs(bubbleFolders) do
        if folder:IsDescendantOf(workspace) then
            for _, part in ipairs(folder:GetDescendants()) do
                local name = part.Name:lower()
                if not seen[part] and part:IsA("BasePart") and part.Anchored
                    and not part.CanCollide and part.Transparency < 0.98
                    and (name == "bubble" or name == "goldbubble" or name == "gold bubble") then
                    seen[part] = true
                    local record = bubbleRecords[part]
                    if not record or record.parent ~= part.Parent
                        or (record.origin - part.Position).Magnitude > 0.5 then
                        record = {part=part, parent=part.Parent, origin=part.Position,
                            name="Bubble", kind="bubble", retryAt=0}
                        bubbleRecords[part] = record
                    end
                    if zone and inField(zone, record.origin) then count = count + 1 end
                end
            end
        end
    end
    for part, record in pairs(bubbleRecords) do
        if not seen[part] or not bubblePresent(record) then bubbleRecords[part] = nil end
    end
    return count
end
-- Explicit exclusions shared by movement targeting and ESP.
-- Honey Gift, Honey Gift+ and Honey Gift++ produce Honey item tokens.
local isExcludedToken = (function()
    local function normalized(value)
        return tostring(value or ""):lower():gsub("[^%w]", "")
    end
    local function textureKey(value)
        local text = tostring(value or ""):lower():gsub("%s", "")
        if text == "" then return nil end
        return text:match("[?&]id=(%d+)") or text:match("rbxassetid://(%d+)")
            or text:match("^%d+$") or text
    end
    local honeyIcons = {["1472135114"]=true}
    local hasteIcons = {["2594635926"]=true}
    local sharedHaste = {
        {icon="65867881", color=Color3.fromRGB(240,240,240)},
        {icon="65867881", color=Color3.fromRGB(237,219,76)},
    }
    local redBoostIcons = {["1442859163"]=true}
    local bombIcons = {["1442725244"]=true,["1442764904"]=true}
    local redBombColor = Color3.fromRGB(248,73,40)
    local linkIcons = {}
    local function addIcon(set, value)
        local key = textureKey(value)
        if key then set[key] = true end
    end
    local function addHaste(value, color)
        local key = textureKey(value)
        if not key then return end
        if color then
            sharedHaste[#sharedHaste+1] = {icon=key, color=color}
        else
            hasteIcons[key] = true
        end
    end
    -- Resolve the current replicated definitions, rather than assuming the old
    -- export's icon IDs are still in use. No server requests or hooks are used.
    task.spawn(function()
        local rs = game:GetService("ReplicatedStorage")
        local data = rs:FindFirstChild("Game")
        local progression = data and data:FindFirstChild("Progression")
        local buffs = progression and progression:FindFirstChild("Buffs")
        if buffs then
            local redIcon = buffs:FindFirstChild("Red Boost Icon", true)
            if redIcon and redIcon:IsA("Decal") then addIcon(redBoostIcons, redIcon.Texture) end
            for _, name in ipairs({"Haste", "Haste+"}) do
                local icon = buffs:FindFirstChild(name .. " Icon", true)
                if icon and icon:IsA("Decal") then addHaste(icon.Texture, icon.Color3) end
            end
            if buffs:IsA("ModuleScript") then
                pcall(function()
                    local defs = require(buffs)
                    for _, name in ipairs({"Haste", "Haste+"}) do
                        local def = defs.Get(name)
                        if def then addHaste(def.Icon, def.Color) end
                    end
                end)
            end
        end
        local economy = data and data:FindFirstChild("ItemsAndEconomy")
        local packages = economy and economy:FindFirstChild("ItemPackages")
        local honey = packages and packages:FindFirstChild("Honey")
        local icon = honey and honey:FindFirstChild("HoneyIcon", true)
        if icon and icon:IsA("Decal") then addIcon(honeyIcons, icon.Texture) end
        local collectibles = economy and economy:FindFirstChild("Collectibles")
        local bomb = collectibles and collectibles:FindFirstChild("PollenBomb", true)
        if bomb then
            for _, name in ipairs({"Icon", "IconPlus"}) do
                local decal = bomb:FindFirstChild(name)
                if decal and decal:IsA("Decal") then addIcon(bombIcons, decal.Texture) end
            end
        end
        local link = collectibles and collectibles:FindFirstChild("Token Link")
        local linkIcon = link and link:FindFirstChild("Icon")
        if linkIcon and linkIcon:IsA("Decal") then addIcon(linkIcons, linkIcon.Texture) end
    end)
    local generic = {buff=true,buffs=true,item=true,ability=true,token=true,collectible=true,unknown=true}
    local identityKeys = {debugname=true,debugtype=true,debugitemtype=true,debugitemcategory=true,
        abilityname=true,ability=true,buff=true,buffname=true,tokentype=true,tokenname=true,
        collectibletype=true,collectiblename=true,itemtype=true,itemcategory=true,category=true,type=true}
    local sourceKeys = {debugsource=true,source=true,visiblesource=true,abilitysource=true}
    local function classify(value)
        local n = normalized(value)
        if n == "" or generic[n] or n:match("^collectible%d+$") or n:match("^token%d+$") or n:match("^%d+$") then return nil end
        if n == "tokenlink" or n == "tokenlinktoken" or n == "tokenlinkability" then return "Link" end
        -- Accept the exact ability names, including UI prefixes/suffixes and + variants.
        for _, prefix in ipairs({"beeability", "collectible", "ability", "buff", "token"}) do
            if n:sub(1,#prefix) == prefix then n=n:sub(#prefix+1); break end
        end
        n = n:gsub("token$", ""):gsub("buff$", ""):gsub("ability$", ""):gsub("plus$", "")
        if n == "honey" or n == "honeygift" then return "Honey" end
        if n == "haste" then return "Haste" end
        if n == "redboost" then return "RedBoost" end
        if n == "redbomb" then return "RedBomb" end
        if n == "tokenlink" then return "Link" end
        return "Other"
    end
    local function sameColor(a,b)
        return a and b and math.abs(a.R-b.R)<0.04 and math.abs(a.G-b.G)<0.04 and math.abs(a.B-b.B)<0.04
    end
    return function(record)
        local part = record.part
        local isOther, isLink, isHoney, isHaste = false,false,false,false
        local isRedBoost, isRedBomb = false,false
        local function read(value, isSource)
            local kind = classify(value)
            if kind == "Honey" then isHoney=true
            elseif kind == "Haste" then isHaste=true
            elseif kind == "RedBoost" then isRedBoost=true
            elseif kind == "RedBomb" then isRedBomb=true
            elseif kind == "Link" then isLink=true
            elseif kind == "Other" and not isSource then isOther=true end
        end
        read(record.name, part:GetAttribute("DebugName") == nil and record.name == part.Name)
        read(part.Name, true)
        for key, value in pairs(part:GetAttributes()) do
            local n = normalized(key)
            if identityKeys[n] then read(value, false)
            elseif sourceKeys[n] then read(value, true) end
        end
        local icons = {}
        for _, child in ipairs(part:GetDescendants()) do
            if child:IsA("Decal") or child:IsA("Texture") then
                local key = textureKey(child.Texture)
                if key then icons[key]=true end
            elseif child:IsA("StringValue") then
                local n = normalized(child.Name)
                if identityKeys[n] or n == "name" then read(child.Value,false)
                elseif sourceKeys[n] then read(child.Value,true) end
            end
        end
        -- Explicit link identity wins; link visuals remain independently prioritized.
        for icon in pairs(icons) do if linkIcons[icon] then isLink=true end end
        record.isLink = isLink
        if isLink then return false, "Token Link" end
        if isHoney then return true, "Honey metadata" end
        if isHaste then return true, "Haste metadata" end
        if isRedBoost then return true, "Red Boost metadata" end
        if isRedBomb then return true, "Red Bomb metadata" end
        for icon in pairs(icons) do
            if honeyIcons[icon] then return true, "Honey icon" end
            if redBoostIcons[icon] then return true, "Red Boost icon" end
            if bombIcons[icon] and sameColor(part.Color, redBombColor) then
                return true, "Red Bomb icon/color"
            end
            if hasteIcons[icon] and not isOther then return true, "Haste icon" end
        end
        -- A shared icon alone is insufficient: e.g. Focus and Rage may use it too.
        if not isOther then
            for _, sig in ipairs(sharedHaste) do
                if icons[sig.icon] and sameColor(part.Color, sig.color) then
                    return true, "Haste icon/color"
                end
            end
        end
        return false, "Eligible"
    end
end)()
local function ignoredToken(record, now)
    return record.excluded == true or now < (record.retryAt or 0)
end
local function refreshTokens()
    local now = os.clock()
    if now >= nextFolderScan then
        discoverTokenFolders()
        nextFolderScan = now + 15
    end
    local seen = {}
    local function consider(part, trustedFolder)
        if seen[part] or not isToken(part, trustedFolder) then return end
        seen[part] = true
        local id = tokenId(part)
        local record = tokenRecords[part]
        if record and (record.id ~= id or record.parent ~= part.Parent) then
            removeRecord(part)
            record = nil
        end
        if not record then
            record = {part=part, parent=part.Parent, id=id, origin=part.Position,
                name=tostring(part:GetAttribute("DebugName") or part.Name), retryAt=0}
            tokenRecords[part] = record
        end
        record.name = tostring(part:GetAttribute("DebugName") or part.Name)
        record.excluded, record.exclusionReason = isExcludedToken(record)
        if part.Position.Y - record.origin.Y > 0.65 then record.retired = true end
        if espEnabled and not ignoredToken(record, now) and tokenVisualPresent(record) then
            ensureBox(record)
        else
            removeBox(record)
        end
    end
    for folder in pairs(tokenFolders) do
        if folder:IsDescendantOf(workspace) then
            for _, part in ipairs(folder:GetDescendants()) do consider(part, true) end
        end
    end
    for part in pairs(fallbackCandidates) do consider(part, false) end
    local total, fieldCount, excludedCount = 0, 0, 0
    local zone = selectedField and getField(selectedField)
    for part, record in pairs(tokenRecords) do
        if not tokenVisualPresent(record) then
            removeRecord(part)
        elseif liveToken(record) and record.excluded then
            excludedCount = excludedCount + 1
        elseif liveToken(record) and not ignoredToken(record, now) then
            total = total + 1
            if zone and inField(zone, record.origin) then fieldCount = fieldCount + 1 end
        end
    end
    local bubbles = refreshBubbles(zone)
    tokenScanLabel.Text = string.format("Tokens: %d | Field: %d | Bubbles: %d", total, fieldCount, bubbles)
    local label = farmRight:FindFirstChild("BTH_FilterCount", true)
    if label then label.Text = string.format("Excluded: %d | F8: Debug", excludedCount) end
end
-- Optional snapshot only: F8 prints a compact report without changing game state.
connect(UIS.InputBegan, function(input, processed)
    if processed or input.KeyCode ~= Enum.KeyCode.F8 then return end
    pcall(refreshTokens)
    local seen, count = {}, 0
    print("[BTH] Token filter snapshot (visible tokens)")
    for _, record in pairs(tokenRecords) do
        if tokenVisualPresent(record) then
            local part = record.part
            local fields, images = {}, {}
            for key,value in pairs(part:GetAttributes()) do
                local n = key:lower()
                if not n:find("id",1,true) and (type(value)=="string" or type(value)=="boolean") then
                    fields[#fields+1] = key .. "=" .. tostring(value):sub(1,100)
                end
            end
            for _, child in ipairs(part:GetDescendants()) do
                if child:IsA("Decal") or child:IsA("Texture") then images[#images+1] = child.Texture end
            end
            table.sort(fields); table.sort(images)
            local color = part.Color
            local signature = string.format("%s | %s | RGB %d,%d,%d | %s | %s", tostring(record.name):sub(1,100),
                tostring(record.exclusionReason), math.floor(color.R*255+0.5), math.floor(color.G*255+0.5),
                math.floor(color.B*255+0.5), table.concat(fields, ";"), table.concat(images, ";"))
            if not seen[signature] and count < 40 then
                seen[signature] = true; count = count + 1; print("[BTH] " .. signature)
            end
        end
    end
    print("[BTH] Snapshot finished: " .. count .. " unique signatures")
end)
local setESP, requestESP = makeToggle(farmLeft, "Token ESP", 6, function(value)
    espEnabled = value
    if not value then
        for _, record in pairs(tokenRecords) do removeBox(record) end
    end
end)
setESP(true)
-- Optional consumable use: independent from Enable All to avoid accidental spending.
do
    local enabled = false
    local nextUse = 0
    local interval = 4
    -- Field-only use: pause during farm travel/conversion, or outside any field in manual mode.
    local function gumdropsAllowed()
        local root = liveRoot()
        if not root then return false end
        if State.farm then
            if State.phase ~= "Farming" then return false end
            local zone = selectedField and getField(selectedField)
            return inField(zone, root.Position)
        end
        local folder = fieldFolder()
        if not folder then return false end
        for _, zone in ipairs(folder:GetChildren()) do
            if zone:IsA("BasePart") and inField(zone, root.Position) then return true end
        end
        return false
    end
    local payload = buffer.fromstring("BSRP\001\003\000\004\b\000\000\000Gumdrops\004\b\000\000\000Gumdrops\001")
    local _, requestGumdrops
    _, requestGumdrops = makeToggle(farmLeft, "Auto Gumdrops", 7, function(value)
        enabled = value
        if value then nextUse = os.clock() end
    end)
    connect(RunService.Heartbeat, function()
        if not enabled or not gui.Parent then return end
        local now = os.clock()
        if now < nextUse then return end
        if not gumdropsAllowed() then
            -- Recheck soon on return to the field, without accumulating missed uses.
            nextUse = now + 0.25
            return
        end
        -- Schedule from the actual attempt, with no catch-up bursts after lag.
        nextUse = now + interval
        local events = remote.Parent
        local activeCommand = events and events:FindFirstChild("PlayerActivesCommand")
        if not activeCommand then
            requestGumdrops(false)
            warn("[BTH] Auto Gumdrops: PlayerActivesCommand unavailable")
            setStatus("Auto Gumdrops error: command unavailable")
            return
        end
        local ok, err = pcall(function()
            activeCommand:FireServer(payload)
        end)
        if not ok then
            requestGumdrops(false)
            warn("[BTH] Auto Gumdrops:", err)
            setStatus("Auto Gumdrops send error")
        end
    end)
end
-- One lightweight scan shared by targeting and ESP; no separate full scans per pickup.
task.spawn(function()
    while gui.Parent do
        if espEnabled or State.farm then
            local ok, err = pcall(refreshTokens)
            if not ok then
                tokenScanLabel.Text = "Detection error: " .. tostring(err):sub(1, 55)
                warn("[BTH] Token refresh:", err)
            end
        end
        task.wait(0.15)
    end
end)
connect(RunService.RenderStepped, function()
    for part, record in pairs(tokenRecords) do
        if not tokenVisualPresent(record) then
            removeRecord(part)
        else
            if part.Position.Y - record.origin.Y > 0.65 then record.retired = true end
            if record.proxy then
                record.proxy.CFrame = part.CFrame
                record.proxy.Size = part.Size + Vector3.new(0.15, 0.15, 0.15)
            end
        end
    end
end)
local function horizontalDistance(a, b)
    local d = a - b
    return Vector3.new(d.X, 0, d.Z).Magnitude
end
local function eligibleToken(record, zone, root)
    return liveToken(record) and not ignoredToken(record, os.clock()) and inField(zone, record.origin)
        and math.abs(record.origin.Y - root.Position.Y) <= 8
end
local function eligibleTarget(record, zone, root)
    if record.kind == "bubble" then
        return bubblePresent(record) and inField(zone, record.origin)
            and math.abs(record.origin.Y - root.Position.Y) <= 18
    end
    return eligibleToken(record, zone, root)
end
local function tokenPriority(record)
    if record.kind == "bubble" then return 1 end
    if record.isLink or record.name:lower():gsub("[^%w]", "") == "tokenlink" then return 2 end
    return 1
end
-- FlowerRegistry generates FP<zoneID>-<x>-<z> parts at 4-stud intervals.
-- A full flower is 2.5 studs tall; depletion scales its height down to 0.05.
-- Inspect replicated geometry only, never change flower parts or server state.
local function clearIdlePatch()
    idlePatch.target = nil
    idlePatch.checkAt = 0
    idlePatch.deadline = 0
    idlePatch.fallback = nil
    idlePatch.moveAt = 0
    idlePatch.settledAt = nil
    idlePatch.facing = nil
    idlePatch.pattern = nil
end
local function refreshIdleFlowers(zone, now)
    if idlePatch.zone == zone and now < idlePatch.scanAt then return end
    if idlePatch.zone ~= zone then clearIdlePatch() end
    idlePatch.zone = zone
    idlePatch.scanAt = now + (#idlePatch.flowers > 0 and 6 or 2)
    table.clear(idlePatch.flowers)
    table.clear(idlePatch.grid)
    local world = workspace:FindFirstChild("World")
    local fields = world and world:FindFirstChild("Fields")
    local folder = (fields and fields:FindFirstChild("Flowers", true)) or workspace:FindFirstChild("Flowers") or workspace:FindFirstChild("Flowers", true)
    local idObject = zone:FindFirstChild("ID", true)
    local zoneID = idObject and idObject:IsA("ValueBase") and tonumber(idObject.Value)
        or tonumber(zone:GetAttribute("ID"))
    local circle = zone:FindFirstChild("Circle", true)
    local circular = (circle and circle:IsA("BoolValue") and circle.Value)
        or zone:GetAttribute("Circle") == true
    local half = zone.Size * 0.5
    local function addFlower(part)
        if not part:IsA("BasePart") then return end
        local id = part.Name:match("^[Ff][Pp](%d+)%-[%d]+%-[%d]+$")
        local top = part:FindFirstChild("TopTexture")
        local flowerLike = top and (top:IsA("Decal") or top:IsA("Texture"))
            or (part:GetAttribute("Tier") ~= nil and part:GetAttribute("NaturalTier") ~= nil)
        if id then
            if zoneID and tonumber(id) ~= zoneID then return end
        elseif not (flowerLike and math.abs(part.Size.X - 4) < 0.25
            and math.abs(part.Size.Z - 4) < 0.25) then return end
        local localPos = zone.CFrame:PointToObjectSpace(part.Position)
        if math.abs(localPos.X) > half.X or math.abs(localPos.Z) > half.Z
            or (circular and Vector2.new(localPos.X, localPos.Z).Magnitude > math.min(half.X, half.Z))
            or math.abs(localPos.Y + half.Y - part.Size.Y/2) > 4 then return end
        -- Derive a grid from position rather than requiring identical live names.
        local x = math.floor((localPos.X + half.X)/4 + 0.001)
        local z = math.floor((localPos.Z + half.Z)/4 + 0.001)
        local key = x .. ":" .. z
        if idlePatch.grid[key] then return end
        local entry = {part=part, x=x, z=z}
        idlePatch.flowers[#idlePatch.flowers+1] = entry
        idlePatch.grid[key] = entry
    end
    if folder then
        for _, part in ipairs(folder:GetDescendants()) do addFlower(part) end
    end
    if #idlePatch.flowers == 0 then
        -- Spatial fallback covers renamed/reparented flower containers.
        local ok, parts = pcall(function()
            local cf = zone.CFrame * CFrame.new(0, -half.Y + 1.25, 0)
            return workspace:GetPartBoundsInBox(cf, Vector3.new(zone.Size.X, 8, zone.Size.Z))
        end)
        if ok then for _, part in ipairs(parts) do addFlower(part) end end
    end
    if #idlePatch.flowers == 0 then
        if (idlePatch.fullScanAt or 0) <= now then
            idlePatch.fullScanAt = now + 10
            -- Cache this expensive fallback between scans; retain live references
            -- so the current flower heights continue to update independently.
            idlePatch.fullScanParts = {}
            for _, part in ipairs(workspace:GetDescendants()) do
                if part:IsA("BasePart") and (part.Name:match("^[Ff][Pp]%d+%-%d+%-%d+$")
                    or part:FindFirstChild("TopTexture")) then
                    idlePatch.fullScanParts[#idlePatch.fullScanParts+1] = part
                end
            end
        end
        for _,part in ipairs(idlePatch.fullScanParts or {}) do
            if part.Parent then addFlower(part) end
        end
    end
end
local function flowerFill(entry)
    if not entry or not entry.part.Parent then return 0 end
    -- The server keeps exact pollen separately; replicated height is a visual estimate.
    return entry.part.Size.Y <= 0.06 and 0 or math.clamp(entry.part.Size.Y / 2.5, 0, 1)
end
local function fallbackIdle(zone, root, now)
    if idlePatch.fallback then
        if horizontalDistance(root.Position, idlePatch.fallback) > 1.5 and now < idlePatch.deadline then
            tokenGoal = idlePatch.fallback
            return
        end
        idlePatch.fallback = nil
        idlePatch.moveAt = now + 5
    end
    tokenGoal = nil
    if now < idlePatch.moveAt then return end
    local half = zone.Size * 0.5
    local circle = zone:FindFirstChild("Circle", true)
    local circular = (circle and circle:IsA("BoolValue") and circle.Value) or zone:GetAttribute("Circle") == true
    local xMax, zMax = math.max(0, half.X-4), math.max(0, half.Z-4)
    local best, bestDistance = nil, 0
    for _ = 1, 12 do
        local x, z = (math.random()*2-1)*xMax, (math.random()*2-1)*zMax
        if not circular or Vector2.new(x,z).Magnitude <= math.max(0, math.min(half.X,half.Z)-4) then
            local position = zone.CFrame:PointToWorldSpace(Vector3.new(x,0,z))
            local distance = horizontalDistance(root.Position, position)
            if distance > bestDistance then best, bestDistance = position, distance end
        end
    end
    if best and bestDistance > 3 then
        idlePatch.fallback = best
        idlePatch.deadline = now + 12
        tokenGoal = best
    else
        idlePatch.moveAt = now + 2
    end
end
local idleStep
do
    -- Base stamp offsets from FlowerRegistry.GetFlowersInShape (four-stud tiles).
    local masks = {
        ["Bow Rake"] = {{-2,1}, {-1,1}, {0,1}, {1,1}, {2,1}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {-2,3}, {-1,3}, {0,3}, {1,3}, {2,3}, {-2,4}, {-1,4}, {0,4}, {1,4}, {2,4}},
        ["Bubble Wand"] = {{-1,3}, {0,3}, {1,3}, {-2,2}, {2,2}, {-3,1}, {3,1}, {-3,0}, {3,0}, {-3,-1}, {3,-1}, {-2,-2}, {2,-2}, {-1,-3}, {0,-3}, {1,-3}},
        ["Clippers"] = {{0,1}},
        ["Dark Scythe"] = {{-1,4}, {0,4}, {1,4}, {2,4}, {3,4}, {-3,3}, {-2,3}, {-1,3}, {0,3}, {1,3}, {2,3}, {3,3}, {4,3}, {-5,2}, {-4,2}, {-3,2}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {3,2}, {4,2}, {-5,1}, {-4,1}, {-3,1}, {-2,1}, {-1,1}, {0,1}, {1,1}, {-5,0}, {-4,0}, {-3,0}, {2,0}, {3,0}},
        ["Electro-Magnet"] = {{-1,1}, {0,1}, {1,1}, {-1,0}, {0,0}, {1,0}, {-1,-1}, {0,-1}, {1,-1}},
        ["Golden Rake"] = {{-3,1}, {-1,1}, {1,1}, {3,1}, {-3,2}, {-1,2}, {1,2}, {3,2}, {-3,3}, {-1,3}, {1,3}, {3,3}, {-3,4}, {-1,4}, {1,4}, {3,4}},
        ["Gummyballer"] = {{0,3}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {-2,1}, {-1,1}, {0,1}, {1,1}, {2,1}, {-3,0}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {3,0}, {-2,-1}, {-1,-1}, {0,-1}, {1,-1}, {2,-1}, {-2,-2}, {-1,-2}, {0,-2}, {1,-2}, {2,-2}, {0,-3}},
        ["Honey Dipper"] = {{0,4}, {-2,3}, {-1,3}, {0,3}, {1,3}, {2,3}, {-3,2}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {3,2}, {-3,1}, {-2,1}, {-1,1}, {0,1}, {1,1}, {2,1}, {3,1}, {-4,0}, {-3,0}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {3,0}, {4,0}, {-3,-1}, {-2,-1}, {-1,-1}, {0,-1}, {1,-1}, {2,-1}, {3,-1}, {-3,-2}, {-2,-2}, {-1,-2}, {0,-2}, {1,-2}, {2,-2}, {3,-2}, {-2,-3}, {-1,-3}, {0,-3}, {1,-3}, {2,-3}, {0,-4}},
        ["Magnet"] = {{-1,1}, {0,1}, {1,1}, {-1,0}, {0,0}, {1,0}, {-1,-1}, {0,-1}, {1,-1}},
        ["Petal Wand"] = {{0,4}, {-1,3}, {0,3}, {1,3}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {-4,1}, {-3,1}, {0,1}, {3,1}, {4,1}, {-4,0}, {-3,0}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {3,0}, {4,0}, {-4,-1}, {-3,-1}, {0,-1}, {3,-1}, {4,-1}, {-2,-2}, {-1,-2}, {0,-2}, {1,-2}, {2,-2}, {-1,-3}, {0,-3}, {1,-3}, {0,-4}},
        ["Porcelain Dipper"] = {{0,4}, {-2,3}, {-1,3}, {0,3}, {1,3}, {2,3}, {-3,2}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {3,2}, {-3,1}, {-2,1}, {-1,1}, {0,1}, {1,1}, {2,1}, {3,1}, {-4,0}, {-3,0}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {3,0}, {4,0}, {-3,-1}, {-2,-1}, {-1,-1}, {0,-1}, {1,-1}, {2,-1}, {3,-1}, {-3,-2}, {-2,-2}, {-1,-2}, {0,-2}, {1,-2}, {2,-2}, {3,-2}, {-2,-3}, {-1,-3}, {0,-3}, {1,-3}, {2,-3}, {0,-4}},
        ["Pulsar"] = {{0,3}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {-2,1}, {-1,1}, {0,1}, {1,1}, {2,1}, {-3,0}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {3,0}, {-2,-1}, {-1,-1}, {0,-1}, {1,-1}, {2,-1}, {-2,-2}, {-1,-2}, {0,-2}, {1,-2}, {2,-2}, {0,-3}},
        ["Rake"] = {{0,1}, {0,2}, {0,3}},
        ["Scissors"] = {{0,1}},
        ["Scooper"] = {{0,1}, {0,2}},
        ["Scythe"] = {{0,1}, {0,2}, {0,3}, {0,4}, {0,5}, {0,6}, {0,7}},
        ["Spark Staff"] = {{0,5}, {-3,4}, {-2,4}, {-1,4}, {0,4}, {1,4}, {2,4}, {3,4}, {-4,3}, {-3,3}, {-2,3}, {-1,3}, {0,3}, {1,3}, {2,3}, {3,3}, {4,3}, {-4,2}, {-3,2}, {-2,2}, {-1,2}, {0,2}, {1,2}, {2,2}, {3,2}, {4,2}, {-4,1}, {-3,1}, {-2,1}, {-1,1}, {0,1}, {1,1}, {2,1}, {3,1}, {4,1}, {-5,0}, {-4,0}, {-3,0}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {3,0}, {4,0}, {5,0}, {-4,-1}, {-3,-1}, {-2,-1}, {-1,-1}, {0,-1}, {1,-1}, {2,-1}, {3,-1}, {4,-1}, {-4,-2}, {-3,-2}, {-2,-2}, {-1,-2}, {0,-2}, {1,-2}, {2,-2}, {3,-2}, {4,-2}, {-4,-3}, {-3,-3}, {-2,-3}, {-1,-3}, {0,-3}, {1,-3}, {2,-3}, {3,-3}, {4,-3}, {-3,-4}, {-2,-4}, {-1,-4}, {0,-4}, {1,-4}, {2,-4}, {3,-4}, {0,-5}},
        ["Sticker-Seeker"] = {{0,2}, {-1,1}, {0,1}, {1,1}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {-1,-1}, {0,-1}, {1,-1}, {0,-2}},
        ["Super-Scooper"] = {{0,1}, {0,2}, {0,3}, {0,4}, {0,5}},
        ["Tide Popper"] = {{0,4}, {0,3}, {0,2}, {-1,1}, {0,1}, {1,1}, {-1,0}, {0,0}, {1,0}, {-1,-1}, {0,-1}, {1,-1}, {-1,-2}, {0,-2}, {1,-2}, {-3,-3}, {-2,-3}, {-1,-3}, {0,-3}, {1,-3}, {2,-3}, {3,-3}},
        ["Vacuum"] = {{0,2}, {-1,1}, {0,1}, {1,1}, {-2,0}, {-1,0}, {0,0}, {1,0}, {2,0}, {-1,-1}, {0,-1}, {1,-1}, {0,-2}},
    }
    local defaultStamps = {
        ["Spark Staff"]="Spark Staff", ["Honey Hammer"]="Honey Hammer 1",
        ["Elite Scythe"]="Line8", ["Momentum Magnet"]="Square3",
        ClassicSword="Line6", ClassicFirebrand="Line7", ClassicDarkheart="Line7"
    }
    local defaultProjection = {["Sticker-Seeker"]=10, Gummyballer=8, ["Dark Scythe"]=8}
    local directions = {Vector3.new(0,0,-1), Vector3.new(1,0,0), Vector3.new(0,0,1), Vector3.new(-1,0,0)}
    local GOOD_FILL = 0.55 -- movement preference only; never gates collection
    local KEEP_FILL = 0.35
    local approximateMask = {{-1,-1},{0,-1},{1,-1},{-1,0},{0,0},{1,0},{-1,1},{0,1},{1,1}}
    local statModule, collectorModule, loading, nextLoad = nil,nil,false,0
    local rs = game:GetService("ReplicatedStorage")
    local function loadModules(now)
        if loading or now < nextLoad or (statModule and collectorModule) then return end
        loading = true; nextLoad = now + 3
        task.spawn(function()
            local cache = rs:FindFirstChild("ClientStatCache", true)
            local defs = rs:FindFirstChild("Collectors", true)
            if not statModule and cache and cache:IsA("ModuleScript") then
                local ok, result = pcall(require, cache)
                if ok then statModule = result end
            end
            if not collectorModule and defs and defs:IsA("ModuleScript") then
                local ok, result = pcall(require, defs)
                if ok then collectorModule = result end
            end
            loading = false
        end)
    end
    local function collectorInfo(root, now)
        loadModules(now)
        local stats
        if statModule and type(statModule.Peek)=="function" then
            local ok, result = pcall(function() return statModule:Peek() end)
            if ok then stats = result end
        end
        local tool = root.Parent:FindFirstChildOfClass("Tool")
        local name = stats and stats.EquippedCollector or (tool and tool.Name)
        if type(name) ~= "string" or name == "None" then return end
        local def
        if collectorModule and type(collectorModule.Get)=="function" then
            local ok, result = pcall(collectorModule.Get, name)
            if ok then def = result end
        end
        local stamp = name == "Spark Staff" and "Spark Staff" or (def and def.Stamp) or defaultStamps[name] or name
        local projection = tonumber(def and def.LookDirProjection) or defaultProjection[name] or 0
        local research = stats and type(stats.Melittology)=="table" and stats.Melittology.PurchasedNodes or {}
        if type(research)~="table" then research={} end
        local radius = (research.WideSweep and 2 or 1)*(research.CollectorOverdrive and 3 or 1)
        return name, stamp, projection, radius, research.PowerStroke == true
    end
    local function getMask(stamp)
        if masks[stamp] then return masks[stamp] end
        if stamp == "Point" then return {{0,0}} end
        local kind, raw = stamp:match("^(%a+)%s*(%d+)$")
        local n = tonumber(raw)
        if not n or n<1 or n>30 then return end
        local mask = {}
        if kind == "PointOffset" then return {{0,n}} end
        if kind == "Line" then
            for z=1,n do mask[#mask+1]={0,z} end
        elseif kind == "Square" then
            local start = -math.floor((n-1)/2)
            for x=start,start+n-1 do for z=start,start+n-1 do mask[#mask+1]={x,z} end end
        elseif kind == "Circle" or kind == "Ring" or kind == "HoneyHammer" then
            for x=-n,n do for z=-n,n do
                local d=x*x+z*z
                if d<=n*n and (kind~="Ring" or d>(n-1)^2) then mask[#mask+1]={x,z} end
            end end
        else return end
        return mask
    end
    masks["Honey Hammer 1"] = getMask("Circle3")
    masks["Honey Hammer 2"] = getMask("Circle4")
    local patternCache = {}
    local function roundedOptions(v)
        local low = math.floor(v)
        if math.abs(v-low-0.5)<0.02 then return {low,low+1} end
        return {math.floor(v+0.5)}
    end
    local function makePattern(zone, stamp, projection, radius, powerStroke)
        local key = stamp .. ":" .. projection .. ":" .. radius .. ":" .. tostring(powerStroke)
        if patternCache.zone ~= zone or patternCache.key ~= key then
            patternCache = {zone=zone,key=key}
            local mask = getMask(stamp)
            if not mask or #mask == 0 then mask=approximateMask end
            local expanded = mask
            -- The game can widen the stamp through research and power strokes.
            -- Use a bounded approximate footprint for enlarged swings.
            -- Patch selection is heuristic; it no longer controls whether we dig.
            local kind,n = stamp:match("^(%a+)%s*(%d+)$")
            if powerStroke and kind and n then
                expanded = getMask(kind .. tostring(math.min(30,tonumber(n)*3))) or expanded
            end
            if radius>1 then
                local maxDist=0
                for _,o in ipairs(expanded) do maxDist=math.max(maxDist,math.sqrt(o[1]^2+o[2]^2)) end
                local r=math.min(7,math.ceil((maxDist+0.8)*radius))
                expanded={}
                for x=-r,r do for z=-r,r do
                    if x*x+z*z<=r*r then expanded[#expanded+1]={x,z} end
                end end
            end
            local patterns={}
            for i,dir in ipairs(directions) do
                local right=Vector3.new(-dir.Z,0,dir.X)
                local projected=zone.CFrame:VectorToObjectSpace(dir*projection)/4
                local pxs,pzs=roundedOptions(projected.X),roundedOptions(projected.Z)
                local offsets,seen={},{}
                for _,o in ipairs(expanded) do
                    local v=zone.CFrame:VectorToObjectSpace(right*o[1]+dir*o[2])
                    for _,px in ipairs(pxs) do for _,pz in ipairs(pzs) do
                        for _,dx in ipairs(roundedOptions(v.X)) do for _,dz in ipairs(roundedOptions(v.Z)) do
                            local x,z=px+dx,pz+dz
                            local k=x .. ":" .. z
                            if not seen[k] then seen[k]=true; offsets[#offsets+1]={x,z} end
                        end end
                    end end
                end
                if #offsets>180 then
                    local sample={}
                    for index=1,180 do
                        sample[index]=offsets[math.floor((index-1)*(#offsets-1)/179)+1]
                    end
                    offsets=sample
                end
                patterns[i]=offsets
            end
            patternCache.patterns=patterns
        end
        return patternCache.patterns,key
    end
    local function directionIndex(root)
        local look=root.CFrame.LookVector
        if math.abs(look.X)>=math.abs(look.Z) then return look.X>=0 and 2 or 4 end
        return look.Z>=0 and 3 or 1
    end
    local function nearestFlower(zone,position)
        local localPos=zone.CFrame:PointToObjectSpace(position)
        local half=zone.Size*0.5
        local x=math.floor((localPos.X+half.X)/4+0.001)
        local z=math.floor((localPos.Z+half.Z)/4+0.001)
        local nearest,dist=nil,3.1
        for dx=-1,1 do for dz=-1,1 do
            local entry=idlePatch.grid[(x+dx) .. ":" .. (z+dz)]
            if entry and entry.part.Parent then
                local d=horizontalDistance(position,entry.part.Position)
                if d<dist then nearest,dist=entry,d end
            end
        end end
        return nearest
    end
    local function scorePatch(zone,entry,offsets)
        if not entry or not entry.part.Parent or not offsets or #offsets==0 then return end
        local total,count,healthy=0,0,0
        for _,o in ipairs(offsets) do
            local flower=idlePatch.grid[(entry.x+o[1]) .. ":" .. (entry.z+o[2])]
            if flower and flower.part.Parent then
                local fill=flowerFill(flower)
                total=total+fill; count=count+1
                if fill>=0.10 then healthy=healthy+1 end
            end
        end
        if count==0 then return end
        -- Yield estimate: missing/depleted tiles reduce the score, not eligibility.
        return (0.8*total+0.2*healthy)/#offsets
    end
    -- Flower data is a movement hint, never a prerequisite for collection.
    canDigFarm=function()
        if not State.farm then return false, "Auto Farm off" end
        if State.phase~="Farming" then return false, State.phase end
        if not selectedField then return false, "No selected field" end
        local zone=getField(selectedField)
        if not zone then return false, "Field unavailable" end
        local root=liveRoot()
        if not root then return false, "Character not ready" end
        if not inField(zone,root.Position) then return false, "Outside selected field" end
        local pollen,capacity=readPollen()
        if pollen~=nil and capacity~=nil and pollen>=capacity then return false, "Backpack full" end
        return true
    end
    idleStep=function(zone,root,now)
        refreshIdleFlowers(zone,now)
        if #idlePatch.flowers==0 then
            fallbackIdle(zone,root,now)
            return "Roaming (no flower data)"
        end
        local _,stamp,projection,radius,power=collectorInfo(root,now)
        local patterns,key
        if stamp then patterns,key=makePattern(zone,stamp,projection,radius,power) end
        if not patterns then
            -- Unknown tools still use a small neighborhood as an estimate.
            patterns={approximateMask,approximateMask,approximateMask,approximateMask}
            key="approximate"
        end
        local target=idlePatch.target
        local targetScore=target and scorePatch(zone,target,patterns[idlePatch.facing])
        if target and (idlePatch.pattern~=key or not targetScore or targetScore<=0.05
            or (horizontalDistance(root.Position,target.part.Position)<=1.5 and targetScore<KEEP_FILL)) then
            clearIdlePatch(); target=nil
        end
        if target then
            if horizontalDistance(root.Position,target.part.Position)>1.5 then
                if now<idlePatch.deadline then tokenGoal=target.part.Position; return "Moving to fresh patch" end
                clearIdlePatch()
            else
                tokenGoal=nil
                -- Align to the same cardinal direction used to evaluate this stamp.
                if directionIndex(root)~=idlePatch.facing then
                    root.CFrame=CFrame.lookAt(root.Position,root.Position+directions[idlePatch.facing])
                end
                return "Digging fresh patch"
            end
        end
        if now<idlePatch.checkAt then
            if idlePatch.fallback then
                fallbackIdle(zone,root,now)
                return "Roaming (low flower fill)"
            end
            tokenGoal=nil; return "Checking flowers"
        end
        idlePatch.checkAt=now+0.6
        local best,bestFace,bestScore=nil,nil,-math.huge
        local facing=directionIndex(root)
        local nearest=nearestFlower(zone,root.Position)
        -- Stay at a valid current position, including after a token pickup.
        local currentScore=nearest and scorePatch(zone,nearest,patterns[facing])
        if currentScore and currentScore>=GOOD_FILL then
            best,bestFace=nearest,facing
        else
            -- Bound the work in very large fields/upgraded footprints. The
            -- current patch is already scored; sample the remaining candidates.
            if currentScore then best,bestFace,bestScore=nearest,facing,currentScore end
            local cost=0
            for _,offsets in ipairs(patterns) do cost=cost+#offsets end
            local stride=math.max(1,math.ceil(#idlePatch.flowers*cost/120000))
            local start=math.floor(now/0.6)%stride+1
            for index=start,#idlePatch.flowers,stride do
                local entry=idlePatch.flowers[index]
                if entry.part.Parent and inField(zone,entry.part.Position) then
                    local distance=horizontalDistance(root.Position,entry.part.Position)
                    for i,offsets in ipairs(patterns) do
                        local fill=scorePatch(zone,entry,offsets)
                        if fill then
                            local score=fill-math.min(distance,120)*0.002
                            if score>bestScore then best,bestFace,bestScore=entry,i,score end
                        end
                    end
                end
            end
        end
        if not best or (bestScore~=-math.huge and bestScore<=0.05) then
            -- Keep digging while roaming; never stop entirely in a depleted field.
            fallbackIdle(zone,root,now)
            return "Roaming (low flower fill)"
        end
        -- Don't move for a negligible improvement over the current position.
        if currentScore and currentScore>=0.15 and bestScore~=-math.huge and bestScore<currentScore+0.08 then
            best,bestFace=nearest,facing
        end
        idlePatch.fallback=nil
        idlePatch.target=best; idlePatch.facing=bestFace; idlePatch.pattern=key
        local distance=horizontalDistance(root.Position,best.part.Position)
        local humanoid=root.Parent:FindFirstChildOfClass("Humanoid")
        local speed=humanoid and math.max(humanoid.WalkSpeed,4) or 16
        idlePatch.deadline=now+math.clamp(distance/speed*2+2,3,20)
        if distance>1.5 then tokenGoal=best.part.Position; return "Moving to fresh patch" end
        tokenGoal=nil
        if directionIndex(root)~=bestFace then root.CFrame=CFrame.lookAt(root.Position,root.Position+directions[bestFace]) end
        return "Digging fresh patch"
    end
end
-- Called only from the existing farm controller; native walking/pickup,
-- no touch simulation and no additional server calls.
-- A failed pickup must not keep the farmer orbiting long-lived mob loot.
-- Keep the record for its retry/lifetime state, but hide ignored token ESP.
local function deferFailedPickup(record, now)
    pendingPickups[record] = nil
    record.failures = (record.failures or 0) + 1
    record.retryAt = record.failures >= 2 and math.huge or now + 12
    removeBox(record)
    if tokenTarget and tokenTarget.record == record then resetTokenTarget() end
end
-- Exported native pickup radii are normally 4 studs for tokens and 8 for
-- bubbles. Use smaller arrival radii to leave room for replication latency.
local function pickupArrivalRadius(record)
    return record.kind == "bubble" and 4.0 or 2.0
end
local function bestPickup(zone,root,now)
    local best,bestDistance,bestPriority=nil,math.huge,-1
    local function consider(record)
        if pendingPickups[record] or now < (record.retryAt or 0) or not eligibleTarget(record,zone,root) then return end
        local distance=horizontalDistance(root.Position,record.origin)
        -- Nearby objects are already in natural pickup range; consider them
        -- passed together instead of assigning each its own stopping point.
        if distance <= pickupArrivalRadius(record) then
            pendingPickups[record] = now + 1.4
            return
        end
        local priority=tokenPriority(record)
        if priority>bestPriority or (priority==bestPriority and distance<bestDistance) then
            best,bestDistance,bestPriority=record,distance,priority
        end
    end
    for _,record in pairs(tokenRecords) do consider(record) end
    for _,record in pairs(bubbleRecords) do consider(record) end
    return best,bestDistance,bestPriority
end
local function shouldSwitchPickup(currentPriority,currentDistance,newPriority,newDistance)
    if newPriority>currentPriority then return true end
    return newPriority==currentPriority
        and currentDistance-newDistance>=5 and newDistance<=currentDistance*0.6
end
local function collectStep(zone, root, pickupOnly)
    local now = os.clock()
    -- Do not stop to wait for the server/visual to acknowledge a pickup.
    -- Preserve anti-stuck behavior for genuinely uncollected objects.
    for record, expires in pairs(pendingPickups) do
        local present
        if record.kind == "bubble" then present = bubblePresent(record)
        else present = liveToken(record) and not record.excluded end
        if not present then
            pendingPickups[record] = nil
        elseif now >= expires then
            deferFailedPickup(record, now)
        end
    end
    if tokenTarget then
        local r = tokenTarget.record
        if not eligibleTarget(r, zone, root) then
            resetTokenTarget()
        else
            local distance = horizontalDistance(root.Position, r.origin)
            if distance <= pickupArrivalRadius(r) then
                pendingPickups[r] = now + 1.4
                resetTokenTarget()
            elseif now >= tokenTarget.deadline then
                deferFailedPickup(r, now)
            elseif distance <= tokenTarget.bestDistance - 0.6 then
                tokenTarget.bestDistance = distance
                tokenTarget.progressAt = now
            elseif now - tokenTarget.progressAt >= 2 then
                deferFailedPickup(r, now)
            end
        end
    end
    local best,bestDistance,bestPriority=bestPickup(zone,root,now)
    if tokenTarget and best and best~=tokenTarget.record then
        local current=tokenTarget.record
        local distance=horizontalDistance(root.Position,current.origin)
        if shouldSwitchPickup(tokenPriority(current),distance,bestPriority,bestDistance) then
            resetTokenTarget()
        end
    end
    if tokenTarget then
        tokenGoal = tokenTarget.record.origin
        return
    end
    if best then
        clearIdlePatch()
        local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
        local speed = humanoid and math.max(humanoid.WalkSpeed, 4) or 16
        tokenTarget = {record=best, zone=zone, deadline=now + math.clamp(bestDistance / speed * 2 + 2, 3, 20),
            bestDistance=bestDistance, progressAt=now}
        tokenGoal = best.origin
        tokenStatus.Text = best.kind == "bubble" and "Target: Bubble" or ("Token: " .. best.name)
    elseif not pickupOnly then
        local activity = idleStep(zone, root, now)
        tokenStatus.Text = "Patch: " .. activity
    end
end
-- Honey Mark priority: read native mark events; never create conversion links.
-- MarkConversionLinks deducts pollen as soon as a link starts, and finishes
-- that link even after leaving the zone. Release movement once the bag drops.
local honeyMarks = {}
do
    local marks, target, markToken = {}, nil, nil
    local function clear()
        if target or markToken then
            target, markToken = nil, nil
            resetTokenTarget()
        end
    end
    honeyMarks.clear = clear
    local function isMarkToken(record)
        local name = tostring(record.name or ""):lower():gsub("[^%w]", "")
        return name == "honeymark" or name == "honeymarkplus"
    end
    function honeyMarks.checkTokenArrival(root)
        if markToken and not markToken.arrived then
            local record = markToken.record
            if not liveToken(record) or horizontalDistance(root.Position, record.origin) <= pickupArrivalRadius(record) then
                markToken.arrived = os.clock()
                tokenGoal = nil
            end
        end
    end
    local function tokenStep(zone, root, now)
        if markToken then
            local record = markToken.record
            local distance = horizontalDistance(root.Position, record.origin)
            -- Give the native pickup and MarkSpawn events time to arrive, even
            -- if the bag is already full. Never invoke the pickup ourselves.
            if not liveToken(record) or distance <= pickupArrivalRadius(record) then
                markToken.arrived = markToken.arrived or now
            end
            if markToken.arrived then
                tokenGoal = nil
                if now - markToken.arrived < 1.4 then
                    tokenStatus.Text = "Priority: waiting for Honey Mark"
                    return true
                end
            elseif eligibleToken(record, zone, root) then
                if distance < markToken.best - 0.5 then
                    markToken.best, markToken.progress = distance, now
                end
                if now < markToken.deadline and now - markToken.progress < 2.5 then
                    tokenGoal = record.origin
                    tokenStatus.Text = "Priority: " .. record.name .. " token"
                    return true
                end
            end
            if liveToken(record) then deferFailedPickup(record, now) end
            markToken = nil
            resetTokenTarget()
        end
        local best, bestDist
        for _, record in pairs(tokenRecords) do
            if isMarkToken(record) and eligibleToken(record, zone, root) then
                local distance = horizontalDistance(root.Position, record.origin)
                if not bestDist or distance < bestDist then best, bestDist = record, distance end
            end
        end
        if not best then return false end
        resetTokenTarget()
        clearIdlePatch()
        pendingPickups[best] = nil
        local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
        local speed = humanoid and math.max(4, humanoid.WalkSpeed) or 16
        markToken = {record=best, best=bestDist, progress=now,
            deadline=now + math.clamp(bestDist/speed*2+2, 3, 20)}
        if bestDist <= pickupArrivalRadius(best) then
            markToken.arrived = now
            tokenStatus.Text = "Priority: waiting for Honey Mark"
        else
            tokenGoal = best.origin
            tokenStatus.Text = "Priority: " .. best.name .. " token"
        end
        return true
    end
    local function valid(mark, zone, now)
        return mark and marks[mark.id] == mark and now < mark.expires
            and now >= (mark.retryAt or 0) and inField(zone, mark.pos)
    end
    function honeyMarks.step(zone, root, pollen, capacity)
        local now = os.clock()
        if not pollen or not capacity or capacity <= 0 or pollen / capacity <= 0.5
            or not inField(zone, root.Position) then
            clear()
            return false
        end
        if target and not valid(target.mark, zone, now) then clear() end
        if target then
            local mark = target.mark
            local distance = horizontalDistance(root.Position, mark.pos)
            if distance < math.max(0.5, mark.radius - 1) then
                target.entered = target.entered or now
            end
            if distance < target.best - 0.5 then
                target.best, target.progress = distance, now
            end
            -- Do not camp an unproductive mark or prevent a full bag return.
            if (target.entered and now - target.entered >= 1.0)
                or now - target.progress >= 2.5 or now >= target.deadline then
                mark.retryAt = now + 4
                clear()
            end
        end
        if not target then
            local best, bestDist
            for id, mark in pairs(marks) do
                if now >= mark.expires then
                    marks[id] = nil
                elseif valid(mark, zone, now) then
                    local dist = horizontalDistance(root.Position, mark.pos)
                    if not bestDist or dist < bestDist then best, bestDist = mark, dist end
                end
            end
            if not best then return tokenStep(zone, root, now) end
            -- An existing physical mark always preempts a mark token.
            markToken = nil
            resetTokenTarget()
            clearIdlePatch()
            local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
            local speed = humanoid and math.max(4, humanoid.WalkSpeed) or 16
            target = {mark=best, best=bestDist, progress=now,
                deadline=now + math.clamp(bestDist/speed*2+2, 3, 20)}
        end
        tokenGoal = target.mark.pos
        tokenStatus.Text = "Priority: " .. target.mark.name
        return true
    end
    -- These are ordinary server-to-client events. Decode using the native
    -- codec so packed and unpacked payloads both work. All connections use
    -- the hub cleanup registry; no replacement of the game's own listeners.
    task.spawn(function()
        local network = remote.Parent.Parent
        local codecModule = network:FindFirstChild("RemotePayloadCodec")
        local ok, codec = pcall(require, codecModule)
        if not ok or type(codec) ~= "table" or type(codec.UnpackArgs) ~= "function" then
            warn("[BTH] Honey Mark priority: native codec unavailable")
            return
        end
        local handlers = {
            MarkSpawn = function(id, pos, radius, dur, name, owner, shared)
                if (name ~= "Honey Mark" and name ~= "Honey Mark+")
                    or (tonumber(owner) ~= Player.UserId and shared ~= true)
                    or typeof(pos) ~= "Vector3" or id == nil then return end
                radius, dur = tonumber(radius), tonumber(dur)
                if not radius or radius <= 0 or not dur or dur <= 0 then return end
                marks[id] = {id=id, pos=pos, radius=radius, name=name, expires=os.clock()+dur}
            end,
            MarkExtend = function(id, duration)
                if marks[id] and tonumber(duration) then marks[id].expires = os.clock()+math.max(0, tonumber(duration)) end
            end,
            MarkDestroy = function(id) marks[id] = nil end,
        }
        for name, handler in pairs(handlers) do
            if not gui.Parent then return end
            local ev = remote.Parent:FindFirstChild(name)
            if ev and ev:IsA("RemoteEvent") then
                connect(ev.OnClientEvent, function(...)
                    local success, args = pcall(codec.UnpackArgs, ...)
                    if success and type(args) == "table" then handler(table.unpack(args, 1, args.n or #args)) end
                end)
            elseif name == "MarkSpawn" then
                warn("[BTH] Honey Mark priority: MarkSpawn unavailable")
            end
        end
    end)
end
local function cleanupTokens()
    table.clear(pendingPickups)
    resetTokenTarget()
    clearIdlePatch()
    table.clear(idlePatch.flowers)
    table.clear(idlePatch.grid)
    idlePatch.fullScanParts=nil
    for part in pairs(tokenRecords) do removeRecord(part) end
    table.clear(bubbleRecords)
    table.clear(tokenFolders)
    table.clear(bubbleFolders)
    table.clear(fallbackCandidates)
    if espFolder.Parent then espFolder:Destroy() end
end

local function farmStatus(phase, message)
    if phase ~= "Farming" then honeyMarks.clear(); table.clear(pendingPickups); resetTokenTarget(); clearIdlePatch() end
    State.phase = phase
    phaseLabel.Text = "Phase: " .. phase
    modeLabel.Text = "Mode: " .. phase
    setStatus(message)
end
-- Block manual movement, not scripted position changes. Do not anchor the
-- character or change WalkSpeed/JumpPower, so game buffs remain intact.
local movementAction = "BTHHubFarmMovement"
local movementStep = "BTHHubFarmMovementStep"
local movementLocked = false
local function unlockMovement()
    if not movementLocked then return end
    movementLocked = false
    ContextActionService:UnbindAction(movementAction)
    RunService:UnbindFromRenderStep(movementStep)
end
local function lockMovement()
    if movementLocked then return end
    movementLocked = true
    local ok, err = pcall(function()
        ContextActionService:BindActionAtPriority(movementAction, function()
            return Enum.ContextActionResult.Sink
        end, false, Enum.ContextActionPriority.High.Value + 100,
            Enum.PlayerActions.CharacterForward, Enum.PlayerActions.CharacterBackward,
            Enum.PlayerActions.CharacterLeft, Enum.PlayerActions.CharacterRight,
            Enum.PlayerActions.CharacterJump)
        RunService:BindToRenderStep(movementStep, Enum.RenderPriority.Input.Value + 1, function()
            if not State.farm or not gui.Parent then return end
            local character = Player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                local direction = Vector3.zero
                if State.dig and State.phase == "Farming" then
                    local root = liveRoot()
                    if root then
                        -- Check pickup arrival every rendered frame, not just every
                        -- 0.15s farm tick (9 studs at a WalkSpeed of 60).
                        honeyMarks.checkTokenArrival(root)
                        local target = tokenTarget
                        if target and inField(target.zone, root.Position) and
                            (horizontalDistance(root.Position,target.record.origin) <= pickupArrivalRadius(target.record)
                            or not eligibleTarget(target.record,target.zone,root)) then
                            collectStep(target.zone, root, true)
                        end
                        if tokenGoal then
                            local offset = tokenGoal - root.Position
                            local horizontal = Vector3.new(offset.X, 0, offset.Z)
                            if horizontal.Magnitude > 1.25 then direction = horizontal.Unit end
                        end
                    end
                end
                humanoid:Move(direction, false)
                humanoid.Jump = false
            end
        end)
    end)
    if not ok then
        unlockMovement()
        error(err)
    end
end
local function finishFarm(ticket, message)
    if farmGeneration ~= ticket or not gui.Parent then return end
    State.farm = false
    honeyMarks.clear()
    table.clear(pendingPickups)
    resetTokenTarget()
    clearIdlePatch()
    cancelConversionWorker()
    unlockMovement()
    State.phase = "Idle"
    setFarmVisual(false)
    phaseLabel.Text = "Phase: Idle"
    modeLabel.Text = State.dig and "Mode: Auto Dig" or "Mode: Idle"
    setStatus(message)
end

-- BSSA-style scrolling dropdown, rebuilt when opened so streamed/live zones
-- are reflected. A selection is locked while a cycle is running.
local wrapper = create("Frame", {
    Size = UDim2.new(1, 0, 0, 35), LayoutOrder = 4,
    BackgroundColor3 = THEME.Control, ClipsDescendants = true, Parent = farmLeft
}, 4)
local selector = create("TextButton", {
    Size = UDim2.new(1, 0, 0, 35), BackgroundTransparency = 1,
    Text = "", Parent = wrapper
})
local selectionLabel = create("TextLabel", {
    Size = UDim2.new(1, -33, 1, 0), Position = UDim2.fromOffset(9,0),
    BackgroundTransparency = 1, Text = "Field: None", TextSize = 12,
    Font = FONT, TextColor3 = THEME.Text, TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left, Parent = selector
})
local arrow = create("TextLabel", {
    Size = UDim2.fromOffset(25,35), Position = UDim2.new(1,-28,0,0),
    BackgroundTransparency = 1, Text = "v", TextSize = 12, Font = FONT_BOLD,
    TextColor3 = THEME.Muted, Parent = selector
})
local fieldScroll = create("ScrollingFrame", {
    Size = UDim2.new(1,-6,0,135), Position = UDim2.fromOffset(3,37),
    BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0,
    ScrollBarThickness = 3, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = wrapper
},3)
create("UIListLayout", {Padding = UDim.new(0,2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = fieldScroll})
local opened = false
local optionConnections = {}
local function setOpen(value)
    opened = value
    wrapper.Size = UDim2.new(1,0,0,value and 174 or 35)
    arrow.Text = value and "^" or "v"
end
local function refreshOptions()
    for _, c in ipairs(optionConnections) do c:Disconnect() end
    table.clear(optionConnections)
    for _, child in ipairs(fieldScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for index, name in ipairs(listFields()) do
        local option = create("TextButton", {
            Size = UDim2.new(1,-3,0,27), LayoutOrder = index,
            BackgroundColor3 = THEME.Control, AutoButtonColor = false,
            Text = "  " .. name, TextSize = 11, Font = FONT,
            TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left,
            Parent = fieldScroll
        },3)
        optionConnections[#optionConnections+1] = option.MouseButton1Click:Connect(function()
            if State.farm then setOpen(false); return end
            selectedField = name
            selectionLabel.Text = "Field: " .. name
            fieldLabel.Text = "Field: " .. name
            setOpen(false)
            setStatus("Selected " .. name)
        end)
    end
    fieldScroll.CanvasPosition = Vector2.zero
end
connect(selector.MouseButton1Click, function()
    if State.farm then setStatus("Stop Auto Farm to change fields"); return end
    if not opened then
        refreshOptions()
        if #optionConnections == 0 then setStatus("FlowerZones not visible"); return end
    end
    setOpen(not opened)
end)

-- Load the normal game networking interface only when a conversion is needed.
-- A stalled require cannot block collection or the backpack display.
local eventsApi, eventsLoading, eventsFailure
local function requestConversion(active)
    if not eventsApi and not eventsLoading then
        eventsLoading = true
        eventsFailure = nil
        task.spawn(function()
            local ok, result = pcall(function()
                return require(remote.Parent)
            end)
            if ok and type(result) == "table" and type(result.ClientCall) == "function" then
                eventsApi = result
            else
                eventsFailure = tostring(result)
            end
            eventsLoading = false
        end)
    end
    local deadline = os.clock() + 8
    while active() and not eventsApi do
        if eventsFailure or os.clock() >= deadline then
            return false, "Honey command module unavailable"
        end
        task.wait(0.1)
    end
    if not active() then return false, "Cancelled" end
    if conversionActive() then return true end
    local ok, err = pcall(function() eventsApi.ClientCall("PlayerHiveCommand", "ToggleHoneyMaking") end)
    return ok, ok and nil or tostring(err)
end

setFarmVisual, requestFarm = makeToggle(farmLeft, "Auto Farm", 5, function(value)
    farmGeneration += 1
    honeyMarks.clear()
    resetTokenTarget()
    clearIdlePatch()
    cancelConversionWorker()
    local ticket = farmGeneration
    if not value then
        finishFarm(ticket, "Auto Farm stopped")
        return
    end
    if teleportBusy or not selectedField or not getField(selectedField) then
        State.farm = false
        setFarmVisual(false)
        setStatus(teleportBusy and "Wait for teleport" or "Select an available field first")
        return
    end
    setOpen(false)
    State.farm = true
    local locked, lockError = pcall(lockMovement)
    if not locked then
        finishFarm(ticket, "Movement lock error")
        warn("[BTH] Movement lock:", lockError)
        return
    end
    digError = nil
    farmCycles = 0
    cycleLabel.Text = "Cycles: 0"
    local name = selectedField
    fieldLabel.Text = "Field: " .. name
    farmStatus("Waiting", "Checking field and backpack")
    local function enabled()
        return gui.Parent ~= nil and State.farm and farmGeneration == ticket
    end
    -- A character instance has its own lifetime; old tasks must not carry
    -- destinations or conversion requests into the next life.
    local lifeRoot
    local function active()
        return enabled() and lifeRoot ~= nil and liveRoot() == lifeRoot
    end
    local function move(destination, context)
        local ok, why = goTo(destination, active)
        if not ok and active() then error(context .. ": " .. tostring(why)) end
        return ok
    end
    task.spawn(function()
        while enabled() do
            local root = liveRoot()
            if not root then
                farmStatus("Respawning", "Waiting for character to respawn")
                task.wait(0.25)
            else
                lifeRoot = root
                -- Let the new character and its stats settle before using it.
                farmStatus("Waiting", "Preparing character")
                task.wait(0.6)
                if not enabled() then return end
                if active() then
                    local ok, failure = pcall(function()
                        -- Recenter on enable and after each respawn.
                        if not active() then return end
                        local initialZone = getField(name)
                        if not initialZone then error("Selected field not visible") end
                        farmStatus("Returning", "Going to " .. name)
                        if not move(fieldDestination(initialZone), "Field travel") then return end
                        local statsMissingAt
                        while active() do
                            local root = liveRoot()
                            local zone = getField(name)
                            local current, capacity = readPollen()
                            if not root or not active() then return end
                            if not zone then error("Selected field not visible") end
                            if not State.dig then
                                statsMissingAt = nil
                                farmStatus("Waiting", "Enable Auto Dig to start farming")
                                task.wait(0.15)
                            elseif current == nil then
                                farmStatus("Waiting", "Waiting for backpack stats")
                                statsMissingAt = statsMissingAt or os.clock()
                                if os.clock() - statsMissingAt > 12 then error("Backpack stats unavailable") end
                                task.wait(0.25)
                            elseif honeyMarks.step(zone, root, current, capacity) then
                                statsMissingAt = nil
                                if digError then error("Auto Dig: " .. digError) end
                                farmStatus("Farming", "Honey Mark priority - field conversion")
                                task.wait(0.15)
                            elseif current >= capacity then
                                statsMissingAt = nil
                                farmStatus("Returning", "Backpack full - returning to hive")
                                local destination, reason = getHiveDestination()
                                if not active() then return end
                                if not destination then error(reason or "Claim a hive first") end
                                if not move(destination, "Hive return") then return end
                                farmStatus("Converting", "Converting pollen at hive")
                                -- Never block the state controller on the conversion command.
                                -- Its completion is not a prerequisite for returning to the field.
                                local remaining = readPollen()
                                if remaining == nil then error("Backpack stats unavailable at hive") end
                                local previous = remaining
                                local lastProgress = os.clock()
                                local startedConversion = conversionActive() or remaining <= 0
                                local requestDone = startedConversion
                                local requestFailure
                                local watchingConversion = true
                                local zeroSince, lastBagLinkAt, sawBagLink = nil, nil, false
                                local previousLinks
                                local lastHoney
                                local function bagFinished(now,zeroSince,lastBagLinkAt,links,sawBagLink,making)
                                    if not zeroSince or (links and links>0) then return false end
                                    local quiet=now-math.max(zeroSince,lastBagLinkAt or zeroSince)
                                    if quiet>=1.5 and ((links==0 and sawBagLink) or not making) then return true end
                                    return quiet>=(links==nil and 10 or 5)
                                end
                                if not startedConversion then
                                    setStatus("Starting honey conversion")
                                    conversionWorker = task.spawn(function()
                                        local callOK, sent, why = pcall(requestConversion, function()
                                            return active() and watchingConversion
                                        end)
                                        if not active() or not watchingConversion then return end
                                        if not callOK then
                                            requestFailure = tostring(sent)
                                        elseif not sent then
                                            requestFailure = tostring(why or "Honey command failed")
                                        end
                                        requestDone = true
                                    end)
                                end
                                while active() do
                                    local pollen = readPollen()
                                    local now = os.clock()
                                    if not active() then return end
                                    local links = backpackCarryLinks()
                                    local making = conversionActive()
                                    if links and links > 0 then
                                        sawBagLink = true
                                        lastBagLinkAt = now
                                    end
                                    if links ~= previousLinks then lastProgress = now end
                                    previousLinks = links
                                    -- Honey progress keeps the safe fallback alive when the
                                    -- player's bee visuals are hidden or missing.
                                    local stats = Player:FindFirstChild("CoreStats")
                                    local honey = stats and stats:FindFirstChild("Honey")
                                    local honeyValue = honey and honey:IsA("ValueBase") and tostring(honey.Value) or nil
                                    if honeyValue and lastHoney and honeyValue ~= lastHoney then lastProgress = now end
                                    lastHoney = honeyValue
                                    if pollen ~= nil and previous ~= nil and pollen ~= previous then
                                        lastProgress = now
                                        if pollen < previous then startedConversion = true end
                                    end
                                    if pollen ~= nil then previous = pollen end
                                    if making then startedConversion = true end
                                    if pollen ~= nil and pollen <= 0 then
                                        zeroSince = zeroSince or now
                                        -- Wait for bag-source links to clear, then allow time
                                        -- for the server's honey award and replication to settle.
                                        -- Do not wait for balloon-source beams. If no bag link was
                                        -- observed, require native conversion completion instead.
                                        -- A stale Making flag (e.g. balloon conversion) cannot
                                        -- strand an empty bag indefinitely. Preserve visible bag loads.
                                        if bagFinished(now,zeroSince,lastBagLinkAt,links,sawBagLink,making) then break end
                                        if not sawBagLink then
                                            setStatus("Backpack empty - waiting for conversion confirmation")
                                        else
                                            setStatus("Backpack empty - finishing bee loads (" .. tostring(links or "?") .. ")")
                                        end
                                    else
                                        zeroSince = nil
                                    end
                                    if startedConversion then
                                        if not zeroSince then setStatus("Converting pollen at hive") end
                                    elseif not zeroSince and requestDone and requestFailure then
                                        error(requestFailure)
                                    elseif not zeroSince and os.clock()-lastProgress > 15 then
                                        error(requestDone and "Honey making did not start" or "Honey command stalled")
                                    end
                                    if os.clock()-lastProgress > 90 then error("Conversion stalled") end
                                    task.wait(0.25)
                                end
                                watchingConversion = false
                                if not active() then return end
                                cancelConversionWorker()
                                farmCycles += 1
                                cycleLabel.Text = "Cycles: " .. farmCycles
                                zone = getField(name)
                                if not zone then error("Selected field not visible") end
                                farmStatus("Returning", "Returning to " .. name)
                                if not move(fieldDestination(zone), "Field return") then return end
                                if State.dig then
                                    farmStatus("Farming", "Farming " .. name)
                                else
                                    farmStatus("Waiting", "Enable Auto Dig to start farming")
                                end
                            else
                                statsMissingAt = nil
                                if not inField(zone, root.Position) then
                                    -- Drift is recoverable. Clear the old movement target and
                                    -- recenter before collecting, retrying once if displaced.
                                    farmStatus("Returning", "Outside field - returning to center")
                                    local recovered, why = false, nil
                                    for attempt = 1, 2 do
                                        if not active() then return end
                                        local moved
                                        moved, why = goTo(fieldDestination(zone), active)
                                        if not active() then return end
                                        root = liveRoot()
                                        if moved and root and inField(zone, root.Position) then
                                            recovered = true
                                            break
                                        end
                                    end
                                    if not recovered then error("Field recovery: " .. tostring(why or "Still outside selected field")) end
                                end
                                if not active() then return end
                                if digError then error("Auto Dig: " .. digError) end
                                farmStatus("Farming", "Farming " .. name)
                                collectStep(zone, liveRoot() or root)
                                task.wait(0.15)
                            end
                        end
                    end)
                    if not enabled() then return end
                    if active() then
                        if not ok then
                            warn("[BTH] Auto Farm:", failure)
                            finishFarm(ticket, "Farm error: " .. tostring(failure):gsub("^.-:%d+: ", ""))
                        else
                            finishFarm(ticket, "Auto Farm stopped")
                        end
                        return
                    end
                end
                -- Death or character replacement: clear only transient work.
                -- Preserve field selection, toggles and the completed cycle count.
                if not enabled() then return end
                lifeRoot = nil
                cancelConversionWorker()
                resetTokenTarget()
                clearIdlePatch()
                digError = nil
                farmStatus("Respawning", "Character lost - waiting for respawn")
                task.wait(0.25)
            end
        end
    end)
end)

-- Farming master control: derived from actual feature state, never a fourth
-- independent toggle. Partial state counts as OFF without disabling the others.
local masterButton = create("TextButton", {
    Size = UDim2.new(1, 0, 0, 32),
    LayoutOrder = 0,
    BackgroundColor3 = THEME.AccentDim,
    AutoButtonColor = false,
    Text = "Enable All: OFF",
    TextSize = 13,
    Font = FONT,
    TextColor3 = THEME.Text,
    Parent = farmLeft
}, 5)
local masterStroke = create("UIStroke", {
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = THEME.Accent,
    Thickness = 1,
    Parent = masterButton
})
create("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    LayoutOrder = 1,
    BackgroundColor3 = THEME.Border,
    BorderSizePixel = 0,
    Parent = farmLeft
})
local function allEnabled()
    return State.dig and State.farm and espEnabled
end
refreshMaster = function()
    if not masterButton.Parent then return end
    local enabled = allEnabled()
    masterButton.Text = enabled and "Enable All: ON" or "Enable All: OFF"
    masterButton.BackgroundColor3 = THEME.AccentDim
    masterButton.TextColor3 = THEME.Text
    masterStroke.Color = enabled and THEME.Green or THEME.Accent
end
connect(masterButton.MouseButton1Click, function()
    if allEnabled() then
        -- Disable digging first so it cannot swing outside of farm mode.
        requestDig(false)
        requestFarm(false)
        requestESP(false)
    else
        -- Do not partially start farming if its prerequisites are missing.
        if not State.farm and (teleportBusy or not selectedField or not getField(selectedField)) then
            setStatus(teleportBusy and "Wait for teleport" or "Select an available field first")
            switchTab("Farming")
            refreshMaster()
            return
        end
        requestFarm(true)
        -- If movement locking or another synchronous prerequisite failed,
        -- preserve the original feature states and the farm error message.
        if State.farm then
            requestDig(true)
            requestESP(true)
        end
    end
    refreshMaster()
end)
refreshMaster()

-- Independent, non-yielding stats display; includes the source for diagnosis.
task.spawn(function()
    while gui.Parent do
        local current, capacity, source = readPollen()
        if current ~= nil then
            pollenLabel.Text = string.format("Backpack: %.0f / %.0f", current, capacity)
        else
            pollenLabel.Text = "Backpack: --"
        end
        sourceLabel.Text = "Stats: " .. source
        task.wait(0.25)
    end
end)

heading(tpLeft, "FIELD & HIVE", 1)
makeButton(tpLeft, "Teleport to Hive", 2, function()
    if teleportBusy or State.farm then return end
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

-- Shop teleport destinations use the game's actual Shops registry and the
-- Floor/Terrain references used by the native shop activation controller.
do
    local shopGroups = {
        {panel=tpRight, title="EQUIPMENT & SPECIALTY SHOPS", order=1, entries={
            {"BasicShop", "Basic Shop"},
            {"ProShop", "Pro Shop"},
            {"Mountaintop", "Mountain Top Shop"},
            {"RedHQ", "Red HQ"},
            {"BlueHQ", "Blue HQ"},
            {"BadgeBearersGuild", "Badge Bearers Guild"},
            {"MasterRoomShop", "Master Room Shop"},
            {"LavaShop", "Lava Shop"},
            {"DiamondMaskShop", "Diamond Mask Shop"},
            {"GummyBearShop", "Gummy Bear Shop"},
            {"CoconutShop", "Coconut Shop"},
            {"Petal Shop", "Petal Shop"},
            {"DapperItemShop", "Dapper Item Shop"},
            {"DapperPlanterShop", "Dapper Planter Shop"},
            {"CaveGuards", "Cave Guards"},
            {"BadgeGuildOmegaShop", "Badge Guild Omega Shop"},
            {"BadgeGuildSprinklerShop", "Badge Guild Sprinkler Shop"},
            {"BadgeGuildAccessoryShop", "Badge Guild Accessory Shop"},
            {"BeestigeShop", "Beestige Shop"},
            {"RoyalAscendedMaskShop", "Royal Ascended Mask Shop"},
            {"VoidEquipmentShop", "Void Equipment Shop"}
        }},
        {panel=tpLeft, title="DISPENSERS & OTHER SHOPS", order=3, entries={
            {"EggDispenser", "Egg Dispenser"},
            {"JellyDispenser", "Royal Jelly Dispenser"},
            {"TicketDispenser", "Ticket Dispenser"},
            {"GumdropDispenser", "Gumdrop Dispenser"},
            {"TreatShop", "Treat Shop"},
            {"MagicBeanDispenser", "Magic Bean Dispenser"},
            {"StingerShop", "Stinger Shop"},
            {"TicketShop", "Ticket Shop"},
            {"RoboBearChallenge", "Robo Bear Shop"},
            {"RebirthShop", "Rebirth Shop"},
            {"Sticker-SeekerShop", "Sticker-Seeker Shop"}
        }}
    }

    local function shopPart(shop)
        for _, key in ipairs({"Floor", "Terrain"}) do
            local part = shop:FindFirstChild(key)
            if part and part:IsA("ObjectValue") then part = part.Value end
            if part and part:IsA("BasePart") and part:IsDescendantOf(workspace) then
                return part
            end
        end
    end

    local function shopDestination(part, root)
        local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
        local stand = (humanoid and humanoid.HipHeight or 2) + root.Size.Y * 0.5 + 0.2
        local cf, half = part.CFrame, part.Size * 0.5
        local verticalExtent = math.abs(cf.RightVector.Y)*half.X
            + math.abs(cf.UpVector.Y)*half.Y + math.abs(cf.LookVector.Y)*half.Z
        local top = part.Position.Y + verticalExtent
        local bottom = part.Position.Y - verticalExtent
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {root.Parent}
        params.RespectCanCollide = true
        params.IgnoreWater = true
        -- Activation volumes may be invisible and non-colliding. Find a real
        -- standing surface in or directly below the volume, not its roof.
        local localUp = cf:VectorToObjectSpace(Vector3.yAxis)
        local axis = math.abs(localUp.X) >= math.abs(localUp.Y) and math.abs(localUp.X) >= math.abs(localUp.Z) and 1
            or (math.abs(localUp.Y) >= math.abs(localUp.Z) and 2 or 3)
        local h = {half.X, half.Y, half.Z}
        local horizontal = {}
        for i=1,3 do if i ~= axis then table.insert(horizontal,i) end end
        local samples = {{0,0}, {0.4,0}, {-0.4,0}, {0,0.4}, {0,-0.4}, {0.4,0.4}, {-0.4,0.4}, {0.4,-0.4}, {-0.4,-0.4}}
        for _, sample in ipairs(samples) do
            local coords = {0,0,0}
            coords[horizontal[1]] = sample[1]*h[horizontal[1]]
            coords[horizontal[2]] = sample[2]*h[horizontal[2]]
            local p = cf:PointToWorldSpace(Vector3.new(coords[1],coords[2],coords[3]))
            local startY = part.CanCollide and (top+0.2) or (top-0.15)
            local hit = workspace:Raycast(Vector3.new(p.X,startY,p.Z), Vector3.new(0,-(startY-bottom+8),0),params)
            if hit and hit.Normal.Y > 0.5 then
                local destination = hit.Position + Vector3.new(0,stand,0)
                local localPos = cf:PointToObjectSpace(destination)
                local v = {localPos.X,localPos.Y,localPos.Z}
                if math.abs(v[horizontal[1]]) <= h[horizontal[1]]+0.5
                    and math.abs(v[horizontal[2]]) <= h[horizontal[2]]+0.5
                    and destination.Y >= bottom-0.5 and destination.Y <= top+14 then
                    return CFrame.new(destination)
                end
            end
        end
        return nil
    end

    local function teleportShop(id, label)
        if State.farm then setStatus("Disable Auto Farm before teleporting"); return end
        if teleportBusy then return end
        teleportBusy = true
        setStatus("Finding " .. label .. "...")
        task.spawn(function()
            local ok, err = pcall(function()
                local world = workspace:FindFirstChild("World")
                local interactions = world and world:FindFirstChild("Interactions")
                local folder = (interactions and interactions:FindFirstChild("Shops"))
                    or workspace:FindFirstChild("Shops")
                local shop = folder and folder:FindFirstChild(id)
                if not shop then setStatus(label .. " not available"); return end
                local placeValue = game:GetService("ReplicatedFirst"):FindFirstChild("PlaceType")
                local placeType = placeValue and placeValue:IsA("StringValue") and placeValue.Value or "Main"
                if placeType == "" then placeType = "Main" end
                local shopPlace = shop:FindFirstChild("PlaceType")
                local requiredPlace = shopPlace and shopPlace:IsA("StringValue") and shopPlace.Value or "Main"
                if placeType ~= requiredPlace then setStatus(label .. " is in " .. requiredPlace); return end
                local rebirthOnly = shop:FindFirstChild("RebirthOnly")
                if rebirthOnly and rebirthOnly:IsA("BoolValue") and rebirthOnly.Value then
                    local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
                    local config = shared and shared:FindFirstChild("Config")
                    local access = config and config:FindFirstChild("TestPlaceAccess")
                    local enabled = false
                    if access and access:IsA("ModuleScript") then
                        local success, result = pcall(function() return require(access).AreRebirthsEnabled() end)
                        enabled = success and result == true
                    end
                    if not enabled then setStatus("Rebirth Shop unavailable in this place"); return end
                end
                local root = liveRoot()
                if not root then setStatus("Character not ready"); return end
                local part = shopPart(shop)
                if not part then setStatus("Shop floor not visible: " .. label); return end
                local destination = shopDestination(part,root)
                if not destination then setStatus("No safe standing surface: " .. label); return end
                if not gui.Parent or State.farm then return end
                root.CFrame = destination
                root.AssemblyLinearVelocity = Vector3.zero
                task.wait(0.5)
                if not gui.Parent then return end
                if root.Parent and (root.Position-destination.Position).Magnitude <= 10 then
                    setStatus("Reached " .. label)
                else
                    setStatus("Shop movement not confirmed: " .. label)
                end
            end)
            teleportBusy = false
            if not ok and gui.Parent then
                setStatus("Shop teleport error")
                warn("[BTH] Shop teleport:",err)
            end
        end)
    end

    for _, group in ipairs(shopGroups) do
        heading(group.panel, group.title, group.order)
        for i, entry in ipairs(group.entries) do
            local id, label = entry[1], entry[2]
            makeButton(group.panel, label, group.order+i, function()
                teleportShop(id,label)
            end)
        end
    end
end

-- Read-only Puffshroom tracker. No changes to farming or master toggles.
do
    local page = addTab("Puffshrooms", 4)
    local function label(parent, value, size, color, font, x, w, align)
        return create("TextLabel", {
            Position=x, Size=w, BackgroundTransparency=1, Text=value,
            TextSize=size, TextColor3=color, Font=font,
            TextXAlignment=align or Enum.TextXAlignment.Left,
            TextTruncate=Enum.TextTruncate.AtEnd, Parent=parent
        })
    end
    local function block(parent, pos, size, color, radius)
        return create("Frame", {Position=pos, Size=size, BackgroundColor3=color,
            BorderSizePixel=0, Parent=parent},radius)
    end
    local rightAlign=Enum.TextXAlignment.Right
    local top=block(page,UDim2.fromOffset(0,0),UDim2.new(1,0,0,44),THEME.Panel,5)
    label(top,"NEXT NATURAL SPAWN  (:15 / :45)",10,THEME.Muted,FONT_BOLD,UDim2.fromOffset(10,3),UDim2.new(0.65,-10,0,15))
    local countdown=label(top,"--:--",20,THEME.Accent,FONT_BOLD,UDim2.fromOffset(10,17),UDim2.new(0.4,0,0,23))
    local spawnStatus=label(top,"Scanning...",12,THEME.Green,FONT,UDim2.new(0.4,0,0,17),UDim2.new(0.6,-10,0,23),rightAlign)
    local activeButton=create("TextButton", {Position=UDim2.fromOffset(0,49),Size=UDim2.new(0.5,-3,0,25),Text="Active Puffshrooms",TextSize=12,Font=FONT_BOLD,TextColor3=THEME.Text,BackgroundColor3=THEME.AccentDim,BorderSizePixel=0,AutoButtonColor=false,Parent=page},4)
    local historyButton=create("TextButton", {Position=UDim2.new(0.5,3,0,49),Size=UDim2.new(0.5,-3,0,25),Text="Spawn History",TextSize=12,Font=FONT,TextColor3=THEME.Muted,BackgroundColor3=THEME.Panel,BorderSizePixel=0,AutoButtonColor=false,Parent=page},4)
    local function listPanel()
        local panel=makePanel(page)
        panel.Position=UDim2.fromOffset(0,79)
        panel.Size=UDim2.new(1,0,1,-79)
        local padding=panel:FindFirstChildOfClass("UIPadding")
        padding.PaddingTop=UDim.new(0,5); padding.PaddingBottom=UDim.new(0,5)
        padding.PaddingLeft=UDim.new(0,6); padding.PaddingRight=UDim.new(0,9)
        panel:FindFirstChildOfClass("UIListLayout").Padding=UDim.new(0,5)
        return panel
    end
    local left,right=listPanel(),listPanel()
    right.Visible=false
    local function showHistory(show)
        left.Visible=not show; right.Visible=show
        activeButton.BackgroundColor3=show and THEME.Panel or THEME.AccentDim
        historyButton.BackgroundColor3=show and THEME.AccentDim or THEME.Panel
        activeButton.TextColor3=show and THEME.Muted or THEME.Text
        historyButton.TextColor3=show and THEME.Text or THEME.Muted
        activeButton.Font=show and FONT or FONT_BOLD
        historyButton.Font=show and FONT_BOLD or FONT
    end
    connect(activeButton.MouseButton1Click,function() showHistory(false) end)
    connect(historyButton.MouseButton1Click,function() showHistory(true) end)
    local emptyActive=heading(left,"No visible Puffshrooms",0)
    local historyNote=heading(right,"No spawns observed yet",0)
    historyNote.Font=FONT; historyNote.TextSize=11
    local seen, history, activeRows, historyRows = {}, {}, {}, {}
    local candidates, initialScan = {}, true
    local rarityColors = {
        Common = THEME.Text, Rare = Color3.fromRGB(176, 205, 238),
        Epic = Color3.fromRGB(255, 210, 105), Legendary = Color3.fromRGB(112, 225, 255),
        Mythic = Color3.fromRGB(194, 143, 255)
    }
    local function clockText(seconds)
        seconds = math.max(0, math.floor(seconds))
        return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
    end
    local function childPath(root, ...)
        for _, name in ipairs({...}) do
            root = root and root:FindFirstChild(name)
        end
        return root
    end
    local function amount(n)
        if not n or n ~= n or n == math.huge then return "?" end
        local units = {{1e18,"Qi"},{1e15,"Qa"},{1e12,"T"},{1e9,"B"},{1e6,"M"},{1e3,"K"}}
        if n >= 1e21 then return string.format("%.2e", n) end
        for _, u in ipairs(units) do
            if n >= u[1] then return string.format("%.2f%s", n/u[1], u[2]) end
        end
        return string.format("%.0f", n)
    end
    local function titleParts(text)
        local name, level = text:match("^(.-)%s*%([Ll][Vv][Ll]%s*(%d+)%)")
        if not name then return nil end
        name = name:lower()
        if not name:find("puffshroom", 1, true) then return nil end
        for _, rarity in ipairs({"Mythic", "Legendary", "Epic", "Rare", "Common"}) do
            if name:find(rarity:lower(), 1, true) then return tonumber(level), rarity end
        end
        return tonumber(level), "Common"
    end
    local function modelCandidate(model)
        if not model:IsA("Model") then return false end
        local name = model.Name:lower()
        return model:GetAttribute("PuffshroomId") ~= nil
            or name:find("puffballmushroom", 1, true) ~= nil
            or name:find("puffshroom", 1, true) ~= nil
            or (model:FindFirstChild("Puffball Top") ~= nil and model:FindFirstChild("Puffball Stem") ~= nil)
    end
    local function discover(object)
        if object:IsA("Model") then
            if modelCandidate(object) then candidates[object] = true end
        elseif object.Name == "Puffball Top" or object.Name == "Puffball Stem" then
            local model = object.Parent
            if model and model:IsA("Model") then candidates[model] = true end
        elseif object:IsA("TextLabel") and titleParts(object.Text) then
            local model = object:FindFirstAncestorOfClass("Model")
            if model then candidates[model] = true end
        end
    end
    local function parseAmount(text)
        if type(text) ~= "string" then return nil end
        local number, suffix = text:gsub(",", ""):match("([%d%.]+)%s*([%a]*)")
        local n = tonumber(number)
        if not n then return nil end
        local multipliers = {k=1e3,m=1e6,b=1e9,t=1e12,qa=1e15,qi=1e18}
        if suffix == "" then return n end
        return multipliers[suffix:lower()] and n*multipliers[suffix:lower()] or nil
    end
    local function readModel(model)
        if not model:IsA("Model") or not model:IsDescendantOf(workspace) then return nil end
        local zone, level, rarity = model:GetAttribute("Zone"), tonumber(model:GetAttribute("Level")), model:GetAttribute("Rarity")
        local gen = tonumber(model:GetAttribute("Generation"))
        local pollen, maxPollen = model:FindFirstChild("Pollen"), model:FindFirstChild("MaxPollen")
        local p = pollen and pollen:IsA("NumberValue") and pollen.Value or nil
        local m = maxPollen and maxPollen:IsA("NumberValue") and maxPollen.Value or nil
        local g = childPath(model, "Puffball Top", "Attachment", "Gui")
        local title = childPath(g, "NameRow", "TextLabel")
        local timer = childPath(g, "BarRow1", "Bar", "NumberLabel")
        local progress = childPath(g, "BarRow", "Bar", "NumberLabel")
        -- Fallback to the visible labels if the live game moved its GUI or removed attributes.
        if not title or not timer or not progress then
            for _, label in ipairs(model:GetDescendants()) do
                if label:IsA("TextLabel") then
                    local t = label.Text
                    if not title and titleParts(t) then title = label end
                    if not timer and (t:match("%d+%s*m") or t:match("%d+%s*s")) and not t:find("/",1,true) then timer = label end
                    if not progress and t:match("%d[^/]*/%s*%d") then progress = label end
                end
            end
        end
        if title and title:IsA("TextLabel") then
            local labelLevel, labelRarity = titleParts(title.Text)
            level, rarity = level or labelLevel, rarity or labelRarity
        end
        if not level or level < 1 then return nil end
        if type(rarity) ~= "string" then
            local name = model.Name:lower()
            for key in pairs(rarityColors) do
                if name:find(key:lower(),1,true) then rarity = key; break end
            end
        end
        if type(rarity) ~= "string" then rarity = "Unknown" end
        if type(zone) ~= "string" or zone == "" then
            local stem = model:FindFirstChild("Puffball Stem")
            local pos = stem and stem:IsA("BasePart") and stem.Position or model:GetPivot().Position
            local zones = fieldFolder()
            if zones then
                for _, field in ipairs(zones:GetChildren()) do
                    if field:IsA("BasePart") and inField(field, pos) then zone = field.Name; break end
                end
            end
        end
        if type(zone) ~= "string" or zone == "" then zone = "Unknown field" end
        if progress and progress:IsA("TextLabel") and (p == nil or m == nil or m <= 0) then
            local first, second = progress.Text:match("^(.-)/(.-)$")
            if first and second then p, m = parseAmount(first), parseAmount(second) end
        end
        local seconds
        if timer and timer:IsA("TextLabel") then
            local mins, secs = timer.Text:match("(%d+)%s*m"), timer.Text:match("(%d+)%s*s")
            if mins or secs then seconds = (tonumber(mins) or 0)*60 + (tonumber(secs) or 0) end
            if not seconds then
                mins, secs = timer.Text:match("(%d+):(%d%d)")
                if mins and secs then seconds = tonumber(mins)*60+tonumber(secs) end
            end
        end
        return {model=model, zone=zone, level=math.floor(level), rarity=rarity, gen=gen, p=p, m=m, seconds=seconds}
    end
    local rarityRank={Common=1,Rare=2,Epic=3,Legendary=4,Mythic=5}
    local function higher(a,b)
        local ar,br=rarityRank[a.rarity] or 0,rarityRank[b.rarity] or 0
        if ar~=br then return ar>br end
        if a.level~=b.level then return a.level>b.level end
        if a.zone~=b.zone then return a.zone<b.zone end
        return (tonumber(a.model:GetAttribute("PuffshroomId")) or 0)<(tonumber(b.model:GetAttribute("PuffshroomId")) or 0)
    end
    local function groupCard(order)
        local frame=block(left,UDim2.new(),UDim2.new(1,0,0,24),THEME.Control,4)
        frame.LayoutOrder=order
        local title=label(frame,"",13,THEME.Text,FONT_BOLD,UDim2.fromOffset(8,0),UDim2.new(0.75,-8,0,24))
        local count=label(frame,"",10,THEME.Muted,FONT,UDim2.new(0.75,0,0,0),UDim2.new(0.25,-8,0,24),rightAlign)
        local divider=block(frame,UDim2.fromOffset(8,24),UDim2.new(1,-16,0,1),THEME.Border)
        return {frame=frame,title=title,count=count,rows={}}
    end
    local function mushroomRow(group,index)
        local frame=create("Frame", {Position=UDim2.fromOffset(8,25+(index-1)*23),Size=UDim2.new(1,-16,0,23),BackgroundTransparency=1,Parent=group.frame})
        local title=label(frame,"",12,THEME.Text,FONT_BOLD,UDim2.fromOffset(0,0),UDim2.new(0.32,-3,1,0))
        local progress=label(frame,"",11,THEME.Text,FONT,UDim2.new(0.32,0,0,0),UDim2.new(0.55,-4,1,0),rightAlign)
        local timer=label(frame,"",12,THEME.Muted,FONT_BOLD,UDim2.new(0.87,0,0,0),UDim2.new(0.13,0,1,0),rightAlign)
        return {frame=frame,title=title,progress=progress,timer=timer}
    end
    local function updateActive(list)
        local groups,byZone={},{}
        for _,item in ipairs(list) do
            local group=byZone[item.zone]
            if not group then
                group={zone=item.zone,items={}}; byZone[item.zone]=group
                table.insert(groups,group)
            end
            table.insert(group.items,item)
        end
        for _,group in ipairs(groups) do table.sort(group.items,higher) end
        table.sort(groups,function(a,b)
            if higher(a.items[1],b.items[1]) then return true end
            if higher(b.items[1],a.items[1]) then return false end
            return a.zone<b.zone
        end)
        emptyActive.Visible=#groups==0
        for index,group in ipairs(groups) do
            local card=activeRows[index]
            if not card then card=groupCard(index); activeRows[index]=card end
            card.title.Text=group.zone
            card.count.Text=string.format("%d active",#group.items)
            card.frame.Size=UDim2.new(1,0,0,25+#group.items*23+2)
            for j,item in ipairs(group.items) do
                local r=card.rows[j]
                if not r then r=mushroomRow(card,j); card.rows[j]=r end
                r.title.Text=string.format("Lv %d %s",item.level,item.rarity)
                r.title.TextColor3=rarityColors[item.rarity] or THEME.Text
                r.timer.Text=item.seconds and clockText(item.seconds) or "--:--"
                r.timer.TextColor3=item.seconds and (item.seconds<=30 and THEME.Red or Color3.fromRGB(242,189,105)) or THEME.Muted
                if item.p and item.m and item.m>0 and item.m<math.huge and item.p==item.p then
                    local pct=math.clamp(item.p/item.m,0,1)*100
                    local percent=pct>0 and pct<0.1 and "<0.1%" or string.format("%.1f%%",pct)
                    r.progress.Text=string.format("%s / %s  (%s)",amount(item.p),amount(item.m),percent)
                else r.progress.Text="Progress unavailable" end
            end
            for j=#group.items+1,#card.rows do card.rows[j].frame:Destroy(); card.rows[j]=nil end
        end
        for i=#groups+1,#activeRows do activeRows[i].frame:Destroy(); activeRows[i]=nil end
        return #groups
    end
    local function updateHistory()
        for index,item in ipairs(history) do
            local r=historyRows[index]
            if not r then
                local frame=block(right,UDim2.new(),UDim2.new(1,0,0,28),THEME.Control,4)
                frame.LayoutOrder=index
                r={frame=frame,
                    title=label(frame,"",12,THEME.Text,FONT_BOLD,UDim2.fromOffset(8,0),UDim2.new(0.42,-8,1,0)),
                    detail=label(frame,"",12,THEME.Text,FONT,UDim2.new(0.42,0,0,0),UDim2.new(0.34,-3,1,0)),
                    kind=label(frame,"",10,THEME.Muted,FONT,UDim2.new(0.76,0,0,0),UDim2.new(0.24,-8,1,0),rightAlign)}
                historyRows[index]=r
            end
            r.title.Text=item.zone
            r.detail.Text=string.format("Lv %d %s",item.level,item.rarity)
            r.detail.TextColor3=rarityColors[item.rarity] or THEME.Text
            r.kind.Text=item.existing and "Already active" or (item.gen==0 and "Root" or (item.gen and "Gen "..item.gen or "Spawn"))
        end
        for i=#history+1,#historyRows do historyRows[i].frame:Destroy(); historyRows[i]=nil end
        historyNote.Text=#history==0 and "No spawns observed yet" or "Newest first | Last 30 observed spawns"
        historyButton.Text=string.format("Spawn History (%d)",#history)
    end
    local function update()
        local now=math.floor(workspace:GetServerTimeNow())
        local withinHour=now%3600
        local untilSpawn=(withinHour<900 and 900 or (withinHour<2700 and 2700 or 4500))-withinHour
        local list, changed = {}, false
        for model in pairs(candidates) do
            if not model:IsDescendantOf(workspace) then
                candidates[model], seen[model] = nil, nil
            else
                local item=readModel(model)
                if item then
                    if not seen[model] then
                        seen[model]=true
                        item.existing=initialScan
                        table.insert(history,1,item)
                        if #history>30 then table.remove(history) end
                        changed=true
                    end
                    if not (item.p and item.m and item.m>0 and item.p>=item.m) then table.insert(list,item) end
                end
            end
        end
        initialScan=false
        local fieldCount=updateActive(list)
        countdown.Text=clockText(untilSpawn)
        spawnStatus.Text=string.format("%d active  |  %d field%s",#list,fieldCount,fieldCount==1 and "" or "s")
        spawnStatus.TextColor3=#list>0 and THEME.Green or THEME.Muted
        activeButton.Text=string.format("Active Puffshrooms (%d)",#list)
        if changed or #history==0 then updateHistory() end
    end
    -- Do not depend on any particular Workspace folder path. Scan once and track
    -- newly replicated instances thereafter rather than scanning every half second.
    connect(workspace.DescendantAdded, discover)
    connect(workspace.DescendantRemoving, function(object)
        if candidates[object] then candidates[object], seen[object] = nil, nil end
    end)
    task.spawn(function()
        local scan = workspace:GetDescendants()
        for index, object in ipairs(scan) do
            if not gui.Parent then return end
            if object:IsDescendantOf(workspace) then discover(object) end
            if index % 1500 == 0 then task.wait() end
        end
        scan = nil
        while gui.Parent do
            local ok=pcall(update)
            if not ok then spawnStatus.Text="Tracker data unavailable"; spawnStatus.TextColor3=THEME.Muted end
            task.wait(0.5)
        end
    end)
end


-- Read-only Vicious Bee tracker. Sources: ViciousBeeManager, MonsterTypes,
-- MonsterManager, MonsterGui and the two Vicious Bee monster definitions.
do
    local page = addTab("Vicious Bee", 5)
    local panel = makePanel(page)
    local status = heading(panel, "VICIOUS BEE  |  Initial scan...", 0)
    local note = create("TextLabel", {
        LayoutOrder=1, Size=UDim2.new(1,0,0,30), BackgroundTransparency=1,
        Text="Live visible encounters only. Stinger rewards exclude the possible +5 daily bonus.",
        TextColor3=THEME.Muted, TextSize=11, Font=FONT, TextWrapped=true,
        TextXAlignment=Enum.TextXAlignment.Left, Parent=panel
    })
    local empty=heading(panel,"Scanning the world...",2)
    local gold=Color3.fromRGB(255,215,115)
    local candidates, cards = {}, {}
    local initialScanDone=false
    local hpByLevel={1000,3000,6000,10000,15000,21000,27000,34000,41000,50000,58000,68000}
    local function compactName(name)
        return tostring(name or ""):lower():gsub("[^%w]", "")
    end
    local function knownSpike(name)
        local n=compactName(name)
        if n=="viciousbeedormantspike" then return false end
        if n=="giftedviciousbeedormantspike" then return true end
        return nil
    end
    local function knownBoss(name)
        local n=compactName(name)
        if n=="viciousbee" or n=="rogueviciousbee" then return false end
        if n=="giftedviciousbee" or n=="giftedrogueviciousbee" or n=="roguegiftedviciousbee" then return true end
        return nil
    end
    local function validLevel(value)
        local n=tonumber(value)
        if n and n>=1 and n<math.huge and n==math.floor(n) then return n end
        return nil
    end
    local function readLevel(object)
        local n=validLevel(object:GetAttribute("Level")) or validLevel(object:GetAttribute("Lvl"))
        if n then return n end
        local v=object:FindFirstChild("Level") or object:FindFirstChild("Lvl")
        if v and (v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue")) then
            n=validLevel(v.Value)
            if n then return n end
        end
        -- MonsterTypes.Make may leave its Level NumberValue at zero. The
        -- standard MonsterGui uses the exact Lvl from the server's GUI payload.
        local attach=object:FindFirstChild("MonsterGuiAttach",true)
        local row=attach and attach:FindFirstChild("NameRow",true)
        local text=row and row:FindFirstChildWhichIsA("TextLabel",true)
        if text then return validLevel(text.Text:match("[Ll][Vv][Ll]%s*%.?%s*(%d+)")) end
        return nil
    end
    local function reward(level,gifted)
        if not level then return nil end
        if gifted then
            return level<=3 and 6 or level<=6 and 9 or level<=9 and 12 or 15
        end
        return level<=3 and 1 or level<=6 and 2 or level<=9 and 3 or 4
    end
    local function hpLevel(maxHP,gifted)
        if not maxHP or maxHP<=0 then return nil end
        local base=maxHP/(gifted and 2 or 1)
        for i,v in ipairs(hpByLevel) do
            if math.abs(base-v)<0.01 then return i end
        end
        return nil
    end
    local function fmt(n)
        if not n then return "--" end
        local s=tostring(math.floor(n+0.5))
        local formatted=s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
        return formatted
    end
    local function fieldAt(object,pos,zones)
        local field=object:GetAttribute("Field") or object:GetAttribute("FieldName")
        if type(field)=="string" and field~="" then return field end
        if not (pos and zones) then return "Unknown field" end
        local best,dist=nil,math.huge
        for _,zone in ipairs(zones:GetChildren()) do
            -- Use actual live field bounds so future field additions are supported.
            if zone:IsA("BasePart") or zone:IsA("Model") then
                local cf,size
                if zone:IsA("BasePart") then cf,size=zone.CFrame,zone.Size
                elseif zone:IsA("Model") then cf,size=zone:GetBoundingBox() end
                if cf and size then
                    local p=cf:PointToObjectSpace(pos)
                    if math.abs(p.X)<=size.X/2+3 and math.abs(p.Z)<=size.Z/2+3 and math.abs(p.Y)<=size.Y/2+40 then
                        local d=p.X*p.X+p.Z*p.Z+p.Y*p.Y
                        if d<dist then best,dist=zone.Name,d end
                    end
                end
            end
        end
        return best or "Unknown field"
    end
    local function discover(object)
        if object:IsA("BasePart") and knownSpike(object.Name)~=nil then
            candidates[object]="spike"
        elseif object:IsA("Model") and knownBoss(object.Name)~=nil then
            candidates[object]="boss"
        elseif object:IsA("StringValue") and object.Name=="MonsterType" and knownBoss(object.Value)~=nil then
            if object.Parent and object.Parent:IsA("Model") then candidates[object.Parent]="boss" end
        end
    end
    local function readEncounter(object,kind,zones)
        if kind=="spike" then
            local gifted=knownSpike(object.Name)
            if gifted==nil then return nil end
            local flag=object:GetAttribute("Gifted")
            if type(flag)=="boolean" then gifted=flag end
            local level=readLevel(object)
            return {object=object,field=fieldAt(object,object.Position,zones),gifted=gifted,
                level=level,kind=kind,maxHP=level and hpByLevel[math.min(level,#hpByLevel)]*(gifted and 2 or 1),
                reward=reward(level,gifted)}
        end
        local typeValue=object:FindFirstChild("MonsterType")
        local gifted=typeValue and typeValue:IsA("StringValue") and knownBoss(typeValue.Value)
        -- false is a valid non-gifted classification, so avoid truthy fallback.
        if gifted==nil or (not typeValue) or not typeValue:IsA("StringValue") then gifted=knownBoss(object.Name) end
        if gifted==nil then return nil end
        local hum=object:FindFirstChildOfClass("Humanoid")
        -- Require a monster marker (or the exact rogue glow), not a hive pet.
        local glow=object:FindFirstChild("RogueViciousBeeGlow",true)
        if not hum or not ((typeValue and typeValue:IsA("StringValue") and knownBoss(typeValue.Value)~=nil) or glow) then return nil end
        if hum.Health<=0 then return nil end
        local level=readLevel(object)
        local inferred=false
        if not level then level=hpLevel(hum.MaxHealth,gifted); inferred=level~=nil end
        local root=object.PrimaryPart or object:FindFirstChild("HumanoidRootPart")
        local pos=root and root:IsA("BasePart") and root.Position or object:GetPivot().Position
        return {object=object,kind=kind,gifted=gifted,level=level,inferred=inferred,
            field=fieldAt(object,pos,zones),hp=hum.Health,maxHP=hum.MaxHealth,reward=reward(level,gifted)}
    end
    local function label(parent,x,y,w,h,size,color,font,align)
        return create("TextLabel",{Position=UDim2.new(x,8,y,0),Size=UDim2.new(w,-16,0,h),
            BackgroundTransparency=1,Text="",TextSize=size,TextColor3=color,Font=font,
            TextXAlignment=align or Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,Parent=parent})
    end
    local function makeCard()
        local frame=create("Frame",{Size=UDim2.new(1,0,0,104),BackgroundColor3=THEME.Control,BorderSizePixel=0,Parent=panel},5)
        local field=label(frame,0,0,0.72,22,14,THEME.Text,FONT_BOLD)
        local state=label(frame,0.72,0,0.28,22,11,THEME.Green,FONT_BOLD,Enum.TextXAlignment.Right)
        local level=label(frame,0,0.22,1,19,12,THEME.Text,FONT_BOLD)
        local hp=label(frame,0,0.42,1,18,12,THEME.Muted,FONT)
        local bar=create("Frame",{Position=UDim2.new(0,8,0,68),Size=UDim2.new(1,-16,0,6),BackgroundColor3=THEME.Border,BorderSizePixel=0,Parent=frame},3)
        local fill=create("Frame",{Size=UDim2.fromScale(0,1),BackgroundColor3=THEME.Green,BorderSizePixel=0,Parent=bar},3)
        local stingers=label(frame,0,0.76,1,20,12,gold,FONT_BOLD)
        return {frame=frame,field=field,state=state,level=level,hp=hp,fill=fill,stingers=stingers}
    end
    local function updateCard(card,data,order)
        card.frame.LayoutOrder=order
        card.field.Text=data.field
        card.state.Text=data.kind=="spike" and "DORMANT" or "ACTIVE"
        card.state.TextColor3=data.kind=="spike" and THEME.Accent or THEME.Green
        local levelText=data.level and tostring(data.level) or "?"
        if data.inferred then levelText=(data.level==#hpByLevel and "12+" or "~"..levelText) end
        card.level.Text=(data.gifted and "Gifted Vicious Bee" or "Vicious Bee").."  |  Lv. "..levelText
        card.level.TextColor3=data.gifted and gold or THEME.Text
        if data.kind=="spike" then
            card.hp.Text="Not active  |  Expected HP: "..fmt(data.maxHP)
            card.fill.Size=UDim2.fromScale(0,1)
        else
            card.hp.Text="HP: "..fmt(data.hp).." / "..fmt(data.maxHP)
            card.fill.Size=UDim2.fromScale(data.maxHP>0 and math.clamp(data.hp/data.maxHP,0,1) or 0,1)
        end
        card.stingers.Text=data.reward and ("Stingers: "..data.reward.." base  |  +5 daily if eligible") or "Stingers: unknown (level unavailable)"
    end
    local function update()
        local zones=next(candidates) and fieldFolder() or nil
        local list,seen={},{}
        for object,kind in pairs(candidates) do
            if not object:IsDescendantOf(workspace) then candidates[object]=nil
            else
                local data=readEncounter(object,kind,zones)
                if data then table.insert(list,data); seen[object]=true end
            end
        end
        table.sort(list,function(a,b)
            if a.gifted~=b.gifted then return a.gifted end
            if a.kind~=b.kind then return a.kind=="boss" end
            if (a.level or 0)~=(b.level or 0) then return (a.level or 0)>(b.level or 0) end
            return a.field<b.field
        end)
        local active,spikes=0,0
        for i,data in ipairs(list) do
            if data.kind=="spike" then spikes=spikes+1 else active=active+1 end
            local card=cards[data.object]
            if not card then card=makeCard(); cards[data.object]=card end
            updateCard(card,data,i+2)
        end
        for object,card in pairs(cards) do
            if not seen[object] then card.frame:Destroy(); cards[object]=nil end
        end
        status.Text=string.format("VICIOUS BEE  |  %d active  /  %d spikes",active,spikes)
        status.TextColor3=#list>0 and THEME.Green or THEME.Muted
        empty.Visible=#list==0
        empty.Text=initialScanDone and "No visible Vicious Bee or dormant spike" or "Scanning the world..."
    end
    connect(workspace.DescendantAdded,discover)
    connect(workspace.DescendantRemoving,function(object) candidates[object]=nil end)
    task.spawn(function()
        local objects=workspace:GetDescendants()
        for i,object in ipairs(objects) do
            if not gui.Parent then return end
            if object:IsDescendantOf(workspace) then discover(object) end
            if i%1500==0 then task.wait() end
        end
        objects=nil; initialScanDone=true
        while gui.Parent do
            local ok,err=pcall(update)
            if not ok then status.Text="Tracker error - live data unavailable"; status.TextColor3=THEME.Red; warn("[BTH] Vicious tracker:",err) end
            task.wait(0.5)
        end
    end)
end

-- Misc: opt-in, client-side field balloon diagnostics. No gameplay writes.
do
    local page = addTab("Misc", 6)
    local left, right = makeColumns(page)
    heading(left, "VISUAL TOOLS", 1)
    heading(right, "YOUR FIELD BALLOONS", 1)
    local status = infoRow(left, "Balloon overlay: Off", 3)
    local countLabel = infoRow(right, "Active: --", 2)
    local avgLabel = infoRow(right, "Average pollen amp: --", 3)
    local peakLabel = infoRow(right, "Highest pollen amp: --", 4)
    local capLabel = infoRow(right, "At x100 cap: --", 5)
    infoRow(right, "Assigned amp; not actual pollen gain", 6)

    local playerGui = Player:WaitForChild("PlayerGui")
    local labels = {}
    local updateConnection
    local elapsed = 0
    local function removeLabel(model)
        local record = labels[model]
        if not record then return end
        labels[model] = nil
        record.gui:Destroy()
    end
    local function clearLabels()
        for model in pairs(labels) do removeLabel(model) end
    end
    local function resetStats()
        countLabel.Text = "Active: --"
        avgLabel.Text = "Average pollen amp: --"
        peakLabel.Text = "Highest pollen amp: --"
        capLabel.Text = "At x100 cap: --"
    end
    local function makeLabel(model, body)
        local billboard = create("BillboardGui", {
            Name = "BTH_BalloonMultiplier",
            Adornee = body,
            Size = UDim2.fromOffset(120, 40),
            StudsOffsetWorldSpace = Vector3.new(0, body.Size.Y * 0.5 + 2, 0),
            AlwaysOnTop = true,
            MaxDistance = 300,
            LightInfluence = 0,
            ResetOnSpawn = false,
            Parent = playerGui
        })
        local frame = create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = THEME.Background,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            Parent = billboard
        }, 5)
        addStroke(frame)
        local mainText = create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            Font = FONT_BOLD, TextSize = 16,
            TextColor3 = THEME.Text,
            Parent = frame
        })
        local subText = create("TextLabel", {
            Position = UDim2.fromOffset(0, 22),
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Font = FONT, TextSize = 11,
            TextColor3 = THEME.Muted,
            Parent = frame
        })
        local record = {gui = billboard, body = body, main = mainText, sub = subText}
        labels[model] = record
        return record
    end
    local function validMultiplier(value)
        return type(value) == "number" and value >= 1 and value < math.huge
    end
    local function fmt(value)
        if value >= 100000 then return string.format("%.2e", value) end
        return string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", "")
    end
    local function hitCount(raw)
        -- Export: field balloon starts at 1; Electrocute multiplies by 1.5.
        -- Do not claim an exact hit count if a different multiplier is observed.
        local logHits = math.log(raw) / math.log(1.5)
        local hits = math.floor(logHits + 0.5)
        if math.abs(logHits - hits) < 0.0001 then return hits end
        return nil
    end
    local discovered = {}
    local scanAt = 0
    local function scanModels()
        table.clear(discovered)
        for _, model in ipairs(workspace:GetDescendants()) do
            if model:IsA("Model") then
                local kind = model:GetAttribute("ClientMotionKind")
                local body = model:FindFirstChild("BalloonBody")
                if kind == "FieldBalloon" or (body and model:FindFirstChild("PlayerName")) then
                    discovered[model] = true
                end
            end
        end
        scanAt = os.clock() + 2
    end
    local function refresh()
        local balloons = workspace:FindFirstChild("Balloons")
        local folder = balloons and balloons:FindFirstChild("FieldBalloons")
        local seen, candidates = {}, {}
        local count, total, peak, capped, missing, owned, other, unknown = 0, 0, 0, 0, 0, 0, 0, 0
        if os.clock() >= scanAt then scanModels() end
        for model in pairs(discovered) do
            if model:IsDescendantOf(workspace) then candidates[model] = true
            else discovered[model] = nil end
        end
        if folder then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") then candidates[model] = true end
            end
        end
        for model in pairs(candidates) do
            local kind = model:GetAttribute("ClientMotionKind")
            local raw = model:GetAttribute("PollenMultiplier")
            local body = model:FindFirstChild("BalloonBody", true)
            local owner = model:FindFirstChild("PlayerName")
            local inFieldFolder = folder and model:IsDescendantOf(folder)
            local parentName = model.Parent and model.Parent.Name:lower() or ""
            local isField = kind == "FieldBalloon" or (kind == nil and
                (inFieldFolder or parentName == "fieldballoons" or
                    (validMultiplier(raw) and model:FindFirstChild("ZoneName") ~= nil)))
            if isField and body and body:IsA("BasePart") then
                if not owner or not owner:IsA("StringValue") then
                    unknown = unknown + 1
                elseif owner.Value ~= Player.Name then
                    other = other + 1
                else
                    owned = owned + 1
                    if validMultiplier(raw) then
                        seen[model] = true
                        local effective = math.min(raw, 100)
                        local record = labels[model]
                        if record and (record.body ~= body or not record.gui.Parent) then
                            removeLabel(model)
                            record = nil
                        end
                        record = record or makeLabel(model, body)
                        record.gui.StudsOffsetWorldSpace = Vector3.new(0, body.Size.Y * 0.5 + 2, 0)
                        record.main.Text = "x" .. fmt(effective) .. (raw >= 100 and " CAP" or "")
                        record.main.TextColor3 = raw >= 100 and THEME.Green or THEME.Text
                        local hits = hitCount(raw)
                        local detail = hits and (tostring(hits) .. " hits") or "Hits unknown"
                        if raw > 100 then detail = detail .. " | raw x" .. fmt(raw) end
                        record.sub.Text = detail
                        count = count + 1
                        total = total + effective
                        peak = math.max(peak, effective)
                        if raw >= 100 then capped = capped + 1 end
                    else
                        missing = missing + 1
                    end
                end
            end
        end
        for model in pairs(labels) do
            if not seen[model] then removeLabel(model) end
        end
        if owned == 0 then
            status.Text = string.format("No owned field balloons | Other: %d | Unknown: %d", other, unknown)
        elseif missing > 0 then
            status.Text = string.format("On | %d without amp data", missing)
        else
            status.Text = folder and "Balloon overlay: On" or "On | Fallback detection"
        end
        countLabel.Text = string.format("Active: %d / %d", count, owned)
        avgLabel.Text = count > 0 and ("Average pollen amp: x" .. fmt(total / count)) or "Average pollen amp: --"
        peakLabel.Text = count > 0 and ("Highest pollen amp: x" .. fmt(peak)) or "Highest pollen amp: --"
        capLabel.Text = count > 0 and string.format("At x100 cap: %d / %d", capped, count) or "At x100 cap: --"
    end
    local function stop()
        if updateConnection then updateConnection:Disconnect(); updateConnection = nil end
        elapsed = 0
        scanAt = 0
        table.clear(discovered)
        clearLabels()
    end
    local function safeRefresh()
        local ok, err = pcall(refresh)
        if not ok then
            clearLabels()
            resetStats()
            status.Text = "Balloon overlay: Data error"
            warn("[BTH] Balloon overlay:", err)
        end
    end
    makeToggle(left, "Balloon Multipliers", 2, function(enabled)
        stop()
        if not enabled then
            resetStats()
            status.Text = "Balloon overlay: Off"
            return
        end
        safeRefresh()
        updateConnection = RunService.Heartbeat:Connect(function(dt)
            elapsed = elapsed + dt
            if elapsed < 0.15 then return end
            elapsed = 0
            safeRefresh()
        end)
    end)
    -- BillboardGuis live in PlayerGui, so explicitly clear them on hub destruction.
    connect(gui.Destroying, stop)
end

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
    State.farm = false
    farmGeneration += 1
    cancelConversionWorker()
    unlockMovement()
    cleanupTokens()
    for _, c in ipairs(optionConnections) do c:Disconnect() end
    if animationTween then animationTween:Cancel() end
    for _, c in ipairs(connections) do c:Disconnect() end
end)
setStatus("Ready")
print("[BTH Hub v1.6.12] Successfully loaded!")
