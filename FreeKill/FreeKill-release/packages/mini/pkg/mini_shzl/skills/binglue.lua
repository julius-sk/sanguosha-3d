local binglue = fk.CreateSkill {
  name = "mini__binglue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__binglue"] = "兵略",
  [":mini__binglue"] = "锁定技，当你发动〖飞军〗结算结束后，你摸一张牌；若为目标与你之前指定的目标均不同，改为摸两张牌。",

  ["$mini__binglue1"] = "围点打援之法，正应此时战机！",
  ["$mini__binglue2"] = "此寨久攻难下，当以避重就轻。",
}

binglue:addEffect(fk.AfterSkillEffect, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.skill.name == "feijun" and player:hasSkill(binglue.name)
  end,
  on_use = function(self, event, target, player, data)
    local n = 1
    local mark = player:getTableMark(binglue.name .. "-noclear")
    if #(data.skill_data.tos or {}) > 0 and not table.contains(mark, data.skill_data.tos[1].id) then
      n = 2
    end
    player:drawCards(n, binglue.name)
  end,

  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and data.skill.name == "feijun" and #(data.skill_data.tos or {}) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, binglue.name .. "-noclear", data.skill_data.tos[1].id)
  end,
})

return binglue
