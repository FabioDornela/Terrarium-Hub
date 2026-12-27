local gui=mount()
eq(gui.Name,"FarolLocal")
for i=1,8 do tap("Tab"..i) end
tap("Tab1")
run("goal")
eq(find("TextLabel","2800")~=nil,true)
local base=named("Field_base")
base.Text="2900"
base.FocusLost:fire()
svc.RunService.Heartbeat:fire(1)
eq(named("Field_base").Text,"2800")
tap("Goal4")
run("check.Race V3")
eq(named("Run_check.Race V3").Parent:FindFirstChild("On")~=nil,true)
tap("Tab3")
run("s1")
eq(named("Run_s1").Parent:FindFirstChild("On")~=nil,true)
run("pending")
eq(pcall(named,"Run_s1"),false)
tap("Tab4")
local fish=named("Field_Fish Tail")
fish.Text="24" fish.FocusLost:fire()
tap("Tab2") tap("Goal1")
eq(named("Field_Fish Tail").Text,"24")
tap("Tab5")
local key={UserInputType="Keyboard",KeyCode={Name="K"}}
local function press()
    us.InputBegan:fire(key,false)
    us.InputEnded:fire(key)
end
tap("Pin_size") tap("Bind_size") press()
eq(named("Bind_size").Text,"K")
us.InputBegan:fire(key,false)
us.InputBegan:fire(key,false)
eq(named("Run_size").Parent:FindFirstChild("On")~=nil,true)
us.InputEnded:fire(key)
us.focus=true
press()
eq(named("Run_size").Parent:FindFirstChild("On")~=nil,true)
us.focus=nil
run("size")
eq(named("Run_size").Parent:FindFirstChild("Off")~=nil,true)
tap("Pin_alpha") tap("Bind_alpha") press()
eq(named("Bind_alpha").Text,"Definir tecla")
press()
eq(named("Run_size").Parent:FindFirstChild("On")~=nil,true)
tap("Pin_size") tap("Clear_size") press()
eq(named("Run_size").Parent:FindFirstChild("On")~=nil,true)
tap("Fix_size")
tap("Tool_minus")
click("Botões grandes")
click("TERRARIUM")
eq(named("Run_size").Parent:FindFirstChild("Off")~=nil,true)
tap("Tab8")
run("theme")
eq(find("TextLabel","Nebula")~=nil,true)
gui.AbsoluteSize=pair(380,720) gui.changed:fire()
tap("Tab7")
local field=named("Field_profile")
field.Text="Novo" field.FocusLost:fire()
run("profile.new")
eq(named("Run_select.Novo").Parent:FindFirstChild("On")~=nil,true)
tap("Tab1")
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
    tap("Tab6")
    tap("Tool_minus")
    hb:fire(599)
    eq(#copied,before)
    hb:fire(1)
    eq(#copied,before+1)
    eq(copied[#copied]:find("Teste",1,true),nil)
    eq(copied[#copied]:find("DIAGNÓSTICO",1,true)~=nil,true)
    eq(copied[#copied]:find(name:lower():match("^%a+"),1,true)~=nil,true)
    hb:fire(600)
    eq(#copied,before+2)
    click("TERRARIUM")
    run("report.auto")
    hb:fire(700)
    eq(#copied,before+2)
    run("report.copy")
    eq(#copied,before+3)
    run("report.auto")
    hb:fire(1802)
    eq(#copied,before+4)
    screen:Destroy()
    hb:fire(600)
    eq(#copied,before+4)
end
setclipboard=function() return false end
toclipboard=nil
local blocked=mount()
tap("Tab6")
hb:fire(600)
run("report.view")
eq(find("TextButton","Selecionar tudo")~=nil,true)
click("Fechar")
blocked:Destroy()
eq(Report.copy("x",{}),nil)
local disk,snapshots={},{}
function writefile(path,bytes) disk[path]=bytes end
function readfile(path) return assert(disk[path]) end
function svc.HttpService:JSONEncode(data)
    snapshots[#snapshots+1]=Core.restore(data)
    return tostring(#snapshots)
end
function svc.HttpService:JSONDecode(data) return snapshots[tonumber(data)] end
local first=mount()
tap("Tool_search")
local q=named("Search")
q.Text="Botões grandes" q.changed:fire()
tap("Pin_size") tap("Bind_size") press()
run("size")
first:Destroy()
local restored=mount()
tap("Tab5")
eq(named("Run_size").Parent:FindFirstChild("On")~=nil,true)
tap("Pin_size")
eq(named("Bind_size").Text,"K")
press()
eq(named("Run_size").Parent:FindFirstChild("Off")~=nil,true)
restored:Destroy()
disk["Farol-v1.json"]="invalid"
local backup=mount()
tap("Tab5")
eq(named("Run_size").Parent:FindFirstChild("On")~=nil,true)
backup:Destroy()
print("PASS "..total)


