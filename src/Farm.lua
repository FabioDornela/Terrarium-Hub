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
