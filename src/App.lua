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
assert(player,"Terrarium • Waiting for player")
local host=assert(player:WaitForChild("PlayerGui",15),"Terrarium • PlayerGui unavailable")
local old=host:FindFirstChild("FarolLocal")
if old then old:Destroy() end
local file="Terrarium-dev13.json"
local legacyFile="Farol-v1.json"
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
local db=read(file) or read(file..".bak") or read(legacyFile) or read(legacyFile..".bak") or Core.defaults()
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
local page,query=1,""
local logs={}
local started=os.clock()
local function log(s)
    table.insert(logs,1,math.floor(os.clock()-started).."s   "..tostring(s))
    if #logs>30 then table.remove(logs) end
end
local diag=Report.new()
local farm=Level.new()
local farmSummary
local farmLine,statLines=nil,{}
local function setProfile(name)
    farm:stop()
    farm=Level.new()
    diag=Report.new()
    db.current=name
    p=db.profiles[name]
    local held=keys.held
    keys=Core.input(p)
    keys.held=held
    logs={}
end
local function nameInput()
    local n=(p.values.profile or ""):match("^%s*(.-)%s*$")
    if n=="" or #n>48 or db.profiles[n] then return nil end
    return n
end
local function profile(op)
    local n=nameInput()
    if not n then return "Invalid or duplicate name" end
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
local palettes={
    {"Crimson",rgb(250,70,73),rgb(125,36,41),rgb(69,24,31),rgb(36,12,17)},
    {"Nebula",rgb(180,104,255),rgb(86,40,133),rgb(49,25,75),rgb(24,13,37)},
    {"Aurora",rgb(41,216,167),rgb(12,93,78),rgb(13,55,52),rgb(7,27,28)}
}
local fg,muted=rgb(255,247,245),rgb(207,188,193)
local black=rgb(14,7,10)
local palette,accent,panel
local function colors()
    palette=palettes[p.theme] or palettes[1]
    accent=palette[2] panel=palette[4]
end
colors()
local function size(o,x,y,w,h)
    o.Position=UDim2.fromOffset(x,y)
    o.Size=UDim2.fromOffset(w,h)
end
local function round(o,r)
    make("UICorner",o,{CornerRadius=UDim.new(0,r)})
