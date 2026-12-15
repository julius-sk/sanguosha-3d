
local guanxing = fk.CreateSkill{
  name = "wzzz__guanxing",
  derived_piles = "$wzzz__star",
}

Fk:loadTranslationTable{
  ["wzzz__guanxing"] = "观星",
  [":wzzz__guanxing"] = "准备阶段，你可以观看牌堆顶的X张牌，若“星”的数量小于X，你可以将其中一张牌置于武将牌上，称为“星”，"..
  "然后将其余牌以任意顺序置于牌堆顶或牌堆底。若你将其余牌均置于牌堆底或你未发动〖知天〗时未因此法获得“星”，"..
  "结束阶段，你可以再发动一次〖观星〗（X为5，角色数为2时改为3）。",

  ["$wzzz__star"] = "星",
  ["#wzzz__guanxing-ask"] = "观星：你可以将其中一张牌置为“星”",

  ["$wzzz__guanxing1"] = "天星之变，吾窥探一二。",
  ["$wzzz__guanxing2"] = "星途莫测，细细推敲。",
}

guanxing:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guanxing.name) and
    (player.phase == Player.Start or (player.phase == Player.Finish and player:getMark("wzzz__guanxing-turn") > 0))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #room.alive_players <= 2 and 3 or 5
    local cards = room:getNCards(n)
    room:turnOverCardsFromDrawPile(player, cards, guanxing.name, false)
    if #player:getPile("$wzzz__star") < n then
      local card = room:askToChooseCards(player, {
        target = player,
        min = 1,
        max = 1,
        flag = { card_data = { { guanxing.name, cards } } },
        skill_name = guanxing.name,
        prompt = "#wzzz__guanxing-ask",
        cancelable = true,
      })
      if #card > 0 then
        table.removeOne(cards, card[1])
        player:addToPile("$wzzz__star", card, false, guanxing.name, player)
        if player.dead then
          room:cleanProcessingArea(cards)
          return
        end
      elseif player.phase == Player.Start and player:usedSkillTimes("wzzz__zhitian", Player.HistoryGame) == 0 then
        room:setPlayerMark(player, "wzzz__guanxing-turn", 1)
      end
    end
    local result = room:askToGuanxing(player, { cards = cards })
    if #result.top == 0 and player.phase == Player.Start then
      room:setPlayerMark(player, "wzzz__guanxing-turn", 1)
    end
  end,
})

return guanxing
