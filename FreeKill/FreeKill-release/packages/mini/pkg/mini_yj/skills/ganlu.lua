
local ganlu = fk.CreateSkill {
  name = "mini__ganlu",
}

Fk:loadTranslationTable{
  ["mini__ganlu"] = "甘露",
  [":mini__ganlu"] = "出牌阶段限一次，你可以弃置一张手牌，然后将随机一张装备牌置入你的装备区或移动场上一张装备牌。",

  ["#mini__ganlu"] = "甘露：弃置一张手牌并执行一项",
  ["mini__ganlu_put"] = "将随机装备置入你的装备区",
  ["mini__ganlu_move"] = "移动场上一张装备牌",
  ["#mini__ganlu-move"] = "甘露：你可以移动场上一张装备牌",

  ["$mini__ganlu1"] = "男婚女嫁，须当交换文定之物。",
  ["$mini__ganlu2"] = "此真乃吾之佳婿也。",
}

ganlu:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__ganlu",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(ganlu.name, Player.HistoryPhase) == 0
  end,
  interaction = function (self, player)
    local choices = { "mini__ganlu_put" }
    if table.find(Fk:currentRoom().alive_players, function (p)
      for _, id in ipairs(p:getCardIds("e")) do
        if table.find(Fk:currentRoom().alive_players, function (p2)
          return p ~= p2 and p:canMoveCardInBoardTo(p2, id)
        end) then
          return true
        end
      end
    end) then
      table.insert(choices, "mini__ganlu_move")
    end
    return UI.OptionBox { options = choices, all_options = { "mini__ganlu_put", "mini__ganlu_move" }, direct_send = true }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, ganlu.name, player, player)
    if player.dead then return end
    if self.interaction.data == "mini__ganlu_put" then
      local cards = {}
      for _, id in ipairs(table.connect(room.draw_pile, room.discard_pile)) do
        if Fk:getCardById(id).type == Card.TypeEquip and player:canMoveCardIntoEquip(id, false) then
          table.insert(cards, id)
        end
      end
      if #cards == 0 then return end
      room:moveCardIntoEquip(player, room:tableRandomPick(cards), ganlu.name, false, player)
    else
      local targets = room:askToChooseToMoveCardInBoard(player, {
          skill_name = ganlu.name,
          flag = "e",
          prompt = "#mini__ganlu-move",
          cancelable = true,
        })
      if #targets == 2 then
        room:askToMoveCardInBoard(player, {
          target_one = targets[1],
          target_two = targets[2],
          skill_name = ganlu.name,
          flag = "e",
        })
      end
    end
  end,
})

return ganlu
