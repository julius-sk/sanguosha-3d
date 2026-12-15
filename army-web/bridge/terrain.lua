-- Room-local extension. Seat numbers are frozen when the eight armies deploy.
local M={}
local maps={
  {id="ford",name="双渡口",tiles={"滩地","林地","浅水","高地"},cycle={false,true}},
  {id="lake",name="镜湖关",tiles={"浅水","滩地","桥面","林地"},cycle={true,false,false}}
}
local function resolve(def,round)
  local rain=def.cycle[(round-1)%#def.cycle+1]
  local tiles={}
  for i=1,8 do
    local g=def.tiles[(i-1)%4+1]
    local flooded=rain and g=="滩地"
    local wet=g=="浅水" or flooded
    tiles[i]={base=g,name=wet and "浅水" or g,flooded=flooded,
      bonus=wet and "thunder" or (not rain and g=="林地" and "fire" or "")}
  end
  return {id=def.id,name=def.name,round=round,rain=rain,nextRain=def.cycle[round%#def.cycle+1],map=tiles}
end
function M.options()
  local out={}
  for _,def in ipairs(maps) do out[#out+1]=resolve(def,1) end
  return out
end
function M.state(room)
  local round=math.max(1,room:getBanner("RoundCount") or 1)
  return resolve(maps[room.battleMap or 1],round)
end

function M.attach(room,players,log,onWeather)
  local seats={}
  for i,p in ipairs(players) do seats[p.id]=i end
  local logic=room.logic
  local original=logic.trigger
  if onWeather then
    local set=room.setBanner
    function room:setBanner(key,value,...)
      local result=set(self,key,value,...)
      if key=="RoundCount" then onWeather(M.state(self)) end
      return result
    end
  end
  local gains=setmetatable({},{__mode="k"})
  function logic:trigger(event,target,data,...)
    -- Remove only the parent's local increment, before any chain recipient's skills.
    if event==fk.PreDamage and data.chain and data.parent and gains[data.parent] then
      data.damage=math.max(1,data.damage-1)
    end
    if event==fk.DamageInflicted and data.damage>0 and not data.prevented then
      local seat=seats[data.to.id]
      local ground=M.state(room).map[seat]
      if ground and ((ground.bonus=="thunder" and data.damageType==fk.ThunderDamage)
        or (ground.bonus=="fire" and data.damageType==fk.FireDamage)) then
        local before=data.damage
        gains[data]=before
        data:changeDamage(1)
        log(seat,ground.bonus,ground.name)
      end
    end
    if event==fk.DamageFinished and gains[data] and data.damage<=gains[data] then gains[data]=nil end
    return original(self,event,target,data,...)
  end
end
return M

