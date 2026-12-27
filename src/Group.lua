-- Three local agents. Logical clock, no remote calls.
local G={}
local routes={V4={"Preparação","Templo","Portas","Trial individual","Relógio","Treino","Fim"},
    Sea={"Encontro","Entrada","Cópias","Portal","Chave 1","Chave 2","Escolha","Chefe","Recompensas","Fim"}}
function G.new()
    local g={agents={},lead=1,kind="Sea",index=1,clock=0,history={},running=false,keys=0}
    for i,race in ipairs({"Human","Rabbit","Shark"}) do
        g.agents[i]={name="Agente "..i,race=race,online=true,ready=true,server="Local",step=1,updated=0,delay=0}
    end
    return g
end
function G.stage(g) return routes[g.kind][g.index] end
function G.ready(g)
    local races={}
    for _,a in ipairs(g.agents) do
        if not a.online or not a.ready or a.server~=g.agents[g.lead].server then return false,a.name end
        if g.kind=="V4" and races[a.race] then return false,"Raças repetidas" end
        races[a.race]=true
    end
    return true
end
function G.start(g,kind)
    g.kind=kind
    g.index,g.keys,g.running=1,0,true
    for _,a in ipairs(g.agents) do a.step=1 a.updated=g.clock end
end
function G.tick(g)
    if not g.running then return "Pausa" end
    g.clock=g.clock+1
    local ok,why=G.ready(g)
    if not ok then return "Aguardar • "..why end
    local sync=true
    for _,a in ipairs(g.agents) do
        if a.delay>0 then a.delay=a.delay-1 sync=false
        else a.step=g.index+1 a.updated=g.clock end
    end
    if not sync then return "Sincronizando" end
    if G.stage(g)=="Escolha" and g.leave then g.index=g.index+1 end
    g.index=g.index+1
    local s=G.stage(g)
    if s=="Chave 1" then g.keys=1 elseif s=="Chave 2" then g.keys=2 end
    if s=="Treino" then
        local a=g.agents[g.lead]
        a.training=(a.training or 0)+1
    end
    if s=="Fim" then
        g.running=false
        table.insert(g.history,1,g.kind.." • "..g.agents[g.lead].name.." • "..g.clock)
        if #g.history>12 then table.remove(g.history) end
    end
    return s
end
return G

