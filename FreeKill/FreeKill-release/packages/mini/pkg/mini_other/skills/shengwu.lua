
local shengwu = fk.CreateSkill {
  name = "mini__shengwu",
}

Fk:loadTranslationTable{
  ["mini__shengwu"] = "生物",
  [":mini__shengwu"] = "你受到1点伤害后，获得1枚“细胞”；回合开始时，你可以移去2枚“细胞”，回复1点体力。",

  ["@mini__shengwu"] = "细胞",
  ["#mini__shengwu-invoke"] = "生物：你可以移去2枚“细胞”，回复1点体力",
}

shengwu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__shengwu", data.damage)
  end,
})

shengwu:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shengwu.name) and
      player:getMark("@mini__shengwu") > 1 and player:isWounded()
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shengwu.name,
      prompt = "#mini__shengwu-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@mini__shengwu", 2)
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = shengwu.name,
    }
  end,
})

return shengwu
