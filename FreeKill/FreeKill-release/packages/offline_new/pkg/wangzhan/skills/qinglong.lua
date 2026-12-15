
local qinglong = fk.CreateSkill {
  name = "wzzz__qinglong",
}

Fk:loadTranslationTable{
  ["wzzz__qinglong"] = "青龙",
  [":wzzz__qinglong"] = "当你使用的【杀】被目标角色抵消时，你可以对其使用一张红色的【杀】（有距离限制）。",

  ["#wzzz__qinglong-use"] = "青龙：你可以对 %dest 使用一张红色【杀】",

  ["$wzzz__qinglong1"] = "赤兔倚东风，挽袖抚髯，问挡我者何人？",
  ["$wzzz__qinglong2"] = "霜刃偃皓月，青龙啸野，竖子可识关公？",
}

qinglong:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qinglong.name) and
      data.from == player and data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseCard(player, {
      skill_name = "slash",
      pattern = "slash|.|red",
      prompt = "#wzzz__qinglong-use::" .. data.to.id,
      cancelable = true,
      extra_data = {
        must_targets = { data.to.id },
        exclusive_targets = { data.to.id },
        bypass_distances = false,
        bypass_times = true,
      }
    })
    if use then
      use.extraUse = true
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

return qinglong
