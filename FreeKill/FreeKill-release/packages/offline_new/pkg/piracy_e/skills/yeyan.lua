local yeyan = fk.CreateSkill {
  name = "ofl__yeyan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__yeyan"] = "业炎",
  [":ofl__yeyan"] = "限定技，出牌阶段，你可以选择一项：1.对至多三名角色各造成1点火焰伤害；2.弃置四张花色均不相同的手牌并失去3点体力，"..
  "然后对一名角色造成3点火焰伤害，或选择两名角色，对其中一名角色造成2点火焰伤害，对另一名角色造成1点火焰伤害。"..
  "若你因此杀死了至少一名角色，回合结束时此技能视为未发动。",
}

yeyan:addEffect("active", {
  anim_type = "offensive",
  min_target_num = 1,
  max_target_num = 3,
  min_card_num = 0,
  max_card_num = 4,
  prompt = function(self, pplayer, selected_cards)
    local yeyan_type = self.interaction.data
    if yeyan_type == "great_yeyan" then
      return "#yeyan-great"
    elseif yeyan_type == "middle_yeyan" then
      if #selected_cards ~= 4 then
        return "#yeyan-middle"
      else
        return "#yeyan-middle-choose"
      end
    else
      return "#yeyan-small"
    end
  end,
  interaction = UI.ComboBox { choices = { "small_yeyan", "middle_yeyan", "great_yeyan" } },
  target_tip = function(self, to_select, selected, selected_cards, card, selectable, extra_data)
    if not selectable then return end
    if #selected == 0 then
      return { { content = self.interaction.data, type = "normal" } }
    else
      if to_select == selected[1] then
        return { {content = self.interaction.data, type = "warning"} }
      elseif table.contains(selected, to_select) then
        return { {content = "small_yeyan", type = "warning"} }
      else
        return { {content = "small_yeyan", type = "normal"} }
      end
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(yeyan.name, Player.HistoryGame) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return self.interaction.data ~= "small_yeyan" and #selected < 4 and
      table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select) and
      table.every(selected, function (id)
      return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id), true)
    end)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if self.interaction.data == "small_yeyan" then
      return #selected_cards == 0 and #selected < 3
    elseif self.interaction.data == "middle_yeyan" then
      return #selected_cards == 4 and #selected < 2
    else
      return #selected_cards == 4 and #selected == 0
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
    if #effect.cards > 0 then
      room:throwCard(effect.cards, yeyan.name, player, player)
    end
    if max_damage > 1 and not player.dead then
      room:loseHp(player, 3, yeyan.name, player)
    end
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
    return data.damage and data.damage.from and data.damage.from == player and
      data.damage.skillName == yeyan.name
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
      player:setSkillUseHistory(yeyan.name, 0, Player.HistoryGame)
    end)
  end,
})

return yeyan
