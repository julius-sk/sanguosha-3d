
local tijun = fk.CreateSkill {
  name = "tijun",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tijun"] = "替君",
  [":tijun"] = "限定技，出牌阶段，你可以获得一名男性角色装备区里的所有牌，你与其回复所有体力；当你杀死其以外的角色后，此技能视为未发动。",

  ["#tijun"] = "替君：获得一名男性角色所有装备，与其回复所有体力",
}

tijun:addEffect("active", {
  anim_type = "control",
  prompt = "#tijun",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tijun.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select:isMale() and #to_select:getCardIds("e") > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, tijun.name, target)
    room:moveCardTo(target:getCardIds("e"), Card.PlayerHand, player, fk.ReasonPrey, tijun.name, nil, true, player)
    if not player.dead and player:isWounded() then
      room:recover{
        who = player,
        num = player:getLostHp(),
        recoverBy = player,
        skillName = tijun.name,
      }
    end
    if not target.dead and target:isWounded() then
      room:recover{
        who = target,
        num = target:getLostHp(),
        recoverBy = player,
        skillName = tijun.name,
      }
    end
  end,
})

tijun:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tijun.name, true) and
      data.killer == player and not table.contains(player:getTableMark(tijun.name), target)
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory(tijun.name, 0, Player.HistoryGame)
  end,
})

return tijun
