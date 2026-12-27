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
print("PASS "..total)

