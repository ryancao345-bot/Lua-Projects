-- Anime Brawlers Hub v2.2 | Standalone client build
-- Existing game commands only; no assumed stop-attack or acknowledgement remote.
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild('PlayerGui', 10)
if not playerGui then error('PlayerGui unavailable') end

local env = (getgenv and getgenv()) or _G
if type(env.ABSHubCleanup) == 'function' then pcall(env.ABSHubCleanup) end
local oldGui = playerGui:FindFirstChild('AnimeBrawlersHub')
if oldGui then oldGui:Destroy() end

local CONFIG = {
    Radius = 30, MinRadius = 10, MaxRadius = 100, RadiusStep = 10,
    MaxVerticalDistance = 20, -- horizontal radius, with a separate height limit
    TargetCheck = 0.15, AttackRefresh = 1, ClickInterval = 0.06,
    RingInterval = 0.05, RingSegments = 64, RetryDelay = 1,
    SummonInterval = 0.1, SummonStopFraction = 0.15, SummonCheck = 0.05,
}
local state = {
    alive = true, farm = false, click = false, summon = false, radius = CONFIG.Radius,
    nextSummon = 0, nextSummonCheck = 0, summonTarget = nil, summonHP = nil,
    summonPeak = nil, summonOrigin = nil, summonInputBusy = false,
    summonConfirmed = false, summonGeneration = nil, targetGeneration = 0,
    target = nil, targetHealth = nil, targetSource = nil, targetDirty = false,
    lastAttack = -math.huge, nextAttack = 0, nextFarm = 0, nextClick = 0,
    nextRing = 0, character = nil, folder = nil, shown = true,
}
local connections = {}
local healthConnection
local cleanup
local function bind(signal, fn)
    local c = signal:Connect(fn)
    connections[#connections + 1] = c
    return c
end
local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function corner(obj, r)
    create('UICorner', {CornerRadius = UDim.new(0, r)}, obj)
end
local function root()
    local char = player.Character
    local part = char and char:FindFirstChild('HumanoidRootPart')
    local hum = char and char:FindFirstChildOfClass('Humanoid')
    if not part or not part:IsA('BasePart') or not part:IsDescendantOf(workspace) then return nil end
    if hum and hum.Health <= 0 then return nil end
    return part
end
local function actionRemote()
    local remotes = RS:FindFirstChild('GameRemotes')
    local remote = remotes and remotes:FindFirstChild('Action')
    if remote and remote:IsA('RemoteEvent') then return remote end
end
local function npcPart(npc)
    if npc:IsA('BasePart') then return npc end
    if not npc:IsA('Model') then return nil end
    local part = npc.PrimaryPart or npc:FindFirstChild('HumanoidRootPart')
    if part and part:IsA('BasePart') then return part end
    return npc:FindFirstChildWhichIsA('BasePart', true)
end
local HEALTH_KEYS = {'Health', 'HP', 'CurrentHealth', 'CurrentHP'}
-- Single health resolver for both acquisition and tracking. Also returns a change signal.
local function health(npc)
    local hum = npc:FindFirstChildOfClass('Humanoid')
    if hum then return hum.Health, hum, hum.HealthChanged end
    for _, key in ipairs(HEALTH_KEYS) do
        local value = npc:GetAttribute(key)
        if type(value) == 'number' then
            return value, 'attribute:' .. key, npc:GetAttributeChangedSignal(key)
        end
    end
    for _, key in ipairs(HEALTH_KEYS) do
        local obj = npc:FindFirstChild(key, true)
        if obj and (obj:IsA('NumberValue') or obj:IsA('IntValue')) then
            return obj.Value, obj, obj:GetPropertyChangedSignal('Value')
        end
    end
    return nil, nil, nil
end
local function candidate(npc, folder, hrp)
    if not npc or npc.Parent ~= folder then return nil end
    local part = npcPart(npc)
    if not part or not part:IsDescendantOf(workspace) then return nil end
    local delta = part.Position - hrp.Position
    if math.abs(delta.Y) > CONFIG.MaxVerticalDistance then return nil end
    local d2 = delta.X * delta.X + delta.Z * delta.Z
    if d2 > state.radius * state.radius then return nil end
    local hp, source, signal = health(npc)
    if hp ~= nil and (hp ~= hp or hp <= 0) then return nil end
    return d2, hp, source, signal
end
local function disconnectHealth()
    if healthConnection then healthConnection:Disconnect(); healthConnection = nil end
end
local function clearTarget()
    state.targetGeneration = state.targetGeneration + 1
    disconnectHealth()
    state.target, state.targetHealth, state.targetSource = nil, nil, nil
    state.targetDirty = false
    state.lastAttack, state.nextAttack = -math.huge, 0
end
local function watchHealth(npc, hp, source, signal)
    disconnectHealth()
    state.targetHealth, state.targetSource = hp, source
    if not signal then return end
    healthConnection = signal:Connect(function()
        if not state.alive or state.target ~= npc then return end
        local value = health(npc)
        local old = state.targetHealth
        state.targetHealth = value
        -- Preserve the death transition even if a recycled model revives before the next tick.
        if (value ~= nil and value <= 0) or (old ~= nil and old <= 0 and value ~= nil and value > 0) then
            state.targetGeneration = state.targetGeneration + 1
            state.targetDirty = true
            state.nextFarm = 0
        end
    end)
end
local function chooseTarget(npc, hp, source, signal)
    clearTarget()
    state.target = npc
    state.targetDirty = true
    watchHealth(npc, hp, source, signal)
end

-- Interface
local C = {
    panel = Color3.fromRGB(21,24,34), button = Color3.fromRGB(37,44,59),
    on = Color3.fromRGB(36,99,102), text = Color3.fromRGB(235,240,255),
    muted = Color3.fromRGB(158,177,207), error = Color3.fromRGB(255,153,140),
}
local gui = create('ScreenGui', {Name='AnimeBrawlersHub', ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, playerGui)
local panel = create('Frame', {Size=UDim2.fromOffset(350,416),
    Position=UDim2.new(.5,-175,.5,-208), BackgroundColor3=C.panel,
    BorderSizePixel=0}, gui)
corner(panel,12)
create('UIStroke', {Color=Color3.fromRGB(64,79,109),Transparency=.35}, panel)
local function label(parent, text, x,y,w,h,size, bold)
    return create('TextLabel', {Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,Text=text,TextColor3=C.muted,TextSize=size,
        Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left},parent)
end
local header = create('Frame',{Name='DragHeader',Position=UDim2.fromOffset(0,0),
    Size=UDim2.new(1,-53,0,44),BackgroundTransparency=1,Active=true},panel)
local title = label(header,'ANIME BRAWLERS HUB  |  V2.2',16,0,275,44,14,true)
title.TextColor3=C.text
local function button(text,x,y,w,h)
    local b=create('TextButton',{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=C.button,TextColor3=C.text,Text=text,TextSize=13,
        Font=Enum.Font.GothamMedium,AutoButtonColor=true,BorderSizePixel=0},panel)
    corner(b,8)
    return b
end
local hideBtn=button('×',307,8,30,28)
local farmBtn=button('Proximity Auto Farm: OFF',15,51,320,38)
local clickBtn=button('Auto Click (DPC): OFF',15,95,320,38)
local minusBtn=button('−',15,139,44,38)
local radiusLabel=label(panel,'Radius: 30 studs',65,139,220,38,13,true)
radiusLabel.TextXAlignment=Enum.TextXAlignment.Center
local plusBtn=button('+',291,139,44,38)
local summonBtn=button('Smart Summon: OFF',15,183,320,38)
local farmStatus=label(panel,'Farm: off',16,228,318,37,12,false)
local clickStatus=label(panel,'Click: off',16,267,318,30,12,false)
local summonStatus=label(panel,'Summon: off',16,300,318,48,12,false)
local hint=label(panel,'Right Ctrl: hide/show  •  Drag title to move',16,355,318,18,10,false)
local unloadBtn=button('Unload Hub',15,380,320,26)
local function setStatus(obj,text,isError)
    local color=isError and C.error or C.muted
    if obj.Text~=text then obj.Text=text end
    if obj.TextColor3~=color then obj.TextColor3=color end
end
local function paintToggle(obj,on,text)
    obj.Text=text..(on and ': ON' or ': OFF')
    obj.BackgroundColor3=on and C.on or C.button
end

-- Radius visualization: a single anchor, reused raycast parameters, inactive when off.
local anchor=create('Part',{Name='ABS_RadiusAnchor',Size=Vector3.new(.2,.2,.2),
    Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,Transparency=1},workspace)
local ring={}
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
local ringCharacter
local ringVisible=false
for i=1,CONFIG.RingSegments do
    ring[i]=create('BoxHandleAdornment',{Name='RadiusSegment_'..i,Adornee=anchor,
        AlwaysOnTop=true,ZIndex=10,Color3=Color3.fromRGB(255,35,45),Transparency=0,
        Visible=false},gui)
end
local function setRingVisible(value)
    if ringVisible==value then return end
    ringVisible=value
    for _,segment in ipairs(ring) do segment.Visible=value end
end
local function ringGeometry()
    local arc=2*math.pi*state.radius/CONFIG.RingSegments
    for i,segment in ipairs(ring) do
        local angle=(i-.5)*2*math.pi/CONFIG.RingSegments
        segment.Size=Vector3.new(arc+.12,.22,.32)
        segment.CFrame=CFrame.new(state.radius*math.cos(angle),0,state.radius*math.sin(angle))
            * CFrame.Angles(0,-angle-math.pi/2,0)
    end
end
ringGeometry()
local function updateRing(now,hrp)
    if not state.farm or not hrp then setRingVisible(false); return end
    if now<state.nextRing then return end
    state.nextRing=now+CONFIG.RingInterval
    if ringCharacter~=player.Character then
        ringCharacter=player.Character
        params.FilterDescendantsInstances={ringCharacter,anchor}
    end
    local p=hrp.Position
    local hit=workspace:Raycast(p+Vector3.new(0,4,0),Vector3.new(0,-35,0),params)
    anchor.CFrame=CFrame.new(p.X,hit and hit.Position.Y+.35 or p.Y-2.5,p.Z)
    setRingVisible(true)
end

-- Smart Summon uses the visible single-summon E shortcut, never an assumed remote.
local function resetSummonTarget()
    state.summonTarget, state.summonHP, state.summonPeak = nil, nil, nil
    state.summonConfirmed, state.summonGeneration = false, nil
end
local function maxHealth(npc)
    local hum = npc:FindFirstChildOfClass('Humanoid')
    if hum and hum.MaxHealth > 0 then return hum.MaxHealth end
    for _, key in ipairs({'MaxHealth','MaxHP','MaximumHealth','MaximumHP'}) do
        local value = npc:GetAttribute(key)
        if type(value)=='number' and value>0 and value<math.huge then return value end
        local obj = npc:FindFirstChild(key,true)
        if obj and (obj:IsA('NumberValue') or obj:IsA('IntValue')) and obj.Value>0 and obj.Value<math.huge then return obj.Value end
    end
end
local function summonInput()
    local press, release = env.keypress or keypress, env.keyrelease or keyrelease
    if type(press)=='function' and type(release)=='function' then
        return function() press(0x45) end, function() release(0x45) end
    end
    local ok, vim = pcall(function() return game:GetService('VirtualInputManager') end)
    if ok and vim then
        return function() vim:SendKeyEvent(true,Enum.KeyCode.E,false,game) end,
            function() vim:SendKeyEvent(false,Enum.KeyCode.E,false,game) end
    end
end
local heldRelease
local function releaseSummonKey()
    if not heldRelease then return true end
    local release = heldRelease
    heldRelease = nil
    return pcall(release)
end
local function stopSummon(message)
    state.summon=false
    resetSummonTarget()
    releaseSummonKey()
    paintToggle(summonBtn,false,'Smart Summon')
    setStatus(summonStatus,message or 'Summon: off',message~=nil)
end
local function sendSummon(now)
    if state.summonInputBusy then return end
    local down,up = summonInput()
    if not down then stopSummon('Summon: E-key input unavailable'); return end
    state.nextSummon=now+CONFIG.SummonInterval
    state.summonInputBusy=true
    local ok,err=pcall(down)
    if not ok then
        pcall(up)
        state.summonInputBusy=false
        stopSummon('Summon: E-key input failed: '..tostring(err)); return
    end
    heldRelease=up
    setStatus(summonStatus,'Summon: E pressed (result unverified)')
    task.delay(.05,function()
        local released,reason=releaseSummonKey()
        state.summonInputBusy=false
        if state.alive and not released then stopSummon('Summon: key release failed: '..tostring(reason)) end
    end)
end
local function summonStep(now,hrp)
    if not state.summon or now<state.nextSummonCheck then return end
    state.nextSummonCheck=now+CONFIG.SummonCheck
    if not hrp or UIS:GetFocusedTextBox() then
        setStatus(summonStatus,'Summon: waiting for character/input'); return
    end
    if not state.summonOrigin then
        stopSummon('Summon: enable beside the summon machine'); return
    end
    if (hrp.Position-state.summonOrigin).Magnitude>10 then
        setStatus(summonStatus,'Summon: paused; moved away from start spot'); return
    end
    if not state.farm then
        if now>=state.nextSummon then sendSummon(now) end
        return
    end
    local target=state.target
    local folder=state.folder
    if not target or not folder or target.Parent~=folder then
        resetSummonTarget()
        setStatus(summonStatus,'Summon: waiting for a live farm target'); return
    end
    local hp=health(target)
    if type(hp)~='number' or hp~=hp or hp==math.huge then
        setStatus(summonStatus,'Summon: paused; enemy HP unavailable'); return
    end
    if hp<=0 then
        resetSummonTarget()
        setStatus(summonStatus,'Summon: waiting for respawn'); return
    end
    -- A new target or a recycled NPC life requires fresh damage confirmation.
    if state.summonTarget~=target or state.summonGeneration~=state.targetGeneration or state.summonHP==nil then
        resetSummonTarget()
        state.summonTarget=target
        state.summonGeneration=state.targetGeneration
        state.summonHP=hp
        state.summonPeak=hp
    end
    state.summonPeak=math.max(state.summonPeak or hp,hp)
    local maximum=maxHealth(target) or state.summonPeak
    if hp<=maximum*CONFIG.SummonStopFraction then
        -- If the NPC heals above 15%, require fresh damage before resuming.
        state.summonConfirmed=false
        state.summonHP=hp
        setStatus(summonStatus,'Summon: paused; enemy HP at/below 15%'); return
    end
    -- Only the first health decrease is required, not damage between every E.
    if not state.summonConfirmed then
        if hp < state.summonHP then
            state.summonConfirmed=true
        else
            state.summonHP=hp
            setStatus(summonStatus,'Summon: waiting for initial combat damage'); return
        end
    end
    state.summonHP=hp
    if now>=state.nextSummon and not state.summonInputBusy then
        sendSummon(now)
    end
end
-- Input and lifetime
bind(summonBtn.Activated,function()
    if state.summon then stopSummon(); return end
    local hrp=root()
    if not hrp then setStatus(summonStatus,'Summon: character unavailable',true); return end
    if state.summonInputBusy then return end
    state.summon=true
    state.summonOrigin=hrp.Position
    state.nextSummon,state.nextSummonCheck=0,0
    resetSummonTarget()
    paintToggle(summonBtn,true,'Smart Summon')
    setStatus(summonStatus,'Summon: starting (stand near machine)')
end)
bind(farmBtn.Activated,function()
    state.farm=not state.farm
    resetSummonTarget()
    clearTarget()
    state.nextFarm,state.nextRing=0,0
    paintToggle(farmBtn,state.farm,'Proximity Auto Farm')
    if not state.farm then
        setRingVisible(false)
        setStatus(farmStatus,'Farm: off (no more target requests)')
    else
        setStatus(farmStatus,'Farm: scanning...')
    end
end)
bind(clickBtn.Activated,function()
    state.click=not state.click
    state.nextClick=0
    paintToggle(clickBtn,state.click,'Auto Click (DPC)')
    setStatus(clickStatus,state.click and 'Click: starting...' or 'Click: off')
end)
local function changeRadius(step)
    state.radius=math.clamp(state.radius+step,CONFIG.MinRadius,CONFIG.MaxRadius)
    radiusLabel.Text='Radius: '..state.radius..' studs'
    ringGeometry()
    state.nextFarm,state.nextRing=0,0
end
bind(minusBtn.Activated,function() changeRadius(-CONFIG.RadiusStep) end)
bind(plusBtn.Activated,function() changeRadius(CONFIG.RadiusStep) end)
local function setShown(show)
    state.shown=show
    panel.Visible=show
end
bind(hideBtn.Activated,function() setShown(false) end)
bind(UIS.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.RightControl then setShown(not state.shown) end
end)
local dragging,dragStart,startPos
bind(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true; dragStart=input.Position; startPos=panel.AbsolutePosition
    end
end)
bind(UIS.InputEnded,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
end)
bind(UIS.InputChanged,function(input)
    if not dragging or input.UserInputType~=Enum.UserInputType.MouseMovement then return end
    local delta=input.Position-dragStart
    local camera=workspace.CurrentCamera
    local viewport=camera and camera.ViewportSize or Vector2.new(1920,1080)
    local size=panel.AbsoluteSize
    panel.Position=UDim2.fromOffset(math.clamp(startPos.X+delta.X,0,math.max(0,viewport.X-size.X)),
        math.clamp(startPos.Y+delta.Y,0,math.max(0,viewport.Y-size.Y-36)))
end)
cleanup=function()
    if not state.alive then return end
    state.alive,state.farm,state.click,state.summon=false,false,false,false
    releaseSummonKey()
    clearTarget()
    for _,connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
    anchor:Destroy()
    gui:Destroy()
    if env.ABSHubCleanup==cleanup then env.ABSHubCleanup=nil end
end
env.ABSHubCleanup=cleanup
bind(unloadBtn.Activated,cleanup)
bind(gui.Destroying,cleanup)

-- Farm engine: hold a valid target, scan only when a replacement is needed.
local function farmStep(now,hrp)
    if not state.farm or now<state.nextFarm then return end
    state.nextFarm=now+CONFIG.TargetCheck
    local folder=workspace:FindFirstChild('LiveNPCs')
    if state.folder~=folder or state.character~=player.Character then
        clearTarget(); state.folder=folder; state.character=player.Character
    end
    if not hrp or not folder then
        clearTarget()
        setStatus(farmStatus,not hrp and 'Farm: waiting for character...' or 'Farm: waiting for LiveNPCs...')
        return
    end
    local d2,hp,source,signal=candidate(state.target,folder,hrp)
    if not d2 then
        clearTarget()
        local best,bestD2,bestHP,bestSource,bestSignal=nil,math.huge,nil,nil,nil
        for _,npc in ipairs(folder:GetChildren()) do
            local distance,value,src,sig=candidate(npc,folder,hrp)
            if distance and distance<bestD2 then
                best,bestD2,bestHP,bestSource,bestSignal=npc,distance,value,src,sig
            end
        end
        if not best then
            setStatus(farmStatus,'Farm: scanning within '..state.radius..' studs...')
            return
        end
        chooseTarget(best,bestHP,bestSource,bestSignal)
        d2,hp=bestD2,bestHP
    elseif source~=state.targetSource then
        watchHealth(state.target,hp,source,signal)
        state.targetDirty=true
    else
        local previous=state.targetHealth
        if previous~=nil and previous<=0 and hp~=nil and hp>0 then
            state.targetGeneration=state.targetGeneration+1
            state.targetDirty=true
        end
        state.targetHealth=hp
    end
    local target=state.target
    if now<state.nextAttack then return end
    if state.targetDirty or now-state.lastAttack>=CONFIG.AttackRefresh then
        local remote=actionRemote()
        if not remote then
            state.nextAttack=now+CONFIG.RetryDelay
            setStatus(farmStatus,'Farm: Action remote unavailable',true)
            return
        end
        local ok,err=pcall(function() remote:FireServer('AttackTarget',target) end)
        if not ok then
            state.nextAttack=now+CONFIG.RetryDelay
            setStatus(farmStatus,'Farm request failed: '..tostring(err),true)
            return
        end
        state.lastAttack=now
        state.targetDirty=false
    end
    -- FireServer has no acknowledgement; the label deliberately reports only the chosen target.
    setStatus(farmStatus,'Target: '..target.Name..' | '..math.floor(math.sqrt(d2))..' studs'
        ..(hp==nil and ' | HP unknown' or ''))
end
local function clickStep(now,hrp)
    if not state.click or now<state.nextClick then return end
    state.nextClick=now+CONFIG.ClickInterval
    if not hrp then setStatus(clickStatus,'Click: waiting for character...'); return end
    local remote=actionRemote()
    if not remote then
        state.nextClick=now+CONFIG.RetryDelay
        setStatus(clickStatus,'Click: Action remote unavailable',true)
        return
    end
    local ok,err=pcall(function() remote:FireServer('DPC') end)
    if not ok then
        state.nextClick=now+CONFIG.RetryDelay
        setStatus(clickStatus,'Click request failed: '..tostring(err),true)
        return
    end
    setStatus(clickStatus,'Click: requests sent (server acceptance unknown)')
end
-- Single scheduler, no catch-up bursts after frame lag. No scanning when disabled.
bind(RunService.Heartbeat,function()
    if not state.alive or (not state.farm and not state.click and not state.summon) then return end
    local now=os.clock()
    local hrp=root()
    if state.farm then
        local ok,err=pcall(farmStep,now,hrp)
        if not ok then
            clearTarget(); state.nextFarm=now+CONFIG.RetryDelay
            setStatus(farmStatus,'Farm error: '..tostring(err),true)
        end
        updateRing(now,hrp)
    end
    if state.click then
        local ok,err=pcall(clickStep,now,hrp)
        if not ok then
            state.nextClick=now+CONFIG.RetryDelay
            setStatus(clickStatus,'Click error: '..tostring(err),true)
        end
    end
    if state.summon then
        local ok,err=pcall(summonStep,now,hrp)
        if not ok then stopSummon('Summon error: '..tostring(err)) end
    end
end)
print('[Anime Brawlers Hub V2.2] Loaded. Right Ctrl to hide/show.')
