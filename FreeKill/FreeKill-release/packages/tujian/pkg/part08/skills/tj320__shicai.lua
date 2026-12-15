-- General: 许攸 (tj320__xuyou) / Skill: 恃才 (tj320__shicai)
-- adapted from shzl/pkg/shadow/skills/shicai.lua (FreeKill community package, GPL-3.0)
local tj320__shicai = fk.CreateSkill {
  name = "tj320__shicai",
}

Fk:loadTranslationTable{
  ["tj320__shicai"] = "恃才",
  [":tj320__shicai"] = "当你使用牌时，若本回合未使用过同类牌，你可以在此牌结算结束之后将之以任意顺序置于牌堆顶，然后摸一张牌。当你受到伤害后，你可以视为对一名角色使用一张【火攻】。",

  ["#tj320__shicai-invoke"] = "恃才：是否将%arg置于牌堆顶，然后摸一张牌？",

  ["#tj320__shicai-fire"] = "恃才：你可以视为对一名角色使用一张【火攻】",
  ["@tj320__shicai-turn"] = "恃才",

}

tj320__shicai:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj320__shicai.name) and
      table.contains({ Card.PlayerEquip, Card.Processing }, player.room:getCardArea(data.card)) then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == player and e.data.card.type == data.card.type
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj320__shicai.name,
      prompt = "#tj320__shicai-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local toPut = Card:getIdList(data.card)

    if #toPut > 1 then
      toPut = room:askToGuanxing(player, {
        cards = toPut,
        top_limit = { #toPut, #toPut },
        bottom_limit = { 0, 0 },
        skill_name = tj320__shicai.name,
        skip = true,
      }).top
      toPut = table.reverse(toPut)
    end

    room:moveCardTo(toPut, Card.DrawPile, nil, fk.ReasonPut, tj320__shicai.name, nil, true)
    player:drawCards(1, tj320__shicai.name)
  end,
})

tj320__shicai:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj320__shicai.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@tj320__shicai-turn", data.card:getTypeString().."_char")
  end,
})

-- 当你受到伤害后，你可以视为对一名角色使用一张【火攻】（图鉴版新增）
tj320__shicai:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj320__shicai.name)
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askToUseVirtualCard(player, {
      name = "fire_attack",
      skill_name = tj320__shicai.name,
      prompt = "#tj320__shicai-fire",
      cancelable = true,
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

tj320__shicai:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local data = ai.room.logic:getCurrentEvent().data._data
    return ai:getBenefitOfEvents(function(logic)
      logic:moveCardTo(data.card, Card.DrawPile, nil, fk.ReasonPut)
      logic:drawCards(ai.player, 1)
    end) >= 0
  end,
})

return tj320__shicai
