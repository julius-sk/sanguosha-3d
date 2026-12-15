-- General: 吕玲绮 (tj327__lvlingqi) / Skill: 帼武 (tj327__guowu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/guowu.lua (FreeKill community package, GPL-3.0)
local tj327__guowu = fk.CreateSkill {
  name = "tj327__guowu",
}

Fk:loadTranslationTable {
  ["tj327__guowu"] = "帼武",
  [":tj327__guowu"] = "出牌阶段开始时，你可以展示所有手牌，若其中包含的类别数：大于0，你获得弃牌堆中的一张【杀】；大于1，此阶段你使用牌无距离限制；大于2，此阶段你使用【杀】或普通锦囊牌可以增加至多两个目标。",

  ["#tj327__guowu-choose"] = "帼武：你可以为%arg增加至多两个目标",

}

tj327__guowu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj327__guowu.name) and player.phase == Player.Play and
      not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.simpleClone(player:getCardIds("h"))
    player:showCards(cards)
    if player.dead then return end
    local types = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(types, Fk:getCardById(id).type)
    end
    if #types > 1 then
      room:setPlayerMark(player, "guowu2-phase", 1)
    end
    if #types > 2 then
      room:setPlayerMark(player, "guowu3-phase", 1)
    end
    local card = room:getCardsFromPileByRule("slash", 1, "discardPile")
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, tj327__guowu.name, nil, true, player)
    end
  end,
})

tj327__guowu:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("guowu3-phase") > 0 and not player.dead and
      (data.card:isCommonTrick() or data.card.trueName == "slash") and #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 2,
      targets = data:getExtraTargets(),
      skill_name = tj327__guowu.name,
      prompt = "#tj327__guowu-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})


tj327__guowu:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return card and player:getMark("guowu2-phase") > 0
  end,
})

tj327__guowu:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj327__guowu
