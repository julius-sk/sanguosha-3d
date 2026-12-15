-- Independent public trace for integration checks. Run in the engine harness.
local open=io.open
local H=dofile "packages/sgs4v4/test/harness.lua"
local seed=tonumber(__args[1]) or 1
local rows,ids,players={}, {}, {}
local function record(kind,...)
  rows[#rows+1]=table.concat({kind,...}," ")
end
local function stats(kind,p)
  record(kind,ids[p.id],p.hp,p.maxHp)
end
local room,rec=H.newRoom{ai=true,seed=seed,before_start=function(r)
  local send,prop=r.sendLog,r.broadcastProperty
  r.sendLog=function(self,l)
    local t=l.type
    if t=="$GameStart" then
      for _,p in ipairs(self.players) do
        if not H.C.isUnit(p) then
          local i=#players+1
          ids[p.id]=i
          players[i]=p
          stats("initial",p)
        end
      end
      assert(#players==8)
    elseif ids[l.from] then
      local s=ids[l.from]
      if t=="#UseCardToTargets" or t=="#UseCard" or t=="#UseCardToCard" or t=="#ResponsePlayCard" then
        local name=l.card[1].name
        assert(name:match("^[%w_%-]+$"))
        local targets={}
        for _,id in ipairs(l.to or {}) do
          if ids[id] then targets[#targets+1]=ids[id] end
        end
        record((t=="#ResponsePlayCard" or t=="#UseCardToCard") and "response" or "card",s,name,table.unpack(targets))
      elseif t=="#Sgs4v4QuotaUsed" then record("waiting",s)
      elseif t=="#Sgs4v4Out" or t=="#Sgs4v4OutNoQuota" then record("eliminated",s) end
    end
    return send(self,l)
  end
  r.broadcastProperty=function(self,p,k)
    if ids[p.id] then
      if k=="hp" or k=="maxHp" then stats("health",p)
      elseif k=="dead" then
        if p.dead then record("dead",ids[p.id]) else stats("replacement",p) end
      end
    end
    return prop(self,p,k)
  end
end}
H.runToEnd(room)
assert(room.game_finished and rec.winners and H.fails==0 and #players==8)
for _,p in ipairs(players) do
  stats(p.dead and "fallen" or "alive",p)
end
local f=assert(open("../../army-web/trace.txt","wb"))
f:write(table.concat(rows,"\n"),"\n")
f:close()
print("Trace rows",#rows,"deaths",#rec.deaths,"swaps",#rec.swaps)
