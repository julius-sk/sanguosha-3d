
local xunjing = fk.CreateSkill{
  name = "xunjing",
}

Fk:loadTranslationTable{
  ["xunjing"] = "寻经",
  [":xunjing"] = "出牌阶段限一次，你可以观看牌堆顶的一张牌。若如此做，令你的上家交给你一张牌，若此牌与观看牌花色不同，"..
  "你可以对其上家重复此流程。此技能结算后，若你获得过与观看牌相同花色的牌，则你将X张手牌交给一名其他角色（X为你本次以此法获得的牌数）。",

  ["#xunjing"] = "寻经：观看牌堆顶一张牌，令上家交给你一张牌",
  ["#xunjing-give"] = "寻经：请交给 %src 一张牌",
  ["#xunjing-invoke"] = "寻经：是否继续令 %dest 交给你一张牌？",
  ["#xunjing-choose"] = "寻经：请将%arg张手牌交给一名其他角色",

  ["$xunjing1"] = "定我佛心不改，万里犹在一念间。",
  ["$xunjing2"] = "孤身渡流沙，独至寻佛法。",
}

xunjing:addEffect("active", {
  anim_type = "control",
  max_phase_use_time = 1,
  prompt = "#xunjing",
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return player:usedSkillTimes(xunjing.name, Player.HistoryPhase) == 0
  end,
  on_use = function (self, room, effect)
    local player = effect.from
    local id = room:getNCards(1)[1]
    room:viewCards(player, {
      cards = { id },
      skill_name = xunjing.name,
      prompt = "Top",
    })
    local target = player:getLastAlive()
    ---@cast target ServerPlayer
    local yes, n = false, 0
    while true do
      room:doIndicate(player, { target })
      if target:isNude() then break end
      local card = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = xunjing.name,
        prompt = "#xunjing-give:"..player.id,
        cancelable = false,
      })
      n = n + 1
      yes = Fk:getCardById(card[1]):compareSuitWith(Fk:getCardById(id))
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, xunjing.name, nil, false, target)
      if player.dead then return end
      target = target:getLastAlive()
      if yes or target == player or
        not room:askToSkillInvoke(player, {
          skill_name = xunjing.name,
          prompt = "#xunjing-invoke::"..target.id,
        }) then
        break
      end
    end
    if yes and not player:isKongcheng() and #room:getOtherPlayers(player, false) > 0 then
      local to, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = n,
        max_card_num = n,
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        pattern = ".|.|.|hand",
        skill_name = xunjing.name,
        prompt = "#xunjing-choose:::"..n,
        cancelable = false,
      })
      to = to[1]
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, xunjing.name, nil, false, player)
    end
  end
})

return xunjing
