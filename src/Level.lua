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
