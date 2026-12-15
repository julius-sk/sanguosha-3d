-- Interactive 4v4 game: a local human in seat 1, the engine AI everywhere else. Run from army-web/:
--   python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/live.lua [seed]
-- Every prompt and the final result is one stdout line "@@" .. json. Other lines are engine logs
-- and may contain hidden information: a server must only forward "@@" lines to the browser.
-- Reply with an action id, 0 = pass / end the phase, -1 = let the AI decide.
-- Phase discard accepts comma-separated action ids.
-- An invalid line repeats the prompt with a new seq. After EOF the AI finishes the game.

local IO = io -- the engine removes the global
-- Engine logs normally go through Python's own buffer, which could split a frame in half.
-- Send everything through the same C stdout instead.
__host_write = function(s) IO.write(s) end

local DIR = debug.getinfo(1, "S").source:match("^@(.*[/\\])")
local terrain=dofile(DIR.."terrain.lua")
local battle
local R = dofile(DIR .. "replay.lua")
local H = R.H
local seed = assert(math.tointeger(tonumber(__args[1] or "1")), "seed must be an integer")

local MAX_PER_CARD = 64 -- cap on the target combinations listed for one card

local rec            -- public events recorded by R.attach
local seats          -- players in opening seat order, set when the game starts
local seatOf = {}    -- player id -> seat
local seq, sent = 0, 0
local auto = false   -- true once stdin is closed

local function cardName(card) return Fk:translate(card.name, "zh_CN") end

local function plain(key)
  local s=Fk:translate(key,"zh_CN")
  if not s or s==key then return "" end
  return (s:gsub("<br%s*/?>"," "):gsub("<.->",""):gsub("&nbsp;"," "))
end

local function generalInfo(name,leader)
  local g=name and Fk.generals[name]
  if not g then return nil end
  local result={portrait=name,name=plain(name),kingdom=plain(g.kingdom),maxHp=g.maxHp+(leader and 1 or 0),skills={}}
  for _,key in ipairs(g:getSkillNameList(leader)) do
    local title=plain(key)
    if title~="" then
      table.insert(result.skills,{name=title,description=plain(":"..key)})
    end
  end
  return result
end

local function output(frame)
  seq=seq+1
  frame.seq=seq
  IO.write("@@",json.encode(frame),"\n")
  IO.flush()
end

