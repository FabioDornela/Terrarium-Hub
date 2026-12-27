-- Terrarium 1.3 dev | local quest controller | no external downloads
local Core = (function()
local C={}
function C.new()
    return {keys={},pins={},values={},done={},flags={},scale=1,alpha=0.05,mode=2,goal=3000,theme=1}
end
function C.defaults()
    return {version=1,current="Main",profiles={Main=C.new(),["Secondary"]=C.new()}}
end
function C.clean(raw)
    if type(raw)~="table" then return nil end
    local p=C.new()
    local migrated={["Godhuman obtido"]="Godhuman unlocked",["CDK obtida"]="CDK unlocked",["Haunted Castle • Lua cheia"]="Haunted Castle • Full moon",["Placas do cemitério"]="Graveyard signs",["Troféus e jardim"]="Trophies and garden",["Pisos e tubos"]="Tiles and pipes",["Skull Guitar obtida"]="Skull Guitar unlocked",["Alavanca"]="Lever",["Lua cheia e três raças"]="Full moon and three races",["Primeira Trial"]="First Trial",["V4 obtida"]="V4 unlocked"}
    local seen={}
    for _,field in ipairs({"keys","pins","values","done","flags"}) do
        local data=raw[field]
        if type(data)=="table" then
            for id,v in pairs(data) do
                if type(id)=="string" and #id<=120 then
                    local key=id:match("^check%.(.+)")
                    local id=key and migrated[key] and "check."..migrated[key] or migrated[id] or id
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
        if n and n>=range[1] and n<=range[2] then p[k]=(k=="mode" or k=="theme") and math.floor(n) or n end
    end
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
                if key==v and other~=id then
                    if not self.available or self.available[other] then return "conflict",other end
                    self.p.keys[other]=nil
                end
            end
            self.p.keys[id]=key
            return "bound",id
        end
        if not blocked then
            for id,v in pairs(self.p.keys) do if v==key and (not self.available or self.available[id]) then return "run",id end end
        end
    end
    function k:up(key) self.held[key]=nil end
    return k
end
function C.toggle(map,id) map[id]=not map[id] or nil end
function C.count(p)
    if p.values.secrets then return math.min(40,math.max(0,math.floor(tonumber(p.values.secrets) or 0))) end
    local n=0
    for i=1,39 do if p.done["s"..i] then n=n+1 end end
    if n==39 and p.done.s40 then n=n+1 end
    return n
end
function C.secret(p,i,liveLevel)
    if i==40 and not p.done.s40 and (C.count(p)<39 or math.max(tonumber(liveLevel) or 0,tonumber(p.values.base) or 0)<2800) then return false end
    C.toggle(p.done,"s"..i)
    if i<40 and not p.done["s"..i] then p.done.s40=nil end
    return true
end
function C.layout(width,height,scale)
    local small=width<height*1.28 or width<570
    local w=small and 414 or 760
    local fit=math.max(.01,math.min(1.18,(width-12)/w,(height-12)/(small and 360 or 340)))
    local h=math.max(300,math.min(small and 810 or 485,math.floor((height-12)/fit)))
    local zoom=fit*scale
    return w*zoom,h*zoom,w,h,zoom,small
end
return C
end)()
local Planner = (function()
local P={}
P.paths={
 {"Godhuman",{"Dark Step",400},{"Electric",400},{"Water Kung Fu",400},{"Dragon Breath",400},
 {"Superhuman",400,"300 mastery in all four basic styles"},{"Death Step",400,"Library Key"},
 {"Electric Claw",400,"Previous Hero"},{"Sharkman Karate",400,"Water Key"},{"Dragon Talon",400,"Fire Essence"},
 {"Fish Tail",20},{"Magma Ore",20},{"Dragon Scale",10},{"Mystic Droplet",10},
 {"Beli",5000000},{"Fragments",5000},{"Godhuman unlocked"}},
 {"CDK",{"Level",2200},{"Yama",350,"Elite Pirates / Player Hunters"},{"Tushita",350,"Longma and torch puzzle"},
 {"Dock Legend"},{"Sense of Duty"},{"Soulless","", "Cake Queen"},{"Pain and Suffering"},{"Haze of Misery"},
 {"Fear the Reaper","","Soul Reaper"},{"Cursed Skeleton Boss"},{"CDK unlocked"}},
 {"Skull Guitar",{"Level",2300},{"Haunted Castle • Full moon"},{"Zombies"},{"Graveyard signs"},{"Ghost"},
 {"Trophies and garden"},{"Tiles and pipes"},{"Bones",500},{"Ectoplasm",250},{"Dark Fragment",1},{"Fragments",5000},{"Skull Guitar unlocked"}},
 {"Race V4",{"Race V3"},{"rip_indra"},{"Mirror Fractal"},{"Temple of Time"},{"Blue Gear"},{"Lever"},
 {"Full moon and three races"},{"First Trial"},{"Ancient Clock"},{"V4 unlocked"}}
}
function P.value(p,key)
    local n=tonumber(p.values[key]) or 0
    return math.max(0,math.min(1e12,math.floor(n)))
end
function P.level(p) return math.min(2800,P.value(p,"base"))+Core.count(p)*5 end
function P.check(p,r)
    if type(r[2])=="number" then
        local id="req."..r[1].."."..r[2]
        if p.flags[id..".yes"] then return true,0 end
        local n=r[1]=="Level" and P.level(p) or P.value(p,r[1])
        return not p.flags[id..".no"] and n>=r[2],math.max(0,r[2]-n)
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
    if P.check(p,path[#path]) then return "Complete",#path-1 end
    return first,complete
end
return P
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
end)()
local Routes = (function()
-- Community level hints, never proof of a quest or a reward. See FONTES.md.
local Q={}
local routes={
    {min=0,giver="Marine Leader",mob="Trainee"},
    {min=0,giver="Bandit Quest Giver",mob="Bandit"},
    {min=10,giver="Adventurer",mob="Monkey"},
    {min=15,giver="Adventurer",mob="Gorilla"},
    {min=30,giver="Pirate Adventurer",mob="Pirate"},
    {min=40,giver="Pirate Adventurer",mob="Brute"},
    {min=60,giver="Desert Adventurer",mob="Desert Bandit"},
    {min=75,giver="Desert Adventurer",mob="Desert Officer"},
    {min=90,giver="Villager",mob="Snow Bandit"},
    {min=100,giver="Villager",mob="Snowman"},
    {min=120,giver="Marine",mob="Chief Petty Officer"},
    {min=150,giver="Sky Adventurer",mob="Sky Bandit"},
    {min=175,giver="Sky Adventurer",mob="Dark Master"},
    {min=190,giver="Jail Keeper",mob="Prisoner"},
    {min=210,giver="Jail Keeper",mob="Dangerous Prisoner"},
    {min=225,giver="Head Jailer",mob="Ruthless Prisoner"},
    {min=250,giver="Colosseum Quest Giver",mob="Toga Warrior"},
    {min=275,giver="Colosseum Quest Giver",mob="Gladiator"},
    {min=300,giver="The Mayor",mob="Military Soldier"},
    {min=325,giver="The Mayor",mob="Military Spy"},
    {min=375,giver="King Neptune",mob="Fishman Warrior"},
    {min=400,giver="King Neptune",mob="Fishman Commando"},
    {min=450,giver="Mole",mob="God's Guard"},
    {min=475,giver="Mole",mob="Shanda"},
    {min=525,giver="Sky Quest Giver 2",mob="Royal Squad"},
    {min=550,giver="Sky Quest Giver 2",mob="Royal Soldier"},
    {min=625,giver="Freezeburg Quest Giver",mob="Galley Pirate"},
    {min=650,giver="Freezeburg Quest Giver",mob="Galley Captain"},
    {min=700,giver="Area 1 Quest Giver",mob="Raider"},
    {min=725,giver="Area 1 Quest Giver",mob="Mercenary"},
    {min=775,giver="Area 2 Quest Giver",mob="Swan Pirate"},
    {min=800,giver="Area 2 Quest Giver",mob="Factory Staff"},
    {min=875,giver="Marine Quest Giver",mob="Marine Lieutenant"},
    {min=900,giver="Marine Quest Giver",mob="Marine Captain"},
    {min=950,giver="Graveyard Quest Giver",mob="Zombie"},
    {min=975,giver="Graveyard Quest Giver",mob="Vampire"},
    {min=1000,giver="Snow Quest Giver",mob="Snow Trooper"},
    {min=1050,giver="Snow Quest Giver",mob="Winter Warrior"},
    {min=1100,giver="Ice Quest Giver",mob="Lab Subordinate"},
    {min=1125,giver="Ice Quest Giver",mob="Horned Warrior"},
    {min=1175,giver="Fire Quest Giver",mob="Magma Ninja"},
    {min=1200,giver="Fire Quest Giver",mob="Lava Pirate"},
    {min=1250,giver="Rear Crew Quest Giver",mob="Ship Deckhand"},
    {min=1275,giver="Rear Crew Quest Giver",mob="Ship Engineer"},
    {min=1300,giver="Front Crew Quest Giver",mob="Ship Steward"},
    {min=1325,giver="Front Crew Quest Giver",mob="Ship Officer"},
    {min=1350,giver="Frost Quest Giver",mob="Arctic Warrior"},
    {min=1375,giver="Frost Quest Giver",mob="Snow Lurker"},
    {min=1425,giver="Forgotten Quest Giver",mob="Sea Soldier"},
    {min=1450,giver="Forgotten Quest Giver",mob="Water Fighter"},
    {min=1500,giver="Pirate Port Quest Giver",mob="Pirate Millionaire"},
    {min=1525,giver="Pirate Port Quest Giver",mob="Pistol Billionaire"},
    {min=1575,giver="Dragon Crew Quest Giver",mob="Dragon Crew Warrior"},
    {min=1600,giver="Dragon Crew Quest Giver",mob="Dragon Crew Archer"},
    {min=1625,giver="Hydra Town Quest Giver",mob="Hydra Enforcer"},
    {min=1650,giver="Hydra Town Quest Giver",mob="Venomous Assailant"},
    {min=1700,giver="Marine Tree Quest Giver",mob="Marine Commodore"},
    {min=1725,giver="Marine Tree Quest Giver",mob="Marine Rear Admiral"},
    {min=1775,giver="Turtle Adventure Quest Giver",mob="Fishman Raider"},
    {min=1800,giver="Turtle Adventure Quest Giver",mob="Fishman Captain"},
    {min=1825,giver="Deep Forest Quest Giver",mob="Forest Pirate"},
    {min=1850,giver="Deep Forest Quest Giver",mob="Mythological Pirate"},
    {min=1900,giver="Deep Forest Area 2 Quest Giver",mob="Jungle Pirate"},
    {min=1925,giver="Deep Forest Area 2 Quest Giver",mob="Musketeer Pirate"},
    {min=1975,giver="Haunted Castle Quest Giver 1",mob="Reborn Skeleton"},
    {min=2000,giver="Haunted Castle Quest Giver 1",mob="Living Zombie"},
    {min=2025,giver="Haunted Castle Quest Giver 2",mob="Demonic Soul"},
    {min=2050,giver="Haunted Castle Quest Giver 2",mob="Possessed Mummy"},
    {min=2075,giver="Peanut Quest Giver",mob="Peanut Scout"},
    {min=2100,giver="Peanut Quest Giver",mob="Peanut President"},
    {min=2125,giver="Ice Cream Quest Giver",mob="Ice Cream Chef"},
    {min=2150,giver="Ice Cream Quest Giver",mob="Ice Cream Commander"},
    {min=2200,giver="Cake Quest Giver 1",mob="Cookie Crafter"},
    {min=2225,giver="Cake Quest Giver 1",mob="Cake Guard"},
    {min=2250,giver="Cake Quest Giver 2",mob="Baking Staff"},
    {min=2275,giver="Cake Quest Giver 2",mob="Head Baker"},
    {min=2300,giver="Chocolate Quest Giver 1",mob="Cocoa Warrior"},
    {min=2325,giver="Chocolate Quest Giver 1",mob="Chocolate Bar Battler"},
    {min=2350,giver="Chocolate Quest Giver 2",mob="Sweet Thief"},
    {min=2375,giver="Chocolate Quest Giver 2",mob="Candy Rebel"},
    {min=2400,giver="Candy Cane Quest Giver",mob="Candy Pirate"},
    {min=2425,giver="Candy Cane Quest Giver",mob="Snow Demon"},
    {min=2450,giver="Tiki Quest Giver 1",mob="Isle Outlaw"},
    {min=2475,giver="Tiki Quest Giver 1",mob="Island Boy"},
    {min=2500,giver="Tiki Quest Giver 2",mob="Sun-kissed Warrior"},
    {min=2525,giver="Tiki Quest Giver 2",mob="Isle Champion"},
    {min=2550,giver="Tiki Quest Giver 3",mob="Serpent Hunter"},
    {min=2575,giver="Tiki Quest Giver 3",mob="Skull Slayer"},
    {min=2600,giver="Submerged Quest Giver 1",mob="Reef Bandit"},
    {min=2625,giver="Submerged Quest Giver 1",mob="Coral Pirate"},
    {min=2650,giver="Submerged Quest Giver 2",mob="Sea Chanter"},
    {min=2675,giver="Submerged Quest Giver 2",mob="Ocean Prophet"},
    {min=2675,giver="Submerged Quest Giver 3",mob="High Disciple"},
    {min=2700,giver="Submerged Quest Giver 3",mob="Grand Devotee"},
}
local function clean(s)
    return (s:lower():gsub("<.->"," "):gsub("%b[]"," "):gsub("[^%w%s]",""):gsub("%s+"," "):match("^%s*(.-)%s*$"))
end
Q.clean=clean
local byName,byGiver={},{}
for _,r in ipairs(routes) do
    local giver=clean(r.giver)
    byGiver[giver]=byGiver[giver] or {}
    table.insert(byGiver[giver],r)
    local name=clean(r.mob)
    byName[name]=r
    byName[name.."s"]=r
    byName[name.."es"]=r
    if name:sub(-1)=="f" then byName[name:sub(1,-2).."ves"]=r end
end
byName["snowmen"]=byName.snowman
byName["military spies"]=byName["military spy"]
byName["possessed mummies"]=byName["possessed mummy"]
function Q.forLevel(level,marine)
    if level<10 then return routes[marine and 1 or 2] end
    for i=#routes,1,-1 do if level>=routes[i].min then return routes[i] end end
end
function Q.forGiver(level,giver,marine)
    local choices=byGiver[clean(giver)]
    if not choices then return end
    for i=#choices,1,-1 do
        local r=choices[i]
        if level>=r.min and (r.min>0 or marine==(r.mob=="Trainee")) then
            return r
        end
    end
end
function Q.fromName(name)
    return byName[clean(name)]
end
-- Only consume visible kill objectives with a real counter.
function Q.parse(s)
    local line=s:gsub("<.->"," "):gsub("%s+"," "):lower()
    local a,b=line:match("(%d+)%s*/%s*(%d+)")
    if not a then return end
    a,b=tonumber(a),tonumber(b)
    if b==0 or a>b then return end
    local target=line:match("defeat%s+(.+)") or line:match("kill%s+(.+)") or line
    target=target:gsub("%b[]"," "):gsub("%(?%s*%d+%s*/%s*%d+%s*%)?.*$",""):gsub("^%s*%d+%s+","")
    local route=Q.fromName(target)
    if route then return {route=route,count=a,total=b} end
end
return Q
end)()
local Farm = (function()
-- Adapted MIT components. See FONTES.md for blob IDs.
--[[
MIT License

Copyright (c) 2026 UnknownHub

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.


MIT License

Copyright (c) 2026 Urvoge

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.


MIT License

Copyright (c) 2026 samueldavi1520samuxx-lab

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

]]
local Farm={}
Farm.__index=Farm
function Farm.new()
    return setmetatable({active=false,delay=0,message="Off",hits=0},Farm)
end

-- Corny, AutoFarmLevelLogic.nearestEnemy. Limit the search to a fixed area.
local function nearestEnemy(enemies,here,origin,mob,players,radius)
    local best,bestDist=nil,math.huge
    for _,enemy in ipairs(enemies:GetChildren()) do
        if enemy:IsA("Model") and (enemy.Name==mob or (mob and Routes.clean(enemy.Name)==Routes.clean(mob))) then
            local hum=enemy:FindFirstChildOfClass("Humanoid")
            local part=enemy:FindFirstChild("HumanoidRootPart")
            if hum and part and hum.Health>0 and not players:GetPlayerFromCharacter(enemy) then
                local dist=(part.Position-here.Position).Magnitude
                if dist<bestDist and (part.Position-origin).Magnitude<=(radius or 80) then
                    best,bestDist=enemy,dist
                end
            end
        end
    end
    return best,bestDist
end

-- UnknownHub, autoEquipSelectedWeapon. Keep a manually selected sword or melee.
local styles={Combat=true,["Dark Step"]=true,Electric=true,["Water Kung Fu"]=true,
    Superhuman=true,["Death Step"]=true,["Sharkman Karate"]=true,["Electric Claw"]=true,
    ["Dragon Talon"]=true,Godhuman=true,["Sanguine Art"]=true,["Dragon Breath"]=true}
local function isMatching(tool)
    return tool and tool:IsA("Tool") and (tool.ToolTip=="Melee" or styles[tool.Name])
end
local function equip(player,char,hum,kind)
    local held=char:FindFirstChildOfClass("Tool")
    local function matches(t)
        if not t or not t:IsA("Tool") then return false end
        if kind=="Sword" then return t.ToolTip=="Sword" end
        if kind=="Melee" then return isMatching(t) end
        return isMatching(t) or t.ToolTip=="Sword"
    end
    if matches(held) then return held end
    local bp=player:FindFirstChild("Backpack")
    if bp then
        for _,tool in ipairs(bp:GetChildren()) do
            if matches(tool) then
                hum:EquipTool(tool)
                return nil,"Equipping "..tool.Name
            end
        end
    end
    return nil,"Equip "..(kind or "a sword or melee style")
end

-- Black Hub, U:GetStat. Prefer Data, allow leaderstats, distinguish missing from zero.
local function stat(player,name)
    if not player.FindFirstChild then return "?" end
    for _,folder in ipairs({"Data","leaderstats"}) do
        local ls=player:FindFirstChild(folder)
        local v=ls and ls:FindFirstChild(name)
        if v and v:IsA("ValueBase") and type(v.Value)=="number" then return v.Value end
    end
    return "?"
end
Farm.stat=stat
function Farm.stats(player)
    if not player.FindFirstChild then return "Stats unavailable" end
    return "Lv "..stat(player,"Level").."   Beli "..stat(player,"Beli").."   Frags "..stat(player,"Fragments")
end
function Farm:release()
    local moved,used=self.moved,self.used
    self.moved=nil self.used=nil
    if moved then pcall(function() moved:Move(Vector3.zero,false) end) end
    if used then pcall(function() used:Deactivate() end) end
end
function Farm:stop(reason)
    self.active=false
    self:release()
    self.char=nil self.origin=nil self.mob=nil self.target=nil
    self.message=reason or "Off"
end
function Farm:toggle()
    if self.active then self:stop() else
        self.active=true self.delay=0 self.hits=0 self.message="Searching for an NPC"
    end
end
local function step(self,player,world,players)
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local here=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not here or hum.Health<=0 or (self.char and char~=self.char) then
        self:stop("Character unavailable") return
    end
    self.char=char self.origin=self.origin or here.Position
    if (here.Position-self.origin).Magnitude>(self.radius or 80)+10 then self:stop("Outside farm area") return end
    local enemies=world and world:FindFirstChild("Enemies")
    if not enemies then self:stop("Enemies folder unavailable") return end
    local enemy,dist=nearestEnemy(enemies,here,self.origin,self.mob,players,self.radius)
    if not enemy then
        self:release() self.target=nil
        self.message=self.mob and "Waiting for respawn" or "No NPC within 80 studs"
        return
    end
    self.enemyHum=enemy:FindFirstChildOfClass("Humanoid")
    local tool,reason=equip(player,char,hum,self.weapon)
    if not tool then self:release() self.message=reason return end
    if dist>5 then
        if self.used then self:release() end
        if enemy~=self.target or dist<self.best-1 then
            self.target=enemy self.best=dist self.stuck=0
        else
            self.stuck=self.stuck+1
            if self.stuck>=16 then self:stop("Path blocked") return end
        end
        self.moved=hum
        hum:MoveTo(enemy:FindFirstChild("HumanoidRootPart").Position)
        self.message="Walking to target"
        return
    end
    self.target=nil
    self:release()
    if not tool.Enabled then self.message="Waiting for weapon" return end
    -- Black Hub U:Attack, only standard Tool activation.
    self.used=tool
    tool:Activate()
    self.hits=self.hits+1
    self.message="Attack attempts "..self.hits
end
function Farm:tick(dt,player,world,players,paused)
    if not self.active then return end
    if paused then
        self:release() self.message="Paused during input" return
    end
    self.delay=self.delay-dt
    if self.delay>0 then return end
    self.delay=.45
    local ok,err=pcall(step,self,player,world,players)
    if not ok then self:stop("Farm error") return tostring(err) end
end
return Farm
end)()
local Level = (function()
-- Quest controller. No network calls, private game modules or internal input services.
-- The visible quest and player stats are authoritative. Manual fields are never read.
local Level={}
Level.__index=Level
local function number(player,name)
    local n=Farm.stat(player,name)
    if type(n)=="number" then return n end
    return nil
end

local function snapshot(player)
    return {level=number(player,"Level"),xp=number(player,"Exp") or number(player,"XP"),
        cash=number(player,"Beli")}
end

local function readObjective(player)
    local gui=player:FindFirstChildOfClass("PlayerGui")
    local main=gui and gui:FindFirstChild("Main")
    local quest=main and main:FindFirstChild("Quest")
    if not quest or not quest:IsA("GuiObject") or (main:IsA("ScreenGui") and not main.Enabled) then
        return nil,"Quest HUD unavailable"
    end
    if not quest.Visible then return nil end
    local pieces={}
    for _,line in ipairs(quest:GetDescendants()) do
        if line:IsA("TextLabel") and line.Visible then
            local visible,parent=true,line.Parent
            while parent and parent~=quest do
                if parent:IsA("GuiObject") and not parent.Visible then visible=false break end
                parent=parent.Parent
            end
            if visible then
                local obj=Routes.parse(line.Text)
                if obj then return obj end
                if #pieces<12 and #line.Text<180 then pieces[#pieces+1]=line.Text end
            end
        end
    end
    local merged=Routes.parse(table.concat(pieces," "))
    if merged then return merged end
    return nil,"Unsupported quest or HUD language"
end

local function findGiver(world,level,marine,here,players)
    local npcs=world:FindFirstChild("NPCs")
    if not npcs then return end
    local best,part,choice,distance=nil,nil,nil,600
    for _,npc in ipairs(npcs:GetChildren()) do
        local option=npc:IsA("Model") and Routes.forGiver(level,npc.Name,marine)
        if option
            and not players:GetPlayerFromCharacter(npc) then
            local root=npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart or npc:FindFirstChild("Head")
            if root then
                local d=(here.Position-root.Position).Magnitude
                if d<600 and (not choice or option.min>choice.min or (option.min==choice.min and d<distance)) then
                    best,part,choice,distance=npc,root,option,d
                end
            end
        end
    end
    return best,part,distance,choice
end

function Level.new()
    return setmetatable({active=false,state="Stopped",message="Ready",elapsed=0,progressAt=0,
        confirmed=0,hits=0,events={},last="None",combat=Farm.new()},Level)
end

function Level:record(event)
    self.last=event
    self.progressAt=self.elapsed
    self.events[#self.events+1]=math.floor(self.elapsed).."s  "..event
    if #self.events>16 then table.remove(self.events,1) end
end

function Level:transition(state,message)
    if self.state~=state then self.since=self.elapsed end
    self.state=state self.message=message
end

function Level:release()
    if self.prompt then
        local prompt=self.prompt
        self.prompt=nil
        pcall(function() prompt:InputHoldEnd() end)
    end
    self.combat:release()
end

function Level:stop(reason)
    self.active=false
    self:release()
    self.combat:stop()
    self.character=nil self.activeQuest=nil self.approach=nil
    self:transition(reason and "Blocked" or "Stopped",reason or "Stopped by user")
end

function Level:toggle()
    if self.active then self:stop() return end
    for k in pairs(self) do self[k]=nil end
    for k,v in pairs(Level.new()) do self[k]=v end
    self.active=true self.delay=0
    self:transition("Starting","Reading level and quest")
end

function Level:status()
    return self.state.."  /  "..(self.mob or "Level route").."\n"..self.message
end
function Level:summary()
    return "Quests verified  "..self.confirmed.."    Attempts  "..self.hits.."\nLast  "..self.last.."\n"..math.floor(self.elapsed-self.progressAt).."s since progress"
end
function Level:report()
    return table.concat({"AUTO FARM LEVEL  /  DEVELOPMENT",self:status(),self:summary(),
        "Last observed stage changes",table.concat(self.events,"\n")},"\n")
end

-- Only operate a standard prompt on the selected NPC in normal interaction range.
-- Never choose a generic confirmation or infer acceptance from a button press.
local function promptFor(npc,route)
    local talk
    for _,p in ipairs(npc:GetDescendants()) do
        if p:IsA("ProximityPrompt") and p.Enabled then
            local action=Routes.clean(p.ActionText)
            local object=Routes.clean(p.ObjectText)
            local named=Routes.fromName(object)==route or Routes.fromName(action)==route
            if (named and (action=="accept" or action=="start quest" or action=="accept quest" or Routes.fromName(action)==route))
                then return p end
            if action=="talk" or action=="interact" then talk=p end
        end
    end
    return talk
end

function Level:seek(player,world,players,here,hum,stats)
    if stats.level>=2800 then self:stop("Base target reached. No secret automation") return end
    local marine=player.Team~=nil and player.Team.Name=="Marines"
    local npc,part,distance,selected=findGiver(world,stats.level,marine,here,players)
    local route=selected or Routes.forLevel(stats.level,marine)
    if route~=self.route then
        self:release()
        self.arrived=nil self.route=route self.mob=route.mob self.approach=nil self.sent={}
        self:record("Selected "..route.mob.." at level "..stats.level)
    end
    if not npc then
        self:stop("Move near "..route.giver.." or accept a local quest")
        return
    end
    local prompt=promptFor(npc,route)
    local range=prompt and math.min(7,prompt.MaxActivationDistance) or 6
    if distance>range then
        if self.prompt then self:release() end
        if not self.approach or distance<self.approach.best-1 then
            self.approach={best=distance,time=self.elapsed}
        elseif self.elapsed-self.approach.time>7 then
            self:stop("Path blocked near "..route.giver) return
        end
        self.combat.moved=hum
        hum:MoveTo(part.Position)
        self:transition("Moving",route.giver.."  /  "..math.ceil(distance).." studs")
        return
    end
    self.combat:release()
    self.approach=nil
    if not self.arrived then
        self.arrived=self.elapsed self:record("Reached "..route.giver)
    end
    if self.elapsed-self.arrived>35 then self:stop("Quest acceptance not observed") return end
    if self.prompt then
        if self.elapsed>=self.endHold then self:release() end
    elseif prompt and not self.sent[prompt] then
        self.sent[prompt]=true self.prompt=prompt self.endHold=self.elapsed+prompt.HoldDuration+.05
        prompt:InputHoldBegin()
    end
    self:transition("Finding Quest","Select "..route.mob.." if a dialog opens")
end

local function increased(now,before)
    return now and before and now>before
end
local function rewardEvidence(now,before)
    if increased(now.level,before.level) then return "Level "..now.level end
    if increased(now.xp,before.xp) then return "XP +"..(now.xp-before.xp) end
end

function Level:finish(stats)
    self:release()
    local q=self.activeQuest
    if not self.checkAt then self.checkAt=self.elapsed end
    self:transition("Checking Reward","Waiting for quest and reward evidence")
    local evidence=rewardEvidence(stats,self.before)
    -- A disappearing panel can mean abandonment. Never accept that alone.
    local lastStep=q.count==q.total
    local skippedFinal=q.count==q.total-1 and self.lastAttempt and self.elapsed-self.lastAttempt<=8
        and increased(stats.cash,self.before.cash) and self.lastHealth and self.lastHealth<=0
    if evidence and (lastStep or skippedFinal) then
        self.confirmed=self.confirmed+1
        self:record(q.route.mob.." complete, "..evidence)
        self.combat:stop()
        self.activeQuest=nil self.route=nil self.arrived=nil self.checkAt=nil
        self.lastHealth=nil self.lastEnemy=nil self.lastAttempt=nil self.mob=nil self.sent={}
        self:transition("Finding Quest","Rechecking level")
    elseif self.elapsed-self.checkAt>8 then
        self:stop("Reward unverified. Check quest and XP")
    end
end

function Level:step(player,world,players)
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local here=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not here or hum.Health<=0 or (self.character and self.character~=char) then
        self:stop("Character changed or unavailable") return
    end
    self.character=char
    local stats=snapshot(player)
    if not stats.level then self:stop("Level unavailable") return end
    local q,problem=readObjective(player)
    if self.activeQuest and self.elapsed-self.progressAt>=75 then self:stop("No quest progress for 75s") return end
    if problem then
        self:release()
        self:transition("Reading Quest",problem)
        if self.elapsed-self.since>3 then self:stop(problem) end
        return
    end
    if not q then
        if self.activeQuest then
            if self.lastEnemy then self.lastHealth=self.lastEnemy.Health end
            self:finish(stats)
        else self:seek(player,world,players,here,hum,stats) end
        return
    end
    if self.checkAt then
        -- A hidden HUD that reopens is not a completed quest.
        if self.elapsed-self.checkAt>8 then self:stop("Quest did not close") return end
        if q.count<q.total then self.checkAt=nil end
    end
    if not self.activeQuest then
        self:release()
        self.activeQuest=q self.before=stats self.mob=q.route.mob
        self:record("Tracking "..self.mob.." "..q.count.."/"..q.total)
        self.combat=Farm.new()
        self.combat:toggle()
        self.combat.mob=self.mob self.combat.radius=550
        self.combat.weapon=self.weapon
    else
        local old=self.activeQuest
        if q.route~=old.route or q.total~=old.total or q.count<old.count then
            self:stop("Objective changed. Restart to follow it") return
        end
        if q.count>old.count then
            self:record(self.mob.." "..q.count.."/"..q.total)
            self.activeQuest=q
        end
    end
    if q.count==q.total then
        self:release() self.checkAt=self.checkAt or self.elapsed
        self:transition("Checking Reward","Objective complete. Waiting for payout")
        return
    end
    -- Keep the baseline close to the final increment to exclude earlier kill XP.
    self.before=stats
    local c=self.combat
    local n=c.hits
    local err=c:tick(.5,player,world,players,false)
    self.hits=self.hits+c.hits-n
    if err or not c.active then self:stop(c.message) return end
    if c.enemyHum then
        if c.enemyHum~=self.lastEnemy then self.lastHealth=nil end
        self.lastEnemy=c.enemyHum
        self.lastHealth=c.enemyHum.Health
    end
    local status=c.message
    local progress=q.count.."/"..q.total.."  /  "
    if c.hits>n then
        self.lastAttempt=self.elapsed
        self:transition("Fighting",progress.."HP "..math.ceil(c.enemyHum.Health))
    elseif status=="Walking to target" then self:transition("Moving",progress..status)
    elseif status=="Waiting for respawn" then self:transition("Waiting for Respawn",progress.."No matching NPC nearby")
    else self:transition("Waiting",progress..status) end
end
function Level:tick(dt,player,world,players,paused)
    if not self.active then return end
    if paused then
        self:release()
        self:transition("Paused","Input active")
        return
    end
    self.elapsed=self.elapsed+dt self.delay=self.delay-dt
    if self.delay>0 then return end
    self.delay=.45
    local ok,err=pcall(self.step,self,player,world,players)
    if not ok then self:stop("Unable to read game state") return tostring(err) end
end
return Level
end)()

local total=0
local function eq(a,b) total=total+1 assert(a==b,"check "..total..": "..tostring(a).." vs "..tostring(b)) end
do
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
end

do
    local savedVector=Vector3
    Vector3={zero={x=0,y=0,z=0}}
    local vec={__sub=function(a,b) return {Magnitude=math.abs(a.x-b.x)} end}
    local function pos(x) return setmetatable({x=x},vec) end
    local function obj(t)
        function t:FindFirstChild(k) return self[k] end
        function t:FindFirstChildOfClass(k) return self[k] end
        function t:IsA(k) return self.kind==k end
        return t
    end
    local function actor(x,name)
        return obj({Name=name,kind="Model",HumanoidRootPart={Position=pos(x)},Humanoid={Health=100}})
    end
    local char=actor(0,"Player")
    local player=obj({Character=char,Data=obj({Level=obj({kind="ValueBase",Value=123})})})
    eq(Farm.stat(player,"Level"),123)
    eq(Farm.stat(player,"Beli"),"?")
    local moved,attacked,stopped=0,0,0
    function char.Humanoid:MoveTo(p) moved=p.x end
    function char.Humanoid:Move() stopped=stopped+1 end
    local tool=obj({kind="Tool",Name="Combat",Enabled=true})
    function tool:Activate() attacked=attacked+1 end
    function tool:Deactivate() self.off=true end
    char.Tool=tool
    local npc=actor(30,"Bandit")
    local other=actor(1,"Human")
    local dead=actor(2,"Dead") dead.Humanoid.Health=0
    local enemies={other,dead,npc,actor(40,"Boss")}
    local world=obj({Enemies={GetChildren=function() return enemies end}})
    local people={GetPlayerFromCharacter=function(_,a) return a==other end}
    local f=Farm.new()
    local function tick(t,pause) eq(f:tick(t,player,world,people,pause),nil) end
    f:toggle() f.mob="Bandit" tick(1)
    eq(moved,30) eq(attacked,0) eq(f.mob,"Bandit")
    f:toggle() eq(f.active,false) eq(stopped,1)
    f:toggle() f.mob="Bandit" tick(1)
    char.HumanoidRootPart.Position=pos(27)
    tick(1) eq(attacked,1)
    tick(.1) eq(attacked,1)
    tick(1,true) eq(attacked,1) eq(tool.off,true)
    tick(1) eq(attacked,2)
    npc.Humanoid.Health=0
    tick(1) eq(attacked,2) eq(f.message,"Waiting for respawn")
    npc.Humanoid.Health=100
    tick(1) eq(attacked,3)
    f:toggle() f.mob="Bandit" tick(1) eq(attacked,3)
    f:toggle() f.mob="Bandit" tick(1)
    char.Humanoid.Health=0
    tick(1) eq(f.active,false)
    Vector3=savedVector
end
-- Integration fixture for visible quest labels, prompts, tools and player values.
-- No game process or executor is started by this test.
do
    local previousVector=Vector3
    Vector3={zero={x=0}}
    local mt={__sub=function(a,b) return {Magnitude=math.abs(a.x-b.x)} end}
    local function pos(x) return setmetatable({x=x},mt) end
    local function obj(t)
        function t:FindFirstChild(k) return self[k] end
        function t:FindFirstChildOfClass(k) return self[k] end
        function t:IsA(k) return self.kind==k end
        function t:GetDescendants() return self.children or {} end
        function t:GetChildren() return self.children or {} end
        return t
    end
    local function actor(name,x)
        return obj({Name=name,kind="Model",Humanoid={Health=100},HumanoidRootPart={Position=pos(x)}})
    end
    local function val(v) return obj({kind="ValueBase",Value=v}) end
    local data=obj({Level=val(9),Exp=val(0),Beli=val(50)})
    local gui=obj({Main=obj({Enabled=true,kind="ScreenGui"})})
    local label=obj({kind="TextLabel",Visible=true,Text=""})
    local quest=obj({kind="GuiObject",Visible=false,children={label}})
    gui.Main.Quest=quest label.Parent=quest
    local function show(name,n,total)
        label.Text="Defeat "..total.." "..name.."s ("..n.."/"..total..")"
        quest.Visible=true
    end
    local char=actor("Player",0)
    local player=obj({Character=char,Data=data,PlayerGui=gui,Team={Name="Pirates"}})
    local moves,stops,attacks,ends,opened,closed=0,0,0,0,0,0
    local destination
    function char.Humanoid:MoveTo(p) destination=p moves=moves+1 end
    function char.Humanoid:Move() destination=nil stops=stops+1 end
    local tool=obj({kind="Tool",Name="Combat",Enabled=true})
    function tool:Activate() attacks=attacks+1 end
    function tool:Deactivate() ends=ends+1 end
    char.Tool=tool
    local function giver(name,target,x)
        local npc=actor(name,x)
        local prompt=obj({kind="ProximityPrompt",ActionText="Accept quest",ObjectText=target,
            MaxActivationDistance=10,HoldDuration=0,Enabled=true})
        function prompt:InputHoldBegin() opened=opened+1 end
        function prompt:InputHoldEnd() closed=closed+1 end
        npc.children={prompt}
        return npc
    end
    local giver1=giver("Bandit Quest Giver","Bandit",30)
    local giver2=giver("Adventurer","Monkey",90)
    local bandit=actor("Bandit [Lv. 5]",55)
    local monkey=actor("Monkey",110)
    local fake=actor("Bandit",31)
    local world=obj({NPCs=obj({children={giver1,giver2}}),
        Enemies=obj({children={fake,actor("Pirate",33),bandit,monkey}})})
    local people={GetPlayerFromCharacter=function(_,who) return who==fake end}
    local runner=Level.new()
    local function tick(dt,paused)
        local err=runner:tick(dt or .5,player,world,people,paused)
        assert(not err,err)
    end
    local function reach()
        char.HumanoidRootPart.Position=assert(destination)
        tick()
    end
    eq(Routes.parse("Defeat 8 <b>Desert Bandits</b> (2/8)").route.mob,"Desert Bandit")
    eq(Routes.parse("Defeat 8 Pirates (9/8)"),nil)
    eq(Routes.parse("Defeat 8 Pirates"),nil)
    eq(Routes.parse("Collect 2 Fruit (1/2)"),nil)
    eq(Routes.forLevel(9,true).mob,"Trainee")
    eq(Routes.forLevel(10,false).mob,"Monkey")
    eq(Routes.forLevel(700,false).mob,"Raider")
    eq(Routes.forLevel(1500,false).mob,"Pirate Millionaire")
    eq(Routes.forLevel(2700,false).mob,"Grand Devotee")

    -- Two quests on the same run, with a level threshold between them.
    runner:toggle() tick()
    eq(destination.x,30) eq(runner.state,"Moving")
    runner:toggle() tick() eq(destination,nil) eq(moves,1)
    runner:toggle() tick() reach()
    eq(opened,1) tick() eq(closed,1) eq(attacks,0)
    show("Bandit",0,5) tick() eq(destination.x,55) reach()
    eq(attacks,1) tick(.1) eq(attacks,1)
    tick(2,true) eq(runner.state,"Paused") eq(ends,1)
    for i=1,5 do show("Bandit",i,5) tick() end
    eq(runner.confirmed,0) eq(runner.state,"Checking Reward")
    quest.Visible=false tick() eq(runner.confirmed,0)
    data.Level.Value=10 tick() eq(runner.confirmed,1)
    tick() eq(destination.x,90) reach() tick()
    eq(opened,2) eq(closed,2)
    show("Monkey",0,6) tick() eq(destination.x,110) reach()
    for i=1,6 do show("Monkey",i,6) tick() end
    quest.Visible=false data.Exp.Value=400 tick()
    eq(runner.confirmed,2) eq(runner.events[#runner.events]:find("XP +400",1,true)~=nil,true)
    eq(runner:report():find("Quests verified  2",1,true)~=nil,true)
    print("Fixture: Bandit 5/5 -> level 10 -> Monkey 6/6 -> XP +400")

    show("Monkey",2,6) tick()
    local n=attacks runner:toggle() tick(5)
    eq(attacks,n) eq(runner.active,false)
    runner:toggle() tick() eq(runner.mob,"Monkey")
    quest.Visible=false data.Exp.Value=500 tick() tick(9)
    eq(runner.confirmed,0) eq(runner.state,"Blocked")
    show("Monkey",0,6) runner:toggle() tick()
    tick(76) eq(runner.active,false)
    data.Level=nil runner:toggle() tick() eq(runner.message,"Level unavailable")
    data.Level=val(10)
    runner:toggle() tick() char.Humanoid.Health=0 tick() eq(runner.active,false)
    char.Humanoid.Health=100 label.Text="Collect treasure"
    runner:toggle() tick() tick(4) eq(runner.state,"Blocked")
    quest.Visible=false
    giver2.children[1].ActionText="Buy"
    char.HumanoidRootPart.Position=pos(90)
    runner:toggle() tick() tick(36)
    eq(opened,2) eq(runner.active,false)
    char.HumanoidRootPart.Position=pos(0)
    runner:toggle() tick() tick(8)
    eq(runner.active,false) eq(destination,nil)
    -- A disappearing final counter needs the matching NPC down, XP and money.
    char.HumanoidRootPart.Position=pos(109)
    show("Monkey",5,6) runner:toggle() tick()
    monkey.Humanoid.Health=0 quest.Visible=false data.Exp.Value=610
    tick() eq(runner.confirmed,0)
    data.Beli.Value=850 tick() eq(runner.confirmed,1)
    runner:toggle()
    monkey.Humanoid.Health=100
    show("Monkey",5,6) runner:toggle() tick()
    quest.Visible=false data.Exp.Value=700 data.Beli.Value=950
    tick() tick(10) eq(runner.confirmed,0)
    eq(runner.state,"Blocked")
    show("Monkey",2,6) runner:toggle() tick()
    show("Bandit",0,5) tick() eq(runner.active,false)
    eq(runner.confirmed,0)
    -- Exact giver and level eligibility. Bosses do not replace normal routes.
    eq(Routes.forGiver(10,"Adventurer",false).mob,"Monkey")
    eq(Routes.forGiver(15,"Adventurer",false).mob,"Gorilla")
    eq(Routes.forGiver(9,"Adventurer",false),nil)
    eq(Routes.forGiver(1,"Bandit Quest Giver",true),nil)
    eq(Routes.forGiver(1,"Marine Leader",true).mob,"Trainee")
    eq(Routes.forGiver(1,"Unrelated NPC",true),nil)
    quest.Visible=false data.Level.Value=2800
    runner:toggle() tick()
    eq(runner.state,"Blocked")
    Vector3=previousVector
end
print("Logic and controller checks",total)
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
local ColorSequence={new=pair}
math.atan2=math.atan2 or function(y,x) return math.atan(y,x) end
local Enum=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k)return k end}) end})
local Instance={}
local objects={}
local children={}
local function add(o,t)
    if t then
        children[t]=children[t] or {}
        table.insert(children[t],o)
    end
