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
function R.format(r,p,env)
    local lines={"TERRARIUM 1.3 | LOCAL DIAGNOSTICS","Session "..math.floor(r.time).."s • report "..(r.reports+1).." • "..env.reason}
    local function line(s) lines[#lines+1]=s end
    line("Runtime "..env.runtime.." | touch "..tostring(env.touch).." | keyboard "..tostring(env.keyboard))
    line("Screen "..env.width.."x"..env.height.." | page "..env.page.." | visible "..tostring(env.visible))
    line("Storage "..env.storage.." | connections "..env.connections.." | mode "..p.mode.." | scale "..p.scale)
    line("Actions "..r.actions.." | errors "..r.errors)
    line("Minimum / mean / maximum since launch or profile change")
    for _,k in ipairs({"fps","ping","mem"}) do
        local s=r.stats[k]
        local label=({fps="Heartbeat Hz",ping="Ping ms",mem="Lua MB"})[k]
        line(label.."   "..(s and (s.min.." / "..math.floor(s.total/s.count+.5).." / "..s.max.." ("..s.count..")") or "no samples"))
    end
    local n=Core.count(p)
    line("MANUAL LOG | target "..p.goal.." | estimated level "..Planner.level(p).." | secrets "..n.."/40")
    for _,path in ipairs(Planner.paths) do
        local first,count=Planner.status(p,path)
        line(path[1].."   "..count.."/"..(#path-1).." | "..first)
        if count<#path-1 then
            local missing={}
            for j=2,#path do
                local ok,left=Planner.check(p,path[j])
                if not ok then missing[#missing+1]=path[j][1]..(left and " ("..left..")" or "") end
            end
            line("Remaining "..table.concat(missing,", "))
        end
    end
    local binds,pins={},0
    for key in pairs(p.pins) do if env.registry[key] then pins=pins+1 end end
    for key,v in pairs(p.keys) do
        if env.registry[key] and not key:match("^select%.") and v:match("^%w+$") then binds[#binds+1]=key.."="..v end
    end
    table.sort(binds)
    line("Pinned buttons "..pins.." | shortcuts "..table.concat(binds,", "))
    line("Recent events")
    for _,event in ipairs(r.events) do line(event) end
    return table.concat(lines,"\n")
end
return R
