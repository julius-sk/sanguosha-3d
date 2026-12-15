
local feijun = fk.CreateSkill {
  name = "mobile__feijun",
}

Fk:loadTranslationTable{
  ["mobile__feijun"] = "飞军",
  [":mobile__feijun"] = "出牌阶段限一次，你可以弃置任意张牌并选择一名其他角色，然后若其："..
  "1.手牌数大于你，你获得其一张牌；2.装备区里的牌数大于你，你弃置其装备区里的一张牌；3.不是此技能上次发动的目标，你摸两张牌。",

  ["#mobile__feijun"] = "飞军：弃置任意张牌并选择一名角色，执行后续效果",
  ["#mobile__feijun-prey"] = "飞军：获得 %dest 一张牌",
  ["#mobile__feijun-discard"] = "飞军：弃置 %dest 一张装备",

  ["$mobile__feijun1"] = "为兵者，当疾如御风，烈如林虎！",
  ["$mobile__feijun2"] = "吾军锐气至此，孰敢亲试锋芒！",
}

feijun:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mobile__feijun",
  min_card_num = 1,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(feijun.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local draw = target ~= player:getMark(feijun.name)
    room:setPlayerMark(player, feijun.name, target)
    room:throwCard(effect.cards, feijun.name, player, player)
    if player.dead then return end
    if target:getHandcardNum() > player:getHandcardNum() then
      local card = room:askToChooseCard(player, {
        target = target,
        flag = "he",
        skill_name = feijun.name,
        prompt = "#mobile__feijun-prey::"..target.id,
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, feijun.name, nil, false, player)
      if player.dead then return end
    end
    if #target:getCardIds("e") > #player:getCardIds("e") then
      local card = room:askToChooseCard(player, {
        target = target,
        flag = "e",
        skill_name = feijun.name,
        prompt = "#mobile__feijun-discard::"..target.id,
      })
      room:throwCard(card, feijun.name, target, player)
      if player.dead then return end
    end
    if draw then
      player:drawCards(2, feijun.name)
    end
  end,
})

return feijun
