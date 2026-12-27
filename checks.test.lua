-- Farol 1.1 | local planner | no external downloads
local Core = (function()
local C={}
function C.new()
    return {keys={},pins={},values={},done={},flags={},scale=1,alpha=0.05,mode=2,goal=3000,lang="pt",theme=1}
end
function C.defaults()
    return {version=1,current="Principal",profiles={Principal=C.new(),["Secundário"]=C.new()}}
end
function C.clean(raw)
    if type(raw)~="table" then return nil end
    local p=C.new()
    local seen={}
    for _,field in ipairs({"keys","pins","values","done","flags"}) do
        local data=raw[field]
        if type(data)=="table" then
            for id,v in pairs(data) do
                if type(id)=="string" and #id<=120 then
                    if field=="keys" then
                        if type(v)=="string" and #v<40 and v:match("^%w+$") and v~="Escape" and not seen[v] then
                            p.keys[id]=v
                            seen[v]=true
                        end
                    elseif field=="pins" then
                        if type(v)=="table" and type(v.x)=="number" and type(v.y)=="number" then
                            p.pins[id]={x=math.max(0,math.min(1,v.x)),y=math.max(0,math.min(1,v.y))}
                        end
                    elseif field=="values" then
                        if type(v)=="string" and #v<256 then p.values[id]=v end
                    elseif v==true then p[field][id]=true end
                end
            end
        end
    end
    for k,range in pairs({scale={0.65,1},alpha={0,0.65},mode={1,3},theme={1,3}}) do
        local n=tonumber(raw[k])
        if n and n>=range[1] and n<=range[2] then p[k]=k=="mode" and math.floor(n) or n end
    end
    p.lang=raw.lang=="en" and "en" or "pt"
    p.goal=raw.goal==2800 and 2800 or 3000
    return p
end
function C.restore(raw)
    if type(raw)~="table" or type(raw.profiles)~="table" or (raw.version or 1)~=1 then return nil end
    local d={profiles={},version=1}
    for name,v in pairs(raw.profiles) do
        if type(name)=="string" and name:find("%S") and #name<=48 then d.profiles[name]=C.clean(v) end
    end
    d.current=d.profiles[raw.current] and raw.current or next(d.profiles)
    if d.current then return d end
end
function C.input(p)
    local k={held={},p=p}
    function k:down(key,typing,blocked)
        if typing or self.held[key] or key=="Unknown" then return end
        self.held[key]=true
        if self.capture then
            local id=self.capture
            self.capture=nil
            if key=="Escape" then return "cancel" end
            for other,v in pairs(self.p.keys) do
                if key==v and other~=id then return "conflict",other end
            end
            self.p.keys[id]=key
            return "bound",id
        end
        if not blocked then
            for id,v in pairs(self.p.keys) do if v==key then return "run",id end end
        end
    end
    function k:up(key) self.held[key]=nil end
    return k
end
function C.toggle(map,id) map[id]=not map[id] or nil end
function C.count(p)
    local n=0
    for i=1,39 do if p.done["s"..i] then n=n+1 end end
    if n==39 and p.done.s40 then n=n+1 end
    return n
end
function C.secret(p,i)
    if i==40 and not p.done.s40 and (C.count(p)<39 or (tonumber(p.values.base) or 0)<2800) then return false end
    C.toggle(p.done,"s"..i)
    if i<40 and not p.done["s"..i] then p.done.s40=nil end
    return true
end
function C.layout(w,h,scale)
    return math.min(w,math.max(math.min(w,310),math.min(860,w-12)*scale)),
           math.min(h,math.max(math.min(h,230),math.min(640,h-12)*scale))
end
return C
end)()
local Secrets = (function()
-- Source and review date apply to every entry. Order matters for the final portal.
local secrets = {
    {island="Middle Town",name="Early Access",guide="Janus disponível. Pegue a chave perto do Aura Editor, abra a porta e retorne."},
    {island="Middle Town",name="Look out Duty",guide="Capitão disponível. Memorize as cores das velas por quatro rodadas."},
    {island="Middle Town",name="X Marks the Spot",guide="Junte o mapa, escave o tesouro e derrote os esqueletos."},
    {island="Jungle",name="Zipline Repair",guide="Prenda o gancho na plataforma e mire na margem oposta."},
    {island="Jungle",name="The Thieving Monkey",guide="Quando surgirem pegadas, siga a trilha do macaco."},
    {island="Jungle",name="Awakened Gorilla King",guide="Evento das bananas. Procure a bananeira grande e enfrente o chefe."},
    {island="Pirate Village",name="Free the Windmill",guide="Com Air Jump, solte as cinco cordas do moinho."},
    {island="Pirate Village",name="Tavern Brawl",guide="Quando começar a briga, derrote os três piratas na taverna."},
    {island="Pirate Village",name="Awakened Chef",guide="Evento do chef. Abasteça o caldeirão no andar superior e vença o chefe."},
    {island="Desert",name="Save Hasan",guide="Entre com areia escura, fale com Hasan e derrote quatro esqueletos. Volte a Hasan."},
    {island="Desert",name="Clean the Runes",guide="Limpe os oito monólitos com ataques básicos."},
    {island="Desert",name="Prickly Harvest",guide="Aceite a tarefa do mercador e colete dez pétalas nos cactos."},
    {island="Frozen Village",name="Breaking the Ice",guide="Quebre o gelo na caverna."},
    {island="Frozen Village",name="Build A Snowman",guide="Durante a nevasca, role e junte três bolas de neve."},
    {island="Frozen Village",name="Awakened Yeti",guide="Evento de energia escura. Destrua três blocos verdes e vença o Yeti."},
    {island="Marine Fortress",name="Raise the Flag",guide="Com Air Jump, entregue a corda a Parlus e complete o desafio."},
    {island="Marine Fortress",name="Pirate Raid",guide="Após o alerta, defenda o forte da frota."},
    {island="Marine Fortress",name="Awakened Vice Admiral",guide="Sob fogo dos canhões, destrua o topo do edifício central e vença o chefe."},
    {island="Lower Skylands",name="Missing Lightning Bolt",guide="Fale com o cientista e devolva o raio coletado no alto."},
    {island="Lower Skylands",name="Return the Treasure",guide="Durante a invasão, entre no castelo e recupere o tesouro."},
    {island="Lower Skylands",name="Unexpected Guest",guide="Acerte a nuvem amarela três vezes. Vença os inimigos e abra o baú."},
    {island="Prison",name="Prison Break",guide="Fale com os três fugitivos e derrote cada um."},
    {island="Prison",name="Mysterious Key",guide="Pegue a chave na varanda e abra o portão superior."},
    {island="Prison",name="Awakened Warden",guide="No evento da cela, acione as alavancas e vença o chefe."},
    {island="Colosseum",name="Gladiatorial Combat",guide="Peça o desafio ao imperador e complete três ondas."},
    {island="Colosseum",name="Previous Champions",guide="Comece no NPC de missões e ative quatro estátuas com as armas correspondentes."},
    {island="Colosseum",name="Crowded Colosseum",guide="Com arquibancadas cheias, atire em vinte alvos em noventa segundos."},
    {island="Magma Village",name="Magma Nest",guide="Ataque o gêiser no centro do lago de lava."},
    {island="Magma Village",name="Magma Ore Extraction",guide="Ao ouvir a perfuração, desça à mina, evite luzes e destrua a broca."},
    {island="Magma Village",name="Awakened Magma General",guide="Durante o tremor, quebre cinco gêiseres e vença o chefe."},
    {island="Underwater City",name="Ride the Bubble",guide="Entre na bolha branca ascendente."},
    {island="Underwater City",name="Scattered Light",guide="Desvie a luz pelos cristais até atingir a areia escura."},
    {island="Underwater City",name="Awakened Fishman Lord",guide="No evento, procure a pérola negra nas conchas e enfrente o chefe."},
    {island="Upper Skylands",name="The Old Temple",guide="Aceite a missão do segundo NPC, feche o circuito e devolva a relíquia."},
    {island="Upper Skylands",name="Awakened Sky Warlord",guide="Durante a tempestade, ataque as nuvens escuras e vença o chefe."},
    {island="Upper Skylands",name="Awakened Lightning God",guide="Quando o sino brilhar, siga os símbolos das armas e enfrente o chefe."},
    {island="Fountain City",name="Pipe Repairs",guide="Realinhe os canos da fonte com golpes básicos."},
    {island="Fountain City",name="Sewer Gang",guide="Abra o bueiro e limpe três salas até derrotar o chefe."},
    {island="Fountain City",name="Awakened Cyborg",guide="Durante o evento magnético, repare a fiação e enfrente o chefe."},
    {island="Middle Town",name="Portal final • relato da comunidade",guide="Após 39 segredos e nível 2995, selecione sem viajar os dois inícios, pirata e marinha, depois de Jungle até Fountain na ordem da lista. Confirme no jogo."},
}
for i,v in ipairs(secrets) do
    v.source = i==40 and "https://www.reddit.com/r/bloxfruits/comments/1wne5ni/" or "https://www.gamersberg.com/blox-fruits/wiki/puzzles/island-secrets"
    v.reviewed="2026-12-27"
    v.reward=5
end
return secrets
end)()
local Planner = (function()
local P={}
P.paths={
 {"Godhuman",{"Dark Step",400},{"Electric",400},{"Water Kung Fu",400},{"Dragon Breath",400},
 {"Superhuman",400,"300 nos quatro estilos básicos"},{"Death Step",400,"Library Key"},
 {"Electric Claw",400,"Previous Hero"},{"Sharkman Karate",400,"Water Key"},{"Dragon Talon",400,"Fire Essence"},
 {"Fish Tail",20},{"Magma Ore",20},{"Dragon Scale",10},{"Mystic Droplet",10},
 {"Beli",5000000},{"Fragments",5000},{"Godhuman obtido"}},
 {"CDK",{"Level",2200},{"Yama",350,"Elite Pirates / Player Hunters"},{"Tushita",350,"Longma e enigma das tochas"},
 {"Dock Legend"},{"Sense of Duty"},{"Soulless","", "Cake Queen"},{"Pain and Suffering"},{"Haze of Misery"},
 {"Fear the Reaper","","Soul Reaper"},{"Cursed Skeleton Boss"},{"CDK obtida"}},
 {"Skull Guitar",{"Level",2300},{"Haunted Castle • Lua cheia"},{"Zombies"},{"Placas do cemitério"},{"Ghost"},
 {"Troféus e jardim"},{"Pisos e tubos"},{"Bones",500},{"Ectoplasm",250},{"Dark Fragment",1},{"Fragments",5000},{"Skull Guitar obtida"}},
 {"Race V4",{"Race V3"},{"rip_indra"},{"Mirror Fractal"},{"Temple of Time"},{"Blue Gear"},{"Alavanca"},
 {"Lua cheia e três raças"},{"Primeira Trial"},{"Ancient Clock"},{"V4 obtida"}}
}
function P.value(p,key)
    local n=tonumber(p.values[key]) or 0
    return math.max(0,math.min(1e12,math.floor(n)))
end
function P.level(p) return math.min(2800,P.value(p,"base"))+Core.count(p)*5 end
function P.check(p,r)
    if type(r[2])=="number" then
        local n=r[1]=="Level" and P.level(p) or P.value(p,r[1])
        return n>=r[2],math.max(0,r[2]-n)
    end
    return p.done[r[1]]==true
end
function P.status(p,path)
    local complete=0
    local first
    for i=2,#path do
        if P.check(p,path[i]) then complete=complete+1
        elseif not first then first=path[i][1] end
    end
    if P.check(p,path[#path]) then return "Concluído",#path-1 end
    return first,complete
end
function P.next(p)
    if P.value(p,"base")<2800 then return "base",2800 end
    if p.goal==3000 then
        for i=1,40 do if not p.done["s"..i] then return "s"..i,Secrets[i].name end end
    end
    for _,path in ipairs(P.paths) do
        local id=P.status(p,path)
        if id~="Concluído" then return path[1],id end
    end
    return "OK","Concluído"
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
return P
end)()
local Group = (function()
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
end)()
local Report = (function()
-- Local diagnostics only. Never read the clipboard, raw logs or free-form fields.
local R={}
function R.new()
    return {time=0,nextAt=600,actions=0,errors=0,events={},stats={},reports=0}
end
function R.event(r,code)
    table.insert(r.events,math.floor(r.time).."s "..code)
    if #r.events>40 then table.remove(r.events,1) end
end
function R.sample(r,metrics)
    for _,k in ipairs({"fps","ping","mem"}) do
        local n=metrics[k]
        if type(n)=="number" then
            local s=r.stats[k] or {min=n,max=n,total=0,count=0}
            s.min=math.min(s.min,n)
            s.max=math.max(s.max,n)
            s.total=s.total+n
            s.count=s.count+1
            r.stats[k]=s
        end
    end
end
function R.advance(r,dt,paused)
    r.time=r.time+dt
    if paused then r.nextAt=r.time+600 return false end
    if r.time<r.nextAt then return false end
    r.nextAt=r.nextAt+600*(1+math.floor((r.time-r.nextAt)/600))
    return true
end
function R.copy(text,options)
    for _,item in ipairs(options) do
        if type(item[2])=="function" then
            local ok,v=pcall(item[2],text)
            if ok and v~=false then return item[1] end
        end
    end
end
function R.format(r,p,g,sim,env)
    local lines={"FAROL 1.1 | DIAGNÓSTICO LOCAL","Sessão "..math.floor(r.time).."s • relatório "..(r.reports+1).." • "..env.reason}
    local function line(s) lines[#lines+1]=s end
    line("Ambiente "..env.runtime.." | toque "..tostring(env.touch).." | teclado "..tostring(env.keyboard))
    line("Tela "..env.width.."x"..env.height.." | página "..env.page.." | visível "..tostring(env.visible))
    line("Dados "..env.storage.." | conexões "..env.connections.." | modo "..p.mode.." | escala "..p.scale)
    line("Comandos "..r.actions.." | erros capturados "..r.errors)
    line("Mínimo / média / máximo desde o início ou troca de perfil")
    for _,k in ipairs({"fps","ping","mem"}) do
        local s=r.stats[k]
        local label=({fps="Heartbeat Hz",ping="Ping ms",mem="Lua MB"})[k]
        line(label.."   "..(s and (s.min.." / "..math.floor(s.total/s.count+.5).." / "..s.max.." ("..s.count..")") or "sem amostras"))
    end
    local n=Core.count(p)
    local id,target=Planner.next(p)
    line("REGISTRO MANUAL | meta "..p.goal.." | nível estimado "..Planner.level(p).." | segredos "..n.."/40")
    line("Próximo "..id.." / "..target)
    local pending={}
    for i=1,40 do if not p.done["s"..i] then pending[#pending+1]=i end end
    line("Segredos pendentes por número: "..table.concat(pending,", "))
    for _,path in ipairs(Planner.paths) do
        local first,count=Planner.status(p,path)
        line(path[1].."   "..count.."/"..(#path-1).." | "..first)
        if count<#path-1 then
            local missing={}
            for j=2,#path do
                local ok,left=Planner.check(p,path[j])
                if not ok then missing[#missing+1]=path[j][1]..(left and " ("..left..")" or "") end
            end
            line("Falta: "..table.concat(missing,", "))
        end
    end
    line("SIMULAÇÃO | Kaitun "..(sim and ("nível "..Planner.level(sim)) or "sem cópia"))
    line(g.kind.." | "..Group.stage(g).." | ativo "..tostring(g.running).." | prioridade "..g.lead.." | chaves "..g.keys)
    for i,a in ipairs(g.agents) do
        line("Agente "..i.." | online "..tostring(a.online).." | pronto "..tostring(a.ready).." | etapa "..a.step.." | atraso "..a.delay.." | treinos "..(a.training or 0))
    end
    local binds,pins={},0
    for _ in pairs(p.pins) do pins=pins+1 end
    for key,v in pairs(p.keys) do
        if env.registry[key] and not key:match("^select%.") and v:match("^%w+$") then binds[#binds+1]=key.."="..v end
    end
    table.sort(binds)
    line("Botões fixados "..pins.." | atalhos "..table.concat(binds,", "))
    line("Últimos eventos técnicos")
    for _,event in ipairs(r.events) do line(event) end
    return table.concat(lines,"\n")
end
return R
end)()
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
local Enum=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k)return k end}) end})
local Instance={}
local objects={}
function Instance.new(kind)
    local v={Visible=true,kind=kind,AbsoluteSize=pair(800,400),CanvasPosition=pair(0,0)}
    for _,k in ipairs({"InputBegan","Destroying","Activated","FocusLost","changed"}) do v[k]=signal() end
    function v:GetPropertyChangedSignal() return self.changed end
    function v:ClearAllChildren() for _,o in ipairs(objects) do if o.Parent==self then o.Parent=nil end end end
    function v:Destroy() self.Destroying:fire() self.Parent=nil end
    function v:FindFirstChild(n)
        for _,o in ipairs(objects) do if o.Parent==self and o.Name==n then return o end end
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
local function find(kind,t)
    for i=#objects,nObjects+1,-1 do
        local o=objects[i]
        if o.kind==kind and o.Text==t and o.Parent then return o end
    end
    error("Controle ausente / "..t)
end
local function click(t) find("TextButton",t).Activated:fire() end
local function mount()
local UIS=game:GetService("UserInputService")
local http=game:GetService("HttpService")
local players=game:GetService("Players")
local player=players.LocalPlayer
if not player and task then
    for _=1,100 do
        task.wait(.1)
        player=players.LocalPlayer
        if player then break end
    end
end
assert(player,"Farol • aguarde o carregamento do jogador")
local host=assert(player:WaitForChild("PlayerGui",15),"Farol • PlayerGui indisponível")
local old=host:FindFirstChild("FarolLocal")
if old then old:Destroy() end
local file="Farol-v1.json"
local memory=type(writefile)~="function" or type(readfile)~="function"
local function decode(s)
    local ok,d=pcall(function() return Core.restore(http:JSONDecode(s)) end)
    if ok then return d end
end
local function read(path)
    if not memory then
        local ok,s=pcall(readfile,path)
        if ok then return decode(s) end
    end
end
local db=read(file) or read(file..".bak") or Core.defaults()
local p=db.profiles[db.current]
local keys=Core.input(p)
local function save()
    if memory then return end
    local ok=pcall(function()
        local nextData=http:JSONEncode(db)
        if read(file) then writefile(file..".bak",readfile(file)) end
        writefile(file,nextData)
    end)
    if not ok then memory=true end
end
local group=Group.new()
local sim,autoplan=nil,false
local page,query=1,""
local logs={}
local started=os.clock()
local function log(s)
    table.insert(logs,1,math.floor(os.clock()-started).."s   "..tostring(s))
    if #logs>30 then table.remove(logs) end
end
local function tr(a,b) if p.lang=="en" then return b end return a end
local diag=Report.new()
local function setProfile(name)
    diag=Report.new()
    db.current=name
    p=db.profiles[name]
    local held=keys.held
    keys=Core.input(p)
    keys.held=held
    sim,autoplan=nil,false
    group=Group.new()
end
local function nameInput()
    local n=(p.values.profile or ""):match("^%s*(.-)%s*$")
    if n=="" or #n>48 or db.profiles[n] then return nil end
    return n
end
local function profile(op)
    local n=nameInput()
    if not n then return "Nome inválido ou já usado" end
    if op=="new" then db.profiles[n]=Core.new()
    elseif op=="copy" then db.profiles[n]=Core.clean(p)
    else db.profiles[db.current]=nil db.profiles[n]=p end
    setProfile(n)
    p.values.profile=nil
end

local function make(kind,parent,props)
    local o=Instance.new(kind)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local rgb=Color3.fromRGB
local black=rgb(5,8,12)
local panel=rgb(19,24,32)
local fg=rgb(236,241,246)
local muted=rgb(165,182,202)
local colors={rgb(91,239,193),rgb(152,184,255),rgb(255,193,107)}
local accent=colors[p.theme] or colors[1]
local function box(parent,kind,text,x,y,w,h,bg)
    local props={BorderSizePixel=0,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=bg or panel,BackgroundTransparency=bg and 0 or 1}
    if kind:sub(1,4)=="Text" then
        props.Font=Enum.Font.GothamMedium
        props.TextColor3=fg
        props.Text=text
        props.TextWrapped=true
        props.TextSize=13
        if kind=="TextLabel" then props.TextXAlignment=Enum.TextXAlignment.Left end
    end
    local o=make(kind,parent,props)
    if bg then make("UICorner",o,{CornerRadius=UDim.new(0,8)}) end
    return o
end
local function btn(parent,t,x,y,w,h,callback)
    local b=box(parent,"TextButton",t,x,y,w,h,panel)
    b.Activated:Connect(callback)
    return b
end
local gui=make("ScreenGui",host,{Name="FarolLocal",ResetOnSpawn=false,DisplayOrder=30})
local win=box(gui,"Frame","",0,0,300,250,black)
win.AnchorPoint=Vector2.new(.5,.5)
win.Position=UDim2.fromScale(.5,.5)
local title=box(win,"TextLabel","FAROL",12,5,86,36)
title.TextSize=18
local search=box(win,"TextBox","",103,6,110,34,panel)
search.ClearTextOnFocus=false
local status=box(win,"TextLabel","",10,0,260,32)
status.TextSize=11
local function scroll(x)
    local s=box(win,"ScrollingFrame","",x,48,100,140)
    s.ScrollBarThickness=3
    s.ScrollingDirection=Enum.ScrollingDirection.Y
    return s
end
local nav,body=scroll(6),scroll(120)
local overlay=box(gui,"Frame","",0,0,1,1)
overlay.Size=UDim2.fromScale(1,1)
local render,execute
local statsLine

local connections={}
local live=true
local function link(event,fn) table.insert(connections,event:Connect(fn)) end
gui.Destroying:Connect(function()
    live=false
    for _,c in ipairs(connections) do c:Disconnect() end
    connections={}
end)
local minimize=btn(win,"−",0,6,36,34,function() execute("menu") end)
local close=btn(win,"×",0,6,36,34,function() gui:Destroy() end)
local activeDrag,suppress
local function pin(id,label,pos,w)
    local height=p.flags.large and 58 or 40
    local b=btn(overlay,label,0,0,w,height,function()
        if suppress~=id then execute(id) end
    end)
    b.BackgroundTransparency=p.alpha
    b.TextColor3=accent
    b.Position=UDim2.new(pos.x,-w*pos.x,pos.y,-height*pos.y)
    b.InputBegan:Connect(function(input)
        local typ=input.UserInputType
        if typ==Enum.UserInputType.Touch or typ==Enum.UserInputType.MouseButton1 then
            suppress=nil
            activeDrag={button=b,id=id,input=input,base=b.AbsolutePosition,origin=input.Position,pos=pos}
        end
    end)
end
link(UIS.InputChanged,function(input)
    local d=activeDrag
    if not d or not d.button.Parent then return end
    if input~=d.input and not (d.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local diff=input.Position-d.origin
    if diff.Magnitude<7 then return end
    suppress=d.id
    local area=overlay.AbsoluteSize-d.button.AbsoluteSize
    local x=math.clamp(d.base.X+diff.X,0,math.max(0,area.X))
    local y=math.clamp(d.base.Y+diff.Y,0,math.max(0,area.Y))
    if d.id=="menu" then p.pins.menu=d.pos end
    d.pos.x=x/math.max(1,area.X)
    d.pos.y=y/math.max(1,area.Y)
    d.button.Position=UDim2.fromOffset(x,y)
end)
link(UIS.InputEnded,function(input)
    keys:up(input.KeyCode.Name)
    if activeDrag and activeDrag.input==input then activeDrag=nil save() end
end)
link(UIS.WindowFocusReleased,function() keys.held={} activeDrag=nil end)
local registry,rows,pages={},{},{}
local metrics={fps=0,ping="?",mem="?"}
local runtime="Luau"
if type(identifyexecutor)=="function" then
    local ok,name=pcall(identifyexecutor)
    if ok and type(name)=="string" then
        local lower=name:lower()
        for _,v in ipairs({"arceus","ayres","delta"}) do
            if lower:find(v,1,true) then runtime=v break end
        end
    end
end
local function generate(reason)
    local text=Report.format(diag,p,group,sim,{
        runtime=runtime,reason=reason,touch=UIS.TouchEnabled,keyboard=UIS.KeyboardEnabled,
        width=math.floor(gui.AbsoluteSize.X),height=math.floor(gui.AbsoluteSize.Y),
        storage=memory and "RAM" or "JSON",connections=#connections,registry=registry,
        page=page,visible=win.Visible})
    diag.last=text
    diag.reports=diag.reports+1
    local via=Report.copy(text,{{"setclipboard",setclipboard},{"toclipboard",toclipboard}})
    if via then
        diag.result="Cópia solicitada • "..via
    else
        diag.errors=diag.errors+1
        Report.event(diag,"clipboard_unavailable")
        diag.result="Cópia indisponível • ver relatório no Console"
    end
    return diag.result
end
local function reportNow(reason)
    local ok,result=pcall(generate,reason)
    if ok then return result end
    diag.errors=diag.errors+1
    Report.event(diag,"report_error")
    return "Erro ao gerar relatório"
end
local function preview()
    if not diag.last then return "Gere o primeiro relatório" end
    local modal=box(gui,"Frame","",0,0,1,1,black)
    modal.Size=UDim2.fromScale(1,1)
    modal.Active=true
    local area=box(modal,"TextBox",diag.last,10,54,100,100,panel)
    area.Size=UDim2.new(1,-20,1,-66)
    area.MultiLine=true
    area.ClearTextOnFocus=false
    area.TextXAlignment=Enum.TextXAlignment.Left
    area.TextYAlignment=Enum.TextYAlignment.Top
    btn(modal,"Fechar",10,8,85,36,function() modal:Destroy() end)
    btn(modal,"Selecionar tudo",105,8,164,36,function()
        area:CaptureFocus()
        area.CursorPosition=#area.Text+1
        area.SelectionStart=1
    end)
end
local function perfText()
    return "FPS "..metrics.fps.."    Ping "..metrics.ping.." ms    Lua "..metrics.mem.." MB"
end
local function populate()
    registry,rows={},{}
    pages={"Home","Kaitun",tr("Progresso","Progress"),"Island Secrets",tr("Inventário","Inventory"),tr("Estilos","Styles"),"CDK","Skull Guitar","Race V4","Sea Dungeons",tr("Grupo","Group"),tr("Atalhos","Shortcuts"),tr("Desempenho","Performance"),tr("Ajustes","Settings"),"Console"}
    local tab=1
    local function row(t,id,fn,on,field)
        local r={page=tab,t=t,id=id,fn=fn,on=on,field=field}
        table.insert(rows,r)
        if id then registry[id]=r end
    end
    local function field(t,k) row(t,nil,nil,nil,k) end
    local function check(t,k)
        row(t,"check."..k,function() Core.toggle(p.done,k) end,p.done[k])
    end
    local n=Core.count(p)
    local nextId,target=Planner.next(p)
    row(player.DisplayName.."  /  "..db.current.."   •   "..tr("Registro manual","Manual log"))
    row("Lv. "..Planner.level(p).."   •   Base "..Planner.value(p,"base").."   +   "..n*5 .." / 200")
    row(tr("Próximo","Next").."    "..nextId.."   /   "..target)
    row(perfText())
    for _,v in ipairs({"Sea","Race","Race stage","Bounty / Honor","Fruit","Sword","Fighting Style","Objective"}) do field(v,v) end
    tab=2
    row("Meta  /  Target   "..p.goal,"goal",function() p.goal=p.goal==3000 and 2800 or 3000 end)
    row("Plano  •  "..nextId.."  /  "..target)
    row(tr("Simular em cópia","Simulate on copy"),"sim",function()
        if not sim then sim=Core.clean(p) end
        autoplan=not autoplan
    end,autoplan)
    row(tr("Descartar simulação","Clear simulation"),"discard",function() sim=nil autoplan=false end)
    if sim then
        local a,b=Planner.next(sim)
        row("SIM   Lv. "..Planner.level(sim).."   •   "..a.." / "..b)
    end
    tab=3
    field("Base  0–2800","base")
    for _,path in ipairs(Planner.paths) do
        local first,count=Planner.status(p,path)
        row(path[1].."    "..count.."/"..(#path-1).."    •    "..first)
    end
    tab=4
    row(n.."/40   •   +"..n*5 .." níveis potenciais   •   teto "..(2800+n*5))
    row("Somente pendentes","pending",function() Core.toggle(p.flags,"pending") end,p.flags.pending)
    for i,v in ipairs(Secrets) do
        local k="s"..i
        local rec={page=4,t=i..". "..v.island.." / "..v.name.."\n"..v.guide,id=k,
            fn=function() if not Core.secret(p,i) then return "Requer 39 segredos e base 2800" end end,on=p.done[k]}
        registry[k]=rec
        if not p.flags.pending or not rec.on then table.insert(rows,rec) end
    end
    tab=5
    for _,k in ipairs({"Beli","Fragments","Bones","Ectoplasm","Dark Fragment","Fish Tail","Magma Ore","Dragon Scale","Mystic Droplet","Items"}) do field(k,k) end
    for j,path in ipairs(Planner.paths) do
        tab=5+j
        for i=2,#path do
            local r=path[i]
            local ok,left=Planner.check(p,r)
            local t=r[1]..(r[3] and " / "..r[3] or "")
            if left then
                t=t.."   •   "..r[2].."   /   faltam "..left
                if r[1]=="Level" then row(t) else field(t,r[1]) end
            else check(t,r[1]) end
        end
    end
    for _,k in ipairs({"Trials","Gears","Training","Fragments needed"}) do field(k,k) end
    row("SIM V4   •   "..(group.kind=="V4" and Group.stage(group) or "Iniciar em Grupo"))
    tab=10
    row("Sea Dungeons   /   SIM   •   "..(group.kind=="Sea" and Group.stage(group) or "V4 ativa").."   •   Chaves "..group.keys.."/2")
    row("Iniciar Sea Dungeon local","sea",function() Group.start(group,"Sea") end)
    row("Boss após as chaves","boss",function() Core.toggle(p.flags,"leave") end,not p.flags.leave)
    for _,k in ipairs({"Difficulty","Rewards","Multiplier"}) do field(k,k) end
    tab=11
    row("SIM   •   "..group.kind.."   /   "..Group.stage(group).."   •   "..group.clock)
    row("Trial V4 local","trial",function() Group.start(group,"V4") end)
    row("Execução / pausa","pause",function() if Group.stage(group)~="Fim" then group.running=not group.running end end,group.running)
    row("Reunir e preparar os três","sync",function()
        for _,a in ipairs(group.agents) do a.server=group.agents[group.lead].server a.ready=true end
    end)
    row("Prioridade   •   "..group.agents[group.lead].name,"leader",function() group.lead=group.lead%3+1 end)
    row("Compartilhar objetivo principal","sharetask",function()
        for i=1,3 do p.values["task"..i]=p.values.Objective end
    end)
    for i,a in ipairs(group.agents) do
        a.race=p.values["race"..i] or a.race
        row(a.name.."   •   "..a.server.."   •   etapa "..a.step.."   •   t "..a.updated.."   •   treino "..(a.training or 0))
        field("Race "..i.." / "..a.race,"race"..i)
        field("Level "..i,"lv"..i)
        field("Objetivo "..i,"task"..i)
        row("Online "..i,"online"..i,function() a.online=not a.online end,a.online)
        row("Pronto "..i,"ready"..i,function() a.ready=not a.ready end,a.ready)
        row("Atrasar 3 ciclos","delay"..i,function() a.delay=3 end)
        row("Trocar servidor "..i,"server"..i,function() a.server=a.server=="Local" and "Outro" or "Local" end)
    end
    for _,s in ipairs(group.history) do row(s) end
    tab=12
    row("Tecla para redefinir   /   × remove   /   + fixa na tela")
    row("Menu","menu",function() win.Visible=not win.Visible end,win.Visible)
    row("Tamanho dos botões","size",function() p.flags.large=not p.flags.large end,p.flags.large)
    row("Transparência","alpha",function() p.alpha=p.alpha>=.55 and 0 or p.alpha+.1 end)
    tab=13
    row(({"Econômico","Equilibrado","Qualidade"})[p.mode],"perf",function() p.mode=p.mode%3+1 end)
    row(perfText())
    row("Conexões globais "..#connections)
    tab=14
    row("Perfil  /  "..db.current.."  •  "..(memory and "RAM" or "JSON"))
    field("Nome do perfil","profile")
    for _,op in ipairs({"new","copy","rename"}) do
        row(({new="Criar",copy="Duplicar",rename="Renomear"})[op],"profile."..op,function() return profile(op) end)
    end
    for name in pairs(db.profiles) do
        row(name,"select."..name,function() setProfile(name) end,name==db.current)
    end
    row("Excluir perfil • digite EXCLUIR","delete",function()
        if p.values.profile~="EXCLUIR" then return "Confirme no campo Nome" end
        for name in pairs(db.profiles) do
            if name~=db.current then db.profiles[db.current]=nil setProfile(name) return end
        end
        return "Preserve ao menos um perfil"
    end)
    row("Restaurar • digite RESET","reset",function()
        if p.values.profile~="RESET" then return "Confirme no campo Nome" end
        db.profiles[db.current]=Core.new() setProfile(db.current)
    end)
    row("Exportar  /  Farol-share.json","export",function()
        if memory then return "Sem disco" end
        writefile("Farol-share.json",http:JSONEncode({version=1,current="Share",profiles={Share=p}}))
    end)
    row("Importar como novo perfil","import",function()
        local n=nameInput()
        local d=read("Farol-share.json")
        if not n or not d then return "Verifique o arquivo e o novo nome" end
        db.profiles[n]=d.profiles[d.current] setProfile(n)
    end)
    row("Idioma / Language   "..p.lang,"lang",function() p.lang=p.lang=="pt" and "en" or "pt" end)
    row("Tema / Theme","theme",function() p.theme=p.theme%3+1 end)
    row("Tamanho / Size","resize",function() p.scale=p.scale<=.76 and 1 or p.scale-.12 end)
    tab=15
    row("Relatório automático • 10 min","report.auto",function()
        Core.toggle(p.flags,"reportOff")
        diag.nextAt=diag.time+600
    end,not p.flags.reportOff)
    row("Copiar relatório agora","report.copy",function() return reportNow("manual") end)
    row("Ver último relatório","report.view",preview)
    row(diag.result or "O relatório substitui a área de transferência.")
    row("Ambiente • "..runtime.." / "..(memory and "RAM" or "JSON"))
    row("Limpar histórico","clear",function() logs={} end)
    for _,s in ipairs(logs) do row(s) end
end
local function actionLabel(r)
    return (r.on and "●  " or "")..r.t
end
local function drawAction(r,y,w)
    local narrow=w<325
    local h=r.page==4 and (narrow and 146 or 104) or (narrow and 68 or 46)
    local bw=narrow and w or w-146
    local b=btn(body,actionLabel(r),0,y,bw,narrow and h-33 or h-4,function() execute(r.id) end)
    b.TextSize=12
    if r.on then b.TextColor3=accent end
    local x=narrow and 0 or bw+4
    local top=narrow and y+h-31 or y+4
    local id=r.id
    local hot=btn(body,keys.capture==id and "…" or p.keys[id] or "—",x,top,68,29,function()
        keys.capture=id
        render()
    end)
    hot.TextColor3=accent
    btn(body,"×",x+71,top,31,29,function()
        keys.capture=nil p.keys[id]=nil save() render()
    end)
    btn(body,p.pins[id] and "●" or "+",x+105,top,31,29,function()
        if p.pins[id] then p.pins[id]=nil
        else
            local n=0
            for _ in pairs(p.pins) do n=n+1 end
            p.pins[id]={x=1,y=(n%7)/7}
        end
        save() render()
    end)
    return y+h+3
end
local updatePending=false
local function drawField(r,y,w)
    local h=w<320 and 56 or 44
    local l=box(body,"TextLabel",r.t,4,y,w-110,h)
    l.TextSize=12
    local input=box(body,"TextBox",p.values[r.field] or "",w-102,y+2,100,h-6,panel)
    input.ClearTextOnFocus=false
    input.PlaceholderText="…"
    input.FocusLost:Connect(function()
        local s=input.Text
        if #s>255 then input.Text=p.values[r.field] or "" return end
        if r.field=="base" then s=tostring(math.min(2800,math.max(0,math.floor(tonumber(s) or 0)))) end
        p.values[r.field]=s~="" and s or nil
        if r.field=="base" and tonumber(s)<2800 then p.done.s40=nil end
        save()
        updatePending=true
    end)
    return y+h
end
local function updateStatus()
    if keys.capture then status.Text=tr("Aperte uma tecla. Esc cancela.","Press a key. Esc cancels.") return end
    status.Text=(p.flags.reportOff and "" or (math.ceil(math.max(0,diag.nextAt-diag.time)).."s • "))..(memory and "RAM   " or "")..(logs[1] or db.current).."    •    "..math.floor(os.clock()-started).."s"
end
render=function(reset)
    if not live then return end
    populate()
    activeDrag=nil
    accent=colors[p.theme] or colors[1]
    local w,h=Core.layout(gui.AbsoluteSize.X,gui.AbsoluteSize.Y,p.scale)
    local side=w<520 and 96 or 134
    local width=math.max(140,w-side-24)
    win.Size=UDim2.fromOffset(w,h)
    title.TextColor3=accent
    status.TextColor3=muted
    status.Size=UDim2.fromOffset(w-20,30)
    status.Position=UDim2.fromOffset(10,h-31)
    search.PlaceholderText=tr("Buscar","Search")
    search.Size=UDim2.fromOffset(math.max(66,w-195),34)
    minimize.Position=UDim2.fromOffset(w-84,6)
    close.Position=UDim2.fromOffset(w-43,6)
    nav.Size=UDim2.fromOffset(side,h-81)
    body.Position=UDim2.fromOffset(side+14,48)
    body.Size=UDim2.fromOffset(width+6,h-81)
    local prev=body.CanvasPosition.Y
    nav:ClearAllChildren() body:ClearAllChildren() overlay:ClearAllChildren()
    for i,name in ipairs(pages) do
        local b=btn(nav,name,0,(i-1)*42,side-5,38,function()
            page=i keys.capture=nil query="" search.Text="" render(true)
        end)
        b.TextSize=12
        if page==i then b.TextColor3=black b.BackgroundColor3=accent end
    end
    nav.CanvasSize=UDim2.fromOffset(0,#pages*42)
    local y=0
    for _,r in ipairs(rows) do
        if (query=="" and (r.page==page or (page==12 and r.page~=12 and r.id and (p.keys[r.id] or p.pins[r.id]))))
            or (query~="" and string.find(string.lower(r.t),query,1,true)) then
            if r.fn then y=drawAction(r,y,width)
            elseif r.field then y=drawField(r,y,width)
            else
                local l=box(body,"TextLabel",r.t,4,y,width-6,46)
                l.TextColor3=muted
                if r.t==perfText() then statsLine=l end
                y=y+47
            end
        end
    end
    body.CanvasSize=UDim2.fromOffset(0,y)
    body.CanvasPosition=Vector2.new(0,reset and 0 or math.min(prev,math.max(0,y-h+81)))
    if not win.Visible and not p.pins.menu then pin("menu","FAROL",{x=.04,y=.5},106) end
    for id,pos in pairs(p.pins) do
        local r=registry[id]
        if r and (id~="menu" or not win.Visible) then
            pin(id,id=="menu" and "FAROL" or actionLabel(r):match("^[^\n]+"),pos,p.flags.large and 148 or 106)
        end
    end
    updateStatus()
end
execute=function(id)
    local r=registry[id]
    if not r then return end
    if keys.capture then keys.capture=nil render() return end
    diag.actions=diag.actions+1
    local label=id:match("^select%.") and "select.profile" or id
    Report.event(diag,"run "..label)
    local ok,msg=pcall(r.fn)
    if not ok then diag.errors=diag.errors+1 Report.event(diag,"error "..label) end
    log(ok and (msg or r.t:match("^[^\n]+")) or ("Erro / "..tostring(msg)))
    save()
    render()
end
link(UIS.InputBegan,function(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard then return end
    local op,id=keys:down(input.KeyCode.Name,UIS:GetFocusedTextBox()~=nil,processed)
    if op=="run" then execute(id)
    elseif op then
        if op=="conflict" then log("Em uso / "..(registry[id] and registry[id].t or id))
        elseif op=="bound" then save() log("Tecla / "..input.KeyCode.Name)
        else log("Cancelado") end
        render()
    end
end)
link(search:GetPropertyChangedSignal("Text"),function()
    query=string.lower(search.Text) render(true)
end)
link(gui:GetPropertyChangedSignal("AbsoluteSize"),function()
    if not UIS:GetFocusedTextBox() then render() end
end)
local elapsed,frames=0,0
link(game:GetService("RunService").Heartbeat,function(dt)
    if not live then return end
    if Report.advance(diag,dt,p.flags.reportOff) then
        log(reportNow("automático"))
        if win.Visible and page==15 then updatePending=true end
    end
    elapsed=elapsed+dt frames=frames+1
    if elapsed<({2,1,.65})[p.mode] then return end
    metrics.fps=math.floor(frames/elapsed+.5)
    elapsed,frames=0,0
    pcall(function() metrics.mem=math.floor(gcinfo()/1024) end)
    pcall(function() metrics.ping=math.floor(player:GetNetworkPing()*1000) end)
    Report.sample(diag,metrics)
    if win.Visible and statsLine and statsLine.Parent then statsLine.Text=perfText() end
    local busy=group.running or autoplan
    if group.running then
        group.leave=p.flags.leave
        local s=Group.tick(group)
        if s~=group.last then Report.event(diag,"group "..Group.stage(group)) log("SIM / "..s) group.last=s end
    end
    if autoplan and sim then
        local id,v=Planner.step(sim)
        log("SIM / "..id.." / "..v)
        if id=="OK" then autoplan=false end
    end
    if win.Visible and not activeDrag and not keys.capture and not UIS:GetFocusedTextBox() then
        if updatePending or busy and (page==2 or page==9 or page==10 or page==11 or page==15) then updatePending=false render() else updateStatus() end
    end
end)
log(tr("Dados manuais • simulação local","Manual data • local simulation"))
render(true)
return gui
end
local gui=mount()
eq(gui.Name,"FarolLocal")
for _,t in ipairs({"Home","Kaitun","Progresso","Island Secrets","Inventário","Estilos","CDK","Skull Guitar","Race V4","Sea Dungeons","Grupo","Atalhos","Desempenho","Ajustes","Console"}) do click(t) end
click("Kaitun")
click("Meta  /  Target   3000")
eq(find("TextButton","Meta  /  Target   2800")~=nil,true)
click("Simular em cópia")
svc.RunService.Heartbeat:fire(1)
eq(find("TextButton","●  Simular em cópia")~=nil,true)
click("Grupo")
click("Trial V4 local")
svc.RunService.Heartbeat:fire(1)
click("Atalhos")
local key={UserInputType="Keyboard",KeyCode={Name="K"}}
local function bindRow(text)
    local control=find("TextButton",text)
    for _,o in ipairs(objects) do
        if o.Parent==control.Parent and o.Text=="—" and o.Position.Y==control.Position.Y+4 then
            o.Activated:fire()
            us.InputBegan:fire(key,false)
            us.InputEnded:fire(key)
            return
        end
    end
    error("binding button missing")
end
bindRow("Tamanho dos botões")
eq(find("TextButton","K")~=nil,true)
us.InputBegan:fire(key,false)
us.InputBegan:fire(key,false)
eq(find("TextButton","●  Tamanho dos botões")~=nil,true)
us.InputEnded:fire(key)
us.focus=true
us.InputBegan:fire(key,false)
eq(find("TextButton","●  Tamanho dos botões")~=nil,true)
us.focus=nil
us.InputEnded:fire(key)
click("●  Tamanho dos botões")
eq(find("TextButton","Tamanho dos botões")~=nil,true)
bindRow("Transparência")
us.InputBegan:fire(key,false)
eq(find("TextButton","●  Tamanho dos botões")~=nil,true)
us.InputEnded:fire(key)
click("−")
click("FAROL")
click("Home")
nObjects=#objects
local second=mount()
eq(gui.Parent,nil)
eq(second.Parent,root)
second:Destroy()
for _,e in ipairs({us.InputBegan,us.InputChanged,us.InputEnded,svc.RunService.Heartbeat}) do
    for _,c in ipairs(e.listeners) do eq(c.fn,nil) end
end
local copied={}
local function fakeCopy(s) table.insert(copied,s) end
local hb=svc.RunService.Heartbeat
for _,name in ipairs({"Arceus X","Ayres-X","Delta"}) do
    identifyexecutor=function() return name end
    setclipboard=nil toclipboard=nil
    if name=="Arceus X" then setclipboard=fakeCopy
    elseif name=="Ayres-X" then toclipboard=fakeCopy
    else setclipboard=function() error("unavailable") end toclipboard=fakeCopy end
    local before=#copied
    local screen=mount()
    click("Console")
    click("−")
    hb:fire(599)
    eq(#copied,before)
    hb:fire(1)
    eq(#copied,before+1)
    eq(copied[#copied]:find("Teste",1,true),nil)
    eq(copied[#copied]:find("DIAGNÓSTICO",1,true)~=nil,true)
    eq(copied[#copied]:find(name:lower():match("^%a+"),1,true)~=nil,true)
    hb:fire(600)
    eq(#copied,before+2)
    click("FAROL")
    click("●  Relatório automático • 10 min")
    hb:fire(700)
    eq(#copied,before+2)
    click("Copiar relatório agora")
    eq(#copied,before+3)
    click("Relatório automático • 10 min")
    hb:fire(1802)
    eq(#copied,before+4)
    screen:Destroy()
    hb:fire(600)
    eq(#copied,before+4)
end
setclipboard=function() return false end
toclipboard=nil
local blocked=mount()
click("Console")
hb:fire(600)
click("Ver último relatório")
eq(find("TextButton","Selecionar tudo")~=nil,true)
click("Fechar")
blocked:Destroy()
eq(Report.copy("x",{}),nil)
print("PASS "..total)
