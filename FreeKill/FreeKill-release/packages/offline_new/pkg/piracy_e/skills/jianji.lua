
local jianji = fk.CreateSkill{
  name = "ofl__jianji",
}

Fk:loadTranslationTable{
  ["ofl__jianji"] = "谏计",
  [":ofl__jianji"] = "出牌阶段限一次，你可以令一名其他角色摸一张牌，然后该角色可以对“点虎”角色无距离限制使用此牌，或将此牌当【杀】使用。",

  ["#ofl__jianji"] = "谏计：令一名其他角色摸一张牌，其可以使用之",
  ["#ofl__jianji-use"] = "谏计：你可以对“点虎”角色使用%arg，或将此牌当【杀】使用",
  ["ofl__jianji_dianhu"] = "对“点虎”角色使用",
  ["ofl__jianji_slash"] = "当【杀】使用",

  ["$ofl__jianji1"] = "锦上添花，不如雪中送炭。",
  ["$ofl__jianji2"] = "密计交于将军，可解燃眉之困。",
}

jianji:addAuxActiveSkill("#ofl__jianji_active", {
  card_num = 0,
  interaction = UI.OptionBox { options = { "ofl__jianji_dianhu", "ofl__jianji_slash" } },
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if self.interaction.data == "ofl__jianji_dianhu" then
      local card = Fk:getCardById(self.card)
      if card:getSkill(player):getMinTargetNum(player) > 1 and not card.multiple_targets then
        if #selected == 0 then
          return table.contains(self.ofl__dianhu, to_select.id) and
            card:getSkill(player):targetFilter(player, to_select, selected, {}, card, { bypass_distances = true, bypass_times = true })
        else
          return card:getSkill(player):targetFilter(player, to_select, selected, {}, card, { bypass_distances = true, bypass_times = true })
        end
      else
        return table.contains(self.ofl__dianhu, to_select.id) and
          card:getSkill(player):modTargetFilter(player, to_select, selected, card, { bypass_distances = true, bypass_times = true })
      end
    else
      local card = Fk:cloneCard("slash", nil, nil, jianji.name, self.card)
      return card:getSkill(player):targetFilter(player, to_select, selected, {}, card, { bypass_times = true })
    end
  end,
  feasible = function (self, player, selected, selected_cards)
    if self.interaction.data == "ofl__jianji_dianhu" then
      local card = Fk:getCardById(self.card)
      return card:getSkill(player):feasible(player, selected, {})
    else
      local card = Fk:cloneCard("slash", nil, nil, jianji.name, self.card)
      return card:getSkill(player):feasible(player, selected, {})
    end
  end,
})

jianji:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl__jianji",
  card_num = 0,
  target_num = 1,
  --can_use = function(self, player)
    --return player:usedSkillTimes(jianji.name, Player.HistoryPhase) == 0
  --end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local targets = player:getTableMark("ofl__dianhu")
    local card = target:drawCards(1, jianji.name)
    if #card == 0 then return end
    if not target.dead and table.contains(target:getCardIds("h"), card[1]) then
      local success, dat = room:askToUseActiveSkill(target, {
        skill_name = "#ofl__jianji_active",
        prompt = "#ofl__jianji-use:::"..Fk:getCardById(card[1]):toLogString(),
        extra_data = {
          card = card[1],
          ofl__dianhu = targets,
        },
      })
      if success and dat then
        if dat.interaction == "ofl__jianji_slash" then
          if #dat.targets > 0 then
            room:useVirtualCard("slash", card, target, dat.targets, jianji.name, true)
          else
            card = Fk:cloneCard("slash", nil, nil, jianji.name, card)
            targets = card:getDefaultTarget(target, { bypass_times = true })
            room:useVirtualCard("slash", card, target, targets, jianji.name, true)
          end
        else
          card = Fk:getCardById(card[1])
          targets = #dat.targets > 0 and dat.targets or card:getDefaultTarget(target, { bypass_distances = true, bypass_times = true })
          room:useCard{
            from = target,
            tos = targets,
            card = card,
          }
        end
      end
    end
  end,
})

return jianji
