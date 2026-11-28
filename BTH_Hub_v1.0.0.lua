-- BTH Hub v1.0.0
local Players = game:GetService('Players')
local TweenService = game:GetService('TweenService')
local UIS = game:GetService('UserInputService')
local remote = game:GetService('ReplicatedStorage'):WaitForChild('Shared'):WaitForChild('Network'):WaitForChild('Events'):WaitForChild('ToolCollect')
local parent = Players.LocalPlayer:WaitForChild('PlayerGui')
local old = parent:FindFirstChild('BTHHub')
if old then old:Destroy() end
local function make(class, props, p)
 local o = Instance.new(class)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=p
 return o
end
local function round(o,r) make('UICorner',{CornerRadius=UDim.new(0,r)},o) end
local bg=Color3.fromRGB(22,23,27)
local panel=Color3.fromRGB(31,33,39)
local amber=Color3.fromRGB(250,190,75)
local white=Color3.fromRGB(239,240,244)
local muted=Color3.fromRGB(148,151,164)
local gui=make('ScreenGui',{Name='BTHHub',ResetOnSpawn=false},parent)
local root=make('Frame',{Size=UDim2.fromOffset(450,270),Position=UDim2.new(.5,-225,.5,-135),BackgroundColor3=bg,BorderSizePixel=0,ClipsDescendants=true},gui)
round(root,14)
make('UIStroke',{Color=Color3.fromRGB(60,62,70),Thickness=1},root)
local function label(p,t,x,y,w,h,s,c,b)
 return make('TextLabel',{BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=t,TextSize=s,TextColor3=c,Font=b and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left},p)
end
local function button(p,t,x,y,w,h)
 local o=make('TextButton',{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=panel,Text=t,TextColor3=white,TextSize=14,Font=Enum.Font.GothamBold,AutoButtonColor=false},p);round(o,8);return o
end
local header=make('Frame',{Size=UDim2.new(1,0,0,52),BackgroundTransparency=1,Active=true},root)
label(header,'BTH',16,8,48,24,21,amber,true)
label(header,'/  Beyond the Hive',65,8,235,24,15,white,true)
label(header,'v1.0.0',17,31,100,15,10,muted,false)
local mini=button(header,'−',368,12,30,28)
local close=button(header,'×',406,12,30,28)
local body=make('Frame',{Position=UDim2.fromOffset(0,52),Size=UDim2.fromOffset(450,218),BackgroundTransparency=1},root)
local side=make('Frame',{Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(104,164),BackgroundColor3=panel},body);round(side,10)
label(side,'FEATURES',12,9,90,20,10,muted,true)
local tab=button(side,'Farming',8,34,88,34);tab.BackgroundColor3=Color3.fromRGB(65,52,32);tab.TextColor3=amber
label(body,'Farming',132,8,290,26,20,white,true)
label(body,'Collection automation',132,36,290,20,12,muted,false)
local tile=make('Frame',{Position=UDim2.fromOffset(132,68),Size=UDim2.fromOffset(304,78),BackgroundColor3=panel},body);round(tile,10)
label(tile,'Auto Dig',14,12,190,22,15,white,true)
label(tile,'Automatically use your tool',14,39,220,20,11,muted,false)
local toggle=button(tile,'',244,24,46,26);round(toggle,13)
local knob=make('Frame',{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(20,20),BackgroundColor3=white,BorderSizePixel=0},toggle);round(knob,10)
local status=label(body,'●  Idle',16,181,420,26,12,muted,false)
local enabled=false
local generation=0
local interval=.1
local function update()
 TweenService:Create(toggle,TweenInfo.new(.16),{BackgroundColor3=enabled and amber or Color3.fromRGB(65,68,78)}):Play()
 TweenService:Create(knob,TweenInfo.new(.16),{Position=UDim2.fromOffset(enabled and 23 or 3,3)}):Play()
 status.Text=enabled and '●  Auto Dig active' or '●  Idle'
 status.TextColor3=enabled and amber or muted
end
local function stop() enabled=false;generation+=1 end
toggle.Activated:Connect(function()
 if enabled then stop();update();return end
 enabled=true;generation+=1;local id=generation;update()
 task.spawn(function()
  while enabled and generation==id and gui.Parent do
   local ok,err=pcall(function() remote:FireServer(buffer.fromstring('BSRP\001\000\000')) end)
   if not ok then stop();update();status.Text='●  Collection error';warn(err);break end
   task.wait(interval)
  end
 end)
end)
local minimized=false
mini.Activated:Connect(function() minimized=not minimized;body.Visible=not minimized;root.Size=UDim2.fromOffset(450,minimized and 52 or 270);mini.Text=minimized and '+' or '−' end)
local dragging=false;local start;local pos;local connections={}
header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true;start=i.Position;pos=root.Position end end)
connections[1]=UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-start;root.Position=UDim2.new(pos.X.Scale,pos.X.Offset+d.X,pos.Y.Scale,pos.Y.Offset+d.Y) end end)
connections[2]=UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
gui.Destroying:Connect(function() stop();for _,c in ipairs(connections) do c:Disconnect() end end)
close.Activated:Connect(function() gui:Destroy() end)
update()
