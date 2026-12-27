local total=0
local function eq(a,b)
    total=total+1
    assert(a==b,"check "..total..": "..tostring(a).." vs "..tostring(b))
end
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
    eq(#Secrets,40)
    eq(Core.secret(p,40),false)
    p.values.base="2800"
    for i=1,40 do
        eq(Core.secret(p,i),true)
        eq(Planner.level(p),2800+i*5)
        eq(#Secrets[i].guide>8,true)
    end
    Core.secret(p,4)
    eq(Core.count(p),38)
    local c=Core.clean(Core.new())
    for i=1,140 do Planner.step(c) end
    eq(Planner.next(c),"OK")
    eq(Planner.level(c),3000)
    eq(Core.count(p),38)
    local short=Core.new() short.goal=2800
    for i=1,120 do Planner.step(short) end
    eq(Planner.level(short),2800)
    eq(Planner.next(short),"OK")
    local g=Group.new()
    Group.start(g,"Sea")
    g.agents[3].online=false
    Group.tick(g) eq(g.index,1)
    g.agents[3].online=true
    g.agents[2].delay=2
    Group.tick(g) Group.tick(g) eq(g.index,1)
    Group.tick(g) eq(g.index,2)
    for i=1,15 do Group.tick(g) end
    eq(g.keys,2) eq(g.running,false) eq(#g.history,1)
    Group.start(g,"V4")
    g.agents[2].race="Human"
    eq(Group.ready(g),false)
    g.agents[2].race="Rabbit" g.lead=3
    for i=1,10 do Group.tick(g) end
    eq(g.agents[3].training,1)
    eq(g.agents[1].training,nil)
    eq(#g.history,2)
end
