do
    local p=Core.new()
    local k=Core.input(p)
    k.capture="one"
    eq(k:down("J"),"bound")
    eq(k:down("J"),nil)
    k:up("J")
    eq(k:down("J"),"run")
    eq(k:down("J"),nil)
    k:up("J")
    eq(k:down("J",true),nil)
    eq(k:down("J",false,true),nil)
    k:up("J")
    k.capture="two"
    eq(k:down("J"),"conflict")
    eq(p.keys.two,nil)
    k.capture="one"
    eq(k:down("Escape"),"cancel")
    eq(p.keys.one,"J")
    k:up("J")
    p.keys.one=nil
    eq(k:down("J"),nil)
    Core.toggle(p.flags,"x") eq(p.flags.x,true)
    Core.toggle(p.flags,"x") eq(p.flags.x,nil)
    eq(Core.restore("invalid"),nil)
    eq(Core.restore({version=5,profiles={a=p}}),nil)
    eq(Core.restore({profiles={}}),nil)
    p.keys.test="F8"
    local saved=Core.restore({profiles={A=p},current="A"})
    eq(saved.profiles.A.keys.test,"F8")
    p.keys.test="Q"
    eq(saved.profiles.A.keys.test,"F8")
    eq(Core.clean({pins={a={x=4,y=-1}}}).pins.a.y,0)
    for _,a in ipairs({{300,200},{640,360},{1920,1080},{412,800}}) do
        local w,h=Core.layout(a[1],a[2],1)
        eq(w<=a[1] and h<=a[2],true)
    end
end

do
    local savedVector=Vector3
    Vector3={zero={x=0,y=0,z=0}}
    local vec={__sub=function(a,b) return {Magnitude=math.abs(a.x-b.x)} end}
    local function pos(x) return setmetatable({x=x},vec) end
    local function obj(t)
        function t:FindFirstChild(k) return self[k] end
        function t:FindFirstChildOfClass(k) return self[k] end
        function t:IsA(k) return self.kind==k end
        return t
    end
    local function actor(x,name)
        return obj({Name=name,kind="Model",HumanoidRootPart={Position=pos(x)},Humanoid={Health=100}})
    end
    local char=actor(0,"Player")
    local player=obj({Character=char,Data=obj({Level=obj({kind="ValueBase",Value=123})})})
    eq(Farm.stat(player,"Level"),123)
    eq(Farm.stat(player,"Beli"),"?")
    local moved,attacked,stopped=0,0,0
    function char.Humanoid:MoveTo(p) moved=p.x end
    function char.Humanoid:Move() stopped=stopped+1 end
    local tool=obj({kind="Tool",Name="Combat",Enabled=true})
    function tool:Activate() attacked=attacked+1 end
    function tool:Deactivate() self.off=true end
    char.Tool=tool
    local npc=actor(30,"Bandit")
    local other=actor(1,"Human")
    local dead=actor(2,"Dead") dead.Humanoid.Health=0
    local enemies={other,dead,npc,actor(40,"Boss")}
    local world=obj({Enemies={GetChildren=function() return enemies end}})
    local people={GetPlayerFromCharacter=function(_,a) return a==other end}
    local f=Farm.new()
    local function tick(t,pause) eq(f:tick(t,player,world,people,pause),nil) end
    f:toggle() f.mob="Bandit" tick(1)
    eq(moved,30) eq(attacked,0) eq(f.mob,"Bandit")
    f:toggle() eq(f.active,false) eq(stopped,1)
    f:toggle() f.mob="Bandit" tick(1)
    char.HumanoidRootPart.Position=pos(27)
    tick(1) eq(attacked,1)
    tick(.1) eq(attacked,1)
    tick(1,true) eq(attacked,1) eq(tool.off,true)
    tick(1) eq(attacked,2)
    npc.Humanoid.Health=0
    tick(1) eq(attacked,2) eq(f.message,"Waiting for respawn")
    npc.Humanoid.Health=100
    tick(1) eq(attacked,3)
    f:toggle() f.mob="Bandit" tick(1) eq(attacked,3)
    f:toggle() f.mob="Bandit" tick(1)
    char.Humanoid.Health=0
    tick(1) eq(f.active,false)
    Vector3=savedVector
end
