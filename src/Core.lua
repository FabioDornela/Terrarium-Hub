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
