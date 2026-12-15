local xiechan = fk.CreateSkill {
  name = "wzzz__xiechan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__xiechan"] = "挟缠",
  [":wzzz__xiechan"] = "限定技，出牌阶段，你可以与一名其他角色拼点，若你赢，你视为对其使用一张【决斗】，若你没赢，其视为对你使用一张【决斗】。",

  ["#wzzz__xiechan"] = "挟缠：与一名角色拼点，若赢视为对其使用【决斗】，否则其对你使用【决斗】",

  ["$wzzz__xiechan1"] = "裸衣空手，取你性命！",
  ["$wzzz__xiechan2"] = "我要让你输的心服口服！",
}

xiechan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__xiechan",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xiechan.name, Player.HistoryGame) == 0 and player:canPindian(player.next)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({ target }, xiechan.name)
    local from, to
    if pindian.results[target].winner == player then
      from, to = player, target
    elseif pindian.results[target].winner == target then
      from, to = target, player
    end
    if to and not from.dead and not to.dead then
      room:useVirtualCard("duel", nil, from, to, xiechan.name)
    end
  end,
})

return xiechan
