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
