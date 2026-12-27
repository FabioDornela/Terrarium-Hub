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
