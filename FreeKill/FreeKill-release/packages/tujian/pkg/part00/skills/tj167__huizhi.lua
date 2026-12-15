-- General: 张瑾云 (tj167__zhangjinyun)
-- Skill: 蕙质 (tj167__huizhi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/huizhi.lua (GPL-3.0)
local tj167__huizhi = fk.CreateSkill {
  name = "tj167__huizhi",
}

Fk:loadTranslationTable{
  ["tj167__huizhi"] = "蕙质",
  [":tj167__huizhi"] = "准备阶段或你进入过濒死回合的回合结束时，你可以弃置任意张手牌，然后将手牌摸至与全场手牌数最多的角色相同。",

  ["#tj167__huizhi-invoke"] = "蕙质：弃置任意张手牌（可以不弃），然后将手牌摸至与全场手牌最多的角色相同",
}

local spec = {
  anim_type = "drawcard",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "discard_skill",
      prompt = "#tj167__huizhi-invoke",
      cancelable = true,
      extra_data = {
        num = 999,
        min_num = 0,
        include_equip = false,
        pattern = ".",
        skillName = tj167__huizhi.name,
      }
    })
    if success and dat then
      event:setCostData(self, {cards = dat.cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    if #cards > 0 then
      room:throwCard(cards, tj167__huizhi.name, player, player)
      if player.dead then return end
    end
    local n = 0
    for _, p in ipairs(room.alive_players) do
      n = math.max(n, p:getHandcardNum())
    end
    n = n - player:getHandcardNum()
    if n > 0 then
      room:drawCards(player, n, tj167__huizhi.name)
    end
  end,
}

tj167__huizhi:addEffect(fk.EventPhaseStart, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj167__huizhi.name) and player.phase == Player.Start
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- end of any turn during which you entered the dying state
tj167__huizhi:addEffect(fk.TurnEnd, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj167__huizhi.name) and
      #player.room.logic:getEventsOfScope(GameEvent.Dying, 1, function (e)
        return e.data.who == player
      end, Player.HistoryTurn) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- AI：总是发动。手牌已是唯一最多时一张不弃（弃了补不回来）；否则弃掉最不值钱的约三分之一手牌（不弃【桃】），换新牌。
tj167__huizhi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local player, others = ai.player, 0
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      others = math.max(others, p:getHandcardNum())
    end
    if player:getHandcardNum() > others then return {}, 1 end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, player:getHandcardNum() // 3 + 1), 1
  end,
})

return tj167__huizhi
