local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local localPlayer = Players.LocalPlayer
assert(localPlayer, "SeebeeESP must run on the client")

local ESP = {Version = "1.0.0"}
local ESPPlayer = {}
ESP.ESPPlayer = ESPPlayer
ESP.Player = ESPPlayer
local Handle, Group = {}, {}
Handle.__index = Handle
Group.__index = Group
local handles, groups = {}, {}
local connection, gui, worldFolder
local elapsed = 0
local settings = {UpdateRate = 30, ResolveInterval = 0.25}
local modes = {highlight="Highlight", box="Box", ["2desp"]="2D ESP", ["2d"]="2D ESP", text="Text"}
local edges = {{1,2},{1,3},{1,5},{2,4},{2,6},{3,4},{3,7},{4,8},{5,6},{5,7},{6,8},{7,8}}
local signs = {Vector3.new(-1,-1,-1),Vector3.new(-1,-1,1),Vector3.new(-1,1,-1),Vector3.new(-1,1,1),Vector3.new(1,-1,-1),Vector3.new(1,-1,1),Vector3.new(1,1,-1),Vector3.new(1,1,1)}

local function modeOf(value)
    local mode = modes[string.lower(tostring(value or "Highlight")):gsub("%s+", "")]
    assert(mode, "SeebeeESP: invalid mode")
    return mode
end
local function colorOf(value)
    if typeof(value) == "Color3" then return value end
    if type(value) == "table" then
        return Color3.fromRGB(value[1] or value.R or 255, value[2] or value.G or 255, value[3] or value.B or 255)
    end
    return Color3.new(1,1,1)
end
local function configOf(options)
    options = options or {}
    return {
        Mode = modeOf(options.Mode), Color = colorOf(options.Color),
        CustomTXT = tostring(options.CustomTXT or ""), Enable = options.Enable ~= false,
        DynamicUpdate = true, MaxDistance = math.max(0, tonumber(options.MaxDistance) or 1500),
        Thickness = math.clamp(tonumber(options.Thickness) or 1.5, 1, 6),
        TextSize = math.clamp(tonumber(options.TextSize) or 13, 10, 32),
        FillTransparency = math.clamp(tonumber(options.FillTransparency) or 0.8, 0, 1),
        OutlineTransparency = math.clamp(tonumber(options.OutlineTransparency) or 0, 0, 1),
        AlwaysOnTop = options.AlwaysOnTop ~= false,
        IncludeLocalPlayer = options.IncludeLocalPlayer == true,
        TeamCheck = options.TeamCheck == true,
        ShowDistance = options.ShowDistance ~= false,
    }
end
local function splitPath(path)
    if typeof(path) == "Instance" then return path end
    assert(type(path)=="string" and path~="", "SeebeeESP: Path must be a string or Instance")
    local tokens = string.split(path, ".")
    if string.lower(tokens[1]) == "game" then table.remove(tokens,1) end
    if tokens[1] and string.lower(tokens[1]) == "workspace" then table.remove(tokens,1) end
    return tokens
end
local function resolvePath(path)
    if typeof(path)=="Instance" then return path:IsDescendantOf(Workspace) and path or nil end
    local node = Workspace
    for _, name in ipairs(path) do
        node = node:FindFirstChild(name)
        if not node then return nil end
    end
    return node
end
local function valid(target)
    return target and (target:IsA("BasePart") or target:IsA("Model")) and target:IsDescendantOf(Workspace)
end
local function bounds(target)
    if target:IsA("BasePart") then return target.CFrame, target.Size end
    if not target:FindFirstChildWhichIsA("BasePart", true) then return nil end
    return target:GetBoundingBox()
end
local function ensureGui()
    if gui and gui.Parent then return gui end
    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return nil end
    gui = Instance.new("ScreenGui")
    gui.Name = "SeebeeESP_Overlay"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ScreenInsets = Enum.ScreenInsets.None
    gui.DisplayOrder = 100
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui
    return gui
