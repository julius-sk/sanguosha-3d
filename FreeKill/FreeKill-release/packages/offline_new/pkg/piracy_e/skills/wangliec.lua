
local wangliec = fk.CreateSkill {
  name = "ofl_shi__wangliec",
}

Fk:loadTranslationTable{
  ["ofl_shi__wangliec"] = "往烈",
  [":ofl_shi__wangliec"] = "出牌阶段开始时，你可以展示一张手牌，你于此阶段内使用此颜色牌无距离限制且不可被响应。",

  ["#ofl_shi__wangliec-invoke"] = "往烈：展示一张手牌，此阶段使用此颜色牌无距离限制且不可被响应",
  ["@ofl_shi__wangliec-phase"] = "往烈",

  ["$ofl_shi__wangliec1"] = "上将者，但建今日之功，不刊往昔之烈。",
  ["$ofl_shi__wangliec2"] = "一人之兵，如震如霆，霆霆冥冥，天下皆惊。",
}

wangliec:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wangliec.name) and player.phase == Player.Play and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = wangliec.name,
      prompt = "#ofl_shi__wangliec-invoke",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    room:setPlayerMark(player, "@ofl_shi__wangliec-phase", Fk:getCardById(id):getColorString())
  end,
})

wangliec:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:getMark("@ofl_shi__wangliec-phase") and card and
      card:matchPattern(".|.|"..player:getMark("@ofl_shi__wangliec-phase"))
  end,
})

wangliec:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and
      data.card:getColorString() == player:getMark("@ofl_shi__wangliec-phase")
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive()
  end,
})

return wangliec
