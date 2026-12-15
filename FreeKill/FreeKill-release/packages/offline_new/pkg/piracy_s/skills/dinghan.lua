
local dinghan = fk.CreateSkill {
  name = "ofl__dinghan",
}

Fk:loadTranslationTable{
  ["ofl__dinghan"] = "定汉",
  [":ofl__dinghan"] = "每种牌名限一次，当你成为锦囊牌的目标时，你可以令此牌对你无效，若如此做，本局游戏当你使用同名牌时，你摸一张牌。",

  ["#ofl__dinghan-invoke"] = "定汉：是否令%arg对你无效？",
  ["@$ofl__dinghan"] = "定汉",
}

dinghan:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dinghan.name) and not data.cancelled and
      data.card.type == Card.TypeTrick and
      not table.contains(player:getTableMark("@$ofl__dinghan"), data.card.trueName)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = dinghan.name,
      prompt = "#ofl__dinghan-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function (self, event, target, player, data)
    player.room:addTableMark(player, "@$ofl__dinghan", data.card.trueName)
    data:setNullified(player)
  end,
})

dinghan:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dinghan.name) and
      table.contains(player:getTableMark("@$ofl__dinghan"), data.card.trueName)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, dinghan.name)
  end,
})

return dinghan
