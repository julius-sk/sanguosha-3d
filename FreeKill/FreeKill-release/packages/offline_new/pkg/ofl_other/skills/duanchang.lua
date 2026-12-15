
local duanchang = fk.CreateSkill {
  name = "ofl_ex__duanchang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl_ex__duanchang"] = "断肠",
  [":ofl_ex__duanchang"] = "锁定技，当你死亡时，你令杀死你的角色失去所有技能或弃置所有牌。",

  ["#ofl_ex__duanchang-invoke"] = "断肠：令 %dest 失去所有技能或弃置所有牌",
  ["ofl_ex__duanchang_skill"] = "失去所有技能",
  ["ofl_ex__duanchang_discard"] = "弃置所有牌",
}

duanchang:addEffect(fk.Death, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duanchang.name, false, true) and
      data.killer and not data.killer.dead
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.killer } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      skill_name = duanchang.name,
      prompt = "#ofl_ex__duanchang-invoke::"..data.killer.id,
      choices = { "ofl_ex__duanchang_skill", "ofl_ex__duanchang_discard" }
    })
    if choice == "ofl_ex__duanchang_skill" then
      local skills = {}
      for _, s in ipairs(data.killer:getSkillNameList()) do
        if not Fk.skill_skels[s].mode_skill then
          table.insert(skills, "-" .. s)
        end
      end
      room:handleAddLoseSkills(data.killer, skills)
    else
      data.killer:throwAllCards("he", duanchang.name)
    end
  end,
})

return duanchang
