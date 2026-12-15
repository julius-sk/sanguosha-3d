local mouGuanxing = fk.CreateSkill{
  name = "mini_mou__guanxing",
  derived_piles = "mini_mou__guanxing_star",
  max_turn_use_time = 2,
  dynamic_desc = function (self, player)
    return "mini_mou__guanxing_inner:" .. player:getMark("@mini_mou__guanxing_cards")
  end,
}

Fk:loadTranslationTable{
  ["mini_mou__guanxing"] = "观星",
  [":mini_mou__guanxing"] = "你的回合限两次，准备阶段、出牌阶段或结束阶段，"..
    "你可以观看牌堆顶七张牌并选择一项：1.使用其中一张牌；2.以任意顺序放回牌堆顶或底。",
  [":mini_mou__guanxing_inner"] = "你的回合限两次，准备阶段、出牌阶段或结束阶段，"..
    "你可以观看牌堆顶{1}张牌并选择一项：1.使用其中一张牌；2.以任意顺序放回牌堆顶或底。",
  ["#mini_mou__guanxing"] = "观星：观看牌堆顶的%arg张牌，选择使用或放回",

  ["@mini_mou__guanxing_cards"] = "观星",
  ["#mini_mou__guanxing-use"] = "观星：观看牌堆顶的%arg张牌，使用一张牌或点击“取消”以任意顺序放回牌堆顶或底",

  ["$mini_mou__guanxing1"] = "观星定中原，毕其功于一役！",
  ["$mini_mou__guanxing2"] = "天有不测风云，谨慎为妙。",
}

---@param room Room
---@param player ServerPlayer
local doGuanxing = function (room, player)
  local n = player:getMark("@mini_mou__guanxing_cards")
  local cards = room:getNCards(n)
  if not room:askToUseRealCard(player, {
      pattern = cards,
      skill_name = mouGuanxing.name,
      prompt = "#mini_mou__guanxing-use:::" .. n,
      extra_data = {
        bypass_times = true,
        extraUse = true,
        expand_pile = cards,
      },
      cancelable = true,
    }) then
    cards = table.filter(cards, function (c)
      return room:getCardArea(c) == Card.DrawPile
    end)
    room:askToGuanxing(player, {
      cards = cards,
      skill_name = mouGuanxing.name,
    })
  end
end

mouGuanxing:addEffect("active", {
  anim_type = "control",
  times = function (self, player)
    return 2 - player:usedSkillTimes(mouGuanxing.name)
  end,
  prompt = function(self, player)
    return "#mini_mou__guanxing:::" .. player:getMark("@mini_mou__guanxing_cards")
  end,
  card_num = 0,
  target_num = 0,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    doGuanxing(room, effect.from)
  end,
  can_use = function (self, player)
    return player:getMark("@mini_mou__guanxing_cards") > 0
  end,
}, { check_skill_limit = true })

mouGuanxing:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mouGuanxing.name) and player:getMark("@mini_mou__guanxing_cards") > 0
      and (player.phase == Player.Start or player.phase == Player.Finish)
  end,
  on_use = function(self, event, target, player, data)
    doGuanxing(player.room, player)
  end,
}, { check_skill_limit = true })

mouGuanxing:addAcquireEffect(function (self, player)
  player.room:setPlayerMark(player, "@mini_mou__guanxing_cards", 7)
end)

mouGuanxing:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@mini_mou__guanxing_cards", 0)
end)

return mouGuanxing
