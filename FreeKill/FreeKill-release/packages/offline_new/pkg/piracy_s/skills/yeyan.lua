local yeyan = fk.CreateSkill {
  name = "ofl3__yeyan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl3__yeyan"] = "业炎",
  [":ofl3__yeyan"] = "限定技，出牌阶段，你可以将至多X点火焰伤害分配给至多三名角色，"..
  "若你因此杀死了角色，此技能视为未发动并令X-1（X初始为3）。",

  ["#ofl3__yeyan"] = "业炎：分配至多%arg点火焰伤害！",

  ["$ofl3__yeyan1"] = "烈火燎原，寸草无生！",
  ["$ofl3__yeyan2"] = "天降业火，尔等灰飞烟灭！",
}

yeyan:addEffect("active", {
  anim_type = "offensive",
  card_num = 0,
  min_target_num = 1,
  max_target_num = function (self, player)
    return 3 - player:getMark(yeyan.name)
  end,
  prompt = function(self, player, selected_cards)
    return "#ofl3__yeyan:::"..(3 - player:getMark(yeyan.name))
  end,
  interaction = function (self, player)
    local choices = { "small_yeyan" }
    if player:getMark(yeyan.name) < 2 then
      table.insert(choices, "middle_yeyan")
      if player:getMark(yeyan.name) == 0 then
        table.insert(choices, "great_yeyan")
      end
    end
    return UI.ComboBox { choices = choices }
  end,
  target_tip = function(self, to_select, selected, selected_cards, card, selectable, extra_data)
    if not selectable then return end
    if #selected == 0 then
      return { { content = self.interaction.data, type = "normal" } }
    else
      if to_select == selected[1] then
        return { { content = self.interaction.data, type = "warning" } }
      elseif table.contains(selected, to_select) then
        return { { content = "small_yeyan", type = "warning" } }
      else
        return { { content = "small_yeyan", type = "normal" } }
      end
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(yeyan.name, Player.HistoryGame) == 0 and
      player:getMark(yeyan.name) < 3
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if self.interaction.data == "small_yeyan" then
      return #selected < 3
    elseif self.interaction.data == "middle_yeyan" then
      return #selected < 2
    else
      return #selected == 0
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local first = effect.tos[1]
    local max_damage = 1
    if self.interaction.data == "middle_yeyan" then
      max_damage = 2
    elseif self.interaction.data == "great_yeyan" then
      max_damage = 3
    end
    room:sortByAction(effect.tos)
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = (p == first) and max_damage or 1,
          damageType = fk.FireDamage,
          skillName = yeyan.name,
        }
      end
    end
  end,
})

yeyan:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return data.damage and data.damage.from == player and
      data.damage.skillName == yeyan.name
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    player:setSkillUseHistory(yeyan.name, 0, Player.HistoryGame)
    room:addPlayerMark(player, yeyan.name, 1)
  end,
})

return yeyan
