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