end
local function ensureWorld()
    if not worldFolder or not worldFolder.Parent then
        worldFolder = Instance.new("Folder")
        worldFolder.Name = "SeebeeESP_Visuals"
        worldFolder.Parent = Workspace
    end
    return worldFolder
end
local function makeFrame(parent, color)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.BackgroundColor3 = color
    f.AnchorPoint = Vector2.new(.5,.5)
    f.Parent = parent
    return f
end
function Handle:_clearVisual()
    if self.visual then self.visual:Destroy() end
    self.visual, self.lines, self.stroke = nil, nil, nil
end
function Handle:_hide()
    local v = self.visual
    if v and v.Parent then
        if v:IsA("Highlight") then
            self:_clearVisual()
        elseif v.Visible then
            v.Visible = false
        end
    end
end
function Handle:_makeVisual()
    if self.visual and self.visual.Parent and (self.config.Mode=="Highlight" or self.visual:IsDescendantOf(localPlayer)) then return true end
    self:_clearVisual()
    local c = self.config
    if c.Mode == "Highlight" then
        local h = Instance.new("Highlight")
        h.Name = "SeebeeHighlight"
        h.FillColor, h.OutlineColor = c.Color, c.Color
        h.FillTransparency, h.OutlineTransparency = c.FillTransparency, c.OutlineTransparency
        h.DepthMode = c.AlwaysOnTop and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
        h.Enabled = false
        h.Parent = ensureWorld()
        self.visual = h
    else
        local root = ensureGui()
        if not root then return false end
        if c.Mode == "Text" then
            local t = Instance.new("TextLabel")
            t.BackgroundTransparency = 1
            t.AnchorPoint = Vector2.new(.5,1)
            t.Size = UDim2.fromOffset(240, 32)
            t.Font = Enum.Font.GothamMedium
            t.TextSize, t.TextColor3, t.TextStrokeTransparency = c.TextSize, c.Color, .35
            t.Visible = false
            t.Parent = root
            self.visual = t
        elseif c.Mode == "2D ESP" then
            local f = makeFrame(root,c.Color)
            f.BackgroundTransparency = 1
            f.AnchorPoint = Vector2.zero
            f.Visible = false
            local stroke = Instance.new("UIStroke")
            stroke.Color, stroke.Thickness = c.Color, c.Thickness
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.Parent = f
            self.visual, self.stroke = f, stroke
        else
            local f = makeFrame(root,c.Color)
            f.AnchorPoint = Vector2.zero
            f.Size = UDim2.fromScale(1,1)
            f.BackgroundTransparency = 1
            f.Visible = false
            self.visual, self.lines = f, {}
            for i=1,12 do self.lines[i] = makeFrame(f,c.Color) end
        end
    end
    return true
end
function Handle:_resolve(now)
    if now < self.nextResolve and valid(self.target) then return end
    if now < self.nextResolve and not self.target then return end
    self.nextResolve = now + settings.ResolveInterval
    local target
    if self.resolver then target = self.resolver() else target = resolvePath(self.path) end
    if not valid(target) then target = nil end
    if target ~= self.target then
        self.target = target
        self:_clearVisual()
    end
end
local function projectBounds(camera, cf, size)
    local points = table.create(8)
    local minX,minY,maxX,maxY = math.huge,math.huge,-math.huge,-math.huge
    local half = size * .5
    for i, sign in ipairs(signs) do
        local p = camera:WorldToViewportPoint(cf:PointToWorldSpace(half * sign))
        if p.Z <= .05 then return nil end
        points[i] = Vector2.new(p.X,p.Y)
        minX,minY = math.min(minX,p.X),math.min(minY,p.Y)
        maxX,maxY = math.max(maxX,p.X),math.max(maxY,p.Y)
    end
    local viewport = camera.ViewportSize
    if maxX < 0 or maxY < 0 or minX > viewport.X or minY > viewport.Y then return nil end
    return points,minX,minY,maxX,maxY