end
local function stroke(o,color,alpha,weight)
    make("UIStroke",o,{Color=color,Transparency=alpha,Thickness=weight or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function box(parent,kind,text,x,y,w,h,bg,r)
    local o=make(kind,parent,{BorderSizePixel=0,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=bg or panel,BackgroundTransparency=bg and 0 or 1})
    if kind:sub(1,4)=="Text" then
        o.Font=Enum.Font.GothamMedium
        o.TextColor3=fg o.Text=text o.TextSize=14 o.TextWrapped=true
        if kind=="TextLabel" then o.TextXAlignment=Enum.TextXAlignment.Left end
    end
    if bg and r~=0 then round(o,r or 9) end
    return o
end
local function tile(parent,x,y,w,h,c,r,alpha)
    local o=box(parent,"Frame","",x,y,w,h,c,r)
    if alpha then o.BackgroundTransparency=alpha end
    return o
end
local function label(parent,t,x,y,w,h,sz,c,bold)
    local o=box(parent,"TextLabel",t,x,y,w,h)
    o.TextSize=sz or 14 o.TextColor3=c or fg
    if bold then o.Font=Enum.Font.GothamBold end
    return o
end
local function btn(parent,t,x,y,w,h,callback)
    local b=box(parent,"TextButton",t,x,y,w,h,palette[5])
    b.Activated:Connect(callback)
    return b
end
local function hit(parent,id,x,y,w,h,fn)
    local b=btn(parent,"",x,y,w,h,fn)
    b.BackgroundTransparency=1 b.Name=id
    return b
end
local function fade(o,c1,c2,angle)
    return make("UIGradient",o,{Color=ColorSequence.new(c1,c2),Rotation=angle or 0})
end
local function line(parent,x1,y1,x2,y2,c,thick)
    local dx,dy=x2-x1,y2-y1
    local l=math.sqrt(dx*dx+dy*dy)
    local o=tile(parent,(x1+x2-l)/2,(y1+y2-thick)/2,l,thick,c,2)
    o.Rotation=math.deg(math.atan2(dy,dx))
end
local function ring(parent,x,y,d,c,a,w)
    local o=tile(parent,x,y,d,d,c,d/2,1)
    stroke(o,c,a,w)
end
-- Compact geometric icons, independent of external asset hosts.
local paths={
    home={{2,9,10,2,18,9},{5,8,5,17,15,17,15,8},{10,17,10,12}},
    goals={{4,5,15,5},{4,10,12,10},{4,15,10,15},{12,15,14,17,18,11}},
    map={{2,5,7,2,13,5,18,2,18,15,13,18,7,15,2,18,2,5},{7,2,7,15},{13,5,13,18}},
    items={{2,6,10,2,18,6,10,10,2,6,2,14,10,18,18,14,18,6},{10,10,10,18}},
    key={{2,15,10,7},{3,14,6,17},{6,11,8,13}},
    terminal={{3,4,9,10,3,16},{10,16,17,16}},
    profile={{3,18,3,16,6,13,14,13,17,16,17,18}},
    gear={{10,1,10,4},{10,16,10,19},{1,10,4,10},{16,10,19,10},{4,4,6,6},{14,14,16,16},{4,16,6,14},{14,6,16,4}},
    pin={{11,2,18,9},{12,4,7,7,4,7,13,16,13,13,16,8},{3,17,8,12}},
    search={{13,13,18,18}},minus={{4,10,16,10}},cross={{4,4,16,16},{4,16,16,4}},
    chart={{3,16,3,12},{9,16,9,7},{15,16,15,3}},
    down={{4,7,10,13,16,7}},go={{7,4,13,10,7,16}}
}
local function icon(parent,name,x,y,c)
    local root=box(parent,"Frame","",x,y,20,20)
    for _,path in ipairs(paths[name] or {}) do
        for i=1,#path-2,2 do line(root,path[i],path[i+1],path[i+2],path[i+3],c,1.7) end
    end
    if name=="key" then ring(root,9,2,9,c,0,1.7)
    elseif name=="search" then ring(root,2,2,12,c,0,1.7)
    elseif name=="profile" then ring(root,6,2,8,c,0,1.7)
    elseif name=="gear" then ring(root,4,4,12,c,0,1.6) ring(root,8,8,4,c,0,1.4) end
end
local gui=make("ScreenGui",host,{Name="FarolLocal",ResetOnSpawn=false,DisplayOrder=30,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local win=box(gui,"Frame","",0,0,760,470,rgb(255,255,255),22)
win.AnchorPoint=Vector2.new(.5,.5) win.Position=UDim2.fromScale(.5,.5)
win.BackgroundTransparency=.055
local zoom=make("UIScale",win,{Scale=1})
local gradient=fade(win,black,palette[3],-32)
local art=box(win,"Frame","",0,0,1,1)
local top=box(win,"Frame","",0,0,1,1)
local search=box(win,"TextBox","",0,0,130,36,palette[5])
search.Name="Search"
search.ClearTextOnFocus=false search.Visible=false search.ZIndex=3
local status=label(win,"",0,0,1,1,11,muted)
status.TextWrapped=false status.TextTruncate=Enum.TextTruncate.AtEnd
local function scroll(parent)
    local o=box(parent,"ScrollingFrame","",0,0,1,1)
    o.ScrollBarThickness=4 o.ScrollingDirection=Enum.ScrollingDirection.Y
    o.ClipsDescendants=true
    return o
end
local rail=tile(win,0,0,1,1,black,18,.24)
local nav=scroll(rail)
local foot=box(rail,"Frame","",0,0,1,1)
local body=scroll(win)
local overlay=box(gui,"Frame","",0,0,1,1)
overlay.Size=UDim2.fromScale(1,1)
local render,execute,statsLine,editing,modal
local updatePending=false
local searchOpen=false
local focusPath=0
local connections={}
local live=true
local function link(event,fn) table.insert(connections,event:Connect(fn)) end
gui.Destroying:Connect(function()
    live=false farm:stop()
    for _,c in ipairs(connections) do c:Disconnect() end
    connections={}
end)
local activeDrag,suppress
local function pin(id,label,pos,w)
    local height=40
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
    local text=Report.format(diag,p,{
        runtime=runtime,reason=reason,touch=UIS.TouchEnabled,keyboard=UIS.KeyboardEnabled,
        width=math.floor(gui.AbsoluteSize.X),height=math.floor(gui.AbsoluteSize.Y),
        storage=memory and "RAM" or "JSON",connections=#connections,registry=registry,
        page=page,visible=win.Visible})
    text=text.."\n"..Farm.stats(player).."\n"..farm:report()
    diag.last=text
    diag.reports=diag.reports+1
    local via=Report.copy(text,{{"setclipboard",setclipboard},{"toclipboard",toclipboard}})
    if via then
        diag.result="Copy requested • "..via
    else
        diag.errors=diag.errors+1
        Report.event(diag,"clipboard_unavailable")
        diag.result="Copy unavailable. See Console"
    end
    return diag.result
end
local function reportNow(reason)
    local ok,result=pcall(generate,reason)
    if ok then return result end
    diag.errors=diag.errors+1
    Report.event(diag,"report_error")
    return "Report failed"
end
local function preview()
    if not diag.last then return "Generate a report first" end
    if modal and modal.Parent then return end
    modal=box(gui,"Frame","",0,0,1,1,black)
    modal.Size=UDim2.fromScale(1,1)
    modal.Active=true modal.ZIndex=10
    local viewport=scroll(modal)
    viewport.Position=UDim2.fromOffset(10,54)
    viewport.Size=UDim2.new(1,-20,1,-66)
    viewport.CanvasSize=UDim2.fromOffset(0,0)
    viewport.AutomaticCanvasSize=Enum.AutomaticSize.Y
    local area=box(viewport,"TextBox",diag.last,0,0,100,100,panel)
    area.Size=UDim2.new(1,-8,0,120)
    area.AutomaticSize=Enum.AutomaticSize.Y
    area.MultiLine=true area.TextEditable=false
    area.ClearTextOnFocus=false
    area.TextXAlignment=Enum.TextXAlignment.Left
    area.TextYAlignment=Enum.TextYAlignment.Top
    btn(modal,"Close",10,8,85,36,function() modal:Destroy() end)
    btn(modal,"Select all",105,8,164,36,function()
        area:CaptureFocus()
        area.CursorPosition=#area.Text+1
        area.SelectionStart=1
    end)
end
local function perfText()
    return "FPS "..metrics.fps.."    Ping "..metrics.ping.." ms    Lua "..metrics.mem.." MB"
end

local function go(i,keep)
    if i==2 and not keep then focusPath=0 end
    page=i editing=nil keys.capture=nil
    query="" searchOpen=false search.Visible=false
    if search.Text~="" then search.Text="" end
    render(true)
end
local function populate()
    registry,rows={},{}
    pages={"Farm","Player Profile","Shortcuts","Console","Presets","Settings"}
    local tab,col=1,1
    local function row(t,id,fn,on,sub)
        local r={t=t,id=id,fn=fn,on=on,page=tab,col=col,sub=sub}
        table.insert(rows,r)
        if id then registry[id]=r end
        return r
    end
    local function header(t) local r=row(t) r.kind="head" return r end
    local function tip(t,sub) local r=row(t,nil,nil,nil,sub) r.kind="tip" return r end
    local function field(t,k,sub) row(t,nil,nil,nil,sub).field=k end
    local n=Core.count(p)
    header("Leveling  /  Dev build")
    row("Auto Farm Level","farm",function()
        farm:toggle()
        farm.weapon=p.flags.sword and "Sword" or "Melee"
    end,farm.active,farm:status()).farm=true
    row("Weapon","weapon",function()
        Core.toggle(p.flags,"sword")
        farm.weapon=p.flags.sword and "Sword" or "Melee"
        farm.combat:release()
        farm.combat.weapon=farm.weapon
    end).value=p.flags.sword and "Sword" or "Melee"
    col=2
    header("Session")
    tip("Observed progress",farm:summary()).summary=true
    tip("Quest selection","Start near the quest giver. If a dialog opens, select the target shown here. English quest text required.")
    tab=2 col=1
    header(player.DisplayName or "Player")
    for _,k in ipairs({"Level","Beli","Fragments"}) do row(k).stat=k end
    header("Progress")
    local overview=row("Overview")
    overview.goal=0 overview.selected=focusPath==0
    for j,path in ipairs(Planner.paths) do
        local r=row(path[1]) r.goal=j r.selected=focusPath==j
    end
    col=2
    local start=#rows+1
    header("Manual progress")
    row("Edit progress","manual",function() Core.toggle(p.flags,"manual") end,p.flags.manual==true)
    if p.flags.manual then
        field("Base level","base","Before bonus levels")
        field("Secrets completed","secrets","0 to 40, manual count")
        row("Level target","goal",function() p.goal=p.goal==3000 and 2800 or 3000 end).value=tostring(p.goal)
    end
    header("Estimate")
    local level=Planner.level(p)
    row("Level   "..level.." / "..p.goal).ratio=level/p.goal
    row("Island Secrets   "..n.." / 40").ratio=n/40
    tip("Manual tracking","Turn on Edit progress to enter mastery under each goal. Checklists do not start farming.")
    for i=start,#rows do rows[i].path=0 end
    for j,path in ipairs(Planner.paths) do
        local first,count=Planner.status(p,path)
        header("Checklist   "..count.." / "..(#path-1)).path=j
        tip("Next step",first).path=j
        for k=2,#path do
            local v=path[k]
            local key=v[1]
            local ok,left=Planner.check(p,v)
            if left then
                local amount=v[2]
                row(key.." / "..amount,"req."..key.."."..amount,function()
                    local id="req."..key.."."..amount
                    p.flags[id..".yes"]=not ok or nil
                    p.flags[id..".no"]=ok or nil
                end,ok==true,v[3])
                rows[#rows].path=j
                if p.flags.manual and (amount==400 or amount==350) then rows[#rows].amountKey=key end
            else
                row(key,"check."..key,function() Core.toggle(p.done,key) end,ok==true,v[3])
            end
            rows[#rows].path=j
        end
    end
    tab=3 col=1
    header("Floating buttons")
    row("Show menu","menu",function() win.Visible=not win.Visible end,win.Visible)
    row("Opacity","alpha",function() p.alpha=p.alpha>=.55 and .05 or p.alpha+.10 end).value=math.floor(100-p.alpha*100+.5).."%"
    col=2 header("My shortcuts")
    tab=4 col=1
    header("Local report")
    row("Auto report","report.auto",function()
        Core.toggle(p.flags,"reportOff")
        diag.nextAt=diag.time+600
    end,not p.flags.reportOff,nil)
    tip("10 minute interval","Replaces clipboard text if supported.")
    row("Generate report","report.copy",function() return reportNow("manual") end,nil,diag.result)
    if diag.last then row("View report","report.view",preview) end
    row("Clear history","clear",function() logs={} end)
    col=2 header("Performance")
    tip(runtime.."   /   "..(memory and "RAM" or "JSON"),perfText())
    rows[#rows].metrics=true
    header("Recent activity")
    for _,s in ipairs(logs) do row(s).kind="log" end
    tab=5 col=1
    header("Manage presets")
    field("Preset name","profile")
    for _,op in ipairs({"new","copy","rename"}) do
        row(({new="Create",copy="Duplicate",rename="Rename"})[op],"profile."..op,function() return profile(op) end)
    end
    col=2 header("Saved presets")
    local names={}
    for name in pairs(db.profiles) do table.insert(names,name) end
    table.sort(names)
    for _,name in ipairs(names) do row(name,"select."..name,function() setProfile(name) end,name==db.current) end
    header("Maintenance")
    row("Delete preset • type DELETE","delete",function()
        if p.values.profile~="DELETE" then return "Confirm in Preset name" end
        for name in pairs(db.profiles) do
            if name~=db.current then db.profiles[db.current]=nil setProfile(name) return end
        end
        return "Keep at least one preset"
    end)
    row("Reset preset • type RESET","reset",function()
        if p.values.profile~="RESET" then return "Confirm in Preset name" end
        db.profiles[db.current]=Core.new() setProfile(db.current)
    end)
    if not memory then
    row("Export  /  Farol-share.json","export",function()
        if memory then return "Storage unavailable" end
        writefile("Farol-share.json",http:JSONEncode({version=1,current="Share",profiles={Share=p}}))
    end)
    row("Import as new preset","import",function()
        local n=nameInput()
        local d=read("Farol-share.json")
        if not n or not d then return "Check file and preset name" end
        db.profiles[n]=d.profiles[d.current] setProfile(n)
    end)
    end
    tab=6 col=1
    header("Appearance")
    row("Theme","theme",function() p.theme=p.theme%3+1 end).value=palette[1]
    row("Window size","resize",function() p.scale=p.scale<=.76 and 1 or p.scale-.12 end).value=math.floor(p.scale*100+.5).."%"
    col=2 header("Window and stats")
    row("Stats bar","hud",function() Core.toggle(p.flags,"noHud") end,not p.flags.noHud)
    row("Refresh every","perf",function() p.mode=p.mode%3+1 end).value=({"2 s","1 s","0.65 s"})[p.mode]
    tip("Current preset",db.current.."   /   "..(memory and "RAM" or "JSON"))
    keys.available=registry
end

local hud
local function updateStatus()
    local secs=math.max(0,math.ceil(diag.nextAt-diag.time))
    local clock=p.flags.reportOff and "OFF" or (tostring(100+math.floor(secs/60)):sub(-2)..":"..tostring(100+secs%60):sub(-2))
    status.Text=keys.capture and "Press a key. Esc cancels." or
        ((logs[1] or db.current).."    /    "..clock)
    if hud then hud.Text=metrics.ping.." ms   |   "..metrics.fps.." fps" end
end
local function switch(parent,x,y,on)
    local o=tile(parent,x,y,39,20,on and accent or palette[5],10)
    tile(o,on and 21 or 2,2,16,16,fg,8)
    o.Name=on and "On" or "Off"
end
local function action(parent,id,name,x,y,callback,selected)
    local b=btn(parent,"",x,y,35,35,callback)
    b.Name=id b.BackgroundTransparency=selected and .05 or .48
    if selected then b.BackgroundColor3=accent end
    stroke(b,fg,.83)
    icon(b,name,7,7,fg)
    return b
end
local function brand(parent,x,y,d,c,a)
    ring(parent,x,y,d,c,a,math.max(2,d*.07))
    tile(parent,x+d*.25,y+d*.27,d*.50,d*.105,c,2,a)
    tile(parent,x+d*.45,y+d*.35,d*.10,d*.42,c,2,a)
end
local function decor(w,h)
    art:ClearAllChildren()
    size(art,0,0,w,h)
    art.ClipsDescendants=true
    gradient.Color=ColorSequence.new(black,palette[3])
    local cx,cy=w-103,h-85
    local glow=rgb(255,191,184)
    for i,d in ipairs({223,314,440,630}) do ring(art,cx-d/2,cy-d/2,d,glow,.78+i*.045,1.5) end
    brand(art,cx-73,cy-73,146,glow,.81)
    for i=1,53 do
        local d=i%3==0 and 2 or 1
        tile(art,12+(i*397)%(w-24),9+(i*i*83)%(h-18),d,d,fg,1,.48+i%5*.1)
    end
end
local navIcons={"home","profile","key","terminal","items","gear"}
local function chrome(w,h,small)
    top:ClearAllChildren()
    size(top,0,0,w,70)
    brand(top,16,14,36,accent,0)
    label(top,"Terrarium",58,10,124,26,21,fg,true)
    label(top,"BLOX FRUITS",59,34,120,14,10,muted,true)
    if not small then
        local badge=tile(top,179,19,44,24,panel,8,.2)
        stroke(badge,accent,.38)
        label(badge,"1.3d",0,0,44,24,12,fg,true).TextXAlignment=Enum.TextXAlignment.Center
    end
    hud=nil
    local x=w-51
    local function tool(name,fn,on)
        action(top,"Tool_"..name,name,x,13,fn,on)
        x=x-42
    end
    tool("cross",function() save() gui:Destroy() end)
    tool("minus",function() execute("menu") end)
    tool("search",function()
        if searchOpen then go(page) return end
        editing=nil keys.capture=nil searchOpen=true search.Visible=true
        render(true) search:CaptureFocus()
    end,searchOpen)
    if not small then
        tool("terminal",function() go(4) end,page==4)
    end
    if not p.flags.noHud and not searchOpen then
        local bar=tile(top,small and w-151 or x-101,small and 52 or 13,136,small and 17 or 35,black,9,.26)
        icon(bar,"chart",5,small and -2 or 7,accent)
        hud=label(bar,"",29,0,108,small and 17 or 35,11,fg,true)
    end
    size(status,18,50,w-(small and 174 or 35),20)
    size(search,15,9,w-165,43)
    search.PlaceholderText="Search all tabs"
    search.BackgroundColor3=palette[5]
    local compact=small or p.flags.icons
    local rw=compact and 56 or 167
    size(rail,7,74,rw,h-81)
    size(nav,5,6,rw-10,h-143)
    nav.ScrollBarThickness=2 nav.ScrollBarImageColor3=accent
    local offset=nav.CanvasPosition.Y
    nav:ClearAllChildren() foot:ClearAllChildren()
    local step=small and 56 or math.min(49,math.max(43,math.floor((h-143)/#pages)))
    for i,t in ipairs(pages) do
        local active=page==i and query==""
        local b=btn(nav,"",2,(i-1)*step,rw-16,step-5,function() go(i) end)
        b.Name="Tab"..i
        b.TextXAlignment=Enum.TextXAlignment.Left
        b.TextSize=15
        b.TextColor3=active and fg or muted
        icon(b,navIcons[i],compact and 10 or 9,(step-25)/2,b.TextColor3)
        b.BackgroundTransparency=1
        if active then
            b.Font=Enum.Font.GothamBold
            b.BackgroundTransparency=0 b.BackgroundColor3=rgb(255,255,255)
            fade(b,accent,palette[3],14)
        end
        if not compact then label(b,t,39,0,rw-55,step-5,i==2 and 13 or 15,b.TextColor3,active) end
    end
    nav.CanvasSize=UDim2.fromOffset(0,#pages*step)
    nav.CanvasPosition=Vector2.new(0,math.min(offset,math.max(0,#pages*step-h+143)))
    size(foot,5,h-132,rw-10,46)
    if small then
        label(foot,"1.3",12,0,34,43,12,muted)
    else
        local f=btn(foot,"",0,0,rw-10,44,function() Core.toggle(p.flags,"icons") save() render() end)
        f.Name="Compact" f.TextSize=12 f.TextXAlignment=Enum.TextXAlignment.Left
        if not compact then label(f,"Icons only",57,0,94,44,13,muted) end
        switch(f,compact and 3 or 9,12,p.flags.icons)
    end
    return rw+17
end
local function bindControls(o,r,w,y)
    local id=r.id
    local waiting=keys.capture==id
    local active=p.pins[id]
    local b=btn(o,waiting and "Press a key" or p.keys[id] or "Bind key",7,y,w-135,35,function()
        keys.capture=not waiting and id or nil render()
    end)
    b.Name="Bind_"..id b.TextSize=12
    stroke(b,waiting and accent or fg,.65)
    action(o,"Clear_"..id,"cross",w-122,y,function()
        p.keys[id]=nil keys.capture=nil save() render()
    end)
    local fix=btn(o,active and "Unpin" or "Pin",w-81,y,74,35,function()
        keys.capture=nil
        if active then p.pins[id]=nil
        else
            local count=0
            for k in pairs(p.pins) do if registry[k] then count=count+1 end end
            p.pins[id]={x=.02,y=.05+(count%6)*.16}
        end
        save() render()
    end)
    fix.Name="Fix_"..id fix.TextSize=13
end
local function editField(o,r,w,h)
    local k=r.field
    local name=k=="profile"
    local fw=name and w-20 or math.floor(w*.38)
    local field=box(o,"TextBox",p.values[k] or "",w-fw-10,name and 29 or (h-35)/2,fw,35,palette[5])
    field.Name="Field_"..k
    field.PlaceholderText=name and "Enter name" or k=="secrets" and tostring(Core.count(p)) or "0"
    field.ClearTextOnFocus=false
    field.TextWrapped=false
    stroke(field,fg,.86)
    field.FocusLost:Connect(function()
        local s=field.Text
        if name then
            if #s>48 then log("48 bytes maximum") s="" end
        elseif s~="" then
            if s:match("^%d+$") then s=tostring(math.min(k=="base" and 2800 or k=="secrets" and 40 or 1e12,tonumber(s)))
            else log("Enter a whole number") s=p.values[k] or "" end
        end
        if s~=p.values[k] then
            local prefix="req."..(k=="base" and "Level" or k).."."
            for id in pairs(p.flags) do if id:sub(1,#prefix)==prefix then p.flags[id]=nil end end
        end
        field.Text=s p.values[k]=s
        if k=="base" and Planner.value(p,k)<2800 then p.done.s40=nil end
        save() updatePending=true
    end)
end
local function card(r,x,y,w)
    if r.kind=="head" then
        tile(body,x+3,y+10,4,15,accent,2)
        label(body,r.t,x+14,y,w-16,35,14,fg,true)
        return 35
    end
    local hint=r.kind=="tip"
    local id=r.id
    local open=id and editing==id
    local right=id and (r.value and 110 or r.on~=nil and 94 or 49) or r.goal and 35 or 11
    if r.field and r.field~="profile" then right=math.floor(w*.38)+18 end
    local left=hint and 25 or 13
    local tw=w-right-left
    local titleH=math.max(1,math.ceil(#r.t/math.max(1,math.floor(tw/8))))*18
    if r.sub and id then titleH=math.max(31,titleH) end
    local descH=r.sub and (math.max(1,math.ceil(#r.sub/math.floor((r.field and tw or w-30)/7)))+1)*16 or 0
    if r.farm then descH=82 elseif r.summary then descH=100 end
    local h=math.max(51,22+titleH+descH)
    if r.field=="profile" then h=73 end
    if r.ratio then h=titleH+31 end
    local total=h+(open and 43 or 0)+(r.amountKey and 45 or 0)
    local o=tile(body,x,y,w,total,r.selected and palette[3] or panel,12,r.selected and .08 or .29)
    if r.selected then stroke(o,accent,.25) end
    if hint then tile(o,12,13,4,17,rgb(33,208,150),2) end
    local centered=not r.sub and not r.ratio and r.field~="profile"
    local title=label(o,r.t,left,centered and 0 or 10,tw,centered and h or titleH,r.kind=="log" and 12 or 14,fg,hint or r.selected)
    if r.stat then statLines[r.stat]=title title.Text=r.stat.."    "..Farm.stat(player,r.stat) end
    if r.sub then
        local desc=label(o,r.sub,13,13+titleH,r.field and tw or w-26,descH,13,muted)
        desc.TextYAlignment=Enum.TextYAlignment.Top
        if r.farm then farmLine=desc end
        if r.summary then farmSummary=desc end

        if r.metrics then statsLine=desc end
    end
    if r.ratio then
        local track=tile(o,13,h-15,w-26,5,palette[5],3)
        if r.ratio>0 then tile(track,0,0,(w-26)*math.min(1,r.ratio),5,accent,3) end
    elseif r.field then editField(o,r,w,h)
    elseif r.goal then
        icon(o,"go",w-30,h/2-10,muted)
        hit(o,"Goal"..r.goal,0,0,w,h,function() focusPath=r.goal go(2,true) end)
    elseif id then
        local cy=r.sub and 23 or h/2
        if r.on~=nil then switch(o,w-51,cy-10,r.on) end
        if r.value then
            label(o,r.value,w-71,cy-14,60,28,13,fg,true).TextXAlignment=Enum.TextXAlignment.Right
        end
        hit(o,"Run_"..id,0,0,w,h,function() execute(id) end)
        local px=w-right+4
        local b=hit(o,"Pin_"..id,px-5,cy-21,40,42,function()
            keys.capture=nil editing=not open and id or nil render()
        end)
        tile(b,6,7,28,28,palette[5],8,.25)
        icon(b,"pin",10,11,(open or p.pins[id] or p.keys[id]) and accent or muted)
        if r.amountKey then
            local line=box(o,"Frame","",0,h,w,45)
            label(line,"Mastery",13,0,90,45,13,muted)
            editField(line,{field=r.amountKey},w,45)
            h=h+45
        end
        if open then bindControls(o,r,w,h) end
    end
    return total+7
end
local function contents(w,h,small,reset)
    local previous=body.CanvasPosition.Y
    body:ClearAllChildren()
    statsLine=nil farmLine=nil farmSummary=nil statLines={}
    local column=math.floor((w-(small and 12 or 22))/(small and 1 or 2))
    local lists={{},{}}
    local function add(r,c) table.insert(lists[c],r) end
    local count=0
    local found={}
    for _,r in ipairs(rows) do
        if query~="" then
            local text=string.lower(r.t.." "..(r.island or "").." "..(r.sub or ""))
            if (r.id or r.field or r.goal) and not found[r.id or r.field or r.goal] and text:find(query,1,true) then
                found[r.id or r.field or r.goal]=true
                add(r,1+count%2) count=count+1
            end
        elseif r.page==page and (not r.path or r.path==focusPath) and not r.hidden then
            add(r,r.col)
        elseif page==3 and r.id and not found[r.id] and (p.keys[r.id] or p.pins[r.id]) then
            found[r.id]=true add({t=r.t,sub=p.keys[r.id] or "Pinned",kind="log"},2)
        end
    end
    if page==3 and query=="" and #lists[2]==1 then
        add({kind="tip",t="No shortcuts",sub="Tap the pin next to an action."},2)
    end
    if query~="" and count==0 then add({kind="tip",t="No results"},1) end
    local high,anchor=0
    for c,list in ipairs(lists) do
        local x=small and 1 or 1+(c-1)*(column+10)
        local y=small and high or 0
        for _,r in ipairs(list) do
            y=y+card(r,x,y,column)
            if r.id and r.id==editing then anchor=y end
        end
        high=math.max(y,high)
    end
    body.CanvasSize=UDim2.fromOffset(0,high+4)
    local pos=reset and 0 or previous
    if anchor and (anchor>pos+h or anchor<pos) then pos=anchor-h end
    body.CanvasPosition=Vector2.new(0,math.max(0,math.min(pos,high+4-h)))
end
local lastArt
render=function(reset)
    updatePending=false
    colors() populate()
    local screen=gui.AbsoluteSize
    local _,_,w,h,scale,small=Core.layout(screen.X,screen.Y,p.scale)
    zoom.Scale=scale
    win.Size=UDim2.fromOffset(w,h)
    local artKey=w.."/"..h.."/"..palette[1]
    if artKey~=lastArt then decor(w,h) lastArt=artKey end
    local x=chrome(w,h,small)
    size(body,x,74,w-x-7,h-84)
    body.ScrollBarImageColor3=accent
    contents(w-x-7,h-84,small,reset)
    overlay:ClearAllChildren()
    for id,pos in pairs(p.pins) do
        local r=registry[id]
        if r then pin(id,id=="menu" and "TERRARIUM" or (id=="farm" and farm.active and "Stop Farm" or r.t),pos,128) end
    end
    if not win.Visible and not p.pins.menu then pin("menu","TERRARIUM",{x=.04,y=.28},113) end
    updateStatus()
end

execute=function(id)
    local r=registry[id]
    if not r then return end
    if keys.capture then keys.capture=nil if id~="farm" or not farm.active then render() return end end
    diag.actions=diag.actions+1
    local label=id:match("^select%.") and "select.profile" or id
    Report.event(diag,"run "..label)
    local ok,msg=pcall(r.fn)
    if not ok then diag.errors=diag.errors+1 Report.event(diag,"error "..label) end
    log(ok and (msg or r.t:match("^[^\n]+")) or ("Error / "..tostring(msg)))
    save()
    render()
end
link(UIS.InputBegan,function(input,processed)
    if (modal and modal.Parent) or input.UserInputType~=Enum.UserInputType.Keyboard then return end
    local op,id=keys:down(input.KeyCode.Name,UIS:GetFocusedTextBox()~=nil,processed)
    if op=="run" then execute(id)
    elseif op then
        if op=="conflict" then log("In use / "..(registry[id] and registry[id].t or id))
        elseif op=="bound" then save() log("Key / "..input.KeyCode.Name)
        else log("Cancelled") end
        render()
    end
end)
link(search:GetPropertyChangedSignal("Text"),function()
    editing=nil keys.capture=nil query=string.lower(search.Text) render(true)
end)
link(gui:GetPropertyChangedSignal("AbsoluteSize"),function()
    if not UIS:GetFocusedTextBox() then render() end
end)
local elapsed,frames=0,0
link(game:GetService("RunService").Heartbeat,function(dt)
    if not live then return end
    if farm.active then
        local prior=farm.state
        local err=farm:tick(dt,player,workspace,players,UIS:GetFocusedTextBox()~=nil or (modal and modal.Parent) or keys.capture)
        if err then log(err) diag.errors=diag.errors+1 end
        if not farm.active then
            log(farm.message)
            if not err then diag.errors=diag.errors+1 end
            if not activeDrag and not UIS:GetFocusedTextBox() then render() else updatePending=true end
        end
        if prior~=farm.state then Report.event(diag,"farm "..farm.state) end
        if farmLine then farmLine.Text=farm:status() end
        if farmSummary then farmSummary.Text=farm:summary() end
    end
    if Report.advance(diag,dt,p.flags.reportOff) then
        log(reportNow("automatic"))
        if win.Visible and page==4 then updatePending=true end
    end
    elapsed=elapsed+dt frames=frames+1
    if elapsed<({2,1,.65})[p.mode] then return end
    metrics.fps=math.floor(frames/elapsed+.5)
    elapsed,frames=0,0
    pcall(function() metrics.mem=math.floor(gcinfo()/1024) end)
    pcall(function() metrics.ping=math.floor(player:GetNetworkPing()*1000) end)
    Report.sample(diag,metrics)
    for k,line in pairs(statLines) do line.Text=k.."    "..Farm.stat(player,k) end
    if statsLine and statsLine.Parent then statsLine.Text=perfText() end

    if win.Visible and not activeDrag and not keys.capture and not UIS:GetFocusedTextBox() then
        if updatePending then render() else updateStatus() end
    end
end)
log("Terrarium 1.3 dev")
render(true)
return gui