-- Keep the pair private. The engine asks for the starting general in a separate request.
local mainChoice
local function draft(ai)
  local me,d=ai.player,ai.data
  local offers,pool=d[1],d[7].lord_pool
  local frame={kind="draft",maps=terrain.options(),role=me.role,leaders={},offers={},actions={}}
  for i,p in ipairs(ai.room.players) do
    if H.C.isLeader(p) and p.role_shown then
      local item={seat=i,role=p.role}
      if not H.C.isLeader(me) then item.name=plain(p.general) end
      table.insert(frame.leaders,item)
    end
  end
  for i,name in ipairs(offers) do
    local item=generalInfo(name,H.C.isLeader(me))
    item.lord=pool and table.contains(pool,name) or false
    frame.offers[i]=item
    for j,other in ipairs(offers) do
      if H.U.isValidPick({name,other},offers,pool) then
        table.insert(frame.actions,{id=#frame.actions+1,first=i,backup=j})
      end
    end
  end
  while true do
    output(frame)
    local line=IO.read("l")
    if not line then auto=true;return end
    if line:match("^T[12]:") then
      battle=ai.room
      battle.battleMap=tonumber(line:sub(2,2))
      line=line:sub(4)
    end
    if line=="-1" then return end
    local pair=frame.actions[tonumber(line)]
    if pair then
      mainChoice=offers[pair.first]
      return {mainChoice,offers[pair.backup]}
    end
  end
end

local function context(me, data)
  local prefix, from, to, arg = (data[3] or ""):match("^([^:]+):([^:]*):([^:]*):?([^:]*)")
  local function seat(id) return seatOf[tonumber(id)] end
  if prefix == "#AskForPeaches" or prefix == "#AskForPeachesSelf" then
    return ("%s席濒危，尚需 %s 点体力"):format(seat(from) or 1, tonumber(arg) or 1)
  end
  if prefix == "#AskForNullification" or prefix == "#AskForNullificationWithoutTo" then
    return ("是否抵消%s对 %s 席的效果？"):format(Fk:translate(arg,"zh_CN"),seat(to) or seat(from) or "?")
  end
  local effect = me.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect,true)
  if effect and effect.data and effect.data.card then
    local source = effect.data.from and seatOf[effect.data.from.id]
    return (source and source.." 席发动" or "正在结算")..cardName(effect.data.card).."，请选择响应牌"
  end
  return "请选择响应牌，或放弃响应"
end

local function emit(kind, actions, winner, data)
  local me = seats and seats[1]
  local frame = {
    kind = kind, me = 1, role = me and me.role or "",
    players = {}, hand = {}, actions = {}, events = {}, winner = winner or "",
  }
  if battle then frame.terrain=terrain.state(battle) end
  if kind == "response" then frame.prompt = context(me,data) end
  if kind == "discard" then frame.count = data[4].min_num end
  if kind == "tactic" then frame.skill=data end
  if kind == "invoke" then
    frame.skill={name=plain(data[1]),description=plain(":"..data[1])}
    local fields=(data[2] or ""):split(":")
    local prompt=plain(fields[1] or "")
    local function seat(id)
      local n=seatOf[tonumber(id)]
      return n and (n.." 席") or "相关部队"
    end
    prompt=prompt:gsub("%%src",seat(fields[2])):gsub("%%dest",seat(fields[3]))
    for j=3,1,-1 do
      local raw=fields[j+3] or ""
      local value=tonumber(raw) and raw or plain(raw)
      prompt=prompt:gsub(j==1 and "%%arg" or "%%arg"..j,function() return value end)
    end
    frame.prompt=prompt
  end
  if me then
    local quota=H.C.getState(me.room).quota
    frame.quota={quota.A,quota.B}
    frame.limit=me:getMaxCards()
    frame.current=generalInfo(me.general,H.C.isLeader(me))
    frame.backup=generalInfo(H.C.getState(me.room).backup[me.id],H.C.isLeader(me))
  end
  for i, p in ipairs(seats or {}) do
    local equip = {}
    for _, id in ipairs(p:getCardIds("e")) do
      equip[#equip + 1] = cardName(p:getVirtualEquip(id) or Fk:getCardById(id))
    end
    local judge = {}
    for _,id in ipairs(p:getCardIds("j")) do
      judge[#judge + 1] = cardName(p:getVirtualEquip(id) or Fk:getCardById(id))
    end
    frame.players[i] = {
      judge = judge, chained = not not p.chained, shield = p.shield or 0,
      general=plain(p.general),portrait=p.general,seat = i, hp = p.hp, maxHp = p.maxHp, hand = #p:getCardIds("h"),
      role = p.role_shown and p.role or "", dead = not not p.dead, equip = equip,
    }
  end
  for i, id in ipairs(me and me:getCardIds("h") or {}) do
    local c = Fk:getCardById(id)
    local desc=Fk:translate(":"..c.name, "zh_CN"):gsub("<br%s*/?>"," "):gsub("<.->","")
    frame.hand[i] = { id = id, name = cardName(c), suit = c:getSuitString(), number = c.number,
      category = c.type==Card.TypeBasic and "基本" or c.type==Card.TypeEquip and "装备" or "锦囊",
      description = desc:sub(1,1) ~= ":" and desc or "" }
  end
  for i, a in ipairs(actions or {}) do
    local targets = {}
    for j, pid in ipairs(a.targets) do targets[j] = seatOf[pid] end
    frame.actions[i] = { id = i, card = a.card, targets = targets, tactic=a.tactic and plain(a.tactic),
      confirm=a.confirm, toggle=a.toggle, seat=a.seat, enabled=a.enabled }
  end
  for i = sent + 1, #rec.events do
    local e=table.simpleClone(rec.events[i])
    if e.card then e.name=Fk:translate(e.card,"zh_CN") end
    frame.events[#frame.events + 1] = e
  end
  sent = #rec.events
  output(frame)
end

--- List every legal use of an ordinary hand card, judged by the engine's own request handler.
local function listActions(ai)
  local player, room = ai.player, ai.room
  -- A separate handler, so the AI still finds its own one untouched after a -1.
  local h = room.request_handlers[ai.command]:new(player, ai.data)
  h:setup()
  local extra = h.extra_data
  local user = extra and extra.fix_user and room:getPlayerById(extra.fix_user) or player

  local function plain(card) -- ignore cards that are only enabled through a special skill
    if ai.command == "PlayCard" then return true end
    if not Exppattern:Parse(h.pattern or "."):match(card) then return false end
    if ai.command == "AskForResponseCard" then return not player:prohibitResponse(card) end
    return not user:prohibitUse(card)
  end

  local actions = {}
  for _, id in ipairs(player:getCardIds("h")) do
    local card = Fk:getCardById(id)
    h.skill_name, h.selected_card, h.selected_targets = nil, nil, {}
    if plain(card) and h:cardValidity(id) then
      h.selected_card = card
      local skill = card:getSkill(user)
      local fixed = ai.command == "AskForResponseCard" or skill:fixTargets(user, { id }, card, extra)
      local ordered = not fixed and skill:getMinTargetNum(user) > 1 -- e.g. collateral: holder, then victim
      -- Breadth first: the cap drops the largest target sets.
      local queue, seen, head, count = { {} }, {}, 1, 0
      while queue[head] and count < MAX_PER_CARD do
        local targets = queue[head]
        head = head + 1
        h.selected_targets = targets
        if h:feasible() then
          count = count + 1
          actions[#actions + 1] = { card = id, targets = targets }
        end
        if not fixed and #queue < MAX_PER_CARD * 8 then
          for _, p in ipairs(seats) do
            if not p.dead and not table.contains(targets, p.id) and h:targetValidity(p.id) then
              local new = table.simpleClone(targets)
              new[#new + 1] = p.id
              local key = table.simpleClone(new)
              if not ordered then table.sort(key) end
              key = table.concat(key, ",")
              if not seen[key] then
                seen[key] = true
                queue[#queue + 1] = new
              end
            end
          end
        end
      end
    end
  end
  room.current_request_handler = ai.handler
  return actions
end

-- Reuse the engine's skill dashboard. Only offer skills with a simple card/target flow.
local tactical={fanjian=true,lijian=true,kurou=true,zhiheng=true,qingnang=true,rende=true,jieyin=true}
local function tactic(ai,name)
  ai:selectSkill(name,true)
  if ai:getSelectedSkill()~=name then return end
  local hand=ai.player:getCardIds("h")
  local selected={name=plain(name),description=plain(":"..name)}
  while true do
    local actions={}
    selected.cards=ai:getSelectedCards()
    selected.targets={}
    for _,p in ipairs(ai:getSelectedTargets()) do
      table.insert(selected.targets,seatOf[p.id])
    end
    if ai:okButtonEnabled() then table.insert(actions,{confirm=true,targets={}}) end
    for _,id in ipairs(ai:getEnabledCards()) do
      if table.contains(hand,id) then table.insert(actions,{toggle=id,enabled=true,targets={}}) end
    end
    for _,id in ipairs(selected.cards) do
      table.insert(actions,{toggle=id,enabled=false,targets={}})
    end
    for _,p in ipairs(ai:getEnabledTargets()) do
      if seatOf[p.id] then table.insert(actions,{seat=seatOf[p.id],enabled=true,targets={}}) end
    end
    for _,seat in ipairs(selected.targets) do
      table.insert(actions,{seat=seat,enabled=false,targets={}})
    end
    emit("tactic",actions,nil,selected)
    local line=IO.read("l")
    if not line then auto=true end
    if auto or line=="0" or line=="-1" then
      ai:unSelectAll()
      return
    end
    local a=actions[tonumber(line)]
    if a and a.confirm then return ai:doOKButton() end
    if a and a.toggle then ai:selectCard(a.toggle,a.enabled) end
    if a and a.seat then ai:selectTarget(seats[a.seat],a.enabled) end
  end
end

--- Wrap one AI handler; only decisions of seat 1 after the setup are offered to the human.
local function hook(method, kind)
  local original = SmartAI[method]
  SmartAI[method] = function(self, data)
    if auto or not seats or self.player ~= seats[1] then return original(self, data) end
    local actions = listActions(self)
    if kind=="play" then
      for _,name in ipairs(self:getEnabledSkills()) do
        if tactical[name] and (name~="fanjian" or not self.player:isKongcheng()) then
          table.insert(actions,{tactic=name,targets={}})
        end
      end
    end
    -- Nothing to choose from: the AI may still answer with a skill.
    if kind == "response" and #actions == 0 then return original(self, data) end
    while true do
      emit(kind, actions,nil,self.data)
      local line = IO.read("l")
      if not line then
        auto = true
        return original(self, data)
      end
      local choice = line:match("^%s*(-?%d+)%s*$")
      choice = choice and math.tointeger(tonumber(choice))
      if choice == 0 then return "" end
      if choice == -1 then return original(self, data) end
      local a = actions[choice]
      if a and a.tactic then
        local ret=tactic(self,a.tactic)
        if ret then return ret end
        if auto then return original(self,data) end
      elseif a then return { card = a.card, targets = a.targets } end
    end
  end
end
hook("handlePlayCard", "play")
hook("handleAskForUseCard", "response")
hook("handleAskForResponseCard", "response")

local oldInvoke=SmartAI.handleAskForSkillInvoke
function SmartAI:handleAskForSkillInvoke(data)
  if auto or not seats or self.player~=seats[1] or plain(data[1])=="" then return oldInvoke(self,data) end
  while true do
    emit("invoke",{{targets={}}},nil,data)
    local line=IO.read("l")
    if not line then auto=true;return oldInvoke(self,data) end
    if line=="-1" then return oldInvoke(self,data) end
    if line=="0" then return "" end
    if line=="1" then return "1" end
  end
end

-- Ordinary end-of-turn discard. Ask the handler for legal cards and validate again before replying.
local oldActive=SmartAI.handleAskForUseActiveSkill
function SmartAI:handleAskForUseActiveSkill()
  local d=self.data
  if auto or not seats or self.player~=seats[1] or d[1]~="discard_skill" or
      not d[4] or d[4].skillName~="phase_discard" then return oldActive(self) end
  local choices={}
  for _,id in ipairs(self.player:getCardIds("h")) do
    if self.handler:cardValidity(id) then choices[#choices+1]={card=id,targets={}} end
  end
  if #choices<=d[4].min_num then return oldActive(self) end
  while true do
    emit("discard",choices,nil,d)
    local line=IO.read("l")
    if not line then auto=true;return oldActive(self) end
    if line=="-1" or line=="0" then return oldActive(self) end
    local selected,seen={},{}
    for token in line:gmatch("%d+") do
      local a=choices[tonumber(token)]
      if a and not seen[a.card] then
        selected[#selected+1]=a.card
        seen[a.card]=true
      end
    end
    if #selected==d[4].min_num then
      return {card={skill="discard_skill",subcards=selected},targets={}}
    end
  end
end

-- The test backend keeps a fake client in this VM, which swallows the AI's answers (it would never
-- play a jink or a peach). A real server has none, so hide it while an AI is thinking.
local makeReply = SmartAI.makeReply
function SmartAI:makeReply()
  if not auto and not seats and self.player==self.room.players[1] then
    if self.command=="AskForGeneral" and (self.data[5]=="sgs4v4_general_choose" or self.data[5]=="sgs4v4_lord_choose") then
      local pair=draft(self)
      if pair then return pair end
    elseif self.command=="AskForChoices" and self.data[5]=="sgs4v4_choose_main" and mainChoice then
      assert(table.contains(self.data[1],mainChoice))
      return {mainChoice}
    end
  end
  local client = ClientInstance
  ClientInstance = nil
  local ok, ret = pcall(makeReply, self)
  ClientInstance = client
  if not ok then error(ret, 0) end
  return ret
end

math.randomseed(seed) -- the robot AI also draws from the global generator
local room, info = H.newRoom{ ai = true, seed = seed, before_start = function(r)
  rec = R.attach(r)
  local notify = r.doBroadcastNotify
  function r.doBroadcastNotify(self, ...)
    local ret = notify(self, ...)
    if not seats and #rec.seats > 0 then -- R.attach has just seen $GameStart
      seats = table.simpleClone(self.players)
      if battle then
        terrain.attach(self,seats,function(i,kind,land)
          local j=#rec.events+1
          rec.events[j]={seq=j,type="terrain",seat=i,element=kind,land=land}
        end,function(state)
          local j=#rec.events+1
          rec.events[j]={seq=j,type="weather",terrain=state}
        end)
      end
      for i, p in ipairs(seats) do seatOf[p.id] = i end
    end
    return ret
  end
end }
H.runToEnd(room)
H.close(room)
emit("end", nil, info.winners)
return true