end
function Handle:_update(now,camera,origin)
    local c = self.config
    if not c.Enable then self:_hide(); return end
    self:_resolve(now)
    local target = self.target
    if not valid(target) or not camera then self:_hide(); return end
    if self.player then
        local hum = target:FindFirstChildOfClass("Humanoid")
        if self.player.Character ~= target or (hum and hum.Health <= 0) then self:_hide(); return end
        if c.TeamCheck and localPlayer.Team ~= nil and self.player.Team == localPlayer.Team then self:_hide(); return end
    end
    local position = target:IsA("BasePart") and target.Position or target:GetPivot().Position
    local distance = (position - origin).Magnitude
    if c.MaxDistance > 0 and distance > c.MaxDistance then self:_hide(); return end
    if c.Mode == "Highlight" then
        if not self:_makeVisual() then return end
        if self.visual.Adornee ~= target then self.visual.Adornee = target end
        if not self.visual.Enabled then self.visual.Enabled = true end
        return
    end
    local cf,size = bounds(target)
    if not cf or not self:_makeVisual() then self:_hide(); return end
    if c.Mode == "Text" then
        local p,onScreen = camera:WorldToViewportPoint(cf.Position + Vector3.new(0,size.Y*.5+.3,0))
        if not onScreen or p.Z <= 0 then self:_hide(); return end
        local name = c.CustomTXT ~= "" and c.CustomTXT or (self.player and self.player.Name or target.Name)
        local text = c.ShowDistance and string.format("%s [%d studs]",name,math.floor(distance+.5)) or name
        if self.visual.Text ~= text then self.visual.Text = text end
        self.visual.Position = UDim2.fromOffset(p.X,p.Y)
    else
        local points,x1,y1,x2,y2 = projectBounds(camera,cf,size)
        if not points then self:_hide(); return end
        if c.Mode == "2D ESP" then
            self.visual.Position = UDim2.fromOffset(x1,y1)
            self.visual.Size = UDim2.fromOffset(math.max(1,x2-x1),math.max(1,y2-y1))
        else
            for i,edge in ipairs(edges) do
                local a,b = points[edge[1]],points[edge[2]]
                local delta = b-a
                local mid = (a+b)*.5
                local line = self.lines[i]
                line.Position = UDim2.fromOffset(mid.X,mid.Y)
                line.Size = UDim2.fromOffset(math.max(1,delta.Magnitude),c.Thickness)
                line.Rotation = math.deg(math.atan2(delta.Y,delta.X))
            end
        end
    end
    self.visual.Visible = true
end
local function stopIfIdle()
    if next(handles) or next(groups) then return end
    if connection then connection:Disconnect(); connection = nil end
    if gui then gui:Destroy(); gui=nil end
    if worldFolder then worldFolder:Destroy(); worldFolder=nil end
    elapsed=0
end
local function ensureLoop()
    if connection then return end
    connection = RunService.PreRender:Connect(function(dt)
        elapsed += dt
        local interval = 1/settings.UpdateRate
        if elapsed < interval then return end
        elapsed %= interval
        local now = os.clock()
        local camera = Workspace.CurrentCamera
        local character = localPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local origin = root and root.Position or (camera and camera.CFrame.Position or Vector3.zero)
        for handle in pairs(handles) do handle:_update(now,camera,origin) end
    end)
end
local function createHandle(options,resolver,player)
    local self = setmetatable({config=configOf(options),resolver=resolver,player=player,nextResolve=0,Destroyed=false},Handle)
    if not resolver then self.path = splitPath(options.Path) end
    handles[self]=true
    ensureLoop()
    return self
end
function ESP.new(options)
    assert(type(options)=="table", "SeebeeESP.new expects a configuration table")
    return createHandle(options)
end
function Handle:SetMode(mode)
    if self.Destroyed then return self end
    local nextMode=modeOf(mode)
    if self.config.Mode~=nextMode then self.config.Mode=nextMode; self:_clearVisual() end
    return self
