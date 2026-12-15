-- 行为测试（behaviour tests）共用工具。用法：
--   local U = dofile "packages/tujian/test/helpers.lua"
--   local h = U.new(room, H)   -- h.give / h.reset / h.auto ...
-- 大部分函数照 test_part03.lua 的同名工具；新增 h.auto：自动应答所有询问（可按技能单独指定答案）。
local U = {}

function U.new(room, H)
  local check = H.check
  local h = {}

  function h.step(name, fn)
    local ok, err = xpcall(fn, debug.traceback)
    check(ok, "%s runs without error: %s", name, tostring(err))
  end
  function h.strip(p)
    local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
    if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
  end
  function h.give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
  function h.clear(p)
    local ids = p:getCardIds("hej")
    if #ids > 0 then room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
    for name, ids2 in pairs(p.special_cards or {}) do
      if #ids2 > 0 then room:moveCardTo(table.simpleClone(ids2), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
    end
  end
  --- 从牌堆 / 弃牌堆找满足条件的牌交给 p，返回第一张和全部
  function h.take(p, pred, n)
    local got = {}
    for _, pile in ipairs{ room.draw_pile, room.discard_pile } do
      for _, id in ipairs(pile) do
        if #got < (n or 1) and pred(Fk:getCardById(id)) then table.insert(got, id) end
      end
    end
    if #got > 0 then room:moveCardTo(got, Card.PlayerHand, p, fk.ReasonJustMove, "test") end
    return got[1], got
  end
  function h.named(name) return function(c) return c.trueName == name or c.name == name end end
  function h.equip(p, name)
    local id = table.find(table.connect(room.draw_pile, room.discard_pile), function(i) return Fk:getCardById(i).name == name end)
    if id then room:moveCardIntoEquip(p, id, "test", false, p) end
    return id
  end
  function h.reset()
    if #room.draw_pile < 60 then room:shuffleDrawPile() end
    for _, p in ipairs(room.players) do
      if p.dead then room:revivePlayer(p, false) end
      if p.maxHp ~= 20 then h.strip(p) room:setPlayerProperty(p, "maxHp", 20) end
      room:setPlayerProperty(p, "hp", 20)
      if p.shield > 0 then room:changeShield(p, -p.shield) end
      if p.chained then p:setChainState(false) end
      if not p.faceup then p:turnOver() end
      h.clear(p)
      for name, _ in pairs(table.simpleClone(p.mark)) do room:setPlayerMark(p, name, 0) end
      for _, slot in ipairs(table.simpleClone(p.sealedSlots)) do room:resumePlayerArea(p, { slot }) end
      p:clearSkillHistory(nil, Player.HistoryGame)
      for _, scope in ipairs{ Player.HistoryPhase, Player.HistoryTurn, Player.HistoryRound, Player.HistoryGame } do
        for k in pairs(p.skillUsedHistory or {}) do p:setSkillUseHistory(k, 0, scope) end
      end
    end
  end
  function h.dmg(from, to, n, card, kind)
    local hp = to.hp
    room:damage{ from = from, to = to, damage = n or 1, card = card, damageType = kind or fk.NormalDamage, skillName = "test" }
    return hp - to.hp
  end
  --- 临时改写若干询问函数，跑完恢复
  function h.with(ov, fn)
    for k, v in pairs(ov) do room[k] = v end
    local ok, err = xpcall(fn, debug.traceback)
    for k in pairs(ov) do room[k] = nil end
    check(ok, "branch runs without error: %s", tostring(err))
  end

  --- 自动应答：发动技能一律「是」，其余询问取第一个合法项。picks[函数名] = function(player, params) 可单独指定答案，
  --- 返回 nil 表示用默认答案。ask 记录每次询问（函数名、技能名、提示），便于断言。
  h.asked = {}
  local function log(fname, params)
    table.insert(h.asked, { fname, params and params.skill_name, params and params.prompt })
  end
  local function matchCards(player, params, area)
    local ids = player:getCardIds(area or (params.include_equip and "he" or "h"))
    if params.expand_pile then
      local extra = type(params.expand_pile) == "string" and player:getPile(params.expand_pile) or params.expand_pile
      ids = table.connect(ids, extra)
    end
    if params.pattern and params.pattern ~= "" then
      local pat = Exppattern:Parse(params.pattern)
      ids = table.filter(ids, function(id) return pat:match(Fk:getCardById(id)) end)
    end
    return ids
  end
  function h.auto(fn, picks)
    picks = picks or {}
    local ov = h._autoTable(picks)
    -- 默认表里没有的询问函数：直接用测试给的答案（返回 nil 时退回引擎原函数）
    for name, f in pairs(picks) do
      if not ov[name] then
        ov[name] = function(self, player, params)
          log(name, params)
          local r = { f(player, params) }
          if r[1] ~= nil then return table.unpack(r) end
          return Room[name](self, player, params)
        end
      end
    end
    h.with(ov, fn)
  end
  function h._autoTable(picks)
    local function pick(name, player, params, default)
      log(name, params)
      if picks[name] then
        local r = { picks[name](player, params) }
        if r[1] ~= nil then return table.unpack(r) end
      end
      return default()
    end
    return {
      askToSkillInvoke = function(self, player, params)
        return pick("askToSkillInvoke", player, params, function() return true end)
      end,
      askToChoosePlayers = function(self, player, params)
        return pick("askToChoosePlayers", player, params, function()
          local t = {}
          for i = 1, math.max(params.min_num or 1, 1) do t[i] = params.targets[i] end
          return t
        end)
      end,
      askToChoice = function(self, player, params)
        return pick("askToChoice", player, params, function()
          return table.find(params.choices, function(c) return c ~= "Cancel" end) or params.choices[1]
        end)
      end,
      askToChoices = function(self, player, params)
        return pick("askToChoices", player, params, function()
          local n = math.max(params.min_num or 1, 1)
          return table.slice(params.choices, 1, n + 1)
        end)
      end,
      askToCards = function(self, player, params)
        return pick("askToCards", player, params, function()
          local ids = matchCards(player, params)
          return table.slice(ids, 1, math.max(params.min_num or 1, 1) + 1)
        end)
      end,
      askToDiscard = function(self, player, params)
        return pick("askToDiscard", player, params, function()
          local ids = table.filter(matchCards(player, params), function(id) return not player:prohibitDiscard(id) end)
          local chosen = table.slice(ids, 1, math.max(params.min_num or 1, 1) + 1)
          if not params.skip and #chosen > 0 then room:throwCard(chosen, params.skill_name, player, player) end
          return chosen
        end)
      end,
      askToChooseCard = function(self, player, params)
        return pick("askToChooseCard", player, params, function()
          local t = params.target
          local flag = params.flag
          if type(flag) == "table" and flag.card_data then return flag.card_data[1][2][1] end
          local ids = t:getCardIds(flag or "he")
          return ids[1]
        end)
      end,
      askToChooseCards = function(self, player, params)
        return pick("askToChooseCards", player, params, function()
          local flag = params.flag
          local ids
          if type(flag) == "table" and flag.card_data then ids = flag.card_data[1][2] else ids = params.target:getCardIds(flag or "he") end
          return table.slice(ids, 1, math.max(params.min or 1, 1) + 1)
        end)
      end,
      askToChooseCardsAndPlayers = function(self, player, params)
        return pick("askToChooseCardsAndPlayers", player, params, function()
          local ids = matchCards(player, params, "he")
          if params.cards then ids = table.filter(ids, function(id) return table.contains(params.cards, id) end) end
          return { params.targets[1] }, table.slice(ids, 1, math.max(params.min_card_num or 1, 1) + 1)
        end)
      end,
      -- 默认：用第一个牌名，目标取第一个合法目标（不需要目标的牌不选）
      askToUseVirtualCard = function(self, player, params)
        return pick("askToUseVirtualCard", player, params, function()
          local names = type(params.name) == "table" and params.name or { params.name }
          for _, nm in ipairs(names) do
            local card = Fk:cloneCard(nm)
            card.skillName = params.skill_name
            if params.subcards then card:addSubcards(params.subcards) end
            local tos = {}
            if card.skill:getMinTargetNum(player) > 0 then
              local ex = params.extra_data and params.extra_data.exclusive_targets
              local t = table.find(self.alive_players, function(p)
                if ex and not table.contains(ex, p.id) then return false end
                return card.skill:targetFilter(player, p, {}, {}, card, { bypass_distances = true, bypass_times = true })
              end)
              if not t then goto continue end
              tos = { t }
            end
            do
              local use = { from = player, tos = tos, card = card, extraUse = true }
              self:useCard(use)
              return use
            end
            ::continue::
          end
        end)
      end,
      askToJointCards = function(self, player, params)
        return pick("askToJointCards", player, params, function()
          local ret = {}
          for _, p in ipairs(params.players) do
            local ids = p:getCardIds(params.include_equip and "he" or "h")
            ret[p] = { ids[1] }
          end
          return ret
        end)
      end,
      askToUseActiveSkill = function(self, player, params)
        return pick("askToUseActiveSkill", player, params, function()
          return Room.askToUseActiveSkill(self, player, params)
        end)
      end,
    }
  end

  function h.inRound(fn)
    local e = GameEvent.Round:create(RoundData:new{})
    e.main = function() local ok, err = xpcall(fn, debug.traceback) check(ok, "inRound: %s", tostring(err)) end
    e:exec()
  end
  --- 在 p 的回合里、指定阶段（默认出牌阶段）执行 fn
  function h.inTurn(p, fn, phase)
    -- 真实对局里回合内 RoundCount 必有值（如俐影/铃音读它）；测试直接造回合时补上
    if room:getBanner("RoundCount") == nil then room:setBanner("RoundCount", 1) end
    -- 根目录引擎（0.5.25）只在轮次/额外回合里 setCurrent，Turn 事件本身不设（新版 freekill-core 在 Turn:prepare 里设）；
    -- 测试直接造 Turn，所以这里补上，和真实对局一致
    if room.current ~= p then room:setCurrent(p) end
    local e = GameEvent.Turn:create(TurnData:new(p, "game_rule", {}))
    e.main = function(self)
      p.phase = Player.PhaseNone
      room.logic:trigger(fk.TurnStart, p, self.data)
      local ph = GameEvent.Phase:create(PhaseData:new{ who = p, reason = "game_rule", phase = phase or Player.Play })
      ph.main = function(s)
        p.phase = s.data.phase
        room.logic:trigger(fk.EventPhaseStart, p, s.data)
        local ok, err = xpcall(fn, debug.traceback)
        check(ok, "inTurn: %s", tostring(err))
      end
      ph:exec()
    end
    e:exec()
  end
  function h.act(p, skill, cards, targets, interaction)
    return room:handleUseCardReply(p, {
      card = { skill = skill, subcards = cards or {} },
      targets = table.map(targets or {}, function(t) return t.id end),
      interaction_data = interaction,
    })
  end
  function h.use(from, name, tos, extra)
    room:useVirtualCard(name, nil, from, tos, "test", extra ~= false)
  end
  function h.phaseStart(p, phase, ev)
    local old = p.phase
    p.phase = phase or Player.Finish
    room.logic:trigger(ev or fk.EventPhaseStart, p, PhaseData:new{ who = p, reason = "game_rule", phase = p.phase })
    p.phase = old
  end
  function h.putTop(pred)
    local id = table.find(room.draw_pile, function(i) return pred(Fk:getCardById(i)) end)
    if not id then
      id = table.find(room.discard_pile, function(i) return pred(Fk:getCardById(i)) end)
      assert(id, "putTop: no such card")
      room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, "test")
    end
    table.removeOne(room.draw_pile, id) table.insert(room.draw_pile, 1, id)
    return id
  end
  function h.hand(p) return p:getHandcardNum() end
  function h.trig(event, target, data) room.logic:trigger(event, target, data) end
  return h
end

return U
