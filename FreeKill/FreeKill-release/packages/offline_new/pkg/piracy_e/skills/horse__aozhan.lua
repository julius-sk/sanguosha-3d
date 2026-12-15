local aozhan = fk.CreateSkill {
  name = "horse__aozhan",
  related_skills = { "ol_ex__shensu", "wushuang", "lima", "guanjue" },
}

Fk:loadTranslationTable{
  ["horse__aozhan"] = "傲战",
  [":horse__aozhan"] = "出牌阶段限一次，你可以消耗1点速度，获得以下一个技能并摸一张牌：〖神速〗〖无双〗〖骊马〗〖冠绝〗。",

  ["#horse__aozhan"] = "傲战：消耗1点速度，获得一个技能并摸一张牌",
}

aozhan:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#horse__aozhan",
  interaction = function (self, player)
    local all_choices = { "ol_ex__shensu", "wushuang", "lima", "guanjue" }
    local choices = table.filter(all_choices, function(s)
      return not player:hasSkill(s, true)
    end)
    return UI.ComboBox { choices = choices , all_choices = all_choices}
  end,
  can_use = function (self, player)
    return player:usedSkillTimes(aozhan.name, Player.HistoryPhase) == 0 and
      player:getMark("@ofl_speed") > 0 and
      table.find(aozhan.related_skills, function (s)
        return not player:hasSkill(s, true)
      end)
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@ofl_speed", 1)
    room:handleAddLoseSkills(player, self.interaction.data, nil, true, false)
    player:drawCards(1, aozhan.name)
  end
})

return aozhan
