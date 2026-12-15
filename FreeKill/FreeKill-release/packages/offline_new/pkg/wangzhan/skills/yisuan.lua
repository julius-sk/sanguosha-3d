
local yisuan = fk.CreateSkill {
  name = "wzzz__yisuan",
}

Fk:loadTranslationTable{
  ["wzzz__yisuan"] = "亦算",
  [":wzzz__yisuan"] = "每阶段限一次，当你于出牌阶段内使用的普通锦囊牌结算结束后进入弃牌堆时，你可以失去1点体力或减1点体力上限，获得之。",

  ["#wzzz__yisuan-invoke"] = "亦算：你可以失去1点体力或减1点体力上限，获得%arg",

  ["$wzzz__yisuan1"] = "凶狼善谋，贪豺可算！",
  ["$wzzz__yisuan2"] = "虓虎虽勇，亦在吾算计之中！",
}

yisuan:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yisuan.name) and player.phase == Player.Play and
      data.card:isCommonTrick() and player.room:getCardArea(data.card) == Card.Processing and
      player:usedSkillTimes(yisuan.name, Player.HistoryPhase) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = { "loseMaxHp" }
    if player.hp > 0 then
      table.insert(choices, 1, "loseHp")
    end
    local choice = room:askToChoice(player, {
      skill_name = yisuan.name,
      prompt = "#wzzz__yisuan-invoke:::"..data.card:toLogString(),
      choices = choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "loseHp" then
      room:loseHp(player, 1, yisuan.name, player)
    else
      room:changeMaxHp(player, -1)
    end
    if player.dead then return end
    room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, yisuan.name)
  end,
})

return yisuan
