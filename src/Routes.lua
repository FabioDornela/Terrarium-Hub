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
