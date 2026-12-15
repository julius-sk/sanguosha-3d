
local tujue = fk.CreateSkill {
  name = "wzzz__tujue",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__tujue"] = "途绝",
  [":wzzz__tujue"] = "限定技，当你进入濒死状态时，你可以将所有牌交给一名其他角色。",

  ["#wzzz__tujue-choose"] = "途绝：你可以将所有牌交给一名角色",

  ["$wzzz__tujue1"] = "归蜀无路，孤臣泪尽江北。",
  ["$wzzz__tujue2"] = "受吾主殊遇，安能降吴！",
}

tujue:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tujue.name) and
      player.dying and not player:isNude() and
      player:usedSkillTimes(tujue.name, Player.HistoryGame) == 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__tujue-choose",
      skill_name = tujue.name
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(player:getCardIds("he"), Card.PlayerHand, event:getCostData(self).tos[1], fk.ReasonGive, tujue.name, nil, false, player)
  end,
})

return tujue
