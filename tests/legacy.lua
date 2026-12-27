-- Test fixtures only. Never part of the client.
local P=setmetatable({},{__index=Planner})
local Planner=P
function P.next(p)
    if P.value(p,"base")<2800 then return "base",2800 end
    if p.goal==3000 then
        for i=1,40 do if not p.done["s"..i] then return "s"..i,Secrets[i].name end end
    end
    for _,path in ipairs(P.paths) do
        local id=P.status(p,path)
        if id~="Complete" then return path[1],id end
    end
    return "OK","Complete"
end
-- Pure planning sandbox. Never writes to the user's profile.
function P.step(copy)
    local id,target=P.next(copy)
    if id=="base" then copy.values.base=tostring(math.min(2800,P.value(copy,"base")+100))
    elseif id:match("^s%d+$") then Core.secret(copy,tonumber(id:sub(2)))
    elseif id~="OK" then
        for _,path in ipairs(P.paths) do
            if path[1]==id then
                for i=2,#path do
                    local r=path[i]
                    if r[1]==target then
                        if type(r[2])=="number" then copy.values[target]=tostring(r[2])
                        else copy.done[target]=true end
                        break
                    end
                end
            end
        end
    end
    return id,target
end

local p=Core.new()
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