end
function Handle:SetColor(color)
    if self.Destroyed then return self end
    self.config.Color=colorOf(color); self:_clearVisual(); return self
end
function Handle:SetEnabled(enabled)
    if self.Destroyed then return self end
    self.config.Enable=enabled==true
    if not enabled then self:_clearVisual() else self.nextResolve=0 end
    return self
end
function Handle:SetText(text)
    self.config.CustomTXT=tostring(text or ""); return self
end
function Handle:SetMaxDistance(distance)
    self.config.MaxDistance=math.max(0,assert(tonumber(distance),"Expected distance")); return self
end
function Handle:SetPath(path)
    assert(not self.resolver,"Cannot replace a player target path")
    if self.Destroyed then return self end
    self.path=splitPath(path); self.target=nil; self.nextResolve=0; self:_clearVisual(); return self
end
function Handle:Destroy()
    if self.Destroyed then return end
    self.Destroyed=true; self:_clearVisual(); self.target=nil; handles[self]=nil; stopIfIdle()
end
function Group:_add(player)
    if self.members[player] or (player==localPlayer and not self.config.IncludeLocalPlayer) then return end
    local h=createHandle(self.config,function() return player.Character end,player)
    self.members[player]=h
    self.characterConnections[player]={
        player.CharacterAdded:Connect(function() h.nextResolve=0 end),
        player.CharacterRemoving:Connect(function() h.target=nil; h.nextResolve=0; h:_clearVisual() end),
    }
end
function Group:_remove(player)
    local listeners=self.characterConnections[player]
    if listeners then for _,c in ipairs(listeners) do c:Disconnect() end end
    self.characterConnections[player]=nil
    local h=self.members[player]
    if h then h:Destroy(); self.members[player]=nil end
end
function ESPPlayer.new(options)
    local self=setmetatable({config=configOf(options),members={},characterConnections={},Destroyed=false},Group)
    groups[self]=true
    self.connections={Players.PlayerAdded:Connect(function(p) self:_add(p) end),Players.PlayerRemoving:Connect(function(p) self:_remove(p) end)}
    for _,p in ipairs(Players:GetPlayers()) do self:_add(p) end
    return self
end
function Group:SetMode(mode)
    self.config.Mode=modeOf(mode)
    for _,h in pairs(self.members) do h:SetMode(mode) end
    return self
end
function Group:SetColor(color)
    self.config.Color=colorOf(color)
    for _,h in pairs(self.members) do h:SetColor(color) end
    return self
end
function Group:SetEnabled(enabled)
    self.config.Enable=enabled==true
    for _,h in pairs(self.members) do h:SetEnabled(enabled) end
    return self
end
function Group:SetText(text)
    self.config.CustomTXT=tostring(text or "")
    for _,h in pairs(self.members) do h:SetText(text) end
    return self
end
function Group:SetMaxDistance(distance)
    self.config.MaxDistance=math.max(0,assert(tonumber(distance),"Expected distance"))
    for _,h in pairs(self.members) do h:SetMaxDistance(distance) end
    return self
end
function Group:Destroy()
    if self.Destroyed then return end
    self.Destroyed=true
    for _,c in ipairs(self.connections) do c:Disconnect() end
    for p in pairs(self.members) do self:_remove(p) end
    groups[self]=nil; stopIfIdle()
end
function ESP.Configure(options)
    options=options or {}
    if options.UpdateRate then settings.UpdateRate=math.clamp(tonumber(options.UpdateRate) or 30,5,60) end
    if options.ResolveInterval then settings.ResolveInterval=math.clamp(tonumber(options.ResolveInterval) or .25,.1,5) end
end
function ESP.DestroyAll()
    for group in pairs(groups) do group:Destroy() end
    for handle in pairs(handles) do handle:Destroy() end
    stopIfIdle()
end
return ESP
