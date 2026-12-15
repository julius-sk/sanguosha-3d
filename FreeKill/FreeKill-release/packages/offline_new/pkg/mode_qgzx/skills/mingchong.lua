
local mingchong = fk.CreateSkill {
  name = "ofl_qg__mingchong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__mingchong"] = "冥虫",
  [":ofl_qg__mingchong"] = "锁定技，你死亡时，若有其他己方角色存活，该角色获得技能〖毒针〗。",
}

mingchong:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingchong.name, false, true) and
      #player:getFriends(false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player:getFriends(false) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(player:getFriends(false)) do
      room:handleAddLoseSkills(p, "ofl_qg__duzhen")
    end
  end
})

return mingchong
