-- BTH Hub v1.6.22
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
infoRow(homePanel, "BTH Hub v1.6.22", 5)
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
-- Manual movement setting with a temporary Auto Farm speed override.
do
    local targetSpeed = 60
    local farmSpeed = 100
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
        if not gui.Parent then return end
        if not enabled and not State.farm then
            releaseSpeed()
            return
        end
        local desiredSpeed = State.farm and farmSpeed or targetSpeed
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
        if math.abs(current - desiredSpeed) > 0.001 then
            appliedSpeed = desiredSpeed
            h.WalkSpeed = desiredSpeed
        end
    end
    local _, requestSpeedBoost = makeToggle(movementPanel, "Speed Boost", 2, function(value)
        enabled = value
        updateSpeed()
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
        BackgroundTransparency = 1, Text = "Manual: 1–100. Auto Farm: 100. Game may limit speed.",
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
-- Bubble-only farming: native Permanent Token Link handles ability tokens.
local bubbleRecords = {}
local bubbleTarget
local movementGoal
local pendingBubbles = {} -- confirmation never blocks movement
local idlePatch = {zone=nil, target=nil, scanAt=0, checkAt=0, flowers={}, grid={}, deadline=0, fallback=nil, moveAt=0, settledAt=nil}
local targetStatus = infoRow(farmRight, "Target: --", 8)
local bubbleScanLabel = infoRow(farmRight, "Bubbles: --", 9)
local bubbleFolders = {}
local nextFolderScan = 0
local function resetBubbleTarget()
    bubbleTarget = nil
    movementGoal = nil
    if targetStatus.Parent then targetStatus.Text = "Target: --" end
end
local function registerBubbleFolder(object)
    if object:IsA("Folder") or object:IsA("Model") then
        local name = object.Name:lower()
        if name == "particles" or name == "bubbles" then bubbleFolders[object] = true end
    end
end
local function discoverBubbleFolders()
    table.clear(bubbleFolders)
    for _, object in ipairs(workspace:GetDescendants()) do registerBubbleFolder(object) end
end
connect(workspace.DescendantAdded, registerBubbleFolder)
connect(workspace.DescendantRemoving, function(object)
    bubbleFolders[object] = nil
end)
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
                            name=name == "bubble" and "Bubble" or "Gold Bubble", retryAt=0}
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
    _, requestGumdrops = makeToggle(farmLeft, "Auto Gumdrops", 6, function(value)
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
-- Scan only bubble containers while farming, not collectible tokens.
task.spawn(function()
    while gui.Parent do
        if State.farm and State.phase == "Farming" then
            local ok, err = pcall(function()
                local now = os.clock()
                if now >= nextFolderScan then
                    discoverBubbleFolders()
                    nextFolderScan = now + 15
                end
                local zone = selectedField and getField(selectedField)
                local count = refreshBubbles(zone)
                bubbleScanLabel.Text = string.format("Bubbles in field: %d", count)
            end)
            if not ok then
                bubbleScanLabel.Text = "Bubble detection error"
                warn("[BTH] Bubble refresh:", err)
            end
        else
            bubbleScanLabel.Text = "Bubbles: --"
        end
        task.wait(0.15)
    end
end)
local function horizontalDistance(a, b)
    local d = a - b
    return Vector3.new(d.X, 0, d.Z).Magnitude
end
-- Restrict targets to our own active field balloons, not other players' balloons.
-- Live CoverageCenter/CoverageRadius are preferred; older exports expose the
-- field balloon body and a default 20-stud capture radius instead.
local coverage = {zone=nil, at=-math.huge, entries={}, count=0}
function coverage.refresh(zone)
    local now = os.clock()
    if coverage.zone == zone and now - coverage.at < 0.08 then return end
    coverage.zone, coverage.at, coverage.count = zone, now, 0
    table.clear(coverage.entries)
    if not zone then return end
    local runtime = workspace:FindFirstChild("Runtime")
    local balloons = runtime and runtime:FindFirstChild("Balloons") or workspace:FindFirstChild("Balloons")
    local folder = balloons and balloons:FindFirstChild("FieldBalloons")
    if not folder then return end
    local idObject = zone:FindFirstChild("ID", true)
    local zoneId = idObject and idObject:IsA("ValueBase") and tonumber(idObject.Value)
        or tonumber(zone:GetAttribute("ID"))
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") then
            local owner = model:FindFirstChild("PlayerName")
            local zoneName = model:FindFirstChild("ZoneName")
            local kind = model:GetAttribute("ClientMotionKind")
            local coverageId = tonumber(model:GetAttribute("CoverageZoneId"))
            local sameZone = zoneName and zoneName:IsA("StringValue") and zoneName.Value == zone.Name
            if zoneId and coverageId then sameZone = zoneId == coverageId end
            if owner and owner:IsA("StringValue") and owner.Value == Player.Name
                and sameZone and (kind == nil or kind == "FieldBalloon") then
                local center = model:GetAttribute("CoverageCenter")
                local radius = model:GetAttribute("CoverageRadius")
                local body = model:FindFirstChild("BalloonBody", true) or model.PrimaryPart
                if typeof(center) ~= "Vector3" and body and body:IsA("BasePart") then center = body.Position end
                if type(radius) ~= "number" then radius = 20 end
                if typeof(center) == "Vector3" and radius > 0 and radius < math.huge then
                    coverage.count += 1
                    table.insert(coverage.entries, {model=model, center=center, radius=radius})
                end
            end
        end
    end
end
function coverage.contains(position, margin)
    for _, entry in ipairs(coverage.entries) do
        if entry.model.Parent and horizontalDistance(position, entry.center) <= math.max(0, entry.radius - (margin or 0)) then
            return true
        end
    end
    return false
end
function coverage.allowed(zone, position, margin)
    coverage.refresh(zone)
    return coverage.count == 0 or coverage.contains(position, margin)
end
function coverage.nearestCenter(zone, position)
    local best, bestDistance = nil, math.huge
    local half = zone.Size * 0.5
    for _, entry in ipairs(coverage.entries) do
        if entry.model.Parent then
            local p = zone.CFrame:PointToObjectSpace(entry.center)
            local target = zone.CFrame:PointToWorldSpace(Vector3.new(
                math.clamp(p.X, -math.max(0, half.X-1), math.max(0, half.X-1)), 0,
                math.clamp(p.Z, -math.max(0, half.Z-1), math.max(0, half.Z-1))))
            local distance = horizontalDistance(position, target)
            if distance < bestDistance and horizontalDistance(target, entry.center) <= math.max(0, entry.radius-2) then
                best, bestDistance = target, distance
            end
        end
    end
    return best
end
local function eligibleBubble(record, zone, root)
    return bubblePresent(record) and inField(zone, record.origin)
        and math.abs(record.origin.Y - root.Position.Y) <= 18
        and coverage.allowed(zone, record.origin, 2)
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
            movementGoal = idlePatch.fallback
            return
        end
        idlePatch.fallback = nil
        idlePatch.moveAt = now + 5
    end
    movementGoal = nil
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
        movementGoal = best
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
        if not coverage.allowed(zone, root.Position, 2) then return false, "Outside own balloon coverage" end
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
                if now<idlePatch.deadline then movementGoal=target.part.Position; return "Moving to fresh patch" end
                clearIdlePatch()
            else
                movementGoal=nil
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
            movementGoal=nil; return "Checking flowers"
        end
        idlePatch.checkAt=now+0.6
        local best,bestFace,bestScore=nil,nil,-math.huge
        local facing=directionIndex(root)
        local nearest=nearestFlower(zone,root.Position)
        -- Stay at a valid current position, including after popping a bubble.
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
        if distance>1.5 then movementGoal=best.part.Position; return "Moving to fresh patch" end
        movementGoal=nil
        if directionIndex(root)~=bestFace then root.CFrame=CFrame.lookAt(root.Position,root.Position+directions[bestFace]) end
        return "Digging fresh patch"
    end
end
-- Bubble movement uses natural proximity pickup. Skip stale visuals and
-- preserve the existing anti-stuck and frame-level arrival behavior.
local BUBBLE_ARRIVAL_RADIUS = 4.0
local function deferFailedBubble(record, now)
    pendingBubbles[record] = nil
    record.failures = (record.failures or 0) + 1
    record.retryAt = record.failures >= 2 and math.huge or now + 12
    if bubbleTarget and bubbleTarget.record == record then resetBubbleTarget() end
end
local function bestBubble(zone, root, now)
    local best, bestDistance = nil, math.huge
    for _, record in pairs(bubbleRecords) do
        if not pendingBubbles[record] and now >= (record.retryAt or 0) and eligibleBubble(record, zone, root) then
            local distance = horizontalDistance(root.Position, record.origin)
            if distance <= BUBBLE_ARRIVAL_RADIUS then
                pendingBubbles[record] = now + 1.4
            elseif distance < bestDistance then
                best, bestDistance = record, distance
            end
        end
    end
    return best, bestDistance
end
local function collectBubbleStep(zone, root, bubbleOnly)
    local now = os.clock()
    coverage.refresh(zone)
    for record, expires in pairs(pendingBubbles) do
        if not bubblePresent(record) then
            pendingBubbles[record] = nil
        elseif now >= expires then
            deferFailedBubble(record, now)
        end
    end
    if bubbleTarget then
        local r = bubbleTarget.record
        if not eligibleBubble(r, zone, root) then
            resetBubbleTarget()
        else
            local distance = horizontalDistance(root.Position, r.origin)
            if distance <= BUBBLE_ARRIVAL_RADIUS then
                pendingBubbles[r] = now + 1.4
                resetBubbleTarget()
            elseif now >= bubbleTarget.deadline then
                deferFailedBubble(r, now)
            elseif distance <= bubbleTarget.bestDistance - 0.6 then
                bubbleTarget.bestDistance = distance
                bubbleTarget.progressAt = now
            elseif now - bubbleTarget.progressAt >= 2 then
                deferFailedBubble(r, now)
            end
        end
    end
    local best, bestDistance = bestBubble(zone, root, now)
    if bubbleTarget and best and best ~= bubbleTarget.record then
        local distance = horizontalDistance(root.Position, bubbleTarget.record.origin)
        if distance - bestDistance >= 5 and bestDistance <= distance * 0.6 then
            resetBubbleTarget()
        end
    end
    if bubbleTarget then
        movementGoal = bubbleTarget.record.origin
        return
    end
    if best then
        clearIdlePatch()
        local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
        local speed = humanoid and math.max(humanoid.WalkSpeed, 4) or 16
        bubbleTarget = {record=best, zone=zone, deadline=now + math.clamp(bestDistance / speed * 2 + 2, 3, 20),
            bestDistance=bestDistance, progressAt=now}
        movementGoal = best.origin
        targetStatus.Text = "Target: " .. best.name
    elseif coverage.count > 0 then
        -- Do not roam for flowers or uncovered bubbles while balloons exist.
        clearIdlePatch()
        if coverage.contains(root.Position, 2) then
            movementGoal = nil
            targetStatus.Text = "Target: Waiting under balloon"
        else
            movementGoal = coverage.nearestCenter(zone, root.Position)
            targetStatus.Text = movementGoal and "Target: Returning under balloon" or "Target: Waiting for coverage"
        end
    elseif not bubbleOnly then
        local activity = idleStep(zone, root, now)
        targetStatus.Text = "Patch: " .. activity
    end
end
local function cleanupBubbles()
    coverage.zone, coverage.at, coverage.count = nil, -math.huge, 0
    table.clear(coverage.entries)
    table.clear(pendingBubbles)
    resetBubbleTarget()
    clearIdlePatch()
    table.clear(idlePatch.flowers)
    table.clear(idlePatch.grid)
    idlePatch.fullScanParts = nil
    table.clear(bubbleRecords)
    table.clear(bubbleFolders)
end

local function farmStatus(phase, message)
    if phase ~= "Farming" then
        table.clear(pendingBubbles)
        table.clear(bubbleRecords)
        resetBubbleTarget()
        clearIdlePatch()
    end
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
                        -- 0.15s farm tick (15 studs at a WalkSpeed of 100).
                        local target = bubbleTarget
                        if target and inField(target.zone, root.Position) and
                            (horizontalDistance(root.Position,target.record.origin) <= BUBBLE_ARRIVAL_RADIUS
                            or not eligibleBubble(target.record,target.zone,root)) then
                            collectBubbleStep(target.zone, root, true)
                        end
                        if movementGoal then
                            local offset = movementGoal - root.Position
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
    table.clear(pendingBubbles)
    resetBubbleTarget()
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

-- Timed conversion is optional and never changes the Enable All switch.
State.timedConversion = {enabled = false, elapsed = 0, interval = 300, hiveWindow = 10}
do
    local timer = State.timedConversion
    local label = infoRow(farmLeft, "Next hive return: Off", 8)
    local cache, loading
    local function loadCache()
        if cache or loading then return end
        loading = true
        task.spawn(function()
            local ok, result = pcall(function()
                local rs = game:GetService("ReplicatedStorage")
                local client = rs:FindFirstChild("Client")
                local systems = client and client:FindFirstChild("Systems")
                local module = systems and systems:FindFirstChild("ClientStatCache")
                if module and module:IsA("ModuleScript") then return require(module) end
            end)
            if ok and type(result) == "table" and type(result.Peek) == "function" then cache = result end
            loading = false
        end)
    end
    -- Only read native hive-balloon data. No field balloon amplifier assumptions.
    function timer.readBalloon()
        local runtime = workspace:FindFirstChild("Runtime")
        local function findModel(root)
            local folder = root and root:FindFirstChild("HiveBalloons")
            return folder and folder:FindFirstChild("HiveBalloon_" .. Player.UserId)
        end
        local model = findModel(runtime and runtime:FindFirstChild("Balloons"))
            or findModel(workspace:FindFirstChild("Balloons"))
        local amount = model and cleanNumber(model:GetAttribute("HiveBalloonPollenExact"))
        if amount ~= nil then return amount end
        if cache then
            local ok, stats = pcall(function() return cache:Peek() end)
            if ok and type(stats) == "table" then
                local balloon = stats.HiveBalloon
                if type(balloon) == "table" then
                    return cleanNumber(balloon.PollenExact) or cleanNumber(balloon.Pollen)
                elseif balloon == nil and not model and type(stats.Totals) == "table" then
                    -- completeHiveBalloon removes both the stat and the visual.
                    -- Require initialized cache and absence of the model; the
                    -- caller still requires stable native idle before departing.
                    return 0
                end
            end
        end
        return nil -- unavailable, not proof of an empty balloon
    end
    -- Native cumulative pollen actually awarded at the hive (not honey balance).
    -- It increases on completed conversion, even if incoming balloons refill the hive.
    function timer.readConverted()
        if not cache then loadCache(); return nil end
        local ok, stats = pcall(function() return cache:Peek() end)
        local totals = ok and type(stats) == "table" and stats.Totals
        local pollen = type(totals) == "table" and totals.Pollen
        return type(pollen) == "table" and cleanNumber(pollen.ConvertedAtHive) or nil
    end
    makeToggle(farmLeft, "Timed Conversion (5 min)", 7, function(value)
        timer.enabled = value
        timer.elapsed = 0
        if value then loadCache() end
    end)
    local displayElapsed = 0
    connect(RunService.Heartbeat, function(dt)
        if not gui.Parent then return end
        if timer.enabled and State.farm and State.dig and State.phase == "Farming" then
            timer.elapsed = math.min(timer.interval, timer.elapsed + dt)
        end
        displayElapsed += dt
        if displayElapsed < 0.25 then return end
        displayElapsed = 0
        if not timer.enabled then
            label.Text = "Next hive return: Off"
        elseif not State.farm then
            label.Text = "Next hive return: Waiting"
        elseif State.phase == "Converting" then
            label.Text = "Next hive return: Converting"
        else
            local left = math.max(0, math.ceil(timer.interval - timer.elapsed))
            label.Text = string.format("Next hive return: %02d:%02d", math.floor(left / 60), left % 60)
        end
    end)
end

setFarmVisual, requestFarm = makeToggle(farmLeft, "Auto Farm", 5, function(value)
    farmGeneration += 1
    State.timedConversion.elapsed = 0
    resetBubbleTarget()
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
                            elseif current >= capacity or (State.timedConversion.enabled and State.timedConversion.elapsed >= State.timedConversion.interval) then
                                statsMissingAt = nil
                                -- Snapshot this setting for the entire conversion cycle.
                                local fullConversion = State.timedConversion.enabled
                                farmStatus("Returning", current >= capacity and "Backpack full - returning to hive" or "5 minutes elapsed - returning to hive")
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
                                -- Timed returns must start conversion even with an empty backpack.
                                local startedConversion = conversionActive() or (not fullConversion and remaining <= 0)
                                local requestDone = startedConversion
                                local requestFailure
                                local watchingConversion = true
                                local zeroSince, lastBagLinkAt, sawBagLink = nil, nil, false
                                local previousLinks
                                local lastHoney
                                local balloonPrevious = fullConversion and State.timedConversion.readBalloon() or nil
                                -- Snapshot the arrival load before asking bees to convert.
                                local arrivalLoad = fullConversion and balloonPrevious ~= nil and (remaining + balloonPrevious) or nil
                                local convertedAtStart = fullConversion and State.timedConversion.readConverted() or nil
                                local convertedPrevious = convertedAtStart
                                local convertedGain = 0
                                local fullConfirmedAt -- only actual cumulative conversion awards
                                local watchdogReported = false
                                local nativeEmptySince
                                local sawMaking = conversionActive()
                                if fullConversion then
                                    print("[BTH] Hive conversion arrival:", "bag", remaining, "balloon", balloonPrevious, "converted total", convertedAtStart)
                                end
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
                                    if honeyValue and lastHoney and honeyValue ~= lastHoney then
                                        lastProgress = now
                                        if fullConversion then startedConversion = true end
                                    end
                                    lastHoney = honeyValue
                                    if pollen ~= nil and previous ~= nil and pollen ~= previous then
                                        lastProgress = now
                                        if pollen < previous then startedConversion = true end
                                    end
                                    if pollen ~= nil then previous = pollen end
                                    if making then startedConversion = true; sawMaking = true end
                                    if fullConversion then
                                        local balloonPollen = State.timedConversion.readBalloon()
                                        if balloonPollen ~= nil and balloonPrevious ~= nil and balloonPollen ~= balloonPrevious then
                                            lastProgress = now
                                            if balloonPollen < balloonPrevious then startedConversion = true end
                                        end
                                        balloonPrevious = balloonPollen
                                        local totalConverted = State.timedConversion.readConverted()
                                        if totalConverted ~= nil then
                                            if convertedPrevious ~= nil and totalConverted > convertedPrevious then
                                                fullConfirmedAt = fullConfirmedAt or now
                                                startedConversion = true
                                                convertedGain += totalConverted - convertedPrevious
                                            end
                                            convertedPrevious = totalConverted
                                        end
                                        -- A generic honey award can come from field effects.
                                        -- Never use it as proof that the hive has paid out.
                                        local bagClear = pollen ~= nil and pollen <= 0 and not (links and links > 0)
                                        -- Completed pollen, not current balloon balance, is the
                                        -- primary goal. New incoming balloons do not raise it.
                                        if bagClear and fullConfirmedAt and arrivalLoad ~= nil and arrivalLoad > 0 and convertedAtStart ~= nil and convertedGain >= arrivalLoad * (1 - 1e-12) then
                                            print("[BTH] Hive conversion complete: arrival target", arrivalLoad, "converted", convertedGain)
                                            setStatus("Arrival pollen converted")
                                            break
                                        end
                                        -- The server destroys an emptied hive balloon and clears its
                                        -- cache entry. Confirm empty and idle over several samples,
                                        -- including when the cumulative stat is stale or rounded.
                                        if bagClear and balloonPollen == 0 and not making and
                                            (sawMaking or fullConfirmedAt or (requestDone and not requestFailure)) then
                                            nativeEmptySince = nativeEmptySince or now
                                            if now - nativeEmptySince >= 1.5 then
                                                print("[BTH] Hive conversion complete: native empty and idle")
                                                setStatus("Hive conversion complete")
                                                break
                                            end
                                        else
                                            nativeEmptySince = nil
                                        end
                                        -- The watchdog is diagnostic only. It must NEVER cause
                                        -- a field return, even after the first genuine payout.
                                        if fullConfirmedAt and not watchdogReported and now - fullConfirmedAt >= State.timedConversion.hiveWindow then
                                            watchdogReported = true
                                            warn("[BTH] Hive conversion still pending after watchdog:", "arrival", arrivalLoad, "converted", convertedGain, "total", totalConverted, "balloon", balloonPollen, "bag", pollen, "making", making)
                                        end
                                        if requestFailure and not fullConfirmedAt and not making then error(requestFailure) end
                                        -- Never leave with unconfirmed pollen just because a timer
                                        -- expired. Report a genuine idle stall instead of hanging.
                                        if not making and not nativeEmptySince and now - lastProgress > 90 then
                                            error("Hive conversion stalled: check balloon and backpack; no confirmed completion")
                                        end
                                        if fullConfirmedAt then
                                            setStatus(watchdogReported and "Waiting for confirmed completion" or "Converting arrival pollen")
                                        elseif sawMaking and arrivalLoad == nil then
                                            setStatus("Converting - arrival balloon data unavailable")
                                        else
                                            setStatus("Waiting for first conversion payout")
                                        end
                                    elseif pollen ~= nil and pollen <= 0 then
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
                                    if not fullConversion then
                                        if startedConversion then
                                            if not zeroSince then setStatus("Converting pollen at hive") end
                                        elseif not zeroSince and requestDone and requestFailure then
                                            error(requestFailure)
                                        elseif not zeroSince and os.clock()-lastProgress > 15 then
                                            error(requestDone and "Honey making did not start" or "Honey command stalled")
                                        end
                                        if os.clock()-lastProgress > 90 then error("Conversion stalled") end
                                    end
                                    task.wait(0.25)
                                end
                                watchingConversion = false
                                if not active() then return end
                                cancelConversionWorker()
                                farmCycles += 1
                                State.timedConversion.elapsed = 0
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
                                collectBubbleStep(zone, liveRoot() or root)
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
                resetBubbleTarget()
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
    return State.dig and State.farm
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

-- Misc: opt-in, read-only honey benchmark. Off pauses; Reset starts a fresh sample.
do
    local page = addTab("Misc", 6)
    local left, right = makeColumns(page)
    heading(left, "BENCHMARK TOOLS", 1)
    heading(right, "HONEY TRACKER", 1)
    local status = infoRow(left, "Tracker: Off", 4)
    infoRow(left, "Off pauses the benchmark", 5)
    local timeLabel = infoRow(right, "Time: 00:00:00", 2)
    local gainLabel = infoRow(right, "Honey gained: 0", 3)
    local rateLabel = infoRow(right, "Honey / hour: --", 4)
    local minuteLabel = infoRow(right, "Honey / min: --", 5)
    local balanceLabel = infoRow(right, "Current honey: --", 6)

    local running = false
    local totalGain, totalTime = 0, 0
    local lastHoney, lastTime, balance
    local updateConnection
    local updateElapsed = 0

    local function readHoney()
        local stats = Player:FindFirstChild("CoreStats")
        local honey = stats and stats:FindFirstChild("Honey")
        if not honey or not honey:IsA("ValueBase") then return nil end
        if type(honey.Value) == "number" then
            local n = honey.Value
            if n >= 0 and n < math.huge then return n end
            return nil
        end
        return cleanNumber(honey.Value)
    end

    local suffixes = {"", "K", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "Oc", "No", "De"}
    local function formatHoney(value)
        local sign = value < 0 and "-" or ""
        local n = math.abs(value)
        if n < 1000 then return sign .. string.format("%.0f", n) end
        local group = math.floor(math.log(n) / math.log(1000))
        if group >= #suffixes then return string.format("%.3e", value) end
        return sign .. string.format("%.2f", n / 1000 ^ group) .. suffixes[group + 1]
    end

    local function render()
        local t = math.floor(totalTime)
        timeLabel.Text = string.format("Time: %02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60)
        gainLabel.Text = "Honey gained: " .. formatHoney(totalGain)
        rateLabel.Text = "Honey / hour: " .. (totalTime > 0 and formatHoney(totalGain / totalTime * 3600) or "--")
        minuteLabel.Text = "Honey / min: " .. (totalTime > 0 and formatHoney(totalGain / totalTime * 60) or "--")
        balanceLabel.Text = "Current honey: " .. (balance ~= nil and formatHoney(balance) or "--")
        gainLabel.TextColor3 = totalGain < 0 and THEME.Red or THEME.Text
    end

    local function sample()
        local now, current = os.clock(), readHoney()
        if current == nil then
            status.Text = "Waiting for honey stat..."
            status.TextColor3 = THEME.Muted
            return
        end
        if lastHoney ~= nil and lastTime ~= nil then
            totalGain = totalGain + current - lastHoney
            totalTime = totalTime + math.max(0, now - lastTime)
        end
        lastHoney, lastTime, balance = current, now, current
        status.Text = "Tracker: Recording"
        status.TextColor3 = THEME.Green
        render()
    end

    local function disconnectUpdate()
        if updateConnection then updateConnection:Disconnect(); updateConnection = nil end
        updateElapsed = 0
    end

    makeToggle(left, "Honey Tracker", 2, function(enabled)
        disconnectUpdate()
        if not enabled then
            if running then sample() end
            running = false
            lastHoney, lastTime = nil, nil
            status.Text = "Tracker: Paused"
            status.TextColor3 = THEME.Muted
            render()
            return
        end
        running = true
        lastHoney, lastTime = nil, nil
        sample()
        updateConnection = RunService.Heartbeat:Connect(function(dt)
            updateElapsed = updateElapsed + dt
            if updateElapsed < 0.5 then return end
            updateElapsed = 0
            sample()
        end)
    end)

    makeButton(left, "Reset", 3, function()
        totalGain, totalTime = 0, 0
        lastHoney, lastTime = nil, nil
        balance = readHoney()
        if running then
            sample()
        else
            status.Text = "Tracker: Off"
            status.TextColor3 = THEME.Muted
        end
        render()
    end)
    connect(gui.Destroying, disconnectUpdate)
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
    cleanupBubbles()
    for _, c in ipairs(optionConnections) do c:Disconnect() end
    if animationTween then animationTween:Cancel() end
    for _, c in ipairs(connections) do c:Disconnect() end
end)
setStatus("Ready")
print("[BTH Hub v1.6.22] Successfully loaded!")
