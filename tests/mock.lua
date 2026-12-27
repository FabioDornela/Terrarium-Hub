-- Headless model. No Roblox or executor is started.
local function signal()
    local e={listeners={}}
    function e:Connect(fn)
        local c={fn=fn}
        function c:Disconnect() self.fn=nil end
        table.insert(self.listeners,c)
        return c
    end
    function e:fire(...) for _,c in ipairs(self.listeners) do if c.fn then c.fn(...) end end end
    return e
end
local function pair(x,y) return {X=x,Y=y} end
local Vector2,UDim2,UDim,Color3={new=pair},{fromScale=pair,fromOffset=pair,new=pair},{new=pair},{fromRGB=pair}
local ColorSequence={new=pair}
math.atan2=math.atan2 or function(y,x) return math.atan(y,x) end
local Enum=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k)return k end}) end})
local Instance={}
local objects={}
local children={}
local function add(o,t)
    if t then
        children[t]=children[t] or {}
        table.insert(children[t],o)
    end
end
function Instance.new(kind)
    local v={Visible=true,kind=kind,AbsoluteSize=pair(800,400),CanvasPosition=pair(0,0)}
    for _,k in ipairs({"InputBegan","Destroying","Activated","FocusLost","changed"}) do v[k]=signal() end
    setmetatable(v,{__newindex=function(o,k,t) rawset(o,k,t) if k=="Parent" then add(o,t) end end})
    function v:CaptureFocus() self.focusRequested=true end
    function v:GetPropertyChangedSignal() return self.changed end
    function v:ClearAllChildren() for _,o in ipairs(children[self] or {}) do o.Parent=nil end children[self]=nil end
    function v:Destroy() self.Destroying:fire() self.Parent=nil end
    function v:FindFirstChild(n)
        for _,o in ipairs(children[self] or {}) do if o.Parent==self and o.Name==n then return o end end
    end
    table.insert(objects,v)
    return v
end
local root=Instance.new("PlayerGui")
local us={InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
function us:GetFocusedTextBox() return self.focus end
local svc={UserInputService=us,RunService={Heartbeat=signal()},HttpService={},Players={LocalPlayer={DisplayName="Teste",WaitForChild=function()return root end}}}
local game={GetService=function(_,k) return svc[k] end}
local nObjects=0
local function attached(o)
    while o and o~=root and o.Visible~=false do o=o.Parent end
    return o==root
end
local function named(id)
    for i=#objects,nObjects+1,-1 do
        local o=objects[i]
        if o.Name==id and attached(o) then return o end
    end
    error("Controle ausente / "..id)
end
local function tap(id) named(id).Activated:fire() end
local function run(id) tap("Run_"..id) end
local function find(kind,t)
    for i=#objects,nObjects+1,-1 do
        local o=objects[i]
        if o.kind==kind and o.Text==t and attached(o) then return o end
    end
    error("Controle ausente / "..t)
end
local function click(t) find("TextButton",t).Activated:fire() end