end
function Instance.new(kind)
    local v={Visible=true,kind=kind,AbsoluteSize=pair(800,400),CanvasPosition=pair(0,0)}
    for _,k in ipairs({"InputBegan","Destroying","Activated","FocusLost","changed"}) do v[k]=signal() end
    setmetatable(v,{__newindex=function(o,k,t) rawset(o,k,t) if k=="Parent" then add(o,t) end end})
    function v:CaptureFocus() self.focusRequested=true end
    function v:GetPropertyChangedSignal() return self.changed end
    function v:ClearAllChildren() for _,o in ipairs(children[self] or {}) do o.Parent=nil end children[self]=nil end
    function v:Destroy() self.Destroying:fire() self.Parent=nil end
    function v:FindFirstChild(n)
        for _,o in ipairs(children[self] or {}) do if o.Parent==self and o.Name==n then return o end end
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
local function attached(o)
    while o and o~=root and o.Visible~=false do o=o.Parent end
    return o==root
end
local function named(id)
    for i=#objects,nObjects+1,-1 do
        local o=objects[i]
        if o.Name==id and attached(o) then return o end
    end
    error("Controle ausente / "..id)
end
local function tap(id) named(id).Activated:fire() end
local function run(id) tap("Run_"..id) end
local function find(kind,t)
    for i=#objects,nObjects+1,-1 do
        local o=objects[i]
        if o.kind==kind and o.Text==t and attached(o) then return o end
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
end
local gui=mount()
eq(gui.Name,"FarolLocal")
for i=1,6 do tap("Tab"..i) end
tap("Tab1")
eq(pcall(named,"Field_base"),false)
run("farm")
eq(named("Run_farm").Parent:FindFirstChild("On")~=nil,true)
run("farm")
eq(named("Run_farm").Parent:FindFirstChild("Off")~=nil,true)
eq(find("TextLabel","Auto Farm Level")~=nil,true)
eq(pcall(named,"Run_lang"),false)
eq(pcall(named,"Run_pending"),false)
eq(pcall(named,"Run_s1"),false)
run("weapon")
eq(find("TextLabel","Sword")~=nil,true)
run("weapon")
eq(find("TextLabel","Melee")~=nil,true)
run("farm")
svc.RunService.Heartbeat:fire(1)
eq(named("Run_farm").Parent:FindFirstChild("Off")~=nil,true)
eq(find("TextLabel","Blocked  /  Level route\nCharacter changed or unavailable")~=nil,true)
tap("Tab2")
run("manual")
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
tap("Goal1")
local skill=named("Field_Dark Step")
skill.Text="400" skill.FocusLost:fire()
svc.RunService.Heartbeat:fire(1)
eq(named("Run_req.Dark Step.400").Parent:FindFirstChild("On")~=nil,true)
run("req.Dark Step.400")
eq(named("Run_req.Dark Step.400").Parent:FindFirstChild("Off")~=nil,true)
eq(named("Field_Dark Step").Text,"400")
eq(pcall(named,"Field_Fish Tail"),false)
tap("Goal0")
local count=named("Field_secrets")
count.Text="90" count.FocusLost:fire()
eq(count.Text,"40")
tap("Tab3")
eq(pcall(named,"Run_size"),false)
tap("Tab2") run("manual")
local key={UserInputType="Keyboard",KeyCode={Name="K"}}
local function press()
    us.InputBegan:fire(key,false)
    us.InputEnded:fire(key)
