-- General: 关宁 (tj166__guanning)
-- Skill: 修文 (tj166__xiuwen)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiuwen.lua (GPL-3.0)
local tj166__xiuwen = fk.CreateSkill {
  name = "tj166__xiuwen",
}

Fk:loadTranslationTable{
  ["tj166__xiuwen"] = "修文",
  [":tj166__xiuwen"] = "每局游戏你使用每种牌名的第一张牌时，你摸一张牌。",
}

tj166__xiuwen:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj166__xiuwen.name) and
      data.extra_data and data.extra_data.tj166__xiuwen
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj166__xiuwen.name)
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj166__xiuwen.name, true) and
      not table.contains(player:getTableMark(tj166__xiuwen.name), data.card.trueName)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMark(player, tj166__xiuwen.name, data.card.trueName)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj166__xiuwen = true
  end,
})

tj166__xiuwen:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, tj166__xiuwen.name, 0)
end)

tj166__xiuwen:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:drawCards(ai.player, 1, self.skill_name)
    end) > 0
  end,
})

return tj166__xiuwen
