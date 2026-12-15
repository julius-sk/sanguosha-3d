-- General: tj091__chenlin (陈琳)  Skill: tj091__yaozuo (邀作)
-- adapted from tenyear/pkg/tenyear_mou/skills/yaozuo.lua (GPL-3.0)
local yaozuo = fk.CreateSkill {
  name = "tj091__yaozuo",
}

Fk:loadTranslationTable{
  ["tj091__yaozuo"] = "邀作",
  [":tj091__yaozuo"] = "出牌阶段限一次，你可以令所有其他角色同时选择是否展示一张手牌，然后你获得所有展示牌，并令展示牌点数最大的角色选择另一名其他角色，你对其选择角色发动一次“撰文”。若如此做，本回合你对每名未以此法展示牌的角色下次造成的伤害+1。",

  ["#tj091__yaozuo"] = "邀作：令所有其他角色选择是否展示一张手牌，你获得展示的牌",
  ["#tj091__yaozuo-show"] = "邀作：是否展示一张手牌并交给 %src？不展示则本回合其下次对你造成的伤害+1",
  ["#tj091__yaozuo-choose"] = "邀作：选择一名其他角色，%src 将对其发动“撰文”",
  ["@@tj091__yaozuo-turn"] = "邀作",
}

yaozuo:addEffect("active", {
  anim_type = "control",
  prompt = "#tj091__yaozuo",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(yaozuo.name, Player.HistoryPhase) == 0 and
      #Fk:currentRoom().alive_players > 1
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local others = room:getOtherPlayers(player, false)
    room:doIndicate(player, others)
    local askers = table.filter(others, function (p)
      return not p:isKongcheng()
    end)
    local result = {}
    if #askers > 0 then
      result = room:askToJointCards(player, {
        players = askers,
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = yaozuo.name,
        cancelable = true,
        prompt = "#tj091__yaozuo-show:"..player.id,
      }) or {}
    end
    local shown = {}
    for _, p in ipairs(askers) do
      local ids = result[p]
      if ids and #ids > 0 and table.contains(p:getCardIds("h"), ids[1]) then
        table.insert(shown, {p, ids[1]})
      end
    end
    for _, p in ipairs(others) do
      if not table.find(shown, function(dat) return dat[1] == p end) then
        room:addTableMarkIfNeed(p, "@@tj091__yaozuo-turn", player.id)
      end
    end
    if #shown == 0 then return end
    -- the biggest shown number; ties are broken by action order
    local best, best_num = nil, -1
    for _, dat in ipairs(shown) do
      dat[1]:showCards({dat[2]})
      local num = Fk:getCardById(dat[2]).number
      if num > best_num then
        best, best_num = dat[1], num
      end
    end
    local moves = {}
    for _, dat in ipairs(shown) do
      if not dat[1].dead and table.contains(dat[1]:getCardIds("h"), dat[2]) then
        table.insert(moves, {
          ids = {dat[2]},
          from = dat[1],
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonPrey,
          proposer = player,
          skillName = yaozuo.name,
          moveVisible = true,
        })
      end
    end
    if #moves > 0 and not player.dead then
      room:moveCards(table.unpack(moves))
    end
    if player.dead or best == nil or best.dead then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p ~= best
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(best, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj091__yaozuo-choose:"..player.id,
      skill_name = yaozuo.name,
      cancelable = false,
    })
    if to == nil or #to == 0 then to = {targets[1]} end

    local skill = Fk.skills["tj091__zhuanwen"]
    if skill == nil then return end
    room:notifySkillInvoked(player, "tj091__zhuanwen", "control")
    local event = fk.EventPhaseStart:new(room, player, {})
    event:setCostData(skill, {tos = to})
    skill:use(event, player, player, {})
  end,
})

yaozuo:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(data.to:getTableMark("@@tj091__yaozuo-turn"), player.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:removeTableMark(data.to, "@@tj091__yaozuo-turn", player.id)
    data:changeDamage(1)
  end,
})

-- AI：陈琳总是发动。被邀者：陈琳的队友展示最不值钱的一张；敌人只在体力 ≤2（怕伤害+1）时展示。
-- 点数最大者选撰文对象：陈琳的队友选手牌最多的敌人，否则选非己方手牌最少的角色。
local function yaozuoSrc(ai)
  local id = tonumber(((ai.data[2] or ""):split(":"))[2] or "")
  return id and ai.room:getPlayerById(id)
end

yaozuo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    return { {}, {} }, 60
  end,
})

yaozuo:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local src = yaozuoSrc(ai)
    if not src then return {}, 0 end
    if ai:isFriend(src) or ai.player.hp <= 2 then
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value")
      return { cards[1] }, 1
    end
    return {}, 0
  end,
})

yaozuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local src = yaozuoSrc(ai)
    local targets = ai:getEnabledTargets()
    local best, best_s
    for _, p in ipairs(targets) do
      local s
      if src and ai:isFriend(src) then
        s = (ai:isEnemy(p) and 100 or 0) + p:getHandcardNum()
      else
        s = (ai:isFriend(p) and 0 or 100) - p:getHandcardNum()
      end
      if best_s == nil or s > best_s then best, best_s = p, s end
    end
    return { best }, 1
  end,
})

return yaozuo
