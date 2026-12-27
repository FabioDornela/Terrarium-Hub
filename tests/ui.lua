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


