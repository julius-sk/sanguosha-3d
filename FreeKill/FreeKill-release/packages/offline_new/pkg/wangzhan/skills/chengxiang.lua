
local chengxiang = fk.CreateSkill{
  name = "wzzz__chengxiang",
}

Fk:loadTranslationTable{
  ["wzzz__chengxiang"] = "称象",
  [":wzzz__chengxiang"] = "当你受到伤害后，你可以亮出牌堆顶的四张牌，获得其中任意张数量点数之和不大于13的牌；"..
  "若获得的牌点数之和恰好为13，你可以复原武将牌或下次发动〖称象〗亮出牌堆顶五张牌。",

  ["#wzzz__chengxiang-choice"] = "称象：你可以选择一项",
  ["wzzz__chengxiang_extra"] = "下次“称象”亮出五张牌",

  ["$wzzz__chengxiang1"] = "谁知道称大象需要几步？",
  ["$wzzz__chengxiang2"] = "象虽大，然可并舟称之。",
}

chengxiang:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local num = 4
    if player:getMark(chengxiang.name) > 0 then
      num = 5
      room:setPlayerMark(player, chengxiang.name, 0)
    end
    local cards = room:getNCards(num)
    room:turnOverCardsFromDrawPile(player, cards, chengxiang.name)
    local get = room:askToArrangeCards(player, {
      skill_name = chengxiang.name,
      card_map = { cards },
      prompt = "#chengxiang-choose",
      free_arrange = false,
      box_size = 0,
      max_limit = { num, num },
      min_limit = {0, 1},
      poxi_type = "chengxiang",
      default_choice = { {}, { cards[1] } },
    })[2]
    local n = 0
    for _, id in ipairs(get) do
      n = n + Fk:getCardById(id).number
    end
    room:moveCardTo(get, Player.Hand, player, fk.ReasonJustMove, chengxiang.name, nil, true, player)
    if n == 13 and not player.dead then
      local choice = room:askToChoice(player, {
        choices = { "reset", "wzzz__chengxiang_extra" },
        skill_name = chengxiang.name,
        prompt = "#wzzz__chengxiang-choice",
        cancelable = true,
      })
      if choice == "reset" then
        player:reset()
      elseif choice == "wzzz__chengxiang_extra" then
        room:setPlayerMark(player, chengxiang.name, 1)
      end
    end
    room:cleanProcessingArea(cards, chengxiang.name)
  end
})

chengxiang:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return chengxiang
