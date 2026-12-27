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
