
local sheshen = fk.CreateSkill {
  name = "wzzz__sheshen",
}

Fk:loadTranslationTable{
  ["wzzz__sheshen"] = "舍身",
  [":wzzz__sheshen"] = "出牌阶段限一次，你可以弃置一名角色区域里的一张牌，然后失去1点体力，若弃置的牌为判定区里的牌，你失去〖舍身〗。",

  ["#wzzz__sheshen"] = "舍身：弃置一名角色区域内一张牌，然后失去1点体力，若弃置判定区则失去此技能",
}

sheshen:addEffect("active", {
  anim_type = "control",
  prompt = "#wzzz__sheshen",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(sheshen.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and
      table.find(to_select:getCardIds("hej"), function (id)
        return not player:prohibitDiscard(id)
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local yes = false
    if target == player then
      local ids = table.filter(player:getCardIds("hej"), function (id)
        return not player:prohibitDiscard(id)
      end)
      ids = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = sheshen.name,
        pattern = tostring(Exppattern{ id = ids }),
        cancelable = false,
        expand_pile = player:getCardIds("j"),
      })
      yes = table.contains(player:getCardIds("j"), ids[1])
      room:throwCard(ids, sheshen.name, player, player)
    else
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "hej",
        skill_name = sheshen.name,
      })
      yes = table.contains(target:getCardIds("j"), id)
      room:throwCard(id, sheshen.name, target, player)
    end
    if player.dead then return end
    room:loseHp(player, 1, sheshen.name, player)
    if player.dead then return end
    if yes then
      room:handleAddLoseSkills(player, "-wzzz__sheshen")
    end
  end,
})

return sheshen
