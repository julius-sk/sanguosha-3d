-- General: tj106__jiehuangyueying (界黄月英)  Skill: tj106__jizhi (集智)
-- adapted from standard_ex/pkg/general/skills/jizhi.lua (GPL-3.0)
local skill = fk.CreateSkill {
  name = "tj106__jizhi",
}

Fk:loadTranslationTable{
  ["tj106__jizhi"] = "集智",
  [":tj106__jizhi"] = "当你使用锦囊牌时，你可以摸一张牌。若此牌是：基本牌，你本回合手牌上限+1；装备牌，你本回合使用【杀】的次数+1；锦囊牌，你使用下一张即时牌无法被响应。",

  ["@@tj106__jizhi_noresponse"] = "集智 不可响应",
}

skill:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and data.card.type == Card.TypeTrick
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:drawCards(1, skill.name)
    if #cards == 0 or player.dead then return end
    local card = Fk:getCardById(cards[1])
    if card.type == Card.TypeBasic then
      room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 1)
    elseif card.type == Card.TypeEquip then
      room:addPlayerMark(player, "tj106__jizhi_slash-turn", 1)
    elseif card.type == Card.TypeTrick then
      room:setPlayerMark(player, "@@tj106__jizhi_noresponse", 1)
    end
  end,
})

skill:addEffect("targetmod", {
  residue_func = function(self, player, skill_, scope, card)
    if card and card.trueName == "slash" and scope == Player.HistoryPhase then
      return player:getMark("tj106__jizhi_slash-turn")
    end
  end,
})

-- The next instant card (basic card or non-delayed trick) cannot be responded to.
-- Declared earlier than fk.CardUsing, so the trick that triggered the draw is not affected.
skill:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj106__jizhi_noresponse") > 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj106__jizhi_noresponse", 0)
    data.disresponsiveList = table.simpleClone(room.players)
  end,
})

local AI = Fk.Ltk.AI
skill:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return skill