end
tap("Pin_manual") tap("Bind_manual") press()
eq(named("Bind_manual").Text,"K")
us.InputBegan:fire(key,false)
us.InputBegan:fire(key,false)
eq(named("Run_manual").Parent:FindFirstChild("On")~=nil,true)
us.InputEnded:fire(key)
us.focus=true
press()
eq(named("Run_manual").Parent:FindFirstChild("On")~=nil,true)
us.focus=nil
run("manual")
eq(named("Run_manual").Parent:FindFirstChild("Off")~=nil,true)
tap("Tab3") tap("Pin_alpha") tap("Bind_alpha") press()
eq(named("Bind_alpha").Text,"Bind key")
tap("Tab2")
press()
eq(named("Run_manual").Parent:FindFirstChild("On")~=nil,true)
tap("Pin_manual") tap("Clear_manual") press()
eq(named("Run_manual").Parent:FindFirstChild("On")~=nil,true)
tap("Fix_manual")
tap("Tool_minus")
click("Edit progress")
click("TERRARIUM")
eq(named("Run_manual").Parent:FindFirstChild("Off")~=nil,true)
tap("Tab6")
run("theme")
eq(find("TextLabel","Nebula")~=nil,true)
gui.AbsoluteSize=pair(380,720) gui.changed:fire()
tap("Tab5")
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
    tap("Tab4")
    tap("Tool_minus")
    hb:fire(599)
    eq(#copied,before)
    hb:fire(1)
    eq(#copied,before+1)
    eq(copied[#copied]:find("Teste",1,true),nil)
    eq(copied[#copied]:find("AUTO FARM LEVEL",1,true)~=nil,true)
    eq(copied[#copied]:find("DIAGNOSTICS",1,true)~=nil,true)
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
tap("Tab4")
hb:fire(600)
run("report.view")
eq(find("TextButton","Select all")~=nil,true)
click("Close")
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
q.Text="Edit progress" q.changed:fire()
tap("Pin_manual") tap("Bind_manual") press()
run("manual")
first:Destroy()
local restored=mount()
tap("Tab2")
eq(named("Run_manual").Parent:FindFirstChild("On")~=nil,true)
tap("Pin_manual")
eq(named("Bind_manual").Text,"K")
press()
eq(named("Run_manual").Parent:FindFirstChild("Off")~=nil,true)
restored:Destroy()
disk["Terrarium-dev13.json"]="invalid"
local backup=mount()
tap("Tab2")
eq(named("Run_manual").Parent:FindFirstChild("On")~=nil,true)
backup:Destroy()
print("PASS "..total)
