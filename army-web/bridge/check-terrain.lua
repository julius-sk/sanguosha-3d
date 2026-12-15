local DIR=debug.getinfo(1,"S").source:match("^@(.*[/\\])")

local terrain=dofile(DIR.."terrain.lua")
local H=dofile(DIR.."replay.lua").H
local room=H.newRoom{scripted=true,seed=11}
local p=room.players
local logs={}
terrain.attach(room,p,function(i,k) logs[#logs+1]={i,k} end)
H.run(room,function()
  for _,u in ipairs(p) do
    for _,s in ipairs(Fk.generals[u.general]:getSkillNameList(true)) do
      if u:hasSkill(s,true,true) then room:handleAddLoseSkills(u,"-"..s,nil,false,true) end
    end
    u.maxHp=30;u.hp=30;u.shield=0
  end
end)
local function hit(round,nature,seats,expected)
  local before={}
  H.run(room,function()
    room:setBanner("RoundCount",round)
    for _,i in ipairs(seats) do
      before[i]=p[i].hp
      if #seats>1 then p[i]:setChainState(true) end
    end
    room:damage{to=p[seats[1]],damage=1,damageType=nature}
  end)
  for j,i in ipairs(seats) do
    local loss=before[i]-p[i].hp
    assert(loss==expected[j],("seat %d lost %d, expected %d"):format(i,loss,expected[j]))
  end
end
hit(1,fk.ThunderDamage,{3,4,7,1},{2,1,2,1})
hit(1,fk.ThunderDamage,{4,3},{1,2})
hit(1,fk.FireDamage,{2,6,3},{2,2,1})
hit(2,fk.FireDamage,{2},{1})
hit(2,fk.ThunderDamage,{1,5,7,8},{2,2,2,1})
hit(3,fk.NormalDamage,{3},{1})
hit(3,fk.ThunderDamage,{1},{1})
assert(#logs==8,#logs)
room.battleMap=2
hit(1,fk.ThunderDamage,{1,2,3,4},{2,2,1,1})
hit(2,fk.ThunderDamage,{2,3,1},{1,1,2})
hit(3,fk.FireDamage,{4,8,7},{2,2,1})
assert(terrain.state(room).nextRain)
assert(#logs==13,#logs)
H.close(room)
print("Terrain PASS")
return true


