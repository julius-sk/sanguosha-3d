
local baobian = fk.CreateSkill {
  name = "wzzz__baobian",
  tags = { Skill.Compulsory },
  related_skills = { "ol_ex__tiaoxin", "ex__paoxiao", "ol_ex__shensu" },
}

Fk:loadTranslationTable{
  ["wzzz__baobian"] = "豹变",
  [":wzzz__baobian"] = "锁定技，当你受到伤害后，你依次获得以下技能：〖挑衅〗、〖咆哮〗、〖神速〗。",

  ["$wzzz__baobian1"] = "穷途末路，恰是英才豹变时。",
  ["$wzzz__baobian2"] = "山穷水尽，唯效豹变可求生。",
}

baobian:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baobian.name) and
      table.find({ "ol_ex__tiaoxin", "ex__paoxiao", "ol_ex__shensu" }, function(s)
        return not player:hasSkill(s, true)
      end)
  end,
  on_use = function(self, event, target, player, data)
    for _, s in ipairs({ "ol_ex__tiaoxin", "ex__paoxiao", "ol_ex__shensu" }) do
      if not player:hasSkill(s, true) then
        player.room:handleAddLoseSkills(player, s)
        return
      end
    end
  end,
})

return baobian
