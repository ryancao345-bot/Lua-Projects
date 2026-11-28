-- BTH Hub v1.3.2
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
infoRow(homePanel, "BTH Hub v1.3.2", 5)
heading(farmLeft, "FARMING", 1)
local setDigVisual
local digError
setDigVisual = makeToggle(farmLeft, "Auto Dig", 2, function(value)
    State.dig = value
    digError = nil
    if not State.farm then
        modeLabel.Text = value and "Mode: Auto Dig" or "Mode: Idle"
        setStatus(value and "Auto Dig active" or "Ready")
    end
end)
-- Auto Dig is independently enabled. During Auto Farm, pause it outside the field phase.
local digPayload = buffer.fromstring("BSRP\001\000\000")
task.spawn(function()
    while gui.Parent do
        local character = Player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if State.dig and (not State.farm or State.phase == "Farming")
            and humanoid and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") then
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
            else
                digError = nil
            end
        end
        task.wait(0.1)
    end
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
local fieldLabel = infoRow(farmRight, "Field: None", 2)
local pollenLabel = infoRow(farmRight, "Backpack: --", 3)
local cycleLabel = infoRow(farmRight, "Cycles: 0", 4)
local phaseLabel = infoRow(farmRight, "Phase: Idle", 5)
local sourceLabel = infoRow(farmRight, "Stats: Waiting", 6)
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
local setFarmVisual
local farmCycles = 0
local selectedField
-- Collectible visuals are created by CollectiblesAnimator in workspace.Collectibles.
-- Parts are pooled; the CollectibleID, not the part instance alone, identifies a token.
local tokenRecords = {}
local tokenTarget
local tokenGoal
local idlePatch = {zone=nil, target=nil, scanAt=0, checkAt=0, flowers={}, grid={}, deadline=0, fallback=nil, moveAt=0, settledAt=nil}
local tokenStatus = infoRow(farmRight, "Token: --", 7)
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
local tokenScanLabel = infoRow(farmRight, "Detected: --", 8)
local tokenFolders = {}
local nextFolderScan = 0
local fallbackCandidates = {}
local function discoverTokenFolders()
    table.clear(tokenFolders)
    table.clear(fallbackCandidates)
    for _, object in ipairs(workspace:GetDescendants()) do
        local name = object.Name:lower()
        if (object:IsA("Folder") or object:IsA("Model")) and
            (name == "collectibles" or name == "tokens" or name == "collectibletokens" or name == "dupedtokens") then
            tokenFolders[#tokenFolders + 1] = object
        elseif object:IsA("BasePart") and
            (object:GetAttribute("CollectibleID") ~= nil or name:match("^collectible_")) then
            fallbackCandidates[#fallbackCandidates + 1] = object
        end
    end
end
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
local function refreshTokens()
    local now = os.clock()
    if now >= nextFolderScan then
        discoverTokenFolders()
        nextFolderScan = now + 3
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
        if part.Position.Y - record.origin.Y > 0.65 then record.retired = true end
        if espEnabled and tokenVisualPresent(record) then ensureBox(record) else removeBox(record) end
    end
    for _, folder in ipairs(tokenFolders) do
        if folder:IsDescendantOf(workspace) then
            for _, part in ipairs(folder:GetDescendants()) do consider(part, true) end
        end
    end
    for _, part in ipairs(fallbackCandidates) do consider(part, false) end
    local total, fieldCount = 0, 0
    local zone = selectedField and getField(selectedField)
    for part, record in pairs(tokenRecords) do
        if not tokenVisualPresent(record) then
            removeRecord(part)
        elseif liveToken(record) then
            total = total + 1
            if zone and inField(zone, record.origin) then fieldCount = fieldCount + 1 end
        end
    end
    tokenScanLabel.Text = string.format("Detected: %d | Field: %d", total, fieldCount)
end
local setESP = makeToggle(farmLeft, "Token ESP", 5, function(value)
    espEnabled = value
    if not value then
        for _, record in pairs(tokenRecords) do removeBox(record) end
    end
end)
setESP(true)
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
    return liveToken(record) and inField(zone, record.origin)
        and math.abs(record.origin.Y - root.Position.Y) <= 8
end
local function tokenPriority(record)
    return record.name:lower() == "token link" and 1 or 0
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
end
local function refreshIdleFlowers(zone, now)
    if idlePatch.zone == zone and now < idlePatch.scanAt then return end
    if idlePatch.zone ~= zone then clearIdlePatch() end
    idlePatch.zone = zone
    idlePatch.scanAt = now + 2
    table.clear(idlePatch.flowers)
    table.clear(idlePatch.grid)
    local folder = workspace:FindFirstChild("Flowers") or workspace:FindFirstChild("Flowers", true)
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
        if id then
            if zoneID and tonumber(id) ~= zoneID then return end
        elseif not (top and top:IsA("Decal") and math.abs(part.Size.X - 4) < 0.25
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
end
local function flowerFill(entry)
    if not entry or not entry.part.Parent then return 0 end
    -- The server keeps exact pollen separately; replicated height is a visual estimate.
    return entry.part.Size.Y <= 0.06 and 0 or math.clamp(entry.part.Size.Y / 2.5, 0, 1)
end
local function patchFill(entry)
    local total = 0
    -- Score a 3x3 patch rather than a single healthy flower amid depleted tiles.
    for dx = -1, 1 do
        for dz = -1, 1 do
            total = total + flowerFill(idlePatch.grid[(entry.x+dx) .. ":" .. (entry.z+dz)])
        end
    end
    return total / 9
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
local function idleStep(zone, root, now)
    refreshIdleFlowers(zone, now)
    if #idlePatch.flowers == 0 then
        fallbackIdle(zone, root, now)
        return "Roaming (no flower data)"
    end
    idlePatch.fallback = nil
    local target = idlePatch.target
    if target then
        if not target.part.Parent or not inField(zone, target.part.Position) then
            clearIdlePatch()
        elseif horizontalDistance(root.Position, target.part.Position) > 1.5 then
            if now < idlePatch.deadline then
                tokenGoal = target.part.Position
                return "Moving to patch"
            end
            clearIdlePatch()
        else
            tokenGoal = nil
            idlePatch.settledAt = idlePatch.settledAt or now
            if now < idlePatch.checkAt then return "Digging patch" end
            idlePatch.checkAt = now + 0.8
            if flowerFill(target) > 0.20 and patchFill(target) >= 0.42 and now-idlePatch.settledAt < 8 then
                return "Digging patch"
            end
            clearIdlePatch()
        end
    end
    if now < idlePatch.checkAt then tokenGoal = nil; return "Checking patch" end
    idlePatch.checkAt = now + 0.8
    local best, bestScore = nil, -math.huge
    local nearest, nearestDistance = nil, math.huge
    for _, entry in ipairs(idlePatch.flowers) do
        local part = entry.part
        if part.Parent and inField(zone, part.Position) then
            local distance = horizontalDistance(root.Position, part.Position)
            if distance < nearestDistance then nearest, nearestDistance = entry, distance end
            if flowerFill(entry) >= 0.20 and distance >= 5 then
                local fill = patchFill(entry)
                if fill >= 0.18 then
                    local score = fill - math.min(distance, 120)*0.002 + math.random()*0.025
                    if score > bestScore then best, bestScore = entry, score end
                end
            end
        end
    end
    if nearest and nearestDistance <= 3 and flowerFill(nearest) > 0.20 and patchFill(nearest) >= 0.42
        and not idlePatch.settledAt and not best then best = nearest end
    if best then
        idlePatch.target = best
        local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
        local speed = humanoid and math.max(humanoid.WalkSpeed, 4) or 16
        local distance = horizontalDistance(root.Position, best.part.Position)
        idlePatch.deadline = now + math.clamp(distance/speed*2+2, 3, 20)
        tokenGoal = distance > 1.5 and best.part.Position or nil
        return "Moving to patch"
    end
    tokenGoal = nil
    return "Waiting for regrowth"
end
-- Called only from the existing farm controller; native walking/pickup,
-- no touch simulation and no additional server calls.
local function collectStep(zone, root)
    local now = os.clock()
    if tokenTarget then
        local r = tokenTarget.record
        if not eligibleToken(r, zone, root) then
            resetTokenTarget()
        elseif now >= tokenTarget.deadline then
            r.retryAt = now + 3
            resetTokenTarget()
        else
            local distance = horizontalDistance(root.Position, r.origin)
            if distance <= 1.5 then
                tokenGoal = nil
                tokenTarget.arrived = tokenTarget.arrived or now
                if now - tokenTarget.arrived >= 1.4 then
                    r.retryAt = now + 3
                    resetTokenTarget()
                end
            else
                tokenTarget.arrived = nil
                tokenGoal = r.origin
            end
            if tokenTarget then return end
        end
    end
    local best, bestDistance, bestPriority = nil, math.huge, -1
    for _, record in pairs(tokenRecords) do
        if now >= record.retryAt and eligibleToken(record, zone, root) then
            local distance = horizontalDistance(root.Position, record.origin)
            local priority = tokenPriority(record)
            if priority > bestPriority or (priority == bestPriority and distance < bestDistance) then
                best, bestDistance, bestPriority = record, distance, priority
            end
        end
    end
    if best then
        clearIdlePatch()
        local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
        local speed = humanoid and math.max(humanoid.WalkSpeed, 4) or 16
        tokenTarget = {record=best, deadline=now + math.clamp(bestDistance / speed * 2 + 2, 3, 20)}
        tokenGoal = best.origin
        tokenStatus.Text = "Token: " .. best.name
    else
        local activity = idleStep(zone, root, now)
        tokenStatus.Text = "Patch: " .. activity
    end
end
local function cleanupTokens()
    resetTokenTarget()
    clearIdlePatch()
    table.clear(idlePatch.flowers)
    table.clear(idlePatch.grid)
    for part in pairs(tokenRecords) do removeRecord(part) end
    if espFolder.Parent then espFolder:Destroy() end
end

local function farmStatus(phase, message)
    if phase ~= "Farming" then resetTokenTarget(); clearIdlePatch() end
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
                if State.dig and State.phase == "Farming" and tokenGoal then
                    local root = liveRoot()
                    if root then
                        local offset = tokenGoal - root.Position
                        local horizontal = Vector3.new(offset.X, 0, offset.Z)
                        if horizontal.Magnitude > 1.25 then direction = horizontal.Unit end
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
    Size = UDim2.new(1, 0, 0, 35), LayoutOrder = 3,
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

setFarmVisual = makeToggle(farmLeft, "Auto Farm", 4, function(value)
    farmGeneration += 1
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
                                        local quiet = now - math.max(zeroSince, lastBagLinkAt or zeroSince) >= 1.5
                                        if quiet and ((links == 0 and sawBagLink) or (not making and (links == nil or links == 0))) then
                                            break
                                        end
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
                                    elseif requestDone and requestFailure then
                                        error(requestFailure)
                                    elseif os.clock()-lastProgress > 15 then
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
                                    farmStatus("Returning", "Going to " .. name)
                                    if not move(fieldDestination(zone), "Field travel") then return end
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
print("[BTH Hub v1.3.2] Successfully loaded!")
